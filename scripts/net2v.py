#!/usr/bin/env python3
"""Generate the pin-wired references from the netlists.

    docs/trace/SHEET_NN.net  ->  tests/sheet_NN_reference.v

The netlist is the machine-readable half of a sheet's trace. It holds chips
and pins only; the wire names are made here, by the rules of
docs/NET_NAMES.md. The cells are in tests/ttl_ref_cells.v.

Netlist lines ('#' starts a comment):

    chip M6 7430                 a chip drawn (in part) on this sheet
    gate HAYBALE 7410            a section whose package is not settled:
                                 one section of that type, wired by its
                                 port names (HAYBALE.a, HAYBALE.y)
    note M6 text ...             a note on a chip (or gate), for the chip list
    part R9 R 47K ...            a part, MAME style: name, kind, value, then
                                 free text; wired by its pins (R9.1, R9.2)
    net  LABEL end end ...       one wire and everything it joins

Part kinds and their pins: R, C, L, X (crystal): 1 2 (an electrolytic C
has + on pin 1); D: A K; Q: B C E; SCR: A K G; POT: 1 2 3 (2 is the
wiper); SW: 1 2; JP (a jumper pad): 1. Every pin of a part is on exactly
one wire; a pin tied to the supply is listed under VCC or GND. A wire with
no chip pin (an analog node between parts) is checked but is not in the
reference. The old form 'part NAME description', with the bare name as an
end, is still read until every netlist is converted.

LABEL is the drawn label without spaces ('/HRST' for an overbar, '256(H)'),
'-' for none, '[NAME]' for a name the tracer gives to an unlabelled wire
with several loads, or one of GND, VCC, OPEN (floating input), NC (drawn
stub). An end is POS.pin, GATE.port, PART.pin, an old-form part, ECn (edge
connector pin n) or BOARD (off this board).

What is checked: every pin belongs to a gate of its package (or is a power
pin, tied the right way); no pin is on two wires; every input of a gate
that is used is connected; one driver per wire; one type per position and
one driver per label across all sheets; every pin of a part is on exactly
one wire; a note names a chip or gate of its sheet.

Usage:
    python scripts/net2v.py            # write every reference
    python scripts/net2v.py --check    # exit 1 if a reference is stale
    python scripts/net2v.py --names 1  # print sheet 1's wire names
"""
# SPDX-License-Identifier: GPL-3.0-or-later
from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TRACE = ROOT / "docs" / "trace"
TESTS = ROOT / "tests"

ROWS = "ABCDEFHJKLM"           # no G, no I
POS_RE = re.compile(r"^[A-FHJ-M](1[0-2]|[1-9])$")
PIN_RE = re.compile(r"^([A-FHJ-M](?:1[0-2]|[1-9]))\.(\d+)$")
EC_RE = re.compile(r"^EC\d+$")
# Ends that name an undriven label for every sheet: an edge connector pin,
# or a jumper pad (sheet 9's ACTIVE is JP7; sheet 8 reads it, 19 November
# 2026).
SOURCE_RE = re.compile(r"^(EC|JP)\d+$")
SPECIAL = ("GND", "VCC", "OPEN", "NC")
# Part kinds (MAME style) and their pin names.
PART_PINS = {
    "R": ("1", "2"), "C": ("1", "2"), "L": ("1", "2"), "X": ("1", "2"),
    "D": ("A", "K"), "Q": ("B", "C", "E"), "SCR": ("A", "K", "G"),
    "POT": ("1", "2", "3"), "SW": ("1", "2"), "JP": ("1",),
}
NAME_RE = re.compile(r"^[A-Za-z][A-Za-z0-9_]*$")


class NetError(Exception):
    pass


# --------------------------------------------------------------- pinouts
# Each package: its power pins and its sections. A section is a letter (''
# for a package that is one unit), the cell's ports as (port, pin) pairs,
# and which of those are outputs. Section letters follow the data sheet's
# gate order. Pin numbers are the DIP ones.

@dataclass(frozen=True)
class Section:
    letter: str
    ports: tuple            # ((port, pin), ...)
    outputs: tuple          # port names that are outputs


@dataclass(frozen=True)
class Package:
    vcc: int
    gnd: int
    sections: tuple
    sequential: bool = False     # the cell takes the test fixture 'observe'
    bus: tuple = ()              # output pins that make a bus, bit 0 first


def _gates(ins, table, vcc=14, gnd=7):
    """A gate package: table rows are input pins..., output pin."""
    names = "abcdefgh"[:ins]
    secs = []
    for letter, row in zip("abcdef", table):
        ports = tuple(zip(names, row[:-1])) + (("y", row[-1]),)
        secs.append(Section(letter if len(table) > 1 else "", ports, ("y",)))
    return Package(vcc, gnd, tuple(secs))


