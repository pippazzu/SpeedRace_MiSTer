# Sheet 10 — CONTROLLED CAR SPEED GEN. & CONTROL

Source: Midway Wheels schematics, sheet 10. Image:
`schematics/wheels/wheels-sch-p10.png`, 3300 × 2550 pixels, 300 dpi.

**Status:** pin-level trace of every drawn symbol, wire and component
value, read on 13 November 2026 from full-resolution
crops (enlarged 1.6 to 10 times, never reduced, most with a 50 px
coordinate grid drawn on them). It starts from `docs/index/sheet-10.md`
and corrects it in several places (see "Corrections to the index").

Nothing here comes from MAME, another emulator or another core.

**Netlist:** `docs/trace/SHEET_10.net` is the machine-readable half of
this trace (format: `docs/NET_NAMES.md`). Only wires that touch a chip pin
are `net` lines; the purely analog nodes are listed under "Analog nodes".

**Correction, 19 November 2026 (review of sheet 6):** F2's switch
is moved from a (1, 2, 13) to c (8, 9, 6), probable: sheet 6 draws F2 a
and F2 b legibly, and the blotted pin numbers here are one glyph each. The
wiring is unchanged. See U14.

## Independent review

15 November 2026. An independent second reading, without MAME or any other core.

**Method.** New crops of `wheels-sch-p10.png` were made at full
resolution, enlarged 2 to 12 times (never reduced), with a 10 or 50 px
page grid drawn on each: first the whole drawing in seven overlapping
tiles at 2 times, then every symbol, value, label and doubtful spot at 4
to 12 times. Every wire of every table was followed end to end and every
printed pin number checked against the LM3900, CD4016 and 555 pinouts. For
junctions the ink was measured with a script: at each crossing it finds the
horizontal line and counts the dark pixels (grey level under 140) across
the vertical line in the six rows above and below it. The calibration
agrees with the trace's: drawn dots give 9 to 12 px in the first row and
7 to 10 px in the second on both sides (for example (1498,873) 10/9 and
10/8, (2045,1280) 12/11 and 8/8, (2468,1557) 11/11 and 10/8); plain
crossings give at most 7 px in the first row and 5 to 7 px after it. More
than 90 points were measured: the dots, every crossing named in the
trace and every one it does not name (list below). The long risers were also
scanned for breaks, the doubtful value glyphs dumped pixel by pixel, and the
board layout `wheels-ops-p06.png` checked for the designators.

**Result.** The wiring in the tables is right. No wrong pin, no wrong
junction, no wrong net and no missing part was found. The designators C2,
E2,
F2 and C1, E1, F1 are confirmed. The corrections are things the trace
leaves out (a frame, a note, two pen skips, one diode direction), one
box, and new alternatives for two uncertain values. None changes a net.

**Corrections.**

1. **A dashed frame is drawn round the whole circuit and the trace does
   not mention it.** Corners about (831,678), (3138,667), (3149,2071),
   (833,2086); crops (780,640,900,720), (3080,640,3200,720),
   (760,2020,900,2120), (3080,2020,3220,2120). The left side is the
   dashed line at x≈831–835 between the ACCELERATOR riser and the C2/E2
   switches, the right side x≈3138–3149 between the CASTOP and RPM
   risers, the bottom y≈2071–2086 above the edge pins. Outside it: edge
   pins 15, 16, 17, 7, 18 and 11, all the off-sheet labels at the top,
   the notes and test points 145 and 146; the risers to them cross the
   frame without a junction. It has no caption. No change to the wiring.
2. **Pen skips on two right-hand risers (new U13).** The CASTOP riser
   x≈3060 has two short breaks, y 1508–1513 and 1524–1528, with rounded
   ends (box (3050,1500,3070,1535)); the HI SHFT riser x≈3103 has a
   2 px notch at y 1486–1487 (box (3095,1480,3112,1495)). Read as pen
   skips like U2: otherwise the CASTOP row to C2.5, R_E1_6_CA and
   R_E1_12_CA would be cut off from the label and from F2.6 (F2.13 before U14), and the
   short CASTOP piece y 1514–1523 would join nothing. Crop
   (2950,1440,3160,1580). No change to the wiring.
3. **The note "MAX SPEEDS OF C CAR" is missing from the label table.**
   Box (2065,555,2215,600), above A2 (the netlist already names it). Added
   to the label table.
