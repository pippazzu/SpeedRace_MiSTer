#!/usr/bin/env python3
"""Sheet 6's crash noise as a stepped model.

The specification of rtl/wheels_crash.v. The circuit and its SPICE
reference: docs/SHEET_06_SOUND.md, scripts/spice_sheet06_noise.py.

Parts of the model, from the SPICE runs of the drawn circuit:

- **Node V** (the envelope: QN2, 2.2K, 10 MF, 22K): while B2's crash pulse
  is high, QN2's emitter (14.83 V, op point) charges V through 2.2K. V is
  discharged by the 22K, the 127K bias divider of QN6 (100K + 27K) and
  QN6's emitter current: (V x 27/127 - 0.62 V) / (1K + 21.3K / 81), the
  divider's Thevenin voltage less a Vbe over the emitter resistor and the
  divider's 21.3K reflected through beta + 1 (beta 80, the stand-in model):
  1.32 mA at V = 10.75 V (SPICE: 1.29 mA), 0.1 mA at 3.5 V.
- **The zener noise** (U12): white, density ZN (V / sqrt Hz), a parameter.
  ZN = 40 uV / sqrt Hz by default, a typical 9.1 V zener at low current;
  not on the drawing. The output barely depends on it above about
  20 uV / sqrt Hz, because QN6 clips.
- **The linear chain** from the zener to QN5's collector (QN3, the RC
  ladder round QN4, QN5): SPICE's small-signal response, fitted with three
  first-order high-passes (76.9, 76.9, 411.5 Hz) and two first-order
  low-passes (411.5, 411.5 Hz), gain 70.78 dB; 0.69 dB rms error from
  20 Hz to 30 kHz. QN5's collector clips at its rails (it sits at 10.67 V
  between about 0.85 V and 15.2 V).
- **QN6** is driven by base current: QN5's swing through the 10 MF and
  100K, its emitter bypassed (1K, 10 MF). Its collector current is its DC
  current plus beta x v / 100K, never below zero, with an effective beta
  of 60 (SPICE's small-signal gain from QN5's to QN6's collector, 2.8,
  times 100K / 4.7K: part of the drive goes into the bias divider); the collector
  sits at V - 4.7K x Ic, between saturation (emitter + 0.2 V) and V. So
  large noise peaks still switch QN6 on in the tail, when its bias is
  low, and the swing shrinks with V.
- **Into the LM380's input**: 0.1 MF and 22K to node A1.6, loaded by
  1.71K (the LM380's 150K, the AUDIO VOL. pot at mid travel and the 5.6K
  from the 741): a 56 Hz high-pass and a divider of 1.71 / 23.71.

Stepped at FS (447 443 Hz), forward Euler for node V, bilinear sections
for the filters.
"""
from __future__ import annotations

import math
import random

FS = 57_272_727 / 128
DT = 1 / FS

P = dict(ZN=40e-6, VQE=14.83, R_QE=2.2e3, C_V=10e-6, R_V=22e3, R_DIV=127e3,
         IQ_D=27 / 127, VBE=0.62, RE_EFF=1e3 + 127e3 * 27 / 127 / 81, R_E6=1e3, R_C6=4.7e3,
         BETA=60, R_P_B6=100e3, C5_BIAS=10.67, C5_LO=0.85, C5_HI=15.2,
         GAIN_DB=70.78, HP=(76.9, 76.9, 411.5), LP=(411.5, 411.5),
         R_MX=22e3, R_LOAD=1.71e3, C_MX=0.1e-6)


def iq6(v, p=P):
    return max(0.0, (p["IQ_D"] * v - p["VBE"]) / p["RE_EFF"])


def hp1(fc, fs=FS):
    """First-order high-pass, bilinear: y = b0 x + b1 x1 - a1 y1."""
    k = math.tan(math.pi * fc / fs)
    b0 = 1 / (1 + k)
    return b0, -b0, (k - 1) / (k + 1)


def lp1(fc, fs=FS):
    k = math.tan(math.pi * fc / fs)
    b0 = k / (1 + k)
    return b0, b0, (k - 1) / (k + 1)


class Sec:
    def __init__(self, c):
        self.b0, self.b1, self.a1 = c
        self.x1 = self.y1 = 0.0

    def __call__(self, x):
        y = self.b0 * x + self.b1 * self.x1 - self.a1 * self.y1
        self.x1, self.y1 = x, y
        return y


