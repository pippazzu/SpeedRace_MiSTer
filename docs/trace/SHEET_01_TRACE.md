# Sheet 1 — CLOCK / HORIZ SYNC / VERT SYNC

Source: Midway Wheels schematics, sheet 1. Image:
`schematics/wheels/wheels-sch-p01.png`, 3300 × 2550 pixels, 300 dpi.

**Status:** pin-level trace of every drawn symbol and wire, read
on 11 November 2026 from full-resolution crops (enlarged 2.5 to
7 times, never reduced). It starts from `docs/index/sheet-01.md` and
corrects it in four places (see "Corrections to the index").

Nothing here comes from MAME, another emulator or another core.

**Netlist:** `docs/trace/SHEET_01.net` is the machine-readable half of
this trace (format: `docs/NET_NAMES.md`). It was written from the tables
below on 12 November 2026 without reading the scan
again, and it settles nothing that is open here. Where a printed pin
number is uncertain (U2, U3, U4, U13, U14) the netlist uses the reading
given in this trace and says so in a comment; for U3 that is the review's
best reading, M6.5 on 256(H) and M6.6 on 4(H), still uncertain. No wire
name contains one of those pin numbers. `scripts/net2v.py` generates
`tests/sheet_01_reference.v` from the netlist.

## Independent review

**11 November 2026.** Independent second reading. Every row of every table was
checked against `schematics/wheels/wheels-sch-p01.png` by finding the pin
on the scan and following the wire, using full-resolution crops enlarged
3 to 12 times (never reduced). The part numbers were also checked on the
board layout `wheels-ops-p06.png` at full resolution, and the crystal note
on `wheels-ops-p14.png`. Nothing from MAME, emulators or other cores was
used. Corrections are marked in place as
`[Review: ...]`; the original wording is kept.

**Result: no correction changes the logic.** Every connection, gate
function, inverter direction, flip-flop clock and Q / /Q assignment, reset
rail, decode value (454, 261, 16·64, 16(V)) and sync / blank equation in
the trace agrees with the scan.

### Corrections (coordinates and certainty only)

1. **COMP SYNC label boxes.** The trace gave /COMP SYNC
   (3060,1805,3150,1830) and COMP SYNC (3060,1840,3150,1865). On the scan
   the barred label has its bar at y 1818–1822 and its letters at
   y 1824–1834, x 3076–3154; the plain label has its letters at
   y 1865–1876, x 3076–3153, sitting on its wire at y≈1877. The second
   box misses the text. Corrected boxes: /COMP SYNC (3072,1814,3158,1838),
   COMP SYNC (3072,1862,3158,1880). Which net drives which label is
   unchanged (E4.8 → barred, D4.6 → plain). Crop (3040,1790,3180,1900).
2. **End of the 1(H) wire.** The trace said the vertical ends near
   y≈1265. The ink ends at y≈1253. Crop (1340,1060,1540,1280). No effect:
   1(H) still goes nowhere on this sheet.
3. **Crystal row coordinates.** The trace's "node A (830,1085 riser at
   x≈788)" is unclear. The crystal is on the top row y≈970; node A is the
   riser x≈790 from (790,970) down to (790,1083), with a dot at
   (790,1026) where the left 330 Ω joins; the bottom end turns right into
   inverter 1's input. Crop (780,880,1060,1140). Same connection.
4. **"clear" was too strong in three places**; new uncertainty marks
   U13, U14 and U15 are added to the Unresolved list (7493 output pin
   digits; F3 lower-gate input digits; three short breaks in thin wires).
   The readings themselves are unchanged.

### Checked and confirmed

- **Designators and parts**: all 17 positions and part numbers, on the
  sheet and on the layout (each slot cropped at full resolution from
  `wheels-ops-p06.png`: C9 7404, C3 74107, M8 7493, M7 7493, J3 74107,
  M6 7430, K7 7474, K4 7404, M5 7400, L7 7493, L8 7493, M1 7404,
  K3 7410, K2 7474, F3 7402, D4 7486, E4 7404).
- **Pin numbers against the 74xx pinouts**: 7493 (14, 1, 2, 3, 5, 10 and
  the order 12, 9, 8, 11), 74107 (8, 9, 11, 10, 5, 6 and 1, 12, 4, 13, 3,
  2), 7430 (inputs 1–6, 11, 12, output 8), 7474 (1–6), 7400 (all four
  gates), 7410 (3,4,5→6 and 9,10,11→8), 7402 (5,6→4 and 2,3→1), 7486
  (4,5→6), 7404 (5→6, 3→4, 1→2, 13→12, 11→10, 9→8, and the oscillator's
  1→2 and 9→8).
- **Oscillator**: nodes A, B, C, D as described; the C9.8 → C3.9 wire
  crosses the +5 riser at (1132,1140) with no dot (the dots are at pins 8
  and 11 only), crop (1100,1090,1200,1190).
- **CLK net**: one dot only on the vertical x≈1272 below the top, at
  (1272,1591); the rows y≈1325, 1410, 1523, 1649, 1677 cross it without
  a dot. Crop (1210,1300,1340,1700).
- **H counter**: clock chain C3.5 → M8.14, M8.11 → M7.14, M7.11 → J3.9;
  both QA → clock B loops; the reset rail y≈975 to all four R0 pins and
  to K7.6.