_Q2 = [(1, 2, 3), (4, 5, 6), (9, 10, 8), (12, 13, 11)]      # 7400 family
PINOUTS = {
    "7400": _gates(2, _Q2),
    "7402": _gates(2, [(2, 3, 1), (5, 6, 4), (8, 9, 10), (11, 12, 13)]),
    "7404": _gates(1, [(1, 2), (3, 4), (5, 6), (9, 8), (11, 10), (13, 12)]),
    # 7406: open-collector inverters. Each output must be on its own wire
    # (wired AND is not supported).
    "7406": _gates(1, [(1, 2), (3, 4), (5, 6), (9, 8), (11, 10), (13, 12)]),
    "7408": _gates(2, _Q2),
    "7410": _gates(3, [(1, 2, 13, 12), (3, 4, 5, 6), (9, 10, 11, 8)]),
    "7420": _gates(4, [(1, 2, 4, 5, 6), (9, 10, 12, 13, 8)]),
    "7427": _gates(3, [(1, 2, 13, 12), (3, 4, 5, 6), (9, 10, 11, 8)]),
    # 7425: dual 4-input NOR with strobe (sheet 2). Y = not((A+B+C+D)·G);
    # port g is the strobe.
    "7425": Package(14, 7, (
        Section("a", (("a", 1), ("b", 2), ("g", 3), ("c", 4), ("d", 5),
                      ("y", 6)), ("y",)),
        Section("b", (("a", 13), ("b", 12), ("g", 11), ("c", 10), ("d", 9),
                      ("y", 8)), ("y",)),
    )),
    "7430": _gates(8, [(1, 2, 3, 4, 5, 6, 11, 12, 8)]),
    "7432": _gates(2, _Q2),
    "7486": _gates(2, _Q2),
    # 555 timer, 8 pins. Pins 2 and 6 are analog nodes that carry three
    # levels (0, z, 1); pin 7 is the discharge transistor, seen as an output.
    "555": Package(8, 1, (
        Section("", (("trig", 2), ("thr", 6), ("rst_n", 4), ("cv", 5),
                     ("out", 3), ("dis", 7)), ("out", "dis")),
    )),
    # CD4016 quad analog switch (sheet 10). Each switch's two signal pins
    # are analog; the reference sees them as inputs it does not use, and
    # the cell shows the switch state (`on`) for the testbench.
    "4016": Package(14, 7, (
        Section("a", (("x", 1), ("y", 2), ("ctl", 13)), ()),
        Section("b", (("x", 4), ("y", 3), ("ctl", 5)), ()),
        Section("c", (("x", 8), ("y", 9), ("ctl", 6)), ()),
        Section("d", (("x", 11), ("y", 10), ("ctl", 12)), ()),
    )),
    # LM3900 quad Norton amplifier (sheet 10): + input, - input, output.
    # The inputs compare currents; the reference's input wires carry the
    # analog model's decision (tests/ttl_ref_cells.v, ref_3900). Pin 7 is
    # the amplifier's ground, which sheet 10 puts at -0.7 V.
    "3900": Package(14, 7, (
        Section("a", (("inp", 1), ("inn", 6), ("out", 5)), ("out",)),
        Section("b", (("inp", 2), ("inn", 3), ("out", 4)), ("out",)),
        Section("c", (("inp", 13), ("inn", 8), ("out", 9)), ("out",)),
        Section("d", (("inp", 12), ("inn", 11), ("out", 10)), ("out",)),
    )),
    "7474": Package(14, 7, (
        Section("a", (("clr_n", 1), ("d", 2), ("cp", 3), ("pr_n", 4),
                      ("q", 5), ("q_n", 6)), ("q", "q_n")),
        Section("b", (("clr_n", 13), ("d", 12), ("cp", 11), ("pr_n", 10),
                      ("q", 9), ("q_n", 8)), ("q", "q_n")),
    ), sequential=True),
    "74107": Package(14, 7, (
        Section("a", (("j", 1), ("cp", 12), ("k", 4), ("clr_n", 13),
                      ("q", 3), ("q_n", 2)), ("q", "q_n")),
        Section("b", (("j", 8), ("cp", 9), ("k", 11), ("clr_n", 10),
                      ("q", 5), ("q_n", 6)), ("q", "q_n")),
    ), sequential=True),
    "7493": Package(5, 10, (
        Section("", (("cka", 14), ("ckb", 1), ("r01", 2), ("r02", 3),
                     ("qa", 12), ("qb", 9), ("qc", 8), ("qd", 11)),
                ("qa", "qb", "qc", "qd")),
    ), sequential=True, bus=(12, 9, 8, 11)),
    # 74161: synchronous 4-bit counter (sheet 2). Counts and loads on the
    # rising clock edge; /CLR is asynchronous. RCO = QA·QB·QC·QD·ENT.
    "74161": Package(16, 8, (
        Section("", (("clr_n", 1), ("cp", 2), ("a", 3), ("b", 4), ("c", 5),
                     ("d", 6), ("enp", 7), ("ld_n", 9), ("ent", 10),
                     ("qd", 11), ("qc", 12), ("qb", 13), ("qa", 14),
                     ("rco", 15)),
                ("qa", "qb", "qc", "qd", "rco")),
    ), sequential=True, bus=(14, 13, 12, 11)),
    # 74150: 16-to-1 data selector (sheet 8). W (pin 10) = not E[DCBA]
    # while the strobe G (pin 9) is low, high while G is high. E0-E7 are
    # pins 8 down to 1, E8-E15 pins 23 down to 16.
    "74150": Package(24, 12, (
        Section("", (("e0", 8), ("e1", 7), ("e2", 6), ("e3", 5), ("e4", 4),
                     ("e5", 3), ("e6", 2), ("e7", 1), ("e8", 23),
                     ("e9", 22), ("e10", 21), ("e11", 20), ("e12", 19),
                     ("e13", 18), ("e14", 17), ("e15", 16), ("g", 9),
                     ("a", 15), ("b", 14), ("c", 13), ("d", 11),
                     ("w", 10)), ("w",)),
    )),
    # Analog parts of sheet 6, pinouts from the TI data
    # sheets. They run on the +12/-12 rails, which are not VCC or GND, so
    # (as the ttl-wire-rename skill says for analog sheets) their supply and
    # ground pins are not listed and not modelled (power pins 0 = none); nor
    # are the 741's offset-null pins or the LM380's bypass. The inputs carry
    # the analog model's decision, as the LM3900's do.
    # 741 (TI SLOS094, 8-pin DIP): -in 2, +in 3, out 6 (V- 4, V+ 7).
    "741": Package(0, 0, (
        Section("", (("inp", 3), ("inn", 2), ("out", 6)), ("out",)),
    )),
    # LM380 (TI SNAS546C, 14-pin DIP): +in 2, -in 6, out 8 (V+ 14; ground
    # 3, 4, 5, 7, 10, 11, 12; bypass 1). The 8-pin package has other pins.
    "LM380": Package(0, 0, (
        Section("", (("inp", 2), ("inn", 6), ("out", 8)), ("out",)),
    )),
    # The five types below were added for sheets 6, 7 and 11 on 19 November
    # 2026. Pinouts and function tables from the TI data sheets (SDLS054,
    # SDLS074, SDLS111, SDLS940A, SDLS110), cross-checked with DICE's chip
    # files; where they differ the data sheet wins (DICE's 7448 has segment
    # d off for code 11; TI's table has it on).
    # 74151: 8-to-1 data selector (TI SDLS054). Y = D[CBA] while /G is
    # low, low while /G is high; W = not Y.
    "74151": Package(16, 8, (
        Section("", (("d0", 4), ("d1", 3), ("d2", 2), ("d3", 1), ("d4", 15),
                     ("d5", 14), ("d6", 13), ("d7", 12), ("a", 11), ("b", 10),
                     ("c", 9), ("g_n", 7), ("y", 5), ("w", 6)), ("y", "w")),
    )),
    # 74192: BCD up/down counter (TI SDLS074). Counts on the rising edge of
    # UP (pin 5) or DOWN (pin 4) while the other is high; CLR (14, high) and
    # /LOAD (11) act at once; /CO and /BO.
    "74192": Package(16, 8, (
        Section("", (("a", 15), ("b", 1), ("c", 10), ("d", 9), ("up", 5),
                     ("down", 4), ("ld_n", 11), ("clr", 14), ("qa", 3),
                     ("qb", 2), ("qc", 6), ("qd", 7), ("co_n", 12),
                     ("bo_n", 13)), ("qa", "qb", "qc", "qd", "co_n", "bo_n")),
    ), sequential=True, bus=(3, 2, 6, 7)),
    # 7448: BCD to 7-segment decoder (TI SDLS111, table T2). Pin 4 (/BI-/RBO) is
    # taken as the input /BI only; a sheet that uses it as the /RBO output
    # needs a new cell.
    "7448": Package(16, 8, (
        Section("", (("a", 7), ("b", 1), ("c", 2), ("d", 6), ("lt_n", 3),
                     ("bi_n", 4), ("rbi_n", 5), ("oa", 13), ("ob", 12),
                     ("oc", 11), ("od", 10), ("oe", 9), ("of", 15),
                     ("og", 14)),
                ("oa", "ob", "oc", "od", "oe", "of", "og")),
    )),
    # 7490: decade counter (TI SDLS940A). QA toggles on CKA falling; CKB
    # falling drives the divide-by-5 QB QC QD; R0 (2 and 3 both high) clears,
    # R9 (6 and 7 both high) sets 9 and wins. Power on pins 5 and 10.
    "7490": Package(5, 10, (
        Section("", (("cka", 14), ("ckb", 1), ("r01", 2), ("r02", 3),
                     ("r91", 6), ("r92", 7), ("qa", 12), ("qb", 9),
                     ("qc", 8), ("qd", 11)), ("qa", "qb", "qc", "qd")),
    ), sequential=True, bus=(12, 9, 8, 11)),
    # 7445: BCD-to-decimal decoder/driver, open collector (TI SDLS110). Output n (low) is low when D C B A = n; codes 10-15
    # leave every output off. Each output on its own wire.
    "7445": Package(16, 8, (
        Section("", (("a", 15), ("b", 14), ("c", 13), ("d", 12))
                + tuple((f"y{n}", pin) for n, pin in enumerate(
                    (1, 2, 3, 4, 5, 6, 7, 9, 10, 11))),
                tuple(f"y{n}" for n in range(10))),
    )),
    # 74153: dual 4-to-1 data selector (sheet 3), one unit because the two
    # selectors share the selects A (pin 14) and B (pin 2). Y1 = C1[BA]
    # while /G1 (pin 1) is low, low while it is high; Y2 likewise.
    "74153": Package(16, 8, (
        Section("", (("g1_n", 1), ("b", 2), ("c13", 3), ("c12", 4),
                     ("c11", 5), ("c10", 6), ("y1", 7), ("y2", 9),
                     ("c20", 10), ("c21", 11), ("c22", 12), ("c23", 13),
                     ("a", 14), ("g2_n", 15)), ("y1", "y2")),
    )),
    # 74154: 4-to-16 line decoder (sheet 4). Output Yn (low) is low when
    # D C B A = n and both enables /G1 (pin 18) and /G2 (pin 19) are low.
    # Y0-Y10 are pins 1-11, Y11-Y15 pins 13-17.
    "74154": Package(24, 12, (
        Section("", (("g1_n", 18), ("g2_n", 19), ("a", 23), ("b", 22),
                     ("c", 21), ("d", 20))
                + tuple((f"y{n}", pin) for n, pin in enumerate(
                    (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17))),
                tuple(f"y{n}" for n in range(16))),
    )),
}