def run(b2, seconds, seed=1, p=P):
    """b2: function of time, True while B2's crash pulse is high.
    Returns (t, a16 contribution in volts, V)."""
    rnd = random.Random(seed)
    sigma = p["ZN"] * math.sqrt(FS / 2)
    secs = [Sec(hp1(f)) for f in p["HP"]] + [Sec(lp1(f)) for f in p["LP"]]
    rc = p["C_MX"] * (p["R_MX"] + p["R_LOAD"])
    out_hp = Sec(hp1(1 / (2 * math.pi * rc)))
    g0 = 10 ** (p["GAIN_DB"] / 20)
    v = 0.0
    ic = 0.0
    ts, outs, vs = [], [], []
    for n in range(int(seconds * FS)):
        t = n * DT
        i_ch = (p["VQE"] - v) / p["R_QE"] if b2(t) else 0.0
        i_dis = v / p["R_V"] + v / p["R_DIV"] + ic     # QN6's collector current, last step
        v = max(0.0, v + (i_ch - i_dis) * DT / p["C_V"])
        x = rnd.gauss(0.0, sigma)
        for s in secs:
            x = s(x)
        x5 = min(p["C5_HI"] - p["C5_BIAS"], max(p["C5_LO"] - p["C5_BIAS"], g0 * x))
        ie = iq6(v, p)
        ic = max(0.0, ie - p["BETA"] * x5 / p["R_P_B6"])   # QN5 up: QN6 base current down
        lo = ie * p["R_E6"] + 0.2
        if v > lo:
            ic = min(ic, (v - lo) / p["R_C6"])               # saturated
            vc = v - p["R_C6"] * ic
        else:
            ic, vc = 0.0, v
        a16 = out_hp(vc) * p["R_LOAD"] / (p["R_MX"] + p["R_LOAD"])
        ts.append(t)
        outs.append(a16)
        vs.append(v)
    return ts, outs, vs


def stats(t, a, v=None, fs=None):
    """rms during the crash (0.15-0.33 s), rms in the tail (0.45-0.55 s),
    and the spectral centroid during the crash, as in the SPICE runs
    (a crash from 0.1 s to 0.35 s)."""
    import numpy as np
    t, a = np.asarray(t), np.asarray(a)
    def rms(t0, t1):
        x = a[(t > t0) & (t < t1)]
        return float(np.sqrt(np.mean((x - x.mean()) ** 2)))
    m = (t > 0.15) & (t < 0.33)
    x = a[m] - a[m].mean()
    tt = t[m]
    # resample uniformly (SPICE steps are not uniform) at 50 kHz
    tu = np.arange(tt[0], tt[-1], 2e-5)
    xu = np.interp(tu, tt, x)
    spec = np.abs(np.fft.rfft(xu * np.hanning(len(xu)))) ** 2
    f = np.fft.rfftfreq(len(xu), 2e-5)
    band = (f > 20) & (f < 20000)
    centroid = float((f[band] * spec[band]).sum() / spec[band].sum())
    return rms(0.15, 0.33), rms(0.45, 0.55), centroid


def crash(t):
    return 0.1 <= t < 0.35


if __name__ == "__main__" and "--vectors" not in __import__("sys").argv:
    import numpy as np
    from pathlib import Path
    raw = Path(__file__).resolve().parent.parent / "build" / "spice"
    print("zener      crash rms (V)      tail rms (V)      centroid (Hz)")
    print("density    SPICE   model      SPICE  model      SPICE  model")
    for vn in ("0.001", "0.0126", "0.1"):
        d = np.loadtxt(raw / f"noise_tran_{vn}.txt")
        s_sp = stats(d[:, 0], d[:, 1])
        zn = float(vn) / math.sqrt(1 / (2 * 5e-6))    # TRNOISE rms per 5 us sample
        t, a, v = run(crash, 0.6, p=dict(P, ZN=zn))
        s_m = stats(t, a)
        print(f"{zn*1e6:5.1f} uV  {s_sp[0]:.3f}  {s_m[0]:.3f}      {s_sp[1]:.3f}  {s_m[1]:.3f}"
              f"      {s_sp[2]:5.0f}  {s_m[2]:5.0f}")


# --------------------------------------------------------------- fixed point
# The twin of rtl/wheels_crash.v, step for step. Voltages Q24, constants
# Q30, products (a * k) >> 30 (floor). The noise: a 32-bit xorshift (13,
# 17, 5) stepped once a step; the sum of its four bytes, each signed, is
# close to Gaussian with a standard deviation of 147.8.

Q = 1 << 24
Q30 = 1 << 30
NOISE_STD = math.sqrt(4 * (256 ** 2 - 1) / 12)
SEED = 0x2545F491


def q24(v):
    return int(round(v * Q))


def k30(x):
    return int(round(x * Q30))


