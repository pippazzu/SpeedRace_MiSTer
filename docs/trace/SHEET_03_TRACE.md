# Sheet 3: R CAR VERTICAL POSITION

Source: Midway Wheels schematics, sheet 3. Image:
`schematics/wheels/wheels-sch-p03.png`, 3300 × 2550 pixels, 300 dpi. **The
right edge is cut off by the scan** at x ≈ 3295: the outputs of D3 and D5
and the right half of the TP57 and TP60-TP63 probe notes are lost.

**Status:** pin-level trace of every drawn symbol and wire, read on 19 November 2026 from full-resolution crops (enlarged 1.6 to
10 times, never reduced), with pixel dumps at the doubtful dots and breaks.
It starts from `docs/index/sheet-03.md` and settles its open items (see
"Corrections to the index"). Reviewed on 19 November 2026 by an independent reading: **no wiring change**; one
coordinate corrected, the test point question (U7) settled as a fault of
the manual, more evidence for U2.

Nothing here comes from MAME, another emulator or another core.

## Independent review

Reviewed in an independent second reading, without MAME or any other
emulator or core.
Source: `schematics/wheels/wheels-sch-p03.png`, the layout
(`wheels-ops-p06.png`), `docs/index/BOARD_LAYOUT.md` for the
troubleshooting lines, and, for labels and section use only, the other
netlists (`SHEET_01.net`, `SHEET_02.net`, `SHEET_04.net`, `SHEET_08.net`)
and the chip list comments in `rtl/wheels_game.v`.

**How.** Every block in full-resolution crops at 1.2× to 2.5×; pin
digits, designators and labels at 4× to 8× (the vertical /HSYNC and
/VBLNK labels rotated 90° at 6×); pixel dumps (grey < 110 `#`, < 170 `+`)
at the doubtful dots and breaks: C8 pin 4 (1005,1112,1080,1215), the
C8.1 wire over the D/D2/D3 risers (960,1270,1075,1290), the B5.1 gap
(1640,1005,1740,1035), the B9.13 wire (1145,1885,1260,1912), and the
B5/B6 data-input wires (1740,1042,1860,1060), (1735,1450,1855,1466).

**What was checked, and the result.**

- **Every pin against the drawing and the 74xx pinout.** 7400: A8a 1,2→3,
  A8b 4,5→6, A8c 10,9→8, A8d 12,13→11; B8a 2,1→3, B8b 5,4→6, B8c 9,10→8,
  B8d 12,13→11; A9a 2,1→3, A9b 4,5→6, A9c 9,10→8, A9d 13,12→11; C5-C7 a
  2,1→3, d 12,13→11, b 5,4→6, c 9,10→8; D7a 2,1→3, D7b 5,4→6. 7410: A4b
  3,5,4→6; D5a 13,2,1→12, D5b 4,5,3→6, D5c 9,11,10→8 (top to bottom as
  drawn). 7404: D6 3→4, 13→12, 1→2. 7427: D3 11,10,9→(8, cut). 7474: B9a
  PR 4, D 2, CK 3, Q 5, /Q 6, CLR 1; B9b PR 10, D 12, CK 11, Q 9, /Q 8,
  CLR 13. 74153: C8 6/5/4/3 = 1C0-1C3, 7 1Y, 2 B, 1 /1G; 10/11/12/13 =
  2C0-2C3, 9 2Y, 14 A, 15 /2G (inside labels C0-C3, Y, SEL, STR). **All
  agree with the trace.** Gate symbols: NANDs as AND with bubble, D3 as OR
  with bubble (NOR), inverters as triangles; no De Morgan forms.