- **M6 inputs**, each vertical followed to its corner or dot: 256(H)
  (x≈1751 from the row y≈1313), 128(H) (x≈1722), 64(H) (dot (1695,1410)),
  4(H) (x≈1441, corner y≈1439), 2(H) (x≈1413, corner y≈1467); pins 1, 2,
  3 to +5. 16(H) and 32(H) cross the rows y≈1410, 1440, 1467 with no dot.
  Crops (1600,1330,1800,1540), (1360,1290,1520,1490).
- **K7**: D = M6.8, clock = CLK with no bubble, /PR and /CLR to +5,
  pin 5 (Q) to the dot (2030,1453), pin 6 (/Q, marked with a bar inside
  the box) across x≈2030 with no dot to the dot (2072,1510). So /H RST =
  K7.5 goes to J3.10, M5.5 and the label; H RST = K7.6 goes to the H
  reset rail, L7.14, K2.3 and the label.
- **M5**: 12 = 16(H) (via x≈1638 → row y≈1523 → x≈1230), 13 = 64(H) (dot
  (1188,1410) → x≈1188), 11 → 1; cross-coupling 3 → 4 and 6 → 2; 5 =
  /H RST; 6 → 9 and the H BLNK rail; 10 = 32(H); 8 → D4.5 and /H SYNC.
- **V counter**: clock chain H RST → L7.14, L7.11 → L8.14, L8.11 →
  J3.12; reset rail y≈976 to all four R0 pins and to K2.6.
- **K3 (3,4,5→6)**: 3 = 256(V), 4 = 4(V) (dot (2340,1384) and dot
  (2650,1385)), 5 = 1(V). The 256(V) drop at x≈2649 ends at y≈1357 and
  does not reach the dot at (2650,1385): there is white paper between
  y≈1358 and y≈1380. Crop (2500,1290,2700,1520).
- **K2**: D = K3.6, clock = H RST from the dot (2790,1541), pin 5 (Q) to
  J3.13 and the barred V RST label, pin 6 (/Q) to the dot (2973,1442),
  the V reset rail, F3.6 and the plain V RST label. The K2.5 row crosses
  the vertical x≈2973 at y≈1386 with no dot.
- **F3**: 6 = V RST, 5 = F3.1, 4 → 3 and /V BLNK; 2 = 16(V), 1 → 5,
  K3.11 and V BLNK.
- **K3 (9,10,11→8)**: 10 = 4(V) (x≈2649 from the dot (2650,1385)),
  11 = V BLNK, 9 = /8(V). The K3.10 wire crosses the V BLNK riser at
  (2691,1737) with no dot. D4 and E4 as described.
- **K4 and M1**: all seven inverters point left (input on the right,
  bubble and label on the left), with the pin pairs and input nets as
  listed; all seven labels have overbars.
- **Right-edge labels**: order from the top /V RST, V RST, H RST, /H RST,
  /V BLNK, V BLNK, /V SYNC, /COMP SYNC, COMP SYNC, /H SYNC, H BLNK, each
  on the net the trace gives. Bars as in U6.
- **Test points**: all 15 leader ends are where the trace says, and the
  probe-note text is transcribed correctly (crops (200,260,1000,560),
  (1040,260,1860,600), (1900,260,2720,600), (2760,260,3300,600)). The
  logic-probe levels agree with the traced polarities: TP5, TP7, TP11,
  TP12, TP13 and TP15 "LO and pulsing" are nets that are low most of the
  time (H RST, H BLNK, 256(V), V RST, V BLNK, COMP SYNC); TP8 and TP14
  "HI and pulsing" are /H SYNC and /V SYNC.
- **Crystal note** on `wheels-ops-p14.png` (250,1130,1500,1240):
  "(14.318 MHZ)", clear.
- **Nothing else is drawn on the sheet**: besides the circuit, the three
  section titles, the probe notes and the border there are no further
  symbols, notes or title block.

### Could not verify

- The crystal value from the sheet's own print (U1): the blots read
  something like "? 314 MHz"; only the ops manual gives 14.318.
- C9 inverter 1's input pin number (U2), M6's pin numbers on 256(H) and
  4(H) (U3; best reading 5 on top and 6 fourth, not certain), the third
  letter of the "CLK"/"CLR" wire label (U5), L8's digit from the sheet
  (U7), the merged overbars (U6). In each case the wire or the layout
  fixes the meaning, as the trace says.
- Test point 4's video note against the circuit (U9): agreed, it does not
  fit; not settled. The leader does end on the J3.5 wire, at
  (1905,1172), not on J3.6.
- Test point 6's video note (U10): see the review remark there.
- The cut-off notes of test points 12 and 13 (U11).
- Outside this sheet: the layout page has handwritten modification notes
  around C9 and D9 ("LIFT PINS 10 & 11", "SOLDER JUMPERS TO PC BOARD", a
  1K to +5; `wheels-ops-p06.png`, about (600,1700,1700,2000)). Sheet 1
  shows none of it and uses only C9 pins 1–4, 8 and 9. Not examined
  here; it belongs to whichever sheet uses the rest of C9.

## Conventions

- Boxes are `(x0,y0,x1,y1)` in pixels of the sheet image. Single points are
  `(x,y)`, good to about 3 px.
- `/NAME` is an overbar. `Xn.p` is pin p of the IC at board position Xn.
- **Check** column: "clear" means read without doubt. "wire" means the
  printed number or label is blurred but the wire was followed end to end,
  so the connection is certain even where the print is not. "uncertain"
  rows point to the Unresolved list (U1…).
- Power pins are listed only where the sheet draws them.
- A junction needs a dot. Thick lines ending in a circled number are
  test-point leaders, not wires.

## Evidence boxes

