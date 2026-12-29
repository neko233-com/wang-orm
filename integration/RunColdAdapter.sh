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
    if [[ "$lane" == postgresql ]]; then driver=pg; origin=wang-pg; driver_pin=01ce1b73e797532e48ce15353433acaa2a960e63
    else driver=mysql; origin=wang-mysql; driver_pin=524e6747a36e1c392fc0066e123ed58b98345938; fi
    # Only the app's test import is adapted to the declared installed member.
    sed 's@import "../src/Lib.wang" as adapter;@import adapter;@' "$root/$lane/tests/Adapter.test.wang" > Adapter.test.wang
    cat > wang.toml <<MANIFEST
[package]
name = "wang-orm-cold-$lane"
version = "0.1.0"
entry = "Adapter.test.wang"
[dependencies]
adapter = { git_package = { origin = "https://github.com/neko233-com/wang-orm", branch = "main", subdir = "$lane" } }
orm = { git = "https://github.com/neko233-com/wang-orm", branch = "main" }
$driver = { git = "https://github.com/neko233-com/$origin", branch = "main" }
MANIFEST
    "$compiler" get . --install adapter --commit "$pin" --install orm --commit "$pin" --install "$driver" --commit "$driver_pin" --reachable
    python3 -B -c 'import sys,tomllib; d=tomllib.load(open("wang.lock","rb")); rows={r["name"]:r for r in d["packages"]}; pin,lane,driver,origin,driver_pin=sys.argv[1:]; assert d["version"]==3 and set(rows)=={"adapter","orm",driver}; assert rows["adapter"]["subdir"]==lane and all(rows[k]["commit"]==pin and rows[k]["git"]=="https://github.com/neko233-com/wang-orm" for k in ("adapter","orm")); assert rows[driver]["commit"]==driver_pin and rows[driver]["git"]=="https://github.com/neko233-com/"+origin; print("exact three-package v3 lock",lane,pin,driver_pin)' "$pin" "$lane" "$driver" "$origin" "$driver_pin"
    before=$(shasum -a256 wang.lock|cut -d' ' -f1); export GIT_ALLOW_PROTOCOL=none
    "$compiler" check --ownership .
    "$compiler" test . --strict -j 1
    "$compiler" test . --strict --native -j 1
    after=$(shasum -a256 wang.lock|cut -d' ' -f1); [[ "$before" == "$after" ]]; echo "OFFLINE_LOCK_SHA256 $lane $after"
  )
done
