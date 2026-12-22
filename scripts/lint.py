#!/usr/bin/env python3
"""Lint the core's Verilog with Verilator --lint-only.

By default two kinds of target are linted:

* each board file ``rtl/wheels_*.v`` as its own top module (the file
  stem), with rtl/ on the module search path, so sub-modules resolve;
* ``Wheels.sv``, the template's ``emu`` module, inside the MiSTer framework:
  with the real ``sys/hps_io.sv`` and ``sys/arcade_video.v`` and what they
  use, the module ``sync_fix`` (copied unchanged out of ``sys/sys_top.v``
  into build/lint/, since the whole of sys_top.v pulls in files that
  Verilator 5.020 cannot parse), and the stand-ins of
  ``tests/lint/emu/`` for what only Quartus makes (the Altera PLL and
  ``build_id.v``). The framework's own warnings and the template's
  conventions are waived in ``scripts/lint_emu.vlt``; nothing of ours is.

Other files or directories can be given on the command line; each file is
then linted as its own top module.

Verilator is found through the VERILATOR environment variable (the
executable, or the directory holding it), then PATH, then an MSYS2
install (C:/msys64/ucrt64/bin/verilator_bin.exe, with VERILATOR_ROOT set
to its share/verilator when unset).

The rule PROCASSINIT (an initial value on a variable that an always block
assigns), which newer Verilator versions have, is turned off when the
Verilator in use knows it: the initial values are deliberate FPGA power-up
values, since the board has no reset.

If Verilator is not installed the lint is SKIPPED: the script says so
plainly and never reports a pass. Exit codes:

    0  every file linted clean
    1  lint warnings or errors (or, with --require, Verilator missing)
    3  skipped: Verilator not installed, or nothing to lint

Usage:
    python scripts/lint.py                 # rtl/wheels_*.v and Wheels.sv
    python scripts/lint.py --require       # missing Verilator is a failure (CI)
    python scripts/lint.py path/to/file.v
"""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HDL = ROOT / "rtl"
SYS = ROOT / "sys"
EMU = ROOT / "Wheels.sv"
EMU_STUBS = ROOT / "tests" / "lint" / "emu"
EMU_VLT = ROOT / "scripts" / "lint_emu.vlt"
# the framework files the emu module reaches, besides the -y search path
EMU_SYS = ["hps_io.sv", "arcade_video.v", "video_mixer.sv",
           "scandoubler.v", "hq2x.sv", "gamma_corr.sv", "video_freezer.sv"]
MSYS2 = Path("C:/msys64/ucrt64")
SYNC_FIX = ROOT / "build" / "lint" / "sync_fix.v"
EXIT_SKIP = 3


def find_verilator() -> str | None:
    env = os.environ.get("VERILATOR")
    if env:
        p = Path(env)
        if p.is_dir():
            for name in ("verilator", "verilator_bin", "verilator.exe", "verilator_bin.exe"):
                if (p / name).is_file():
                    return str(p / name)
            return None
        return str(p) if p.is_file() else None
    found = shutil.which("verilator") or shutil.which("verilator_bin")
    if found:
        return found
    msys = MSYS2 / "bin" / "verilator_bin.exe"
    if os.name == "nt" and msys.is_file():
        os.environ.setdefault("VERILATOR_ROOT", str(MSYS2 / "share" / "verilator"))
        return str(msys)
    return None


def knows_rule(verilator: str, rule: str) -> bool:
    """Whether this Verilator accepts -Wno-<rule> (an unknown one is an error)."""
    probe = ROOT / "tests" / "lint" / "lint_selftest.v"
    r = subprocess.run([verilator, "--lint-only", f"-Wno-{rule}", str(probe)],
                       cwd=ROOT, capture_output=True, text=True)
    return "Unknown warning" not in r.stdout + r.stderr


def emu_sources() -> list[str]:
    """The files of the emu target besides Wheels.sv: the PLL stand-in, the
    framework files of EMU_SYS, and sync_fix, cut verbatim out of
    sys/sys_top.v into build/lint/sync_fix.v."""
    top = (SYS / "sys_top.v").read_text(encoding="utf-8", errors="replace")
    start = top.index("module sync_fix")
    end = top.index("endmodule", start) + len("endmodule")
    SYNC_FIX.parent.mkdir(parents=True, exist_ok=True)
    SYNC_FIX.write_text("// cut unchanged from sys/sys_top.v by scripts/lint.py\n"
                        + top[start:end] + "\n", encoding="utf-8")
    return [str(EMU_STUBS / "pll.v"), str(SYNC_FIX),
            *(str(SYS / s) for s in EMU_SYS)]


def collect(paths: list[str]) -> list[Path]:
    if not paths:
        files = sorted(HDL.glob("wheels_*.v"))
        return files + ([EMU] if EMU.is_file() else [])
    files: list[Path] = []
    for t in (Path(p) for p in paths):
        t = t if t.is_absolute() else ROOT / t
        if t.is_dir():
            files += sorted(t.glob("*.v")) + sorted(t.glob("*.sv"))
        elif t.is_file():
            files.append(t)
        else:
            print(f"warning: {t} does not exist")
    return files


def command(verilator: str, f: Path, extra: list[str]) -> list[str]:
    if f.resolve() == EMU.resolve():
        return [verilator, "--lint-only", "--no-timing", "-Wall", "+define+MISTER_FB=1",
                *extra, str(EMU_VLT),
                f"-I{EMU_STUBS}", f"-I{ROOT}", f"-I{SYS}", f"-I{HDL}",
                "-y", str(HDL), "-y", str(SYS), "--top-module", "emu",
                str(f), *emu_sources()]
    search = [f"-I{HDL}", "-y", str(HDL)] if HDL.is_dir() else []
    return [verilator, "--lint-only", "-Wall", *extra, *search,
            "--top-module", f.stem, str(f)]


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("paths", nargs="*",
                    help="files or directories (default rtl/wheels_*.v and Wheels.sv)")
    ap.add_argument("--require", action="store_true",
                    help="treat a missing Verilator as a failure")
    args = ap.parse_args(argv)

    files = collect(args.paths)
    if not files:
        print("LINT SKIPPED: no Verilog files to lint "
              f"(looked in {', '.join(args.paths) or 'rtl/wheels_*.v, Wheels.sv'}).")
        return EXIT_SKIP

    verilator = find_verilator()
    if not verilator:
        msg = ("Verilator not found (set VERILATOR or put verilator on PATH). "
               f"{len(files)} file(s) were NOT linted.")
        if args.require:
            print(f"LINT FAILED: {msg}")
            return 1
        print(f"LINT SKIPPED: {msg}")
        return EXIT_SKIP

    version = subprocess.run([verilator, "--version"], capture_output=True, text=True)
    print(f"Verilator: {verilator} ({version.stdout.strip()})")
    extra = ["-Wno-PROCASSINIT"] if knows_rule(verilator, "PROCASSINIT") else []
    failed = 0
    for f in files:
        rel = f.relative_to(ROOT).as_posix() if f.is_relative_to(ROOT) else str(f)
        r = subprocess.run(command(verilator, f, extra), cwd=ROOT,
                           capture_output=True, text=True)
        out = (r.stdout + r.stderr).strip()
        if r.returncode == 0 and "%Warning" not in out and "%Error" not in out:
            print(f"clean  {rel}")
        else:
            failed += 1
            print(f"FAIL   {rel}")
            print("    " + out.replace("\n", "\n    "))
    print(f"\n{len(files) - failed} clean, {failed} with findings, {len(files)} total")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
