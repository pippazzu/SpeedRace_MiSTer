# Sheet 5 logic: R CAR PROGRAM

What the circuit of sheet 5 does, from the trace
(`docs/trace/SHEET_05_TRACE.md`, 19 November 2026, reviewed the
same day by an independent reading with no wiring change) and its
netlist. The code is `rtl/wheels_rcar_prog.v`; the tests are in
`tests/tb_sheet_05.v`. Nothing here comes from MAME or another emulator. Readings marked U<n> are open items of the trace.

## The sheet in short

Sheet 4 makes five column strobes, R3 R5 R8 R9 R12, each 32 pixels wide
at its own place across the screen. Sheet 5 decides which of them carry
an R car: a **program counter** steps through 16 states, a **diode
matrix** turns each state into five program lines, and **five latches**
pass each strobe on to sheet 3 (RCR 3, RCR 59, RCR 812) only while its
program line is on. Two lines are forced on by the score (200 and 300
points), so more cars come with a higher score.

## What the sheet does

### The program clock

K5a = NAND(H RST, CRY 4, CRY 6, CRY 5) (TP75) is low when sheet 4's R car
counter loads (its three carries, the "dark bar" of TP69) during H RST.
Sheet 4's counter drifts 6 pixels a frame against the line (sheet 4 logic
note), so that happens now and then, as the cars move across the screen.

M11 (555, monostable) fires on K5's low: its output (TP76) rises and stays
high while the 1 MF charges through 100K from about 0.8 V (the 1N914 into
pin 7 holds the capacitor there between pulses) to 2/3 of the supply:
about 92 ms, 5.6 frames (TP76: "approximately 0.1 sec"; 0.11 s from 0 V at
power-up). The module counts it in pixels (`M11_PX`, 661 700).

M12 (7493, QA into clock B) counts M11's falls: a free-running 0-15
program counter. QA is also ODD (TP77, "PROGRAM COUNTER ODD"), to sheet
11. L11 (74154) decodes the count: output n is low at count n.

### The diode matrix

Each row is pulled up by 15K (units 1-5 of the block, probably the
layout's RB1) and has a 1N914 to each L11 output on its list, so it is
low at those counts:

| Row | Low at counts | Goes to | Probe note |
|---|---|---|---|
| 1 | 2, 9, 11 | group 5 (R3) directly | TP90 shows the complement |
| 2 | 0, 2, 8, 15 | H12d | TP81 (circle printed "61", U7) |
| 3 | 1, 3, 5, 6, 11, 13 | K11b, inverted: group 3 (R12) | TP80 |
| 4 | 1, 2, 4, 5, 7, 9, 10, 12, 14 | H12a | TP79 |
| 5 | 6, 11, 13 | K11a, inverted: group 1 (R5) | TP78 |

### The score

H12a = NAND(row 4, ADCR1) is group 2's (R9) line: on at row 4's counts,
and always from a score of 200, when ADCR1 (named wire L@200, TP82) goes
low. H12d = NAND(row 2, ADCR2) is group 4's (R8): on at row 2's counts, and
always from 300 (L@300, TP83). The printed notes say the same:
"PULSATING 0-199, H = 200+" and "0-299, H = 300+". ADCR1 and ADCR2 come
from sheet 11 (/ADCAR1, /ADCAR2 there: U5).

### The five latch groups

Each group has the same core, with STB = NOT Rn (J7) and HSYNC = NOT /H
SYNC (J7f):

- S = NAND(P, HSYNC, STB), R = NAND(S, HSYNC, STB);
- a cross-coupled NAND pair, set by S and reset by R.

So a latch takes its program line P only while HSYNC and its strobe are
both high: when the car's column lies in the horizontal sync, off the
screen. A car can therefore appear or vanish only off screen, never in
the middle of the picture.

| Group | Strobe | Program line | Output |
|---|---|---|---|
| 1 | R5 | row 5, inverted (6, 11, 13) | with group 2 into RCR 59 (K8b, TP86) |
| 2 | R9 | H12a (row 4's counts; always from 200) | RCR 59 |
| 3 | R12 | row 3, inverted (1, 3, 5, 6, 11, 13) | with group 4 into RCR 812 (H8b, TP89) |
| 4 | R8 | H12d (row 2's counts; always from 300) | RCR 812 |
| 5 | R3 | row 1 (all but 2, 9, 11) | RCR 3 = NOR(R3, latch inverted) (H3a, TP91) |

Each RCR output is high where a strobe and its latch are both high: the
car's 32-pixel column, on the lines its program allows. Sheet 3 gates it
with the car's band (its window). Group 5's S also leaves the sheet as
"20" (U6: destination unknown). Group 2's two 0.1 MF capacitors (on H9.12
and F9.12) are not modelled (U9).

## Timing model

"Settled layers": every wire is evaluated as it is once the gates have
settled, and the comparison with the reference is made at the end of
each half pixel.

- M12 is one 4-bit register that adds one on each fall of M11's output.
- M11 is a register for its flip-flop and a count of pixels for its
  capacitor, from the rise of its output (as sheet 8's M2).
- Loop cuts: the five NAND latches are register pairs that settle in one
  clk cycle (as sheet 2's and sheet 3's latches).

## Tests

`tests/tb_sheet_05.v`:

- Sheet 1's module makes /H SYNC and H RST. The testbench makes CRY 4/5/6
  (high on line 100, so M11 fires once a frame), the five strobes (each on
  its own line, once over the sync pulse and once on the picture) and the
  score inputs. M11's time is shortened to 3 000 pixels so that the
  counter steps once a frame. The reference generated from
  `docs/trace/SHEET_05.net` gets its five rows from its own L11 outputs by
  the diode table (typed again in the testbench) and its 555 pin 6 from
  the module's stand-in. 66 wires compared at the end of every half pixel:
  5 712 672 half pixels, 0 mismatches.
- Behaviour on the module: M12 adds one per M11 pulse; the pulse lasts
  M11_PX pixels; at every count, K11.2 = TP78, row 4 = TP79, K11.4 = TP80,
  row 2 = TP81, row 1 = TP90's complement; ADCR1 and ADCR2 low force
  groups 2 and 4 on; the latches change only while HSYNC and their strobe
  are high; each RCR output equals strobe and latch.

These tests prove that the module follows the netlist and that the
netlist does what this note says. They cannot prove the readings the
trace marks uncertain.

## Not established

- **U1-U3**: the CRY digits on K5, the /H SYNC and H RST labels, the R
  strobe digits.
- **U4**: the RCR 59 label is under an ink blot.
- **U5**: ADCR1/ADCR2 against sheet 11's /ADCAR1, /ADCAR2 (spelling,
  polarity); the L@300 digit.
- **U6**: "20" and where it goes. **U7**: the circle printed "61" is read
  as TP81. **U8**: TP77's "changes state when TP76 has pulsed HI twice"
  fits QB, but the wire is QA.
- **U9**: group 2's capacitors not modelled; **U10**: M12 pin 10's digit;
  **U11**: diode orientation read from blurred symbols.
- **M11's time**: from the drawn parts and the diode drop; not measured.
- **Power-up state** of M12, M11 and the latches; **no FPGA build** with
  this module. It is not connected in `wheels_game.v`.
