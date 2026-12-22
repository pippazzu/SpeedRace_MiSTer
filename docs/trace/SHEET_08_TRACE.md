# Sheet 8: CONTROLLED CAR "C CAR" GENERATION

Source: Midway Wheels schematics, sheet 8. Image:
`schematics/wheels/wheels-sch-p08.png`, 3300 × 2550 pixels, 300 dpi. The
right edge of the scan is cut at about x 3290-3300.

**Status:** pin-level trace of every drawn symbol and wire, read on 19 November 2026 from full-resolution crops (enlarged 1.6 to
14 times, with a 10, 25 or 50 pixel grid drawn on the crop, never reduced).
It starts from `docs/index/sheet-08.md` and corrects it in several places
(see "Corrections to the index"). Reviewed on 19 November 2026 by an independent reading: no wiring change.

Nothing here comes from MAME, another emulator or another core.

**Netlist:** `docs/trace/SHEET_08.net` is the machine-readable half of this
trace (format: `docs/NET_NAMES.md`). With the netlists of sheets 1, 2, 9
and 10, the netlist parses; the gate drawn "K3" is K3 and sheet 2's
hay-bale gate moved to K9 (U1, settled after the review).

## Independent review

19 November 2026. Reviewed in an independent second reading, without MAME or any other
emulator or core before finishing its own reading. Source:
`schematics/wheels/wheels-sch-p08.png` only (and, for U1, U5 and U9, the
matching gates on `wheels-sch-p02.png` and the 7493 drawing style on
`wheels-sch-p01.png`).

**How.** The whole drawing in full-resolution tiles at 1.25× to 1.5× with a
50 px grid; every gate, pin digit and label at 3.5× to 16×; the two groups
of upward-reading labels rotated 90° and enlarged 5× and 7×. Junctions
measured by a script that gives the ink width of the crossing line row by
row beside the other line (grey < 140), and the height of the other line
column by column: dots (1003,1500), (1013,1948), (1130,1810), (1030,965),
(1172,1165), (1195,1303), (1475,1222), (1700,1100), (1670,1243),
(1853,1300), (755,1622), (711,1650), (2165,1840), (2335,1595); plain
(755,1650), (711,1677), (600,1494), (594,1845), (596,1943), (828,1443),
(828,1470), (828,1497), (897,1443), (897,1470), (897,1497), (896,1527),
(1012,1444), (1012,1471), (1090,1527), (1088,1808), (1700,1243),
(1700,1300), (1853,1134), (1880,1134), (1880,1235), (1880,1262),
(1823,1357), (1851,1357). A line follower from x≈2200-2700 to the right
shows that the H2.6 wire (y≈1842 → 1852) and K6's four input wires
(1650 → 1657, 1678 → 1685, 1705 → 1712, 1732 → 1740) reach the cut edge
at x≈3298 with nothing joining them; the ACTIVE wire ends at the riser
x≈3264, the D wire at x≈3291, and the four select wires at the risers
x≈3152, 3180, 3207, 3237. The diode matrix was read crossing by crossing
at 1.5× and checked by a second script counting diode ink left of each
column above each row (an empty crossing counts 0, a diode 194-247; the
one other non-zero, row A at E8 = 292, is the "ALL DIODES IN914" note,
which sits just above row A there, (2565,1055,2625,1090)).

**Result.** Every pin row, wire run, junction and printed pin number agrees
with the scan and with the 74xx pinout of the printed part (7400, 7404,
7410, 7420, 7425, 7486, 7493, 74107, 74150, 555); every designator agrees
with `docs/index/BOARD_LAYOUT.md` (with the K3 clash, U1, and the blotted
K6, U5). The 23 diodes are where the table says (row A E3, E4, E5, E11,
E12, E13; row B E4, E8, E9, E10, E12; row C E1-E8, E10-E13), cathode bar
at the row end (two diodes at 12×, (2745,1070,2800,1125) and
(2575,1125,2630,1175)), and the columns go to M3 pins 8 7 6 5 4 3 2 1 23
22 21 20 19 18 17 16 left to right (all printed, the 10-15 E numbers under
the last six). M3: strobe "ST" grounded, A-D = pins 15, 14, 13, 11 to the
risers 2(H), 4(H), 8(H), 16(H), W "OUT 10" to H4.5. The 555 network is as
tabled: 7 at the node between the two 270 Ω, 6 at the node under the lower
270 Ω and the 0.33 MF, 2 (trigger) only from J1.3, 4 from L2.6, 3 to
M1.1, 1 to ground, 8 to the 100 Ω / 100 MF / 0.1 MF node, 5 not drawn
(crop (690,1040,920,1320) at 4×). Test point leaders 128-135 end where the
table says, and the probe notes read as transcribed (200,280,3300,560); the
logic of each (lines 178-191 and 242-255 for TP128; 60-63 + 64k for TP129;
lines 60-61 for TP130; the row folding 2-3/12-13, 4-5/10-11, 6-9) checks.
**No wiring change**; `SHEET_08.net` is unchanged apart from its header
line, and `net2v.py --names 8` parses it.

Verdicts on the open items:

- **U1 (K3).** The printed designator is **K3**, certain: at 9× and 16×
  (1925,1065,2010,1135) the second glyph is a 3 with a flat right back and
  an open left side. Agreed: one of the two drawn K3a gates must be
  K9a, but **the scan favours the other assignment**: sheet 2's glyph, at
  6× and 16× ((2190,1390,2295,1490) and (2225,1415,2265,1445) on
  `wheels-sch-p02.png`), is a closed oval with no open left side, so it
  reads 8, 9 or 3, not clearly 3; and K9's troubleshooting line "Missing
  boundary lines" fits sheet 2's hay-bale gate, while K3's "Video rolls
  vertically" fits sheet 1. So the evidence points to sheet 2's gate being
  K9a and this one K3a. K9 is kept in the netlist (provisional, logic
  identical) because moving it means changing sheet 2's reviewed netlist,
  module and reference; open.
- **U2 (H letters).** Rotated 7× (3135,715,3255,790): digits 16, 8, 4, 2
  (the 8 is drawn as the same narrow glyph as the left-hand "8(V)"). The
  bracketed letter is a solid blob as wide as the bracket, while the
  left-hand "(V)" letters (365,680,600,760) are thinner open V shapes. This
  supports H (two verticals) over V, besides the function argument. Still
  uncertain, as the trace says.
