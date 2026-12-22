#!/usr/bin/env python3
"""Run every test in tests/ and report honestly.

Three kinds of test are run:

* Icarus Verilog testbenches: ``tests/**/tb_*.v``. Each one lists its
  sources in header comments (see docs/TESTING.md):

      // sources: rtl/wheels_sync.v tests/sheet_01_reference.v
      // top: tb_sync            (optional, default: the file stem)
      // flags: -g2012           (optional extra iverilog flags)
      // slow                    (optional: skipped by --fast)

  A testbench passes only if it compiles, vvp exits 0, its output has a
  line starting with "PASS", and no line contains "FAIL", "ERROR" or
  "FATAL". A testbench that prints nothing is a failure, never a pass.

* Python tests: ``tests/**/test_*.py``, each run as its own process from
  the repository root. Exit code 0 is a pass. A line ``# slow`` in the
  first 20 lines makes --fast skip it.

* Generated-file checks, always: ``check_net2v`` (scripts/net2v.py --check:
  the pin-wired references match the netlists) and ``check_ic_count``
  (scripts/ic_count.py --check: the chip list and its IC-type count).

Usage:
    python scripts/run_tests.py              # everything
    python scripts/run_tests.py --fast       # skip tests marked slow
    python scripts/run_tests.py tb_runner_selftest test_runner_selftest
    python scripts/run_tests.py --list

Icarus is found through the IVERILOG environment variable (the iverilog
executable, or the directory holding it), then tools/iverilog/iverilog/bin,
then PATH. vvp is taken from the same directory.
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
import time
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TESTS = ROOT / "tests"
BUILD = ROOT / "build" / "tests"
LOCAL_ICARUS = ROOT / "tools" / "iverilog" / "iverilog" / "bin"
HEADER_LINES = 20
DEFAULT_TIMEOUT = 600  # seconds per test

EXE = ".exe" if os.name == "nt" else ""


@dataclass
class Test:
    name: str
    kind: str  # "verilog", "python" or "check"
    path: Path
    slow: bool = False
    sources: list[str] = field(default_factory=list)
    top: str = ""
    flags: list[str] = field(default_factory=list)
    args: list[str] = field(default_factory=list)  # for kind "check"


@dataclass
class Result:
    test: Test
    status: str  # PASS, FAIL, SKIP
    seconds: float
    detail: str = ""
    output: str = ""


# ----------------------------------------------------------------- discovery

_HEADER = re.compile(r"^\s*//\s*(sources|top|flags|slow)\b\s*:?\s*(.*)$", re.I)


def parse_verilog_header(path: Path) -> Test:
    t = Test(name=path.stem, kind="verilog", path=path, top=path.stem)
    lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
    for line in lines[:HEADER_LINES]:
        m = _HEADER.match(line)
        if not m:
            continue
        key, value = m.group(1).lower(), m.group(2).strip()
        if key == "sources":
            t.sources.extend(value.split())
        elif key == "top" and value:
            t.top = value
        elif key == "flags":
            t.flags.extend(value.split())
        elif key == "slow":
            t.slow = True
    return t


def parse_python_header(path: Path) -> Test:
    t = Test(name=path.stem, kind="python", path=path)
    lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
    t.slow = any(re.match(r"^\s*#\s*slow\b", l) for l in lines[:HEADER_LINES])
    return t


def discover(tests_dir: Path = TESTS) -> list[Test]:
    found = [parse_verilog_header(p) for p in sorted(tests_dir.rglob("tb_*.v"))]
    found += [parse_python_header(p) for p in sorted(tests_dir.rglob("test_*.py"))]
    return found


def generated_checks() -> list[Test]:
    """The --check modes of the generators: they run with the tests, next
    to the lint, so a stale generated file fails the run."""
    scripts = ROOT / "scripts"
    return [
        Test(name="check_net2v", kind="check", path=scripts / "net2v.py",
             args=["--check"]),
        Test(name="check_ic_count", kind="check", path=scripts / "ic_count.py",
             args=["--check"]),
    ]


# ----------------------------------------------------------------- tools

def find_icarus() -> tuple[Path | None, Path | None, str]:
    """Return (iverilog, vvp, where-it-came-from)."""
    candidates: list[tuple[Path, str]] = []
    env = os.environ.get("IVERILOG")
    if env:
        p = Path(env)
        candidates.append((p if p.is_dir() else p.parent, "IVERILOG"))
    candidates.append((LOCAL_ICARUS, "tools/iverilog"))
    for d, origin in candidates:
        iv, vvp = d / ("iverilog" + EXE), d / ("vvp" + EXE)
        if iv.is_file() and vvp.is_file():
            return iv, vvp, origin
        if origin == "IVERILOG":
            # An explicit setting that does not work is an error, not a fallback.
            return None, None, f"IVERILOG={env} has no iverilog/vvp"
    iv, vvp = shutil.which("iverilog"), shutil.which("vvp")
    if iv and vvp:
        return Path(iv), Path(vvp), "PATH"
    return None, None, "not found (set IVERILOG, unpack tools/iverilog, or install it)"


# ----------------------------------------------------------------- verdicts

_BAD = re.compile(r"\b(FAIL|FAILED|ERROR|FATAL)\b")
_GOOD = re.compile(r"^\s*PASS", re.M)


def verilog_verdict(returncode: int, output: str) -> tuple[bool, str]:
    """Decide a testbench result from vvp's exit code and output."""
    if returncode != 0:
        return False, f"vvp exit code {returncode}"
    bad = [l.strip() for l in output.splitlines() if _BAD.search(l)]
    if bad:
        return False, bad[0][:100]
    if not _GOOD.search(output):
        return False, "no PASS line in output"
    return True, ""


