"""Unit tests of scripts/net2v.py: the netlist checks, the wire
names of docs/NET_NAMES.md, and the generated reference of sheet 1.

Several netlists here are deliberately wrong and must be refused, above
all a pin that is on no gate of its package.
"""

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import net2v  # noqa: E402


def build(*sheets):
    """Build from netlist texts (sheet 1, 2, ...) in a temporary directory."""
    with tempfile.TemporaryDirectory() as d:
        for i, text in enumerate(sheets, 1):
            (Path(d) / f"SHEET_{i:02d}.net").write_text(text, encoding="utf-8")
        return net2v.build(Path(d))


def names(text):
    sheets, _ = build(text)
    return {(pos, pin): e for net in sheets[1].nets
            for (pos, pin), e in net.exprs.items()}


class WrongNetlists(unittest.TestCase):
    def refuse(self, text, *want):
        with self.assertRaises(net2v.NetError) as c:
            build(text)
        for w in want:
            self.assertIn(w, str(c.exception))

    def test_pin_on_no_gate_7420_pin_11(self):
        # the 7420's gates are 1,2,4,5 -> 6 and 9,10,12,13 -> 8: 3 and 11
        # are not connected inside the package
        self.refuse("chip A1 7420\nchip A2 7404\n"
                    "net - A2.2 A1.9\nnet - A2.4 A1.10\nnet - A2.6 A1.11\n"
                    "net VCC A1.13 A2.1 A2.3 A2.5\nnet NC A1.8\n",
                    "A1.11", "on no gate", "7420")

    def test_pin_on_no_gate_7430_pin_9(self):
        self.refuse("chip M6 7430\nnet VCC M6.9\n", "M6.9", "on no gate")

    def test_pin_number_beyond_the_package(self):
        self.refuse("chip M5 7400\nnet VCC M5.15\n", "M5.15", "on no gate")

    def test_pin_on_two_wires(self):
        self.refuse("chip M5 7400\nnet VCC M5.1 M5.2\nnet OPEN M5.2\nnet NC M5.3\n",
                    "M5.2", "already on a wire")

    def test_pin_on_no_gate_555_pin_9(self):
        # a 555 has eight pins
        self.refuse("chip A3 555\nnet VCC A3.8 A3.4\nnet GND A3.1\n"
                    "net OPEN A3.5 A3.2 A3.6 A3.9\nnet NC A3.3 A3.7\n",
                    "A3.9", "on no gate", "555")

    def test_555_power_pins(self):
        # pin 1 is ground and pin 8 the supply
        self.refuse("chip A3 555\nnet VCC A3.1\n", "A3.1", "GND pin")

    def test_two_7406_outputs_on_one_wire(self):
        # open-collector outputs may share a wire on a board, but wired AND
        # is not supported: sheet 9 does not need it
        self.refuse("chip B3 7406\nnet VCC B3.1 B3.3\nnet [X] B3.2 B3.4\n",
                    "several outputs", "wired AND")

    def test_two_outputs_on_one_wire(self):
        self.refuse("chip K4 7404\nnet VCC K4.1 K4.3\nnet [X] K4.2 K4.4\n",
                    "several outputs")

    def test_gate_input_left_off(self):
        self.refuse("chip M5 7400\nnet VCC M5.1\nnet NC M5.3\n",
                    "M5.2", "on no wire", "OPEN")

    def test_undeclared_chip(self):
        self.refuse("chip M5 7400\nnet VCC M5.1 M4.2\n", "M4", "not declared")

    def test_position_that_does_not_exist(self):
        self.refuse("chip G3 7400\n", "G3", "not a board position")
        self.refuse("chip I3 7400\n", "I3", "not a board position")
        self.refuse("chip A13 7400\n", "A13", "not a board position")

    def test_unknown_type(self):
        self.refuse("chip A1 74999\n", "no pinout", "74999")

    def test_power_pin_tied_the_wrong_way(self):
        self.refuse("chip M8 7493\nnet GND M8.5\n", "M8.5", "VCC pin")
        self.refuse("chip M5 7400\nnet VCC M5.7\n", "M5.7", "GND pin")

    def test_output_tied_to_a_rail(self):
        self.refuse("chip K4 7404\nnet VCC K4.1\nnet GND K4.2\n", "output K4.2")

    def test_unlabelled_wire_with_several_loads(self):
        self.refuse("chip K4 7404\nnet VCC K4.1\nnet - K4.2 K4.3 K4.5\n"
                    "net NC K4.4 K4.6\n", "several loads", "[NAME]")

    def test_output_that_goes_nowhere_needs_nc(self):
        self.refuse("chip K4 7404\nnet VCC K4.1\nnet - K4.2\n", "goes nowhere")

    def test_unknown_end(self):
        self.refuse("chip K4 7404\nnet - K4.2 R99\n", "R99", "not a pin")

    def test_part_pin_on_no_wire(self):
        self.refuse("chip C9 7404\npart R1 R 330\nnet - C9.1 R1.1\n"
                    "net NC C9.2\n", "part R1", "pin 2 is on no wire")

    def test_part_pin_on_two_wires(self):
        self.refuse("chip C9 7404\npart R1 R 330\nnet - C9.1 R1.1\n"
                    "net NC C9.2\nnet VCC R1.2\nnet GND R1.2\n",
                    "R1.2 is already on a wire")

    def test_typed_part_without_its_pin(self):
        self.refuse("chip C9 7404\npart R1 R 330\nnet - C9.1 R1\n",
                    "R1 is a typed part")

    def test_part_pin_that_its_kind_has_not(self):
        self.refuse("chip C9 7404\npart D_1 D 1N914\nnet - C9.1 D_1.1\n",
                    "pins A K")

    def test_part_named_like_a_board_position(self):
        self.refuse("chip C9 7404\npart C1 C 1MF\n", "bad part name C1")

    def test_note_on_a_chip_not_declared(self):
        self.refuse("chip C9 7404\nnote C8 a note\n", "note on C8")

    def test_gate_port_that_does_not_exist(self):
        self.refuse("gate G1X 7400\nnet - G1X.c BOARD\n", "no port c")

    def test_one_type_per_position_across_sheets(self):
        with self.assertRaises(net2v.NetError) as c:
            build("chip L8 7493\n", "chip L8 7400\n")
        self.assertIn("L8", str(c.exception))

    def test_one_driver_per_label_across_sheets(self):
        a = "chip K4 7404\nnet VCC K4.1\nnet /HRST K4.2\n"
        b = "chip M1 7404\nnet VCC M1.1\nnet /HRST M1.2\n"
        with self.assertRaises(net2v.NetError) as c:
            build(a, b)
        self.assertIn("/HRST", str(c.exception))


