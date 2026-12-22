#!/usr/bin/env python3
"""Sheet 6's motor tone as a stepped model.

The specification of rtl/wheels_motor.v. The circuit and its SPICE
reference: docs/SHEET_06_SOUND.md, scripts/spice_sheet06_motor.py.

LM3900 amplifiers: each input takes the sum of its resistor currents,
never less than zero. A - input sits at VIN (-0.23 V): it is the base of
the gain transistor. A + input is the current mirror's diode, whose voltage
follows its current; it is taken as a constant for each working point (the
1N-style diode of sheet 10's model at those currents, IS = 4e-14): C1c's +
input -0.188 V at RPM 0 rising 0.0126 V per volt of RPM (15 to 88 uA);
C1b's -0.173 V with its output high, -0.201 V low; C1d's -0.247 V high,
-0.263 V low. A comparator's output is VOH or VOL as its + current exceeds
its - current. The integrator C1c moves its output by (I+ - I-) / C; its
output stays between VOL and VOH.

States (volts): C1c's output (the ramp), node T (C1d's timing capacitor),
U (the 0.047 MF from C2.11 to node T), the Sallen-Key's two capacitors;
comparator states for C1b and C1d. Stepped at FS (447 443 Hz: the core's
57.272727 MHz divided by 128) with forward Euler, except the Sallen-Key,
which is the bilinear transform of its transfer function (its 110 pF and
33K make a 3.6 us time constant, shorter than the step).

Outputs per step: C1.4 (the comparator) and B1.6 (the filter's output).
"""
from __future__ import annotations

import math

FS = 57_272_727 / 128
DT = 1 / FS

VIN, VOH, VOL, V5 = -0.23, 3.5, -0.6, 5.0
RON = 1000.0
P = dict(C_SK2=110e-12)   # the 110 pF is U7


def sk_biquad(fs=FS, c2=None):
    """Sallen-Key low-pass (unity gain) from node D's Thevenin source."""
    c2 = P["C_SK2"] if c2 is None else c2
    rs = 2700 * 270 / 2970            # node D's source resistance
    r1, r2, c1 = 33e3 + rs, 33e3, 0.1e-6
    a2, a1 = r1 * r2 * c1 * c2, c2 * (r1 + r2)   # H = 1 / (a2 s^2 + a1 s + 1)
    k = 2 * fs
    d0 = a2 * k * k + a1 * k + 1
    b = [1 / d0, 2 / d0, 1 / d0]
    a = [1.0, (2 - 2 * a2 * k * k) / d0, (a2 * k * k - a1 * k + 1) / d0]
    return b, a


def run(rpm, castop=0, bdshft=0, seconds=0.4, record=True):
    """Constant inputs (functions of time also accepted). Returns (t, c14, b16)."""
    rpm_f = rpm if callable(rpm) else (lambda t: rpm)
    ca_f = castop if callable(castop) else (lambda t: castop)
    bd_f = bdshft if callable(bdshft) else (lambda t: bdshft)
    b, a = sk_biquad()
    vo9, vt, u = 0.0, 0.0, 0.0
    c1b, c1d = False, False
    x1 = x2 = y1 = y2 = 0.0
    n = int(seconds * FS)
    ts, c14s, b16s = [], [], []
    vth_c2 = lambda r: (V5 * 47e3 + r * 470e3) / 517e3      # noqa: E731
    rth_c2 = 470e3 * 47e3 / 517e3 + RON
    for i in range(n):
        t = i * DT
        r, ca, bd = rpm_f(t), ca_f(t), bd_f(t)
        vca = 3.5 if ca else 0.0
        vo4 = VOH if c1b else VOL
        vo10 = VOH if c1d else VOL
        # node W (C2.11): through 5.6M to C1.8, and a second 5.6M via C2d
        rw = 5.6e6 / 2 if bd else 5.6e6
        vw = vt - u
        iw = (vw - VIN) / rw
        # C1d: relaxation oscillator
        vp12 = -0.247 if c1d else -0.263
        i12 = max(0.0, (V5 - vp12) / 5.6e6 + (vo10 - vp12) / 5.6e6)
        i11 = max(0.0, (vt - VIN) / 1.8e6)
        # C1c: integrator
        vp13 = -0.188 + 0.0126 * r
        i13 = max(0.0, (vth_c2(r) - vp13) / rth_c2) if c1b else 0.0
        i8 = max(0.0, (V5 - VIN) / 6.8e6 + (r - VIN) / 680e3 + iw)
        # C1b: comparator
        vp2 = -0.173 if c1b else -0.201
        i2 = max(0.0, (V5 - vp2) / 470e3 + (vo4 - vp2) / 220e3)
        i3 = max(0.0, (vo9 - VIN) / 100e3 + (vca - VIN) / 100e3)
        # state updates
        vo9 = min(VOH, max(VOL, vo9 + (i13 - i8) * DT / 0.01e-6))
        dvt = ((vo10 - vt) / 120e3 - (vt - VIN) / 1.8e6 - iw) / 0.1e-6
        du = iw / 0.047e-6
        vt += dvt * DT
        u += du * DT
        c1b = i2 > i3
        c1d = i12 > i11
        # node D and the Sallen-Key
        x0 = (VOH if c1b else VOL) * 270 / 2970
        y0 = b[0] * x0 + b[1] * x1 + b[2] * x2 - a[1] * y1 - a[2] * y2
        x2, x1, y2, y1 = x1, x0, y1, y0
        if record:
            ts.append(t)
            c14s.append(VOH if c1b else VOL)
            b16s.append(y0)
    return ts, c14s, b16s


