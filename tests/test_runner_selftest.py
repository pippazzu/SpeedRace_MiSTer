"""Runner self-test: checks scripts/run_tests.py itself, not Wheels circuitry.

Above all it checks that the runner never reports a pass it did not see:
a testbench with no PASS line, with a FAIL line, or with a non-zero exit
must be a failure.
"""

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import run_tests  # noqa: E402


class Verdict(unittest.TestCase):
    def test_pass_line_and_exit_zero_passes(self):
        self.assertEqual(run_tests.verilog_verdict(0, "PASS all good\n"), (True, ""))

    def test_silent_testbench_fails(self):
        ok, why = run_tests.verilog_verdict(0, "")
        self.assertFalse(ok)
        self.assertIn("no PASS", why)

    def test_fail_line_wins_over_pass_line(self):
        ok, _ = run_tests.verilog_verdict(0, "PASS part 1\nFAIL part 2\n")
        self.assertFalse(ok)

    def test_error_and_fatal_fail(self):
        self.assertFalse(run_tests.verilog_verdict(0, "PASS\nERROR: x\n")[0])
        self.assertFalse(run_tests.verilog_verdict(0, "PASS\nFATAL: y\n")[0])

    def test_nonzero_exit_fails_even_with_pass(self):
        ok, why = run_tests.verilog_verdict(1, "PASS\n")
        self.assertFalse(ok)
        self.assertIn("exit code 1", why)


class Discovery(unittest.TestCase):
    def test_header_parsing(self):
        with tempfile.TemporaryDirectory() as d:
            tb = Path(d) / "tb_example.v"
            tb.write_text(
                "// sources: a.v  b/c.v\n"
                "// top: tb_other\n"
                "// flags: -DFOO\n"
                "// slow\n"
                "module tb_other; endmodule\n",
                encoding="utf-8",
            )
            py = Path(d) / "test_example.py"
            py.write_text("# slow\nprint('x')\n", encoding="utf-8")
            tests = {t.name: t for t in run_tests.discover(Path(d))}
        t = tests["tb_example"]
        self.assertEqual(t.kind, "verilog")
        self.assertEqual(t.sources, ["a.v", "b/c.v"])
        self.assertEqual(t.top, "tb_other")
        self.assertEqual(t.flags, ["-DFOO"])
        self.assertTrue(t.slow)
        self.assertTrue(tests["test_example"].slow)

    def test_finds_its_own_selftests(self):
        names = {t.name for t in run_tests.discover()}
        self.assertIn("tb_runner_selftest", names)
        self.assertIn("test_runner_selftest", names)

    def test_select_unknown_name_is_reported(self):
        tests = run_tests.discover()
        chosen, unknown = run_tests.select(tests, ["tb_runner_selftest", "nope"])
        self.assertEqual([t.name for t in chosen], ["tb_runner_selftest"])
        self.assertEqual(unknown, ["nope"])


if __name__ == "__main__":
    unittest.main()