- **U3 (H2.6 to C CAR).** Agreed, it should be joined to sheet 2's C CAR
  (E3.10). Polarity: a selected column with a diode on a low row is low,
  so M3's W (inverting) is high on car pixels; H4a (NAND, with ACTIVE, D
  and K6.8 high) is then low (TP135 "Darkens image of C car"); H2b (NAND
  with inputs tied) inverts again, so H2.6 is **high on car pixels**, which
  is what sheet 2's E3 (7425 NOR into the video, TP28 "Darkens R cars, C
  ca[r]") needs. H2.6 is the sheet's only output, and C CAR has no other
  driver. The far end is not on the scan, so it stays a reading from
  function. `[CCAR_OUT]` was **not** renamed to `CCAR` in the netlist:
  that renames sheet 2's wire `NET_CCAR` too, which makes sheet 2's
  committed reference stale, so it belongs with the step that regenerates
  the references and updates sheet 2's module.
- **U5 (J4 or K6).** The designator is unreadable at 14×
  (2610,1670,2665,1730): two rows of blots, the lower starting with a
  K-like stroke. Agreed, **K6** by pin usage (J4 has both halves on
  sheet 2; K6 only section a; E3, the board's third 7425, is not offered by
  the drawing). K6's troubleshooting line names only C cars, a weak extra
  hint for a C-car gate.
- **U6 (L1 pins).** Agreed. At 6× (1060,1130,1220,1300) L1 is drawn exactly
  like sheet 1's 7493s (compare M8, (1330,990,1530,1230) on
  `wheels-sch-p01.png`): first top pin to a ground symbol, second to a
  small "+5" mark (sheet 1's M8 has the same forked blob, (1405,1020,1420,
  1040) there), third and fourth tied to the reset wire, "R" inside under
  them; clock A top left with a bubble and a "1?" digit, clock B lower left
  with a "1" digit; QA (first bottom pin) looped to clock B. The digits are
  blots; the placement by house style and the QA loop stands.
- **U8 (9 px break).** At 14× (1150,865,1210,905) the break is x 1178-1185
  on a thin (≈3 px) stretch of the y≈881 wire, with clean ends, no dot, no
  arrow, no label and nothing crossing. Agreed: one wire.
- **U9 (stroke inside K6).** At 7× (2575,1630,2700,1770) the strobe riser
  x≈2630 comes up from the "+5" text (2620,1740,2645,1757) to y≈1705, a
  digit blot (pin 11) beside it at (2620,1715); the stroke at y≈1712 joins
  it to the input bar and does **not** continue right of the bar (pin 10's
  wire is at y≈1706-1708 outside). Read as part of the strobe drawing, as
  the trace does; joining pin 10 to the strobe would make the gate a plain
  inverter of pin 10, which makes no sense.

Additions (no wiring change):