4. **Notes box.** The probe notes run to x≈2665 (note 147 ends "...reaches
   a predetermined speed." at (2660,330)): box (1030,270,2670,375), not
   (1030,270,2250,375).
5. **U7 gets a third alternative, 120K.** R_E1_6_CA at
   (2010,1385,2060,1412) is three ink blobs: a narrow one 5–7 px wide at
   x 2016–2022, a wide one at x 2025–2041 (two digits run together, "20"),
   and K at x 2044–2052. The first blob has the width and shape of the
   "1" of R_E1_12_LO's "180K" (x 2270–2275) as much as of an 8, so 120K
   cannot be excluded. The board layout prints a value "120K" at
   `wheels-ops-p06.png` (2475,1795,2560,1830), in a stack with "100K" and
   a "5.6M"-like line between the D2 and C2 rows; the sheet's E1 network
   has 5.6M and D2 has 100K, so this is a lead, not proof (the layout does
   not say which part each value belongs to). Alternatives now 820K, 120K,
   220K; still uncertain.
6. **U5 gets a lead: 22 MF.** The layout prints "22 MF", a "+" and "10K"
   under one rule at `wheels-ops-p06.png` (2265,1365,2385,1435), next to
   E2. On this sheet C_T_X is drawn next to the 10K R_T_E2, both on node T
   and both serving E2 switch a. The blot of C_T_X's value
   (1095,895,1125,945) is two text rows: two blobs above (room for "22",
   "2.2" or "3.3") and a "MF"-like shape below. Alternatives now 22 MF
   (layout lead), 1, 2.2, 3.3 or 10 MF; still uncertain.
7. **Direction of the 1N4004 (not stated in the trace).** The bar is at
   the top, on the −.7V row, and the triangle points up to it: cathode on
   the −.7V row, anode to ground. Box (1825,1975,1865,2005), crop
   (1800,1940,1920,2060). That is the direction that clamps the row at
   −0.7 V through the 470 Ω from −12 V. Added to the component table.

**Netlist.** No net changes. In `docs/trace/SHEET_10.net` only comments
changed: the `part R_E1_6_CA` and `part C_T_X` descriptions (corrections
5 and 6) and a header line for U13. `scripts/net2v.py` reports
`tests/sheet_10_reference.v` up to date (comments do not reach it);
`net2v.py --check` and `tests/test_net2v.py` (29 tests) pass.

**Checked and confirmed** (each on new crops):

- All pin numbers as printed, and each matches its pinout: C2 4,3/5;
  E2 8,9/6, 1,2/13, 11,10/12, 4,3/5; F2 1,2/13 (corrected to 8,9/6 on 19 November 2026, U14); C1 6(−),1(+)→5; F1
  3(−),2(+)→4 and 8(−),13(+)→9; E1 8,13→9, 6,1→5, 11,12→10, 3,2→4; A2
  8, 4 on top, 7, 6 left, 3, 2 right, 1 below; D2 8, 4 on top, 7, 6
  left, 3 right, 2, 1 below. Tiles (400,450,1300,1150),
  (1250,450,2150,1150), (2100,450,3300,1150), (400,1100,1300,1800),
  (1250,1100,2150,1800), (2100,1100,3300,1800), (1300,1750,3000,2250),
  each at 2 times.
- The designator glyphs: round C at C2 (930,1222,975,1248) and C1
  (1540,955,1590,985); F with an open foot at F2 (2790,808,2835,834) and
  both F1 (1920,995,1965,1022), (2615,990,2660,1020); E at the four E2
  and the four E1; the E2 at (1370,1432,1415,1458) is a blot. The layout
  `wheels-ops-p06.png` has 4016 at F2, E2, C2 ((2200,1240,2630,1560),
  (2200,1660,2630,1990)) and 3900 at F1, E1, C1, 555 at D2 and A2,
  as `docs/index/BOARD_LAYOUT.md` says; no pin set is used twice in one
  package.
- Every drawn dot in the tables measured as a dot: (968,805), (1025,973),
  (1137,873), (1193,973), (1263,973), (1442,973), (1498,873), (1653,958),
  (1653,1012), (1655,1395), (1765,1012), (1878,1012), (1877,913),
  (2087,913), (2395,843), (2451,910), (2451,980), (2522,910),
  (2565,1007), (2720,993), (2003,1252), (2045,1280), (2200,1350),
  (2255,1350), (2342,1685), (2003,1687), (2468,1557), (2522,1276),
  (2526,1821), (2737,1232), (2737,1345), (955,1565), (955,1732),
  (1572,1562), (3015,1285), (3058,990).
- Every plain crossing named in the trace measured plain, among them
  (1083,973), (1137,973), (1442,873), (2030,843), (2087,845),
  (2226,845), (2310,845), (2355,845), (2565,841), (2565,910),
  (2975,990), (2003,1280), (1137,1395), (1137,1352), (1083,1395),
  (1278,1395), (1458,1395), (1500,1395), (1765,1395), (1765,1140),
  (1025,1395), (776,1565), (776,1732), (2522,1641), and all crossings of
  x≈2003, 2200, 2255, 2342, 2410 with the rows y≈1520, 1560, 1602,
  1643 and 1686.
- Crossings the trace does not name, all measured plain (so no change):
  (2565,981) where the 1.0M line to F1.8 crosses the 6.8M riser (a dot
  there would tie node Q to F1.13); (2465,1516) where C_Z_HI's lower lead
  crosses the RPM row; (2522,1248) where the E1.3 line crosses the
  R_E1_2 riser; (2522,1557) and (2522,1767) on the RPM riser;
  (2522,1683) on its lower piece; (2030,913) on the DSPED2 riser;
  (1655,1140) on the RPM column; (1209,1565) and (1390,1565) where the
  E2.13 and E2.12 risers cross HI SHFT; (1390,1605); (1025,1565);
  (2737,1387) where the E1.4–D2.2 line crosses the D2 timing riser;
  (2200,1730) on LO SHFT; (2975,1160), (3015,1160), (3058,1160) on the
  D2.4 line; (2975,1285); (2975,1553), (3015,1553), (3058,1553);
  (2975,1638), (2975,1680).
- The ends that do not join: F1.3's riser stops at y≈985, 25 px above
  F1.2's dot (crop (1830,950,1970,1050)); node P's line stops at x≈2451
  and node Q's 270 Ω line starts at x≈2522; the C2.3 riser x≈1025 stops
  at y≈1255 and the CASTOP riser below starts at y≈1352; the E1.11
  corner (2255,1250) and the E1.12 corner (2255,1278) are 25 px apart
  (crop (2230,1225,2320,1300)).
- U1: the 100K line ends with a short dash at x≈2690 on y≈909 and the
  F1.9 riser starts with a round top at (2720,908); 27 px of paper
  between (crop (2640,870,2760,950)). U2: the break is y 1653–1661 (9 px),
  between plain crossings at y≈1642 and y≈1683 (crop (2480,1600,2570,1700)).
- U3: both 1N914 have the bar at the top (crops (920,890,1020,1000),
  (2350,920,2450,1020)). U6: the middle digit of "280K" has two stacked
  loops (crop (1900,860,2010,935)). U8: the first glyph of "?80K" is
  narrow and tapers like a 1, which favours 180K. U9, U10: no better
  reading than the trace's.
- U4: there is no underline between the "CA STOP" text (ends x≈3040)
  and the top of the riser (3060,497); the mark at the left end
  (2967,498,2975,502) is a dot with a short tail.
- All component values in the table other than the uncertain ones, the
  50K pot's wiper strapped to its lower end (crop (2040,680,2180,840)),
  edge pin numbers 15, 16, 17, 7, 18, 11, the three test-point taps and
  the probe notes.

**Could not verify.** The values in U5, U6, U7, U8 and U9 (corrections 5
and 6 add leads, not readings), the CASTOP direction (U4), and the
behaviour items U11 and U12, which the drawing does not show.

All boxes are `(x0,y0,x1,y1)` in the page image, good to about 15 px.
Confidence: **certain**, **probable** (one small doubt, named), or
**uncertain** (with an entry in "Unresolved").

## How junctions were read

The drafter's junction dots on this sheet are small. A dot was accepted
only where the ink measures it: on each crossing, the width of the
vertical line was counted (grey level under 140) in the rows just above
and below the horizontal line. A dot widens the 5–6 px line to 10–12 px in
the first row and to 8–10 px in the second row on **both** sides (for
example (1025,973): 12/10 above, 10/8 below; (1655,1395): 11/10 and 9/7;
(2087,913): 12/9 and 12/8; (2395,843): 12/10 and 11/7; (3015,1285): 9/8
and 12/9; (3058,990): 10/8 and 8/7). A plain crossing widens only the one
row next to the line (anti-aliasing), the second row stays at 5–7 px (for
example (1083,973): 8/7 and 7/6; (2030,843): 6/6 and 6/5; (2522,1641):
5/5 and 5/5). T-junctions and corners are joins by their shape. Every
four-way crossing named below was measured this way.

## Designators (settles the index's open point)

The index could not tell C, E and F apart in the 4016 and LM3900
designators. Settled here, 13 November 2026, from three
independent pieces of evidence that agree:

1. **Glyphs** (crops (930,1225,990,1250) ... (1870,1385,1930,1415)): the
   switch at (925,1225) and the amplifier at (1525,915) are printed with an
   open, round **C**; the switch at (2780,805) and the amplifiers at
   (1910,955) and (2600,955) with a flat-topped **F** open at the bottom;
   the four switches in the row at y≈1440 and the amplifiers at (2080,1220),
   (2295,1220), (2565,1220), (1850,1340) with a closed **E**. The glyph of
   the switch at (1355,1435) is a blot.
2. **Pin sets.** A 4016 has four switches with fixed pins (1,2/13; 4,3/5;
   8,9/6; 11,10/12). The row at y≈1440 uses all four pin sets once
   (8,9/6; 1,2/13; 11,10/12; 4,3/5), so it is one package; the switch at
   (925,1225) uses 4,3/5 again and must be another package. Same for the
   LM3900 (amplifiers 1,6→5; 2,3→4; 13,8→9; 12,11→10): the four at E use
   each set once; the two at F use 2,3→4 and 13,8→9; the one at C uses
   1,6→5. No pin set is used twice in one package.
3. **Layout and tables.** The layout (`docs/index/BOARD_LAYOUT.md`) has
   4016 at C2, E2, F2 and 3900 at C1, E1, F1. The troubleshooting tables
   fit what each part does here: E2 "Fast track motion in low shift" (E2
   switch 4,3/5 doubles the speed signal in high gear, see the logic note);
   F1 "Very fast track in low shift" (the DSPED2 comparator); E1 "No track
   motion - no C-car and R-car crash" (CRSH EN); C2 "Fast track motion"
   (the CASTOP pull-down of the accelerator node); D2 "Slow track motion"
   (BAD SHIFT); A2 "No track motion".

**Result: 4016 C2 (one switch here), E2 (all four), F2 (one); LM3900 C1
(one amplifier), E1 (all four), F1 (two).** Certain.

## Chips and pins

LM3900 pinout used (data sheet): amplifier a: + 1, − 6, out 5; b: + 2,
− 3, out 4; c: + 13, − 8, out 9; d: + 12, − 11, out 10; V+ 14, ground 7.
4016: switch a 1–2, control 13; b 4–3, control 5; c 8–9, control 6;
d 11–10, control 12; VDD 14, VSS 7. 555: 1 ground, 2 trigger, 3 out,
4 reset, 5 control, 6 threshold, 7 discharge, 8 Vcc. Every pin number
printed on the sheet matches these.

| Pos/section | Box | Pins as drawn | Confidence |
|---|---|---|---|
| C2 4016 b | (925,1225,990,1315) | 4 → ground; 3 → 330 Ω (to N1); control 5 → CASTOP | certain |
| E2 4016 c | (925,1435,990,1525) | 8 → C1.5; 9 → node X; control 6 → HI SHFT | certain |
| E2 4016 a | (1175,1435,1240,1525) | 1 → 10K (to node T); 2 → node X; control 13 → E1.10 | certain |
| E2 4016 d | (1355,1435,1425,1525) | 11 → ground; 10 → 33K (to N1); control 12 → BD SHFT | certain |
| E2 4016 b | (1540,1435,1605,1525) | 4 → F1.2; 3 → node M (between the two 220K); control 5 → HI SHFT | certain |
| F2 4016 c (**corrected** 19 November 2026, U14; was a) | (2780,805,2850,895) | 8 → 270 Ω (to node Q); 9 → ground; control 6 → CASTOP | wiring certain; section probable (U14: the pin digits are blots) |
| C1 3900 a | (1525,915,1625,1000) | + 1: 2.7M from +5, 470K from N1; − 6: 2.7M from +5, 470K from node T, 470K from 5; out 5 → RPM wire | certain |
| F1 3900 b | (1910,955,2000,1045) | + 2: 220K from node M, E2.4; − 3: 280K (U6) from node B, 470K from node P; out 4 → DSPED2, TP145 | certain (value U6) |
| F1 3900 c | (2600,955,2690,1045) | + 13: 6.8M from +5, 6.8M from 9; − 8: 1.0M from node Q; out 9 → 6.8M, 100K to node Q (U1) | probable (U1) |
| E1 3900 c | (1850,1340,1925,1420) | + 13: 150K from C1.5; − 8: 470K from +5; out 9 → 470K to E1.1 | certain |
| E1 3900 a | (2080,1220,2170,1305) | + 1: 470K from E1.9, 680K from 5; − 6: 1.0M from +5, 820K (U7) from CASTOP; out 5 → CRSH EN, TP147 | certain (value U7) |
| E1 3900 d | (2295,1220,2380,1305) | + 12: 180K (U8) from LO SHFT, 220K from CASTOP; − 11: 470K from +5; out 10 → E2.13 | certain (value U8) |
| E1 3900 b | (2565,1220,2650,1305) | + 2: 1.0M from +5, 220K from C1.5; − 3: 5.6M from +5, 470K + .033 MF from HI SHFT (U9); out 4 → D2.2 | certain (values U9) |
| A2 555 | (2180,940,2280,1050) | 8, 4 → +5; 1 → ground; 2 → /VRST; 6 → node B; 7 → 270 Ω to node B; 3 → DSPED1, TP146; 5 not drawn | certain |
| D2 555 | (2830,1195,2935,1320) | 8 → +5; 4 → HI SHFT (riser x≈3100, along y≈1553); 1 → ground; 2 → E1.4; 7 → node of 470K and 100K; 6 → 4.7 MF; 3 → BD SHFT (dot (3015,1285)); 5 not drawn | certain |
| LM3900 power | (1945,1850,2070,1915) | one symbol, no designator: 14 → +5; 7 → the −.7V row. "POWER TYPICAL TO ALL LM3900's" | certain |

The 4016 power pins are not drawn on this sheet.

## Component values

| Part (netlist name) | Value as printed | Box | Between | Confidence |
|---|---|---|---|---|
| R_ACC_D | 27K | (920,820,985,900) | ACCELERATOR row – D_N1 | certain |
| D_N1 | IN914 | (950,915,985,955) | cathode bar up (27K side), anode N1 | probable (U3) |
| R_ACC_N1 | 100K | (985,850,1045,950) | ACCELERATOR row – N1 | certain |
| R_N1_C2 | 330 Ω | (980,1005,1045,1075) | N1 – C2.3 | certain |
| C_T_X | electrolytic, value a blot (the review adds a lead from the layout: "22 MF + 10K", ops p06 (2265,1365,2385,1435)) | (1060,890,1130,950) | node T – node X | **uncertain (U5)** |
| R_T_E2 | 10K | (1125,890,1175,950) | node T – E2.1 | certain |
| C_N1 | 10 MF, + up | (1170,1010,1240,1070) | N1 – ground | certain |
| R_N1_E2 | 33K | (1255,1000,1300,1080) | N1 – E2.10 | certain |
| R_C1_6_T | 470K | (1260,850,1330,885) | node T – C1.6 | certain |
| R_N1_C1 | 470K | (1310,950,1380,985) | N1 – C1.1 | certain |
| R_C1_1 | 2.7M | (1430,700,1490,810) | +5 – C1.1 | certain |
| R_C1_6 | 2.7M | (1490,700,1530,810) | +5 – C1.6 | certain |
| R_C1_5_6 | 470K | (1550,850,1615,885) | C1.5 – C1.6 | certain |
| R_C1_5_M | 220K | (1685,985,1750,1020) | C1.5 – node M | certain |
| R_M_F1 | ?20K, read 220K | (1785,985,1855,1020) | node M – F1.2 | probable (first digit faint) |
| R_F1_3_P | 470K | (1915,815,1990,855) | F1.3 – node P | certain |
| R_F1_3_B | 2?0K: 280K, 270K or 220K | (1915,880,1990,925) | F1.3 – node B | **uncertain (U6)** |
| VR_A2 | 50K POT, "C CAR SPEED ADJ", wiper strapped to its lower end | (2070,690,2160,830) | +12 (boxed) – node B | certain |
| R_A2_7 | 270 Ω | (2120,915,2160,990) | node B – A2.7 | certain |
| C_A2 | 0.1 MF MYLAR | (2075,1050,2150,1100) | node B – ground | certain |
| D_P | IN914 | (2380,950,2440,1000) | cathode bar up (node P), anode ground | probable (U3) |
| C_P_Q | 10 MF | (2435,850,2490,895) | node P – node Q | certain (polarity marks unclear) |
| C_Q | 100 MF, + up | (2435,1015,2500,1065) | node Q – ground | certain |
| R_Q_F1_8 | 1.0M | (2480,960,2545,990) | node Q – F1.8 | certain |
| R_F1_13 | 6.8M | (2555,730,2610,810) | +5 – F1.13 | certain |
| R_Q_F2 | 270 Ω | (2610,815,2690,850) | node Q – F2.8 (U14) | certain |
| R_Q_F1_9 | 100K | (2610,885,2690,915) | node Q – F1.9 | certain value; join U1 |
| R_F1_9_13 | 6.8M | (2610,1060,2690,1085) | F1.9 – F1.13 | certain |
| R_C1_5_E1 | 150K (or 130K) | (1690,1370,1770,1400) | C1.5 – E1.13 | probable |
| R_E1_8 | 470K | (1800,1265,1860,1325) | +5 – E1.8 | certain |
| R_E1_9_1 | 470K | (1915,1290,1970,1355) | E1.9 – E1.1 | certain |
| R_E1_6 | 1.0M | (1995,1160,2050,1225) | +5 – E1.6 | certain |
| R_E1_6_CA | ?20K: 820K, 120K or 220K (120K added by the review, 15 November 2026) | (1995,1380,2070,1435) | E1.6 – CASTOP | **uncertain (U7)** |
| R_E1_5_1 | 680K | (2095,1325,2160,1360) | E1.5 – E1.1 | certain |
| R_E1_11 | 470K | (2245,1150,2310,1215) | +5 – E1.11 | certain |
| R_E1_12_LO | ?80K: 180K or 280K | (2245,1380,2330,1435) | LO SHFT – E1.12 | **uncertain (U8)** |
| R_E1_12_CA | 220K | (2335,1380,2405,1435) | E1.12 – CASTOP | probable |
| R_E1_3 | 5.6M (or 8.2M) | (2455,1160,2530,1215) | +5 – E1.3 | **uncertain (U9)** |
| R_E1_3_Z | a blot, probably 470K | (2455,1380,2535,1435) | E1.3 – node Z | **uncertain (U9)** |
| C_Z_HI | .03? MF, probably .033 | (2450,1450,2540,1495) | node Z – HI SHFT row | **uncertain (U9)** |
| R_E1_2 | 1.0M | (2515,1160,2570,1215) | +5 – E1.2 | certain |
| R_E1_2_C1 | ?20K, read 220K | (2515,1380,2590,1435) | E1.2 – C1.5 (along y≈1520) | probable |
| R_D2_7 | 470K | (2725,1120,2790,1195) | +5 – D2.7 | certain |
| R_D2_7_6 | 100K | (2725,1250,2790,1325) | D2.7 – D2.6 | certain |
| C_D2 | 4.7 MF | (2720,1400,2790,1450) | D2.6 – ground | certain |
| R_HI | 2.2K | (945,1590,1010,1645) | +5 – HI SHFT | certain |
| R_LO | 2.2K | (945,1655,1010,1710) | +5 – LO SHFT | certain |
| VR_RPM | 5K POT "RED LINE ADJ", wiper strapped | (2480,1860,2660,1970) | RPM wire – edge pin 11 | certain |
| power diode | 1N4004 | (1820,1950,1900,2050) | −.7V row – ground; cathode bar on the −.7V row, anode to ground (added by the review: bar (1825,1975,1865,2005)) | certain |
| power resistor | 470 Ω 1/2 W | (1940,1950,2010,2030) | −.7V row – edge pin 7 | certain |

## Wires

Each row is one `net` line of `SHEET_10.net` (pins and parts), with the
route on the page.

| Net | Ends | Route and crops | Confidence |
|---|---|---|---|
| HISHFT | EC15, R_HI, E2.6, E2.5, D2.4, C_Z_HI, label out | edge pin 15 (circled, (855,630,890,665)); label "HI SHFT" both sides of the dot (747,648); riser x≈748 down to y≈1565; right along y≈1565 (dot (955,1565): R_HI and E2.6; T (1572,1562): E2.5; T (2468,1557): C_Z_HI) to x≈3100, up to y≈1160 (a 2 px pen skip at y≈1486, U13, found by the review), left to D2.4. Crops (400,580,900,700), (700,1100,1300,1800), (1350,1480,3220,1780), (2600,1080,3200,1560) | certain |
| LOSHFT | EC16, R_LO, R_E1_12_LO, label out | edge pin 16 (circled, (645,605,680,640)); label "LO SHFT" both sides of the dot (537,621); riser x≈539 down to y≈1732; right along y≈1732 (dot (955,1732): R_LO) to x≈2255, up to R_E1_12_LO | certain |
| ACCELERATOR | EC18, R_ACC_N1, R_ACC_D | edge pin 18 ((940,2120,985,2160)), label (777,2125,905,2150); riser x≈776 up to y≈805; right to the dot (968,805) (27K) and the corner (1025,805) (100K). Crossings with y≈1565 and y≈1732 measured plain | certain |
| CASTOP | C2.5, F2.6 (U14), R_E1_6_CA, R_E1_12_CA, label | label (2965,485,3045,505); riser x≈3058 down (pen skips at y 1508–1513 and 1524–1528, U13, found by the review): dot (3058,990) to F2.6 (U14; along y≈990, plain over x≈2975 and x≈3015); down to y≈1683, left along y≈1683–1690 (T (2342,1685): R_E1_12_CA; T (2003,1687): R_E1_6_CA) to x≈1025, up to y≈1352, left to x≈955, up to C2.5 | certain (direction U4) |
| GND | C2.4, E2.11, F2.9 (U14) | ground symbols at (888,1300), (1315,1505), (2890,890) | certain |
| – | C2.3, R_N1_C2 | C2.3 right to x≈1025, up to the 330 Ω | certain |
| – | E2.10, R_N1_E2 | E2.10 right to x≈1458, up to y≈1140, left to x≈1262, up to the 33K | certain |
| – | E2.1, R_T_E2 | E2.1 left to x≈1137, up past y≈1396 and y≈1352 (both plain) to the 10K | certain |
| – | E2.9, E2.2, C_T_X | E2.9 right to x≈1083, up to the T (1083,1352) and on up to the capacitor; from (1083,1352) right to x≈1278, down past y≈1396 (plain) to E2.2 | certain |
| – | E2.3, R_C1_5_M | E2.3 right to x≈1765, up past y≈1395 and y≈1140 (both plain) to the dot (1765,1012) | certain |
| – | E2.4, F1.2, R_M_F1 | E2.4 left to x≈1500, up to y≈1140, right to x≈1878, up to the dot (1878,1012) at F1.2 | certain |
| – | F2.8 (U14), R_Q_F2 | F2.8 left along y≈840 to the 270 Ω (the line is faint, unbroken at 6×) | certain |
| – | C1.1, R_N1_C1, R_C1_1 | the T (1442,973): 2.7M riser x≈1442 (plain over y≈873), 470K from N1 along y≈973 | certain |
| – | C1.6, R_C1_6, R_C1_5_6, R_C1_6_T | the dot (1498,873): 2.7M riser x≈1500, 470K from node T, 470K to the output column | certain |
| RPM | C1.5, E2.8, R_C1_5_6, R_C1_5_M, R_C1_5_E1, R_E1_2_C1, VR_RPM, label | C1.5 to the column x≈1653 (dots (1653,958), (1653,1012), (1655,1395)); from (1655,1395) left along y≈1395 (plain over x≈1500, 1458, 1278, 1137, 1083, 1027) to x≈888, down to E2.8; also right to the 150K. Column x≈1655 down to y≈1520, right along y≈1520 to x≈2522 (T), up to R_E1_2_C1; the riser x≈2525 goes on down (break U2) to the dot (2526,1821): down to VR_RPM; right along y≈1821 to x≈3185, up to the label "RPM" (3115,605,3170,625), "ANALOG RPM VOLTAGE" | probable (U2) |
| VCC | A2.8, A2.4 | +5 at (2225,700), both pins joined at (2225,900) | certain |
| /VRST | A2.2, label | A2.2 right to x≈2355, up to the vertical label (2335,615,2360,670) | certain |
| – | A2.6, VR_A2, R_A2_7, C_A2, R_F1_3_B | column x≈2087 from the pot down: dot (2087,913) (280K left, 270 Ω right), T (2087,1025) to A2.6, capacitor below; plain over y≈845 | certain |
| – | A2.7, R_A2_7 | A2.7 left to x≈2142, up through the 270 Ω to y≈913 | certain |
| DSPED1 | A2.3, label | A2.3 right to x≈2310, up to the label (2225,555,2300,575); TP146 tap (2310,590); plain over y≈845 | certain (spelling U10) |
| – | F1.3, R_F1_3_B, R_F1_3_P | F1.3 left to x≈1877, up to y≈845 (470K along y≈845, plain over x≈2030, 2087, 2226, 2310, 2355 to the dot (2395,843), node P); the dot (1877,913) for the 280K. F1.3's riser ends at y≈985 and does not reach F1.2's dot (1878,1012): crop (1840,960,1960,1040) | certain |
| DSPED2 | F1.4, label | F1.4 right to x≈2030, up to the label (1960,580,2030,600); TP145 tap (2030,640) | certain |
| – | F1.8, R_Q_F1_8 | the 1.0M along y≈980 from the dot (2451,980) on node Q | certain |
| – | F1.13, R_F1_13, R_F1_9_13 | the dot (2565,1007): 6.8M riser x≈2565 (plain over y≈841 and y≈910), down to y≈1075, right to the 6.8M | certain |
| – | F1.9, R_F1_9_13, R_Q_F1_9 | F1.9 right to the column x≈2720 (dot (2720,993)), from y≈908 to y≈1077; the 100K line along y≈908 ends at x≈2690 (U1) | probable (U1) |
| – | E1.13, R_C1_5_E1 | 150K along y≈1395 | certain |
| – | E1.8, R_E1_8 | riser x≈1810 to +5 | certain |
| – | E1.9, R_E1_9_1 | E1.9 right to x≈1962, up through the 470K to y≈1280 | certain |
| – | E1.1, R_E1_9_1, R_E1_5_1 | along y≈1280 (plain over x≈2003) to the dot (2045,1280); x≈2045 down to y≈1350, right to the 680K | certain |
| – | E1.6, R_E1_6, R_E1_6_CA | the dot (2003,1252) on the riser x≈2003 (1.0M above, 820K below, down to the T (2003,1687)) | certain |
| CRSHEN | E1.5, R_E1_5_1, label | E1.5 right to x≈2200 (T (2200,1350) for the 680K), down to y≈1770 (plain over every bus line), right to x≈2978, up to the label (2880,600,2960,620), "CRASH ENABLE"; TP147 tap (2975,695) | certain |
| – | E1.11, R_E1_11 | riser x≈2255 to +5 | certain |
| – | E1.12, R_E1_12_LO, R_E1_12_CA | E1.12 left to x≈2255, down: T (2255,1350) to x≈2342 and the 220K; the 180K below | certain |
| – | E1.10, E2.13 | E1.10 right to x≈2410, down to y≈1600, left along y≈1600–1605 (plain over x≈2342, 2255, 2200, 2003, 1390) to x≈1209, up to E2.13 | certain |
| – | E1.3, R_E1_3, R_E1_3_Z | the dot (2465,1248) on the riser x≈2465 | certain |
| – | E1.2, R_E1_2, R_E1_2_C1 | the riser x≈2522 at y≈1275 | certain |
| – | E1.4, D2.2 | E1.4 right to x≈2680, down to y≈1385, right to x≈2865, up to D2.2 | certain |
| VCC | D2.8 | +5 at (2865,1105) | certain |
| – | D2.7, R_D2_7, R_D2_7_6 | the T (2737,1232) | certain |
| – | D2.6, R_D2_7_6, C_D2 | D2.6 left to x≈2795, down to y≈1345, left to the T (2737,1345) | certain |
| BDSHFT | D2.3, E2.12, label | D2.3 right (plain over x≈2975) to the dot (3015,1285) on the riser x≈3015; up to the label (2925,575,3010,595), "BAD SHIFT"; down to y≈1641, left along y≈1641–1647 (plain over x≈2522, 2342, 2255, 2200, 2003) to x≈1390, up to E2.12 | certain |

## Analog nodes (no chip pin; not `net` lines)

| Node | Joins | Where |
|---|---|---|
| N1 | R_ACC_N1, D_N1 (anode), C_N1, R_N1_C2, R_N1_E2, R_N1_C1 | line y≈973 from x≈968 to x≈1442: dot (1025,973), T (1193,973), T (1263,973); plain over x≈1083 (capacitor C_T_X's lower lead) and x≈1137 (the 10K's lower lead) |
| T | C_T_X (upper), R_T_E2, R_C1_6_T | line y≈873 from the corner (1082,873) to the 470K; dot (1137,873) |
| X | C_T_X (lower), E2.9, E2.2 | (in the nets: `E2.9 E2.2 C_T_X`) |
| M | R_C1_5_M, R_M_F1, E2.3 | (in the nets) |
| B | VR_A2, R_A2_7, C_A2, R_F1_3_B, A2.6 | (in the nets) |
| P | R_F1_3_P, D_P (cathode), C_P_Q (upper) | the dot (2395,843), corner (2451,841) |
| Q | C_P_Q (lower), C_Q, R_Q_F1_8, R_Q_F1_9, R_Q_F2 | column x≈2451: dot (2451,910), dot (2451,980); right along y≈910 to the T (2522,910); x≈2522 up to y≈841 for the 270 Ω (no join with node P at y≈841: the two lines stop 70 px apart, crop (2360,800,2720,1110)) |
| Z | R_E1_3_Z, C_Z_HI | riser x≈2465 between the two |
| D_N1 cathode | R_ACC_D, D_N1 | riser x≈968 |
| edge pin 11 | VR_RPM, EC11 | x≈2526 below the pot to the label "RPM" and circled 11 ((2560,2120,2680,2150)) |
| −.7V row | LM3900 pin 7 (all), EC17, 1N4004, 470 Ω | box (1720,1830,2070,2160) |

## Off-sheet labels and edge pins

| Label | Dir | Box | Notes |
|---|---|---|---|
| LO SHFT | in at edge pin 16, out to the left | (450,605,680,640) | both labels at the dot (537,621) |
| HI SHFT | in at edge pin 15, out to the left | (660,632,890,665) | dot (747,648) |
| ACCELERATOR | in, edge pin 18 | (777,2125,985,2160) | sheet 11: wiper of the 5K ACCELERATOR pot, other ends −.7V (pin 17) and a supply row of sheet 11 that this sheet does not show |
| DSPED2 | out | (1960,580,2030,600) | from F1.4; printed like "DGPED2", read DSPED2 |
| DSPED1 | out | (2225,555,2300,575) | from A2.3; last glyph a short bar, read 1 (U10) |
| /VRST | in | (2335,615,2360,670) | vertical text with overbar; sheet 1's /VRST (K2.5) |
| CASTOP | no driver here | (2965,485,3045,505) | printed "CA STOP"; arrowhead too small to read (U4) |
| BD SHFT | out | (2925,575,3010,595) | note "BAD SHIFT" (2900,545,3010,565) |
| CRSH EN | out | (2880,600,2960,620) | note "CRASH ENABLE" (2860,620,2960,660) |
| RPM | out | (3115,605,3170,625) | note "ANALOG RPM VOLTAGE"; the same wire as C1.5 |
| RPM | out, edge pin 11 | (2560,2120,2680,2150) | after the RED LINE ADJ pot; sheet 11: 1 mA tachometer meter |
| −.7V | edge pin 17 | (1730,2120,1840,2155) | the LM3900 ground row |
| −12V | edge pin 7 | (1955,2120,2055,2155) | the print looks like "+12V", but the −.7V label and sheet 11's pin 7 "−12V DC FILTERED" settle −12 V: from +12 V the 1N4004 would not give −0.7 V |
| +12 | supply box | (2075,690,2110,720) | top of the 50K pot |
| MAX SPEEDS OF C CAR | note | (2065,555,2215,600) | above A2 (added by the review, 15 November 2026) |

(Added by the review, 15 November 2026:) a dashed frame is drawn round the
whole circuit, corners about (831,678), (3138,667), (3149,2071),
(833,2086). The edge pins, the labels at the top, the notes and test
points 145 and 146 are outside it; the risers cross it without junctions.
No caption.

## Test points (probe notes at the top of the sheet)

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 145 | — | Dark horizontal bar at top of CRT where the width changes with C Car velocity. | DSPED2, F1.4 (tap (2030,640)) |
| 146 | — | Light horizontal bar at top of CRT where the width changes with the setting of the C Car speed adjustment pot. | DSPED1, A2.3 (tap (2310,590)) |
| 147 | LO going HI when the C Car reaches a predetermined speed. | — | CRSH EN, E1.5 (tap (2975,695)) |

Notes box (1030,270,2670,375) (corrected by the review: was
(1030,270,2250,375); note 147 runs to x≈2665). What these say about behaviour is used in
`docs/SHEET_10_LOGIC.md`.

## Corrections to the index

- The designators are settled (C2, E2, F2; C1, E1, F1), and the
  amplifier the index put at "E1 (1845,1335) pins 8?,13 → 9" is E1
  amplifier c (13, 8 → 9); the one at "F1 (2595,955) pins ?,13 → 9" is F1
  amplifier c with − on pin 8.
- The index lists E2 four times and C2, F2 once: right, now with the
  section of each.
- Edge pin 7 is −12 V, not "+12V or −12V" (see the label table).
- The 1N914 the index places at (900,930) is at (968,935); the 1N4004 is at
  (1840,2000), not (2130,1880).
- `CASTOP` is not driven on this sheet (the index has it as "out"); it is
  an input here as on sheet 9. Its driver is on a sheet not traced yet.

## Unresolved

| # | What | Box | Alternatives |
|---|---|---|---|
| U1 | The 100K from node Q ends at x≈2690 on y≈908; the riser of F1.9 starts at x≈2720. The 30 px between are blank in a line that is faint (the 270 Ω line above has the same dashes) | (2680,895,2730,920) | joined (taken: else F1.9 drives only its own hysteresis resistor and node Q has no source); not joined |
| U2 | The RPM riser x≈2525 has a 10 px break, y 1651–1661, with rounded ends, just below the plain crossing of y≈1641 | (2515,1640,2535,1670) | a pen skip (taken: the lower piece would otherwise start in empty space); the upper piece ending on the BD SHFT line (impossible: it would join C1.5 to D2.3) |
| U3 | Diode direction: both 1N914 have the bar at the top | (950,915,985,955), (2380,950,2440,1000) | cathode up (taken, by the bar); the triangle is a filled blob in both |
| U4 | CASTOP's arrowhead is a dot of ink | (2955,488,2975,500) | an input here (taken: nothing on this sheet drives it, and sheet 9 also reads it); it is driven on a sheet not traced yet |
| U5 | C_T_X's value is a blot like "ω" with no clear digits; polarity marks: a dash above the upper plate | (1095,895,1125,945) | 1 MF, 2.2 MF, 3.3 MF, 10 MF are all possible; the model takes it as a parameter (default 3.3 MF, a stand-in). Review, 15 November 2026: the blot is two text rows (two blobs above, a "MF"-like shape below); the layout prints "22 MF", "+", "10K" under one rule next to E2, ops p06 (2265,1365,2385,1435), and C_T_X sits beside the 10K R_T_E2: so 22 MF is a further alternative (a lead, not a reading) |
| U6 | R_F1_3_B "2?0K": the middle digit has two loops like an 8, or a 7 | (1915,880,1990,925) | 280K (taken by the glyph; not an E12 value), 270K, 220K |
| U7 | R_E1_6_CA "?20K": the first digit is a blot | (1995,1380,2070,1435) | 820K (taken by the glyph's height), 220K; it decides whether CASTOP forces CRSH EN low (logic note). Review, 15 November 2026: also 120K; the first blob (x 2016–2022) is as narrow as the "1" of "180K", and the layout prints a "120K" at ops p06 (2475,1795,2560,1830), whose part is not named (a lead) |
| U13 | Pen skips found by the review: two breaks in the CASTOP riser x≈3060 (y 1508–1513, 1524–1528) and a 2 px notch in the HI SHFT riser x≈3103 (y 1486–1487), all with rounded ends | (3050,1500,3070,1535), (3095,1480,3112,1495) | pen skips (taken: otherwise C2.5, R_E1_6_CA and R_E1_12_CA lose CASTOP, D2.4 loses HI SHFT, and the piece y 1514–1523 joins nothing); real breaks (no reading supports it) |
| U8 | R_E1_12_LO "?80K" | (2245,1380,2330,1435) | 180K (taken), 280K; both turn E2 switch a on when LO SHFT is high |
| U9 | The E1 amplifier b network on x≈2465: "5.6M" (or 8.2M), a blot (probably 470K), ".03? MF" (probably .033) | (2455,1160,2540,1495) | the values set the bad-shift speed threshold and the trigger pulse length; parameters in the model |
| U10 | DSPED1's last glyph, and DSPED2's "G" for S | (2225,555,2300,575), (1960,580,2030,600) | the labels are used by no other indexed sheet (`docs/NETS.md`); they may appear there under another spelling |
| U11 | The shifter. Sheet 11 draws one switch with a common contact and two lines; this sheet only shows two 2.2K pull-ups. Which line is low in which gear is not drawn | sheet 11 (2600,1300,2780,1400) | the circuit of this sheet works as designed only if HI SHFT is high in high gear and LO SHFT is high in low gear (logic note); inferred, not read |
| U12 | The LM3900 output levels, the Norton input voltage and the 4016 on-resistance are not on the drawing | — | data-sheet values, parameters in the model |
| U14 | F2's section (found by the sheet 6 review, 19 November 2026). The three pin numbers are blots: the left one a filled oval with a tail, the right one a round head with a tail, the control one a single glyph to the right of the stem. Sheet 6 draws its own F2 a legibly as 1, 2, 13 and F2 b as 4, 3, 5, so the old reading (a: 1, 2, 13) put one switch on two sheets. On this page a 1 is a thin stroke (E2 a, (1163,1450,1198,1485)) and 13, 12, 11, 10 are two glyphs each (E2 a and E2 d controls, (1170,1505,1240,1560), (1355,1505,1425,1560)); the F2 blots are one glyph each and look like E2 c's 8, 9 and 6 ((920,1410,1020,1560)) | (2760,790,2880,940); pins (2765,815,2800,850), (2840,815,2875,850), control (2795,870,2865,925) | switch c: 8 to the 270 Ω, 9 to ground, control 6 (taken, probable: the only free switch with one-glyph pin numbers); b (4, 3, 5) has the same glyph count but is legible on sheet 6; a (1, 2, 13) and d (11, 10, 12) do not fit the glyph count. Wiring unchanged, only the pin numbers |
