# Net names, netlists and the chip list

Adopted 12 November 2026, extended on 19 November 2026 (typed parts wired by
pin, `note` and `gate`
lines, the chip list generated from the netlists). Every Verilog file that transcribes a sheet
points here from its header. The goal: anyone reading a wire name can
find both ends on the drawing.

Wheels has no IC numbers. A chip is named by its **board position**: row
letter A B C D E F H J K L M (no G, no I), then column 1–12, as on the
layout page (`schematics/wheels/wheels-ops-p06.png`). So `IC26_pin10` in the
skill becomes `M6_pin8` here.

## Wire names

| Wire | Name | Example |
|---|---|---|
| Two ends | driver pin, then load pin | `M6_pin8_K7_pin2` |
| More than two ends, including several pins of one IC | driver pin, then a signal name (the drawn label when there is one). Do not chain the loads. | `K7_pin6_HRST`, `K4_pin6_8H_n` |
| Output that goes nowhere | driver pin, then `NC` | `C3_pin9_NC` |
| Tap leaving the board (edge connector, transistor, pot, resistor) | source pin, then where it goes | `D4_pin6_EC12`, `B3_pin3_VR1` |
| Node behind an R/C | the parts, then the load pins | `R12_C4_B3_pin2_B3_pin6` |
| Input from the edge connector | connector pin, then load pin | `EC7_J9_pin1` |
| Wired AND (several open-collector drivers) | the load pins, then a signal name | `F3_pin2_5_CRASH_n` |
| Counter or decoder bus | the IC, then its pins with bit 0 (QA) first, plus an optional signal name | `M8_pin12_9_8_11_H` |

- `EC<n>` is pin n of the 24-pin edge connector, as drawn on sheet 11.
  Pots, resistors, capacitors and transistors use their drawn reference
  (`VR1`, `R12`, `C4`, `Q1`). When a part has no drawn reference, say so
  in a comment and name it after what it connects to.
- Use the physical pin numbers from the drawing, never gate letters or
  data-sheet pin names (QA, /CLR) in names. Comments can use them.
- End active-low names in `_n`. Drawn labels keep their text: `/H RST`
  becomes `HRST_n`, `256(H)` becomes `256H`. A label that starts with a
  digit is fine after the pin prefix (`J3_pin5_256H`).
- A wire has one name in every module it passes through. A module port is
  named after the wire it carries. When a port takes one bit of a bus, the
  port gets that pin's own name:
  `.M8_pin12_K4_pin5(M8_pin12_9_8_11_H[0])`.
- Compute an inverted copy of a signal once, at the highest module that
  needs it, and pass it down. Never invert inline in each sheet.
- Instance names are the position in lower case, plus a section letter for
  gate packages: `m6`, `k7a`, `k4c`. Keep them stable: testbenches reach
  into them.
- The game top's external ports (video signals for the framework glue,
  `Wheels.sv`) and the emu module's ports (the template's) keep their own
  names.
- Never guess a pin. If a pin is unknown, name the wire by what is known
  and say so in a comment, with the crop box of the trace.

## Netlist files (the machine-readable half of each trace)

Each sheet's trace has a netlist next to it, `docs/trace/SHEET_NN.net`, in
this form:

```
chip M6 7430                 # every chip on the sheet, by board position
note M6 gate type from the symbol and pins   # for the chip list
gate HAY 7410                # a section whose package the drawing does not settle
part R_C9_3_4 R 330          # a part, MAME style: name, kind, value, then free text
net  HRST K7.6 M5.1 F3.13    # one line per wire: drawn label (or -), then every pin it joins
net  -    M6.8 K7.2          # unlabelled two-pin wire
net  -    C9.3 R_C9_3_4.1    # a part is wired by its pins
net  CLK  C3.5 M8.14 BOARD   # BOARD: driven or read off this board
net  GND  M6.7 C_M9_6.2      # GND/VCC tied pins (chip or part); OPEN floating input; NC drawn stub
```

- Never store wire names in these files. The generator makes them from the
  pins, by the rules above. A wire that crosses sheets is listed on each
  sheet under the same drawn label, and the generator joins the sheets by
  label.
- Declare a chip on every sheet that draws part of it. The generator
  splits gate packages (7400, 7410, …) and dual flip-flops (7474, 74107)
  by their DIP pinouts. A pin that is on no gate of its package is an
  error. That check finds tracing mistakes (for example a 7420 input on
  pin 11).
