"""The MiSTer template layout of the core.

Offline checks of the project files that Quartus and MiSTer read but no
simulation sees:

* SpeedRace.qpf names the revision SpeedRace (the RBF is SpeedRace since
  23 November 2026); SpeedRace.qsf sources sys/sys.tcl and
  files.qip; files.qip lists every rtl/wheels_*.v, Wheels.sv and
  Wheels.sdc, and every file it lists exists; sys/pll_q17.qip (which
  includes rtl/pll.qip) is there;
* the PLL is in integer mode at 57.272727 MHz, one output (docs/TIMING.md);
* CONF_STR starts with "A.SPEEDRACE;;", its status bit ranges do not overlap
  and fit in 128 bits, and every bit Wheels.sv reads from status is
  declared there;
* sys/UPSTREAM_REVISION names a full commit (scripts/check_sys.py compares
  the files, with the network, in CI);
* releases/Wheels.mra and releases/Speed Race.mra are well-formed XML,
  name rbf speedrace, and load no ROM: only the one variant byte, as
  <rom index="1">, 00 for Wheels and 01 for Speed Race;
* no other file mentions JTFRAME.
"""
import re
import subprocess
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def text(rel):
    return (ROOT / rel).read_text(encoding="utf-8", errors="replace")


class Project(unittest.TestCase):
    def test_quartus_files(self):
        self.assertRegex(text("SpeedRace.qpf"), r'PROJECT_REVISION = "SpeedRace"')
        self.assertFalse((ROOT / "Wheels.qpf").exists(), "the old revision is still there")
        qsf = text("SpeedRace.qsf")
        self.assertIn("source sys/sys.tcl", qsf)
        self.assertIn("source files.qip", qsf)
        self.assertIn("TOP_LEVEL_ENTITY sys_top", qsf)
        listed = re.findall(r"-name \w+_FILE (\S+)", text("files.qip"))
        for f in listed:
            self.assertTrue((ROOT / f).is_file(), f"files.qip lists missing {f}")
        want = sorted(p.relative_to(ROOT).as_posix()
                      for p in (ROOT / "rtl").glob("wheels_*.v"))
        for f in want + ["Wheels.sv", "Wheels.sdc"]:
            self.assertIn(f, listed)
        self.assertIn("rtl/pll.qip", text("sys/pll_q17.qip"))
        for f in ("rtl/pll.v", "rtl/pll.qip", "rtl/pll/pll_0002.v",
                  "rtl/pll/pll_0002.qip"):
            self.assertTrue((ROOT / f).is_file(), f)

    def test_pll(self):
        v = text("rtl/pll/pll_0002.v")
        self.assertIn('.fractional_vco_multiplier("false")', v)
        self.assertIn('.reference_clock_frequency("50.0 MHz")', v)
        self.assertIn(".number_of_clocks(1)", v)
        self.assertIn('.output_clock_frequency0("57.272727 MHz")', v)
        self.assertIn('value="57.272727"', text("rtl/pll.v"))

    def test_conf_str(self):
        sv = text("Wheels.sv")
        body = sv[sv.index("localparam CONF_STR"):]
        body = body[:body.index("};")]
        entries = "".join(re.findall(r'"([^"]*)"', body))
        self.assertTrue(entries.startswith("A.SPEEDRACE;;"))
        used = set()
        for hi, lo in re.findall(r"O\[(\d+)(?::(\d+))?\]", entries):
            hi, lo = int(hi), int(lo or hi)
            bits = set(range(lo, hi + 1))
            self.assertFalse(bits & used, f"status bits {hi}:{lo} overlap")
            self.assertLess(hi, 128)
            used |= bits
        self.assertNotIn(0, used, "status[0] is the framework's reset bit")
        read = set()
        for hi, lo in re.findall(r"status\[(\d+)(?::(\d+))?\]", sv):
            if int(hi) == 127:
                continue    # the unused-signal bundle
            read |= set(range(int(lo or hi), int(hi) + 1))
        read.discard(0)
        self.assertTrue(read <= used, f"status bits read but not in CONF_STR: {read - used}")

    def test_sys_pinned(self):
        rev = text("sys/UPSTREAM_REVISION")
        self.assertRegex(rev, r"(?m)^repository https://github.com/MiSTer-devel/Template_MiSTer$")
        self.assertRegex(rev, r"(?m)^commit [0-9a-f]{40}$")

    def test_mra(self):
        for mra, byte in (("releases/Wheels.mra", "00"), ("releases/Speed Race.mra", "01")):
            root = ET.fromstring(text(mra))
            self.assertEqual(root.tag, "misterromdescription")
            self.assertEqual(root.findtext("rbf"), "speedrace")
            self.assertEqual(root.findtext("rotation"), "vertical (cw)")
            roms = root.findall("rom")
            self.assertEqual([r.get("index") for r in roms], ["1"], mra)
            parts = list(roms[0])
            self.assertEqual([(p.tag, p.text, dict(p.attrib)) for p in parts],
                             [("part", byte, {})], f"{mra}: the variant byte only")

    def test_no_jtframe_left(self):
        files = subprocess.run(["git", "ls-files", "-co", "--exclude-standard"],
                               cwd=ROOT, capture_output=True, text=True,
                               check=True).stdout.split("\n")
        allowed = ("tests/test_project.py",)
        hits = []
        for f in files:
            if not f or f.startswith(allowed) or not (ROOT / f).is_file():
                continue
            if re.search(r"jtframe|jtcore", text(f), re.I):
                hits.append(f)
        self.assertEqual(hits, [], "JTFRAME is still mentioned")


if __name__ == "__main__":
    unittest.main()
