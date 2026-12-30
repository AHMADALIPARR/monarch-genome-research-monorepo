"""Strict, local checks for the Monarch release baseline. No tool installation."""

import argparse
import importlib.metadata
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import sys
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
PACKAGES = ROOT / "packages"
INDEX = ROOT / "docs" / "PACKAGES.md"
BINARY = PACKAGES / "monarch-binary-invariant-demo"
COVENANT = "LicenseRef-Sovereign-Leviathan-SL-AGPL3-001"
HEADER = re.compile(r"(?m)^-- SPDX-License-Identifier: " + COVENANT + r"$")
LANES = ("layout", "agda", "native", "rdf", "stack")
ENV = {k: v for k, v in os.environ.items() if k != "PYTHONOPTIMIZE"}
ENV["PYTHONDONTWRITEBYTECODE"] = "1"


def require(name, override=None):
    value = override or name
    exe = shutil.which(value)
    if exe is None:
        raise RuntimeError(f"required tool not found: {value}")
    return str(Path(exe).absolute())


def run(*argv, cwd=ROOT, capture=False):
    return subprocess.run(
        argv, cwd=cwd, env=ENV, check=True, text=True, capture_output=capture
    )


def agda_sources():
    sources = sorted(PACKAGES.rglob("*.agda"))
    if not sources:
        raise RuntimeError("no Agda sources in packages/")
    return sources


def local_link(doc, target):
    url = urlsplit(target)
    if url.scheme or url.netloc or not url.path:
        return
    resolution = (doc.parent / unquote(url.path)).resolve()
    if not resolution.is_relative_to(ROOT) or not resolution.exists():
        raise RuntimeError(f"{doc.relative_to(ROOT)}: missing local link {target}")


def layout():
    rows = {}
    for line in INDEX.read_text().splitlines():
        if not line.startswith("| " + chr(96)):
            continue
        cols = [x.strip() for x in line.strip("|").split("|")]
        if len(cols) != 4:
            raise RuntimeError(f"invalid package map row: {line}")
        name = cols[0].strip(chr(96))
        match = re.fullmatch(r"\[README\]\(([^)]+)\)", cols[2])
        if name in rows or cols[1] not in {"Runnable", "Research", "Catalog"} or not match:
            raise RuntimeError(f"invalid or duplicate package map row: {name}")
        target = (INDEX.parent / match[1]).resolve()
        package = (PACKAGES / name).resolve()
        if not target.is_file() or not target.is_relative_to(package):
            raise RuntimeError(f"invalid package entry: {name}")
        rows[name] = cols[1]
    actual = {p.name for p in PACKAGES.iterdir() if p.is_dir()}
    if set(rows) != actual:
        raise RuntimeError(
            f"package map mismatch: missing={sorted(actual - rows.keys())}; "
            f"extra={sorted(rows.keys() - actual)}"
        )
    for doc in (ROOT / "README.md", ROOT / "STATUS.md", INDEX):
        for target in re.findall(r'\]\(([^)\s]+)\)|(?:href|src)="([^"]+)"', doc.read_text()):
            local_link(doc, target[0] or target[1])
    if not (ROOT / "LICENSES" / f"{COVENANT}.txt").is_file():
        raise RuntimeError("missing Sovereign Leviathan covenant text")
    sources = agda_sources()
    for path in sources:
        if len(HEADER.findall("\n".join(path.read_text().splitlines()[:20]))) != 1:
            raise RuntimeError(f"missing or duplicate Agda header: {path.relative_to(ROOT)}")
    print(f"PASS layout: {len(rows)} packages; {len(sources)} Agda headers", flush=True)


def agda():
    exe = require("agda", os.getenv("AGDA"))
    version = run(exe, "--version", capture=True).stdout.splitlines()[0]
    if version != "Agda version 2.9.0":
        raise RuntimeError(f"expected Agda 2.9.0, found {version}")
    sources = agda_sources()
    includes = [arg for d in sorted({p.parent.relative_to(ROOT) for p in sources} | {Path("packages/monarch-historical-confluence/agda")})
                for arg in ("-i", str(d))]
    for p in sources:
        f = str(p.relative_to(ROOT))
        try:
            run(exe, "--safe", "--without-K", "--no-libraries", "--ignore-interfaces",
                "--no-write-interfaces", *includes, f, capture=True)
        except subprocess.CalledProcessError as exc:
            print(exc.stdout or "", end="", file=sys.stderr)
            print(exc.stderr or "", end="", file=sys.stderr)
            raise
    print(f"PASS agda: {len(sources)} modules ({version})", flush=True)


def native():
    if platform.system() != "Linux" or platform.machine() != "x86_64":
        raise RuntimeError("native release checks require Linux x86-64")
    make, cc, nm = (require("make"), require("cc", os.getenv("CC")), require("nm"))
    run(require("sha256sum"), "-c", "SHA256SUMS", cwd=BINARY)
    run(make, f"CC={cc}", "check-c")
    run(make, f"CC={cc}", f"NM={nm}", "native", cwd=BINARY / "correspondence")
    run(make, f"CC={cc}", "native", cwd=PACKAGES / "monarch-comparative-geometry")
    print("PASS native: torus replay, ELF correspondence, signed encoding", flush=True)


def rdf():
    version = importlib.metadata.version("rdflib")
    if int(version.split(".", 1)[0]) < 7:
        raise RuntimeError(f"expected RDFLib 7 or newer, found {version}")
    run(sys.executable, "packages/monarch-dird/validate.py")
    print(f"PASS rdf: DIRD catalog (RDFLib {version})", flush=True)


def stack():
    run(sys.executable, "packages/monarch-stack-integration/validate.py")
    # Preserve the upstream cross-runtime geometry extraction gate.
    # The upstream Orch-OR replay is already executed by the pinned stack validator.
    binary = os.getenv("CBQN") or shutil.which("cbqn") or shutil.which("bqn") or shutil.which("BQN")
    ENV["CBQN"] = require("cbqn", binary)
    run(require("sh"), "packages/monarch-comparative-geometry/cbqn/check.sh")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lane", choices=LANES, help="run one lane instead of the full gate")
    args = parser.parse_args()
    checks = {"layout": layout, "agda": agda, "native": native, "rdf": rdf, "stack": stack}
    lanes = (args.lane,) if args.lane else LANES
    for lane in lanes:
        try:
            checks[lane]()
        except (OSError, RuntimeError, ValueError, subprocess.CalledProcessError) as exc:
            print(f"FAIL {lane}: {exc}", file=sys.stderr)
            return 1
    if not args.lane:
        print("PASS release: all required lanes completed", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
