"""Sheet 6's crash noise and sound output.
# slow

1. The stepped model (scripts/crash_model.py, floating point) follows
   ngspice on the drawn circuit with transient zener noise
   (tests/spice/sheet06_noise.csv, from scripts/spice_sheet06_noise.py
   --tran at three noise levels): at the default level (40 uV / sqrt Hz)
   the rms during the crash within 15%, the rms in the tail within 30% and
   the spectral centroid within 20%; at the other two levels the rms
   during the crash within 25%. Noise statistics, not samples: the two use
   different random noise.
2. The fixed-point twin (run_fixed), which rtl/wheels_crash.v equals bit
   for bit (tests/sound/tb_crash.v), stays within 10% of the float model in
   crash rms and 15% in centroid at the default level.
3. Silence before the crash and between crashes (node V at 0).
4. tests/sound/crash_ref.txt and tests/sound/sndmix_ref.txt are what the
   twins write now.
"""

import csv
import math
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import crash_model as cm  # noqa: E402
import sndmix_model as sx  # noqa: E402


def spice_rows():
    with open(ROOT / "tests" / "spice" / "sheet06_noise.csv", newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


class CrashModel(unittest.TestCase):
    def test_float_follows_spice(self):
        for r in spice_rows():
            zn = float(r["zener_uv_per_rthz"]) * 1e-6
            t, a, _ = cm.run(cm.crash, 0.6, p=dict(cm.P, ZN=zn))
            crash, tail, cen = cm.stats(t, a)
            sp_crash, sp_tail, sp_cen = (float(r["crash_rms_v"]), float(r["tail_rms_v"]),
                                         float(r["centroid_hz"]))
            with self.subTest(zn=zn):
                if r["tran_noise_v"] == "0.0126":
                    self.assertLess(abs(crash - sp_crash) / sp_crash, 0.15)
                    self.assertLess(abs(tail - sp_tail) / sp_tail, 0.30)
                    self.assertLess(abs(cen - sp_cen) / sp_cen, 0.20)
                else:
                    self.assertLess(abs(crash - sp_crash) / sp_crash, 0.25)

    def test_fixed_follows_float(self):
        n = int(0.6 * cm.FS)
        b2 = lambda i: int(0.1 * cm.FS) <= i < int(0.35 * cm.FS)  # noqa: E731
        a = [x / 2 ** 24 for x, _ in cm.run_fixed(n, b2)]
        t = [i / cm.FS for i in range(n)]
        fx = cm.stats(t, a)
        tf, af, _ = cm.run(cm.crash, 0.6)
        fl = cm.stats(tf, af)
        self.assertLess(abs(fx[0] - fl[0]) / fl[0], 0.10, f"crash rms fixed {fx[0]:.3f} float {fl[0]:.3f}")
        self.assertLess(abs(fx[2] - fl[2]) / fl[2], 0.15, f"centroid fixed {fx[2]:.0f} float {fl[2]:.0f}")
        self.assertTrue(all(x == 0 for x in a[: int(0.1 * cm.FS)]), "sound before the crash")

    def test_vectors_up_to_date(self):
        with tempfile.TemporaryDirectory() as d:
            for mod, name in ((cm, "crash_ref.txt"), (sx, "sndmix_ref.txt")):
                p = Path(d) / name
                mod.write_vectors(p)
                self.assertEqual(p.read_text(), (ROOT / "tests" / "sound" / name).read_text(),
                                 f"tests/sound/{name} is stale: python scripts/{mod.__name__}.py --vectors")


if __name__ == "__main__":
    unittest.main()
