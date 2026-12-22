#!/usr/bin/env python3
"""Simulate the whole core inside the MiSTer framework with Verilator.

Builds tests/emu/tb_emu.sv (the emu module of Wheels.sv with the real
sys/hps_io.sv and sys/arcade_video.v chain) with ``verilator --binary
--timing`` into build/emu/, runs it and judges it like run_tests.py
judges a testbench: exit 0, a line starting with PASS, and no FAIL, ERROR
or FATAL line. Icarus cannot read the framework's hps_io.sv and
video_mixer.sv, so this is not one of run_tests.py's testbenches.

It needs Verilator 5 with a C++ compiler and make (CI: Ubuntu's packages).
Exit codes: 0 pass, 1 fail (including a failed build), 3 skipped because
Verilator was not found (with --require, that is exit 1).

MSYS2's Verilator may need -CFLAGS -D_GLIBCXX_ASSERTIONS and its usr/bin on
PATH to link (docs/TESTING.md); CI runs this on Ubuntu.

Usage:
    python scripts/sim_emu.py [--require]
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import lint  # noqa: E402
import run_tests  # noqa: E402

OUT = ROOT / "build" / "emu"
MIXER = ROOT / "build" / "lint" / "video_mixer.sv"


def mixer_copy() -> None:
    """sys/video_mixer.sv for the simulation, with its R_in, G_in and B_in
    declared outside the unnamed generate block. Quartus lets the gamma
    instance below see them there; Verilator does not, and makes undriven
    one-bit wires of them, so the simulated picture would be black. Only
    the branch this core uses (GAMMA, 4 bits a colour) is kept."""
    t = (lint.SYS / "video_mixer.sv").read_text(encoding="utf-8").replace("\r\n", "\n")
    start = t.index("generate\n\tif(GAMMA && HALF_DEPTH) begin")
    end = t.index("endgenerate", start) + len("endgenerate")
    wires = "\n".join(f"wire [7:0] {c}_in = frz ? 8'd0 : {{{c},{c}}};" for c in "RGB")
    MIXER.parent.mkdir(parents=True, exist_ok=True)
    MIXER.write_text(t[:start] + wires + t[end:], encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--require", action="store_true",
                    help="treat a missing Verilator as a failure")
    args = ap.parse_args(argv)
    verilator = shutil.which("verilator")
    if not verilator:
        print("SIM SKIPPED: verilator not found on PATH")
        return 1 if args.require else 3
    if OUT.exists():
        shutil.rmtree(OUT)
    sources = [s for s in lint.emu_sources() if not s.endswith("video_mixer.sv")]
    mixer_copy()
    cmd = [verilator, "--binary", "--timing", "-Wno-fatal", "-Wno-lint",
           "-Wno-style", "-Wno-PROCASSWIRE", "-Wno-BLKANDNBLK",
           "+define+PLL_SIM_CLOCK", "+define+MISTER_FB=1",
           "--top-module", "tb_emu",
           "-Mdir", str(OUT), f"-I{lint.EMU_STUBS}", f"-I{ROOT}",
           f"-I{lint.SYS}", f"-I{lint.HDL}", "-y", str(lint.HDL),
           "-y", str(lint.SYS),
           str(ROOT / "tests" / "emu" / "tb_emu.sv"), str(lint.EMU),
           *sources, str(MIXER)]
    b = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    if b.returncode != 0:
        print((b.stdout + b.stderr)[-4000:])
        print("FAIL tb_emu: Verilator build failed")
        return 1
    r = subprocess.run([str(OUT / "Vtb_emu")], cwd=ROOT,
                       capture_output=True, text=True, timeout=1800)
    out = r.stdout + r.stderr
    print(out.strip())
    ok, why = run_tests.verilog_verdict(r.returncode, out)
    if not ok:
        print(f"FAIL tb_emu: {why}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