| What | Box |
|---|---|
| Oscillator (crystal, 2 × 330 Ω, 0.1 µF, 100 pF, C9) and C3 | (780,880,1340,1260) |
| M8, M7 and the H reset rail | (1280,940,1800,1300) |
| J3 (H half), 256(H) and /256(H) labels, H RST riser | (1740,940,2120,1300) |
| K4 (H side), /8(H) and /64(H) labels | (940,1240,1500,1640) |
| M6 inputs | (1400,1240,1900,1640); pin numbers (1720,1320,1900,1580) |
| M6 output, K7 | (1700,1240,2140,1640) |
| M5 12,13→11 and the M5 latch | (1160,1540,1640,1860) |
| M5 9,10→8 | (1560,1540,2040,1860) |
| CLK wire end, TP6, TP7, bottom rail | (1160,1820,2200,2020) |
| L7 | (2040,940,2540,1300); designator (2240,1080,2440,1180) |
| L8, J3 (V half), 256(V) and /256(V) labels | (2440,940,2940,1300); designator (2490,1080,2690,1180) |
| V reset rail's right end, TP12 | (2900,940,3200,1320) |
| K4 (V side), M1, the /2(V) … /128(V), /8(V) labels | (2060,1260,2540,1660) |
| K3 3,4,5→6 and K2 | (2500,1260,2980,1660) |
| M1 output riser, /8(V) route | (1820,1560,2300,1900) |
| F3 latch | (2260,1560,2740,1900) |
| K3 9,10,11→8, D4, E4 | (2660,1560,3180,1900) |
| Output labels | (2950,1345,3110,1460), (2950,1510,3110,1590), (2950,1625,3110,1700), (2950,1735,3110,1780), (2950,1890,3110,1930), (2950,1960,3110,2000), (3040,1790,3180,1880) [Review: the last box should reach y=1900 to hold the COMP SYNC wire and the end of the TP15 leader: (3040,1790,3180,1900)] |
| Board layout, rows L and M | `wheels-ops-p06.png` (1050,340,1450,450), (1050,120,1850,230) |
| Crystal note | `wheels-ops-p14.png` (250,1130,1500,1240) |

## Designators and parts

All 17 positions agree with the board layout (`docs/index/BOARD_LAYOUT.md`,
and the layout crops above for rows L and M).

| Pos | Part printed | Sections on this sheet | Layout | Check |
|---|---|---|---|---|
| C9 | "04" | 3 inverters | 7404 | clear |
| C3 | "(107)" | 1 JK (pins 8,9,10,11,5) | 74107 | clear |
| M8 | 7493 | whole | 7493 | clear |
| M7 | 7493 | whole | 7493 | clear |
| J3 | "(107)" | both JKs: H half pins 8,9,10,11,5,6; V half pins 1,12,13,4,3,2 | 74107 | clear |
| M6 | 7430 | whole | 7430 | clear |
| K7 | "(74)" | 1 D flip-flop (pins 1–6) | 7474 | clear |
| K4 | "04" | all 6 inverters | 7404 | clear |
| M5 | 7400 | all 4 NANDs | 7400 | clear |
| L7 | 7493 | whole | 7493 | clear (designator "L 7", two lines) |
| L8 | 7493 | whole | 7493 | uncertain digit (U7) |
| M1 | "04" | 1 inverter (5→6) | 7404 | clear |
| K3 | 7410 | 2 NANDs (3,4,5→6 and 9,10,11→8) | 7410 | clear |
| K2 | "(74)" | 1 D flip-flop (pins 1–6) | 7474 | clear |
| F3 | 7402 | 2 NORs (5,6→4 and 2,3→1) | 7402 | clear |
| D4 | 7486 | 1 XOR (4,5→6) | 7486 | clear |
| E4 | "04" | 1 inverter (9→8) | 7404 | clear |

## CLOCK

Crystal oscillator of the usual two-inverter kind. Box (780,880,1340,1260).

| Part | Connection | Check |
|---|---|---|
| XTAL | between node A (830,1085 riser at x≈788) and the 100 pF capacitor [Review: the crystal is on the top row y≈970; node A is the riser x≈790 from (790,970) to (790,1083), dot at (790,1026). Same connection] | value uncertain (U1) |
| 100 pF | from the crystal to node C (x≈1092) | clear |
| 330 Ω (left) | node A to node B (x≈898) | clear |
| 330 Ω (right) | node D (x≈980) to node C | clear |
| 0.1 µF | node B to node D | clear |
| C9 inverter 1 | in from node A, printed pin "1" (U2); out pin 4 to node B | uncertain (U2) |
| C9 inverter 2 | in pin 1 from node D; out pin 2 to node C | clear |
| C9 inverter 3 | in pin 9 from node B; out pin 8 to C3.9 | clear |

So: A = crystal + 330 Ω + inverter 1 input; B = inverter 1 output +
330 Ω + 0.1 µF + C9.9; D = 0.1 µF + 330 Ω + C9.1; C = C9.2 + 330 Ω +
100 pF.

**C3, 74107, second half** (7493-style box, "(107)"). Box (1160,1080,1240,1200).

| Pin | 74107 function | Connects to | Check |
|---|---|---|---|
| 8 | 2J | +5 | clear |
| 9 | 2CLK (falling edge) | C9.8 | clear |
| 11 | 2K | +5 | clear |
| 10 | 2/CLR | +5 (same riser as 8, 11; loop under the box) | clear |
| 5 | 2Q | net **CLK**: junction (1274,1112) | clear |
| 6 | 2/Q | not drawn | – |

