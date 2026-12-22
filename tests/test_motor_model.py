"""Sheet 6's motor tone.
# slow

1. The stepped model (scripts/motor_model.py, floating point) follows
   ngspice on the drawn circuit (tests/spice/sheet06_motor.csv, written by
   scripts/spice_sheet06_motor.py --write): the tone's frequency within 5%
   at six settled working points (RPM 0 to 3.5 V, BD SHFT off and on).
2. The fixed-point twin (run_fixed), which rtl/wheels_motor.v equals bit
   for bit (tests/sound/tb_motor.v), stays within 2% of the stepped model.
3. tests/sound/motor_ref.txt, the Verilog test's checkpoints, is what the
   twin writes now.
4. CASTOP silences the tone in both models.

Each run is 1.5 s, measured after 1.2 s, when the 0.047 MF has settled.
"""

import csv
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import motor_model as mm  # noqa: E402

SECONDS, T0 = 1.5, 1.2


def spice_rows():
    with open(ROOT / "tests" / "spice" / "sheet06_motor.csv", newline="", encoding="utf-8") as f:
        return [(float(r["rpm"]), int(r["bdshft"]), float(r["freq_hz"])) for r in csv.DictReader(f)]


def fixed_freq(rpm, bd):
    n = int(SECONDS * mm.FS)
    r = int(round(rpm * 1024))
    c = [b for b, _ in mm.run_fixed(n, lambda i: r, lambda i: 0, lambda i: bd)]
    k0 = int(T0 * mm.FS)
    rises = [i for i in range(k0 + 1, n) if c[i] and not c[i - 1]]
    return (len(rises) - 1) * mm.FS / (rises[-1] - rises[0])


class MotorModel(unittest.TestCase):
    def test_float_follows_spice_and_fixed_follows_float(self):
        for rpm, bd, f_spice in spice_rows():
            ts, c, y = mm.run(rpm, 0, bd, SECONDS)
            f_float, _, _ = mm.measure(ts, c, y, t0=T0)
            f_fixed = fixed_freq(rpm, bd)
            with self.subTest(rpm=rpm, bd=bd):
                self.assertLess(abs(f_float - f_spice) / f_spice, 0.05,
                                f"float {f_float:.1f} Hz against SPICE {f_spice:.1f} Hz")
                self.assertLess(abs(f_fixed - f_float) / f_float, 0.02,
                                f"fixed {f_fixed:.1f} Hz against float {f_float:.1f} Hz")

    def test_castop_silences(self):
        ts, c, y = mm.run(2.0, 1, 0, 0.3)
        self.assertEqual(len(set(c[len(c) // 2:])), 1, "float model: C1.4 toggles with CASTOP high")
        n = int(0.3 * mm.FS)
        cf = [b for b, _ in mm.run_fixed(n, lambda i: 2048, lambda i: 1, lambda i: 0)]
        self.assertEqual(len(set(cf[n // 2:])), 1, "fixed model: C1.4 toggles with CASTOP high")

    def test_vectors_up_to_date(self):
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / "motor_ref.txt"
            mm.write_vectors(p)
            self.assertEqual(p.read_text(), (ROOT / "tests" / "sound" / "motor_ref.txt").read_text(),
                             "tests/sound/motor_ref.txt is stale: python scripts/motor_model.py --vectors")


if __name__ == "__main__":
    unittest.main()