def consts(p=P):
    k = {}
    k["VQE"] = q24(p["VQE"])
    k["K1"] = k30(DT / (p["R_QE"] * p["C_V"]))
    k["K2"] = k30(DT / p["C_V"] * (1 / p["R_V"] + 1 / p["R_DIV"]))
    k["K3"] = k30(DT / (p["C_V"] * p["R_C6"]))
    k["KD"] = k30(p["IQ_D"] * p["R_C6"] / p["RE_EFF"])          # vre = v KD - KV
    k["KV"] = q24(p["VBE"] * p["R_C6"] / p["RE_EFF"])
    k["KLO"] = k30(p["R_E6"] / p["R_C6"])                         # lo = vre KLO + 0.2
    k["V02"] = q24(0.2)
    k["KX"] = k30(p["BETA"] * p["R_C6"] / p["R_P_B6"] / 4)        # x5 KX x 4 (KX < 1)
    k["KN"] = int(round(p["ZN"] * math.sqrt(FS / 2) * Q / NOISE_STD))
    k["G0"] = int(round(10 ** (p["GAIN_DB"] / 20) * 4096))        # Q12
    k["X5LO"] = q24(p["C5_LO"] - p["C5_BIAS"])
    k["X5HI"] = q24(p["C5_HI"] - p["C5_BIAS"])
    for i, f in enumerate(p["HP"]):
        b0, _, a1 = hp1(f)
        k[f"HB{i}"], k[f"HA{i}"] = k30(b0), k30(a1)
    for i, f in enumerate(p["LP"]):
        b0, _, a1 = lp1(f)
        k[f"LB{i}"], k[f"LA{i}"] = k30(b0), k30(a1)
    rc = p["C_MX"] * (p["R_MX"] + p["R_LOAD"])
    b0, _, a1 = hp1(1 / (2 * math.pi * rc))
    k["OB"], k["OA"] = k30(b0), k30(a1)
    k["KDIV"] = k30(p["R_LOAD"] / (p["R_MX"] + p["R_LOAD"]))
    return k


def mul(a, kk):
    return (a * kk) >> 30


def xorshift(x):
    x ^= (x << 13) & 0xFFFFFFFF
    x ^= x >> 17
    x ^= (x << 5) & 0xFFFFFFFF
    return x


def sbyte(b):
    return b - 256 if b >= 128 else b


def run_fixed(steps, b2, k=None):
    """b2: function of the step number. Yields the crash's share of node
    A1.6 (Q24) each step, and node V."""
    k = k or consts()
    rng = SEED
    v = 0
    vrc = 0                                  # QN6's collector current x 4.7K
    hx = [0] * 3
    hy = [0] * 3
    lx = [0] * 2
    ly = [0] * 2
    ox = oy = 0
    for n in range(steps):
        # node V
        dv = (mul(k["VQE"] - v, k["K1"]) if b2(n) else 0) - mul(v, k["K2"]) - mul(vrc, k["K3"])
        v = max(0, v + dv)
        # the noise and the linear chain to QN5's collector
        rng = xorshift(rng)
        nz = sum(sbyte((rng >> s) & 0xFF) for s in (0, 8, 16, 24))
        x = nz * k["KN"]
        for i in range(3):
            y = mul(x - hx[i], k[f"HB{i}"]) - mul(hy[i], k[f"HA{i}"])
            hx[i], hy[i] = x, y
            x = y
        for i in range(2):
            y = mul(x + lx[i], k[f"LB{i}"]) - mul(ly[i], k[f"LA{i}"])
            lx[i], ly[i] = x, y
            x = y
        x5 = min(k["X5HI"], max(k["X5LO"], (x * k["G0"]) >> 12))
        # QN6
        vre = max(0, mul(v, k["KD"]) - k["KV"])
        lo = mul(vre, k["KLO"]) + k["V02"]
        if v > lo:
            vrc = min(v - lo, max(0, vre - 4 * mul(x5, k["KX"])))
            vc = v - vrc
        else:
            vrc, vc = 0, v
        # into node A1.6
        y = mul(vc - ox, k["OB"]) - mul(oy, k["OA"])
        ox, oy = vc, y
        yield mul(y, k["KDIV"]), v


# --------------------------------------------------------------- test vectors
VEC_STEPS = 200_000
VEC_B2 = (20_000, 131_860)          # B2 high for 111 860 steps = 0.25 s


def vec_b2(n):
    return VEC_B2[0] <= n < VEC_B2[1]


def write_vectors(path):
    """Every 1000 steps: step, the crash's share of A1.6 (Q24), node V
    (Q24), and the running sum of A1.6 over every step so far, mod 2**32."""
    lines, s = [], 0
    for n, (a, v) in enumerate(run_fixed(VEC_STEPS, vec_b2)):
        s = (s + a) & 0xFFFFFFFF
        if n % 1000 == 999:
            lines.append(f"{n} {a & 0xFFFFFFFF:08x} {v & 0xFFFFFFFF:08x} {s:08x}")
    path.write_text("\n".join(lines) + "\n")
    return len(lines)


if __name__ == "__main__" and "--vectors" in __import__("sys").argv:
    from pathlib import Path
    p = Path(__file__).resolve().parent.parent / "tests" / "sound" / "crash_ref.txt"
    print("wrote", write_vectors(p), "checkpoints to", p)
