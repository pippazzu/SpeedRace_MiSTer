# Sheet 8 logic: CONTROLLED CAR "C CAR" GENERATION

What the circuit of sheet 8 does, from the trace
(`docs/trace/SHEET_08_TRACE.md`, 19 November 2026, reviewed the
same day by an independent reading) and its netlist. The code is
`rtl/wheels_ccar.v`; the tests are in `tests/tb_sheet_08.v`. Nothing here
comes from MAME or another emulator. Readings marked U<n>
are open items of the trace.

## The sheet in short

The player's car is a small picture with a fixed shape: three rows of a
diode matrix, read across the line by M3 (74150). Its **vertical position**
is set by the steering pot through the 555 M2; its **horizontal position**
comes from four inputs whose labels are cut off at the right edge of the
scan (U4), plus D and ACTIVE.

- **Start line (L2b, J2, J1a).** J1.3 is low on lines 60 and 61 of every
  frame (TP130, "just above upper course boundary"; sheet 2's boundary is
  on lines 64-65). It triggers M2.
- **Steering timer (M2).** M2's output rises on line 60 and falls after a
  time set by the 0.33 MF capacitor charging from the STEER row (edge pin
  23, the 25K steering pot of sheet 11) through 270 + 270 ohm. L2a
  (TP128) resets it on line 178 at the latest. This is TP131's "light
  adjustable band extending from TP130 to TP128".
- **The window (M1a, J1d, L1, H1).** When M2 falls, L1 (7493) stops being
  held at zero and counts the falls of 1(V), one every two lines. At the
  sixteenth fall its QD falls and toggles H1, whose /Q holds L1 at zero
  again until the next frame. So the car occupies **30 to 32 lines** below
  the end of M2's band: count 0 lasts from M2's fall to the next fall of
  1(V) (0 to 2 lines), counts 1 to 15 two lines each.
- **Rows (K1, M1b, M1d, L3, K3).** From L1's QB, QC and QD:
  - row A (K3.12, TP132): counts 2-3 and 12-13, the wheels, 4 lines each.
    It is switched off while CAMTN (car in motion, sheet 2) and C (WHEEL
    MODULATION, not traced) are both high: TP132's bars "become serrated
    during game".
  - row B (L3.3, TP133): counts 4-5 and 10-11.
  - row C (L3.6, TP134): counts 6-9, 8 lines, the body.
- **Diode matrix and M3.** Each of M3's sixteen data inputs is pulled up
  by 13K and pulled down through a diode by each row that has one on that
  column, so it is the AND of those rows. M3's selects are 2(H), 4(H),
  8(H), 16(H) (letter U2): each column is two pixels wide and the picture
  repeats every 32 pixels across the line. W (inverted) is high on the
  car's pixels. Columns with a diode, E0 first:

  | Row | E0 ... E15 | Columns |
  |---|---|---|
  | A | `0001110000011100` | E3 E4 E5, E11 E12 E13 (two wheels each side) |
  | B | `0000100011101000` | E4, E8 E9 E10, E12 |
  | C | `0111111110111100` | E1-E8, E10-E13 |

- **Output gate (K6b, H4a, H2b).** H4 = NAND(W, ACTIVE, D, NOR of K6's
  four inputs); H2 inverts it. H2.6 (C CAR) is high on the car's pixels
  where ACTIVE and D are high and K6's four inputs are all low. TP135:
  "Darkens image of C [car]". It goes off the cut edge to sheet 2's C CAR
  input (U3, joined by polarity and the probe notes).

## What the sheet does

### Line decodes

L2a = NAND(32(V), 16(V), 128(V), 2(V)) is low on lines 178-179, 182-183,
186-187, 190-191 and 242-243 ... 254-255, the "two sets of four narrow
black horizontal bars at the bottom of the CRT" of TP128. It is M2's
reset.

L2b = NAND(4(V), 8(V), 16(V), 32(V)) is low on lines 60-63, 124-127,
188-191 and 252-255, TP129's "four equally spaced" bars. Its first fall in
the frame, at line 60, sets J2b (J at +5, K at ground, cleared by /V RST
on the last line of each frame). The next fall of 1(V), at line 62, copies
J2b's Q into J2a. J1a = NAND(J2a /Q, J2b Q) is therefore low on lines 60
and 61 only, once a frame.

### M2, the steering timer

The 555's trigger is J1.3, its reset L2.6, its output M1.1. Pin 7
(discharge) is between the two 270 ohm resistors; pin 6 (threshold) is on
the 0.33 MF; pin 5 is not drawn; the supply (pin 8) comes through 100 ohm
with 100 MF and 0.1 MF to ground. The output rises at the trigger. While
it is high the capacitor charges from the STEER row through 540 ohm plus
the pot; at 2/3 of the supply the output falls and pin 7 empties the
capacitor through 270 ohm (89 us, 1.4 lines). If pin 6 has not reached
2/3 by line 178, L2a resets the 555 there. If the time is shorter than the
trigger pulse, the output stays high until line 62.

**How long.** If the STEER row is the supply through the pot used as a
rheostat (sheet 11 is not traced, so this is not established), the time
is ln 3 x (R + 540 ohm) x 0.33 MF: 0.20 ms (1 400 pixels, 3 lines) at
R = 0 and 9.26 ms (66 300 pixels, 146 lines) at 25K. The reset on line
178 cuts the band at 118 lines, reached at about R = 20K. In this reading
the top of the car can be anywhere from about line 63 to line 178, and the
window then reaches down to line 210 at most. The course boundaries on
sheet 2 are on lines 64-65 and 206-207.

The module takes the time as an input, `M2_PX` (pixels from the trigger
to 2/3). It is not a wire of the board; the game top works it out from
the steering control. This is the only stand-in on the sheet.

