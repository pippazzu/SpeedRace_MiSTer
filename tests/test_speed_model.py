"""Sheet 10's analog model.

1. rtl/wheels_speed.v has the parameters of scripts/speed_model.py, with
   the same defaults.
2. The Verilog equals the Python model bit for bit: every committed slow
   state, node B at the end of each line and the number of DSPED1 and
   DSPED2 pixels in each line, over 12000 lines (0.76 s) of a scenario that
   floors the pedal, stops the car (CASTOP), shifts up too early (bad
   shift), shifts down, eases off and shifts up again. Needs Icarus Verilog.
3. The Python model follows ngspice on the drawn circuit
   (tests/spice/, written by scripts/spice_sheet10.py): the slow nodes
   every 10 ms over 6 s and 4.5 s, the edges of the logic outputs, and the
   DSPED1 / DSPED2 widths at twelve constant speeds in both gears.

The tolerances are in the asserts and in docs/SHEET_10_LOGIC.md.
"""

import csv
import json
import re
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import run_tests  # noqa: E402
import speed_model as sm  # noqa: E402
import spice_sheet10 as sp  # noqa: E402

SPICE = ROOT / "tests" / "spice"
BUILD = ROOT / "build" / "tests"


def read_csv(path):
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def scenario_inputs(lines):
    """Per line: (acc, hi, lo, ca)."""
    out = []
    for n in range(lines):
        acc = 255 if n >= 20 else 0
        if 9000 <= n < 9400:
            acc = 40
        hi = 1 if (3000 <= n < 4500 or n >= 11000) else 0
        lo = 1 - hi
        ca = 1 if 1500 <= n < 1900 else 0
        out.append((acc, hi, lo, ca))
    return out


def model_lines(stim):
    """The Python model, per line, as the harness prints it."""
    m = sm.Model()
    rows = []
    for n, (acc, hi, lo, ca) in enumerate(stim):
        i = sm.Inputs(acc=acc, hi=hi, lo=lo, ca=ca,
                      vrst_n=0 if n % sm.FRAME_LINES == 0 else 1)
        n1 = n2 = 0
        x = 0
        while x < sm.LINE_PX:
            m.tick(i)
            f = m.fast
            n1 += f.a2q
            n2 += f.dsped2
            x += 1
            if (x < sm.LINE_PX and not f.a2q and i.vrst_n
                    and sm.pixel_step(m.k, f, m.slow, 1) == f):
                rest = sm.LINE_PX - x
                n2 += rest * f.dsped2
                m.px = 0
                x = sm.LINE_PX
        s = m.slow
        rows.append([n, s.vn1, s.vc, s.vq, s.vpq, s.vz, s.v6, s.vo, s.ipx,
                     s.f1c, s.e1c, s.e1a, s.e1d, s.e1b, s.d2q, m.fast.vb, n1, n2])
    return rows


class Parameters(unittest.TestCase):
    def test_verilog_defaults_are_the_models(self):
        text = (ROOT / "rtl" / "wheels_speed.v").read_text(encoding="utf-8")
        head = text.split(")(", 1)[0]
        found = {}
        for ln in head.splitlines():
            if "parameter integer" in ln:
                found.update(re.findall(r"\b([A-Z][A-Z0-9_]*)\s*=\s*(-?\d+)",
                                        ln.split("//")[0]))
        self.assertEqual(set(found), set(sm.PARAMS))
        for k, v in sm.PARAMS.items():
            self.assertEqual(int(found[k]), v, k)


