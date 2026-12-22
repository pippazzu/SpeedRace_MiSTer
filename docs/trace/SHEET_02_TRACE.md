# Sheet 2: COURSE GENERATION & SPEED CONTROL / VIDEO SUMMATION

Source: Midway Wheels schematics, sheet 2. Image:
`schematics/wheels/wheels-sch-p02.png`, 3300 × 2550 pixels, 300 dpi.

**Status:** pin-level trace of every drawn symbol and wire, read on 15 November 2026 from full-resolution crops (enlarged 2 to 10
times, with a 25 or 50 pixel grid drawn on the crop, never reduced). It
starts from `docs/index/sheet-02.md` and corrects it in several places
(see "Corrections to the index").

Nothing here comes from MAME, another emulator or another core.

**Netlist:** `docs/trace/SHEET_02.net` is the machine-readable half of this
trace (format: `docs/NET_NAMES.md`).

## Independent review

18 November 2026. Reviewed in an independent second reading, without MAME or any other
emulator or core. Source: `schematics/wheels/wheels-sch-p02.png` only.

**How.** Every region of the drawing in full-resolution crops with a pixel
grid (1.5× to 3× for wiring, 5× to 14× for pin digits and labels); every
riser's end found by row and column scans for dark runs (grey < 140); the
bottom-row labels rotated and enlarged 5×. Junctions measured by ink width
beside the crossing (a dot widens a 5-6 px line over several rows). Crossings
measured again or newly: (1611,797) dot; (1722,797) plain (CRMTN riser
crossing the CASTOP wire); (1446,1178), (1586,1236), (1393,1765),
(1393,1825), (1978,1455), (1978,1483), (1923,1597), (1952,1597),
(1923,1625), (1952,1625), (1923,1793), (1952,1793), (2244,1285),
(2244,1311), (2328/2356/2383, 1285 and 1311), (2289,1733), (2317,1733),
(2289,1793), (2317,1793), (2723,1785) plain; (1140,1630), (1364,1600),
(1390,1178), (1530,1418), (1532,1655), (2175,1538), (2695,1785) dots.
Row scans confirm the CLK wire y≈1341 ends at x≈2247 and the J6 QA wire
starts at x≈2380 (no join), x≈1585 has a gap between y≈1164 and y≈1188
(C3.3 to B4.5 is separate from B4.3), and the left risers end where the
table says (x≈692…1197 on y≈1347, 1152, 1180, 1236, 1262, 1287, 1320,
1376, 1404, 1460, 1488, 1516, 1545, 1600, 1672, 1700).

**Result.** Every pin row, wire run and junction of the pin tables agrees
with the scan; every legible printed pin number agrees with the
74xx pinout of the printed part; all designators agree with
`docs/index/BOARD_LAYOUT.md`. Test point leaders 18-31 end where the
table says (TP23's leader runs on y≈1210 from x≈2690 to the circle at
x≈3180, crossing the video bus and the CASTOP riser without dots). **No
wiring change**; `SHEET_02.net` is unchanged and `net2v.py --check` passes.

U2: agreed. The J5 top digits, at 6× and 12× (1940,1135,2120,1185), are
blots, but their shapes fit 3, 6, 7, 10, 4, 5 (the fifth is a pointed
triangle like 4, the sixth flat-backed like 5); J6's inside letters
(2225,1155,2400,1190) read "C" under the first grounded pin and "B" or "D"
under the second and fourth, which fits C, D grounded and A, B at +5. The
count (load 0x39 at 255 with L5 Q high; 199 + 256 = 455) checks, and fits
TP22 ("199 and 256"). Still settled mostly by function. U1: the rotated
labels agree with every reading given (128(V), 32(V), 16(V) unbarred;
three one-digit barred labels; barred two- and three-digit labels; 32(H),
128(H); 8(V), 2(V) at x≈1923, 1953; V BLNK, H BLNK), and no more digits can
be read than the trace gives. U4-U6, U8-U11 agree; none of those glyphs
could be read better.

Additions (no wiring change):

1. **K7 output pin (new U14).** The only drawn output leaves the
   lower-right corner of K7, the usual /Q position; the printed number
   beside it reads "9" (Q) at 12× (2080,1440,2125,1525); the inside
   letters (2085,1445,2100,1520) are blots. The trace's K7.9 follows the
   printed number and is kept, but it is uncertain: the alternative is
   K7.8 (/Q), which inverts K7's input to K3.2 (hay bales).
2. **H4 pins 12 and 13.** The second and third input digits of H4
   (1630,1385,1660,1440) are not readable at 14×; either order is
   possible. A 4-input NAND does not care; marked uncertain in the table.

All coordinates are pixels of the page image. A box is `(x0,y0,x1,y1)`.
Confidence: **certain** (read without doubt), **clear** (read, with a small
doubt about a glyph that does not change the wiring), **uncertain** (an
open item with a number in "Unresolved").

## How it was read

- The whole drawing in overlapping 2× tiles, then every symbol, pin number,
  label and doubtful crossing at 4× to 10×, with grid lines every 25 or 50
  pixels so that each wire could be followed by its coordinates.
- Horizontal and vertical wires were also followed by scanning rows and
  columns of the image for dark runs (grey level under 140), which gives the
  exact y of each horizontal wire and the extent of each vertical one.
- **Junctions** by ink width, as on sheet 9: across a crossing, the line is
  measured in the rows (or columns) just beside the other line. A drawn dot
  widens a 5-6 px line to 9-21 px over two to four rows; a plain crossing
  does not widen it at all. Every crossing that decides a connection was
  measured; the results are in "Junctions".
- The bottom row of wire-end labels is printed sideways and small; each
  label was rotated and enlarged 7 times. Most remain blurred (U1).

