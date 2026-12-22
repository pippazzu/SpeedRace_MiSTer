#!/usr/bin/env python3
"""Sheet 6's sound output: node A1.6, the LM380 and the speaker.

The specification of rtl/wheels_sndmix.v, as a fixed-point step:

- Node A1.6 (the LM380's - input, its + input grounded, U10): the 741's
  output B1.6 through 5.6K and the crash noise through 22K (node MX), loaded
  by the 5K AUDIO VOL. pot (wired as a rheostat; taken at mid travel, 2.5K)
  and the LM380's 150K input resistance. The motor's share is B1.6 x
  (1/5.6K) / G, G the sum of the four conductances; the crash's share comes
  from rtl/wheels_crash.v, which already divides by the same load.
- The LM380: gain 50 (fixed, data sheet), inverting; its output swing on
  the +12 V supply taken as +-4.5 V around its quiescent point (the data
  sheet's output swing with a 12 V supply and a speaker load), hard
  clipped. The 27 ohm and 0.1 MF (U8) are not modelled.
- The 500 MF into the speaker (taken as 8 ohm, not on the drawing): a 40 Hz
  first-order high-pass.
- The core's audio: the speaker voltage, 1 V = 4096, saturated to 16 bits.

Voltages Q24, constants Q30, products (a * k) >> 30 (floor).
"""
from __future__ import annotations

import math

FS = 57_272_727 / 128
DT = 1 / FS
Q = 1 << 24
Q30 = 1 << 30
P = dict(R_POT=2.5e3, R_IN=150e3, R_B1=5.6e3, R_MX=22e3, GAIN=50, SWING=4.5,
         F_SPK=1 / (2 * math.pi * 8 * 500e-6))


def consts(p=P):
    g = 1 / p["R_B1"] + 1 / p["R_MX"] + 1 / p["R_POT"] + 1 / p["R_IN"]
    rc = 1 / (2 * math.pi * p["F_SPK"])
    return dict(KM=int(round((1 / p["R_B1"]) / g * Q30)),
                GAIN=p["GAIN"],
                SWING=int(round(p["SWING"] * Q)),
                KHP=int(round(rc / (rc + DT) * Q30)))


def mul(a, kk):
    return (a * kk) >> 30


def run_fixed(b16_seq, crash_seq, k=None):
    """b16_seq, crash_seq: iterables of Q24 values, one per step. Yields the
    16-bit audio sample."""
    k = k or consts()
    hx = hy = 0
    for b16, cr in zip(b16_seq, crash_seq):
        a16 = mul(b16, k["KM"]) + cr
        lm = max(-k["SWING"], min(k["SWING"], -k["GAIN"] * a16))
        hy = mul(hy + lm - hx, k["KHP"])
        hx = lm
        yield max(-32768, min(32767, hy >> 12))


# --------------------------------------------------------------- test vectors
VEC_STEPS = 50_000


def vec_b16(n):
    """A deterministic input spanning +-2 V (into clipping)."""
    return ((n * 40503) & 0x3FFFFFF) - 0x2000000


def vec_crash(n):
    return ((n * 69069) & 0xFFFFFF) - 0x800000


def write_vectors(path):
    lines, s = [], 0
    out = run_fixed((vec_b16(n) for n in range(VEC_STEPS)),
                    (vec_crash(n) for n in range(VEC_STEPS)))
    for n, a in enumerate(out):
        s = (s + a) & 0xFFFFFFFF
        if n % 500 == 499:
            lines.append(f"{n} {a & 0xFFFF:04x} {s:08x}")
    path.write_text("\n".join(lines) + "\n")
    return len(lines)


if __name__ == "__main__":
    from pathlib import Path
    import sys
    if "--vectors" in sys.argv:
        p = Path(__file__).resolve().parent.parent / "tests" / "sound" / "sndmix_ref.txt"
        print("wrote", write_vectors(p), "checkpoints to", p)
    else:
        print(consts())