class Names(unittest.TestCase):
    def test_label_to_identifier(self):
        self.assertEqual(net2v.label_id("/HRST"), "HRST_n")
        self.assertEqual(net2v.label_id("256(H)"), "256H")
        self.assertEqual(net2v.label_id("/8(V)"), "8V_n")
        self.assertEqual(net2v.label_id("/H RST"), "HRST_n")

    def test_two_ends_label_bus_nc_and_given_name(self):
        n = names(
            "chip M6 7430\nchip K7 7474\nchip M8 7493\nchip K4 7404\n"
            "net - M6.8 K7.2\n"
            "net VCC M6.1 M6.2 M6.3 M6.4 M6.5 M6.6 M6.11 K7.1 K7.4 M8.5\n"
            "net GND M8.10\n"
            "net HRST K7.6 M8.2 M8.3\n"
            "net /HRST K7.5\n"
            "net CLK K4.2 K7.3 M8.14 BOARD\n"
            "net 1(H) M8.12 M8.1 M6.12\n"
            "net 2(H) M8.9 K4.3\nnet 4(H) M8.8\nnet 8(H) M8.11 K4.5\n"
            "net NC K4.4\n"
            "net [GLUE] K4.6 K4.9 K4.11\n"
            "net NC K4.8 K4.10\n"
            "net - EC7 K4.1\n")
        self.assertEqual(n[("M6", 8)], "M6_pin8_K7_pin2")       # two ends
        self.assertEqual(n[("K7", 2)], "M6_pin8_K7_pin2")
        self.assertEqual(n[("K7", 6)], "K7_pin6_HRST")          # several loads
        self.assertEqual(n[("K7", 5)], "K7_pin5_HRST_n")        # active low
        self.assertEqual(n[("K4", 2)], "K4_pin2_CLK")
        self.assertEqual(n[("M8", 12)], "M8_pin12_9_8_11_H[0]") # bus, QA first
        self.assertEqual(n[("M8", 11)], "M8_pin12_9_8_11_H[3]")
        self.assertEqual(n[("K4", 5)], "M8_pin12_9_8_11_H[3]")
        self.assertEqual(n[("K4", 4)], "K4_pin4_NC")            # drawn stub
        self.assertEqual(n[("K4", 6)], "K4_pin6_GLUE")          # tracer's name
        self.assertEqual(n[("K4", 1)], "EC7_K4_pin1")           # edge connector

    def test_node_behind_passive_parts(self):
        n = names("chip C9 7404\npart XTAL crystal\npart R1 330 ohm\n"
                  "net - C9.3 XTAL R1\nnet - C9.4 R1\n")
        self.assertEqual(n[("C9", 3)], "XTAL_R1_C9_pin3")
        self.assertEqual(n[("C9", 4)], "C9_pin4_R1")

    # ---- typed parts, notes and gates (ttl-wire-rename, 17 November 2026)
    TYPED = ("chip C9 7404\npart XTAL X 14.318MHz\npart R1 R 330\n"
             "part C_X C 100pF\n"
             "net - C9.3 XTAL.1 R1.1\nnet - C9.4 R1.2 C_X.2\n"
             "net - XTAL.2 C_X.1\n")

    def test_typed_parts_keep_the_old_names(self):
        n = names(self.TYPED)
        self.assertEqual(n[("C9", 3)], "XTAL_R1_C9_pin3")
        self.assertEqual(n[("C9", 4)], "C9_pin4_R1_C_X")

    def test_analog_node_is_not_in_the_reference(self):
        sheets, texts = build(self.TYPED)
        self.assertNotIn("XTAL_C_X", texts[1])
        self.assertNotIn("C_X_XTAL", texts[1])
        self.assertEqual(texts[1].count("    input  "), 2)   # observe, C9.3

    def test_part_pins_on_the_supply(self):
        sheets, texts = build("chip C9 7404\npart R1 R 1K\n"
                              "net VCC R1.1\nnet - R1.2 C9.1\n"
                              "net NC C9.2\n")
        self.assertIn("input  R1_C9_pin1", texts[1])

    def test_note_and_gate(self):
        sheets, texts = build(
            "gate HAYBALE 7410\nnote HAYBALE printed K3; K9 by the layout\n"
            "net A HAYBALE.a BOARD\nnet B HAYBALE.b BOARD\n"
            "net C HAYBALE.c BOARD\nnet HAY HAYBALE.y BOARD\n")
        self.assertEqual(sheets[1].notes["HAYBALE"],
                         ["printed K3; K9 by the layout"])
        self.assertIn("ref_7410 haybale(", texts[1])
        self.assertIn("output HAYBALE_y_HAY", texts[1])

    def test_wire_joined_across_sheets_by_label(self):
        a = "chip K7 7474\nnet VCC K7.1 K7.2 K7.3 K7.4\nnet /H RST K7.5\n" \
            .replace("/H RST", "/HRST")
        b = "chip M5 7400\nnet /hrst M5.1 M5.2\nnet NOWHERE M5.4 M5.5\n" \
            "net NC M5.3 M5.6\n"
        sheets, texts = build(a, b)
        got = {pp: e for net in sheets[2].nets for pp, e in net.exprs.items()}
        self.assertEqual(got[("M5", 1)], "K7_pin5_hrst_n")
        self.assertEqual(got[("M5", 4)], "NET_NOWHERE")
        self.assertIn("input  K7_pin5_hrst_n", texts[2])
        self.assertIn("no driver on any netlist yet: NOWHERE", texts[2])

    def test_undriven_label_on_two_sheets_has_one_name(self):
        # sheet 10's CASTOP: on one sheet it reaches a pin and resistors, on
        # the other a pin only; with no driver anywhere both are NET_CASTOP.
        # An edge connector input keeps its connector name.
        a = "chip M9 555\nnet VCC M9.8\nnet GND M9.1\nnet CASTOP M9.4 BOARD\n" \
            "net OPEN M9.2 M9.6 M9.5\nnet NC M9.3 M9.7\n"
        b = "chip C2 4016\npart R1 820K\npart R2 220K\npart R3 2.2K\n" \
            "net CASTOP C2.5 R1 R2 BOARD\nnet GND C2.4\n" \
            "net HISHFT EC15 R3 C2.3 BOARD\n"
        sheets, texts = build(a, b)
        got = {pp: e for net in sheets[2].nets for pp, e in net.exprs.items()}
        self.assertEqual(got[("C2", 5)], "NET_CASTOP")
        self.assertEqual(got[("C2", 3)], "EC15_R3_C2_pin3")
        self.assertIn("input  NET_CASTOP", texts[1])
        self.assertIn("input  NET_CASTOP", texts[2])

    def test_label_reaching_the_edge_on_another_sheet_takes_its_name(self):
        # sheet 2's LO SHFT is edge pin 16 on sheet 10;
        # a wire of the edge pin's own sheet with the same label keeps its
        # own name (sheet 9's F12 pin 9).
        a = "chip C3 74107\nnet LOSHFT C3.1 BOARD\nnet GND C3.4 C3.12\n" \
            "net VCC C3.13\nnet NC C3.3 C3.2\n"
        b = "chip C2 4016\nchip C1 4016\npart R3 2.2K\n" \
            "net LOSHFT EC16 R3 C2.13 BOARD\nnet LOSHFT C1.13 BOARD\n" \
            "net OPEN C2.1 C2.2 C1.1 C1.2\n"
        sheets, texts = build(a, b)
        got = {pp: e for sh in sheets.values() for net in sh.nets
               for pp, e in net.exprs.items()}
        self.assertEqual(got[("C3", 1)], "EC16_R3_C2_pin13")
        self.assertEqual(got[("C2", 13)], "EC16_R3_C2_pin13")
        self.assertEqual(got[("C1", 13)], "NET_LOSHFT")

    def test_74161_bus_and_carry(self):
        a = "chip J6 74161\nnet VCC J6.1 J6.3 J6.4 J6.5 J6.6 J6.7 J6.9 J6.10\n" \
            "net CLK J6.2 BOARD\nnet - J6.14 BOARD\nnet [RCO] J6.15 BOARD\n"
        sheets, texts = build(a)
        got = {pp: e for net in sheets[1].nets for pp, e in net.exprs.items()}
        self.assertEqual(got[("J6", 14)], "J6_pin14_13_12_11[0]")
        self.assertEqual(got[("J6", 15)], "J6_pin15_RCO")
        self.assertIn("output [3:0] J6_pin14_13_12_11", texts[1])

    def test_jumper_pad_label_on_another_sheet_takes_its_name(self):
        # sheet 9's ACTIVE is the common pad JP7; sheet 8 reads it. Both sheets name it after the pad.
        a = "chip E10 7404\npart JP7 pad\n" \
            "net ACTIVE JP7 E10.1 E10.3 BOARD\nnet NC E10.2 E10.4\n"
        b = "chip H4 7404\nnet ACTIVE H4.1 BOARD\nnet NC H4.2\n"
        sheets, texts = build(a, b)
        got = {pp: e for sh in sheets.values() for net in sh.nets
               for pp, e in net.exprs.items()}
        self.assertEqual(got[("E10", 1)], "JP7_ACTIVE")
        self.assertEqual(got[("H4", 1)], "JP7_ACTIVE")

    def test_74150_select_and_strobe(self):
        # sheet 8's M3: sixteen data inputs, four selects, strobe, W
        ends = " ".join(f"M3.{p}" for p in (8, 7, 6, 5, 4, 3, 2, 1, 23, 22,
                                             21, 20, 19, 18, 17, 16))
        a = f"chip M3 74150\nnet VCC {ends}\nnet S0 M3.15 BOARD\n" \
            "net S1 M3.14 BOARD\nnet S2 M3.13 BOARD\nnet S3 M3.11 BOARD\n" \
            "net GND M3.9\nnet W M3.10 BOARD\n"
        sheets, texts = build(a)
        self.assertIn("ref_74150 m3(", texts[1])
        self.assertIn("output M3_pin10_W", texts[1])
        with self.assertRaises(net2v.NetError) as e:
            build(a.replace("net GND M3.9\n", ""))
        self.assertIn("M3.9", str(e.exception))
        with self.assertRaises(net2v.NetError) as e:
            build(a.replace("net GND M3.9\n", "net VCC M3.12\n"))
        self.assertIn("M3.12 is the GND pin", str(e.exception))

    def test_every_type_has_a_cell_with_the_same_ports(self):
        # tests/ttl_ref_cells.v: module ref_<type>, ports as in PINOUTS
        import re as _re
        cells = (ROOT / "tests" / "ttl_ref_cells.v").read_text(encoding="utf-8")
        for typ, pk in net2v.PINOUTS.items():
            m = _re.search(rf"module ref_{typ}\s*(?:#\s*\([^)]*\))?\s*\((.*?)\);",
                           cells, _re.S)
            self.assertIsNotNone(m, f"no cell ref_{typ}")
            body = _re.sub(r"//[^\n]*", "", m.group(1))
            ports = set(_re.findall(r"\b([a-z][a-z0-9_]*)\b", body)) - {
                "input", "output", "wire", "reg", "observe"}
            want = {port for port, _ in pk.sections[0].ports}
            self.assertEqual(ports, want, f"ref_{typ} ports")
            self.assertEqual("observe" in body, pk.sequential, f"ref_{typ} observe")

    def test_74153_one_unit_shared_selects(self):
        # sheet 3's C8: both selectors on the same A and B
        a = "chip C8 74153\nnet GND C8.1 C8.15\n" \
            "net S0 C8.14 BOARD\nnet S1 C8.2 BOARD\n" \
            "net P C8.6 C8.5 C8.10 C8.11 BOARD\nnet Q C8.4 C8.3 C8.12 C8.13 BOARD\n" \
            "net Y1 C8.7 BOARD\nnet Y2 C8.9 BOARD\n"
        sheets, texts = build(a)
        flat = texts[1].replace("\n", "").replace(" ", "")
        self.assertIn("ref_74153c8(", flat)
        self.assertIn(".y1(C8_pin7_Y1)", flat)
        self.assertIn(".y2(C8_pin9_Y2)", flat)
        with self.assertRaises(net2v.NetError) as e:
            build(a.replace("net S1 C8.2 BOARD\n", ""))
        self.assertIn("C8.2", str(e.exception))

    def test_74154_decoder_unused_outputs(self):
        # sheet 4's H6: four selects, both enables low, five outputs used
        a = "chip H6 74154\nnet GND H6.18 H6.19\n" \
            "net S0 H6.23 BOARD\nnet S1 H6.22 BOARD\n" \
            "net S2 H6.21 BOARD\nnet S3 H6.20 BOARD\n" \
            "net R1 H6.2 BOARD\nnet R5 H6.6 BOARD\nnet R12 H6.14 BOARD\n"
        sheets, texts = build(a)
        self.assertIn("ref_74154 h6(", texts[1])
        self.assertIn("output H6_pin2_R1", texts[1])
        self.assertIn(".y12(H6_pin14_R12)", texts[1].replace("\n", "")
                      .replace(" ", ""))
        with self.assertRaises(net2v.NetError) as e:
            build(a.replace("net GND H6.18 H6.19\n", "net GND H6.19\n"))
        self.assertIn("H6.18", str(e.exception))

    def test_7425_strobe_is_an_input(self):
        a = "chip J4 7425\nnet - J4.1 BOARD\nnet - J4.2 BOARD\n" \
            "net - J4.4 BOARD\nnet - J4.5 BOARD\nnet X J4.6 BOARD\n"
        with self.assertRaises(net2v.NetError) as e:
            build(a)
        self.assertIn("J4.3", str(e.exception))