Net CLK = C3.5 goes to: M8.14; down the vertical x≈1272 to a dot at
(1272,1592), from there right on y≈1594 to K7.3 (this wire carries the
printed label read "CLK", U5); and on down to the wire end labelled
**CLK** at (1270,1975,1335,1995), which leaves the sheet. TP1 is on the
C3.5 → M8.14 wire.

J = K = 1, so C3 divides the crystal by two.

## HORIZ SYNC

### M8 and M7, 7493

Pinout check: 14 = clock A, 1 = clock B, 2 and 3 = R0(1), R0(2) (reset to
0 when both high), 12/9/8/11 = QA/QB/QC/QD, 5 = Vcc, 10 = ground. The sheet
draws pin 10 to a ground symbol and pin 5 to +5 on all four 7493s: correct.

| Pin | M8 connects to | M7 connects to | Check |
|---|---|---|---|
| 14 | CLK (C3.5) | M8.11 (via (1525,1200) → (1525,1115)); TP2 on this wire | clear |
| 1 | M8.12, loop under the chip, dot at (1387,1200) | M7.12, same loop, dot at (1639,1200) | clear |
| 2, 3 | tied (dot (1471,1044)); up to the **H reset rail** y≈975 | tied; up to the rail, dot (1723,975) | clear |
| 12 | **1(H)**, vertical x≈1387 | **16(H)**, x≈1639 | clear [Review: wires clear; the printed digits of pins 9 and 8 are blots on M8, see U13] |
| 9 | **2(H)**, x≈1414 | **32(H)**, x≈1667 | clear |
| 8 | **4(H)**, x≈1442 | **64(H)**, x≈1695 | clear |
| 11 | **8(H)**, x≈1470; also to M7.14 | **128(H)**, x≈1723; also to J3.9 on y≈1200; TP3 on this wire | clear |

The H reset rail runs on y≈975 from x≈1471 to x≈2073 and joins the
vertical x≈2073, which is K7.6 (net **H RST**). TP5 is on that vertical.

### J3, 74107, second half

Box (1810,1140,1890,1260).

| Pin | Function | Connects to | Check |
|---|---|---|---|
| 8 | 2J | +5 | clear |
| 11 | 2K | +5 (same riser) | clear |
| 9 | 2CLK | 128(H) (M7.11) | clear |
| 10 | 2/CLR | down to y≈1285, right to the vertical x≈2030 = K7.5 (net **/H RST**) | clear |
| 5 | 2Q | **256(H)** (label box (1880,1150,1990,1180)); dot (1918,1172), vertical down to M6; TP4 leader ends on this wire | clear |
| 6 | 2/Q | **/256(H)** label only (1880,1205,1990,1235) | clear |

### Where the H counter outputs go

| Net | Goes to | Check |
|---|---|---|
| 1(H) | label only (vertical ends near y≈1265) [Review: the ink ends at y≈1253] | clear |
| 2(H) | M6 pin "4" at y≈1467 | clear |
| 4(H) | M6 at y≈1439 (pin 5 or 6, U3) | wire |
| 8(H) | corner at (1470,1326), left on y≈1326 to K4.5 | wire (U8) |
| 16(H) | down to (1637,1524), left to (1230,1524), down to (1230,1648), right to M5.12 | wire (U4) [Review: confirmed, but the row has a short break just right of the CLK vertical, see U15] |
| 32(H) | long vertical x≈1666 down to (1666,1762), then to M5.10 | clear |
| 64(H) | ends in a dot at (1695,1410) on the row y≈1410. That row runs from K4.3 to M6.12, with a second dot at (1188,1410): vertical down to (1188,1677), right to M5.13 | clear |
| 128(H) | (1723,1384) to M6.11; J3.9 | clear |
| 256(H) | vertical x≈1918 down to y≈1313, left to x≈1752, down to M6's top input at y≈1356 (pin 5 or 6, U3) | wire |

### K4, 7404 (H side)

Both symbols point **left**: the input is on the right and the bubbled
output on the left, feeding the label. Box (1060,1290,1140,1440).

| In | Out | Input net | Output label | Check |
|---|---|---|---|---|
| 5 | 6 | 8(H) | **/8(H)** (965,1295,1035,1330), overbar present | wire; pins clear |
| 3 | 4 | 64(H) | **/64(H)** (960,1380,1045,1415), overbar present | wire; pins clear |

### M6, 7430

Eight-input NAND, AND body with output bubble. Pins top to bottom as
printed, box (1720,1320,1900,1580):

| Pin as printed | Net | Check |
|---|---|---|
| "5" or "3" (top) | 256(H) | uncertain number (U3), wire certain |
| 11 | 128(H) | clear |
| 12 | 64(H) | clear |
| "5" or "6" | 4(H) | uncertain number (U3), wire certain |
| 4 | 2(H) | clear |
| 1, 2, 3 | tied together, to +5 (dot (1750,1523)) | clear |
| 8 (output) | K7.2 | clear |

M6.8 = /(256(H) · 128(H) · 64(H) · 4(H) · 2(H)): low at a count of
256+128+64+4+2 = **454**. 1(H), 8(H), 16(H) and 32(H) are not connected
to M6.

### K7, 7474, one half

Box (1920,1380,2000,1560). 7474 half 1: 1 = /CLR, 2 = D, 3 = CLK (rising
edge), 4 = /PR, 5 = Q, 6 = /Q.