# ----------------------------------------------------------------- running

def run_verilog(t: Test, iverilog: Path, vvp: Path, timeout: int) -> Result:
    start = time.monotonic()
    rel = t.path.relative_to(ROOT).as_posix()
    srcs = [rel] + [s for s in t.sources if s != rel]
    missing = [s for s in srcs if not (ROOT / s).is_file()]
    if missing:
        return Result(t, "FAIL", 0.0, f"missing source {missing[0]}")
    BUILD.mkdir(parents=True, exist_ok=True)
    out = BUILD / f"{t.name}.vvp"
    cmd = [str(iverilog), "-g2012", "-Wall", "-o", str(out), "-s", t.top,
           "-I", "tests", "-I", "rtl", *t.flags, *srcs]
    try:
        c = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True,
                           timeout=timeout)
    except subprocess.TimeoutExpired:
        return Result(t, "FAIL", time.monotonic() - start, "compile timeout")
    log = c.stdout + c.stderr
    if c.returncode != 0:
        first = next((l for l in log.splitlines() if l.strip()), "")
        return Result(t, "FAIL", time.monotonic() - start,
                      f"compile failed: {first[:90]}", log)
    try:
        r = subprocess.run([str(vvp), "-n", str(out)], cwd=ROOT,
                           capture_output=True, text=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        return Result(t, "FAIL", time.monotonic() - start,
                      f"timeout after {timeout} s", log)
    log += r.stdout + r.stderr
    ok, why = verilog_verdict(r.returncode, r.stdout + r.stderr)
    return Result(t, "PASS" if ok else "FAIL", time.monotonic() - start, why, log)


def run_python(t: Test, timeout: int) -> Result:
    start = time.monotonic()
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    try:
        r = subprocess.run([sys.executable, str(t.path), *t.args], cwd=ROOT, env=env,
                           capture_output=True, text=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        return Result(t, "FAIL", time.monotonic() - start,
                      f"timeout after {timeout} s")
    log = r.stdout + r.stderr
    ok = r.returncode == 0
    detail = "" if ok else f"exit code {r.returncode}"
    return Result(t, "PASS" if ok else "FAIL", time.monotonic() - start, detail, log)


def select(tests: list[Test], names: list[str]) -> tuple[list[Test], list[str]]:
    """Exact name (stem) or file name match; returns (selected, unknown)."""
    if not names:
        return tests, []
    chosen, unknown = [], []
    for n in names:
        stem = Path(n).stem
        hit = [t for t in tests if t.name == stem]
        if not hit:
            unknown.append(n)
        for t in hit:
            if t not in chosen:
                chosen.append(t)
    return chosen, unknown


def print_table(results: list[Result]) -> None:
    w = max([len(r.test.name) for r in results] + [4])
    print()
    print(f"{'Test':<{w}}  {'Kind':<7}  {'Result':<6}  {'Time':>7}  Detail")
    print(f"{'-' * w}  {'-' * 7}  {'-' * 6}  {'-' * 7}  {'-' * 6}")
    for r in results:
        print(f"{r.test.name:<{w}}  {r.test.kind:<7}  {r.status:<6}  "
              f"{r.seconds:6.2f}s  {r.detail}")
    counts = {s: sum(r.status == s for r in results) for s in ("PASS", "FAIL", "SKIP")}
    print()
    print(f"{counts['PASS']} passed, {counts['FAIL']} failed, "
          f"{counts['SKIP']} skipped, {len(results)} total")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("names", nargs="*", help="run only these tests (name or file)")
    ap.add_argument("--fast", action="store_true", help="skip tests marked slow")
    ap.add_argument("--list", action="store_true", help="list tests and exit")
    ap.add_argument("-v", "--verbose", action="store_true",
                    help="print every test's output, not only failures'")
    ap.add_argument("--timeout", type=int, default=DEFAULT_TIMEOUT,
                    help=f"seconds per test (default {DEFAULT_TIMEOUT})")
    args = ap.parse_args(argv)

    tests = discover() + generated_checks()
    tests, unknown = select(tests, args.names)
    if unknown:
        print(f"error: no test named {', '.join(unknown)} (try --list)")
        return 2
    if not tests:
        print("error: no tests found under tests/")
        return 2

    if args.list:
        for t in tests:
            extra = " (slow)" if t.slow else ""
            print(f"{t.name:<32} {t.kind:<7} {t.path.relative_to(ROOT).as_posix()}{extra}")
        return 0

    iverilog = vvp = None
    if any(t.kind == "verilog" for t in tests):
        iverilog, vvp, origin = find_icarus()
        if iverilog:
            print(f"Icarus: {iverilog} (from {origin})")
        else:
            print(f"Icarus: {origin}")

    results: list[Result] = []
    for t in tests:
        if args.fast and t.slow:
            results.append(Result(t, "SKIP", 0.0, "slow (--fast)"))
            continue
        if t.kind == "verilog":
            if iverilog is None:
                # Missing Icarus is a failure: a testbench that did not run did not pass.
                results.append(Result(t, "FAIL", 0.0, "Icarus Verilog not available"))
                continue
            r = run_verilog(t, iverilog, vvp, args.timeout)
        else:
            r = run_python(t, args.timeout)
        results.append(r)
        print(f"{r.status}  {t.name}", flush=True)
        if r.output and (args.verbose or r.status == "FAIL"):
            print("    " + r.output.rstrip().replace("\n", "\n    "))

    print_table(results)
    return 1 if any(r.status == "FAIL" for r in results) else 0


if __name__ == "__main__":
    sys.exit(main())
