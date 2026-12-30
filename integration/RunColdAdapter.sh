#!/usr/bin/env bash
# Explicit public same-snapshot package install, then offline synthetic driver
# protocol checks. No actual DB, Kiri, or existing user cache.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root="$PWD"; compiler="${WANG_GATE_COMPILER:-wang}"
pin="${1:-}"
[[ "$pin" =~ ^[0-9a-f]{40}$ ]] || { echo 'usage: RunColdAdapter.sh <reviewed exact public ORM source commit>' >&2; exit 2; }
scratch=$(mktemp -d /tmp/wang-orm-cold.XXXXXX)
trap 'rm -rf -- "$scratch"' EXIT HUP INT TERM
for lane in postgresql mysql; do
  (
    mkdir -p "$scratch/$lane/app"; cd "$scratch/$lane/app"; export WANG_HOME="$scratch/$lane/home"
    if [[ "$lane" == postgresql ]]; then driver=Pg; origin=wang-pg; driver_pin=96b3be1fa13fda1749f8262560411a26917636fb
    else driver=Mysql; origin=wang-mysql; driver_pin=dd07b34505df66126bf9314dad8a6205e20f7c27; fi
    # The installed-Git virtual test harness currently refuses E_GIT_PACKAGE_SCOPE.
    # Use an ordinary filesystem app calling the exact same fixture bodies.
    # The installed dependency sources are not copied or changed.
    python3 -B -c 'import re,sys; from pathlib import Path; s=Path(sys.argv[1]).read_text(); names=re.findall(r"(?m)^@Test\nfn ([A-Za-z0-9_]+)\(",s); assert len(names)==4; s=s.replace("import \"../src/Lib.wang\" as OrmAdapter;","import OrmAdapter;").replace("@Test\n",""); assert "import OrmAdapter;" in s; s+="\nfn main() {\n"+"".join("  "+name+"(); Io.Println(\""+name+" PASSED\");\n" for name in names)+"}\n"; Path("Main.wang").write_text(s)' "$root/$lane/tests/Adapter.test.wang"
    cat > wang.toml <<MANIFEST
[package]
name = "wang-orm-cold-$lane"
version = "0.1.0"
entry = "Main.wang"
[dependencies]
OrmAdapter = { git_package = { origin = "https://github.com/neko233-com/wang-orm", branch = "main", subdir = "$lane" } }
Orm = { git = "https://github.com/neko233-com/wang-orm", branch = "main" }
$driver = { git = "https://github.com/neko233-com/$origin", branch = "main" }
MANIFEST
    "$compiler" get . --install OrmAdapter --commit "$pin" --install Orm --commit "$pin" --install "$driver" --commit "$driver_pin" --reachable
    python3 -B -c 'import sys,tomllib; d=tomllib.load(open("wang.lock","rb")); rows={r["name"]:r for r in d["packages"]}; pin,lane,driver,origin,driver_pin=sys.argv[1:]; assert d["version"]==3 and set(rows)=={"OrmAdapter","Orm",driver}; assert rows["OrmAdapter"]["subdir"]==lane and all(rows[k]["commit"]==pin and rows[k]["git"]=="https://github.com/neko233-com/wang-orm" for k in ("OrmAdapter","Orm")); assert rows[driver]["commit"]==driver_pin and rows[driver]["git"]=="https://github.com/neko233-com/"+origin; print("exact three-package v3 lock",lane,pin,driver_pin)' "$pin" "$lane" "$driver" "$origin" "$driver_pin"
    before=$(shasum -a256 wang.lock|cut -d' ' -f1); export GIT_ALLOW_PROTOCOL=none
    "$compiler" check --ownership .
    "$compiler" run .
    "$compiler" build-bin . --no-plugins -o "$scratch/$lane/native"
    "$scratch/$lane/native/wang-orm-cold-$lane"
    after=$(shasum -a256 wang.lock|cut -d' ' -f1); [[ "$before" == "$after" ]]; echo "OFFLINE_LOCK_SHA256 $lane $after"
  )
done