def pos_key(pos: str):
    return (ROWS.index(pos[0]), int(pos[1:]))


def label_id(label: str) -> str:
    """Drawn label to identifier text: '/H RST' -> 'HRST_n', '256(H)' -> '256H'."""
    low = label.startswith("/")
    text = re.sub(r"[^A-Za-z0-9_]", "", label.lstrip("/"))
    if not text:
        raise NetError(f"label {label!r} has no letters or digits")
    return text + ("_n" if low else "")


def label_key(label: str) -> str:
    return label_id(label).upper()


# --------------------------------------------------------------- parsing

@dataclass
class Net:
    sheet: int
    line: int
    label: str                   # drawn label, '' if none
    given: bool                  # label given by the tracer, not drawn
    special: str                 # GND VCC OPEN NC or ''
    pins: list                   # [(pos, pin)]
    parts: list                  # part names (without pins) and ECn
    board: bool
    name: str = ""               # filled by name_nets
    exprs: dict = field(default_factory=dict)   # (pos, pin) -> expression
    driver: tuple = None         # (pos, pin) or None
    ppins: list = field(default_factory=list)   # [(part, pin)] of typed parts
    foreign: "Net" = None        # the driving net on another sheet

    def where(self):
        return f"sheet {self.sheet} line {self.line}"