| Pin | Connects to | Check |
|---|---|---|
| 2 (D) | M6.8 | clear |
| 3 (CLK) | CLK (C3.5), via (1272,1592) → y≈1594 → (1889,1594) → up to (1889,1483) | clear |
| 4 (/PR) | +5 | clear |
| 1 (/CLR) | +5 | clear |
| 5 (Q) | net **/H RST**: dot (2030,1453) on the vertical x≈2030 | clear |
| 6 (/Q) | net **H RST**: crosses x≈2030 without a dot, dot (2073,1511) on the vertical x≈2073 | clear |

Net **/H RST** (K7.5), vertical x≈2030 from y≈1285 to y≈1622:
- top: J3.10 (/CLR of the 256(H) flip-flop);
- dot (2030,1568): right on y≈1568 to the label **/H RST**
  (2985,1550,3080,1580);
- bottom: left on y≈1622 to (1440,1622), down to M5.5.

Net **H RST** (K7.6), vertical x≈2073 from y≈975 to y≈1540:
- top: the H reset rail (M8.2, M8.3, M7.2, M7.3);
- dot (2073,1115): right to L7.14;
- bottom: right on y≈1540 to the label **H RST** (2985,1520,3080,1550);
  dot (2790,1540): up to K2.3.

### M5, 7400

Box (1310,1630,1790,1820). All four are AND bodies with an output bubble.

| Gate | Inputs | Output | Check |
|---|---|---|---|
| 12,13→11 | 12 = 16(H), 13 = 64(H) | pin 11 to M5.1; TP6 | wire (U4) |
| 1,2→3 | 1 = M5.11, 2 = M5.6 | pin 3 to M5.4 only | clear |
| 4,5→6 | 4 = M5.3, 5 = /H RST (K7.5) | pin 6: M5.2 (cross-coupling); M5.9; down x≈1623 to the bottom rail y≈1988, right to the label **H BLNK** (2965,1975,3035,1995); TP7 on the rail | clear |
| 9,10→8 | 9 = M5.6, 10 = 32(H) | pin 8: right to (1903,1777), down; dot (1903,1847): right on y≈1847 to D4.5; on down to (1903,1918), right to the label **/H SYNC** (2970,1895,3035,1920); TP8 | clear |

The M5.11 → M5.1 wire crosses the /H RST drop (x≈1440) and the TP6
leader without a junction other than the leader's end.

The latch M5 (1,2→3) / (4,5→6): /H RST low forces pin 6 high; pin 11 low
(16(H) and 64(H) both high) forces pin 3 high, which with /H RST high
sends pin 6 low. So **H BLNK = M5.6** goes high at the H reset and low at
the first count with 16(H)·64(H), which is 80.

**/H SYNC = M5.8** = /(H BLNK · 32(H)).

## VERT SYNC

### L7 and L8, 7493

| Pin | L7 connects to | L8 connects to | Check |
|---|---|---|---|
| 14 | H RST (K7.6), from the dot (2073,1115) | L7.11 (via (2424,1202) → (2424,1115)); TP9 on this wire | clear |
| 1 | L7.12 loop | L8.12 loop | clear |
| 2, 3 | tied; up x≈2369 to the **V reset rail** y≈976 | tied; up to the rail, dot (2620,976) | clear |
| 12 | **1(V)**, x≈2283 | **16(V)**, x≈2536 | clear [Review: wires clear; several printed output-pin digits are blots, see U13] |
| 9 | **2(V)**, x≈2311 | **32(V)**, x≈2564 | clear |
| 8 | **4(V)**, x≈2340 | **64(V)**, x≈2593 | clear |
| 11 | **8(V)**, x≈2367; also to L8.14 | **128(V)**, x≈2621; dot (2621,1202), right to J3.12; TP10 on this wire | clear |

The V reset rail runs on y≈976 from x≈2369 to x≈2973 and turns down the
vertical x≈2973, which is K2.6 (net **V RST**). TP12 is on that vertical.

### J3, 74107, first half

Box (2700,1140,2790,1260). 74107 half 1: 1 = J, 12 = CLK, 4 = K, 13 = /CLR,
3 = Q, 2 = /Q.

| Pin | Connects to | Check |
|---|---|---|
| 1 (J), 4 (K) | +5 | clear |
| 12 (CLK) | 128(V) (L8.11) | clear |
| 13 (/CLR) | down to y≈1286, right to (2930,1286), down to the dot (2930,1386) on K2.5 (net **/V RST**) | clear |
| 3 (Q) | **256(V)** (label (2780,1155,2880,1185)); dot (2817,1172), vertical down; TP11 | clear |
| 2 (/Q) | **/256(V)** label only (2780,1210,2880,1240) | clear |

### Where the V counter outputs go

| Net | Goes to | Check |
|---|---|---|
| 1(V) | down to (2283,1413), right on y≈1413 to K3.5 | clear |
| 2(V) | down to (2311,1329), left to K4.1 | clear |
| 4(V) | ends in a dot (2340,1385) on the row y≈1385: left to K4.13, right to K3.4. Second dot (2650,1385): thick vertical down to (2648,1735), right to K3.10 | clear [Review: confirmed, but the row has a short break just right of the dot (2340,1384), see U15] |
| 8(V) | long vertical x≈2367 down to (2367,1623), left to M1.5 | clear |
| 16(V) | (2536,1357), left on y≈1357 to (2410,1357), down x≈2410 to (2410,1779), right to F3.2 | clear |
| 32(V) | label only | clear |
| 64(V) | (2593,1442), left on y≈1442 to K4.11 | clear |
| 128(V) | J3.12; (2621,1497), left on y≈1497 to K4.9 | clear |
| 256(V) | vertical x≈2817 down to y≈1315, left to x≈2650, down to K3.3 at y≈1357 | clear |

