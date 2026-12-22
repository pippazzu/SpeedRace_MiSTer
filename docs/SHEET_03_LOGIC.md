# Sheet 3 logic: R CAR VERTICAL POSITION

What the circuit of sheet 3 does, from the trace
(`docs/trace/SHEET_03_TRACE.md`, 19 November 2026, reviewed the
same day by an independent reading with no wiring change) and its
netlist. The code is `rtl/wheels_rcar_v.v`; the tests are in
`tests/tb_sheet_03.v`. Nothing here comes from MAME or another emulator. Readings marked U<n> are open items of the trace.

## The sheet in short

Three R cars, one 8-bit counter each (B5/A5, B6/A6, B7/A7, 74161), counting
lines. Each counter's carry, CRY 1-3, is a **16-line band**: the car's
place down the screen. The counter's period decides whether the band
moves:

- **up one line a frame**, **stands**, or **down one line a frame**;
- the direction is a latch per car, set when the band touches sheet 2's
  bar below the upper boundary (CRSBR) and cleared when it touches the bar
  above the lower boundary (CRSBL): the cars bounce between the course
  boundaries;
- cars 1 and 2 stand still or move as C8 (74153) chooses from the time
  counter bits W and V and the frame-counter lines D, D2 and D3 of sheet
  4; car 3 always moves;
- car 2 also turns on each rising edge of Z (TP34: the score units reach
  8);
- car 1 stops while a latch, set when car 1 meets a boundary bar and
  released by the input `10`, holds C8's strobe (TP35).

The sheet also makes each car's **window** (its band and its column strobe
from sheet 5) and **bars** inside the windows, on four outputs cut off at
the right edge of the scan.

## What the sheet does

### The counters

For each car the low chip (B5, B6, B7) has ENT = /V BLNK, ENP = +5 and
CLR = +5. The high chip (A5, A6, A7) has ENP = the low chip's carry,
ENT = +5 and CLR = +5. Both are clocked by /H SYNC rising (once a line). So
the 8-bit count advances once on each of the 246 unblanked lines of a frame
(sheet 1) and holds during vertical blanking.

C5c, C6c, C7c = NAND(low carry, high carry) load both chips at count 255:
the high chip takes 0, the low chip D C B A = 1 0 b a. The count restarts at
8 + 2b + a, so the period is **248 − 2b − a counted lines**: 245 for
b a = 1 1, 246 for 1 0, 247 for 0 1. A period of 246 puts the band on the
same lines every frame. 245 moves it up a line a frame, 247 down a line.

The high chip's carry, CRY n, is high for the 16 counts 240-255: a band of
16 lines that starts at the /H SYNC edge of its first line (pixel 64) and
ends at the same edge 16 lines later.

### Direction and speed

| Car | b | a |
|---|---|---|
| 1 | B8b = NAND(B9a Q, C8 1Y) | C8 1Y |
| 2 | B8c = NAND(C8 2Y, B9b Q) | C8 2Y |
| 3 | A9 latch (pin 11) | +5 |

- Q high (after the upper bar): Y high gives 0 1 (247, down), Y low gives
  1 0 (246, still).
- Q low (after the lower bar): Y high gives 1 1 (245, up), Y low gives
  1 0 (still).
- Car 3: 0 1 (down) after the upper bar, 1 1 (up) after the lower one.