@dataclass
class Sheet:
    number: int
    path: Path
    chips: dict                  # pos -> type (gates too: name -> type)
    parts: dict                  # name -> description after the name
    nets: list
    gates: dict = field(default_factory=dict)    # gate name -> type
    notes: dict = field(default_factory=dict)    # pos or gate -> [text]
    kinds: dict = field(default_factory=dict)    # typed part -> kind
    part_pins: dict = field(default_factory=dict)  # (part, pin) -> Net


def gate_package(typ: str) -> "Package":
    """A gate: the first section of its type, with made-up pin numbers."""
    sec = PINOUTS[typ].sections[0]
    ports = tuple((port, 100 + i) for i, (port, _) in enumerate(sec.ports))
    return Package(0, 0, (Section("", ports, sec.outputs),),
                   PINOUTS[typ].sequential)


def parse(path: Path, number: int) -> Sheet:
    chips, parts, nets = {}, {}, []
    gates, notes, kinds, gate_ports = {}, {}, {}, {}
    for n, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        words = raw.split("#", 1)[0].split()
        if not words:
            continue
        at = f"{path.name} line {n}"
        kind = words[0]
        if kind == "chip":
            if len(words) != 3:
                raise NetError(f"{at}: want 'chip POS TYPE'")
            pos, typ = words[1], words[2]
            if not POS_RE.match(pos):
                raise NetError(f"{at}: {pos} is not a board position "
                               "(rows A-M without G and I, columns 1-12)")
            if pos in chips:
                raise NetError(f"{at}: chip {pos} declared twice")
            if typ not in PINOUTS:
                raise NetError(f"{at}: no pinout for type {typ} "
                               "(add it to PINOUTS in scripts/net2v.py)")
            chips[pos] = typ
        elif kind == "gate":
            if len(words) != 3:
                raise NetError(f"{at}: want 'gate NAME TYPE'")
            name, typ = words[1], words[2]
            if (not NAME_RE.match(name) or POS_RE.match(name)
                    or name in SPECIAL or name in chips or name in parts):
                raise NetError(f"{at}: bad gate name {name}")
            if typ not in PINOUTS:
                raise NetError(f"{at}: no pinout for type {typ}")
            gates[name] = typ
            chips[name] = typ
            gate_ports[name] = dict(gate_package(typ).sections[0].ports)
        elif kind == "note":
            if len(words) < 3:
                raise NetError(f"{at}: want 'note POS text'")
            if words[1] not in chips:
                raise NetError(f"{at}: note on {words[1]}, which is not a chip "
                               "or gate declared above on this sheet")
            notes.setdefault(words[1], []).append(" ".join(words[2:]))
        elif kind == "part":
            if len(words) < 2:
                raise NetError(f"{at}: want 'part NAME KIND VALUE'")
            name = words[1]
            if (not NAME_RE.match(name) or POS_RE.match(name)
                    or name in SPECIAL or name == "BOARD"
                    or name in chips or name in parts):
                raise NetError(f"{at}: bad part name {name}")
            parts[name] = " ".join(words[2:])
            if len(words) >= 3 and words[2] in PART_PINS:
                if len(words) < 4:
                    raise NetError(f"{at}: part {name}: want a value after "
                                   f"the kind {words[2]} ('-' if none)")
                kinds[name] = words[2]
        elif kind == "net":
            if len(words) < 3:
                raise NetError(f"{at}: want 'net LABEL end ...'")
            lab = words[1]
            net = Net(number, n, "", False, "", [], [], False)
            if lab in SPECIAL:
                net.special = lab
            elif lab.startswith("[") and lab.endswith("]"):
                net.label, net.given = lab[1:-1], True
                label_id(net.label)
            elif lab != "-":
                net.label = lab
                label_id(lab)
            for w in words[2:]:
                m = PIN_RE.match(w)
                head, _, tail = w.rpartition(".")
                if head in gate_ports:
                    if tail not in gate_ports[head]:
                        raise NetError(f"{at}: {w}: a {gates[head]} gate has "
                                       f"no port {tail}")
                    net.pins.append((head, gate_ports[head][tail]))
                elif head in kinds:
                    if tail not in PART_PINS[kinds[head]]:
                        raise NetError(f"{at}: {w}: a part of kind "
                                       f"{kinds[head]} has pins "
                                       f"{' '.join(PART_PINS[kinds[head]])}")
                    net.ppins.append((head, tail))
                    if head not in net.parts:
                        net.parts.append(head)
                elif w in kinds:
                    raise NetError(f"{at}: {w} is a typed part: give its pin "
                                   f"({w}.{PART_PINS[kinds[w]][0]}, ...)")
                elif m:
                    net.pins.append((m.group(1), int(m.group(2))))
                elif w == "BOARD":
                    net.board = True
                elif EC_RE.match(w) or w in parts:
                    net.parts.append(w)
                else:
                    raise NetError(f"{at}: {w} is not a pin (POS.n), a declared "
                                   "part, ECn or BOARD")
            nets.append(net)
        else:
            raise NetError(f"{at}: unknown line type {kind!r}")
    sheet = Sheet(number, path, chips, parts, nets, gates, notes, kinds)
    for net in nets:
        for pp in net.ppins:
            if pp in sheet.part_pins:
                raise NetError(f"{net.where()}: {pp[0]}.{pp[1]} is already on "
                               f"a wire at {sheet.part_pins[pp].where()}")
            sheet.part_pins[pp] = net
    for name, kind in kinds.items():
        for pin in PART_PINS[kind]:
            if (name, pin) not in sheet.part_pins:
                raise NetError(f"{path.name}: part {name} ({kind}): pin {pin} "
                               "is on no wire (list it under VCC or GND if "
                               "it is tied to the supply)")
    return sheet


