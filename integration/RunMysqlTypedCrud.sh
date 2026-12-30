#!/usr/bin/env bash
# Existing cached disposable MariaDB only, no persistent user database.
set -euo pipefail
umask 077
cd "$(dirname "$0")/..";root="$PWD"; workspace="${WANG_DRIVER_WORKSPACE:-$(dirname "$root")}";compiler="${WANG_GATE_COMPILER:-wang}"
scratch=$(mktemp -d /tmp/wang-orm-mysql-crud.XXXXXX);cid=""
cleanup(){ if [[ -n "$cid" ]] && [[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid" 2>/dev/null || true) == orm-mysql-crud ]];then docker --context kiri stop --time 3 "$cid" >/dev/null 2>&1||true;fi;rm -rf -- "$scratch"; }
trap cleanup EXIT HUP INT TERM
cp src/Lib.wang "$scratch/Orm.wang"
git -C "$workspace/wang-mysql" show dd07b34505df66126bf9314dad8a6205e20f7c27:src/Lib.wang > "$scratch/Mysql.wang"
sed -e 's/^import Orm;/import "Orm.wang" as Orm;/' -e 's/^import Mysql;/import "Mysql.wang" as Mysql;/' mysql/src/Lib.wang > "$scratch/MyOrm.wang"
sed -e 's/^import Orm;/import "Orm.wang" as Orm;/' -e 's/^import Mysql;/import "Mysql.wang" as Mysql;/' -e 's/^import OrmAdapter;/import "MyOrm.wang" as OrmAdapter;/' integration/MysqlTypedCrud.wang > "$scratch/Main.wang"
"$compiler" check "$scratch/Main.wang" --ownership
"$compiler" build-bin "$scratch/Main.wang" --no-plugins -o "$scratch/native"
secret=$(openssl rand -hex 24)
cid=$(docker --context kiri run --rm --pull never -d --platform linux/arm64 --memory 384m --cpus 1 --pids-limit 128 --label wang.fixture=orm-mysql-crud --publish 127.0.0.1::3306 -e "MARIADB_ROOT_PASSWORD=$secret" -e MARIADB_DATABASE=wang mariadb:11 --innodb-buffer-pool-size=32M --max-connections=12 --skip-name-resolve)
[[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid") == orm-mysql-crud ]]
ready=false;for _ in $(seq 1 120);do if docker --context kiri exec -e MYSQL_PWD="$secret" "$cid" mariadb-admin -uroot -h127.0.0.1 ping --silent >/dev/null 2>&1;then ready=true;break;fi;sleep .25;done
[[ "$ready" == true ]];endpoint=$(docker --context kiri port "$cid" 3306/tcp);[[ "$endpoint" =~ ^127\.0\.0\.1:([0-9]+)$ ]];port="${BASH_REMATCH[1]}"
docker --context kiri exec "$cid" mariadb --version | head -1
docker --context kiri exec -e MYSQL_PWD="$secret" "$cid" mariadb -uroot -h127.0.0.1 wang -e "CREATE TABLE orm_live (id BIGINT PRIMARY KEY,rank_value SMALLINT NOT NULL,score INT NULL,active BOOLEAN NOT NULL,name VARCHAR(80) NOT NULL,price DECIMAL(65,38) NOT NULL,payload BLOB NOT NULL,optional_raw BLOB NULL,empty_text VARCHAR(20) NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci; CREATE TABLE orm_nonunique (id BIGINT NOT NULL) ENGINE=InnoDB; INSERT INTO orm_nonunique VALUES(1),(1),(2),(2); INSERT INTO orm_live(id,rank_value,active,name,price,payload) VALUES(99,0,2,'bad',0,0x00);"
"$compiler" run "$scratch/Main.wang" -- "$port" "$secret" vm
"$scratch/native/Main" "$port" "$secret" native
actual=$(docker --context kiri exec -e MYSQL_PWD="$secret" "$cid" mariadb -uroot -h127.0.0.1 wang -N -B -e "SELECT id,rank_value,score,active,HEX(name),CAST(price AS CHAR),HEX(payload),HEX(optional_raw),empty_text IS NULL,LENGTH(empty_text) FROM orm_live WHERE id IN(1,2) ORDER BY id;")
large='-123456789012345678901234567.12345678901234567890123456789012345678'
expected=$'1\t-32768\t-2147483648\t0\t4F27427269656E3B2D2DE88CB6\t'"$large"$'\t\t00FF\t0\t0\n2\t-32768\t-2147483648\t0\t4F27427269656E3B2D2DE88CB6\t'"$large"$'\t\t00FF\t0\t0'
[[ "$actual" == "$expected" ]]
remaining=$(docker --context kiri exec -e MYSQL_PWD="$secret" "$cid" mariadb -uroot -h127.0.0.1 wang -N -B -e 'SELECT COUNT(*) FROM orm_nonunique;');[[ "$remaining" == 0 ]]
printf '%s\n' "$actual";echo "Independent SQL exact two committed rows and actual multi-affected drift receipt"
docker --context kiri stop --time 3 "$cid" >/dev/null;if docker --context kiri inspect "$cid" >/dev/null 2>&1;then exit 1;fi;cid="";echo "Owned disposable MariaDB removed"
