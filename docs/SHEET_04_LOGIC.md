# Sheet 4 logic: R CAR HORIZONTAL POSITION

What the circuit of sheet 4 does, from the trace
(`docs/trace/SHEET_04_TRACE.md`, 19 November 2026, reviewed the
same day by an independent reading with no wiring change) and its
netlist. The code is `rtl/wheels_rcar_h.v`; the tests are in
`tests/tb_sheet_04.v`. Nothing here comes from MAME or another emulator. Readings marked U<n> are open items of the trace.

## The sheet in short

The R cars (the other cars on the road) share one small picture, drawn by
a 4 × 16 diode matrix read across the line by F6 (74150). Sheet 4 makes:

- **their horizontal position**: a 9-bit counter (F5, H5 74161 and E5a)
  that runs on CLK with a period of about one line, so its count is a
  position across the screen that can drift from line to line and frame
  to frame;
- **five column strobes** R3, R5, R8, R9, R12 (H6, 74154), 32 pixels each,
  to sheet 5;
- **the picture**, RCAR (R CAR VIDEO, TP74), from the matrix row chosen by
  four inputs from sheet 3 (CRY 1, CRY 2, CRY 3 and the input printed
  CRY 4, U5) and the column chosen by the counter;
- **a frame counter** C4 (7493) with outputs D1-D4, and **C** (WHEEL
  MODULATION), which sheet 8 also uses for the player's car.

## What the sheet does

### Frame counter, D1-D4 and C