def load(trace_dir: Path = TRACE) -> dict:
    sheets = {}
    for p in sorted(trace_dir.glob("SHEET_*.net")):
        m = re.match(r"^SHEET_(\d+)\.net$", p.name)
        if not m:
            raise NetError(f"{p.name}: name must be SHEET_NN.net")
        sheets[int(m.group(1))] = parse(p, int(m.group(1)))
    return sheets


def package(sh: Sheet, pos: str) -> "Package":
    """The package of a chip, or the one-section package of a gate."""
    typ = sh.chips[pos]
    return gate_package(typ) if pos in sh.gates else PINOUTS[typ]


def analog_only(net: Net) -> bool:
    """A wire between parts only, with no chip pin, label, edge pin or
    BOARD: an analog node. It is checked but not in the reference."""
    return (not net.pins and not net.board and not net.label
            and not net.special
            and not any(SOURCE_RE.match(p) for p in net.parts))


# --------------------------------------------------------------- checking

def pin_role(pk: "Package", pin: int):
    """('power', 'VCC'|'GND') or ('in'|'out', section, port), or None."""
    if pin == pk.vcc:
        return ("power", "VCC")
    if pin == pk.gnd:
        return ("power", "GND")
    for s in pk.sections:
        for port, p in s.ports:
            if p == pin:
                return ("out" if port in s.outputs else "in", s, port)
    return None