- `scripts/net2v.py` generates the pin-wired reference
  `tests/sheet_NN_reference.v` from the netlist, so the reference is never
  copied by hand. The hand-written RTL module
  (`rtl/wheels_<name>.v`) uses the same wire names, and the
  testbench compares the two. `python scripts/net2v.py` writes the
  references, `--check` exits 1 if one is stale (run by
  `scripts/run_tests.py`), and `--names N` prints sheet N's wire names.

### What `net2v.py` fixes in detail

Settled on 12 November 2026, when sheet 1 was
converted. Where the table above leaves a choice, this is the rule the
generator applies.

- **Labels** are written without spaces: `/HRST` for the drawn /H RST,
  `256(H)`, `/COMPSYNC`. Brackets and spaces are dropped in the name, and a
  leading `/` becomes `_n`. Labels are compared without regard to case.
- **A wire with a drawn label is named driver pin + label, however many
  ends it has** (`J3_pin6_256H_n` even while only its label is drawn).
  This keeps a name stable when a later sheet adds a load. Only a wire
  with no drawn label takes the two-end form (`M6_pin8_K7_pin2`).
- **An unlabelled wire with several loads** needs a signal name from the
  tracer, written `[NAME]` in the label column. The brackets say it is not
  on the drawing.
- **Counter buses.** The four outputs of a 7493 are one bus,
  `M8_pin12_9_8_11_H`, QA first. The signal name at the end is taken from
  the drawn labels when they all have the form `n(X)`: 1(H) 2(H) 4(H) 8(H)
  give `H`. A sheet that only reads one bit gets a port named after that
  pin and its label (`M8_pin11_8H`).
- **Section letters** follow the data sheet's gate order: 7400, 7408,
  7432, 7486 `a` 1,2 to 3, `b` 4,5 to 6, `c` 9,10 to 8, `d` 12,13 to 11;
  7402 `a` 2,3 to 1, `b` 5,6 to 4, `c` 8,9 to 10, `d` 11,12 to 13; 7404
  `a` to `f` = outputs 2, 4, 6, 8, 10, 12; 7410 and 7427 `a` 1,2,13 to
  12, `b` 3,4,5 to 6, `c` 9,10,11 to 8; 7420 `a` 1,2,4,5 to 6, `b`
  9,10,12,13 to 8; 7474 `a` pins 1-6, `b` pins 8-13; 74107 `a` pins 1, 2,
  3, 4, 12, 13, `b` pins 5, 6, 8, 9, 10, 11. A package that is one unit
  (7430, 7493) has no letter. A section with no pin on the sheet is not
  instantiated.
- **Parts** (17 November 2026 skill, adopted 19 November 2026) are
  declared MAME style, `part NAME KIND VALUE` and free text after it, and
  wired by pin. Kinds and pins: R, C, L, X (crystal) `1 2` (an
  electrolytic C has + on pin 1 when the drawing shows it; otherwise the
  comment says the polarity is not read); D `A K`; Q `B C E`; SCR
  `A K G`; POT `1 2 3` (2 is the wiper; a pot wired as a rheostat whose
  wiper end is not read is an R with value `50K-POT`); SW `1 2`; JP (a
  jumper pad) `1`. Every pin of a part is on exactly one wire; a pin tied
  to the supply is listed under `VCC` or `GND`. A part name must not look
  like a board position (`C_M9_6`, not `C9`). A wire name built from parts
  uses the part names without pins, so the names did not change in the
  conversion. A part without a drawn reference gets a name that claims
  nothing (what it connects to), listed in the netlist's comments.
