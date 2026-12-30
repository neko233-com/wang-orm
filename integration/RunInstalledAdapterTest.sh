#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root="$PWD"; compiler="${WANG_GATE_COMPILER:-wang}"; pin="${1:-}"
[[ "$pin" =~ ^[0-9a-f]{40}$ ]] || { echo 'usage: RunInstalledAdapterTest.sh <reviewed exact public ORM source commit>' >&2; exit 2; }
# Requires Wang installed-TestFile loader support (verified 6d03c20e).
# Derive fixture body from the reviewed immutable ORM source, not mutable checkout.
scratch=$(mktemp -d /tmp/wang-orm-installed-test.XXXXXX)
trap 'rm -rf -- "$scratch"' EXIT HUP INT TERM
for lane in postgresql mysql; do
  (
    mkdir -p "$scratch/$lane/app/tests/nested"; cd "$scratch/$lane/app"; export WANG_HOME="$scratch/$lane/home"
    if [[ "$lane" == postgresql ]]; then driver=Pg; origin=wang-pg; driver_pin="${2:-96b3be1fa13fda1749f8262560411a26917636fb}"
    else driver=Mysql; origin=wang-mysql; driver_pin="${3:-dd07b34505df66126bf9314dad8a6205e20f7c27}"; fi
    git -C "$root" show "$pin:$lane/tests/Adapter.test.wang" | sed 's@import "../src/Lib.wang" as OrmAdapter;@import OrmAdapter;@' > tests/nested/Adapter.test.wang
    printf 'fn main() {}\n' > Main.wang
    cat > wang.toml <<MANIFEST
[package]
name = "wang-orm-installed-test-$lane"
version = "0.1.0"
entry = "Main.wang"
[dependencies]
OrmAdapter = { git_package = { origin = "https://github.com/neko233-com/wang-orm", branch = "main", subdir = "$lane" } }
Orm = { git = "https://github.com/neko233-com/wang-orm", branch = "main" }
$driver = { git = "https://github.com/neko233-com/$origin", branch = "main" }
MANIFEST
    "$compiler" get . --install OrmAdapter --commit "$pin" --install Orm --commit "$pin" --install "$driver" --commit "$driver_pin" --reachable
    python3 -B -c 'import sys,tomllib; d=tomllib.load(open("wang.lock","rb")); rows={r["name"]:r for r in d["packages"]}; pin,lane,driver,origin,driver_pin=sys.argv[1:]; assert d["version"]==3 and set(rows)=={"OrmAdapter","Orm",driver}; assert rows["OrmAdapter"]["subdir"]==lane and all(rows[k]["commit"]==pin and rows[k]["git"]=="https://github.com/neko233-com/wang-orm" for k in ("OrmAdapter","Orm")); assert rows[driver]["commit"]==driver_pin and rows[driver]["git"]=="https://github.com/neko233-com/"+origin; print("exact three-package v3 lock",lane)' "$pin" "$lane" "$driver" "$origin" "$driver_pin"
    before=$(shasum -a256 wang.lock|cut -d' ' -f1); export GIT_ALLOW_PROTOCOL=none
    "$compiler" test tests/nested --list --json
    "$compiler" test tests/nested --strict -j 1
    "$compiler" test tests/nested/Adapter.test.wang --strict --native -j 1
    after=$(shasum -a256 wang.lock|cut -d' ' -f1); [[ "$before" == "$after" ]]; echo "OFFLINE_TEST_LOCK_SHA256 $lane $after"
  )
done