class VerilogEqualsModel(unittest.TestCase):
    LINES = 12000

    def test_bit_exact(self):
        iverilog, vvp, why = run_tests.find_icarus()
        self.assertIsNotNone(iverilog, f"Icarus Verilog: {why}")
        BUILD.mkdir(parents=True, exist_ok=True)
        stim = scenario_inputs(self.LINES)
        (BUILD / "speed_stim.hex").write_text(
            "".join(f"{(a << 3) | (h << 2) | (lo << 1) | c:04x}\n"
                    for a, h, lo, c in stim))
        exe = BUILD / "speed_dump.vvp"
        r = subprocess.run([str(iverilog), "-g2012", "-o", str(exe),
                            "rtl/wheels_speed.v", "tests/speed/speed_dump.v"],
                           cwd=ROOT, capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        r = subprocess.run([str(vvp), str(exe), f"+LINES={self.LINES}"],
                           cwd=ROOT, capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        got = [[int(w) for w in ln.split()[1:]]
               for ln in r.stdout.splitlines() if ln.startswith("L ")]
        want = model_lines(stim)
        self.assertEqual(len(got), self.LINES)
        names = ["line", "vn1", "vc", "vq", "vpq", "vz", "v6", "vo", "ipx",
                 "f1c", "e1c", "e1a", "e1d", "e1b", "d2q", "vb", "dsped1_px",
                 "dsped2_px"]
        for g, w in zip(got, want):
            if g != w:
                diff = [f"{n}: verilog {a} model {b}"
                        for n, a, b in zip(names, g, w) if a != b]
                self.fail(f"line {w[0]} differs: " + "; ".join(diff))
        # the scenario reaches what it is meant to
        self.assertTrue(any(w[14] for w in want), "no bad shift")
        self.assertTrue(any(w[11] for w in want), "CRSH EN never high")
        print(f"PASS verilog = model over {self.LINES} lines")


def model_logic(s):
    return {"f19": s.f1c, "crshen": s.e1a, "e1d_o": s.e1d, "e14": s.e1b,
            "bd": s.d2q}


class ModelFollowsSpice(unittest.TestCase):
    # largest difference allowed, volts
    TOL = {"n1": 0.08, "c1o": 0.08, "q": 0.06, "p": 0.06, "d2c": 0.03}
    # largest difference allowed in an edge time, seconds
    EDGE_TOL = {"f19": 0.25, "crshen": 0.03, "e1d_o": 0.002, "e14": 0.003,
                "bd": 0.03}

    def test_slow_nodes_and_edges(self):
        events = json.loads((SPICE / "sheet10_events.json").read_text())
        for name, secs, ev in sp.LONG:
            rows = read_csv(SPICE / f"sheet10_{name}.csv")
            smp, _ = sm.run(ev, secs, sample_lines=1)
            worst = {}
            for r in rows:
                t = float(r["t"])
                line = int(round(t / sp.LINE_S))
                if line >= len(smp):
                    continue
                s = smp[line][1]
                mod = {"n1": s.vn1, "c1o": s.vo, "q": s.vq,
                       "p": s.vq + s.vpq, "d2c": s.v6}
                for k, v in mod.items():
                    d = abs(sm.volts(v) - int(r[k + "_mV"]) / 1000)
                    worst[k] = max(worst.get(k, 0), d)
            for k, tol in self.TOL.items():
                self.assertLessEqual(worst[k], tol, f"{name} {k}")
            # edges of the logic outputs
            medges = {k: [] for k in self.EDGE_TOL}
            prev = None
            for t, s, _ in smp:
                lv = model_logic(s)
                if t < 0.005:       # power-up settling (SPICE starts settled)
                    prev = lv
                    continue
                if prev:
                    for k in medges:
                        if lv[k] != prev[k]:
                            medges[k].append((t, lv[k]))
                prev = lv
            for k, tol in self.EDGE_TOL.items():
                se = events[name][k]
                self.assertEqual([v for _, v in medges[k]], [v for _, v in se],
                                 f"{name} {k}: model {medges[k]} spice {se}")
                for (tm, _), (ts, _) in zip(medges[k], se):
                    self.assertLessEqual(abs(tm - ts), tol,
                                         f"{name} {k}: model {tm:.4f} s, spice {ts:.4f} s")
            print(f"PASS {name}: worst " +
                  ", ".join(f"{k} {v * 1000:.0f} mV" for k, v in worst.items()))

    def test_dsped_widths(self):
        rows = read_csv(SPICE / "sheet10_frames.csv")
        px_us = sm.PIXEL_PS * 1e-6
        vin = sm.PARAMS["VIN_MV"]
        worst1 = worst2 = 0.0
        for name, v, hi in sp.FRAMES:
            sr = [r for r in rows if r["run"] == name]
            pos = int(sr[0]["acc_pos"])
            vn1 = sm.mv(round(v * 1000))
            init = sm.Slow(vn1=vn1, vc=(sm.mv(vin) - vn1) if hi else 0,
                           vz=sm.mv(vin) - (sm.mv(sm.PARAMS["VSH_MV"]) if hi else 0))
            ev = [(0.0, "acc", pos), (0.0, "hi", hi), (0.0, "lo", 1 - hi)]
            _, fr = sm.run(ev, sp.FRAME_RUN_S, init=init, frames=True)
            for r in sr:
                f = int(r["frame"])
                if f == 0 or f >= len(fr):
                    continue        # frame 0 starts from power-up levels
                d1, d2, both = fr[f]
                s1 = float(r["dsped1_us"])
                worst1 = max(worst1, abs(d1 * px_us - s1) / s1)
                self.assertLessEqual(abs(d1 * px_us - s1), 0.01 * s1, name)
                sb = float(r["both_us"])
                err = abs(both * px_us - sb)
                worst2 = max(worst2, err / max(sb, 100.0))
                self.assertLessEqual(err, max(5.0, 0.05 * sb),
                                     f"{name} frame {f}: model {both * px_us:.1f} us, "
                                     f"spice {sb:.1f} us")
        print(f"PASS DSPED widths: DSPED1 within {worst1 * 100:.2f} %, "
              f"DSPED1 and DSPED2 within {worst2 * 100:.2f} %")


if __name__ == "__main__":
    unittest.main()