class Sheet1(unittest.TestCase):
    """The committed netlist and reference of sheet 1."""

    @classmethod
    def setUpClass(cls):
        cls.sheets, cls.texts = net2v.build()

    def test_reference_is_up_to_date(self):
        self.assertEqual(net2v.main(["--check"]), 0)
        on_disk = net2v.reference_path(1).read_text(encoding="utf-8")
        self.assertEqual(on_disk, self.texts[1])

    def test_names_of_docs_net_names(self):
        t = self.texts[1]
        for name in ("M6_pin8_K7_pin2", "K7_pin6_HRST", "K7_pin5_HRST_n",
                     "K4_pin6_8H_n", "M8_pin12_9_8_11_H", "J3_pin5_256H",
                     "E4_pin8_COMPSYNC_n", "C3_pin5_CLK"):
            self.assertIn(name, t)

    def test_seventeen_chips_and_their_sections(self):
        t = self.texts[1]
        self.assertEqual(len(self.sheets[1].chips), 17)
        for inst in ("ref_7430 m6(", "ref_7474 k7a(", "ref_74107 j3a(",
                     "ref_74107 j3b(", "ref_74107 c3b(", "ref_7410 k3b(",
                     "ref_7410 k3c(", "ref_7402 f3a(", "ref_7402 f3b(",
                     "ref_7486 d4b(", "ref_7404 e4d(", "ref_7404 m1c(",
                     "ref_7493 l8("):
            self.assertIn(inst, t)
        # sections the sheet does not draw are not instantiated
        for inst in (" k7b(", " k2b(", " c3a(", " k3a(", " d4a("):
            self.assertNotIn(inst, t)

    def test_a_wrong_pin_in_sheet_1_is_caught(self):
        # the real netlist with M6's 2(H) input moved to pin 9, which is
        # not connected inside a 7430
        text = (net2v.TRACE / "SHEET_01.net").read_text(encoding="utf-8")
        self.assertIn("M8.9 M6.4", text)
        with self.assertRaises(net2v.NetError) as c:
            build(text.replace("M8.9 M6.4", "M8.9 M6.9"))
        self.assertIn("M6.9 is on no gate of a 7430", str(c.exception))

    def test_check_mode_sees_a_stale_reference(self):
        with tempfile.TemporaryDirectory() as d:
            self.assertEqual(net2v.main(["--check", "--tests-dir", d]), 1)
            self.assertEqual(net2v.main(["--tests-dir", d]), 0)
            self.assertEqual(net2v.main(["--check", "--tests-dir", d]), 0)
            p = Path(d) / "sheet_01_reference.v"
            p.write_text(p.read_text(encoding="utf-8").replace(
                "M6_pin8_K7_pin2", "m6_8"), encoding="utf-8")
            self.assertEqual(net2v.main(["--check", "--tests-dir", d]), 1)


if __name__ == "__main__":
    unittest.main()