C4 adds one on each fall of V RST (once a frame; U4, U10: the label shows
no bar, and TP65's "flickering" favours a frame clock). With Q = QD QC QB
QA:

- D2 = QA (changes every frame), D4 = QC (period 8 frames);
- D3 = NAND(QA, QB) (B4c, TP64 "Same as TP38", sheet 3's D3): low one
  frame in four; D1 = not D3 (E4c).

**C = D3 xor 1(H)** (D4c, TP65 "flickering narrow vertical columns"): C
alternates every pixel, and its phase flips in the one frame of four where
D3 is low. Rows 1 and 2 of the matrix (the wheels) are gated by C, so the
wheels are drawn on every other pixel and the pattern steps by a pixel one
frame in four: TP70 and TP71's "serrated" stripes.

### Matrix rows

X2 = CRY 2 xor [CRY4IN] (D4d, TP66) and X3 = CRY 3 xor [CRY4IN] (D4a,
TP67). The four row drivers are active low:

| Row | Driver | Low when | TP |
|---|---|---|---|
| 1 | E6a | C, not CRY 1, not X2, not X3 | 70, "half of each wheel" |
| 2 | E6b | C, X2, not X3 | 71, "the other half of the wheels" |
| 3 | D7d | not X2, X3 | 72 (note cut off at the scan edge) |
| 4 | D7c | X2, X3 | 73 (note cut off at the scan edge) |

At most one row is low at a time. With CRY 1 high and X2 = X3 = 0 no row
is low and there is no picture. Which lines of the screen carry which
inputs is sheet 3's business (not traced).

### The picture

Each of F6's sixteen inputs is pulled up by 15K and pulled down through a
1N914 by each row that has a diode on its column, so it is the AND of
those rows (E15 has none and is always high). F6's selects D C B A are
count bits 4, 3, 2, 1 (H5 QA, F5 QD QC QB; U1): each column is two pixels
wide and the picture repeats every 32 pixels. W (pin 10) is the inverted
selected input, high on the car's pixels. Columns with a diode, E0 on the
left of the count:

| Row | E0 ... E15 | Columns |
|---|---|---|
| 4 | `1111111100111100` | E0-E7, E10-E13 |
| 3 | `0001000111101000` | E3, E7-E10, E12 |
| 1, 2 | `0011100000011110` | E2-E4, E11-E14 (two wheels) |

TP66 ("light stripe over the body of each R car and ... over half of each
wheel") fits X2 high on rows 4 and 2. TP67 ("light stripe of the body")
says nothing of row 3, where X3 is also high; not settled.

RCAR is not gated by the column strobes on this sheet: it goes straight to
sheet 2's video NOR (E3) and to sheet 6. Where the picture is limited to
the R cars' places across the screen is not on this sheet (sheets 3 and 5
are not traced).

### The position counter

F5 (low 4 bits; QA not drawn on, U1), H5 (next 4 bits) and E5a (a toggle
on H5's carry, bit 8) count on the rising edge of CLK. H11a = NAND(F5
carry, H5 carry, E5a Q) (TP69) loads both 74161s when the count reaches
511: F5 takes D C B A = 1, 0, E5b Q, TR and H5 takes 0011, and the fall of
H5's carry clears E5a. So after a load the count is **56 + 2 × E5b + TR**
and the period is **456 − 2 × E5b − TR** clocks, against 455 clocks in a
line (sheet 1).

E5b (TP68) is set on the fall of /V RST (J at +5, K at ground) and cleared
by L3c = NAND(1(V), 2(V)) on line 3; it is high on lines 0-2.

- With TR high, the period is 455 on every line from line 3 on: the load
  (TP69, "dark vertical line moving horizontally with the R cars") falls
  on the same pixel of every line, and so does the picture.
- The three loads made while E5b is set are 2 clocks short each, so with
  TR high everything moves **6 pixels earlier in the line every frame**
  (measured by the test).
- Each load made while TR is low is one clock long and moves everything
  one pixel later.

Sheet 2's course counter (J5, J6, L5, J9) has the same shape, with sheet
2's speed wire on J5's A input in place of TR. The review reads TR as
very likely sheet 2's TH ("~ C car speed", U4); then the R cars would move
with the course, plus their own 6 pixels a frame. Not settled: the module
keeps TR as an input.

### Column strobes

H6's selects D C B A are E5a Q and H5 QD QC QB, count bits 8-5 (U1); its
enables are grounded. Output Rn is low for the 32 clocks where those bits
equal n: R3, R5, R8, R9 and R12 (pins 4, 6, 9, 10, 14; U2, U3). Counted
from a load, Rn falls n × 32 − 56 − 2 × E5b − TR clocks later. They go to
sheet 5, which makes RCR 59, RCR 812 and RCR 3 for sheet 3 (index).

## Timing model

"Settled layers": every wire is evaluated as it is once the gates have
settled, and the comparison with the reference is made at the end of
each half pixel.

- F5, H5, E5a, E5b and C4 are registers. On every clk cycle each acts on
  its asynchronous clear by level and on an edge of its clock wire since
  the cycle before (CLK rising for F5 and H5, H5's carry falling for E5a,
  /V RST falling for E5b, V RST falling for C4). What it samples on an
  edge is its input one clk cycle before (TR as `tr_d`).
- E5a toggles on the same clk cycle in which H5 leaves 1111 (by the load
  or by F5's carry), which is when H5's carry falls, so H6 only ever
  sees the 9-bit count settled. Until 23 November 2026 it toggled one clk
  later, on the registered fall; for that clk H6's select was {1, 001},
  a false R9 strobe at every load, one pixel wide, which sheet 5's group 2
  latch and sheet 3's car 3 window took as real: on the MiSTer an R car was
  replaced by a one-pixel line moving with the others, alternating
  between the car's height (wheel rows on, C high on that pixel) and half
  of it. On the board the ripple lasts a few gate delays and the 0.001 MF
  on F6 pin 10 smooths it. `tests/tb_sheet_04.v` now checks on every clk
  that no column strobe is shorter than a column.
- C4 is one 4-bit register that adds one on each fall of V RST; on the
  board its ripple settles within a few gate delays.
- No loop needs cutting: the counter's loop through H11a and E5a closes
  only through clock edges.

## Tests

`tests/tb_sheet_04.v`:

- Sheet 1's own module makes CLK, the counts and the V resets at the
  core's rate and feeds the module and the reference generated from
  `docs/trace/SHEET_04.net`. The reference has no diodes: its sixteen
  column inputs are driven from its own row wires by the diode table,
  typed again in the testbench. 40 wires and the sixteen columns are
  compared at the end of every half pixel: 4 043 732 half pixels over 18
  frames, 0 mismatches. The scenario: TR high, TR low, each row, then
  random TR and CRY inputs for three frames.
- Behaviour on the module: the testbench keeps the count as the trace
  reads it (load to 56 + 2 × E5b + TR, one per CLK) and checks LOAD, the
  five strobes and RCAR against it on every CLK; periods of 455 and 453
  with TR high, 456 and 454 with TR low; TP69's load on the same pixel of
  every line from line 3, moving 6 pixels a frame (3 loads with E5b set);
  E5b high on lines 0-2; C4 adding one per frame, D3 and D1; C = D3 xor
  1(H) on every pixel; the picture of each row over 32 pixels (rows 1 and
  2 only where C is high, [CRY4IN] inverting X2 and X3, no picture with
  no row).

These tests prove that the module follows the netlist and that the
netlist does what this note says. They cannot prove the readings the
trace marks uncertain.

## Decided (19 November 2026)

- Sheet 4's CRY 1-3 and the input printed CRY 4 come from sheet 3's four
  cut-off outputs (window and QB/QC/QD bars), the reading that fits TP66
  and TP67. The netlists keep the drawn labels; the game top
  wires it so.

## Not established

- **U1: the 74161 Q pins** are blots; taken so that F6 gets count bits 1-4
  and H6 bits 5-8 (the review found the glyphs consistent). The other
  order scrambles the selects.
- **U4: TR or TH**, and **V RST or /V RST** on C4 (only C4's phase).
- **U5: the input printed CRY 4 or CRY 9** is kept apart from the output
  CRY 4 (F5's carry) as [CRY4IN]; sheet 3 is not traced.
- **U2, U3: H6's output pins and R3 or R1**; **U6: CRY 6 / CRY 5 digits**;
  **U11: two breaks at power ties** (open pins would read high anyway).
- **Where RCAR is limited to the R cars' places** (sheets 3, 5, 6).
- **U12: which wires reach CRY 1-3 and [CRY4IN]** (added with sheet 3, 19
  November 2026). By the drawn text they are sheet 3's 16-line bands, which
  would give each R car one row for all its lines, against TP66 and TP67.
  Sheet 3's four cut-off outputs (window, QB, QC, QD bars) fit the probe
  notes: rows 1 1 2 2 3 3 4 4 4 4 3 3 2 2 1 1 down a car. See
  `docs/SHEET_03_LOGIC.md`.
- **Orientation**: "horizontal" and "earlier in the line" assume the
  raster of sheet 1; sheet 8's note raises a possible rotated monitor.
- **Power-up state** of C4, F5, H5 and E5; and **no FPGA build** with this
  module yet. It is not connected in `wheels_game.v`.