## Corrections to the index

1. **D3 inputs.** The three top-left inputs are COIN (D3.5), /IGNTN (D3.4,
   the index's "/EXTND") and CRASH (D3.3).
2. **CASTOP, not CRSTOP.** The two top labels and the bottom-right label are
   all on C3 pin 2 (/Q) and read CASTOP, the label sheets 9 and 10 read.
   The second top label has no overbar: it is the same wire.
3. **CRMTN / CAMTN.** The top label (1735,728,1830,755) is on B4 pin 6, not
   CAMTN; the bottom label "CAMTN" with the note "C CAR IN MOTION" is on B4
   pin 3 (U8).
4. **"PAPER A", "PAPER B"** are DSPED2 (A4.1) and DSPED1 (A4.2), sheet 10's
   outputs. **"CRSOR"** is CRSBR (J4.6) and **"SA?RA"** is CRSBL (J4.8)
   (U7). **"TH"** is right (E4 pin 4).
5. **"A CAR"** is R CAR (the drafter's R looks like A), into E3.9.
6. **"20?-43V"** is the same label as sheet 7's input ?DG-STY; it is the H2
   latch (U9).
7. **The bottom-row labels** are read in U1 (the index left them
   unreadable).
8. **L5** has both halves on this sheet: pins 1-4, 12, 13 (the course
   window) and pins 5, 6, 8-11 (the course counter's extra bit). The
   index's "J9 pins 2,13,1" are right.
9. **The circled 20 by VIDEO OUT** is not test point 20, whose leader ends
   on J5.15; it is probably the edge connector pin of VIDEO OUT (U11).
10. **The .01 MF capacitor** is on J4 pin 6 (to ground), as the index says;
   the value is printed ".01 MF".

## Chips

All designators agree with the board layout (`docs/index/BOARD_LAYOUT.md`)
and the troubleshooting tables.

| Pos | Type | Sections on this sheet | Symbol box | Designator | Notes |
|---|---|---|---|---|---|
| A4 | 7410 | 1,2,13→12 | (1270,1130,1360,1225) | clear (first glyph blurred) | 3-input NAND symbol |
| B4 | 7400 | 1,2→3; 4,5→6; 12,13→11 | (1470,1140,1870,1220) | certain | three NAND symbols; 1-3 and 4-6 form a latch |
| C3 | 74107 | 1,2,3,4,12,13 | (1470,920,1550,1050) | certain | other half on sheet 1 (CLK divider) |
| D3 | 7427 | 3,4,5→6; 1,2,13→12 | (1270,900,1360,990), (2340,1660,2430,1750) | certain | 3-input NOR |
| E3 | 7425 | 13,12,11,10,9→8 | (2035,1660,2120,1770) | clear (partly under the +5 strobe wire) | U4 |
| E4 | 7404 | 3→4; 11→10; 13→12 | (1790,1260,1860,1320), (2595,1675,2660,1730), (2765,1410,2835,1470) | certain | section 9→8 is on sheet 1 |
| F4 | 7400 | 4,5→6; 9,10→8; 12,13→11 | (2575,1565,2835,1740) | certain | |
| H2 | 7400 | 9,10→8; 12,13→11 | (2200,1545,2420,1620) | certain | an RS latch; section 1-3 is on sheet 9 |
| H3 | 7402 | 8,9→10; 11,12→13 | (1800,1400,1890,1730) | clear (printed like N3) | NOR symbol |
| H4 | 7420 | 9,10,12,13→8 | (1650,1355,1745,1475) | clear (printed like N4) | 4-input NAND |
| J4 | 7425 | 1,2,3,4,5→6; 9,10,11,12,13→8 | (1420,1370,1500,1660) | clear (under the strobe wires) | strobes 3 and 11 at +5 |
| J5 | 74161 | all | (1925,1150,2140,1250) | certain | pin digits blots (U2) |
| J6 | 74161 | all | (2205,1150,2420,1250) | certain | pin digits blots (U2, U3) |
| J9 | 7410 | 1,2,13→12 | (2560,970,2650,1045) | certain | |
| K1 | 7486 | 1,2→3 | (2170,1705,2250,1765) | certain | XOR symbol |
| K3 | 7410 | 1,2,13→12 | (2195,1395,2290,1485) | certain | other sections on sheet 1 |
| K5 | 7420 | 9,10,12,13→8 | (1655,1635,1740,1725) | certain | |
| K6 | 7425 | 1,2,3,4,5→6 | (2415,1390,2500,1510) | clear | strobe 3 at +5 |
| K7 | 7474 | 8-13 | (2040,1400,2115,1545) | certain | printed "(74)"; other half on sheet 1 |
| L5 | 74107 | both halves | (1425,1675,1500,1800), (2545,1120,2615,1250) | certain | |
| L6 | 7400 | 4,5→6; 9,10→8; 12,13→11 | (2575,1405,2660,1465), (1260,1730,1330,1810), (2790,1260,2875,1320) | certain | 9,10→8 drawn vertically; section 1-3 on sheet 9 |

## Pin tables

"→" is the direction of the signal. Wire coordinates are the run of the
wire on the page.

### C car stop: D3, C3 (top left)

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| D3.5 | from the label COIN (1150,725,1200,750) down x≈1135 | (1130,720,1290,990) | wiring certain; label U10 |
| D3.4 | from the overbarred label /IGNTN (1165,755,1230,785) down x≈1162 | same | wiring certain; label U10 |
| D3.3 | from the label CRASH (1195,785,1250,810) down x≈1190 | same | wiring certain; label U10 |
| D3.6 | → right to x≈1415, down to y≈1065, right, up to C3.13 (/CLR) | (1360,940,1520,1070) | certain; TP16 |
| C3.1 (J) | ← wire y≈898 from x≈721, which comes up from the label LO SHFT (bottom left, (728,2012,800,2030)) | (700,890,1460,960) | certain |
| C3.12 (clock) | ← x≈1138 from the bottom row (label /128(V), U1) up to y≈1012, right to x≈1388, up to y≈984, right | (1130,975,1470,1880) | certain |
| C3.4 (K) | ground symbol | (1440,1000,1480,1040) | certain |
| C3.13 (/CLR) | ← D3.6 | | certain |
| C3.3 (Q, upper right) | → x≈1585 down to B4.5 (y≈1162) | (1540,940,1600,1170) | certain |
| C3.2 (/Q, lower right) | → right to x≈1611, up the riser to both top CASTOP labels (1612,735,1690,782); a dot at (1611,797) sends the wire right on y≈789-797 to x≈3060 and down to the bottom-right label CASTOP (3065,1875,3130,1900) | (1540,725,3140,1905) | certain; TP17 |

The upper right pin prints "3" and the lower right "2"; TP17 (HI in game
over, LO in the game, HI in a crash) is on the lower one, which fits /Q
(cleared by D3.6 when the game is over).

### C car in motion and speed: A4, B4, E4b

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| A4.1 | ← y≈1152 from x≈748, from the label DSPED2 (745,1980,835,2010) | (740,1145,1290,2010) | wiring certain; label clear |
| A4.2 | ← y≈1180 from x≈776, from the label DSPED1 (770,1950,860,1980) | same | wiring certain; label clear |
| A4.13 | ← jog to the dot (1250,1236) on y≈1236 from x≈833, from the label /VRST (bottom row x≈835) | (825,1200,1300,1925) | wiring certain; label U1 |
| A4.12 | → dot (1390,1178): right to B4.2; up x≈1392 to y≈1090, right on y≈1090: dot (1753,1092) down to B4.13; on to x≈1972 and down to J5's first top pin (J5.3) | (1340,1080,1990,1200) | certain; TP18 |
| B4.2 | ← A4.12 | | certain |
| B4.1 | ← x≈1446 from y≈1121, which comes from the dot (1724,1120) on B4.6's riser. B4.2's wire crosses x≈1446 without a dot | (1430,1110,1740,1210) | certain |
| B4.3 | → dot (1585,1190): right to B4.4; down to y≈1262, left to x≈860, down to the bottom-left label CAMTN (865,1985,920,2000) | (850,1180,1600,2005) | certain |
| B4.5 | ← C3.3 | | certain |
| B4.4 | ← B4.3 | | certain |
| B4.6 | → right to x≈1724, dot (1724,1120) to B4.1; up the riser x≈1722 (crossing y≈1090 without a dot) to the top label CRMTN (1735,728,1830,755) | (1690,725,1840,1180) | wiring certain; label U8 |
| B4.13 | ← A4.12 (dot (1753,1092)) | | certain |
| B4.12 | ← /VRST: x≈1752 jog to y≈1232 | (1740,1180,1790,1240) | certain |
| B4.11 | → x≈1893 down to E4.3 | (1870,1160,1900,1295) | certain |
| E4.4 | → left on y≈1287 to x≈888, down to the label TH (915,1955,950,1972) | (880,1280,1860,1975) | certain; TP19 |

### Course counter: J5, J6, J9, L5 pins 5-11

Every pin digit of J5 and J6 is a blot (U2); the connections are certain.

| Pin (as placed) | Connection | Box | Confidence |
|---|---|---|---|
| J5 top 1st (3, A) | ← A4.12 (y≈1090) | (1955,1085,1975,1160) | wire certain; pin U2 |
| J5 top 2nd (6, D), 3rd (7, ENP, printed "EP"), 4th (10, ENT, "ET") | joined on y≈1090 to the riser marked +5 at (2015,1050) | (1980,1050,2060,1160) | wire certain; 3rd and 4th inside labels clear; 2nd U2 |
| J5 top 5th (4, B), 6th (5, C) | joined on y≈1090 to the ground symbol at (2130,1100) | (2070,1085,2140,1160) | wire certain; pins U2 |
| J5 bottom left (2, clock, printed "CK") | ← down to y≈1342: the CLK wire, which comes from the label CLK (bottom row x≈918) up x≈915, right on y≈1320 to x≈1752, down to y≈1342 and right | (910,1240,2250,1925) | certain |
| J5 bottom middle (9, /LOAD) | ← y≈1311 (J9.12) | (2040,1245,2700,1315) | certain |
| J5 bottom right (1, /CLR, "CLR") | ← y≈1285, which runs to x≈2453 and up to the +5 bar of J6 | (2090,1245,2460,1290) | certain |
| J5.15 (RCO, "CO") | → right on y≈1186 to the dot (2172,1186): J6.7 (ENP, "ENP"); up x≈2172 to y≈988 and right to J9.2 | (2140,980,2580,1195) | certain; TP20 |
| J6 top 1st, 2nd (5 C, 6 D) | joined to the ground symbol (2210,1105) | (2210,1085,2280,1160) | wire certain; pins U2 |
| J6 top 3rd, 4th (3 A, 4 B), 5th (10 ENT, "ET") | joined on y≈1087 to the riser marked +5 at (2382,1040); the bar continues right to x≈2453 | (2320,1040,2460,1160) | wire certain; pins U2 |
| J6 bottom 1st (2, clock) | ← CLK (y≈1340); the CLK wire ends here | (2240,1245,2250,1345) | certain |
| J6 bottom 2nd (1, /CLR) | ← +5 (y≈1285) | | certain |
| J6 bottom 3rd (9, /LOAD) | ← y≈1311 | | certain |
| J6 bottom 4th, 5th, 6th (outputs) | x≈2327 → K6.5; x≈2352 → K6.4; x≈2382 → dot (2385,1340) → right on y≈1340 to x≈2733, up to L6.13; and down to K6.2 | (2320,1245,2740,1500) | wires certain; pins U3 |
| J6.15 (RCO) | → right on y≈1184 to the dot (2494,1184): L5.9; up x≈2494 to y≈1012, right to J9.13 | (2420,1005,2580,1190) | certain; TP21 |
| J9.2 | ← J5.15 | (2540,975,2600,1000) | certain |
| J9.13 | ← J6.15 | | certain |
| J9.1 | ← x≈2536 down to y≈1085, right to x≈2648, down to L5.5 | (2530,1035,2655,1160) | certain |
| J9.12 | → x≈2690 down to y≈1310, left on y≈1310 to J5.9 and J6.9 | (2650,1005,2700,1315) | certain; TP23 (its leader ends on x≈2692) |
| L5.8 (J), L5.11 (K), L5.10 (/CLR) | ← x≈2453, the +5 bar's riser (dots at y≈1156, 1213, 1281) | (2440,1080,2590,1285) | certain |
| L5.9 (clock) | ← J6.15 | | certain |
| L5.5 (Q, upper right, printed "5") | → J9.1 | | certain; TP22 |
| L5.6 (/Q) | no wire | (2600,1195,2640,1220) | certain |

J5's four outputs and J6's fourth output are not drawn.

### Course window: L6 pins 8-10, L5 pins 1-4, 12, 13

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| L6.9 | ← y≈1672 from x≈1169, label 32(H) (U1) | (1160,1660,1320,1925) | wire certain; label U1 |
| L6.10 | ← y≈1700 from x≈1196, label 128(H) (U1) | (1190,1690,1300,1925) | wire certain; label U1 |
| L6.8 | → down to y≈1825, right to L5.13 | (1290,1800,1460,1830) | certain |
| L5.1 (J) | ← +5 (1395,1680) | (1390,1675,1430,1710) | certain |
| L5.12 (clock) | ← x≈1393 from the bottom row, label HRST (U1) | (1385,1725,1440,1925) | wire certain; label U1 |
| L5.4 (K) | ground symbol (1365,1762) | | certain |
| L5.13 (/CLR) | ← L6.8 | | certain |
| L5.3 (Q, upper right) | no wire | (1480,1700,1500,1720) | certain |
| L5.2 (/Q, lower right, printed "2") | → right on y≈1767 to x≈1729, down to y≈1823, right on y≈1823 to x≈2556: up x≈2553 to y≈1393 and on to L6.4 (y≈1423) and, by y≈1393, x≈2763, to L6.12; dot (2553,1620) to F4.10 | (1490,1390,2770,1830) | certain |

### Course boundaries: J4, H4, K5, H2

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| J4.2 | ← y≈1376 from x≈943, label 128(V) (U1) | (940,1370,1430,1925) | wire certain; label U1 |
| J4.1 | ← y≈1404 from x≈971, label 32(V); dot (1392,1402) down x≈1392 to J4.13 (y≈1572) | (965,1395,1430,1925) | wire certain; label U1 |
| J4.4 | ← y≈1432 from x≈1364, which runs down to the dot (1364,1600) on y≈1600 from x≈1113, label /64(V); the same wire goes on to J4.10 | (1105,1425,1430,1925) | wire certain; label U1 |
| J4.5 | ← y≈1460 from x≈1001, label 16(V); x≈1336 from y≈1457 down to y≈1657 and J4.12 | (995,1450,1430,1925) | wire certain; label U1 |
| J4.3 (strobe) | ← +5 (1460,1355) | (1450,1345,1475,1395) | certain |
| J4.6 | → dot (1530,1418): the .01 MF to ground below (1520,1440,1560,1480); up x≈1530 with a dot (1530,1376) to H4.9; to y≈1347, left on y≈1347 to x≈692 and down to the bottom-left output label CRSBR (610,1910,690,1935) | (600,1340,1560,1935) | wiring certain; label U7 |
| J4.13 | ← 32(V) (x≈1392) | | certain |
| J4.10 | ← /64(V) (y≈1600) | | certain |
| J4.9 | ← y≈1629 from the dot (1140,1630) on C3's clock wire x≈1138: /128(V) | (1130,1620,1430,1640) | certain |
| J4.12 | ← 16(V) (x≈1336, y≈1656) | | certain |
| J4.11 (strobe) | ← +5 (1460,1560) | | certain |
| J4.8 | → x≈1532 down: dot (1532,1655) to K5.13; down to y≈1895 and left to the output label CRSBL (1465,1880,1530,1900) | (1460,1600,1660,1905) | wiring certain; label U7; TP26 |
| H4.9 | ← J4.6 | | certain |
| H4.12 | ← x≈1557 from y≈1395 down to y≈1487, left on y≈1488 to x≈1029, label /2(V) | (1025,1390,1660,1925) | wire certain; label U1 (review: pin digit 12 or 13 not readable, (1630,1385,1660,1440)) |
| H4.13 | ← x≈1588, y≈1516 from x≈1057, label /4(V) | (1050,1420,1660,1925) | wire certain; label U1 |
| H4.10 | ← x≈1615, y≈1545 from x≈1085, label /8(V) | (1080,1450,1660,1925) | wire certain; label U1 |
| H4.8 | → dot (1755,1413): right to H3.12; down x≈1756 to y≈1598, right on y≈1597 to H2.13 | (1730,1400,2230,1600) | certain; TP25 |
| K5.13 | ← J4.8 | | certain |
| K5.12 | ← x≈1560 from the bottom row, label 8(V) (U1) | (1555,1680,1665,1925) | wire certain; label U1 |
| K5.9 | ← x≈1588, label 4(V) (U1) | | wire certain; label U1 |
| K5.10 | ← x≈1617, label 2(V) (U1) | | wire certain; label U1 |
| K5.8 | → dot (1756,1695) to H3.8; up x≈1756 to y≈1625, right on y≈1625 to x≈2315, up to H2.9 (y≈1600) | (1730,1600,2320,1700) | certain; TP27 |
| H2.13 | ← H4.8 | | certain |
| H2.12 | ← x≈2175 from the dot (2175,1538) on the ?DG-STY wire | (2170,1530,2210,1560) | certain |
| H2.11 | → H2.10 | (2280,1565,2350,1585) | certain |
| H2.9 | ← K5.8 | | certain |
| H2.8 | → right on y≈1590: dot (2457,1590) up to the dot (2457,1537) on the ?DG-STY wire; on to F4.9. The ?DG-STY wire runs from x≈2175 (y≈1538) to x≈3115 (y≈1530; it slopes by 8 px) and down x≈3115 to the output label ?DG-STY (3125,1855,3215,1872) | (2170,1525,3220,1880) | wiring certain; label U9 |

### Hay bales: K7, K3, K6, L6 pins 4-6, E4 pins 12-13

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| K7.12 (D) | ← y≈1455 from x≈1923, label 8(V) (bottom row, U1); dot (2006,1455) up x≈2006 to y≈1370, right to x≈2175 and down to K3.13 | (1915,1365,2210,1925) | wire certain; label U1 |
| K7.11 (clock) | ← y≈1483 from x≈1952, label 2(V) | (1945,1475,2050,1925) | certain; label clear |
| K7.10 (/PR) | ← +5 (2077,1397) | (2060,1380,2090,1410) | certain |
| K7.13 (/CLR) | ← x≈1978 from y≈1400 (joined to the +5 at (2077,1400)) down to y≈1567, right to K7.13 | (1970,1395,2085,1575) | certain |
| K7.9 (Q) | → right to x≈2148, up to K3.2 (y≈1437) | (2110,1430,2210,1510) | wire certain (review: pin uncertain, U14) |
| K7.8 (/Q) | no wire | | certain (review: see U14) |
| K3.13 | ← 8(V) (x≈2175 from y≈1370) | | certain |
| K3.2 | ← K7.9 | | certain |
| K3.1 | ← ?DG-STY (x≈2175 from the dot (2175,1538)) | | certain |
| K3.12 | → right on y≈1437 to K6.1 (crossing x≈2328 without a dot) | (2290,1430,2420,1445) | certain |
| K6.2 | ← J6 QA (x≈2385) | | certain |
| K6.1 | ← K3.12 | | certain |
| K6.4 | ← J6 x≈2355 | | certain |
| K6.5 | ← J6 x≈2328 (down to y≈1495, right) | | certain |
| K6.3 (strobe) | ← +5 (2457,1505) | (2450,1480,2465,1510) | certain |
| K6.6 | → L6.5; riser x≈2507 to y≈1359, where the leader of TP24 ends | (2500,1355,2600,1455) | certain; TP24 |
| L6.4 | ← L5.2 (x≈2553) | | certain |
| L6.5 | ← K6.6 | | certain |
| L6.6 | → right on y≈1453 to E4.13 | (2660,1445,2770,1460) | certain; TP30 (its bent leader starts at (2710,1453)) |
| E4.12 | → the 2.7K (2890,1420,2960,1440) | | certain |

### Car and course video: L6 pins 11-13, H3, E3, K1, D3 pins 1, 2, 12, 13

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| L6.13 | ← J6 QA (y≈1340, x≈2733) | | certain |
| L6.12 | ← L5.2 (x≈2763, y≈1393) | | certain |
| L6.11 | → right to x≈2903, down to y≈1363, left on y≈1366 to x≈2528, down to y≈1790, left on y≈1793 (crossing x≈2317, 2289 without dots) to x≈1785, up to H3.9 (dot (1785,1723)) and H3.11 | (1780,1285,2910,1800) | certain; TP29 |
| H3.12 | ← H4.8 | | certain |
| H3.11 | ← L6.11 | | certain |
| H3.13 | → x≈1897 down to y≈1652, right to x≈2008, down to E3's top pin | (1890,1420,2045,1685) | certain |
| H3.8 | ← K5.8 | | certain |
| H3.9 | ← L6.11 | | certain |
| H3.10 | → right on y≈1708 to E3's second pin (12) | (1880,1700,2045,1715) | certain |
| E3 top pin (13) | ← H3.13 | (2030,1665,2050,1690) | wire certain; pin U4 |
| E3.12 | ← H3.10 | | certain |
| E3.9 | ← x≈1979 from y≈1735 down to y≈1990, right to the label R CAR (1990,1975,2065,1995) | (1975,1725,2070,1995) | wire certain; label clear |
| E3 bottom pin (10) | ← x≈2008 down to y≈1957, right to the label C CAR (2015,1945,2080,1965) | (2000,1750,2085,1965) | wire certain; pin U4 |
| E3.11 (strobe) | ← +5 (2075,1660) | | certain |
| E3.8 | → right to K1.1; the leader of TP28 starts at (2133,1720) and runs straight down to the circle 28 | (2115,1715,2190,1725) | certain; TP28 |
| K1.1 | ← E3.8 | | certain |
| K1.2 | ← x≈2150 from y≈1745 down to y≈1900, right to an input chevron whose label is one blot (2170,1885,2195,1905) | (2145,1740,2205,1910) | wire certain; label U6 |
| K1.3 | → right on y≈1733 to D3.1 (crossing x≈2289 and x≈2317 without dots) | (2250,1725,2345,1740) | certain |
| D3.2 | ← x≈2289 from y≈1677 down to the bottom row, label V BLNK (U1) | (2280,1670,2350,1925) | wire certain; label U1 |
| D3.13 | ← x≈2317 from y≈1704, label H BLNK (U1) | | wire certain; label U1 |
| D3.1 | ← K1.3 | | certain |
| D3.12 | → right on y≈1700 (crossing x≈2528 and x≈2556 without dots) to E4.11 | (2430,1695,2610,1705) | certain |

### Video summation: F4, E4 pins 10-11, the resistors

| Pin / part | Connection | Box | Confidence |
|---|---|---|---|
| F4.9 | ← H2.8 (y≈1592; crossing x≈2528 and x≈2556 without dots) | | certain |
| F4.10 | ← L5.2 (dot (2553,1620)) | | certain |
| F4.8 | → F4.12; the bent leader of TP31 ends at (2720,1603) | (2660,1595,2760,1610) | certain; TP31 |
| F4.13 | ← x≈2695 from y≈1632 down to the bottom row, label overbarred and blacked out (2683,1835,2700,1900): /COMPSYNC (U5); dot (2695,1785) to the 270 ohm | (2680,1625,2760,1905) | wire certain; label U5 |
| F4.11 | → the 2.2K (2870,1600,2950,1620) | | certain |
| E4.11 | ← D3.12 | | certain |
| E4.10 | → F4.5 | | certain |
| F4.4 | ← x≈2723 from y≈1730 down to y≈1900, right to the input label /SCRVID (2740,1880,2830,1905), overbar clear | (2715,1725,2830,1905) | certain |
| F4.6 | → the 820 ohm (2870,1700,2950,1720) | | certain |
| 2.7K, 2.2K, 820 ohm, 270 ohm | right ends on the bus x≈2960: dots at y≈1432, y≈1710; a corner at y≈1785 (270 ohm); at y≈1610 the 2.2K's wire ends on the bus with a small curl (2955,1600,2975,1620), read as a joint (ink measured: widened) | (2860,1410,2980,1800) | clear (values printed 2.7K, 2.2K, 820Ω, 270Ω) |
| 4.7 MF | in series in the bus at (2920,1125,2990,1160), polarised: "-" on the top (VIDEO OUT) side, "+" on the resistor side | (2880,1110,3000,1170) | clear |
| VIDEO OUT | the bus continues up x≈2955 to the label VIDEO OUT (2945,690,3060,715) and the circled 20 (3070,690,3110,725) | (2940,680,3115,1130) | certain; circled 20 U11 |

## Off-sheet signals

Direction from the drawn ends: open chevron = input, filled arrow = output,
plain wire end in the bottom row = input from another sheet.

| Label (as read) | Dir | Box | On | Driver | Confidence |
|---|---|---|---|---|---|
| COIN | in | (1150,725,1200,750) | D3.5 | sheet 9 A3.3 | U10 |
| /IGNTN | in | (1165,755,1230,785) | D3.4 | sheet 9 E10.6 | U10 |
| CRASH | in | (1195,785,1250,810) | D3.3 | not traced (sheet 6?) | U10 |
| CASTOP (×3) | out | (1612,735,1690,755), (1612,760,1690,782), (3065,1875,3130,1900) | C3.2 | here | clear |
| CRMTN | out | (1735,728,1830,755) | B4.6 | here | U8 |
| VIDEO OUT | out | (2945,690,3060,715) | C_VID | here (analog) | certain |
| CRSBR | out | (610,1910,690,1935) | J4.6 | here | U7 |
| DSPED1 | in | (770,1950,860,1980) | A4.2 | sheet 10 A2.3 | clear |
| DSPED2 | in | (745,1980,835,2010) | A4.1 | sheet 10 F1.4 | clear |
| LO SHFT | in | (728,2012,800,2030) | C3.1 | sheet 10 (edge pin 16) | certain |
| TH | out | (915,1955,950,1972) | E4.4 | here | clear |
| CAMTN | out | (865,1985,920,2000) | B4.3 | here | clear |
| /VRST, CLK, 128(V), 32(V), 16(V), /2(V), /4(V), /8(V), /64(V), /128(V), 32(H), 128(H), HRST, 8(V), 4(V), 2(V), 8(V), 2(V), V BLNK, H BLNK | in | bottom row, see U1 | see U1 | sheet 1 | U1 |
| CRSBL | out | (1465,1880,1530,1900) | J4.8 | here | U7 |
| R CAR | in | (1990,1975,2065,1995) | E3.9 | not traced (sheets 4, 5?) | clear |
| C CAR | in | (2015,1945,2080,1965) | E3.10 | not traced (sheet 8?) | clear |
| (one blot) | in | (2170,1885,2195,1905) | K1.2 | unknown | U6 |
| /COMPSYNC | in | (2683,1835,2700,1900) | F4.13, 270 ohm | sheet 1 E4.8 | U5 |
| /SCRVID | in | (2740,1880,2830,1905) | F4.4 | not traced (sheet 7) | certain |
| ?DG-STY | out | (3125,1855,3215,1872) | H2.8 | here | U9 |

## Test points

Probe notes as printed at the top of the sheet (full text in the index).
Every leader was followed to its end.

| TP | Logic probe | Video probe | On | Fits the trace? |
|---|---|---|---|---|
| 16 | LO in game over, HI in the game, pulses LO in a crash | | D3.6 | yes: NOR of COIN, /IGNTN, CRASH |
| 17 | HI in game over, LO in the game, rises HI in a crash | | C3.2 (CASTOP) | yes: /Q, cleared by D3.6 |
| 18 | HI and pulsing | dark horizontal bar, wider as the car accelerates | A4.12 | yes: low while DSPED1, DSPED2 and /VRST are high |
| 19 | HI and pulsing | similar to TP18 | E4.4 (TH) | yes |
| 20 | LO and pulsing | narrow light vertical lines moving with the course | J5.15 | yes: one pixel in 16 |
| 21 | LO and pulsing | two vertical columns about 1/2 inch wide moving with the course | J6.15 | yes: 16 pixels, twice in each 455-pixel cycle |
| 22 | HI, LO and pulsing | wide light and dark vertical columns moving with the course | L5.5 | yes: 199 and 256 pixels |
| 23 | HI and pulsing | thin dark line moving with the course | J9.12 (/LOAD) | yes: one pixel per cycle |
| 24 | LO and pulsing | intensifies hay bales | K6.6 | yes |
| 25 | HI and pulsing | dark line defining the upper boundary of the course | H4.8 | yes |
| 26 | LO and pulsing | light horizontal bar 1/2 inch wide above the lower boundary | J4.8 | yes: 16 lines |
| 27 | HI and pulsing | dark line defining the lower boundary | K5.8 | yes |
| 28 | HI and pulsing | darkens R cars, C ca[r ...] (cut at the page edge) | E3.8 | yes: NOR with R CAR and C CAR |
| 29 | HI, LO and pulsing | light and dark vertic[al ... approxi]mately 1/2 inch wide inside course | L6.11 | yes, with J6 QA (U3) |
| 30 | HI and pulsing | inverts hay bales | L6.6 | yes |
| 31 | HI, LO and pulsing | dark rectangles over [...] (cut) | F4.8 | yes |

## Junctions

Ink width of the crossing line in the rows beside the other line (pixels,
grey < 140). Dots: 9 to 21 px over two or more rows. Plain: 4 to 6 px.

| Point | Widths beside | Read |
|---|---|---|
| (1140,1405), (1140,1460), (1140,1545) | 5-6 | plain (C3's clock wire crossing 32(V), 16(V), /8(V)) |
| (1140,1630) | 9, 14, 10, 9 | dot: C3's clock wire to J4.9 |
| (1364,1600) | 10, 21, 8 | dot |
| (1392,1402), (1392,1572) | 9, 18, 9 / corner | dot / corner |
| (1390,1178) | 9, 15, 20 | dot |
| (1446,1178) | 5-6 | plain |
| (1586,1236) | 5-6 | plain |
| (1724,1092) | 5-7 | plain (B4.6 riser crossing A4.12's wire) |
| (1724,1120) | 8, 15, 8 | dot |
| (1530,1418) | 8, 13, 11 | dot |
| (1532,1655) | 8, 14, 8 | dot |
| (1755,1413), (1756,1695) | 9, 21, 9 / 12, 14 | dots |
| (1785,1723) | 9, 15, 9 | dot |
| (2005,1455) | 8, 19, 8 | dot |
| (2172,1186), (2494,1184) | 9, 17 / 9, 21 | dots |
| (2175,1538), (2457,1537), (2457,1590) | 10, 14 / 11, 21 / 9, 21, 10 | dots |
| (2385,1340) | 10, 16, 8 | dot; the y≈1340 wire starts here (CLK ends at x≈2245) |
| (2328,1437) | 4-7 | plain |
| (2528,1453), (2556,1453), (2528,1592), (2556,1592), (2528,1700), (2556,1700) | 4-7 | plain |
| (2553,1620) | 9, 13, 8 | dot |
| (2960,1432), (2960,1710) | 8, 10, 16 / 9, 17 | dots |
| (2960,1610) | 12, 12, 9, 9, 10, 17 | widened: joint (the curl) |
| (2695,1785) | 10, 14 | dot |

## Unresolved

- **U1. The bottom-row labels.** About twenty sideways labels,
  (800,1845,2330,1935), most blurred even at 7×. Read from the shape
  (number of digits, overbar, slant) and from the signals sheet 1 makes
  (only /8(H), /64(H), /256(H), /2(V), /4(V), /8(V), /64(V), /128(V),
  /256(V) exist inverted). Wire x, reading, glyphs:
  x≈835 **/VRST** (overbar, five letters); x≈918 **CLK** (clear);
  x≈946 **128(V)**; x≈974 **32(V)**; x≈1001 **16(V)** (no overbar; the
  H/V letter is a blot in each); x≈1029 **/2(V)**, x≈1058 **/4(V)**,
  x≈1085 **/8(V)** (overbar, one digit each; which digit is where is not
  readable); x≈1114 **/64(V)** (overbar, two digits); x≈1142 **/128(V)**
  (overbar, three characters); x≈1169 **32(H)**, x≈1197 **128(H)** (no
  overbar); x≈1393 **HRST** (no overbar seen); x≈1561, 1589, 1617
  **8(V), 4(V), 2(V)** (one digit each, order not readable); x≈1923
  **8(V)** (one digit, "8?"); x≈1953 **2(V)** (clear); x≈2289, 2317
  **V BLNK, H BLNK** (order not readable). The V/H choices follow the
  probe notes: the boundary decodes make horizontal lines (TP25, TP27) and
  the window's columns are vertical (TP29). With these readings the
  boundaries fall on lines 64 and 206, with 16-line bars below the upper
  and above the lower one (TP26: "1/2 inch"), C3 is clocked once a frame,
  and the course window opens at H count 160. Alternatives: any other bit
  of the same polarity; a wrong order inside a NAND or NOR group changes no
  behaviour. Crop boxes per label: (x-30,1845,x+6,1940).
- **U2. J5 and J6 pin digits.** Every digit is a blot at 6×, boxes
  (1940,1140,2135,1180), (2225,1140,2420,1180), (2225,1215,2440,1290). The
  ties are certain: J5's first top pin to the speed wire, the next three to
  +5 (the third and fourth are ENP and ENT by their inside labels "EP",
  "ET"), the last two to ground; J6's first two top pins to ground, the
  next three to +5 (the fifth is ENT, "ET"). Placed as J5: A = speed,
  D = 1, B = C = 0; J6: A = B = 1, C = D = 0. Load value 0x39 (0x38 when
  the speed wire is low). With J9 and L5 this gives a cycle of 512 - 57 =
  **455 pixels, exactly one line** (sheet 1), so the course stands still
  when the speed wire stays high and moves one pixel for each line on which
  it is low. Other placements: J6 = 0xC (A = B = 0 on the grounded pins
  read as 3 and 4) would hold QC and QD high, so K6 could never fire and the
  hay bales would never show (against TP24 and TP30); any other J5 order
  gives a cycle that is not 455 and a course that drifts at speed zero.
  This is settled by function, not by the glyphs.
- **U3. J6's outputs.** The three bottom-right pins go to K6.5 (x≈2327),
  K6.4 (x≈2352) and K6.2 + L6.13 (x≈2382). The x≈2382 wire is taken as QA
  (pin 14): L6.11 (TP29) then makes columns 16 pixels wide, the "1/2 inch"
  of TP21 (J6.15, certainly 16 pixels). The other two are QB (13) and QC
  (12) by drawing order; swapping them changes no behaviour (both go only to
  K6). QD (11) is not drawn.
- **U4. E3's input pins.** The top and bottom pin numbers both look like
  13, (2030,1660,2055,1770); one must be 10. Placed: top 13 (H3.13), bottom
  10 (C CAR). No behaviour depends on it.
- **U5. The barred label on F4.13 and the 270 ohm**, (2683,1835,2700,1900):
  a solid black strip under an overbar, about 57 px long. Read as
  /COMPSYNC: sheet 1 makes /COMP SYNC (E4.8), and the 270 ohm is the
  strongest resistor of the mix, as a sync input would be. Alternatives:
  /H SYNC, /V BLNK or another short barred label; the strip looks shorter
  than "/COMP SYNC" is elsewhere.
- **U6. The label at K1.2**, (2170,1885,2195,1905): one round blot, no
  letters. The index read "9". The wire is an input (open chevron). Named
  `[K1_PIN2]` in the netlist; the module has an input `NET_K1_PIN2`.
- **U7. CRSBR and CRSBL.** The glyphs read "CRS?R" (J4.6) and "CRS?A"
  (J4.8). Sheet 3's inputs CRSBL and CRSBR carry the probe notes "Same as
  TP26" (TP32, on CRSBL) and "Same as TP 26 except at top boundary" (TP33,
  on CRSBR). TP26 is J4.8, the bar above the lower boundary; J4.6 is the
  same bar below the upper boundary. So J4.6 = CRSBR, J4.8 = CRSBL. To be
  checked on the sheet 3 trace.
- **U8. CRMTN.** The top label on B4.6, (1735,728,1830,755), has five
  heavy glyphs, C R/A M T N, and no visible overbar. B4.3 and
  B4.6 are the two outputs of one latch, so the top wire is the complement
  of CAMTN. Named CRMTN. Which sheet reads it is not known.
- **U9. ?DG-STY.** (3125,1855,3215,1872). The shapes are the same as
  sheet 7's input label at (2420,2090,2530,2125) on `wheels-sch-p07.png`
  (compared side by side at 8×): four glyphs, a dash, three glyphs; first
  glyph unreadable, last Y or V. The netlist writes `?DG-STY`, which the
  generator turns into `DGSTY`; sheet 7 must write the same.
- **U10. COIN, /IGNTN, CRASH** (1150,725,1250,810): the letters are blurred.
  /IGNTN by the overbar and five glyphs ending NTN, and because sheet 9
  drives /IGNTN; COIN by four glyphs; CRASH by five. TP16 ("pulses LO
  during crash") fits CRASH. The index's alternatives /EXTND, /RANTN are
  not labels anywhere else.
- **U11. The circled 20 by VIDEO OUT**, (3070,690,3110,725). Test point 20
  is J5.15 (leader followed). This mark is probably the edge connector pin
  of VIDEO OUT; sheet 11 (the edge connector) should say.
- **U12. The .01 MF on J4.6.** A capacitor on a TTL output slows its edges;
  what it is for (a glitch filter on CRSBR?) is not known. Not modelled in
  the logic.
- **U13. The video mix.** The four resistors meet on one bus that drives
  VIDEO OUT through the 4.7 MF. The monitor's input impedance and any load
  are not on the sheet, so the voltage levels are not established; only
  the ratios of the conductances are.
- **U14. K7's output pin** (added by the review, 18 November 2026).
  The wire to K3.2 leaves the lower-right corner of K7, where /Q is usually
  drawn, but the digit beside it reads "9" (Q), (2080,1440,2125,1525); the
  inside letters are blots. Placed K7.9 (Q) by the printed digit.
  Alternative: K7.8 (/Q), which inverts the hay-bale input to K3.2.
- **U15. The hay-bale gate is placed at K9** (added 19 November 2026, with
  the sheet 8 trace). It is printed "K3 7410"
  (2195,1395,2290,1485), but the second glyph is a closed oval that can be
  3, 8 or 9 (sheet 8's review, at 16×). Sheet 1 uses K3's sections b and
  c, and sheet 8 prints "K3 7410" plainly on section a (sheet 8 trace U1).
  By the per-sheet indexes, K9 section a is the only 7410 section free on
  the board, and K9's troubleshooting line, "Missing boundary lines",
  fits the hay bales. So the netlist and the code put this gate at K9a
  (pins 1, 2, 13 → 12, as drawn). Provisional; the logic is unchanged.
  The pin tables above keep the printed K3.
