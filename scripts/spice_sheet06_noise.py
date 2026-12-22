#!/usr/bin/env python3
"""Run ngspice on sheet 6's crash noise as drawn (second sound).

    python scripts/spice_sheet06_noise.py --op        # bias points, crash on and off
    python scripts/spice_sheet06_noise.py --ac        # gain from the zener to node MX
    python scripts/spice_sheet06_noise.py --tran      # a crash with zener noise
    python scripts/spice_sheet06_noise.py --deck      # print the transient deck

The circuit (docs/trace/SHEET_06.net, "crash noise"): the 1N5239 zener
(U12) and QN3 as the noise source at node K3; 10 MF to node M, 22K to node
J; the RC ladder LA-LB-LC-B4 from QN4's collector back to its base; QN5 and
QN6; the 0.1 MF to node MX and the 22K into the LM380's input. QN1 and QN2,
switched by B2's inverted output ([B2OUT_n], low during the 0.25 s crash
pulse), power node V (2.2K, 10 MF, 22K), which feeds QN6's collector and
base bias.

Stand-ins (not on the drawing): the 2N3394 is a generic small-signal NPN
(BF 80, the middle of the 2N3394's 55-110 range); the 1N5239 a 9.1 V zener;
the zener's noise is a white noise voltage in series with it (TRNOISE),
level `--vn` in volts RMS per sample (sample time 5 us); the LM380's input
node is a 1.71K load to ground (its 150K, the AUDIO VOL. pot at mid travel
and the 5.6K from the 741's low-impedance output, in parallel); +16 V from
sheet 11's supply.
Raw ngspice output goes to build/spice/ (not committed).
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "build" / "spice"

MODELS = """.model Q2N3394 NPN(IS=1e-14 BF=80 VAF=100 BR=4 RB=50 RC=1 CJE=12p CJC=6p TF=0.6n)
.model DZ9V1 D(BV=9.1 IBV=20m IS=1e-14 RS=5 N=1)
"""


def ngspice() -> str:
    for cand in (os.environ.get("NGSPICE"), "ngspice_con", "ngspice",
                 "C:/msys64/ucrt64/bin/ngspice_con.exe"):
        if cand and (shutil.which(cand) or Path(cand).is_file()):
            return cand
    raise SystemExit("spice_sheet06_noise: ngspice not found (set NGSPICE)")


def circuit(b2out_n: str, vn: str) -> str:
    """b2out_n: the source text for [B2OUT_n]; vn: the zener noise source."""
    return f"""V16 rail 0 16
Vb2 b2n 0 {b2out_n}
* QN1, QN2: the envelope supply, node V
Rqn1b b2n qn1b 82k
Q1 qb qn1b 0 Q2N3394
Rqn2b rail qb 22k
Q2 rail qb qe Q2N3394
Rqe qe v 2.2k
Rv v 0 22k
Cv v 0 10u
* QN3 and the zener: the noise source, node K3
Rz1 rail k3 6.8k
Rz2 k3 n 6.8k
Cn n 0 22u
Dz zb n DZ9V1
Vnz zb b3 {vn}
Q3 k3 b3 0 Q2N3394
Ck3 k3 m 10u
Rmj m j 22k
Cj j 0 0.1u
Rj j 0 33k
Rlcj lc j 22k
* the ladder and QN4
Rla la 0 2.2k
Clalb la lb 0.022u
Rlb lb 0 22k
Clblc lb lc 0.01u
Clcb4 lc b4 0.01u
Rb4 rail b4 330k
Rb4g b4 0 22k
Q4 la b4 e4 Q2N3394
Rqn4c rail la 15k
Rqn4e e4 0 470
Cqn4e e4 0 33u
* QN5
Rrail rail r2 470
Cr2 r2 0 47u
Clab5 la b5 10u
Rb5 r2 b5 47k
Rb5g b5 0 4.7k
Q5 c5 b5 e5 Q2N3394
Rqn5c r2 c5 3.3k
Rqn5e e5 0 470
Cqn5e e5 0 33u
Cqn5c c5 p 10u
* QN6, powered from node V
Rpb6 p b6 100k
Rb6 v b6 100k
Rb6g b6 0 27k
Q6 c6 b6 e6 Q2N3394
Rqn6c v c6 4.7k
Rqn6e e6 0 1k
Cqn6e e6 0 10u
Cqn6c c6 mx 0.1u
* into the LM380 input: 22K, then 1.71K to ground
Rmx mx a16 22k
Ra16 a16 0 1.71k
"""


def deck_op(crash: bool) -> str:
    return f"""* sheet 6 crash noise, bias points (crash {'on' if crash else 'off'})
{MODELS}{circuit(f'DC {0.2 if crash else 3.5}', 'DC 0')}
.control
op
print v(k3) v(n) v(b3) v(m) v(j) v(la) v(b4) v(e4) v(r2) v(b5) v(c5) v(e5) v(v) v(b6) v(c6) v(e6) v(qb) v(qe)
print @q3[ic] @q4[ic] @q5[ic] @q6[ic] @q2[ic] i(vnz)
.endc
.end
"""


def deck_ac(out: str) -> str:
    return f"""* sheet 6 crash noise, small-signal gain from the zener to the LM380 input
{MODELS}{circuit('DC 0.2', 'DC 0 AC 1')}
.control
op
ac dec 40 5 200k
wrdata {out} vdb(k3) vdb(j) vdb(la) vdb(c5) vdb(c6) vdb(a16)
.endc
.end
"""


def deck_tran(out: str, vn: float, seconds: float = 0.9) -> str:
    # B2's output: high (crash) from 0.1 s for 0.25 s; [B2OUT_n] is its inverse
    b2 = f"PWL(0 3.5 0.1 3.5 0.1001 0.2 0.35 0.2 0.3501 3.5 {seconds} 3.5)"
    return f"""* sheet 6 crash noise, one crash with zener noise
{MODELS}{circuit(b2, f'DC 0 TRNOISE({vn} 5u 0 0)')}
.options method=gear reltol=1e-3
.tran 5u {seconds} 0 5u
.control
run
wrdata {out} v(a16) v(v) v(c6) v(la) v(k3)
.endc
.end
"""


def run_deck(text: str, tag: str) -> str:
    RAW.mkdir(parents=True, exist_ok=True)
    d = RAW / f"noise_{tag}.cir"
    d.write_text(text)
    r = subprocess.run([ngspice(), "-b", d.as_posix()], capture_output=True, text=True)
    if r.returncode != 0:
        raise SystemExit(r.stdout[-2000:] + r.stderr[-2000:])
    return r.stdout


if __name__ == "__main__":
    vn = 1e-3
    for a in sys.argv:
        if a.startswith("--vn="):
            vn = float(a[5:])
    if "--op" in sys.argv:
        for crash in (False, True):
            out = run_deck(deck_op(crash), f"op{int(crash)}")
            print(f"--- crash {'on' if crash else 'off'}")
            print("\n".join(l for l in out.splitlines() if "=" in l))
    if "--ac" in sys.argv:
        out = (RAW / "noise_ac.txt").as_posix()
        run_deck(deck_ac(out), "ac")
        print("written", out)
    if "--tran" in sys.argv:
        out = (RAW / f"noise_tran_{vn:g}.txt").as_posix()
        run_deck(deck_tran(out, vn), f"tran_{vn:g}")
        print("written", out)
    if "--deck" in sys.argv:
        print(deck_tran("raw.txt", vn))