### K4 (V side) and M1, 7404

All five point left: input on the right, bubbled output on the left to
the label. Box (2100,1290,2260,1680).

| IC | In | Out | Input net | Output label | Check |
|---|---|---|---|---|---|
| K4 | 1 | 2 | 2(V) | **/2(V)** (2120,1300,2170,1340) | wire; pins clear |
| K4 | 13 | 12 | 4(V) | **/4(V)** (2120,1360,2170,1395) | wire; pins clear |
| K4 | 11 | 10 | 64(V) | **/64(V)** (2115,1415,2170,1450) | wire; pins clear |
| K4 | 9 | 8 | 128(V) | **/128(V)** (2110,1470,2170,1505) | wire; pins clear |
| M1 | 5 | 6 | 8(V) | **/8(V)** (2110,1595,2150,1630); dot (2172,1623): down to (2172,1820), right on y≈1820 to (2648,1820), up to K3.9 at y≈1793 | wire; pins clear |

Every label on these seven K4/M1 outputs has an overbar, and its digits
are fixed by the wire, not by the blurred print.

### K3 (3,4,5→6) and K2

K3 is an AND body with an output bubble, box (2670,1340,2760,1430).
7410: 3,4,5→6 and 9,10,11→8 are real sections.

| Pin | Connects to | Check |
|---|---|---|
| K3.3 | 256(V) | clear |
| K3.4 | 4(V) | clear |
| K3.5 | 1(V) | clear |
| K3.6 | K2.2 | clear |

K3.6 is low at a count of 256+4+1 = **261**.

K2, 7474 half 1, box (2820,1310,2900,1520):

| Pin | Connects to | Check |
|---|---|---|
| 2 (D) | K3.6 | clear |
| 3 (CLK) | H RST (K7.6), from the dot (2790,1540) | clear |
| 4 (/PR), 1 (/CLR) | +5 | clear |
| 5 (Q) | net **/V RST**: dot (2930,1386) up to J3.13; right to the label **/V RST** (2995,1355,3080,1390) | clear |
| 6 (/Q) | net **V RST**: dot (2973,1442) on the vertical x≈2973; right to the label **V RST** (2995,1415,3080,1450) | clear |

Net **V RST** (K2.6), vertical x≈2973 from y≈976 to y≈1597:
- top: the V reset rail (L7.2, L7.3, L8.2, L8.3);
- bottom: left on y≈1597 to (2452,1597), down to F3.6.

The H RST and /H RST rows (y≈1540, y≈1568) cross this vertical on their
way to their labels, with no dot.

### F3, 7402 latch

Box (2470,1620,2560,1800). Both are OR bodies with an output bubble (NOR).
7402: 2,3→1 and 5,6→4 are real sections.

| Gate | Inputs | Output | Check |
|---|---|---|---|
| 5,6→4 | 6 = V RST (K2.6), 5 = F3.1 | pin 4: F3.3; right on y≈1653 to the label **/V BLNK** (2970,1630,3035,1660) | clear |
| 2,3→1 | 3 = F3.4, 2 = 16(V) | pin 1: F3.5; dot (2593,1763); right to the dot (2691,1763) = K3.11, up x≈2691 to y≈1680, right to the label **V BLNK** (2970,1665,3035,1685); TP13 | clear [Review: wires clear; which input digit is 2 and which is 3 is not legible, see U14] |

V RST high forces pin 4 low, and pin 1 goes high (16(V) is low after the
reset). 16(V) high forces pin 1 low, and pin 4 goes high. So
**V BLNK = F3.1** is high from the V reset until the count reaches 16.

### K3 (9,10,11→8), D4, E4

| Pin | Connects to | Check |
|---|---|---|
| K3.10 | 4(V) | clear |
| K3.11 | V BLNK (F3.1) | clear |
| K3.9 | /8(V) (M1.6) | clear |
| K3.8 | dot (2831,1765): right to the label **/V SYNC** (2970,1745,3035,1770); down to D4.4; TP14 | clear |
| D4.4 | /V SYNC (K3.8) | clear |
| D4.5 | /H SYNC (M5.8), row y≈1847 | clear |
| D4.6 | dot (2972,1835): E4.9; down and right to the label **COMP SYNC** (3060,1840,3150,1865) [Review: label box is (3072,1862,3158,1880), on the wire y≈1877]; TP15 | clear |
| E4.9 → E4.8 | label **/COMP SYNC** (3060,1805,3150,1830) [Review: label box is (3072,1814,3158,1838), on the wire y≈1833] | clear |

**/V SYNC = K3.8** = /(V BLNK · 4(V) · /8(V)).
**COMP SYNC = D4.6** = /V SYNC ⊕ /H SYNC (XOR symbol, 7486 4,5→6).

## Off-sheet and named signals

Sheet 1 has no signal inputs. Everything starts at the crystal.

