#!/usr/bin/env python3
"""Exact source wire-codec interoperability, not an executing DB adapter."""
import os
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile

repo = Path(__file__).resolve().parents[1]
workspace = Path(os.environ.get("WANG_DRIVER_WORKSPACE", str(repo.parent)))
compiler = os.environ.get("WANG_GATE_COMPILER", "wang")
pins = {
    "wang-pg": ("01ce1b73e797532e48ce15353433acaa2a960e63", "Pg.wang"),
    "wang-mysql": ("524e6747a36e1c392fc0066e123ed58b98345938", "Mysql.wang"),
}

def command(args, **kwargs):
    return subprocess.run(args, check=True, capture_output=True, timeout=60, **kwargs).stdout


def verify(output):
    lines = dict(line.split("=",1) for line in output.decode().splitlines() if "=" in line)
    cols = '"id", "rank", "score", "won", "name", "payload", "price", "note"'
    expected_sql = f'INSERT INTO "matches" ({cols}) VALUES ($1, $2, $3, $4, $5, $6, $7, $8);'
    parse = bytes.fromhex(lines["PG_PARSE"])
    assert parse[:1] == b"P" and struct.unpack_from(">I",parse,1)[0] == len(parse)-1
    stmt_end = parse.index(b"\0",6)
    assert parse[5:6] == b"\0" and parse[6:stmt_end].decode() == expected_sql
    count = struct.unpack_from(">H",parse,stmt_end+1)[0]
    assert count == 8 and struct.unpack_from(">8I",parse,stmt_end+3) == (20,21,23,16,25,17,1700,25)
    assert len(parse) == stmt_end+3+32
    bind = bytes.fromhex(lines["PG_BIND"])
    assert bind[:1] == b"B" and struct.unpack_from(">I",bind,1)[0] == len(bind)-1
    assert bind[5:13] == bytes.fromhex("0000000100010008")
    offset = 13; values = []
    for _ in range(8):
        size = struct.unpack_from(">i",bind,offset)[0]; offset += 4
        if size == -1: values.append(None)
        else: assert size >= 0; values.append(bind[offset:offset+size]); offset += size
    assert bind[offset:] == bytes.fromhex("00010001")
    assert values == [struct.pack(">q",-7),struct.pack(">h",-32768),struct.pack(">i",-2147483648),b"\1","茶'--".encode(),b"\x00\xffx",struct.pack(">hhHHHH",2,0,0x4000,2,123,4000),None], values
    assert lines["MY_SQL"] == "INSERT INTO `matches` (`id`, `rank`, `score`, `won`, `name`, `payload`, `price`, `note`) VALUES (?, ?, ?, ?, ?, ?, ?, ?);"
    raw = bytes.fromhex(lines["MY_EXEC"])
    assert raw[:12] == bytes.fromhex("172a00000000010000008001")
    assert raw[12:28] == bytes.fromhex("0800080008000100fd00fc00f6000600"), raw.hex()
    expected = struct.pack("<qqqB", -7,-32768,-2147483648,1)
    for data in ("茶'--".encode(),b"\x00\xffx",b"-123.40"):
        expected += bytes([len(data)]) + data
    assert raw[28:] == expected, raw.hex()

with tempfile.TemporaryDirectory(prefix="wang-orm-driver-shape-") as tmp:
    root=Path(tmp)
    shutil.copyfile(repo / "src/lib.wang", root / "Orm.wang")
    shutil.copyfile(repo / "integration/DriverShape.wang", root / "Main.wang")
    for name,(pin,target) in pins.items():
        checkout=workspace/name
        origin=command(["git","-C",str(checkout),"remote","get-url","origin"]).decode().strip()
        assert origin.removesuffix(".git") == f"https://github.com/neko233-com/{name}"
        (root/target).write_bytes(command(["git","-C",str(checkout),"show",f"{pin}:src/lib.wang"]))
    main=str(root/"Main.wang")
    command([compiler,"check","--ownership",main])
    vm=command([compiler,"run",main]); verify(vm); print("VM actual independent wire bytes PASS")
    out=root/"native"
    command([compiler,"build",main,"--target","native","--out",str(out)])
    native=command([str(out/"Main")]); verify(native); assert native==vm
    print("native actual independent wire bytes PASS")