def check(sheets: dict) -> None:
    """Checks across all sheets; fills Net.driver."""
    types, used = {}, {}
    for sh in sheets.values():
        for pos, typ in sh.chips.items():
            if types.setdefault(pos, typ) != typ:
                raise NetError(f"chip {pos} is a {types[pos]} on one sheet and "
                               f"a {typ} on sheet {sh.number}")
    for sh in sheets.values():
        for net in sh.nets:
            for pos, pin in net.pins:
                if pos not in sh.chips:
                    raise NetError(f"{net.where()}: chip {pos} is not declared "
                                   f"on sheet {sh.number}")
                typ = sh.chips[pos]
                role = pin_role(package(sh, pos), pin)
                if role is None:
                    raise NetError(f"{net.where()}: {pos}.{pin} is on no gate "
                                   f"of a {typ}")
                if (pos, pin) in used:
                    raise NetError(f"{net.where()}: {pos}.{pin} is already on "
                                   f"a wire at {used[(pos, pin)].where()}")
                used[(pos, pin)] = net
                if role[0] == "power":
                    if net.special != role[1]:
                        raise NetError(f"{net.where()}: {pos}.{pin} is the "
                                       f"{role[1]} pin of a {typ}")
                    continue
                if net.special == "NC" and role[0] != "out":
                    raise NetError(f"{net.where()}: {pos}.{pin} is an input; "
                                   "NC is for outputs (use OPEN)")
                if net.special in ("GND", "VCC", "OPEN") and role[0] == "out":
                    raise NetError(f"{net.where()}: output {pos}.{pin} tied "
                                   f"to {net.special}")
            if net.special:
                if net.board or any(p not in sh.kinds for p in net.parts):
                    raise NetError(f"{net.where()}: a {net.special} line takes "
                                   "chip pins and part pins only")
                if net.ppins and net.special in ("OPEN", "NC"):
                    raise NetError(f"{net.where()}: a part pin cannot be "
                                   f"{net.special}")
                continue
            drivers = [(pos, pin) for pos, pin in net.pins
                       if pin_role(package(sh, pos), pin)[0] == "out"]
            if len(drivers) > 1:
                raise NetError(f"{net.where()}: several outputs on one wire "
                               f"({', '.join(f'{a}.{b}' for a, b in drivers)}); "
                               "wired AND is not supported yet")
            net.driver = drivers[0] if drivers else None
    # one driver per drawn label
    drawn = {}
    for sh in sheets.values():
        for net in sh.nets:
            if net.label and not net.given and net.driver:
                k = label_key(net.label)
                if k in drawn:
                    raise NetError(f"label {net.label} is driven at "
                                   f"{drawn[k].where()} and at {net.where()}")
                drawn[k] = net
    for sh in sheets.values():
        for net in sh.nets:
            if net.label and not net.given and not net.driver:
                net.foreign = drawn.get(label_key(net.label))
    # every input of a used section is on a wire
    for sh in sheets.values():
        for pos, typ in sh.chips.items():
            for s in package(sh, pos).sections:
                pins = [p for _, p in s.ports]
                here = [p for p in pins if (pos, p) in used
                        and used[(pos, p)].sheet == sh.number]
                if not here:
                    continue
                for port, p in s.ports:
                    if port not in s.outputs and (pos, p) not in used:
                        raise NetError(
                            f"sheet {sh.number}: {pos}.{p} (input of the gate "
                            f"with pins {','.join(map(str, pins))}) is on no "
                            "wire; if it floats, list it under OPEN")


# --------------------------------------------------------------- naming

def bus_signal(labels: list) -> str:
    """'H' from 1(H) 2(H) 4(H) 8(H); '' when the labels share no such form."""
    found = set()
    for lab in labels:
        m = re.match(r"^\d+\((\w+)\)$", lab or "")
        if not m:
            return ""
        found.add(m.group(1))
    return found.pop() if len(found) == 1 else ""


