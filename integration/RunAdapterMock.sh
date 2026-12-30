#!/usr/bin/env bash
# Local exact source graph test; no service/network or user cache changes.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root="$PWD"; workspace="${WANG_DRIVER_WORKSPACE:-$(dirname "$root")}"
compiler="${WANG_GATE_COMPILER:-wang}"
base=$(mktemp -d /tmp/wang-orm-adapter.XXXXXX)
trap 'rm -rf -- "$base"' EXIT HUP INT TERM
cp src/Lib.wang "$base/Orm.wang"
for driver in wang-pg wang-mysql; do
  test "$(git -C "$workspace/$driver" remote get-url origin)" = "https://github.com/neko233-com/$driver.git"
done
git -C "$workspace/wang-pg" show 96b3be1fa13fda1749f8262560411a26917636fb:src/Lib.wang > "$base/Pg.wang"
git -C "$workspace/wang-mysql" show dd07b34505df66126bf9314dad8a6205e20f7c27:src/Lib.wang > "$base/Mysql.wang"
sed -e 's/^import Orm;/import "Orm.wang" as Orm;/' -e 's/^import Pg;/import "Pg.wang" as Pg;/' postgresql/src/Lib.wang > "$base/PgOrm.wang"
sed -e 's/^import Orm;/import "Orm.wang" as Orm;/' -e 's/^import Mysql;/import "Mysql.wang" as Mysql;/' mysql/src/Lib.wang > "$base/MyOrm.wang"
sed -e 's/^import Orm;/import "Orm.wang" as Orm;/' -e 's/^import Pg;/import "Pg.wang" as Pg;/' -e 's@"../src/Lib.wang"@"PgOrm.wang"@' postgresql/tests/Adapter.test.wang > "$base/PgAdapter.test.wang"
sed -e 's/^import Orm;/import "Orm.wang" as Orm;/' -e 's/^import Mysql;/import "Mysql.wang" as Mysql;/' -e 's@"../src/Lib.wang"@"MyOrm.wang"@' mysql/tests/Adapter.test.wang > "$base/MyAdapter.test.wang"
for group in PgAdapter MyAdapter; do
  "$compiler" check --ownership "$base/$group.test.wang"
  "$compiler" test "$base/$group.test.wang" --strict -j 1
  "$compiler" test "$base/$group.test.wang" --strict --native -j 1
done
