#!/usr/bin/env python3
"""Sheet 10's analog speed generator as a stepped fixed-point model.

This is the specification of the analog half of rtl/wheels_speed.v: the
Verilog does exactly this integer arithmetic, step for step, and
tests/test_speed_model.py checks that the two agree bit for bit and that
this model follows an ngspice run of the drawn circuit
(tests/spice/, scripts/spice_sheet10.py). What the circuit does and why
the equations are what they are: docs/SHEET_10_LOGIC.md.

Two rates:
- the slow nodes (the accelerator node N1, C1's feedback capacitor, the
  100 MF / 10 MF pair Q and P, the bad-shift edge capacitor Z, D2's
  capacitor) step once per line, 455 pixels = 63.556 us;
- A2's timing capacitor B steps every pixel (139.68 ns), and so do A2's
  flip-flop and the DSPED2 comparator.

Fixed point: voltages are signed integers, 1 LSB = 2**-26 V. Rate
constants dt/(R C) and resistor ratios are Q2.30. Comparator currents are
V * G with G = 2**40 / R (ohms). Every product is rounded on its own
(mulq), in the same order as in the Verilog.

The slow step is a pipeline: at each line tick the state computed during
the previous line is committed and the next one is computed from it (the
Verilog computes it with one multiplier during the line). So a change at a
slow input reaches the slow outputs one line later.
"""
# SPDX-License-Identifier: GPL-3.0-or-later
from __future__ import annotations

from dataclasses import dataclass, field, replace

# --------------------------------------------------------------- parameters
# Drawn values (docs/trace/SHEET_10_TRACE.md); (U) = uncertain reading,
# (S) = stand-in that only the real board can settle, (D) = data sheet.
# Resistances in ohms, capacitances in pF, voltages in mV. The Verilog
# module has the same parameters with the same defaults (a test checks).
PARAMS = dict(
    R_ACC_N1=100_000, R_ACC_D=27_000, C_N1=10_000_000,
    R_N1_C2=330, R_N1_E2=33_000, R_N1_C1=470_000,
    R_C1_1=2_700_000, R_C1_6=2_700_000, R_C1_5_6=470_000, R_C1_6_T=470_000,
    C_T_X=3_300_000,            # (U5) value unreadable; stand-in 3.3 MF
    R_T_E2=10_000,
    R_C1_5_M=220_000, R_M_F1=220_000,
    R_F1_3_B=280_000,           # (U6) 280K, 270K or 220K
    R_F1_3_P=470_000,
    VR_A2=25_000,               # (S) 50K pot, the high gear speed adjustment; mid-way
    R_A2_7=270, C_A2=100_000,
    C_P_Q=10_000_000, C_Q=100_000_000,
    R_Q_F1_8=1_000_000, R_Q_F1_9=100_000, R_Q_F2=270,
    R_F1_13=6_800_000, R_F1_9_13=6_800_000,
    R_C1_5_E1=150_000, R_E1_8=470_000, R_E1_9_1=470_000, R_E1_5_1=680_000,
    R_E1_6=1_000_000,
    R_E1_6_CA=820_000,          # (U7) 820K or 220K
    R_E1_11=470_000,
    R_E1_12_LO=180_000,         # (U8) 180K or 280K
    R_E1_12_CA=220_000,
    R_E1_3=5_600_000,           # (U9)
    R_E1_3_Z=470_000,           # (U9)
    C_Z_HI=33_000,              # (U9) .033 MF
    R_E1_2=1_000_000, R_E1_2_C1=220_000,
    R_D2_7=470_000, R_D2_7_6=100_000, C_D2=4_700_000,
    RON=1_000,                  # (D) CD4016 on-resistance at 5 V
    V5_MV=5_000, V12_MV=12_000,
    VIN_MV=-230,                # (D) LM3900 input: pin 7 at -0.7 V plus one diode drop at about 1 uA
    VOH_MV=3_500, VOL_MV=-600,  # (D) LM3900 output swing on a 5 V supply
    VD_MV=350,                  # (D) 1N914 forward drop at the 1-100 uA it carries here
    VSH_MV=5_000,               # a shift line that is not grounded (2.2K pull-up)
    VCA_MV=3_500,               # (D) CASTOP high, a TTL output
    VACC_LO_MV=-700,            # accelerator released: the pot's -.7V end
    VACC_HI_MV=5_000,           # (S) accelerator floored: the pot's other end (sheet 11)
)