### Window and rows

While M2's output is high, M1.2 is low: H1 is cleared (/Q high) and J1.11
is high, which holds L1 at zero (pins 2 and 3 together). When M2 falls,
J1.11 falls and L1 counts the falls of 1(V) on clock A; its QA drives its
clock B. QD clocks H1 (J = K = +5). QD falls when the count wraps from 15
to 0, H1 toggles, /Q falls, J1.11 rises and L1 is held at zero until M2's
next band clears H1.

K1.6 = QB xor QD and K1.8 = QC xor QD, so with Q = QD QC QB QA:

| Count | K1.6 | K1.8 | Row low |
|---|---|---|---|
| 0, 1, 14, 15 | 0 | 0 | none |
| 2, 3, 12, 13 | 1 | 0 | A (if not CAMTN and C) |
| 4, 5, 10, 11 | 0 | 1 | B |
| 6, 7, 8, 9 | 1 | 1 | C |

Row A = NAND(K1.6, /K1.8, L3.11) with L3.11 = NAND(CAMTN, C); row B =
NAND(/K1.6, K1.8); row C = NAND(K1.6, K1.8). The car is symmetric top to
bottom: wheels, then the row-B pattern, then the body.

### Picture and output

M3's strobe is grounded. On a pixel whose column has a diode from the
active row, the selected input is low and W is high. H4 passes W when
ACTIVE, D and K6.8 are high; K6.8 (7425, strobe at +5) is high only while
its four off-edge inputs are all low. H2b (a NAND with its inputs tied)
inverts H4: C CAR is high on the car's pixels. The 0.001 MF on H2.6 is not
modelled.

## Timing model

"Settled layers": every wire is evaluated as it is once the gates have
settled, and the comparison with the reference is made at the end of
each half pixel.

- Each flip-flop is a register. On every clk cycle it acts on its
  asynchronous clear by level and on an edge of its clock wire since the
  cycle before (L2.8 for J2b, 1(V) for J2a and L1, L1's QD for H1). What it
  samples on an edge is its input one clk cycle before.
- L1 is one 4-bit register that adds one on each fall of 1(V); on the
  board its ripple settles within a few gate delays.
- M2 is a register for its flip-flop and a count of pixels for its
  capacitor (see above). The count runs on `pxl_cen` from the rise of the
  output.
- No loop needs cutting: H1 and L1 form a loop only through H1's clock,
  which is an edge.

## Tests

`tests/tb_sheet_08.v`:

- Sheet 1's own module makes the counts and /V RST at the core's rate and
  feeds the module and the reference generated from
  `docs/trace/SHEET_08.net`. The reference has no diodes: its sixteen
  column inputs are driven from its own row wires by the diode table,
  typed again in the testbench. 27 wires (every gate and flip-flop output,
  L1's count, M2's output) and the sixteen columns are compared at the end
  of every half pixel: 4 282 152 half pixels over 19 frames, 0
  mismatches. The scenario: three steering times (20 000, 300 and 70 000
  pixels), CAMTN and C on and off, a fourth time with random D, ACTIVE,
  C, CAMTN and K6 inputs.
- Behaviour on the module: TP128, TP129 and TP130 on exactly the lines
  above; M2's band from line 60 to M2_PX later, to line 62 for a short
  time, to line 178 for a long one; the window 30-32 lines from M2's fall;
  rows A, B, C on 8 lines each in that order, only inside the window; row
  A off with CAMTN and C; each row's picture across the line, two pixels
  per column, as in the table above; C CAR = W gated by ACTIVE, D and K6
  on every pixel.

These tests prove that the module follows the netlist and that the
netlist does what this note says. They cannot prove the readings the
trace marks uncertain.

## Not established

- **U1: K3 or K9.** Both sheet 8 and sheet 2 print "K3 7410" on section
  a. Sheet 8's gate is K3 here; sheet 2's is the gate HAYBALE, package not
  settled (K9a, the only free 7410 section, is one reading, 19
  November 2026, following the ttl-wire-rename skill: do not pick a
  section). Names only; the logic is the same.
- **U2: the (H) letters** of M3's selects are blots; H by the ink and by
  function.
- **U3: C CAR.** H2.6 runs off the cut edge; joined to sheet 2's C CAR by
  polarity and the probe notes, not by a drawn label.
- **U4: K6's four inputs**, and the inputs **D** and **ACTIVE** (U7): they
  set where the car is across the screen and are not named on any traced
  sheet. ACTIVE is read as sheet 9's jumper common, which would make it a
  constant level here; that reading is uncertain. The module has them as
  inputs; nothing drives D and K6's inputs yet. In the game top K6's inputs are a stand-in, 32(H), /64(H), 128(H),
  /256(H): H 320-351, placed from two photos of a real Wheels screen
  (`docs/SPEED_RACE.md`, `docs/GAME_TOP.md`). Not a reading.
- **C, WHEEL MODULATION**: its source is not traced.
- **M2's time**: depends on how sheet 11 wires the steering pot to edge
  pin 23, on the 555's supply through 100 ohm and on part tolerances.
- **U6: L1's pins** are placed by the drawing order of sheet 1's 7493s;
  the alternative swaps QB and QC, which would reorder rows A and B.
- **Orientation.** The review notes that the troubleshooting tables say
  H1 gives "Multiple C-cars horizontally" and K6 "vertically", the other
  way round from this trace's raster (a stuck H1 repeats the car down the
  screen; K6's inputs gate it across the line). That would fit a monitor
  turned on its side; sheet 1's probe notes were read as an unrotated
  monitor. To be settled with the operations manual or a cabinet.
- **Power-up state** of J2, H1, L1 and M2; and **no FPGA build** with
  this module yet. It is not connected in `wheels_game.v`.