1. **Dashed outline.** A dashed rectangle, not mentioned in the trace, runs
   from (665,748) right to x≈3117 and down to y≈2185 (≈2165 at the left, the scan's skew), then back to x≈655
   (tiles (250,600,1050,1200), (600,1950,3300,2300), (2850,540,3300,1000)).
   It encloses all the circuitry; the left label risers, the CAMTN, C and
   STEER entries, D, ACTIVE and the four H labels are outside it, and the
   K6 inputs and the H2.6 wire cross its right side. It has no dots and no
   electrical meaning; it probably marks the C-car circuit as a block.
2. **The 100 MF polarity (U10).** At 5× (660,900,850,1020) a "+" above the
   top plate and a "-" below the bottom plate are both visible: the
   positive plate is on the M2.8 node, as the netlist comment says.
3. **Troubleshooting directions.** By this trace a stuck H1 lets the 16-line
   picture repeat down the raster, and a broken K6 window repeats it along
   the line, but the tables say H1 "Multiple C-cars horizontally" and K6
   "Multiple C-cars vertically": swapped in raster terms. It would fit if
   the manual describes the screen as the player sees it on a monitor
   mounted on its side; this sheet does not show that, so it is recorded
   only as an observation to check against the operations manual.

All coordinates are pixels of the page image. A box is `(x0,y0,x1,y1)`.
Confidence: **certain** (read without doubt), **clear** (read, with a small
doubt about a glyph that does not change the wiring), **uncertain** (an
open item with a number in "Unresolved").

## How it was read

- The whole drawing in overlapping 1.6× to 2.5× tiles, then every symbol,
  pin number, label and doubtful crossing at 4× to 14×, with grid lines so
  that each wire could be followed by its coordinates.
- Wires were followed by scanning rows and columns for dark runs (grey
  level under 140) and by a tracker that follows a line through the scan's
  skew (lines drift by about 12 px left over 1000 px down, and by about
  8 px down over 900 px right). This gives the extent of each wire and
  every gap (for example x≈1853 has two separate verticals, 1103-1231 and
  1258-1387; x≈898 has 962-1189 and 1272-1668).
- **Junctions** by ink width, as on sheets 2 and 9: the crossing line is
  measured in the rows (or columns) just beside the other line. A drawn
  dot widens a 5-6 px line to 9-21 px over two or more rows; a plain
  crossing does not widen it. Every crossing that decides a connection was
  measured ("Junctions").
- The two groups of upward-reading labels (left x≈370-600, right
  x≈3140-3250) were rotated and enlarged 5-6×.
- The diode matrix was read crossing by crossing at 3×, then checked by a
  script that looks for diode ink on the left of each column above each
  row; one diode was enlarged 12× to read its orientation.

## Corrections to the index

1. **The 7425 printed "J4 or K6" is K6** (section b, pins 8-13): sheet 2
   uses both halves of J4 and only section a of K6 (U5).
2. **M2's pins are traced:** trigger (2) from J1.3 (TP130), reset (4)
   from L2.6 (TP128), output (3) to M1.1 (TP131), 7 and 6 on the 270 ohm
   chain from STEER, 5 not drawn, 8 through 100 ohm to +5.
3. **The diode rows are traced:** row A (y≈1107) is K3.12, row B (y≈1165)
   is L3.3, row C (y≈1222) is L3.6. The count is 23 (6, 5, 12), as the
   index guessed; every diode is placed below.
4. **"About six wires" off the right edge are five:** K6's four inputs and
   H2.6. The two wires at y≈1597 and y≈1625 are ACTIVE and D, which turn
   up inside the scan to the top-right labels.
5. **ACTIVE and D are inputs** (open chevrons at the outer, left end of
   each label), into H4.2 and H4.4.
6. **The 0.001 MF** is on H2.6 (to ground), not on H2's input.
7. **M3's strobe** is printed "ST" (pin digit a blot, 9 by the pinout) and
   its output "OUT" (pin 10); it is grounded.
8. **128(V)** reads clearly; the order of the left labels is confirmed.
9. **K3 clashes with sheet 2** (new, U1).

## Chips

All designators agree with the board layout (`docs/index/BOARD_LAYOUT.md`)
and the troubleshooting tables (ops pages 11-13), except the K3 clash (U1).

| Pos | Type | Sections on this sheet | Symbol box | Designator | Notes |
|---|---|---|---|---|---|
| H1 | 74107 | a (1, 2, 3, 4, 12, 13) | (1320,1180,1385,1300) | clear (printed like "N1") | "(107)" inside; troubleshooting: "Multiple C-cars horizontally" |
| H2 | 7400 | b (4, 5 → 6) | (2235,1575,2305,1625) | clear (printed like "N2") | inputs tied; a on sheet 9, c, d on sheet 2 |
| H4 | 7420 | a (1, 2, 4, 5 → 6) | (2425,1575,2500,1640) | clear (printed like "N4") | b on sheet 2 |
| J1 | 7400 | a (1, 2 → 3); d (12, 13 → 11) | (1345,1825,1425,1885), (1070,950,1145,1005) | certain | |
| J2 | 74107 | a and b | (1165,1780,1235,1905), (980,1775,1050,1905) | certain | |
| K1 | 7486 | b (4, 5 → 6); c (9, 10 → 8) | (1565,1065,1645,1125), (1565,1210,1645,1270) | certain | XOR symbol; a on sheet 2 |
| K3 | 7410 | a (1, 2, 13 → 12) | (1920,1060,2000,1140) | clear (review: certain, the 3 is open on the left at 16×); **section clash U1** | b, c on sheet 1; a also on sheet 2 |
| K6 | 7425 | b (9, 10, 12, 13, strobe 11 → 8) | (2595,1665,2665,1745) | **U5** (printed "J4 or K6") (review: blots at 14×; K6 agreed by pin usage) | NOR symbol; a on sheet 2 |
| L1 | 7493 | whole | (1095,1200,1210,1260) | certain | pin digits blots (U6) |
| L2 | 7420 | a and b | (780,1600,870,1720), (780,1775,870,1890) | certain | |
| L3 | 7400 | a (1, 2 → 3); b (4, 5 → 6); d (12, 13 → 11) | (1920,1220,1990,1265), (1915,1375,1990,1430), (1650,1375,1715,1430) | certain | troubleshooting: "Distorted R-cars - C-car body missing" |
| M1 | 7404 | a (1 → 2); b (3 → 4); d (9 → 8) | (935,945,990,995), (1735,1080,1790,1130), (1735,1215,1790,1265) | clear (printed like "H1", "04") | c on sheet 1 |
| M2 | 555 | whole | (760,1155,860,1305) | certain | printed "355" (first 5 like 3) |
| M3 | 74150 | whole | (2110,1270,3045,1365) | certain | 16-to-1 selector; inverting output W printed "OUT" |

## Pin tables

"→" is the direction of the signal. Wire coordinates are the run of the
wire on the page (they drift with the scan's skew).

### Inputs on the left

| Label | Wire | Box | Confidence |
|---|---|---|---|
| CAMTN | open chevron at (275,650); right on y≈650 to x≈361, down to y≈1435, right on y≈1435-1445 to x≈1586, up to L3.12 (y≈1373) | (270,640,1600,1440) | certain |
| /VRST | x≈389 down (drifting to x≈370) to y≈1941, right to the dot (1013,1948) = J2.10, on to x≈1217 and up to J2.13 | (365,680,1230,1950) | certain |
| 4(V) | x≈416 → y≈1870 → L2.9 | (395,680,800,1880) | certain |
| 8(V) | x≈443 → y≈1843 → L2.10 | (425,680,800,1850) | certain |
| 128(V) | x≈472 → y≈1703 → L2.4 | (455,680,800,1710) | clear (digits slightly blurred) |
| 2(V) | x≈501 → y≈1676 → L2.5 | (485,680,800,1685) | certain |
| 16(V) | x≈529 → y≈1649 → dot (711,1650): L2.2; down x≈711 to y≈1818 → L2.12 | (510,680,800,1825) | certain |
| 32(V) | x≈557 → y≈1621 → dot (755,1622): L2.1; down x≈755 to y≈1790 → L2.13 | (540,680,800,1795) | certain |
| 1(V) | x≈584 → y≈1494, right to the dot (1003,1500): up x≈1013 to y≈1219 → L1.14; on to x≈1090, down to y≈1838 → J2.12 | (570,680,1180,1845) | certain |
| C (note WHEEL MODULATION) | open chevron at (255,2205); right to x≈330, up (drifting to x≈348) to y≈1463, right on y≈1463-1473 to x≈1614, up to L3.13 (y≈1400) | (250,1455,1625,2230) | certain |
| STEER | from the arrowhead at the circled 23 (edge pin 23, circle (705,2195,755,2235)) left to x≈590, up x≈590-605 to y≈1057, right to x≈720, down to the upper 270 ohm | (580,1050,760,2235) | certain |

The STEER arrowhead points at the edge pin; electrically the wire is the
steering pot's node (sheet 11), an analog input of the timer.

### V-count decodes: L2

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| L2.1 | ← 32(V) | (770,1610,800,1630) | certain |
| L2.2 | ← 16(V) | (770,1640,800,1660) | certain |
| L2.5 | ← 2(V) | (770,1665,800,1685) | certain |
| L2.4 | ← 128(V) | (770,1695,800,1710) | certain |
| L2.6 | → right to x≈893, up x≈893-899 to y≈1272, left to M2.4; TP128's leader ends at (893,1625) | (860,1270,905,1665) | certain; TP128 |
| L2.13 | ← 32(V) (x≈755) | (770,1780,800,1800) | certain |
| L2.12 | ← 16(V) (x≈711) | (770,1810,800,1825) | certain |
| L2.10 | ← 8(V) | (770,1835,800,1850) | certain |
| L2.9 | ← 4(V) | (770,1862,800,1878) | certain |
| L2.8 | → right on y≈1835 to J2.9; TP129's leader starts at (885,1835) | (860,1825,1000,1845) | certain; TP129 |

### Start pulse: J2, J1a

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| J2.8 (J) | ← +5 (945,1755) | (935,1750,1000,1810) | certain |
| J2.9 (clock, bubble) | ← L2.8 | (970,1825,1000,1845) | certain |
| J2.11 (K) | ground symbol (945,1905) | (935,1850,1000,1910) | certain |
| J2.10 (/CLR) | ← /VRST (dot (1013,1948)) | (1005,1890,1020,1950) | certain |
| J2.5 (Q, upper right, printed "5") | → right on y≈1808: dot (1130,1810) up to y≈1740, right to x≈1312, down to J1.2 (y≈1842); on to J2.1 (crossing x≈1088 without a dot) | (1045,1735,1350,1845) | certain |
| J2.6 (/Q) | no wire | | certain |
| J2.1 (J) | ← J2.5 | (1150,1800,1170,1815) | certain |
| J2.12 (clock, bubble) | ← 1(V) (x≈1088, y≈1838) | (1085,1830,1170,1845) | certain |
| J2.4 (K) | left on y≈1858 to x≈1127, down to the ground symbol (1127,1910) | (1120,1850,1170,1920) | certain |
| J2.13 (/CLR) | ← /VRST (x≈1217) | (1210,1895,1225,1950) | certain |
| J2.3 (Q, upper right) | no wire | | certain |
| J2.2 (/Q, lower right, printed "2") | → right on y≈1868 to J1.1 | (1235,1860,1350,1875) | certain |
| J1.2 | ← J2.5 | (1330,1835,1350,1850) | certain |
| J1.1 | ← J2.2 | | certain |
| J1.3 | → right to x≈1455, up to y≈1527, left on y≈1527 to x≈828, up to M2.2 (y≈1305); TP130's leader ends at (1442,1859) | (825,1300,1465,1880) | certain; TP130 |

### Steering timer: M2

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| M2.8 | ← up x≈832 to the dot (832,903): 100 ohm up to +5 (832,775); left on y≈903 to the 0.1 MF (dot (780,903)) and the 100 MF, both to ground | (700,770,840,1160) | certain |
| M2.7 | ← left on y≈1172 to the dot (718,1172) between the two 270 ohm | (715,1165,770,1180) | certain |
| M2.6 | ← left on y≈1283 to the dot (718,1283) under the lower 270 ohm; 0.33 MF down to ground | (715,1275,770,1400) | certain |
| M2.2 (bottom right, printed "2") | ← J1.3 (x≈828) | (820,1300,845,1530) | certain |
| M2.1 (bottom left, printed "1") | ground symbol (785,1395) | (775,1300,800,1400) | certain |
| M2.4 (lower right, printed "4") | ← L2.6 | (860,1260,905,1280) | certain |
| M2.3 (upper right, glyph like "3" or "2") | → right to x≈900, up to y≈962, right to M1.1; TP131's leader ends at (903,1095) | (860,955,940,1195) | clear (glyph; 3 by the pinout and the bottom "2"); TP131 |
| M2.5 | not drawn | | certain |
| upper 270 ohm | from the STEER wire (corner (720,1058)) to the dot (718,1172) | (700,1055,740,1172) | certain |
| lower 270 ohm | from (718,1172) to (718,1283) | (700,1172,740,1283) | certain |

### 16-line window: M1a, J1d, H1, L1

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| M1.1 | ← M2.3 | (920,955,940,970) | certain |
| M1.2 | → right on y≈963 to the dot (1030,965): J1.13; up x≈1030 to y≈880, right on y≈880-890 (a 9 px break at x 1177-1186, U8) to x≈1450, down to y≈1337, left to x≈1348, up to H1.13 | (985,875,1455,1340) | wiring clear (U8) |
| J1.13 | ← M1.2 | (1050,955,1075,970) | certain |
| J1.12 | ← y≈995 from x≈1030, which comes up from y≈1078 (separate from the M1.2 riser: gap 968-992); the y≈1078 wire runs right to x≈1420 and down to H1.2 | (1025,990,1425,1270) | certain |
| J1.11 | → right to x≈1170, down to L1's third top pin (y≈1200); dot (1172,1165): right to x≈1195 and down to L1's fourth top pin | (1140,970,1200,1205) | certain |
| L1.14 (clock A, top left, bubble) | ← 1(V) (x≈1013 from y≈1219) | (1010,1210,1100,1225) | wire certain; digit U6 |
| L1.1 (clock B, lower left, bubble) | ← y≈1248 from x≈1055, down to y≈1302, right to x≈1110, up to L1.12 | (1050,1240,1115,1305) | wire certain; digit U6 |
| L1.10 (first top pin) | → up to y≈1165, left to the ground symbol (1085,1180) | (1080,1160,1115,1205) | wire certain; digit U6 |
| L1.5 (second top pin) | → up to a forked mark (1140,1150), read as the +5 symbol | (1130,1140,1150,1205) | wire certain; mark and digit U6 |
| L1.2, L1.3 (third and fourth top pins) | ← J1.11 | (1160,1160,1200,1205) | wire certain; digits U6 |
| L1.12 (QA, bottom 1st) | → loop to L1.1 | (1100,1255,1120,1305) | wire certain; digit U6 |
| L1.9 (QB, bottom 2nd) | → down x≈1137 to y≈1420, right to x≈1528, up to K1.5 (y≈1112) | (1130,1105,1535,1425) | wire certain; digit U6 |
| L1.8 (QC, bottom 3rd) | → down x≈1165 to y≈1388, right to x≈1500, up to K1.9 (y≈1250) | (1160,1245,1505,1395) | wire certain; digit U6 |
| L1.11 (QD, bottom 4th) | → down x≈1195: dot (1195,1303) right to x≈1250, up to H1.12 (y≈1240); on down to y≈1362, right to x≈1472, up: dot (1475,1222) to K1.10; on up to K1.4 (y≈1085) | (1190,1080,1480,1365) | wire certain; digit U6 |
| H1.1 (J) | ← +5 (1282,1145): riser x≈1282, dot (1282,1207) | (1275,1140,1325,1215) | certain |
| H1.4 (K) | ← the same riser, corner (1282,1265) | (1275,1210,1325,1270) | certain |
| H1.12 (clock, bubble) | ← L1.11 | (1250,1230,1320,1310) | certain |
| H1.13 (/CLR) | ← M1.2 (x≈1348 from y≈1337) | (1340,1295,1355,1340) | certain |
| H1.3 (Q, upper right) | no wire | (1375,1200,1390,1215) | certain |
| H1.2 (/Q, lower right, printed "2") | → right on y≈1265 to x≈1420, up to y≈1080 → J1.12 | (1380,1075,1425,1270) | certain |

### Row decodes: K1, M1b, M1d, K3, L3

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| K1.4 | ← L1.11 (x≈1477, y≈1085) | (1475,1075,1570,1095) | certain |
| K1.5 | ← L1.9 (x≈1530, y≈1112) | (1525,1105,1570,1120) | certain |
| K1.6 | → right on y≈1100 to the dot (1700,1100): on to M1.3; up x≈1700 to y≈1032, right to x≈1883, down to K3.2 (y≈1076); down x≈1700 (crossing y≈1243 and y≈1300 without dots) to y≈1325, right to x≈1822, down (crossing y≈1357 without a dot) to y≈1415, right to L3.4 | (1640,1025,1925,1420) | certain |
| K1.10 | ← L1.11 (dot (1475,1222)) | | certain |
| K1.9 | ← L1.8 (x≈1505, y≈1250) | | certain |
| K1.8 | → right on y≈1243 to the dot (1670,1243): on to M1.9 (crossing x≈1700 without a dot); down x≈1672 to y≈1298, right on y≈1300 (crossing x≈1700 without a dot) to the dot (1853,1300): up x≈1853 to y≈1262 → L3.2; down x≈1853 (crossing y≈1325, y≈1357 without dots) to y≈1392 → L3.5 | (1640,1235,1925,1400) | certain |
| M1.3 | ← K1.6 | (1720,1095,1740,1105) | certain |
| M1.4 | → right on y≈1100 to x≈1853, down to y≈1231 (separate from the lower x≈1853 wire: gap 1232-1257), right → L3.1 (y≈1232) | (1785,1095,1925,1240) | certain |
| M1.9 | ← K1.8 | (1720,1238,1740,1250) | certain |
| M1.8 | → right to x≈1823, up to y≈1135 (crossing x≈1853, x≈1880 without dots), right → K3.1 | (1785,1130,1925,1250) | certain |
| L3.12 | ← CAMTN (x≈1585, y≈1373) | (1580,1365,1655,1380) | certain |
| L3.13 | ← C (x≈1612, y≈1400) | (1608,1395,1655,1410) | certain |
| L3.11 | → right to x≈1795, up to y≈1357, right (crossing x≈1823, x≈1853 without dots) to x≈1880, up to y≈1102 → K3.13 (crossing y≈1300, 1262, 1235, 1135 without dots) | (1710,1095,1925,1405) | certain |
| K3.2 | ← K1.6 (y≈1076) | (1880,1065,1925,1085) | certain |
| K3.13 | ← L3.11 | (1880,1095,1925,1110) | certain; U1 |
| K3.1 | ← M1.8 | (1880,1128,1925,1140) | certain; U1 |
| K3.12 | → right on y≈1107: **row A** of the matrix; TP132's leader ends at (2043,1107) | (1995,1100,2870,1120) | certain; TP132; U1 |
| L3.1 | ← M1.4 | | certain |
| L3.2 | ← K1.8 | | certain |
| L3.3 | → right to x≈2020, up to y≈1163, right: **row B**; TP133's leader starts at (2008,1255) | (1990,1160,2810,1265) | certain; TP133 |
| L3.5 | ← K1.8 | (1880,1385,1920,1398) | certain |
| L3.4 | ← K1.6 | (1880,1410,1920,1420) | certain |
| L3.6 | → right on y≈1400 to x≈2062, up to y≈1220, right: **row C**; TP134's leader ends at (2042,1402) | (1990,1215,2870,1410) | certain; TP134 |

### Multiplexer: M3

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| M3.8 … M3.16 (data, top edge) | the sixteen column wires of the matrix (table below); printed 8 7 6 5 4 3 2 1 23 22 21 20 19 18 17 16 left to right, and under the last six the E numbers 10 11 12 13 14 15 | (2110,1240,3060,1300) | clear (23 and 22 blots; order and the E numbers fit the 74150 pinout) |
| M3.9 (strobe, printed "ST") | → down x≈2143 to the ground symbol (2143,1405) | (2125,1345,2160,1415) | clear (digit a blot, 8 or 9; 9 by the pinout) |
| M3.15 (A) | ← down x≈2790 to y≈1540, right to x≈3235, up the riser to the label 2(H) | (2780,1350,3250,1550) | wire certain; label U2 |
| M3.14 (B) | ← x≈2845, y≈1500, riser x≈3207: 4(H) | (2835,1350,3220,1510) | wire certain; label U2 |
| M3.13 (C) | ← x≈2900, y≈1457, riser x≈3180: 8(H) | (2890,1350,3195,1465) | wire certain; label U2 |
| M3.11 (D) | ← x≈2955, y≈1415, riser x≈3152: 16(H) | (2945,1350,3165,1420) | wire certain; label U2 |
| M3.10 (W, printed "OUT") | → down x≈2535 (1366-1564) to H4.5 | (2525,1355,2545,1570) | certain |

### Output gating: H4a, K6b, H2b

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| H4.5 | ← M3.10 | (2500,1560,2540,1572) | certain |
| H4.2 | ← left on y≈1592 from x≈3262, which comes down the riser from the label ACTIVE | (2495,1585,3275,1605) | wire certain; label clear (U7) |
| H4.4 | ← left on y≈1622 from x≈3290, down the riser from the label D | (2495,1615,3300,1632) | wire certain; label U7 |
| H4.1 | ← K6.8: x≈2530 (1647-1691) | (2495,1640,2535,1695) | certain |
| H4.6 | → left on y≈1597 to the dot (2335,1595): H2.4 and H2.5 (tied by x≈2335); TP135's leader ends at (2375,1597) | (2300,1585,2440,1625) | certain; TP135 |
| K6.9 | ← y≈1650, off the cut right edge (y≈1657 at x 3299) | (2660,1640,3300,1660) | wire certain; far end U4 |
| K6.13 | ← y≈1677, off the edge (y≈1684) | (2660,1670,3300,1690) | wire certain; far end U4 |
| K6.10 | ← y≈1702, off the edge (y≈1712) | (2660,1695,3300,1715) | wire certain; far end U4 |
| K6.12 | ← y≈1730, off the edge (y≈1740) | (2660,1725,3300,1745) | wire certain; far end U4 |
| K6.11 (strobe) | ← +5 (2635,1750), riser x≈2632 into the gate body; a short stroke at y≈1712 joins the riser to the input bar (U9) | (2620,1700,2660,1755) | clear (U9) |
| K6.8 (bubble, printed "8") | → left to x≈2530, up to H4.1 | (2525,1645,2610,1695) | certain |
| H2.4, H2.5 | ← H4.6 | (2300,1580,2340,1620) | certain |
| H2.6 | → left to x≈2165, down to the dot (2165,1840): right on y≈1842-1853 off the cut right edge; on down to the 0.001 MF and ground (2165,1945) | (2160,1590,3300,1950) | wire certain; far end U3 |

## The diode matrix

Box (2060,880,3080,1290). Three row wires run right from the decoders;
sixteen column wires run down from the pull-ups into M3's data pins. A
1N914 (note "ALL DIODES IN914", (2565,1055,2625,1090)) is drawn as a short
diagonal from the row wire (dot on the row) up and right to the column
(dot on the column, about 40 px above the row). At 12× (2265,1060,2325,1120)
the bar of the symbol is at the row end and the triangle widens towards the
column: **cathode on the row, anode on the column**. With the pull-ups this
is a wired AND: a column is low when any row that has a diode on it is low.

Row wires (all three are active low, high except on their lines):

| Row | Driver | y | Runs from → to | TP |
|---|---|---|---|---|
| A | K3.12 = NAND(K1.6, L3.11, M1.8) | ≈1107 (1108 at x 2150, 1118 at x 2850) | 1995 → 2862 | 132 |
| B | L3.3 = NAND(M1.4, K1.8) | ≈1165 (1165 → 1174) | 2020 → 2805 | 133 |
| C | L3.6 = NAND(K1.8, K1.6) | ≈1222 (1221 → 1231) | 2062 → 2862 | 134 |

Columns ("x" = a 13K unit of block RB5, "y" = of RB4, as printed beside
each resistor, (2105,895,3080,1000); the note reads "x = RESISTOR IN BLOCK
RB5, y = .. .. .. RB4" (1670,860,1960,905) and "(2) BLOCK RESISTORS
8-UNITS @ 13KΩ 5% EA." (2100,835,2720,870)). Diode boxes are the crossing
area `(xcol-60, yrow-50, xcol+5, yrow+5)`.

| E | M3 pin | Column x | Pull-up | Row A | Row B | Row C | E equals |
|---|---|---|---|---|---|---|---|
| 0 | 8 | 2148 | RB5 x | – | – | – | 1 |
| 1 | 7 | 2203 | RB5 x | – | – | diode (2160,1180,2205,1222) | C |
| 2 | 6 | 2260 | RB5 x | – | – | diode (2215,1180,2262,1223) | C |
| 3 | 5 | 2316 | RB5 x | diode (2270,1065,2318,1110) | – | diode (2272,1182,2318,1223) | A·C |
| 4 | 4 | 2372 | RB5 x | diode (2328,1068,2374,1112) | diode (2328,1125,2374,1169) | diode (2328,1182,2374,1224) | A·B·C |
| 5 | 3 | 2428 | RB4 y | diode (2385,1070,2430,1113) | – | diode (2385,1183,2430,1225) | A·C |
| 6 | 2 | 2483 | RB4 y | – | – | diode (2440,1185,2485,1226) | C |
| 7 | 1 | 2540 | RB4 y | – | – | diode (2495,1185,2542,1227) | C |
| 8 | 23 | 2625 | RB4 y | – | diode (2580,1130,2627,1171) | diode (2580,1188,2627,1228) | B·C |
| 9 | 22 | 2680 | RB4 y | – | diode (2635,1130,2682,1172) | – | B |
| 10 | 21 | 2735 | RB4 y | – | diode (2692,1128,2737,1173) | diode (2690,1188,2737,1229) | B·C |
| 11 | 20 | 2792 | RB4 y | diode (2748,1075,2794,1117) | – | diode (2748,1190,2794,1230) | A·C |
| 12 | 19 | 2848 | RB4 y | diode (2805,1075,2850,1118) | diode (2805,1128,2850,1174) | diode (2805,1192,2850,1231) | A·B·C |
| 13 | 18 | 2903 | RB5 x | diode (2862,1075,2905,1118) | – | diode (2862,1192,2905,1231) | A·C |
| 14 | 17 | 2960 | RB5 x | – | – | – | 1 |
| 15 | 16 | 3015 | RB5 x | – | – | – | 1 |

Counts: row A 6, row B 5, row C 12; 23 diodes. RB5 holds E0-E4 and
E13-E15 (8 units), RB4 E5-E12 (8 units), as the "(2) block resistors,
8 units" note says. The +5 rail of the left block (y≈897) goes down
x≈2093 to "+5" (2093,1040); the right block's rail goes down x≈3075 to "+5"
(3075,1050). "–" means the row wire crosses the column with no diode and no
dot (all 48 crossings checked visually at 3×, and by script for diode ink).
Two stray specks on the rows, (2235,1108) and (2490,1217), touch no column
and no diode.

M3's output W (pin 10) is the inverse of the selected input E[D C B A],
with A = 2(H), B = 4(H), C = 8(H), D = 16(H) (U2): W is high where the
selected column has a diode on a row that is low.

## Junctions

Ink width of the crossing line in the rows beside the other line (pixels,
grey < 140). Dots: 9 to 21 px over two or more rows. Plain: 4 to 7 px.

| Point | Widths beside | Read |
|---|---|---|
| (755,1622), (711,1650) | 11, 13 / 11, 11 | dots (32(V), 16(V) to L2b) |
| (755,1650), (755,1677), (755,1704), (711,1677), (711,1704) | 5-6 | plain |
| (600,1436), (600,1464), (600,1494), (600,1621), (598,1649), (597,1678), (597,1705), (594,1845), (593,1873), (596,1943) | 4-6 | plain (STEER riser crossing the left wires) |
| all crossings of the eight left labels with y≈1435 and y≈1463 (x 375-585) | 5-6, seen at 4× | plain |
| (828,1443), (828,1470), (828,1497) | 5-6 | plain (M2.2 riser) |
| (898,1443), (898,1470), (898,1497), (898,1527) | 5-6 | plain (M2.4 riser) |
| (1003,1500) | 7, 10 | dot (1(V) to L1.14) |
| (1012,1444), (1012,1471) | 5-6 | plain |
| (1090,1527) | 6, 12, 7 (one row is the horizontal) | plain |
| (1088,1808) | 5-6 | plain |
| (1130,1810) | 9, 13 | dot (J2.5 to J1.2) |
| (1013,1948) | 11 | dot (/VRST to J2.10) |
| (832,903), (780,903) | 8, 11, 8 / seen at 2.5× | dots (M2 supply node) |
| (718,1172), (718,1283) | seen at 2.5× | dots (M2.7, M2.6) |
| (1030,965) | 8 | dot (corner and T; the riser below 968 is separate) |
| (1172,1165) | 8, 11, 9 | dot (J1.11 to both reset pins) |
| (1195,1303) | 10, 11, 10 | dot (L1.11 to H1.12) |
| (1282,1207) | seen at 5× | dot (+5 to H1.1) |
| (1475,1222) | 8, 9, 9 | dot (L1.11 to K1.10) |
| (1700,1100) | 9, 11, 8 | dot |
| (1670,1243) | 10, 19 | dot |
| (1700,1243), (1700,1300) | 5-6 | plain |
| (1853,1300) | 8, 10, 9 | dot |
| (1853,1135), (1880,1135), (1880,1235), (1880,1262) | 4-6 | plain |
| (1823,1358), (1851,1358) | seen at 6× | plain |
| (2165,1840) | 11 | dot (H2.6 to the 0.001 MF and the edge wire) |
| (2335,1595) | 14 | dot (H2.4, H2.5 tie) |
| every diode end on a row or column | dot | part of the diode drawing |

## Test points

Probe notes as printed at the top of the sheet, (200,290,3300,540). 133's
video note and 134, 135 are cut by the right edge of the scan.

| TP | Logic probe | Video probe | Leader ends on | Fits the trace? |
|---|---|---|---|---|
| 128 | HI and pulsing. | Two sets of four narrow black horizontal bars at the bottom of the CRT. | L2.6 wire, (893,1625) | yes: low on V lines with 128, 32, 16 and 2 set: 178-179, 182-183, 186-187, 190-191 and (with 64) 242-243, 246-247, 250-251, 254-255, two sets of four |
| 129 | HI and pulsing. | Four equally spaced narrow dark horizontal bars. | L2.8 wire, (885,1835) | yes: 32, 16, 8, 4 set: lines 60-63, 124-127, 188-191, 252-255 |
| 130 | HI and pulsing. | Single dark narrow horizontal bar just above upper course boundary. | J1.3 wire, (1442,1859) | yes: J2b sets when L2b first falls (line 60), J2a one falling edge of 1(V) later (line 62); J1.3 is low for lines 60-61, just above sheet 2's boundary on line 64 |
| 131 | (none printed) | Light adjustable horizontal band extending from TP130 to TP128. Position of band corresponds to setting of steering pot. | M2.3 wire, (903,1095) | yes: triggered by J1.3, timed by the STEER chain, reset by L2.6 |
| 132 | HI and pulsing. | Two dark narrow bars over wheels of C Car which become serrated during game. | row A, (2043,1107) | yes: low on window lines 2-3 and 12-13 (see below); L3.11 removes it while CAMTN and C are both high |
| 133 | HI and pulsing. | Two dark narrow b[ars ...] C Car. (cut) | L3.3 wire, (2008,1255) | yes: lines 4-5 and 10-11 |
| 134 | HI and pulsing. | Single dark narrow [...] C Car. (cut) | L3.6 wire, (2042,1402) | yes: lines 6-9 |
| 135 | Darkens image of C [Car ...] (cut) | | H4.6 wire, (2375,1597) | yes: H4.6 is low on the car's pixels |

The window lines: after M2's output falls, M1.2 goes high and L1 (cleared
until then by J1.11) counts falling edges of 1(V); QD falling after 16
counts toggles H1, whose /Q then holds L1 cleared until M2 is triggered
again (M1.2 low clears H1). With n = L1's count, K1.6 = QB xor QD and
K1.8 = QC xor QD, so row A is low for n = 2, 3, 12, 13, row B for 4, 5,
10, 11 and row C for 6-9 (rows fold symmetrically about the middle of the
16 lines).

## Passive parts

None has a drawn reference except the blocks RB5 and RB4.

| Part (netlist name) | Value as printed | Between | Box | Confidence |
|---|---|---|---|---|
| R_M2_8 | 100 Ω ("100Ω") | +5 and the M2.8 node | (815,800,850,890) | certain |
| C_M2_8A | 100 MF ("100 MF") | M2.8 node and ground | (705,925,745,1010) | clear; a small "+" at the top plate (722,940) is faint (U10) (review: "+" above the top plate and "-" below the bottom plate both visible at 5×, (660,900,850,1020)) |
| C_M2_8B | 0.1 MF ("0.1 MF") | M2.8 node and ground | (765,925,820,1010) | certain |
| R_STEER_M2_7 | 270 Ω | STEER (edge pin 23) and M2.7 | (700,1075,740,1170) | certain |
| R_M2_7_6 | 270 Ω | M2.7 and M2.6 | (700,1185,740,1265) | certain |
| C_M2_6 | 0.33 MF ("0.33 MF") | M2.6 and ground | (700,1310,790,1400) | certain |
| C_H2_6 | 0.001 MF ("0.001 MF") | H2.6 wire and ground | (2145,1860,2220,1950) | certain |
| RB5_E0 … RB5_E4, RB5_E13 … RB5_E15 | 13K each (block RB5, "x") | +5 and the column | (2140,895,2380,1000), (2895,895,3020,1000) | clear (13 vs 15: the 3 matches the 3 of "M3") |
| RB4_E5 … RB4_E12 | 13K each (block RB4, "y") | +5 and the column | (2420,895,2855,1000) | clear |
| D_<row>_E<n> (23) | 1N914 | row (cathode) and column (anode) | see the matrix table | certain |

## Off-sheet signals

Direction from the drawn ends: open chevron at the outer end = input; plain
wire end of a label group = input from another sheet.

| Label (as read) | Dir | Box | On | Driver (other netlists) | Confidence |
|---|---|---|---|---|---|
| CAMTN | in | (275,640,375,665) | L3.12 | sheet 2 B4.3 | certain |
| /VRST | in | (375,690,395,745) | J2.10, J2.13 | sheet 1 K2.5 | certain (overbar) |
| 4(V), 8(V), 128(V), 2(V), 16(V), 32(V), 1(V) | in | (400,690,595,745) | L2, L1.14, J2.12 | sheet 1 L7, L8 | certain (128(V) clear) |
| C (WHEEL MODULATION) | in | (255,2190,355,2215) | L3.13 | none yet | certain |
| STEER (edge pin 23) | in (analog) | (590,2180,720,2220) | upper 270 Ω | edge connector (sheet 11) | certain |
| D | in | (3210,600,3290,625) | H4.4 | none yet | U7 |
| ACTIVE | in | (3180,625,3270,650) | H4.2 | sheet 9 (jumper pad 7 net) | clear (glyphs blurred, U7) |
| 16(H), 8(H), 4(H), 2(H) | in | (3140,715,3250,790) | M3.11, 13, 14, 15 | sheet 1 M7, M8 | U2 |
| (none left, y≈1655, 1680, 1705, 1732) | in | (2660,1645,3300,1745) | K6.9, 13, 10, 12 | unknown | U4 |
| (none left, y≈1842) | out | (2160,1835,3300,1860) | H2.6 | here | U3 (likely C CAR) (review: polarity fits sheet 2's C CAR, high on car pixels; join agreed, rename deferred) |

## Unresolved

- **U1. K3's section a is drawn on two sheets.** Sheet 8 prints "K3 7410"
  clearly (1920,1060,2000,1140) (the 3 has the same shape as the 3 of
  "M3"), with pins 2, 13, 1 → 12 (3-input NAND, 7410 section a). Sheet 2's
  netlist also puts K3.1, K3.2, K3.13 → K3.12 on the hay-bale gate, and
  sheet 1 uses K3's sections b and c. One chip cannot carry both. The
  troubleshooting table gives K3 only "Video rolls vertically" (sheet 1).
  Alternatives: a misreading on sheet 2 (its K3 at (2195,1395,2290,1485)
  on `wheels-sch-p02.png`) or on this sheet, or a drafting error on one of
  the drawings with the gate in another 7410 that has a free section (the
  layout's 7410s: A4, D5, F9, H9, H10, H11, J9, K3, K9). `net2v.py` stops
  here: "sheet 8 line 124: K3.2 is already on a wire at sheet 2 line 123".
  **Placed at K9, provisionally**. Every
  7410 section on the board is accounted for in the per-sheet indexes
  (`docs/index/sheet-*.md`) except K9 section a (K9's sections b and c
  are on sheet 5, index groups 3), so one of the two drawn K3a gates must
  be K9a. Sheet 2's is already reviewed and implemented, so this sheet's
  gate takes K9 in the netlist and the code. The alternative, sheet 2's
  gate at K9a and this one at K3a, would change names only, not logic.
  The troubleshooting line for K9 ("Missing boundary lines") fits sheet
  2's hay-bale gate somewhat better than a C car wheel gate, a weak hint
  the other way. Open; the pin tables below keep the drawn "K3"
  and the netlist uses K9. (review: the printed K3 is certain; sheet 2's
  glyph is a closed oval, 8/9/3, so the scan and the K9 troubleshooting
  line favour sheet 2 = K9a, this sheet = K3a; K9 kept here at that point,
  since the swap touches sheet 2.)
  **Swapped after the review**: this gate is
  K3 section a in the netlist and the code, and sheet 2's hay-bale gate is
  K9 section a (`SHEET_02.net`, U15). Still provisional: only the board can
  settle which chip carries which gate. The logic is
  the same either way.
- **U2. The (H) letters of the select labels**, (3140,715,3250,790),
  rotated 6×: digits read 16, 8, 4, 2; the letter in each bracket is a
  blot. Read H: the left-hand V bits make the 16-line window, and a
  diode-matrix picture selected along the line needs H bits (each column 2
  pixels wide, 32 pixels per picture). Alternative: V bits (the picture
  would then be vertical stripes per line, against TP132-134 bars "over
  wheels of C Car"). The wire order is certain (16 → D, 8 → C, 4 → B,
  2 → A).
- **U3. H2.6 runs off the cut right edge** on y≈1842-1853 with no label
  left. Evidence for the far end: sheet 2's input C CAR (E3.10, a NOR
  input whose output TP28 "darkens R cars, C ca[r]"), which no traced sheet
  drives; TP135 "Darkens image of C [car]"; H2.6 is high on the car's
  pixels. Named `[CCAR_OUT]` in the netlist; rename to CCAR if the review
  accepts. Alternative: another sheet's input (sheets 3-7 not traced).
  (review: polarity checked, join agreed; the rename also renames sheet
  2's `NET_CCAR`, so it is left to the step that regenerates the
  references.)
  **Joined**: the netlist names the wire by
  the recovered label CCAR, so sheet 2's input is now `H2_pin6_CCAR` in
  both sheets' code. The label is not drawn on this sheet.
- **U4. K6's four inputs** (pins 9, 13, 10, 12) run off the cut edge with
  no label left, (2660,1645,3300,1745). The NOR with H4 gates the picture,
  so they are probably the C car's horizontal window (the picture alone
  repeats every 32 pixels across the line), but no evidence on this sheet
  names them. Named `[K6_PIN9]`, `[K6_PIN13]`, `[K6_PIN10]`, `[K6_PIN12]`.
- **U5. "J4 or K6".** The designator inside the gate is two blots at 14×
  (2610,1670,2665,1725). Settled as K6 by pin usage: this gate uses pins
  8-13 (section b); `SHEET_02.net` uses J4.1-6 and J4.8-13 (both halves)
  and K6.1-6 only. The troubleshooting texts do not decide it: J4 "No
  C-car - distorted track - score and timer display", K6 "Multiple C-cars
  vertically."
- **U6. L1's pin digits** are blots at 6-8×, (1070,1195,1210,1285). The
  pins are placed by the drawing order of sheet 1's 7493s (top: 10 to
  ground, 5 to +5, 2 and 3 tied; left: 14 above 1; bottom: 12, 9, 8, 11)
  and by the QA → clock-B loop, which only pin 12 → pin 1 makes. The mark
  on the second top pin is a fork (1140,1150), not the "+5" text, read as
  the +5 symbol. Alternatives: QB and QC swapped (K1.5 and K1.9 swap: rows
  A and B exchange their lines).
- **U7. D and ACTIVE.** D (3210,600,3290,625) is one glyph with an open
  chevron; its wire turns down at x≈3295, so the label is complete unless
  the scan hides more letters. NETS lists a D only here and (uncertain) on
  sheet 3. ACTIVE's glyphs are blurred ("ACIIVE"); read ACTIVE as on
  sheet 9.
- **U8. The wire M1.2 → H1.13** (y≈880-890) has a 9 px break at x
  1177-1186, (1160,870,1200,900), with nothing crossing it. Read as one
  wire (otherwise H1.13 would float and the right half would end nowhere).
- **U9. A short stroke inside K6** at y≈1712 joins the strobe riser
  (x≈2632) to the input bar (x≈2660), (2630,1705,2662,1718). Sheet 2's K6
  strobe has no such stroke. Read as part of the strobe drawing (strobe at
  +5, pin 11). Alternative: none that makes sense electrically (the input
  bar is not a wire).
- **U10. The 100 MF polarity mark** (722,940) is faint; polarity does not
  change the logic.
- **U11. M2.5** (control voltage) is not drawn; listed OPEN. The 555's
  timing depends on the STEER pot (sheet 11), the 270 Ω pair and the 0.33
  MF; the stand-in for it must be counted in lines from those values.
