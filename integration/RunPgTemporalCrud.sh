#!/usr/bin/env bash
# Exact local source graph, existing cached disposable service. No user DB.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."; root="$PWD"; workspace="${WANG_DRIVER_WORKSPACE:-$(dirname "$root")}"; compiler="${WANG_GATE_COMPILER:-wang}"
scratch=$(mktemp -d /tmp/wang-orm-pg-temporal.XXXXXX); cid=""
cleanup(){ if [[ -n "$cid" ]] && [[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid" 2>/dev/null || true) == orm-pg-temporal ]]; then docker --context kiri stop --time 3 "$cid" >/dev/null 2>&1 || true; fi; rm -rf -- "$scratch"; }
trap cleanup EXIT HUP INT TERM
cp src/Lib.wang "$scratch/Orm.wang"
git -C "$workspace/wang-pg" show 96b3be1fa13fda1749f8262560411a26917636fb:src/Lib.wang > "$scratch/Pg.wang"
sed -e 's/^import Orm;/import "Orm.wang" as Orm;/' -e 's/^import Pg;/import "Pg.wang" as Pg;/' postgresql/src/Lib.wang > "$scratch/PgOrm.wang"
sed -e 's/^import Orm;/import "Orm.wang" as Orm;/' -e 's/^import Pg;/import "Pg.wang" as Pg;/' -e 's/^import OrmAdapter;/import "PgOrm.wang" as OrmAdapter;/' integration/PgTemporalCrud.wang > "$scratch/Main.wang"
"$compiler" check "$scratch/Main.wang" --ownership
"$compiler" build-bin "$scratch/Main.wang" --no-plugins -o "$scratch/native"
secret=$(openssl rand -hex 24)
cid=$(docker --context kiri run --rm --pull never -d --platform linux/arm64 --memory 256m --cpus 1 --pids-limit 128 --label wang.fixture=orm-pg-temporal --publish 127.0.0.1::5432 -e "POSTGRES_PASSWORD=$secret" -e POSTGRES_DB=wang -e POSTGRES_HOST_AUTH_METHOD=scram-sha-256 postgres:16-alpine -c shared_buffers=16MB -c max_connections=12)
[[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid") == orm-pg-temporal ]]
ready=false; for _ in $(seq 1 120); do if docker --context kiri exec -e PGPASSWORD="$secret" "$cid" psql -U postgres -d wang -h127.0.0.1 -Atc 'select 1' 2>/dev/null | grep -qx 1; then ready=true; break; fi; sleep .25; done
[[ "$ready" == true ]]; endpoint=$(docker --context kiri port "$cid" 5432/tcp); [[ "$endpoint" =~ ^127\.0\.0\.1:([0-9]+)$ ]]; port="${BASH_REMATCH[1]}"
docker --context kiri exec "$cid" postgres --version
"$compiler" run "$scratch/Main.wang" -- "$port" "$secret" vm "$(openssl rand -hex 24)"
"$scratch/native/Main" "$port" "$secret" native "$(openssl rand -hex 24)"
actual=$(docker --context kiri exec -e PGPASSWORD="$secret" "$cid" psql -U postgres -d wang -h127.0.0.1 -qAtc "SET TIME ZONE 'UTC'; SELECT id::text,naive::text,(extract(epoch from (utc-'2000-01-01 00:00:00+00'::timestamptz))*1000000)::bigint FROM orm_temporal ORDER BY id;")
expected=$'00112233-4455-6677-8899-aabbccddeeff|1999-12-31 23:59:59.999999|9007199254740993\nffeeddcc-bbaa-9988-7766-554433221100|1999-12-31 23:59:59.999999|9007199254740993'; [[ "$actual" == "$expected" ]]; printf '%s\n' "$actual"
docker --context kiri stop --time 3 "$cid" >/dev/null; if docker --context kiri inspect "$cid" >/dev/null 2>&1; then echo 'owned container cleanup not verified' >&2; exit 1; fi; cid=""; echo 'Actual PG16 independent ORM rows verified, owned fixture removed'