def measure(ts, c, y, t0=0.15):
    k0 = next(i for i, t in enumerate(ts) if t >= t0)
    mid = (VOH + VOL) / 2
    rises = [ts[i] for i in range(k0 + 1, len(c)) if c[i - 1] < mid <= c[i]]
    if len(rises) < 3:
        return None, None, max(y[k0:]) - min(y[k0:])
    f = (len(rises) - 1) / (rises[-1] - rises[0])
    duty = sum(1 for x in c[k0:] if x > mid) / (len(c) - k0)
    return f, duty, max(y[k0:]) - min(y[k0:])


if __name__ == "__main__" and "--vectors" not in __import__("sys").argv:
    print("RPM V  CASTOP BDSHFT   f (Hz)   duty   B1.6 p-p (V)")
    for rpm in (0.0, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5):
        for ca, bd in ((0, 0), (1, 0), (0, 1)):
            if (ca or bd) and rpm not in (0.0, 2.0):
                continue
            f, duty, pp = measure(*run(rpm, ca, bd))
            fs = f"{f:8.1f}" if f else "    none"
            ds = f"{duty:5.2f}" if duty else "  -  "
            print(f"{rpm:5.1f}  {ca:5d} {bd:6d}  {fs}  {ds}   {pp:6.3f}")


# --------------------------------------------------------------- fixed point
# The twin of rtl/wheels_motor.v, step for step. Voltages are Q24 (1 V =
# 2**24), rate constants and filter coefficients Q30; every product is
# (a * k) >> 30 with an arithmetic (floor) shift. The RPM input is sheet
# 10's C1_pin5_RPM, 1 LSB = 1/1024 V. The output is the filter's output,
# B1.6, in Q24; the LM380 and the speaker's 500 MF are in
# rtl/wheels_sndmix.v.

Q = 1 << 24
Q30 = 1 << 30


def q24(v):
    return int(round(v * Q))


def k30(x):
    return int(round(x * Q30))


def consts(c_sk2=None):
    """Integer constants of the fixed-point step (also written into the Verilog)."""
    c10, ct, cc = 0.01e-6, 0.1e-6, 0.047e-6
    rth = 470e3 * 47e3 / 517e3 + RON
    k = {}
    k["VIN"] = q24(VIN)
    k["VOH"], k["VOL"] = q24(VOH), q24(VOL)
    # integrator: i8 = K8C + (r - VIN) K8R + (vw - VIN) KW8 ; i13 = (A13 + r KB13) KUP
    k["K8C"] = q24((V5 - VIN) / 6.8e6 * DT / c10)
    k["K8R"] = k30(DT / (680e3 * c10))
    k["KW8"] = k30(DT / (5.6e6 * c10))
    k["KW8_BD"] = k30(DT / (2.8e6 * c10))
    k["A13"] = q24(V5 * 47e3 / 517e3 + 0.188)
    k["KB13"] = k30(470e3 / 517e3 - 0.0126)
    k["KUP"] = k30(DT / (rth * c10))
    # node T and the 0.047 MF
    k["KT1"] = k30(DT / (120e3 * ct))
    k["KT2"] = k30(DT / (1.8e6 * ct))
    k["KTW"] = k30(DT / (5.6e6 * ct))
    k["KTW_BD"] = k30(DT / (2.8e6 * ct))
    k["KU"] = k30(DT / (5.6e6 * cc))
    k["KU_BD"] = k30(DT / (2.8e6 * cc))
    # comparator thresholds on vo9 (C1b) and vt (C1d)
    def i2(hi):
        vp = -0.173 if hi else -0.201
        return (V5 - vp) / 470e3 + ((VOH if hi else VOL) - vp) / 220e3
    def i12(hi):
        vp = -0.247 if hi else -0.263
        return (V5 - vp) / 5.6e6 + ((VOH if hi else VOL) - vp) / 5.6e6
    for hi in (0, 1):
        for ca in (0, 1):
            vca = 3.5 if ca else 0.0
            k[f"THB{hi}{ca}"] = q24(VIN + 100e3 * i2(hi) - (vca - VIN))
        k[f"THD{hi}"] = q24(VIN + 1.8e6 * i12(hi))
    k["XH"], k["XL"] = q24(VOH * 270 / 2970), q24(VOL * 270 / 2970)
    b, a = sk_biquad(c2=c_sk2)
    k["B0"], k["B1"], k["B2"] = (k30(x) for x in b)
    k["A1"], k["A2"] = k30(a[1]), k30(a[2])
    return k


