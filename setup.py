"""Install the local Windows toolchain and pinned test sources."""
from pathlib import Path
from subprocess import run
import hashlib
import os
import sys

os.chdir(Path(__file__).resolve().parent)
Path("work").mkdir(exist_ok=True)
archive = Path("work/cad.tgz")
digest = "8c01a9b3c3fd6b978ebfc29d7e6267afef8313524f2b5fd463ba3b70ff6ef012"
url = ("https://github.com/YosysHQ/oss-cad-suite-build/releases/download/"
       "2026-12-12/oss-cad-suite-windows-x64-20261212.tgz")
if not archive.exists():
    run(["curl.exe", "-fsSL", "--retry", "3", "-o", str(archive), url], check=True)
with archive.open("rb") as f:
    if hashlib.file_digest(f, "sha256").hexdigest() != digest:
        raise RuntimeError("Invalid CAD archive checksum")
if not Path("work/oss-cad-suite/bin/yosys.exe").exists():
    run(["tar", "-xf", str(archive), "-C", "work"], check=True)
print("Local dependencies ready")