| Label as drawn | Driven by | Overbar on the print | Check |
|---|---|---|---|
| CLK (wire end, bottom left) | C3.5 | none | clear |
| 1(H) 2(H) 4(H) 8(H) | M8.12, .9, .8, .11 | – | clear |
| 16(H) 32(H) 64(H) 128(H) | M7.12, .9, .8, .11 | – | clear |
| 256(H), /256(H) | J3.5, J3.6 | bar on the second | clear |
| /8(H), /64(H) | K4.6, K4.4 | bars | wire |
| 1(V) 2(V) 4(V) 8(V) | L7.12, .9, .8, .11 | – | clear |
| 16(V) 32(V) 64(V) 128(V) | L8.12, .9, .8, .11 | – | clear |
| 256(V), /256(V) | J3.3, J3.2 | bar on the second | clear |
| /2(V), /4(V), /64(V), /128(V) | K4.2, .12, .10, .8 | bars | wire |
| /8(V) | M1.6 | bar | wire |
| /V RST, V RST | K2.5, K2.6 | bar on the first (merged with the letters) | clear by wire; print U6 |
| H RST, /H RST | K7.6, K7.5 | bar on the second (merged) | clear by wire; print U6 |
| /V BLNK, V BLNK | F3.4, F3.1 | bar on the first (merged) | clear by wire; print U6 |
| /V SYNC | K3.8 | bar (merged) | clear by wire; print U6 |
| /COMP SYNC, COMP SYNC | E4.8, D4.6 | clear bar on the first | clear |
| /H SYNC | M5.8 | clear bar | clear |
| H BLNK | M5.6 | no bar seen | clear by wire; print U6 |

## Test points

Probe notes as printed at the top of the sheet. "At" is where the leader
ends on the scan.

| TP | Logic probe | Video probe | At | Agrees with the trace? |
|---|---|---|---|---|
| 1 | HI, LO and pulsing | – | CLK, C3.5 → M8.14 wire near (1300,1108) | yes |
| 2 | HI, LO and pulsing | – | M8.11 → M7.14 wire | yes |
| 3 | HI, LO and pulsing | Alternating light and dark vertical columns approximately 3½ inches wide | 128(H) wire at (1752,1200) | yes: 128-pixel columns |
| 4 | HI, LO and pulsing | Divides CRT approximately in half where left half is light and right half is dark | J3.5 wire, 256(H), near (1903,1172) | **no**, see U9 |
| 5 | LO and pulsing | Narrow white vertical line at extreme right edge of course | H RST vertical x≈2073 | yes |
| 6 | HI, LO and pulsing | Produces five vertical columns where on[e] is visible to the left of the score, two are in center of CRT | M5.11 wire at (1422,1663) | not checked (U10) |
| 7 | LO and pulsing | – | bottom rail y≈1988 (H BLNK) | yes |
| 8 | HI and pulsing | – | M5.8 wire (/H SYNC) | yes |
| 9 | HI, LO and pulsing | Alternating light and dark horizontal bars approximately ½ inch wide | L7.11 → L8.14 wire (8(V)) | yes: 8-line bars |
| 10 | HI, LO and pulsing | Divides CRT in half vertically where top half is dark and bottom half is light | 128(V) wire at (2645,1200) | yes |
| 11 | LO and pulsing | Narrow light horizontal bar at bottom of CRT | J3.3, 256(V) | yes: lines 256–261 |
| 12 | LO and pulsing | Single light horizon… CRT (cut off by the scan) | V RST vertical x≈2973 | yes |
| 13 | LO and pulsing | Narrow light horizo… CRT (cut off by the scan) | F3.1 wire (V BLNK) near (2613,1763) | yes |
| 14 | HI and pulsing | – | K3.8 (/V SYNC) at (2831,1765) | yes |
| 15 | LO and pulsing | – | COMP SYNC (D4.6) | yes |

The notes for TP3, 5, 9, 10 and 11 show that the H signals make vertical
columns and the V signals horizontal bars, with "bottom" at the high V
counts. So the monitor is mounted unrotated, and a HI level shows light.

## Corrections to the index (`docs/index/sheet-01.md`)

1. **L7 and L8 (both 7493) are on this sheet**: they are the V counter.
   The index named them only as sources of the (V) labels and left them
   out of the IC table, so `docs/SHEET_INDEX.md` reported L7 as "not found
   on any sheet". That open point is closed. (Sheet 9's "L8 7400" is a
   separate question for the sheet 9 trace.)
2. **The K4 and M1 labels are outputs, not inputs.** All seven inverters
   are drawn pointing left. /8(H), /64(H), /2(V), /4(V), /64(V), /128(V)
   and /8(V) are made here. The M1 label, "?(V)" in the index, is /8(V).
   The pin pairs are the normal 7404 ones (5→6, 3→4, 1→2, 13→12, 11→10,
   9→8), not swapped.
3. **The wire label "CLR" near M5 reads "CLK"** (U5). The wire is K7's
   clock, from C3.5.
4. Test point 7 is on the H BLNK rail, TP5 on H RST, TP12 on V RST.

## Unresolved

- **U1. Crystal value.** The print above the crystal, box
  (800,880,980,940), reads "XTAL" over something like "?.3?4 MHz". The
  digits cannot be read: "14.318", "14.314" and "4.314" all fit the
  blots. **Settled on 11 November 2026 from the ops manual,
  page 14**, `wheels-ops-p14.png` (250,1130,1500,1240): "(14.318 MHZ)",
  typewritten and clear. The sheet print itself stays unread.
- **U2. C9 inverter 1 input pin.** Printed digit at (818,1085) looks like
  "1"; the second inverter's input is also "1". A 7404 output on pin 4 has
  its input on pin 3. No effect on the logic.
- **U3. M6 pin numbers on 256(H) and 4(H).** Box (1720,1320,1900,1580).
  The top number looks like "5" or "3" and the fourth like "5" or "6";
  "3" is printed clearly on the bottom input, so the two are 5 and 6 in
  some order. All eight inputs of a 7430 are equivalent: no effect.
  [Review, 11 November 2026: agreed. The best reading is 5 on top and 6
  fourth, crop (1700,1320,1920,1560), but neither digit is certain.]
