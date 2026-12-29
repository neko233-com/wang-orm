#!/usr/bin/env bash
# Local exact source graph test; no service/network or user cache changes.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root="$PWD"; workspace="${WANG_DRIVER_WORKSPACE:-$(dirname "$root")}"
compiler="${WANG_GATE_COMPILER:-wang}"
base=$(mktemp -d /tmp/wang-orm-adapter.XXXXXX)
trap 'rm -rf -- "$base"' EXIT HUP INT TERM
cp src/lib.wang "$base/Orm.wang"
for driver in wang-pg wang-mysql; do
  test "$(git -C "$workspace/$driver" remote get-url origin)" = "https://github.com/neko233-com/$driver.git"
done
git -C "$workspace/wang-pg" show 1e58cdfd97db51c6b47eac2785d0862d9c297c1d:src/lib.wang > "$base/Pg.wang"
git -C "$workspace/wang-mysql" show 794936c61e7c1a569bf3a226e9af54ad4202200d:src/lib.wang > "$base/Mysql.wang"
sed -e 's/^import orm;/import "Orm.wang" as orm;/' -e 's/^import pg;/import "Pg.wang" as pg;/' postgresql/src/Lib.wang > "$base/PgOrm.wang"
sed -e 's/^import orm;/import "Orm.wang" as orm;/' -e 's/^import mysql;/import "Mysql.wang" as mysql;/' mysql/src/Lib.wang > "$base/MyOrm.wang"
sed -e 's/^import orm;/import "Orm.wang" as orm;/' -e 's/^import pg;/import "Pg.wang" as pg;/' -e 's@"../src/Lib.wang"@"PgOrm.wang"@' postgresql/tests/Adapter.test.wang > "$base/PgAdapter.test.wang"
sed -e 's/^import orm;/import "Orm.wang" as orm;/' -e 's/^import mysql;/import "Mysql.wang" as mysql;/' -e 's@"../src/Lib.wang"@"MyOrm.wang"@' mysql/tests/Adapter.test.wang > "$base/MyAdapter.test.wang"
for group in PgAdapter MyAdapter; do
  "$compiler" check --ownership "$base/$group.test.wang"
  "$compiler" test "$base/$group.test.wang" --strict -j 1
  "$compiler" test "$base/$group.test.wang" --strict --native -j 1
done