**B9a** (7474) has its clock grounded and works as a latch: /PR =
NAND(CRY 1, CRSBR) (A8a, TP43) sets it at the upper bar, and /CLR =
NAND(CRY 1, CRSBL) (B8a, TP42) clears it at the lower bar (TP44 "drops LO
when a car encounters the lower course boundary"). **B9b** is the same for
car 2 (A8d, B8d), with D = /Q clocked by Z: each rising Z turns car 2
(TP50). **A9c/A9d** are a NAND latch for car 3, set by A9b (CRSBR) and
reset by A9a (CRSBL).

The probe notes call TP42, TP43, TP47, TP48, TP51 and TP52 all "upper";
the review found that each car has one gate of each, and reads it as a
fault of the manual (U7, closed).

**C8** (74153): selects B = W, A = V (TP39, TP40: the time counter's
second and first bits). 1C0-1C3 = D2, D3, D3 (U2: or D2), D3; 2C0-2C3 =
D3, D, D3, D2. So which frame-counter line sets a car's speed changes as
the game time counts down. Strobe 2 is grounded; strobe 1 is the RC node
below.

### The boundary latch and C8's strobe (analog)

A4.4 and A4.5 sit on 1K pull-ups, each coupled through 0.1 MF to one of car
1's boundary gates (A8.3, B8.3). A fall of the gate pulls its node low for
about 0.1 ms. A4b and A8b are a NAND latch: a low node sets A4.6 high, and
it stays high while `10` is high (U8: the meaning of `10` is not known).
A4.6 charges the 10 MF through 220 ohm (2.2 ms); the node is C8's strobe 1
(TP35, "LO pulsing HI when one of the R cars encounters the course").
While it is high, 1Y is low and car 1 stands still.

In the test, the node passes 1.4 V about 16 lines after car 1 first touches
the upper bar, just after car 1's load. So car 1 turns and takes one step
down, then stands while `10` is high. When `10` goes low, the node falls
within three frames and car 1 runs down again.

### Windows and bars (outputs cut off)

- WIN1 = RCR 3 · CRY 1 (D7a, D6b), WIN2 = RCR 812 · CRY 2 (A8c, D6f),
  WIN3 = RCR 59 · CRY 3 (D7b, D6a). The RCR inputs come from sheet 5,
  which makes them from sheet 4's column strobes.
- D3.8 = NOR(WIN1, WIN2, WIN3): low in any window (TP60, "dark windows").
- D5.12 = OR of WIN · QB: four 2-line bars in a window (TP61).
- D5.6 = OR of WIN · QC: two 4-line bars (TP62).
- D5.8 = OR of WIN · QD: one 8-line bar (TP63).

The four outputs run off the cut edge; where they go is open (U6, and see
the next section).

## Decided (19 November 2026)

- Sheet 4's CRY 1-3 and the input printed CRY 4 come from sheet 3's four
  cut-off outputs (window and QB/QC/QD bars), the reading that fits TP66
  and TP67. The netlists keep the drawn labels; the game top
  wires it so.

## Not established

- **Where sheet 4's CRY inputs come from (U9).** The netlists join sheet
  4's CRY 1-3 to this sheet's CRY 1-3 bands by the drawn text. That makes
  each R car one matrix row for all its 16 lines, against sheet 4's probe
  notes (TP66, TP67: stripes on each car). This sheet's four cut outputs
  fit instead: the window and the QB, QC and QD bars give rows 1 1 2 2 3 3
  4 4 4 4 3 3 2 2 1 1 down a car (wheels, middle, body), the scheme of
  sheet 8. Nothing left on the scan settles it. The netlists keep the
  drawn labels; the game top will need a decision.
- **U2**: C8 pin 4 is D3 (the netlist) or D2 (module parameter
  `C8_1C2_D2`).
- **U1**: B5 and B6 pin digits read from B7; **U3**: three breaks read as
  joined; **U4**: label glyphs (Z, D, V, /H SYNC, /V BLNK, RCR B12);
  **U5**: designators A9 → B9 and A1 → A4, settled by the layout.
- **U8**: the meaning of `10`. D is sheet 4's D1, settled on the wiring
  on 24 November 2026 (the only frame line with no reader,
  `docs/GAME_TOP.md`); Z, W, V and the RCR inputs have no
  driver yet (sheets 5 and 7).
- **The analog nodes**: the AC-coupled pulse width (`AC_PX` = 910 pixels)
  is an estimate for a full 5 V step; the RC node ignores C8's input
  current and A4.6's output resistance. With a smaller step the coupled
  node may not reach the TTL threshold at all. Not established.
- **Power-up state** of the six counters, B9 and the two latches, and **no
  FPGA build** with this module yet. It is not connected in
  `wheels_game.v`.

## Timing model

"Settled layers": every wire is evaluated as it is once the gates have
settled, and the comparison with the reference is made at the end of
each half pixel.

- The six 74161s, B9 and the two NAND latches are registers. On every clk
  cycle each acts on its asynchronous inputs by level and on an edge of its
  clock wire since the cycle before (/H SYNC rising for the counters, Z
  rising for B9b). What a counter samples on an edge is its input one clk
  cycle before (`_d` copies, /V BLNK included).
- Loop cuts: the A9 latch and the A4b/A8b latch are register pairs that
  settle in one clk cycle (as sheet 2's latches).
- The analog nodes are counted in pixels (`pxl_cen`): the AC-coupled nodes
  as a count from the fall of their gate, and the RC node as a first-order
  step toward 3.4 V or 0.2 V once a pixel with a time constant of 15 750
  pixels (2.2 ms).

## Tests

`tests/tb_sheet_03.v`:

- Sheet 1's own module makes /H SYNC, /V BLNK and the counts at the core's
  rate. CRSBR and CRSBL are made from the V count as sheet 2's note gives
  them (lines 64-79 and 192-207). The reference generated from
  `docs/trace/SHEET_03.net` gets its three analog wires from the module's
  stand-ins and starts in the module's power-up state. 60 wires compared at
  the end of every half pixel: 6 904 772 half pixels over 30 frames, 0
  mismatches, the last three frames with random Z, 10, D, D2, D3, W, V and
  RCR inputs.
- Behaviour on the module:
  - every band is 16 lines;
  - car 3 runs down a line a frame, touches the lower bar and runs up;
  - car 2 runs up;
  - car 1 runs up, touches the upper bar with `10` high (B9a set, TP44),
    takes one step down and stands while the C8.1 node is high (TP35);
    with `10` low the node falls and car 1 runs down;
  - each rising Z turns car 2;
  - cars 1 and 2 stand while D2 and D3 hold 1Y and 2Y low (W = V = 0),
    and car 3 never stands;
  - the bars TP60-TP63 in each window;
  - C8's 1Y on every pixel for both readings of U2.

These tests prove that the module follows the netlist and that the
netlist does what this note says. They cannot prove the readings the
trace marks uncertain.