- **The six 74161s** (crops (1640,990,1960,1290), (1640,1400,1960,1700),
  (1630,1810,1950,2110) at 3×; top and bottom digit rows at 7-8×; A5
  (1880,970,2280,1300), A6 (1870,1380,2280,1720), A7 (1870,1790,2270,2130)
  at 2-2.5×). B7's digits and inside letters read as the trace says (top
  B 4, A 3, D 6, EN 7, C 5; bottom CK 2, QD 11, QC 12, QB 13, LD 9). B5's
  and B6's top digits are overprinted by the pin lines; what is legible
  agrees (B6 first digit a closed triangle, 4; B5 and B6 fifth digit 5;
  the fourth pin's tailed EN letter on both); the bottom rows of B5 and B6
  read 2, 11, 12, 13, 9 like B7 ((1705,1180,1865,1220), (1700,1585,1860,
  1625) at 7×). **The wiring is drawn identically on all three B chips**
  (1st top pin ← direction gate, 2nd ← speed bit or +5, 3rd and 4th to the
  +5 rail with dots, 5th to the A chip's grounded data wire); the
  pixel dumps show the 2nd pin's wire (going left) and the 5th pin's wire
  (going right) are separate, nothing between them. So B5/B6 take B7's
  pin numbers; U1 stays as a mark but the reviewer agrees. Settled wiring
  per car:
  - B chip: CLR 1 +5, ENT 10 /VBLNK, ENP 7 +5, D 6 +5, C 5 GND, B 4 =
    direction gate, A 3 = speed bit (car 3: +5), CK 2 /HSYNC, LD 9 = C5/C6/
    C7 pin 8, RCO 15 → A chip ENP 7 and C5/C6/C7 pin 9; QB 13, QC 12, QD 11
    → the window gates; QA 14 not drawn.
  - A chip: CLR 1 +5, ENT 10 +5, ENP 7 = B chip RCO, A-D 3-6 GND, CK 2
    /HSYNC, LD 9 = the same load line, RCO 15 = CRY n; Q outputs not drawn.
  - Load = NAND(B RCO, CRY): at count 255 both chips load, A = 0 and
    B = D C B A = 1 0 b a, so the pair runs 256 - (8 + 2b + a) =
    248 - 2b - a counted lines, counting only while /VBLNK is high. **The
    trace's claim is what the wiring says.**
- **Direction logic** (crops (1280,1030,1600,1420) at 2.5×, (1280,1440,
  1600,1930) at 2×, (560,1900,1560,2160) at 1.3×, (1270,1400,1450,1600)
  at 3×): the A8.3 wire (y≈1531) goes to B9.4 (PR) and the B8.3 wire
  (y≈1559-1563) to B9.1 (CLR), not crossed; B9a CK 3 to the ground symbol,
  D 2 from /Q 6; B9b CK 11 = Z, D 12 from /Q 8, PR 10 = A8.11, CLR 13 =
  B8.11; the A9c/A9d cross: A9.8 → A9.13, A9.11 → A9.10, A9.9 = A9.6
  (CRY3·CRSBR), A9.12 = A9.3 (CRY3·CRSBL). As the trace says. Result:
  after the upper boundary (CRSBR) car 1/2 Q = 1 and car 3's A9.11 = 0;
  after the lower boundary (CRSBL) Q = 0 and A9.11 = 1. With b = NAND(Y,
  Q), a = Y (cars 1, 2) and b = A9.11, a = 1 (car 3): after the upper
  boundary the load is 9 (period 247, one line later each frame) when
  Y = 1 and 10 (246, standing) when Y = 0; after the lower boundary 11
  (245, one line earlier) or 10. Car 3: 9 (247) after upper, 11 (245)
  after lower, never standing. All three cars agree in sense; TP44's note
  (low at the lower boundary, high at the upper) agrees with B9.5.
- **C8** (crop (960,1080,1300,1480) at 2.5×, pin 4 at 6× and dumped): 1C0
  = D2 (dot), 1C1 = D3 (dot), 1C2 = U2 (below), 1C3 = D3 (dot); 2C0 = D3
  (dot), 2C1 = D (end of the D riser), 2C2 = D3 (end of the D3 riser),
  2C3 = D2 (end of the D2 riser); B (2) = W, A (14) = V; /1G (1) = the
  220 ohm / 10 MF node; /2G (15) = ground symbol. 1Y → TP41, B8.5, B5.3;
  2Y → TP46, B6.3, B8.9. As the trace says. The C8.1 wire (y≈1279) crosses
  D, D2, D3 with no widening (plain crossings).
- **The A8b/A4b latch and the RC network** (crops (560,1080,960,1380) at
  2.5×, (540,1330,1060,1600) at 2×): the X between the gates joins A8.5
  to A4.6 and A8.6 to A4.3; left 1K (+5 to A4.5, dot (596,1272)) and
  left 0.1 MF down x≈590 to the B8.3 wire (y≈1553); right 1K (A4.4, dot
  (636,1298)) and right 0.1 MF down x≈632 to the A8.3 wire (y≈1526);
  220 ohm from the A4.6 dot (818,1274) to the node, 10 MF with "+" on the
  node side to a ground symbol; TP35's leader ends on that node. As the
  trace says. Function: either boundary pulse of car 1 pulls its 1K node
  low for about 0.1 ms, A4.6 goes high and is held by A8b while `10` is
  high; `10` low releases it. A4.6 high, through 220 ohm into 10 MF
  (2.2 ms), disables selector 1, so 1Y = 0 and car 1 stands (load 10).
- **The right side** (crops (2180,1000,2760,1260), (2180,1400,2760,1660),
  (2180,1820,2760,2080) at 1.8×; (2700,1000,3300,1420), (2900,1380,3300,
  1800), (2900,1780,3300,2220) at 2×; the Q routes (1700,1220,2860,1420)
  at 1.2×): D7a 2 = CRY1, 1 = RCR 3; A8c 10 = CRY2, 9 = RCR 812; D7b 5 =
  CRY3, 4 = RCR 59; D6 → WIN risers with dots at C5/C6/C7 13 and 4 and the
  incoming D6 wire; QB → gate a pin 2, QC → gate d pin 12, QD → gate b pin
  5 (nested, no crossing); gate a outputs → D5a (13, 2, 1), gate d → D5b
  (4, 5, 3), gate b → D5c (9, 10, 11 for C5, C6, C7); WIN1/2/3 → D3.11/
  10/9. As the trace says. The bars agree with TP61-TP63 (QB four, QC two,
  QD one bar in a 16-line window).
- **Junctions and crossings**: every dot in the trace's list confirmed at
  2-3× except one coordinate (correction 1); plain crossings confirmed at
  (855,1557), (1058,1124), (1159,1813), the A8.3 wire over the B8.3 riser
  (995,1531), the TP43 leader over the B8.3 wire (1148,1559), the C8Y2
  wire y≈1452 over x≈1303 and 1416, and the A5 top-pin risers under the
  B5 RCO wire y≈1084.
- **Labels**: CRSBL / CRSBR (drawn CASBL / CASRA, (385,735,490,790) at 6×)
  as on `SHEET_02.net`; /HSYNC on the left riser and /VBLNK on the right
  one (rotated, 6×: "SYN" and "BL" legible, both barred), as on
  `SHEET_01.net`; D2, D3 as on `SHEET_04.net` (TP64 "Same as TP38");
  CRY 1-3 as on `SHEET_04.net`; 10, Z, D, W, V, RCR 3, RCR 812, RCR 59 as
  read by the trace (U4 stands).
- **Test points 32-63**: every leader checked; all end where the trace
  says. For TP42/43/47/48 see correction 2.
- **Designators and part numbers**: the layout rows read at 1×
  ((800,2080,2000,2430) of `wheels-ops-p06.png`): row B, left to right,
  7474 (B9), 7400 (B8), 74161 ×3 (B7-B5), 7400; row A 7400 (A9), 7400
  (A8), 74161 ×3 (A7-A5), 7410 (A4), with "1K", "220 Ω" and ".1 uF"
  printed beside them. The lower 7474 is printed "A9" ((1370,1770,1460,
  1840) at 8×; the upper one "B9"), the 7410 "A1" or "A4" ((715,1240,795,
  1295) at 8×): B9 and A4 by the layout, as the trace says (U5). The
  troubleshooting lines (A5-A7, B5-B7 "R-cars run off track / Distorted
  R-car", A8, A9, B8, B9 "run off track", C8 "No R-car speed change") fit.
- **Section use**: A4 b here, a on sheet 2; D3 c here, a and b on sheet 2;
  D6 a, b, f here, c, d, e on sheet 4; D7 a, b here, c, d on sheet 4; the
  rest only here. No clash, and none with the chip list comments.

**Corrections** (each also marked "Review" in place below):

1. A6's RCO junction is at **(2242,1590)** (on the A6.15 → C6.10 wire),
   not (2242,1466); (2242,1466) is the plain corner where the riser turns
   right as CRY 2. Crop (1870,1380,2280,1720) at 2×. Coordinate only.
2. **U7 settled (the manual, not the wiring).** The trace said TP47 and
   TP48 disagree with the wiring. Read against the notes rather than
   against TP42's placement: the notes make all six "upper" (TP42 upper,
   TP43 upper, TP47 = TP42, TP48 = TP43, TP51 ≈ TP42, TP52 ≈ TP43),
   which cannot be, since each car has one upper and one lower pulse. The
   leaders put TP43, TP47, TP51 on the CRSBR (upper) gates and TP42,
   TP48, TP52 on the CRSBL (lower) gates ((980,1500,1200,1620) at 4×:
   TP42's leader ends on the y≈1559 wire, TP43's crosses it and ends on
   the y≈1531 wire; (780,1640,1450,1940) at 1.6×; (560,1900,1560,2160) at
   1.3×). TP47 and TP51 therefore agree with TP42's note, and TP48 and
   TP52 sit where TP43's note should say "lower". The fewest faults that
   explain it: TP43's note should read "lower", and the circles 42 and 43
   on car 1 are drawn on each other's wire. Two faults in the manual;
   the wiring is consistent and unchanged.
3. **U2, more evidence, not settled.** The dump (1005,1112,1080,1215)
   shows the D2 riser widening from 5 px to 8-9 px over rows 1176-1183,
   as much as the real dots at pins 6, 5 and 3 (7-9 px over 6 rows), so
   by the trace's own rule there **is** a dot on D2. No faint dash at all
   between the D2 and D3 risers on rows 1178-1183 (pin 6's line shows
   dashes there), and no widening on D3 where pin 4's line ends (every
   other T on the D3 riser, pins 5, 3 and 10, has a dot). So each
   alternative has one defect: D3 = a T without a dot; D2 = a dot with
   the wire segment missing. The netlist keeps D3 (a drawn line is a
   wire, a dot alone is not); make it a module parameter with a test per
   alternative.

**Still open after review**: U1 (B5/B6 digits; the reviewer agrees with
the reading, and the drawing of the three B chips is identical), U2 (C8.4,
D3 or D2), U3 (three breaks read as joined; confirmed: the B5.1 riser ends
in a round head 17 px left of the +5 rail, the B8.11 riser ends at y 1897
and the B9.13 wire fades to faint specks west of x≈1250, nothing else
nearby), U4 (labels; D could be sheet 4's D1 or D4), U5 (designators,
settled by the layout but printed otherwise), U6 (the cut right edge),
U8 (meaning of `10` and D). U7 is closed (correction 2).

## How it was read

- Tiles at 2× to 2.5× of every block; pin digits, designators and labels
  at 5× to 10×; boxes below are page pixels (x0,y0,x1,y1).
- Wire extents by a script that lists dark runs along a row (grey < 120)
  at many rows, and by pixel dumps (grey < 110 `#`, < 170 `+`) at every
  doubtful junction or break. A dot widens a 5 px line to 9-12 px over
  6 or more rows; a plain crossing widens it by 1-2 px over 2 rows.
- The page is rotated slightly: verticals drift about 2 px left per 100 px
  down, horizontals about 1.5 px down per 100 px right. Coordinates below
  are where the item is, not corrected.
- Horizontal wires are printed faint and dashed on this sheet; verticals
  are solid.
- Checked against the layout (`wheels-ops-p06.png`,
  `docs/index/BOARD_LAYOUT.md`) and the troubleshooting lines (ops p08-p10):
  A4 7410, A5-A7 74161, A8 7400, A9 7400, B5-B7 74161, B8 7400, B9 7474,
  C5-C7 7400, C8 74153, D3 7427, D5 7410, D6 7404, D7 7400. All agree.

## What the sheet does (from the wiring only)

Three robot (R) cars, one counter pair each: B5/A5 (car 1), B6/A6 (car 2),
B7/A7 (car 3). Each pair is an 8-bit 74161 counter clocked by /HSYNC and
enabled by /VBLNK (B chip ENT), so it counts the 246 unblanked lines of
each frame (sheet 1). At terminal count (RCO of both chips, NANDed in
C5c/C6c/C7c) it loads D C B A = 1 0 B A into the low chip and 0 into the
high chip: the period is 256 - (8 + 2B + A) = 248 - 2B - A counts.
246 counts keeps a car on the same line; 245 or 247 move it one line per
frame. The high chip's RCO (CRY1, CRY2, CRY3) is high for the last 16
counts: a 16-line band, the car's vertical window, which goes to sheet 4
and back here into the boundary gates and the window gates.

- **Direction.** Car 1: B9a (7474) is used as a set/reset latch: preset
  from A8a = NAND(CRY1, CRSBR) (upper course boundary), clear from
  B8a = NAND(CRY1, CRSBL) (lower boundary), clock tied to ground. Car 2:
  B9b, the same with A8d/B8d, **and** clocked by Z with D = /Q, so that
  each rising Z (TP34: score units counter reaches 8) toggles the
  direction (TP50 note). Car 3: an A9c/A9d NAND latch set and reset by
  A9b = NAND(CRY3, CRSBR) and A9a = NAND(CRY3, CRSBL).
- **Speed dither.** C8 (74153) picks one of D, D2, D3 by the two time
  counter bits W (select B) and V (select A). Car 1: A = C8.Y1,
  B = NAND(C8.Y1, B9a.Q); car 2 the same with C8.Y2 and B9b.Q; car 3:
  A = 1, B = latch output. So car 3 always moves (period 245 or 247), cars
  1 and 2 alternate between standing and moving in their direction.
- **C8 strobe 1.** An A8b/A4b NAND latch is set by either boundary pulse
  of car 1 (AC-coupled through 0.1 MF into 1K pull-ups) and released when
  input `10` goes low; its output, delayed by 220 ohm / 10 MF, is C8's
  strobe 1 (TP35), which forces C8.Y1 low.
- **Video.** D7a/A8c/D7b gate each car's CRY with an R car column strobe
  from sheet 5 (RCR 3, RCR 812, RCR 59); D6 inverts it (WIN1-3). C5/C6/C7
  a, b, d gate the window with QB, QC, QD of the low counter (four, two,
  one bars in the 16-line band); D5 combines the three cars per bit; D3
  is the NOR of the three windows. Those four outputs leave the scan.

This is a reading aid; no gameplay is inferred beyond the wiring.

## Corrections to the index

| Index entry | Trace | Evidence |
|---|---|---|
| `CRSER` / `CRSRL` (bottom left) as separate inputs | Annotations of the CRSBR and CRSBL wires (the same two risers turn right at y≈2082 and 2137); not wire ends | (420,2060,620,2160) |
| `CRY 1/2/3` "named wire" (left) | CRY1/2/3 are the RCO outputs of A5/A6/A7 (labels at (2300,1040), (2300,1460), (2290,1865)), run down and along the bottom (y≈2195-2283) to the left boundary gates; outputs to sheet 4 | (2180,980,2780,2380), (420,2160,2510,2310) |
| `10` "10 or /0" | 10, no bar; input chevron; goes to A8.4 | (360,2260,490,2310) |
| Lower 7474 "A9 vs B9" | B9 section b (A9's four NANDs are all on this sheet) | U5 |
| A4 7410 "A1/A4/A9" | A4 (section b, 3,4,5→6); sheet 2 uses section a | U5 |
| B8 12,13→11 "B8 vs A8" | B8 (two closed loops, as the drafter's B) | (920,1720,1010,1790) |
| 7400 9,10→8 at (2590,1445) "A8 vs D7" | A8 (open-bottomed first glyph); D7's four gates are taken (sheet 4: c, d; here: a, b) | (2590,1440,2680,1510) |
| D5 pin "printed like 9" at (3205,1705,3290,1795) | 3 (section b is 3,4,5→6; pin 9 is drawn on the bottom gate) | rt crops (2990,1700,3110,1830) |
| TP35 "after A4 pin 6, approx" | On the 220 ohm / 10 MF / C8.1 node (953,1277) | (880,1000,1300,1500) |
| TP41 "B8 pin 5 / C8 pin 7" | C8.7 wire at (1307,1128), before the B8.5 dot | (1180,1020,1720,1500) |
| TP42 "below A8/B8 (y~1520)" | On the B8.3 wire (y≈1559) at (1040,1560) | (1000,1505,1200,1590) |
| TP43 "below C8 lower section" | On the A8.3 wire (y≈1532) at (1158,1532) | same |
| TP44 "B9 output (pin 5/6)" | B9.5 (Q) at (1514,1313) | (1180,1020,1720,1500) |
| TP46 "near B8 pin 9 / C8 pin 9" | C8.9 wire at (1258,1604) | (1180,1420,1700,1920) |
| TP47 "above lower B9" | A8.11 wire (y≈1700) at (1316,1704) | same |
| TP48 "B8 pin 11 output" | B8.11 riser x≈1159 at y≈1856 | (780,1640,1300,1960) |
| TP49 "lower B9 7474 output" | B9.9 (Q) at (1523,1733) | (1180,1420,1700,1920) |
| TP50 "vertical x~1610 left of B6" | B8.8 riser x≈1527 at (1530,1565) | same |
| TP51 / TP52 "A9 pin 3 line" | TP51 on A9.6→A9.9 (1117,1939); TP52 on A9.3→A9.12 (1244,2083) | (860,1900,1560,2260) |
| TP57 "D7 pin 1 input" | D7.1 = RCR 3 wire | (2180,980,2780,1440) |

## Chips

| Pos | Part | Sections used here | Other sheets | Box |
|---|---|---|---|---|
| A4 | 7410 | b (3,4,5→6) | sheet 2: a | (705,1230,795,1300) |
| A5 | 74161 | all (car 1 high) | – | (1985,1110,2170,1210) |
| A6 | 74161 | all (car 2 high) | – | (1980,1520,2165,1620) |
| A7 | 74161 | all (car 3 high) | – | (1975,1925,2160,2020) |
| A8 | 7400 | a, b, c, d | – | a (690,1430,790,1500), b (705,1115,790,1175), c (2590,1440,2680,1510), d (690,1715,775,1775) |
| A9 | 7400 | a, b, c, d | – | a (915,2050,985,2105), b (690,2040,770,2105), c (1365,1925,1450,1985), d (1365,2040,1450,2100) |
| B5 | 74161 | all (car 1 low) | – | (1695,1110,1875,1210) |
| B6 | 74161 | all (car 2 low) | – | (1685,1520,1875,1620) |
| B7 | 74161 | all (car 3 low) | – | (1675,1925,1865,2020) |
| B8 | 7400 | a, b, c, d | – | a (885,1440,970,1495), b (1385,1110,1460,1175), c (1370,1590,1460,1650), d (920,1720,990,1780) |
| B9 | 7474 | a (1-6), b (8-13) | – | a (1385,1275,1460,1400), b (1370,1745,1450,1890) |
| C5 | 7400 | a, b, c, d | – | c (2280,1135,2355,1195); a, d, b (2870,1055,2945,1300) |
| C6 | 7400 | a, b, c, d | – | c (2275,1545,2350,1605); a, d, b (2870,1465,2940,1695) |
| C7 | 7400 | a, b, c, d | – | c (2270,1955,2340,2015); a, d, b (2865,1865,2935,2120) |
| C8 | 74153 | both selectors (one unit) | – | (1090,1090,1195,1465) |
| D3 | 7427 | c (9,10,11→8) | sheet 2: a, b | (3220,1050,3295,1110) |
| D5 | 7410 | a, b, c | – | (3205,1370,3295,2125) |
| D6 | 7404 | a (1→2), b (3→4), f (13→12) | sheet 4: c, d, e | (2615,1190,2705,2055) |
| D7 | 7400 | a (1,2→3), b (4,5→6) | sheet 4: c, d | (2595,1045,2675,1920) |

No section clash with any other netlist or with the chip list in
`rtl/wheels_game.v`. After this sheet A8, A9, B8, C5, C6, C7, D5, D6, D7
and all six 74161s are fully used; A4 has section c free, D3 none.

## Pin tables

Confidence: **certain** unless marked. "Dot" = a drawn junction dot.

### Inputs (top left and top middle) — (300,720,1700,1000)

| Wire | Riser | Goes to | Box | Confidence |
|---|---|---|---|---|
| CRSBL (chevron, drawn CASBL) | x≈381 (y 735-2137) | right on y≈2137 to x≈845, up to B8.1 (y≈1487); dots A9.1 (845,2090), B8.13 (850,1767) | (300,720,900,1000), (280,1880,1000,2350) | wire certain; label U4 |
| CRSBR (chevron, drawn CASRA) | x≈408 (765-2082) | right on y≈2082 to the dot (662,2082) on the riser x≈673-662 from A8.2 (y≈1484) down; A9.5 (y≈2082); dot A8.13 (667,1764) | same | wire certain; label U4 |
| Z (chevron) | x≈435 (795-1800) | right on y≈1800-1815 to B9.11; crosses CRY1, CRY2, CRSBR, CRSBL and the B8.11 riser without dots | (400,1780,900,1830), (1140,1798,1180,1822) | wire certain; label U4 |
| D (chevron) | x≈977-970 (830-1376) | right on y≈1376 to C8.11; crosses D2 and D3 without dots | (960,1340,1100,1385) | wire certain; glyph U4 |
| D2 (chevron) | x≈1020-1012 (855-1434) | dots (1016,1124) → C8.6, (1016,1180) (U2); ends right on y≈1434 → C8.13 | (950,1100,1110,1230), (950,1320,1240,1510) | certain except U2 |
| D3 (chevron) | x≈1062-1053 (880-1405) | dots (1058,1150) → C8.5, (1058,1207) → C8.3, (1053,1348) → C8.10; C8.4's line starts at the riser (U2); ends right on y≈1405 → C8.12; TP38 at (1062,905) | same | certain except U2 |
| W (chevron) | x≈1230-1225 (775-1181) | left to C8.2 | (900,720,1700,1000), (1180,1020,1720,1500) | certain |
| V (chevron) | x≈1272-1264 (805-1409) | left on y≈1409 to C8.14 | same | wire certain; glyph U4 |
| /HSYNC (vertical, barred) | x≈1577-1561 (880-2118) | dots (1575,1272) → B5.2, A5.2; (1568,1680) → B6.2, A6.2; corner (1561,2118) → B7.2 (dot 1715,2118), A7.2 | (1555,880,1640,960) | wires certain; label U4 |
| /VBLNK (vertical, barred) | x≈1619-1604 (880-1990) | dots (1618,1175) → B5.10; (1613,1579) → B6.10; corner (1604,1990) → B7.10 | same | wires certain; label U4 |
| 10 (chevron, bottom left) | x≈352-330 (1045-2292) | top: right on y≈1045 to x≈680, down to A8.4 (y≈1130) | (360,2260,490,2310), (280,980,720,1560) | certain |
| RCR 3 (chevron, bottom right) | x≈2494 at y 2350, up to x≈2517 | D7.1 (y≈1090); TP57 | (2440,1500,2580,1620) | wire certain (U3 break); label U4 |
| RCR 812 (chevron, drawn like B12) | x≈2523 at y 2306, up to x≈2539 | A8.9 (y≈1497); TP58 | (2180,1800,2780,2380) | certain; label U4 |
| RCR 59 (chevron) | x≈2552 at y 2273, up to x≈2558 | D7.4 (y≈1903); TP59 | same | certain; label U4 |

### Boundary gates: A8a, B8a, A8d, B8d, A9a, A9b — (560,1340,1060,2110)

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| A8.1 | CRY1: dot (675,1370) on the CRY1 wire y≈1370, down | (560,1340,1060,1580) | certain |
| A8.2 | CRSBR riser x≈673 | same | certain |
| A8.3 | → dot (812,1527): left to C_A8_3 (x≈632), right on y≈1527-1532 to x≈1302, up to y≈1227, right to B9.4 | (780,1400,1450,1660) | certain; TP43 |
| B8.2 | CRY1: the CRY1 wire runs on to x≈857 and down | (560,1340,1060,1580) | certain |
| B8.1 | CRSBL riser x≈855 | same | certain; the swelling at (855,1557) is a crossing, not a dot (790,1505,1010,1580) |
| B8.3 | → dot (995,1557): left to C_B8_3 (x≈590), right on y≈1558 to x≈1415, up to B9.1 | (780,1400,1450,1660) | certain; TP42 |
| A8.12 | CRY2: dot (627,1622) on the CRY2 wire y≈1622 (from riser x≈475) | (280,1480,1000,1900) | certain |
| A8.13 | CRSBR: dot (667,1764) | same | certain |
| A8.11 | → x≈809 up to y≈1698, right on y≈1698-1704 to x≈1413, down to B9.10 | (780,1640,1300,1960), (1180,1420,1700,1920) | certain; TP47 |
| B8.12 | CRY2: the CRY2 wire on to x≈894, down | (280,1480,1000,1900) | certain |
| B8.13 | CRSBL: dot (850,1767) | same | certain |
| B8.11 | → riser x≈1159 (1757-1897) → B9.13 wire y≈1900 | (780,1640,1300,1960), (1100,1850,1450,1930) | U3 (break at the corner); TP48 |
| A9.4 | CRY3: dot (622,1983) on the CRY3 wire y≈1983 (from riser x≈497) | (280,1880,1000,2350) | certain |
| A9.5 | CRSBR (y≈2082), dot (662,2082) | same | certain |
| A9.6 | → x≈805 up to y≈1935, right to A9.9 | (860,1900,1560,2260) | certain; TP51 |
| A9.2 | CRY3: the CRY3 wire on to x≈887, down | (280,1880,1000,2350) | certain |
| A9.1 | CRSBL: dot (845,2090) | same | certain |
| A9.3 | → right on y≈2082 to A9.12 | (860,1900,1560,2260) | certain; TP52 |

### Boundary latch, C8 strobe: A8b, A4b and the RC parts — (450,1000,1000,1420)

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| A8.4 | input `10` (top wire y≈1045, riser x≈352) | (450,1000,1000,1420) | certain |
| A8.5 | A4.6 (cross wire from (818,1274) up to y≈1218, across to x≈680, up to pin 5) | same | certain |
| A8.6 | → x≈818, down to y≈1188, across to A4.3 | same | certain |
| A4.3 | A8.6 | same | certain |
| A4.5 | node of the left 1K (x≈592, dot (596,1272)) and the left 0.1 MF (to B8.3) | same | certain |
| A4.4 | node of the right 1K (x≈635, dot (636,1298)) and the right 0.1 MF (to A8.3) | same | certain |
| A4.6 | dot (818,1274): A8.5; right through 220 ohm to the TP35 node | same | certain |
| C8.1 | the TP35 node: 220 ohm, 10 MF (+ up) to ground; wire y≈1279 crosses D, D2, D3 without dots (940,1265,1150,1290) to the strobe stub x≈1140 | (880,1000,1300,1500) | certain |

7410 symbol drawn as NAND (3 inputs 3, 5, 4 top to bottom); 7400 as NAND.

### Selector: C8 (74153) — (950,1090,1300,1500)

Printed "C8 (153)" on both halves; pin labels C0-C3, Y, SEL, STR(OBE).

| Pin | Name | Connection | Confidence |
|---|---|---|---|
| 1 | /1G (strobe 1) | TP35 node (220 ohm / 10 MF) | certain |
| 2 | B (select) | W | certain |
| 14 | A (select) | V | certain |
| 6 | 1C0 | D2 (dot (1016,1124)) | certain |
| 5 | 1C1 | D3 (dot (1058,1150)) | certain |
| 4 | 1C2 | D3 (line from the D3 riser, no dot) or D2 (dot, no line) | **uncertain, U2** (1005,1170,1105,1192) |
| 3 | 1C3 | D3 (dot (1058,1207)) | certain |
| 7 | 1Y | [C8Y1]: → right, TP41, dot (1352,1128): B8.5; up x≈1352 to y≈1045, right to B5.3 | certain |
| 10 | 2C0 | D3 (dot (1053,1348)) | certain |
| 11 | 2C1 | D (end of the D riser) | certain |
| 12 | 2C2 | D3 (end of the D3 riser) | certain |
| 13 | 2C3 | D2 (end of the D2 riser) | certain |
| 15 | /2G | ground symbol | certain |
| 9 | 2Y | [C8Y2]: → x≈1221 down; dot (1220,1450) → right on y≈1450-1457 to B6.3; on down to y≈1602 → B8.9; TP46 | certain |

### Direction and speed: B8b, B9a, B8c, B9b, A9c, A9d — (1180,1020,1720,1920), (860,1900,1560,2260)

| Pin | Connection | Confidence |
|---|---|---|
| B8.5 | [C8Y1] (dot (1352,1128)) | certain |
| B8.4 | from x≈1352 (1147-1197), right on y≈1197 to x≈1532, down to the B9.5 wire y≈1313 | certain |
| B8.6 | → x≈1532, up to y≈1075, right to B5.4 (B); TP45 at (1505,1145) | certain |
| B9.4 (/PR, bubble) | A8.3 wire (riser x≈1302 → y≈1227 → x≈1413) | certain |
| B9.2 (D) | from B9.6 (/Q) loop (x≈1350 / 1491, y≈1254) | certain |
| B9.3 (CK) | ground symbol (1350,1370) | certain |
| B9.1 (/CLR, bubble) | B8.3 wire (riser x≈1416) | certain |
| B9.5 (Q) | → B8.4; TP44 (1514,1313) | certain |
| B9.6 (/Q) | → B9.2 | certain |
| B8.9 | [C8Y2] | certain |
| B8.10 | from x≈1344 (1627-1677), right to x≈1523, down to the B9.9 wire y≈1790 | certain |
| B8.8 | → x≈1525 up to y≈1484, right to B6.4 (B); TP50 (1530,1565) | certain |
| B9.10 (/PR) | A8.11 wire y≈1704 | certain |
| B9.12 (D) | B9.8 loop (x≈1341 / 1482, y≈1734) | certain |
| B9.11 (CK) | Z (y≈1815) | certain |
| B9.13 (/CLR) | B8.11 (wire y≈1900) | U3 |
| B9.9 (Q) | → B8.10; TP49 (1523,1733) | certain |
| B9.8 (/Q) | → B9.12 | certain |
| A9.9 | A9.6 | certain |
| A9.10 | A9.11 (cross) | certain |
| A9.8 | → x≈1478, cross to A9.13 | certain |
| A9.12 | A9.3 | certain |
| A9.13 | A9.8 | certain |
| A9.11 | [A9Q]: dot (1478,2075) → A9.10; right to x≈1518, up to y≈1892, right to B7.4 (B); TP53 | certain |

7474 drawn as a box, PR bubble top, CLR bubble bottom, inside "(74)";
pins 4, 2, 3, 5, 6, 1 and 10, 12, 11, 9, 8, 13 legible.

### Car counters: B5/A5, B6/A6, B7/A7 (74161) — (1560,950,2460,2140)

B chips (top row left to right B 4, A 3, D 6, ENP 7, C 5; left CLR 1,
ENT 10; bottom CK 2, QD 11, QC 12, QB 13, LD 9; right RCO 15, printed
"CA 15"): legible on B7 (1650,1900,1880,2050) (digits 4?, 3, 6?, 7, 5 and
inside B, A, D, EN, C; bottom 2, 11, 12, 13, 9), blots on B5 and B6 (U1).
A chips (top ENT 10, A 3, B 4, C 5, D 6; left CLR 1, ENP 7; bottom CK 2,
LD 9; RCO 15): legible on A7 and A6 (1955,1900,2185,2050),
(1960,1500,2190,1650).

| Pin | B5 (car 1) | B6 (car 2) | B7 (car 3) |
|---|---|---|---|
| 1 CLR | +5 (riser x≈1662; U3 gap) | +5 (x≈1654, joined at (1655,1429)) | +5 (x≈1648, joined at (1648,1836)) |
| 10 ENT | /VBLNK | /VBLNK | /VBLNK |
| 7 ENP | +5 (dot on y≈1021) | +5 (y≈1428) | +5 (y≈1836) |
| 3 A | [C8Y1] (y≈1048) | [C8Y2] (y≈1457) | +5 (dot (1746,1836)) |
| 4 B | B8.6 (y≈1077) | B8.8 (y≈1485) | [A9Q] (y≈1892) |
| 5 C | ground (y≈1052 wire to A5's data and the ground symbol (2110,990)) | ground (y≈1460, symbol (2116,1400)) | ground (y≈1866, symbol (2110,1805)) |
| 6 D | +5 | +5 | +5 |
| 2 CK | /HSYNC (dot (1727,1273)) | /HSYNC (dot (1722,1681)) | /HSYNC (dot (1715,2118)) |
| 9 LD | C5.8 (y≈1248) | C6.8 (y≈1656) | C7.8 (y≈2065) |
| 15 RCO | dot (1911,1178): A5.7; up to y≈1082, right to C5.9 | dot (1907,1580): A6.7; up to y≈1488, right to C6.9 | dot (1899,1990): A7.7; up to y≈1896, right to C7.9 |
| 13 QB | riser x≈1811 → y≈1303 → C5.2 | x≈1806 → y≈1712 → C6.2 | x≈1799 → y≈2092 → C7.2 |
| 12 QC | x≈1783 → y≈1333 → C5.12 | x≈1778 → y≈1739 → C6.12 | x≈1770 → y≈2147 → C7.12 |
| 11 QD | x≈1755 → y≈1360 → C5.5 | x≈1750 → y≈1767 → C6.5 | x≈1742 → y≈2176 → C7.5 |
| 14 QA | not drawn | not drawn | not drawn |
| Confidence | pins U1 (by B7); wires certain | pins U1; wires certain | certain (digits partly blurred) |

The three Q wires of each B chip run nested and straight to x≈2740-2810
(checked at (1700,1240,2000,1400), (1850,1230,2800,1400),
(1560,1640,2000,1800), (1560,2040,2000,2320)).

| Pin | A5 | A6 | A7 |
|---|---|---|---|
| 1 CLR | +5 riser x≈1956 | +5 riser x≈1951 | +5 riser x≈1944 |
| 10 ENT | +5 (y≈1024) | +5 | +5 |
| 7 ENP | B5.15 | B6.15 | B7.15 |
| 3, 4, 5, 6 | ground (all four on one wire with B5.5) | ground | ground |
| 2 CK | /HSYNC (y≈1278) | /HSYNC (y≈1685) | /HSYNC (y≈2121) |
| 9 LD | C5.8 | C6.8 | C7.8 |
| 15 RCO | CRY1: dot (2249,1184) → C5.10; up to y≈1056, label CRY 1, right; dot (2489,1056): D7.2 and down x≈2489→2469 to y≈2283, left along the bottom to x≈440, up to y≈1370 | CRY2: dot (2242,1590) → C6.10 (**Review:** the trace had (2242,1466), which is the plain corner); up to y≈1466, label CRY 2; dot (2454,1466): A8.10, down x≈2441 to y≈2254, left to x≈467, up to y≈1622 | CRY3: dot (2235,1997) → C7.10; label CRY 3; dot (2420,1871): D7.5, down x≈2413 to y≈2228, left to x≈497, up to y≈1983 |
| 11-14 | not drawn | not drawn | not drawn |

Load counts: car 1 and car 2 load 8 + 2B + A with B = NAND(Y, Q), A = Y
(Y = C8 output): Q = 1 gives 9 or 10, Q = 0 gives 10 or 11. Car 3 loads 9
or 11 (A = 1, B = latch).

### Load and window gates: C5, C6, C7, D7, A8c, D6 — (2180,980,3300,2200)

| Pin | Connection | Confidence |
|---|---|---|
| C5.9 / C5.10 → C5.8 | B5.15 / CRY1 → [LOAD1_n] (B5.9, A5.9); TP54 | certain |
| C6.9 / C6.10 → C6.8 | B6.15 / CRY2 → [LOAD2_n]; TP55 | certain |
| C7.9 / C7.10 → C7.8 | B7.15 / CRY3 → [LOAD3_n]; TP56 | certain |
| D7.2 / D7.1 → D7.3 | CRY1 / RCR 3 → x≈2712, y≈1132, x≈2612 → D6.3 | certain (RCR 3 U3) |
| A8.10 / A8.9 → A8.8 | CRY2 / RCR 812 → x≈2706, y≈1541, x≈2607 → D6.13 | certain |
| D7.5 / D7.4 → D7.6 | CRY3 / RCR 59 → x≈2699, y≈1947, x≈2599 → D6.1 | certain |
| D6.3 → D6.4 | [WIN1]: dot (2836,1220) on riser x≈2836 (1094-1347): C5.1, C5.13 (dot), C5.4 (dot); right on y≈1347 to x≈3127, up to D3.11 | certain |
| D6.13 → D6.12 | [WIN2]: dot (2831,1627): C6.1, C6.13, C6.4; down to y≈1825, right to x≈3157, up to D3.10 | certain |
| D6.1 → D6.2 | [WIN3]: dot (2822,2032): C7.1, C7.13, C7.4; down to y≈2189, right to x≈3185, up to D3.9 | certain |
| C5.2, C5.12, C5.5 | B5 QB, QC, QD (risers x≈2754, 2780, 2807) | certain |
| C6.2, C6.12, C6.5 | B6 QB, QC, QD (x≈2750, 2776, 2802) | certain |
| C7.2, C7.12, C7.5 | B7 QB, QC, QD (x≈2740, 2767, 2794) | certain |
| C5.3 / C6.3 / C7.3 | D5.13 (x≈3102) / D5.2 (x≈3097) / D5.1 (x≈3121-3127) | certain |
| C5.11 / C6.11 / C7.11 | D5.4 (x≈3075-3068) / D5.5 (x≈3040, ends y≈1757) / D5.3 (x≈3037, starts y≈1784; gap checked (3025,1740,3080,1800)) | certain; D5.3 printed like 9 |
| C5.6 / C6.6 / C7.6 | D5.9 (x≈3016-3006) / D5.10 (x≈2984-2977) / D5.11 (y≈2095) | certain |
| D3.8 | output stub, pin digit and wire cut off | U6 |
| D5.12, D5.6, D5.8 | output stubs; digits 1?, 6, 8? partly visible; wires cut off | U6 |

D3 drawn as NOR (OR body, output bubble), D5 as 3-input NAND, D6 as
inverters (pins 3→4, 13→12, 1→2), D7 and C5-C7 as NANDs. No De Morgan
forms on this sheet. The top-right gate prints like "C3 7400"
(2880,1045,2940,1095); C3 is a 74107 (sheet 1/2), the other two print
C5, so it is C5 section a.

## Junctions

Dots: (675,1370), (812,1527), (995,1557), (627,1622), (667,1764),
(850,1767), (622,1983), (662,2082), (845,2090), (596,1115), (596,1158),
(596,1272), (636,1298), (818,1274), (1016,1124), (1016,1180) (U2),
(1058,1150), (1058,1207), (1053,1348), (1352,1128), (1220,1450),
(1575,1272), (1568,1680), (1618,1175), (1613,1579), (1727,1273),
(1722,1681), (1715,2118), (1911,1178), (1907,1580), (1899,1990),
(2249,1184), (2242,1590) (**Review:** was (2242,1466)), (2235,1997), (2489,1056), (2454,1466),
(2420,1871), (2136,1251), (1478,2075), the +5 and ground tie dots of the
counters, (2836,1220), (2836,1165), (2836,1262), (2831,1627) and the C6
and C7 equivalents.

Checked plain crossings: D, D2, D3 at y≈1279 and y≈1376; D2 × C8.6 wire at
D3 (1058,1124); Z × B8.11 riser (1159,1813); CRSBL × B8.3 wire
(855,1557) (a 1-2 px swelling over 3 rows, against 10-12 px over 6 rows at
the dot (812,1527)); the bottom CRY wires y≈2195-2283 (no dot between
x≈440 and 2470, (420,2160,2510,2310)).

## Test points

| TP | Logic probe | Video probe | Attached at |
|---|---|---|---|
| 32 | Same as TP26. | | CRSBL riser (380,796) |
| 33 | Same as TP 26 except at top boundary. | | CRSBR riser (402,884) |
| 34 | Goes HI when score units counter reaches 8: stays HI until tens counter is incremented. | | Z riser (437,874) |
| 35 | LO pulsing HI when one of the R Cars encounters the course. | | 220 ohm / 10 MF / C8.1 node (953,1277) |
| 36 | HI, LO and pulsing. | | D riser |
| 37 | HI, LO and pulsing. | | D2 riser |
| 38 | HI, LO and pulsing. | | D3 riser (1062,905) |
| 39 | Second bit of time counter changes state at half the time decrement rate. | | W riser |
| 40 | First bit of time counter changes state each time time is decremented. | | V riser |
| 41 | HI, LO and pulsing going to LO for random intervals. | | C8.7 wire (1307,1128) |
| 42 | Pulses LO when a car encounters the upper course boundary. | | B8.3 wire (1040,1560): by the wiring the **lower** boundary (CRSBL, clears B9a); note and drawing disagree (**Review:** circles 42 and 43 exchanged on car 1, see correction 2) |
| 43 | Pulses LO when a car encounters the upper course boundary. | | A8.3 wire (1158,1532) (CRSBR, presets B9a) (**Review:** the note should say "lower" to fit TP48/TP52; correction 2) |
| 44 | Drops LO when a car encounters the lower course boundary and returns HI when the upper boundary is encountered. | | B9.5 (Q) (1514,1313) |
| 45 | Inverse of TP41 when TP44 is HI. | | B8.6 wire (1505,1145) |
| 46 | Similar to TP41. | | C8.9 wire (1258,1604) |
| 47 | Same as TP42 except a different car will trigger response. | | A8.11 wire (1316,1704) (upper, car 2; **Review:** agrees with TP42's note) |
| 48 | Same as TP43 except a different car will trigger response. | | B8.11 riser (1159,1856) (lower, car 2; **Review:** TP43's note should say lower) |
| 49 | Same as TP44 except a different car will trigger response. | | B9.9 (Q) (1523,1733) |
| 50 | When TP34 goes HI, the car changes direction. Inverse of TP46 when TP44 is HI. | | B8.8 riser (1530,1565) (B9b is clocked by Z) |
| 51 | Similar to TP42 except a different car triggers response. | | A9.6 → A9.9 (1117,1939) (upper, car 3) |
| 52 | Similar to TP43 except a different car triggers response. | | A9.3 → A9.12 (1244,2083) (lower, car 3) |
| 53 | Similar to TP44 except a different car triggers response. | | A9.11 (1503,2075) (high after the lower boundary: the inverse sense of TP44) |
| 54 | HI and pulsing. | Dark horizontal line moving with one of the cars. | C5.8 |
| 55 | Same as TP54. | | C6.8 |
| 56 | Same as TP54. | | C7.8 |
| 57 | HI and pulsing. | Dark window over o[ne ...] (cut off) | D7.1 (RCR 3) (2550,1088) |
| 58 | Same as TP57. | | A8.9 (RCR 812) |
| 59 | Same as TP57. | | D7.4 (RCR 59) |
| 60 | HI and pulsing. | Dark windows over a[...] (cut off) | D3.8 output past the edge; circle (3270,1170) cut |
| 61 | LO and pulsing. | Four light horizonta[l ...] window. (cut off) | D5.12 output; circle (3270,1480) |
| 62 | LO and pulsing. | Two light bars in each [...] (cut off) | D5.6 output; leader rises to (3290,1800) |
| 63 | LO and pulsing. | One light bar in each [...] (cut off) | D5.8 output; leader to the edge at y≈2100 |

The TP42/TP43 and TP47/TP48 notes are swapped against the wiring (each
"upper" note sits on a CRSBL gate on one of the two pairs). Recorded,
not corrected: the wiring is what is drawn. **Review:** the notes call
all six of TP42/43/47/48/51/52 "upper", which cannot be; by the leaders
TP43, TP47, TP51 are upper and TP42, TP48, TP52 lower. The fewest faults:
TP43's note should read "lower" and circles 42/43 are exchanged on car 1.
A fault of the manual; the wiring is unchanged (correction 2).

## Passive parts

None has a drawn reference.

| Netlist name | Value (as printed) | Between | Box |
|---|---|---|---|
| R_PU_A4_5 | 1K ("1K") | +5 (dot (596,1115)) and A4.5 node (596,1272) | (560,1150,620,1280) |
| R_PU_A4_4 | 1K | +5 (via dot (596,1158) and the stub to x≈636) and A4.4 node (636,1298) | (620,1150,680,1300) |
| C_B8_3 | 0.1 MF ("0.1 MF") | A4.5 node (riser x≈592) and the B8.3 wire (y≈1552) | (570,1320,620,1350) |
| C_A8_3 | 0.1 MF | A4.4 node (riser x≈635) and the A8.3 wire (y≈1527) | (620,1320,680,1350) |
| R_A4_6 | 220 ohm ("220 Ω") | A4.6 (818,1274) and the TP35 node | (840,1250,910,1290) |
| C_C8_1 | 10 MF ("10MF"), + on the node side | TP35 node and ground | (920,1270,960,1360) |

Time constants: 1K × 0.1 MF = 0.1 ms (about 1.6 lines of 63.6 µs);
220 ohm × 10 MF = 2.2 ms (about 35 lines). Not modelled here.

## Off-sheet signals

| Label (netlist) | Dir | Joins | Note |
|---|---|---|---|
| CRSBL | in | sheet 2 J4.8 (lower boundary) | TP32 = TP26 |
| CRSBR | in | sheet 2 J4.6 (upper boundary) | TP33 |
| Z | in | no driver yet (score units ≥ 8; sheet 7 score counters, not traced) | U4 |
| 10 | in | no driver yet | meaning unknown |
| D | in | no driver yet; sheet 8 H4.4 reads a D too. Sheet 4 drives D1-D4; D could be D4 or D1 (not settled) | U4 |
| D2 | in | sheet 4 C4.12 | |
| D3 | in | sheet 4 B4.8 | TP38 = sheet 4 TP64 |
| W, V | in | no driver yet (sheet 7 outputs W, V; note "V, W, R VERT. R CAR VEL DITHER") | |
| /HSYNC | in | sheet 1 M5.8 | label U4 |
| /VBLNK | in | sheet 1 F3.4 | label U4 |
| RCR3, RCR812, RCR59 | in | sheet 5 outputs RCR 3, RCR 812, RCR (59) (not traced) | |
| CRY1, CRY2, CRY3 | out | sheet 4 inputs CRY1 (D6.11), CRY2 (D4.12), CRY3 (D4.1) | now driven: A5.15, A6.15, A7.15 |
| [D3_PIN8], [D5_PIN12], [D5_PIN6], [D5_PIN8] | out | off the cut edge, unknown. Candidates only: sheet 8's four cut inputs [K6_PIN9/13/10/12] (a 7425 NOR feeding the C car gate), sheet 5's ADCR 1 / ADCR 23, sheet 2's [K1_PIN2] | U6 |

## Unresolved

U1. **B5 and B6 pin digits** are blots ((1680,1100,1890,1220),
(1660,1500,1890,1650)). Pins taken from B7 ((1650,1900,1880,2050): top B 4,
A 3, D 6, ENP 7, C 5; left CLR 1, ENT 10; bottom CK 2, QD 11, QC 12,
QB 13, LD 9). Support: B5/B6's fourth top pin has B7's tailed "EN" inside
letter; the load then gives 246 counts for a standing car, exactly sheet
1's 246 unblanked lines; QB/QC/QD give TP61-63's four/two/one bars.
Alternative orders (for example A first) give car periods that never
stand still or a dead ENT; not taken.

U2. **C8.4 (1C2)**: D3 (the drawn line starts at the D3 riser, no dot) or
D2 (a dot on the D2 riser at (1016,1180), no line leaving it)
(1005,1170,1105,1192). D3 taken. Only Y1 at W = 1, V = 0 depends on it.
**Review:** the D2 widening is 8-9 px over rows 1176-1183, as wide as the
real dots, so it is a dot; no dash between the risers; no dot on D3 where
pin 4's line ends, unlike every other T on that riser. Still open; keep D3
in the netlist and make it a module parameter (correction 3).

U3. **Breaks read as joined**: B5.1 riser stops 14 px under the +5 wire
(1660,1005,1700,1035) (an open TTL input reads high anyway); B8.11 riser
ends at y≈1897 and the B9.13 wire fades out west of x≈1250
(1100,1850,1450,1930); the RCR 3 riser has a 17 px gap at
(2505,1542,2515,1559) with nothing crossing.

U4. **Labels**: CRSBL (drawn CASBL) and CRSBR (CASRA), (385,735,490,790);
Z one glyph, Z or 2 (455,795,480,820); D one glyph (1000,830,1030,850);
D3 third glyph 1 or 3 (1085,880,1125,900), D3 by TP38 = sheet 4 TP64;
V or Y (1300,805,1325,825); the vertical /HSYNC and /VBLNK labels are
blots (1555,880,1640,960), read by function (clock and enable) and
sheet 1's labels; RCR 812 drawn like "RCR B12" (2540,2290,2660,2315).

U5. **Designators**: lower 7474 printed like A9 (1385,1785,1440,1830),
placed at B9 (layout; A9's four NANDs are all here). The 7410 prints A1 or
A4 (720,1240,790,1290), placed at A4 (layout; A1 is not a 7410).

U6. **Cut right edge** (x > 3295): the outputs D3.8, D5.12, D5.6, D5.8
and the TP57, TP60-TP63 video notes. Named by the tracer; where they go is
unknown (candidates in "Off-sheet signals"). Pin digits 8, 12, 6, 8 by
the 7427/7410 pinouts; printed digits partly visible
(3180,1020,3300,2200).

U7. **TP42/TP43 and TP47/TP48 notes** are swapped against the wiring
(see Test points). Wiring kept. **Review: closed** — a fault of the
manual (TP43's note should say lower; circles 42/43 exchanged on car 1);
see correction 2.

U8. **Meaning of input `10`** and of `D` (no driver yet). `10` releases
the A8b/A4b latch when low.

U9. **Which wires reach sheet 4's CRY inputs** (added 19 November 2026,
while writing the sheet 3 module; unresolved). The
netlists join sheet 4's inputs CRY 1, CRY 2, CRY 3 to sheet 3's labels
CRY 1-3 (A5.15, A6.15, A7.15), by the drawn text. Those are 16-line bands,
constant over each car, so each R car would be one matrix row for all its
16 lines. That does not fit sheet 4's probe notes: TP66 (X2) "light stripe
over the body of each R car and ... over half of each wheel", TP67 (X3)
"light stripe of the body". The alternative: sheet 4's four inputs are
sheet 3's four outputs cut off at the right edge (D3.8 = no window, low in
a window; D5.12 = QB bars, D5.6 = QC bars, D5.8 = QD bar), as CRY 1, CRY 2,
CRY 3 and the input printed CRY 4/9. Then X2 = QB xor QD and X3 = QC xor QD
inside a window, the same scheme as sheet 8's K1, and the rows over a
car's 16 lines are 1 1 2 2 3 3 4 4 4 4 3 3 2 2 1 1 (wheels, middle, body,
middle, wheels): X2 high on rows 4 and 2 (TP66), X3 on rows 4 and 3
(TP67). No label is left on sheet 3's cut outputs to settle it; the
netlists keep the drawn labels. See docs/trace/SHEET_04_TRACE.md U12.