def name_nets(sheets: dict) -> None:
    """Wire names by docs/NET_NAMES.md. Fills Net.name and Net.exprs."""
    by_pin = {}
    for sh in sheets.values():
        for net in sh.nets:
            for pp in net.pins:
                by_pin[pp] = net
    types = {pos: typ for sh in sheets.values() for pos, typ in sh.chips.items()
             if pos not in sh.gates}
    gate_port = {}
    for sh in sheets.values():
        for g in sh.gates:
            for port, p in gate_package(sh.chips[g]).sections[0].ports:
                gate_port[(g, p)] = port
    buses = {}
    for pos, typ in types.items():
        bus = PINOUTS[typ].bus
        if bus:
            labs = [by_pin[(pos, p)].label if (pos, p) in by_pin else ""
                    for p in bus]
            sig = bus_signal(labs)
            buses[pos] = (f"{pos}_pin{'_'.join(map(str, bus))}"
                          + (f"_{sig}" if sig else ""), bus)

    def pin(pp):
        if pp in gate_port:
            return f"{pp[0]}_{gate_port[pp]}"
        return f"{pp[0]}_pin{pp[1]}"

    # Drawn labels that appear on more than one sheet: while such a wire has
    # no driver on any netlist, every sheet names it NET_<label>, so that the
    # name is the same in every module (added for sheet 10's CASTOP,
    # 13 November 2026). An edge connector input keeps its connector name.
    sheets_of = {}
    for sh in sheets.values():
        for net in sh.nets:
            if net.label and not net.given:
                sheets_of.setdefault(label_key(net.label), set()).add(sh.number)

    for sh in sheets.values():
        for net in sh.nets:
            if net.special in ("GND", "VCC", "OPEN") or analog_only(net):
                continue
            if net.special == "NC":
                for pp in net.pins:
                    net.exprs[pp] = pin(pp) + "_NC"
                continue
            lab = label_id(net.label) if net.label else ""
            loads = [pp for pp in net.pins if pp != net.driver]
            drv = net.driver or (net.foreign.driver if net.foreign else None)
            if net.driver and net.driver[0] in buses \
                    and net.driver[1] in buses[net.driver[0]][1]:
                bname, bpins = buses[net.driver[0]]
                net.name = f"{bname}[{bpins.index(net.driver[1])}]"
            elif drv and lab:
                net.name = f"{pin(drv)}_{lab}"
            elif net.driver:
                if len(loads) == 1:
                    net.name = f"{pin(drv)}_{pin(loads[0])}"
                elif not loads and net.parts:
                    net.name = "_".join([pin(drv)] + net.parts)
                elif not loads:
                    raise NetError(f"{net.where()}: {drv[0]}.{drv[1]} goes "
                                   "nowhere; label it or list it under NC")
                else:
                    raise NetError(f"{net.where()}: an unlabelled wire with "
                                   "several loads needs a [NAME]")
            elif (lab and not net.given
                  and len(sheets_of.get(label_key(net.label), ())) > 1
                  and not any(SOURCE_RE.match(p) for p in net.parts)):
                net.name = f"NET_{lab}"
            elif net.parts and (len(loads) == 1 or not lab):
                # edge connector input, or a node behind passive parts
                net.name = "_".join(net.parts + [pin(pp) for pp in loads])
            elif net.parts:
                net.name = "_".join(net.parts + [lab])
            elif lab:
                # no driver found on any sheet yet: named by what is known
                net.name = f"NET_{lab}"
            else:
                raise NetError(f"{net.where()}: wire has no driver, no part "
                               "and no label")
            for pp in net.pins:
                net.exprs[pp] = net.name

    # An undriven label that reaches the edge connector on one sheet takes
    # that sheet's name on every other sheet too (sheet 2's LO SHFT is
    # edge pin 16 on sheet 10; added 15 November 2026), so that one wire
    # has one name. On the edge pin's own sheet a separate wire with the
    # same label keeps its own name (sheet 9's F12 pin 9, trace U1).
    edge = {}
    for sh in sheets.values():
        for net in sh.nets:
            if (net.label and not net.given and not net.driver
                    and any(SOURCE_RE.match(p) for p in net.parts)):
                edge.setdefault(label_key(net.label), (sh.number, net.name))
    for sh in sheets.values():
        for net in sh.nets:
            k = label_key(net.label) if net.label else ""
            if (net.label and not net.given and net.name.startswith("NET_")
                    and k in edge and edge[k][0] != sh.number):
                net.name = edge[k][1]
                for pp in net.pins:
                    net.exprs[pp] = net.name


# --------------------------------------------------------------- output