- **U4. M5 pin on 16(H).** Printed "1?" at (1318,1640); with 13 on the
  other input and 11 on the output it is 12.
- **U5. "CLK" label** at (1300,1575,1360,1600): three blurred letters,
  read "CLK" (the index read "CLR"). The wire runs from C3.5 to K7.3
  whatever the label says.
- **U6. Overbars on the right-edge labels.** On /V RST, /H RST, /V BLNK
  and /V SYNC the bar is merged with the top of the letters; H BLNK and
  the lower V BLNK show none. The polarities used are from the wiring
  (which flip-flop or latch output drives each label) and they agree with
  every bar that can be seen.
- **U7. L8's digit.** Box (2490,1080,2690,1180): "L" with a blot under
  the "7493", read 8. The layout has 7493s at L7 and L8 only in row L
  (`wheels-ops-p06.png` (1050,340,1450,450)), and L7 is the other counter.
- **U8. Crossings read as no junction.** The /8(H) inverter's input row
  y≈1326 crosses 2(H) at (1414,1326) and 4(H) at (1442,1326); both spots
  are a little heavy on the scan. A junction there would short three
  counter outputs together, and the row clearly ends at the 8(H) corner
  (1470,1326). Read as crossings.
- **U9. Test point 4's video note.** The leader ends on J3.5, 256(H),
  which is high for counts 256–454, the right part of the line. With HI
  showing light (TP5, TP10, TP11), the right half would be light, but the
  note says the left half is light. Either the leader is meant for J3.6,
  /256(H), or the note has left and right swapped. Not settled; it does
  not affect the circuit.
  [Review, 11 November 2026: agreed, not settled. The leader's end is on
  the J3.5 wire at (1905,1172), left of the dot (1918,1172); crop
  (1740,1120,2020,1300).]
- **U10. Test point 6's video note** (five columns, one left of the
  score) was not checked against M5.11's waveform: where the score sits
  comes from sheet 7.
  [Review, 11 November 2026: still not settled, with one remark. By the
  trace's own equations M5.11 = /(16(H) · 64(H)) is low in six bands of
  16 counts in each line: 80–95, 112–127, 208–223, 240–255, 336–351 and
  368–383. The note says five columns. Either the first band, which
  starts exactly where H BLNK ends (count 80), is off the visible
  picture, or the note counts differently. This is a comparison, not a
  finding about the wiring: the leader does end on the M5.11 wire at
  (1423,1663), and bands 16 counts wide fit pin 12 = 16(H).]
- **U11. Test points 12 and 13**: the video notes are cut off at the right
  edge of the scan.
- **U12. Analog behaviour** is not in this trace: the oscillator's
  start-up and duty cycle, TTL propagation delays, and the ripple delay
  through the 7493s.
- **U13. Printed output-pin digits of the 7493s** (added by the review,
  11 November 2026). Boxes (1340,1060,1540,1280) M8,
  (1590,1060,1790,1280) M7, (2240,1060,2460,1280) L7,
  (2490,1060,2700,1280) L8. The digits under the four outputs are partly
  blots: on M8 only "12" and "11" can be read and the two between them
  cannot; on M7, L7 and L8 the "9" and "8" are blurred. Alternatives for
  the two middle pins: 9 then 8 (the 7493 order QB, QC, and the order of
  the inside marks), or 8 then 9. Read as 12, 9, 8, 11 left to right,
  because each chip's leftmost output is tied to pin 1 (clock B), which
  only makes sense for QA, and the rightmost feeds the next stage. The
  weights 1, 2, 4, 8 come from the rotated net labels beside each wire,
  which are also blurred but agree.
- **U14. F3 lower gate, input digits** (added by the review,
  11 November 2026). Box (2440,1620,2580,1800). The two input numbers
  both look like a blurred "2" or "3". Alternatives: top 3 and bottom 2
  (as the trace has it), or top 2 and bottom 3. The top input is the
  cross-coupling from F3.4 and the bottom is 16(V), whichever number each
  carries. Both inputs of a NOR are equivalent: no effect on the logic.
- **U15. Short breaks in thin wires, read as scan dropouts** (added by
  the review, 11 November 2026). (a) The 16(H) row y≈1523 has no ink for
  about 6 px at x≈1275–1280, just right of the CLK vertical; box
  (1240,1500,1320,1545). (b) The 4(V) row y≈1384 has no ink for about
  6 px at x≈2344–2349, just right of the dot (2340,1384); box
  (2320,1365,2400,1405). (c) The 2(H) vertical x≈1414 has no ink for
  about 3 px at y≈1202–1204; box (1340,1060,1540,1280). Alternatives for
  (a): the row is one wire crossing CLK with no dot (the reading used),
  or the row stops short of CLK and the left piece joins CLK, which
  would make M5.12 = CLK and leave 16(H) unconnected there. Alternatives
  for (b): one wire through the dot (the reading used), or 4(V) feeds
  only K4.13 and the row to K3.4 and K3.10 starts from nothing. The
  second alternatives are rejected because the ink resumes on exactly
  the same line on the far side of each break, there is no dot or corner
  at the break, the same faint thin horizontals break in other harmless
  places (the M5.12 and M5.13 input stubs), and test point 6's note
  (vertical columns, not a pixel-rate pattern) fits 16(H) on M5.12. The
  doubt is small, but (a) and (b) feed the H BLNK and V RST / V SYNC
  logic, so they are recorded.