PIXEL_PS = 139_683              # 44/315 us, rounded to 1 ps
LINE_PX = 455
LINE_PS = LINE_PX * PIXEL_PS
FRAME_LINES = 262

VSH = 26                        # 1 LSB = 2**-26 V
QK = 30                         # Q2.30 constants
GS = 40                         # G = 2**40 / R


def rdiv(a: int, b: int) -> int:
    """a / b rounded half up, for a >= 0, b > 0 (the Verilog does the same)."""
    return (a + b // 2) // b


def sdiv(a: int, b: int) -> int:
    """Signed version: rounds the magnitude."""
    return rdiv(a, b) if a >= 0 else -rdiv(-a, b)


def mv(x: int) -> int:
    return sdiv(x << VSH, 1000)


def mulq(v: int, k: int) -> int:
    return (v * k + (1 << (QK - 1))) >> QK


def kg(dt_ps: int, r: int, c_pf: int) -> int:
    """dt / (R C) in Q2.30."""
    return rdiv(dt_ps << QK, r * c_pf)


def kr(num: int, den: int) -> int:
    """num / den in Q2.30."""
    return rdiv(num << QK, den)


def gc(r: int) -> int:
    return rdiv(1 << GS, r)


@dataclass
class Consts:
    """Everything the steps need, derived from PARAMS once (Verilog localparams)."""
    p: dict

    def __post_init__(self):
        p = self.p
        L, X = LINE_PS, PIXEL_PS
        self.V5, self.V12 = mv(p["V5_MV"]), mv(p["V12_MV"])
        self.VIN, self.VOH, self.VOL = mv(p["VIN_MV"]), mv(p["VOH_MV"]), mv(p["VOL_MV"])
        self.VD, self.VSH, self.VCA = mv(p["VD_MV"]), mv(p["VSH_MV"]), mv(p["VCA_MV"])
        self.VACC_LO, self.VACC_HI = mv(p["VACC_LO_MV"]), mv(p["VACC_HI_MV"])
        self.ACC_STEP = sdiv(self.VACC_HI - self.VACC_LO, 255)
        self.TH_HI = sdiv(2 * self.V5, 3)
        self.TH_LO = sdiv(self.V5, 3)
        ron = p["RON"]
        # C1: ratios to the feedback resistor (all 470K as drawn)
        rfb = p["R_C1_5_6"]
        self.K_A1 = kr(rfb, p["R_N1_C1"])
        self.C_B1 = sdiv((self.V5 - self.VIN) * rfb, p["R_C1_1"])
        self.C_XB = sdiv((self.V5 - self.VIN) * rfb, p["R_C1_6"])
        r_t = p["R_C1_6_T"]
        self.K_1 = kr(r_t, r_t + rfb)            # 1 / (1 + Rfb/RT)
        self.K_2 = kr(rfb, r_t + rfb)            # (Rfb/RT) / (1 + Rfb/RT)
        # N1
        c = p["C_N1"]
        self.G_N1_ACC = kg(L, p["R_ACC_N1"], c)
        self.G_N1_D = kg(L, p["R_ACC_D"], c)
        self.G_N1_C2 = kg(L, p["R_N1_C2"] + ron, c)
        self.G_N1_E2 = kg(L, p["R_N1_E2"] + ron, c)
        self.G_N1_C1 = kg(L, p["R_N1_C1"], c)
        # C1's feedback capacitor
        c = p["C_T_X"]
        self.G_C_RT = kg(L, r_t, c)
        self.G_C_10K = kg(L, p["R_T_E2"] + ron, c)
        # Q and P
        cq, cpq = p["C_Q"], p["C_P_Q"]
        self.G_Q_9 = kg(L, p["R_Q_F1_9"], cq)
        self.G_Q_P = kg(L, p["R_F1_3_P"], cq)
        self.G_Q_8 = kg(L, p["R_Q_F1_8"], cq)
        self.G_Q_F2 = kg(L, p["R_Q_F2"] + ron, cq)
        self.G_PQ_P = kg(L, p["R_F1_3_P"], cpq)
        self.K_CLQ = kr(cpq, cpq + cq)
        # Z, the bad-shift edge capacitor
        cz = p["C_Z_HI"]
        self.G_Z = kg(L, p["R_E1_3_Z"], cz)
        self.G_ZB = kg(L, p["R_E1_3_Z"] + p["R_E1_3"], cz)
        # D2
        cd = p["C_D2"]
        self.G_D2_UP = kg(L, p["R_D2_7"] + p["R_D2_7_6"], cd)
        self.G_D2_DN = kg(L, p["R_D2_7_6"], cd)
        # B, every pixel
        cb = p["C_A2"]
        self.G_B_POT = kg(X, p["VR_A2"], cb)
        self.G_B_DIS = kg(X, p["R_A2_7"], cb)
        self.G_B_F1 = kg(X, p["R_F1_3_B"], cb)
        # comparator conductances
        self.GC_F1_13 = gc(p["R_F1_13"])
        self.GC_F1_9_13 = gc(p["R_F1_9_13"])
        self.GC_Q_8 = gc(p["R_Q_F1_8"])
        self.GC_E1_13 = gc(p["R_C1_5_E1"])
        self.GC_E1_8 = gc(p["R_E1_8"])
        self.GC_E1_9_1 = gc(p["R_E1_9_1"])
        self.GC_E1_5_1 = gc(p["R_E1_5_1"])
        self.GC_E1_6 = gc(p["R_E1_6"])
        self.GC_E1_6_CA = gc(p["R_E1_6_CA"])
        self.GC_E1_11 = gc(p["R_E1_11"])
        self.GC_E1_12_LO = gc(p["R_E1_12_LO"])
        self.GC_E1_12_CA = gc(p["R_E1_12_CA"])
        self.GC_E1_3 = gc(p["R_E1_3"])
        self.GC_E1_3_Z = gc(p["R_E1_3_Z"])
        self.GC_E1_2 = gc(p["R_E1_2"])
        self.GC_E1_2_C1 = gc(p["R_E1_2_C1"])
        self.GC_F1P_LO = gc(p["R_C1_5_M"] + p["R_M_F1"])
        self.GC_F1P_HI = gc(p["R_C1_5_M"] + ron)
        self.GC_F1_B = gc(p["R_F1_3_B"])
        self.GC_F1_P = gc(p["R_F1_3_P"])
        # constant currents
        self.I_F1_13 = (self.V5 - self.VIN) * self.GC_F1_13
        self.I_E1_8 = (self.V5 - self.VIN) * self.GC_E1_8
        self.I_E1_6 = (self.V5 - self.VIN) * self.GC_E1_6
        self.I_E1_11 = (self.V5 - self.VIN) * self.GC_E1_11
        self.I_E1_3 = (self.V5 - self.VIN) * self.GC_E1_3
        self.I_E1_2 = (self.V5 - self.VIN) * self.GC_E1_2


@dataclass
class Slow:
    """The state committed at each line tick."""
    vn1: int = 0          # N1
    vc: int = 0           # C1's feedback capacitor, T minus X
    vq: int = 0           # node Q
    vpq: int = 0          # node P minus node Q
    vz: int = 0           # node Z minus the HI SHFT row
    v6: int = 0           # D2's capacitor
    vo: int = 0           # C1.5, the RPM wire (from the state before this step)
    ipx: int = 0          # DSPED2: + current minus node P's current
    f1c: int = 1          # F1.9 high
    e1c: int = 0          # E1.9
    e1a: int = 0          # E1.5, CRSH EN
    e1d: int = 0          # E1.10, E2 switch a
    e1b: int = 1          # E1.4, D2's trigger (high: not triggered)
    d2q: int = 0          # D2.3, BD SHFT


@dataclass
class Inputs:
    acc: int = 0          # accelerator position 0..255
    hi: int = 0           # HI SHFT row high (not grounded)
    lo: int = 0           # LO SHFT row high
    ca: int = 0           # CASTOP high
    vrst_n: int = 1       # /VRST


def acc_volts(k: Consts, pos: int) -> int:
    return k.VACC_LO + pos * k.ACC_STEP


def slow_step(k: Consts, s: Slow, i: Inputs) -> Slow:
    """The next slow state from the committed one (S1-S9 of the logic note)."""
    vin = k.VIN
    vacc = acc_volts(k, i.acc)
    vhi = k.VSH if i.hi else 0
    vlo = k.VSH if i.lo else 0
    vca = k.VCA if i.ca else 0
    v9 = k.VOH if s.f1c else k.VOL
    # S1: C1, the speed voltage
    d = s.vn1 - vin
    t1 = mulq(d, k.K_A1) + k.C_B1
    xp = t1 if t1 > 0 else 0
    if i.hi:
        vo = vin + mulq(xp - k.C_XB, k.K_1) - mulq(s.vc, k.K_2)
    else:
        vo = vin + xp - k.C_XB
    vo = min(max(vo, k.VOL), k.VOH)
    # S2: N1
    dn = mulq(vacc - s.vn1, k.G_N1_ACC)
    e = s.vn1 - vacc - k.VD
    if e > 0:
        dn -= mulq(e, k.G_N1_D)
    if i.ca:
        dn -= mulq(s.vn1, k.G_N1_C2)
    if s.d2q:
        dn -= mulq(s.vn1, k.G_N1_E2)
    if t1 > 0:
        dn -= mulq(d, k.G_N1_C1)
    # S3: C1's feedback capacitor
    dc = 0
    if i.hi:
        dc -= mulq(vo - vin + s.vc, k.G_C_RT)
    if s.e1d:
        dc -= mulq(s.vc, k.G_C_10K)
    # S4: Q and P
    ip = s.vq + s.vpq - vin
    dpq = -mulq(ip, k.G_PQ_P)
    dq = mulq(v9 - s.vq, k.G_Q_9) - mulq(ip, k.G_Q_P)
    if s.vq > vin:
        dq -= mulq(s.vq - vin, k.G_Q_8)
    if i.ca:
        dq -= mulq(s.vq, k.G_Q_F2)
    # S5: Z
    iz_v = vhi + s.vz - vin
    i_z = iz_v * k.GC_E1_3_Z
    if i_z + k.I_E1_3 >= 0:
        dz = -mulq(iz_v, k.G_Z)
        i_n3 = k.I_E1_3 + i_z
    else:
        dz = -mulq(vhi + s.vz - k.V5, k.G_ZB)
        i_n3 = 0
    # S6: D2's capacitor
    if s.d2q:
        dv6 = mulq(k.V5 - s.v6, k.G_D2_UP)
    else:
        dv6 = -mulq(s.v6, k.G_D2_DN)
    n = replace(s, vn1=s.vn1 + dn, vc=s.vc + dc, vq=s.vq + dq,
                vpq=s.vpq + dpq, vz=s.vz + dz, v6=s.v6 + dv6, vo=vo)
    # S7: D_P clamps node P at one diode drop below ground
    vp = n.vq + n.vpq
    if vp < -k.VD:
        delta = -k.VD - vp
        dq2 = mulq(delta, k.K_CLQ)
        n.vq += dq2
        n.vpq += delta - dq2
    # S8: the comparators
    ip_f = k.I_F1_13 + (v9 - vin) * k.GC_F1_9_13
    ip_f = ip_f if ip_f > 0 else 0
    in_f = (n.vq - vin) * k.GC_Q_8 if n.vq > vin else 0
    n.f1c = int(ip_f > in_f)
    ip_c = (vo - vin) * k.GC_E1_13 if vo > vin else 0
    n.e1c = int(ip_c > k.I_E1_8)
    v9e = k.VOH if n.e1c else k.VOL
    v5e = k.VOH if s.e1a else k.VOL
    ip_a = (v9e - vin) * k.GC_E1_9_1 + (v5e - vin) * k.GC_E1_5_1
    ip_a = ip_a if ip_a > 0 else 0
    in_a = k.I_E1_6 + (vca - vin) * k.GC_E1_6_CA
    in_a = in_a if in_a > 0 else 0
    n.e1a = int(ip_a > in_a)
    ip_d = (vlo - vin) * k.GC_E1_12_LO + (vca - vin) * k.GC_E1_12_CA
    ip_d = ip_d if ip_d > 0 else 0
    n.e1d = int(ip_d > k.I_E1_11)
    ip_b = k.I_E1_2 + (vo - vin) * k.GC_E1_2_C1
    ip_b = ip_b if ip_b > 0 else 0
    n.e1b = int(ip_b > i_n3)
    # the DSPED2 comparator's line-rate part
    ip2 = (vo - vin) * (k.GC_F1P_HI if i.hi else k.GC_F1P_LO) if vo > vin else 0
    n.ipx = ip2 - (vp_now(n) - vin) * k.GC_F1_P
    # S9: D2, the bad-shift one-shot (reset, then trigger, then threshold)
    if not i.hi:
        n.d2q = 0
    elif not n.e1b:
        n.d2q = 1
    elif n.v6 > k.TH_HI:
        n.d2q = 0
    return n


def vp_now(s: Slow) -> int:
    return s.vq + s.vpq


@dataclass
class Fast:
    vb: int = 0           # node B, A2's timing capacitor
    a2q: int = 0          # A2.3, DSPED1
    dsped2: int = 0       # F1.4


def pixel_step(k: Consts, f: Fast, s: Slow, vrst_n: int) -> Fast:
    db = mulq(k.V12 - f.vb, k.G_B_POT) - mulq(f.vb - k.VIN, k.G_B_F1)
    if not f.a2q:
        db -= mulq(f.vb, k.G_B_DIS)
    vb = f.vb + db
    if not vrst_n:
        a2q = 1
    elif vb > k.TH_HI:
        a2q = 0
    else:
        a2q = f.a2q
    dsped2 = int(s.ipx > (vb - k.VIN) * k.GC_F1_B)
    return Fast(vb, a2q, dsped2)


@dataclass
class Model:
    p: dict = field(default_factory=lambda: dict(PARAMS))

    def __post_init__(self):
        self.k = Consts(self.p)
        self.slow = Slow()
        self.pending = Slow()
        self.fast = Fast()
        self.px = 0                       # pixel within the line, 0..454

    def tick(self, i: Inputs) -> None:
        """One pixel enable. The line tick is at pixel 0."""
        if self.px == 0:
            self.slow = self.pending
            self.pending = slow_step(self.k, self.slow, i)
        self.fast = pixel_step(self.k, self.fast, self.slow, i.vrst_n)
        self.px = 0 if self.px == LINE_PX - 1 else self.px + 1


def volts(x: int) -> float:
    return x / (1 << VSH)


# --------------------------------------------------------------- scenarios
# A scenario is a list of (time in seconds, input name, value), applied at
# the first line tick at or after that time. /VRST is low for the first
# line of every 262-line frame (sheet 1), the frame starting at line 0.

def run(events, seconds, p=None, sample_lines=0, frames=False, init=None):
    """Run a scenario. Returns (samples, frame_list).

    samples: one row per `sample_lines` lines (0: none) with the slow state.
    init: a Slow state to start from (default: every capacitor at 0 V).
    frame_list: per frame, the number of pixels DSPED1 is high, the number
    of pixels from the start of the frame until DSPED2 first goes low
    (or None), and the number of pixels both are high.
    """
    m = Model(dict(PARAMS, **(p or {})))
    if init is not None:
        m.slow = m.pending = init
    ev = sorted(events)
    i = Inputs()
    total_lines = int(round(seconds * 1e12 / LINE_PS))
    samples, flist = [], []
    j = 0
    d1 = d2first = both = None
    for line in range(total_lines):
        t = line * LINE_PS * 1e-12
        while j < len(ev) and ev[j][0] <= t + 1e-15:
            setattr(i, ev[j][1], ev[j][2])
            j += 1
        fl = line % FRAME_LINES
        if fl == 0:
            if d1 is not None:
                flist.append((d1, d2first, both))
            d1, d2first, both = 0, None, 0
        i.vrst_n = 0 if fl == 0 else 1
        for x in range(LINE_PX):
            m.tick(i)
            f = m.fast
            # fast-forward: B settled, flip-flop clear, /VRST high
            if f.a2q:
                d1 += 1
            if f.a2q and f.dsped2:
                both += 1
            if d2first is None and not f.dsped2:
                d2first = fl * LINE_PX + x
            if (x < LINE_PX - 1 and not f.a2q and i.vrst_n
                    and pixel_step(m.k, f, m.slow, 1) == f):
                m.px = 0          # the rest of the line is the same
                if d2first is None and not f.dsped2:
                    d2first = fl * LINE_PX + x
                break
        if sample_lines and line % sample_lines == 0:
            s = m.slow
            samples.append((t, s, m.fast.vb))
    if d1 is not None and frames:
        flist.append((d1, d2first, both))
    return samples, flist


if __name__ == "__main__":
    import sys
    # a quick look: floor the accelerator in low gear, then shift up
    ev = [(0.0, "lo", 1), (0.0, "hi", 0), (0.1, "acc", 255),
          (2.0, "lo", 0), (2.0, "hi", 1)]
    secs = float(sys.argv[1]) if len(sys.argv) > 1 else 4.0
    smp, fr = run(ev, secs, sample_lines=1573, frames=True)
    for t, s, vb in smp:
        print(f"{t:6.3f} N1 {volts(s.vn1):6.3f} C1.5 {volts(s.vo):6.3f} "
              f"Q {volts(s.vq):6.3f} P {volts(s.vq + s.vpq):6.3f} "
              f"F1.9 {s.f1c} CRSH {s.e1a} E1.10 {s.e1d} BD {s.d2q}")
    for n, (d1, d2, both) in enumerate(fr):
        if n % 30 == 0:
            print(f"frame {n}: DSPED1 {d1} px, DSPED2 low at {d2}, both {both}")