def mul(a, kk):
    return (a * kk) >> 30


def run_fixed(steps, rpm_q10, castop, bdshft, k=None):
    """rpm_q10, castop, bdshft: functions of the step number. Yields (c1b, B1.6 in Q24)."""
    k = k or consts()
    vo9 = vt = u = 0
    c1b = c1d = 0
    x1 = x2 = y1 = y2 = 0
    for n in range(steps):
        r, ca, bd = rpm_q10(n), castop(n), bdshft(n)
        vw = vt - u
        dw = vw - k["VIN"]
        m1 = mul(dw, k["KW8_BD"] if bd else k["KW8"])
        m2 = mul((r << 14) - k["VIN"], k["K8R"])
        i8 = max(0, k["K8C"] + m2 + m1)
        m3 = mul(r << 14, k["KB13"])
        m4 = mul(k["A13"] + m3, k["KUP"])
        i13 = max(0, m4) if c1b else 0
        vo9n = min(k["VOH"], max(k["VOL"], vo9 + i13 - i8))
        vo10 = k["VOH"] if c1d else k["VOL"]
        m5 = mul(vo10 - vt, k["KT1"])
        m6 = mul(vt - k["VIN"], k["KT2"])
        m7 = mul(dw, k["KTW_BD"] if bd else k["KTW"])
        vtn = vt + m5 - m6 - m7
        m8 = mul(dw, k["KU_BD"] if bd else k["KU"])
        un = u + m8
        c1bn = 1 if vo9n < k[f"THB{c1b}{1 if ca else 0}"] else 0
        c1dn = 1 if vtn < k[f"THD{c1d}"] else 0
        x0 = k["XH"] if c1bn else k["XL"]
        acc = (k["B0"] * x0 + k["B1"] * x1 + k["B2"] * x2
               - k["A1"] * y1 - k["A2"] * y2)
        y0 = acc >> 30
        vo9, vt, u, c1b, c1d = vo9n, vtn, un, c1bn, c1dn
        x2, x1, y2, y1 = x1, x0, y1, y0
        yield c1b, y0


# --------------------------------------------------------------- test vectors
# The scenario of tests/sound/tb_motor.v, by step number.
VEC_STEPS = 160_000


def vec_rpm(n):
    return 0 if n < 40_000 else 1024 if n < 80_000 else 3584


def vec_ca(n):
    return 1 if 100_000 <= n < 120_000 else 0


def vec_bd(n):
    return 1 if 130_000 <= n < 160_000 else 0


def write_vectors(path):
    """Every 1000 steps: step, B1.6 (Q24), C1.4, and the running sum of
    (B1.6 + 65536 * C1.4) over every step so far, modulo 2**32."""
    lines, s = [], 0
    for n, (c, out) in enumerate(run_fixed(VEC_STEPS, vec_rpm, vec_ca, vec_bd)):
        s = (s + out + 65536 * c) & 0xFFFFFFFF
        if n % 1000 == 999:
            lines.append(f"{n} {out & 0xFFFFFFFF:08x} {c} {s:08x}")
    path.write_text("\n".join(lines) + "\n")
    return len(lines)


if __name__ == "__main__" and "--vectors" in __import__("sys").argv:
    from pathlib import Path
    p = Path(__file__).resolve().parent.parent / "tests" / "sound" / "motor_ref.txt"
    print("wrote", write_vectors(p), "checkpoints to", p)