def generate(sheets: dict, number: int) -> str:
    sh = sheets[number]
    tied = {"GND": "1'b0", "VCC": "1'b1", "OPEN": "1'b1"}
    conn = {}                    # (pos, pin) -> expression
    for net in sh.nets:
        for pp in net.pins:
            conn[pp] = tied.get(net.special) or net.exprs[pp]

    inputs, outputs, wires, seen = [], [], [], set()

    def add(lst, decl, name):
        if name not in seen:
            seen.add(name)
            lst.append((decl, name))

    undriven = []
    for net in sh.nets:
        if net.special in ("GND", "VCC", "OPEN") or analog_only(net):
            continue
        if net.special == "NC":
            for pp in net.pins:
                add(wires, "wire", net.exprs[pp])
            continue
        base = net.name.split("[")[0]
        width = "[3:0] " if "[" in net.name else ""
        if not net.driver:
            add(inputs, "input  ", net.name)
            if net.name.startswith("NET_"):
                undriven.append(net.label)
        elif net.label or width or net.board:
            add(outputs, f"output {width}", base)
        else:
            add(wires, "wire", base)

    out = []
    w = out.append
    w("// SPDX-License-Identifier: GPL-3.0-or-later")
    w(f"// GENERATED by scripts/net2v.py from docs/trace/{sh.path.name}.")
    w("// Do not edit: change the netlist and run the script again.")
    w("//")
    w(f"// Midway Wheels sheet {number}: the pin-wired, event-driven reference.")
    w("// One instance per gate or flip-flop of each package, connected pin by")
    w("// pin as the netlist says. Wire names: docs/NET_NAMES.md. Cells:")
    w("// tests/ttl_ref_cells.v (1 ns per stage, for the settling order only;")
    w("// these are NOT measured TTL delays). `observe` is a test fixture: low")
    w("// at time zero so that start-up events are not taken as clock edges.")
    if undriven:
        w("//")
        w("// Labels with no driver on any netlist yet: " + ", ".join(undriven))
    w("`timescale 1ns/1ps")
    w("`default_nettype none")
    w(f"module sheet_{number:02d}_reference(")
    ports = [("input  ", "observe")] + inputs + outputs
    for i, (decl, name) in enumerate(ports):
        w(f"    {decl}{name}{',' if i < len(ports) - 1 else ''}")
    w(");")
    for _, name in wires:
        w(f"    wire {name};")
    if wires:
        w("")
    order = sorted((p for p in sh.chips if p not in sh.gates), key=pos_key)
    for pos in order + sorted(sh.gates):
        typ = sh.chips[pos]
        pk = package(sh, pos)
        for s in pk.sections:
            if not any((pos, p) in conn for _, p in s.ports):
                continue
            if pos in sh.gates:
                w(f"    // {pos}: one {typ} section, package not settled")
            else:
                pins = ", ".join(f"{port} = {p}" for port, p in s.ports)
                w(f"    // {pos} {typ}: {pins}")
            args = [f".{port}({conn[(pos, p)]})" if (pos, p) in conn
                    else f".{port}()" for port, p in s.ports]
            if pk.sequential:
                args.append(".observe(observe)")
            inst = pos.lower() + s.letter
            line = f"    ref_{typ} {inst}("
            for a in args:
                if len(line) + len(a) + 1 > 78:
                    w(line.rstrip())
                    line = "        "
                line += a + ("," if a is not args[-1] else "")
            w(line + ");")
    w("endmodule")
    w("`default_nettype wire")
    return "\n".join(out) + "\n"


def build(trace_dir: Path = TRACE) -> dict:
    """Parse, check and name every netlist; return {sheet number: Verilog}."""
    sheets = load(trace_dir)
    check(sheets)
    name_nets(sheets)
    return sheets, {n: generate(sheets, n) for n in sheets}


def reference_path(number: int, tests_dir: Path = TESTS) -> Path:
    return tests_dir / f"sheet_{number:02d}_reference.v"


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--check", action="store_true",
                    help="write nothing; exit 1 if a reference is stale")
    ap.add_argument("--names", type=int, metavar="N",
                    help="print the wire names of sheet N and exit")
    ap.add_argument("--trace-dir", type=Path, default=TRACE)
    ap.add_argument("--tests-dir", type=Path, default=TESTS)
    a = ap.parse_args(argv)
    try:
        sheets, texts = build(a.trace_dir)
    except NetError as e:
        print(f"net2v: FAILED: {e}")
        return 1
    if not sheets:
        print(f"net2v: FAILED: no SHEET_NN.net in {a.trace_dir}")
        return 1
    if a.names is not None:
        for net in sheets[a.names].nets:
            ends = " ".join(f"{p}.{n}" for p, n in net.pins)
            names = sorted(set(net.exprs.values())) or [net.special]
            print(f"{', '.join(names):<34} {ends} {' '.join(net.parts)}".rstrip())
        return 0
    stale = 0
    for n, text in sorted(texts.items()):
        path = reference_path(n, a.tests_dir)
        old = path.read_text(encoding="utf-8") if path.is_file() else None
        if old == text:
            print(f"net2v: sheet {n}: {path.name} is up to date")
        elif a.check:
            stale += 1
            print(f"net2v: FAILED: sheet {n}: {path.name} is "
                  f"{'missing' if old is None else 'stale'} "
                  "(run python scripts/net2v.py)")
        else:
            path.write_text(text, encoding="utf-8", newline="\n")
            print(f"net2v: sheet {n}: wrote {path.name}")
    return 1 if stale else 0


if __name__ == "__main__":
    sys.exit(main())