- **Analog nodes.** A wire of part pins only, with no chip pin, label,
  edge pin or `BOARD`, is checked but left out of the reference
  (sheet 10's nodes N1, T, P, Q, Z). A wire with no chip output on it but
  a part, a label or `ECn` is an input of the reference (an edge connector
  input, or an analog node that the testbench drives). `ECn` needs no
  declaration.
- **Notes** (`note POS text`, after the chip's `chip` line) are what the
  chip list says about the chip on this sheet.
- **A section the drawing does not settle** (no package, or a package
  that clashes with another sheet) is a `gate NAME TYPE` line: one section
  of that type, wired by its port names (`HAY.a`, `HAY.y`), named
  `HAY_y_...` in wires. Do not pick a section or a half.
- **Power pins** may be listed under `VCC` and `GND` where the sheet
  draws them; a power pin on the wrong rail is an error.
- **A label with no driver on any netlist yet** gives the provisional
  name `NET_<label>`, and the generated file lists such labels at its top.
  The name changes to the driver's when the driving sheet is transcribed.
- **Errors:** a pin on no gate of its package, a pin on two wires, an
  input of a used gate on no wire (list it under `OPEN` if it floats),
  several outputs on one wire, an output tied to a rail, a position
  outside rows A-M (no G, no I) and columns 1-12, a type with no pinout
  in the script, one position with two types, one label with two drivers,
  a part pin on no wire or on two, a typed part used without its pin, a
  note on a chip the sheet does not declare.
- **Not supported yet:** wired AND (several open-collector outputs on one
  wire). The types with a pinout so far are 555, 3900 (LM3900), 4016,
  7400, 7402, 7404, 7406, 7408, 7410, 7420, 7425, 7427, 7430, 7432, 7474,
  7445, 7448, 7486, 7490, 7493, 74107, 74150, 74151, 74153, 74154, 74161 and
  74192; add the
  next one to `PINOUTS` in the script and a cell to `tests/ttl_ref_cells.v`
  when a sheet needs it.
- **7406** (added for sheet 9, 12 November 2026) is an open-collector
  inverter. Each output must have its own wire.
- **4016 and LM3900** (added for sheet 10, 13 November 2026). A 4016
  switch is a section `a`-`d` (1-2/13, 4-3/5, 8-9/6, 11-10/12) whose two
  signal pins are inputs the cell does not use; `ref_4016` shows its
  state as `on`. An LM3900 amplifier is a section `a`-`d` (+ 1, - 6, out
  5; 2, 3, 4; 13, 8, 9; 12, 11, 10); the testbench drives its input wires
  with the analog model's decision (`ref_3900`). On an analog sheet only
  wires that touch a chip pin are `net` lines; nodes that join passive
  parts only are listed in the netlist's comments.
- **An undriven label drawn on several sheets** (sheet 10, 13 November
  2026): while no netlist drives it, every sheet names it `NET_<label>`,
  whatever parts it touches, so that the name is the same in every module
  (`NET_CASTOP` on sheets 9 and 10). An edge connector input keeps its
  connector name, and (sheet 2, 15 November 2026) the same label on any
  other sheet takes that name too: sheet 2's LO SHFT is
  `EC16_R_LO_R_E1_12_LO_LOSHFT`, as on sheet 10. A separate wire with the
  same label on the edge pin's own sheet keeps its own name (sheet 9's
  F12 pin 9). Once a sheet drives the label, every sheet takes the
  driver's name (`C3_pin2_CASTOP`, `B4_pin3_CAMTN` since sheet 2).
- **7425 and 74161** (added for sheet 2, 15 November 2026). A 7425 half is
  a section `a` (1, 2, 4, 5, strobe 3, out 6) or `b` (13, 12, 10, 9,
  strobe 11, out 8); the strobe is an input like the others (port `g`).
  The 74161 is one unit with the bus of its four outputs, QA first
  (`J6_pin14_13_12_11`); its carry (pin 15) is named like any single
  output (`J6_pin15_J6RCO`).
- **An unreadable drawn label** (sheet 2's K1 pin 2) is written as a
  tracer's name in brackets (`[K1_PIN2]`, so `NET_K1_PIN2`), with the
  trace's U number in a comment. A label with some unreadable glyphs keeps
  the glyphs that can be read (`?DG-STY` becomes `DGSTY`).
- **555** (added for sheet 9): the cell is the two comparators and the
  flip-flop. Pins 2 and 6 are analog nodes, declared like any wire with
  the timing parts as `part` ends; they become inputs of the reference
  and carry three levels (0 below 1/3 of the supply, `z` between, 1 above
  2/3), driven by a stand-in in the testbench. Pin 7 is an output.
- **Jumpers** (sheet 9): the pads are parts (`JP1` ... `JP9`). The wire
  on a jumper's common pad has no driver in the netlist, so it is an
  input of the reference, and the testbench fits the jumper.
  An undriven label on a jumper's common pad keeps the pad's name on every
  sheet, like an edge connector pin (sheet 8 reads sheet 9's ACTIVE, so
  both use `JP7_ACTIVE`; 19 November 2026).
- **74150 and diode matrices** (added for sheet 8, 19 November 2026). The
  74150 is one unit; W (pin 10) is the inverted selected input, high
  while the strobe (pin 9) is high. A diode matrix is passive: each diode
  and each pull-up is a `part`, a row wire is a net of its driving gate
  and its diodes, and a column wire is a net of its chip input, its
  pull-up and its diodes. A column has no chip output, so it is an input
  of the reference and takes the name of a node behind parts
  (`RB5_E3_D_A_E3_D_C_E3_M3_pin5`). The netlist's comments give each
  column as the AND of its rows; the testbench drives the reference's
  columns from the reference's own rows by that table, and the module
  computes them.
- **74153** (added for sheet 3, 19 November 2026) is one unit, not two
  sections: its two selectors share the select pins A (14) and B (2).
- **Part types are checked against the manufacturer's data sheet**: pinout and function table from the TI data
  sheet, with DICE's chip files as a second opinion only; where they
  differ the data sheet wins. tests/tb_ttl_cells.v holds the data-sheet
  rows that each new cell is tested against. 74151, 74192, 7448, 7490 and
  7445 were added that way (DICE's 7448 has segment d off for code 11; TI
  has it on); the 74192's illegal codes 10-15 follow DICE and are not
  checked, SDLS074 having no state table for them. The 7474 cell now gives
  both outputs high with /PR and /CLR both low, as TI's table does.
- **74154** (added for sheet 4, 19 November 2026) is one unit with
  sixteen active-low outputs (Y0-Y10 on pins 1-11, Y11-Y15 on pins
  13-17); unused outputs are left unconnected in the reference.

## The chip list

The game top (`rtl/wheels_game.v`) carries the one chip list
of the board. It is generated from the netlists (19 November 2026, from
the 17 November `ttl-chip-list-count` skill): every chip a sheet declares,
with its type, and each sheet's `note` lines as `sheet N: text`. Change a
note in the netlist and run `scripts/ic_count.py`, never edit the list.
It is sorted by position (row letter, then column), with one line per
chip, and a gate (a section without a settled package) after the chips on
a line without a position, not counted:

```
// ---- chip list: begin ----
// A1   LM380
// C11  7490      layout reads 7450 or 7490; sheet 7 trace settles it
// M6   7430      gate type inferred from symbol and pin numbers
// ---- chip list: end ----
// ---- IC-type count (generated by scripts/ic_count.py; do not edit): begin ----
// ---- IC-type count: end ----
```

- MSI parts take the type printed on the drawing. For gate packages, the
  type is read from the symbol and its pin numbers (NAND vs NOR, inputs per
  gate, open collector), and the block header says these are inferred.
- Doubts go in the note column: an odd marking, a disagreement with the
  layout or the troubleshooting table (`docs/SHEET_INDEX.md`), or
  `sheet N, not yet transcribed`. Keep it ASCII.
- `scripts/ic_count.py` regenerates the list from the netlists and the
  count block: first
  `N ICs, M types`, then one line per type, by count and then by name,
  with its positions. It reads the wire and instance names of
  `rtl/*.v` and of the generated references. Its checks:
  - the list equals the one made from the netlists;
  - the list is sorted, with no repeats;
  - every position in a wire name or instance name is listed;
  - every instance's cell type matches the list;
  - every listed chip is mentioned somewhere in the RTL.

  `--check` exits 1 on a stale block or a failed check, and
  `scripts/run_tests.py` runs it next to the lint.
- The board has 124 chips (`docs/index/BOARD_LAYOUT.md`). The list is
  complete when every sheet is transcribed and the count says 124.

## Renaming existing code

When a module is renamed to these rules, follow this procedure:

1. Record a baseline trace of every top output on the old code.
2. Rename leaves first, compiling with `default_nettype none` and
   `iverilog -Wall`.
3. Fix testbenches, `force` statements and docs that reach into the
   hierarchy.
4. Prove equivalence: compare the hash of the collapsed trace (the last
   value in each timestep), and the frames, before and after.

Report raw-trace differences honestly when inverters moved, and check that
they stay inside one timestep. Stop the probe on a clock edge where the
design does nothing: a `$finish` on an active edge cuts the last timestep
short, and the cut can fall differently before and after.
