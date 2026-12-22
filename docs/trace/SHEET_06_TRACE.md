# Sheet 6: SCORE COUNT / AUDIO GEN.

Source: Midway Wheels schematics, sheet 6. Image:
`schematics/wheels/wheels-sch-p06.png`, 3300 × 2550 pixels, 300 dpi. The
right scan edge cuts the circle after AUDIO OUT, the "+16 v" label and the
end of TP96's probe note.

**Status:** pin-level trace of every drawn symbol, part and wire, read on 19 November 2026 from full-resolution crops (enlarged
1.4 to 8 times, never reduced), with column/row pixel scans (grey < 110) at
the doubtful dots, crossings and wire ends. It starts from
`docs/index/sheet-06.md` and settles its open items (see "Corrections to the
index"). The netlist is `docs/trace/SHEET_06.net` (typed parts, net2v of
19 November 2026). Reviewed by a second reading on 19 November
2026 ("Independent review" below).

Nothing here comes from MAME, another emulator or another core. For labels
and section use, the other netlists
(`SHEET_01..05/08/09/10/11.net`), the chip list in `rtl/wheels_game.v`,
`docs/index/BOARD_LAYOUT.md` (layout and troubleshooting rows) and
`docs/trace/SHEET_10_TRACE.md` (one crop of sheet 10's F2, for U1) were read.

Boxes are page pixels (x0,y0,x1,y1) of `wheels-sch-p06.png`. The scan is
slightly rotated: a horizontal wire rises about 1.3 px per 100 px to the
right, so one wire's y drifts by up to 20 px across the page.

## Independent review

An independent second reading, without MAME or any other core. New crops
were made of `wheels-sch-p06.png` (and, for U1, `wheels-sch-p10.png`) at
full
resolution, enlarged 1.4 to 12 times, never reduced, some binarised, and
dumped pixel rows (grey < 110 or < 130) at the doubtful dots and breaks.

**Result.** No wrong pin, no wrong net, no missing part and no
wrong value. The one change is U1: the F2 clash is settled by moving
**sheet 10's** switch from F2 a to F2 c. The rest are additions (the
dashed frame, a pen skip, one more bracket alternative) and confirmations.

**U1, the F2 clash: decided (outcome: sheet 6 settled, sheet 10 moves).**
- Sheet 6's F2 a is legible: "1" a thin stroke, "2", and "13" as two
  glyphs, crop (960,1110,1100,1280) at 5 times. F2 b reads 4 and 3
  clearly; its control digit is half hidden by the stem
  (790,1110,930,1280). This drawing settles the question.
- Sheet 10's F2 (wheels-sch-p10.png (2760,790,2880,940), 4 to 12 times,
  binarised at 120 and 125): the three pin numbers are blots. The left
  one is a filled oval with a tail at the lower left (2765,815,2800,850),
  the right one a round head with a tail (2840,815,2875,850), and the
  control one a **single** glyph to the right of the stem
  (2795,870,2865,925). For comparison on the same page: E2 a's "1" is a
  thin stroke and its "13" two separate glyphs (1150,1400,1270,1560);
  E2 d's "11", "10" and "12" are two glyphs each (1330,1400,1450,1550);
  E2 c's "8", "9", "6" (900,1410,1020,1560) and the "4", "3", "5" of C2 b
  (900,1200,1020,1350) and E2 b (1520,1400,1640,1550) are single glyphs,
  and E2 c's look like F2's blots. So the F2 switch on sheet 10 has
  one-glyph pin numbers: b (4, 3, 5) or c (8, 9, 6). Sheet 6 uses b
  legibly, so **sheet 10's switch is F2 c**: 8 to the 270 ohm, 9 to
  ground, control 6 to CASTOP. Probable (the glyphs are not read one by
  one); a (1, 2, 13) and d (11, 10, 12) do not fit the glyph count. The
  layout has a 4016 at F2 (ops p06 (2254,1257,2405,1315)); the
  troubleshooting row "No rapid scoring - no R-car audio gating" names
  both uses. No other netlist uses F2.
- Edited: `SHEET_10.net` (F2.13 -> F2.6, F2.1 -> F2.8, F2.2 -> F2.9, the
  note, a U14 header) and `SHEET_10_TRACE.md` (pin table, wires, a
  correction line and U14 in its Unresolved table). Sheet 10's wiring is
  unchanged. **Not edited (outside this review, to do):** `rtl/wheels_game.v`
  line 73 (the chip list still says F2 switch a), `tests/tb_sheet_10.v`
  (uses the port `R_Q_F2_F2_pin1` and `ref10.f2a`, which the regenerated
  reference names `R_Q_F2_F2_pin8` and `f2c`), and
  `tests/sheet_10_reference.v` (stale until net2v writes into `tests/`).

**Other corrections and additions.**
1. **The dashed frame is not mentioned.** One dashed rectangle encloses
   the whole circuit, corners about (730,800), (3200,775), (3212,1785),
   (741,1817); crops (450,650,950,1050), (2550,600,3300,1350),
   (2650,1350,3300,1900), (600,1700,1000,1900). It carries two captions,
   "SCORE COUNT" (about (1030,815,1250,860)) and "AUDIO GEN." (about
   (2530,790,2740,840)); no dividing line between them was seen. Outside
   it: all the off-sheet labels, their risers, TP92-TP96, AUDIO OUT and
   +16 v; the risers cross it without a dot. No change to the wiring.
2. **R CAR riser pen skip (new U17).** The riser x≈682 has a 1 px break at
   y 1557 with tapered ends, just below where the TP92 leader crosses
   (674,1548,694,1566). Read as unbroken; otherwise A4.10 would lose R CAR.
3. **U10 gets one more alternative:** the top row of the LM380 ground
   bracket may hold four numbers, [3,4,5,7 / 10,11,12] (2985,990,3110,1130).
   No netlist change (supply pins are not listed).

**Checked and agreed with (no change).**
- Every chip pin against its pinout: A4 c 7410 (9, 10, 11 -> 8); E4 a
  (1 -> 2); F3 c, d 7402 (8, 9 -> 10; 11, 12 -> 13); F4 a 7400 (1, 2 ->
  3); B2 and D1 555 (2, 6, 7, 3; 4 and 8 strapped to +5; 5 to 0.1 MF; 1 to
  ground); F1 a (+1, -6, out 5) and d (+12, -11, out 10); C1 b (+2, -3,
  out 4), c (+13, -8, out 9), d (+12, -11, out 10); C2 c (8, 9 / 6) and d
  (11, 10 / 12); F2 a, b; B1 741 (-2, +3, out 6, 7 to +12, 4 to -12);
  A1 LM380 (8 out, 14 to +12; inputs U10).
- Junctions measured: C1.8's column x≈2078 has dots at pin 8 (2078,1013)
  (9 px against 5-6 for the line), at the 6.8M (2078,1139) and at the top
  (2078,940), and a plain crossing at the 470K (2078,1181) (6-7 px): C2.8
  is not on C1.8, as the trace has it. B1.7's riser crosses the feedback
  line plain at (2815,930) (5-6 px). C1.4's column x≈2585 and node X's
  x≈2628 are separate (two T joints, (2540,990,2680,1110)). Node J: the
  bulge at (2241,1673) is 8-10 px for four rows above the line, while the
  crossings at x 2073 and 2157 stay at 5-6 px: U11's dot agreed (still
  probable). The QE line crosses x 1817, 2380 and 2437 plain. The TP92
  leader crosses the left risers without dots (520,1540,720,1610).
- The left-hand rows: TRIPP riser x≈677 to F3.9 (y≈1282), GTSCR x≈705 from
  F3.10 (y≈1305-1312), CRASH x≈652 to D1.3 and F4.1 (y≈1417), D4 x≈541 to
  F3.12, HI SHFT x≈570 to F2.5 (y≈1257), RPM x≈596 along y≈1340-1322 to
  the 1N914 dot (792,1339), the 680K dot (2085,1322) and the 47K; BDSHFT
  x≈625 along y≈1368, up at x≈1437 to y≈1304 and on to C2.12; R CAR, C
  CAR, CRSHEN to A4.10, 9, 11. F3.13 leaves up x≈1578 along y≈1357 to the
  left-hand bottom output (riser x≈3037), F4.3 up x≈1607 along y≈1385 to
  the right-hand one (riser x≈3094); [B2OUT_n] along y≈1528 to QN1's 82K.
- Every value in the parts tables, at 2 to 8 times; the electrolytic
  marks (500 MF + at the bottom (A1.8); 47 MF on -12 + at ground; 47 MF on
  +12 + at the top; the 3.3, 10, 22, 33 and 47 MF + at the top) as the
  trace has them. The three 1N914: bar at pin 7 for B2 and D1
  (915,1630,1000,1665), (1195,1600,1285,1635); bar at the top for the
  score diode (760,1175,830,1245) (U6 agreed, still probable). The
  zener's bent bar at node N (its number, U12, not settled further). The
  pot's wiper is strapped to its top end.
- Test points 92-96 as in the table; no other test point on the sheet.
- Designators and types against `docs/index/BOARD_LAYOUT.md` (A1 380,
  A4 7410, B1 741, B2 555, C1 3900, C2 4016, D1 555, E4 7404, F1 3900,
  F2 4016, F3 7402, F4 7400). Section use against every other netlist and
  the chip list in `rtl/wheels_game.v`: no other clash.
- net2v on the real `docs/trace/` netlists, into a
  scratch directory: all eleven sheets written, no error (sheet 7's file
  under review included).

**Still open:** U2-U16 below (labels TRIPP, GTSCR/B?TSCR, CRASH, the
bottom labels, CASTOP/CRSTOP; the score diode direction; 110 pF; 27 ohm;
the two bottom-right output labels; the LM380 input digits and bracket;
node J's dot; the zener number; 470 or 47 ohm; the lone rail dot; the
ladder stub; the cut-off edge pins), U17 (pen skip, taken as unbroken),
and U1's residual: sheet 10's F2 section is deduced (probable), not read.

## Designators and part numbers

Every chip designator and part number agrees with the layout and the
troubleshooting tables (`docs/index/BOARD_LAYOUT.md`):

| Pos | Drawn | Layout / table | Glyph box | Confidence |
|---|---|---|---|---|
| A1 | LM380 A1 | 380 / LM380 "No C-car and R-car audio" | (2980,990,3110,1120) | certain |
| A4 | A4 7410 | 7410 "No track motion - no crash audio" | (800,1425,900,1500) | certain |
| B1 | 741 B1 | 741 "No R-car audio" | (2770,960,2860,1060) | certain (blurred, type matches) |
| B2 | B2 555 | 555 "Continuous crash audio and flashing screen" | (1000,1600,1100,1700) | certain |
| C1 | LM3900 C1 (three sections) | 3900 "No track motion - no R-car audio" | (1700,1150,1830,1230), (2150,990,2260,1070), (2460,995,2560,1075) | certain: the letter has no middle bar (not E), and E1 is fully used on sheet 10 |
| C2 | C2 CD4016 (two) | 4016 "Fast track motion - no R-car audio" | (1860,980,1960,1080), (2250,1140,2330,1240) | certain |
| D1 | D1 555 | 555 "Slow track motion - no R-car audio" | (1280,1550,1380,1680) | certain |
| E4 | E4 "04" | 7404 | (1105,1500,1165,1570) | certain |
| F1 | LM3900 F1 (two) | 3900 | (1120,990,1220,1080), (1390,1000,1480,1100) | certain |
| F2 | F2 CD4016 (two) | 4016 "No rapid scoring - no R-car audio gating" | (815,1130,910,1260), (985,1130,1080,1260) | certain |
| F3 | F3 7402 (two) | 7402 | (1280,1170,1350,1240), (1470,1370,1555,1430) | certain |
| F4 | F4 7400 | 7400 "Distorted video - continuous crash audio" | (1470,1440,1550,1500) | certain |

## Chips and sections (pin tables)

Every pin was checked against the data-sheet pinout of the printed part
(TI 7400/7402/7404/7410, 555, CD4016, LM3900 as in `scripts/net2v.py`; the
741 and LM380 as given below). Gate function from the drawn symbol.

### Score count

| Section | Pins as drawn | Connections | Confidence |
|---|---|---|---|
| F2 b (4016) | in 4, out 3, control 5 | 4 → node S; 3 → 470K → F1.6; 5 → HI SHFT | certain (control digit half hidden by the wire, (815,1130,910,1260)) |
| F2 a (4016) | in 1, out 2, control 13 | 1 → +5; 2 → 47K → F1.1; 13 → [SCOREOSC] | certain; the clash with sheet 10 (U1) is **settled by the review**: sheet 10's switch moved to F2 c |
| F1 a (3900) | − 6, + 1, out 5 | 6: 820K from node S, 470K from F2.3, 0.47 MF Mylar to 5; 1: 47K from F2.2; 5 → 100K → F1.11 | certain |
| F1 d (3900) | − 11, + 12, out 10 | 11: 100K from F1.5; 12: 470K from +5, 270K from F1.10; 10 → [SCOREOSC] | certain |
| F3 c (7402 NOR) | 8, 9 → 10 | 8 [SCOREOSC]; 9 TRIPP; 10 → GTSCR | certain |

### Crash logic

| Section | Pins as drawn | Connections | Confidence |
|---|---|---|---|
| A4 c (7410 NAND) | 10, 9, 11 → 8 | 10 R CAR; 9 C CAR; 11 CRSHEN; 8 → B2.2 (TP92) | certain |
| B2 (555) | 2 trig, 6 thr, 7 dis, 4, 8, 5, 1, 3 out | 2 ← A4.8; 6 node B2T (82K from +5, 3.3 MF to ground); 7 → 1N914 cathode (anode at B2T); 4, 8 → +5; 5 → 0.1 MF; 1 → ground; 3 → E4.1 | certain (diode direction probable) |
| E4 a (7404) | 1 → 2 | 1 ← B2.3; 2 → [B2OUT_n] | certain |
| D1 (555) | 2, 6, 7, 4, 8, 5, 1, 3 | 2 ← [B2OUT_n]; 6 node D1T (120K from +5, 10 MF to ground); 7 → 1N914 cathode (anode at D1T); 4, 8 → +5; 5 → 0.1 MF; 1 → ground; 3 → CRASH | certain (diode direction probable) |
| F4 a (7400 NAND) | 1, 2 → 3 | 1 CRASH; 2 [B2OUT_n]; 3 → bottom-right output (TP93) | certain |
| F3 d (7402 NOR) | 12, 11 → 13 | 12 D4; 11 [B2OUT_n]; 13 → bottom-right output (TP94) | certain |

### Motor tone (C1, C2)

| Section | Pins as drawn | Connections | Confidence |
|---|---|---|---|
| C1 d (3900) | − 11, + 12, out 10 | 11: 1.8M from node T; 12: 5.6M from +5, 5.6M from 10; 10: 120K to node T | certain |
| C2 d (4016) | in 11, out 10, control 12 | 11: 0.047 MF to node T, 5.6M to C1.8; 10: 5.6M to C1.8; 12 BDSHFT | certain |
| C1 c (3900) | − 8, + 13, out 9 | 8: 5.6M (C2.11), 5.6M (C2.10), 6.8M from +5, 680K from RPM, 0.01 MF to 9; 13 ← C2.9; 9 → 100K → C1.3 | certain |
| C2 c (4016) | in 8, out 9, control 6 | 8: 470K from +5, 47K from RPM; 9 → C1.13; 6 ← C1.4 | certain |
| C1 b (3900) | − 3, + 2, out 4 | 3: 100K from C1.9, 100K from CASTOP; 2: 470K from +5, 220K from 4; 4 → C2.6, 2.7K | certain |

### Low-pass and output

| Section | Pins as drawn | Connections | Confidence |
|---|---|---|---|
| B1 (741) | − 2, + 3, out 6, V+ 7, V− 4 | 2 ← 6 (follower); 3: 33K from node X, 110 pF to ground; 6 → 0.1 MF to node X, 5.6K to A1.6; 7 → +12 (boxed); 4 → −12 (boxed), 47 MF to ground | certain (pin digits clear, (2620,840,2960,1180)) |
| A1 (LM380) | − 6, + 2, out 8, V+ 14, ground bracket [3,4,5 / 10,11,12] | 6: 5.6K from B1.6, 22K from node MX, 5K pot to ground; 2 → ground; 8 → 500 MF to AUDIO OUT, 27 Ω + 0.1 MF to ground; 14 → +12 (boxed), 47 MF to ground | 14 and 8 certain; 6 and 2 uncertain (blots, read by the drawn − and + and the data sheet, U10); bracket probable |

**741 pins used (for the net2v type):** 2 (− in), 3 (+ in), 6 (out), 7
(V+, to +12), 4 (V−, to −12). Pins 1, 5, 8 not drawn.

**LM380 pins used:** 6 (− in, glyph blot), 2 (+ in, glyph blot, to ground),
8 (out), 14 (V+, to +12), and a ground stem from the symbol's foot marked
with the bracket [3,4,5 / 10,11,12]. Pin 7 is not in the bracket as read
(the LM380 data sheet makes 7 a ground too); pin 1 (bypass) and pins 9, 13
are not drawn.

### Sections used, and clashes with other sheets

| Chip | This sheet | Other sheets (netlists) | Clash |
|---|---|---|---|
| A4 7410 | c (9,10,11→8) | sheet 2 a, sheet 3 b | none (all three used) |
| E4 7404 | a (1→2) | sheets 1, 2, 4: 9→8, 3→4, 11→10, 13→12, 5→6 | none (all six used) |
| F3 7402 | c (8,9→10), d (11,12→13) | sheet 1: a, b | none |
| F4 7400 | a (1,2→3) | sheet 2: b, c, d | none |
| C1 3900 | b, c, d | sheet 10: a | none (all four used) |
| C2 4016 | c, d | sheet 10: b | none (a free) |
| F1 3900 | a, d | sheet 10: b, c | none |
| F2 4016 | a (1,2,13), b (4,3,5) | sheet 10: c (8,9,6) since the review (was a) | none (d free); **corrected** by the review, U1 |
| A1, B1, B2, D1 | whole | none | none |

## Parts

No part on this sheet has a printed designator; every name is made up
(listed at the top of the netlist). 94 parts: 55 resistors, 28 capacitors,
4 diodes (three 1N914, one 1N5239 zener), 6 transistors (2N3394), 1 pot.
Polarity marks: "+" on an electrolytic is pin 1 in the netlist. Node names
are defined in "Analog nodes". Confidence "certain" unless noted.

### Score count

| Part | Value | From – to | Box |
|---|---|---|---|
| D_F2_4 | 1N914 | A: RPM row; K: node S | (760,1180,830,1235) (direction U6) |
| R_F2_4 | 100K | node S – ground | (840,960,900,1060) |
| R_S_F1_6 | 820K | node S – F1.6 | (990,940,1075,970) |
| R_F2_3 | 470K | F2.3 – F1.6 | (990,1012,1075,1040) |
| C_F1_6_5 | 0.47 MF Mylar | F1.6 – F1.5 | (1135,920,1190,990) |
| R_F2_2 | 47K | F2.2 – F1.1 | (1085,1045,1135,1135) |
| R_F1_5_11 | 100K | F1.5 – F1.11 | (1270,1020,1345,1050) |
| R_F1_12 | 470K | +5 – F1.12 | (1345,830,1400,925) |
| R_F1_10_12 | 270K | F1.10 – F1.12 | (1410,935,1485,965) |

### Crash one-shots

| Part | Value | From – to | Box |
|---|---|---|---|
| R_B2 | 82K | +5 – node B2T | (945,1570,995,1650) |
| D_B2 | 1N914 | A: B2T; K: B2.7 | (960,1620,1010,1660) (bar at the pin-7 end, probable) |
| C_B2 | 3.3 MF, + at B2T | B2T – ground | (890,1715,945,1765) |
| C_B2_5 | 0.1 MF | B2.5 – ground | (1005,1715,1055,1765) |
| R_D1 | 120K | +5 – node D1T | (1165,1530,1205,1610) |
| D_D1 | 1N914 | A: D1T; K: D1.7 | (1200,1600,1290,1640) (probable) |
| C_D1 | 10 MF, + at D1T | D1T – ground | (1160,1700,1215,1750) |
| C_D1_5 | 0.1 MF | D1.5 – ground | (1295,1700,1345,1750) |

### Motor tone, low-pass, output

| Part | Value | From – to | Box |
|---|---|---|---|
| R_C1_12 | 5.6M | +5 – C1.12 | (1665,830,1710,925) |
| R_C1_12_10 | 5.6M | C1.12 – C1.10 | (1730,1045,1805,1075) |
| R_C1_10_T | 120K | C1.10 – node T | (1730,1085,1805,1115) |
| C_T | 0.1 MF | node T – ground | (1550,1185,1605,1245) |
| C_C2_11_T | 0.047 MF | C2.11 – node T | (1550,1035,1605,1085) |
| R_T_C1_11 | 1.8M | node T – C1.11 | (1600,1160,1665,1190) |
| R_C2_11_C1_8 | 5.6M | C2.11 – C1.8 | (1925,930,2000,960) |
| R_C2_10_C1_8 | 5.6M | C2.10 – C1.8 | (1980,995,2045,1025) |
| C_C1_8_9 | 0.01 MF | C1.8 – C1.9 | (2155,915,2195,960) |
| R_C1_8 | 6.8M | +5 – C1.8 | (1995,1120,2060,1150) |
| R_C1_8_RPM | 680K | C1.8 – RPM row | (2065,1215,2100,1285) |
| R_C2_8 | 470K | +5 – C2.8 | (1995,1165,2060,1192) |
| R_C2_8_RPM | 47K | C2.8 – RPM row | (2160,1215,2200,1285) |
| R_C1_9_3 | 100K | C1.9 – C1.3 | (2300,1005,2365,1035) |
| R_CA_C1_3 | 100K | CASTOP row – C1.3 | (2365,855,2405,925) |
| R_C1_2 | 470K | +5 – C1.2 | (2410,855,2450,925) |
| R_C1_4_2 | 220K | C1.4 – C1.2 | (2470,915,2545,948) |
| R_C1_4_D | 2.7K | C1.4 – node D | (2570,1115,2605,1175) |
| R_D | 270 Ω | node D – ground | (2570,1215,2605,1285) |
| R_D_X | 33K | node D – node X | (2610,1065,2645,1135) |
| R_X_B1_3 | 33K | node X – B1.3 | (2650,1015,2720,1048) |
| C_B1_6_X | 0.1 MF | B1.6 wire – node X | (2605,945,2650,995) |
| C_B1_3 | 110 pF (U7) | B1.3 – ground | (2725,1145,2765,1185) |
| C_B1_4 | 47 MF, + at ground | −12 row (B1.4) – ground | (2835,1075,2895,1145) (+ mark probable) |
| R_B1_6_A1 | 5.6K | B1.6 wire – A1.6 | (2920,955,2955,1015) |
| R_A1_6_MX | 22K | A1.6 – node MX | (2920,1195,2955,1265) |
| VR_VOL | 5K POT "AUDIO VOL." | 1 and wiper: A1.6; 3: ground (a rheostat) | (3025,1165,3090,1315) |
| C_A1_14 | 47 MF, + at +12 | +12 row (A1.14) – ground | (3045,935,3105,1000) |
| C_OUT | 500 MF 16V, + at A1.8 | A1.8 – AUDIO OUT | (3130,800,3185,865) (marks probable) |
| R_A1_8 | 27 Ω (U8) | A1.8 – node Z | (3145,1075,3180,1140) |
| C_A1_8 | 0.1 MF | node Z – ground | (3135,1155,3185,1200) |

### Crash noise

| Part | Value | From – to | Box |
|---|---|---|---|
| R_QN1_B | 82K | [B2OUT_n] – QN1 B | (1580,1625,1615,1705) |
| QN1 | 2N3394 | B; C node QB; E ground | (1610,1680,1665,1740) |
| R_QN2_B | 22K | +16 rail – node QB | (1635,1435,1670,1505) |
| QN2 | 2N3394 | B node QB; C +16 rail; E node QE | (1660,1550,1720,1610) |
| R_QE | 2.2K | node QE – node V | (2660,1475,2720,1505) |
| R_V | 22K | node V – ground | (2760,1645,2790,1720) |
| C_V | 10 MF, + at V | node V – ground | (2700,1685,2750,1735) |
| R_Z1 | 6.8K | +16 rail – node K3 | (1800,1425,1835,1485) |
| R_Z2 | 6.8K | node K3 – node N | (1800,1565,1835,1625) |
| C_N | 22 MF, + at N | node N – ground | (1795,1695,1845,1735) |
| D_Z | 1N5239 (U12) zener | K (bent bar): node N; A: QN3 B | (1855,1640,1900,1680) |
| QN3 | 2N3394 | B D_Z.A; C node K3; E ground | (1920,1630,1990,1700) |
| C_K3 | 10 MF, + at K3 | node K3 – node M | (1990,1525,2040,1585) |
| R_M_J | 22K | node M – node J | (1995,1595,2035,1665) |
| C_J | 0.1 MF | node J – ground | (2275,1695,2325,1745) |
| R_J | 33K | node J – ground | (2225,1685,2260,1755) |
| R_LC_J | 22K | node LC – node J | (2225,1595,2260,1665) |
| R_LA | 2.2K | node LA – ground | (2055,1685,2090,1755) |
| C_LA_LB | .022 MF | node LA – node LB | (2090,1550,2135,1595) |
| R_LB | 22K | node LB – ground | (2140,1685,2175,1755) |
| C_LB_LC | .01 MF | node LB – node LC | (2175,1550,2220,1595) |
| C_LC_B4 | .01 MF | node LC – node B4 | (2260,1550,2305,1595) |
| R_B4 | 330K | +16 rail – node B4 | (2365,1555,2400,1625) |
| R_B4_G | 22K | node B4 – ground | (2365,1675,2400,1745) |
| QN4 | 2N3394 | B node B4; C node LA; E 470 Ω | (2400,1600,2460,1660) |
| R_QN4_C | 15K | +16 rail – node LA | (2420,1415,2455,1485) |
| R_QN4_E | 470 Ω (U13) | QN4 E – ground | (2420,1675,2455,1745) |
| C_QN4_E | 33 MF, + at E | QN4 E – ground | (2465,1685,2525,1735) |
| C_LA_B5 | 10 MF, + at LA | node LA – node B5 | (2465,1575,2515,1635) |
| R_RAIL | 470 Ω | +16 rail – node R2 | (2655,1415,2725,1450) |
| C_R2 | 47 MF 25V, + at R2 | node R2 – ground | (2465,1435,2525,1495) |
| R_B5 | 47K | node R2 – node B5 | (2535,1525,2570,1585) |
| R_B5_G | 4.7K | node B5 – ground | (2535,1675,2570,1745) |
| QN5 | 2N3394 | B node B5; C 3.3K; E 470 Ω | (2570,1600,2640,1660) |
| R_QN5_C | 3.3K | node R2 – QN5 C | (2590,1515,2625,1585) |
| R_QN5_E | 470 Ω (U13) | QN5 E – ground | (2590,1675,2625,1745) |
| C_QN5_E | 33 MF, + at E | QN5 E – ground | (2635,1685,2695,1735) |
| C_QN5_C | 10 MF, + at C | QN5 C – node P | (2630,1575,2685,1635) |
| R_P_B6 | 100K | node P – node B6 | (2690,1585,2755,1620) |
| R_B6 | 100K | node V – node B6 | (2815,1515,2855,1590) (first digit faint, probable) |
| R_B6_G | 27K | node B6 – ground | (2815,1675,2855,1745) |
| QN6 | 2N3394 | B node B6; C 4.7K; E 1K | (2850,1600,2920,1670) |
| R_QN6_C | 4.7K | node V – QN6 C | (2870,1515,2905,1590) |
| R_QN6_E | 1K | QN6 E – ground | (2870,1675,2905,1745) |
| C_QN6_E | 10 MF, + at E | QN6 E – ground | (2925,1675,2975,1735) |
| C_QN6_C | 0.1 MF | QN6 C – node MX | (2920,1525,2975,1575) |

Transistor leads: the emitter is the lead with the arrowhead, drawn at the
lower right of each circle; all six are NPN 2N3394 as printed (the arrow
is faint on QN2, (1660,1540,1780,1630), so its emitter is taken by the
same drawing position; probable).

## Analog nodes (no chip pin)

| Node | Parts | Where |
|---|---|---|
| S | D_F2_4.K, R_F2_4, R_S_F1_6, F2.4 (F2.4 is a 4016 pin) | wire x≈791 from y 958 to the 1N914, along y≈956 to the 820K; dot (859,956) for the 100K, dot (791,1169) for F2.4 |
| B2T, D1T | 555 timing nodes (R, diode anode, electrolytic, pin 6) | columns x≈955 and x≈1185 |
| T | R_C1_10_T, C_T, C_C2_11_T, R_T_C1_11 | column x≈1576, dots (1576,1101), (1576,1173) |
| D | R_C1_4_D, R_D, R_D_X | dot (2587,1202) |
| X | R_D_X, R_X_B1_3, C_B1_6_X | x≈2628, y≈1032 |
| Z | R_A1_8, C_A1_8 | x≈3160, y≈1140 |
| MX | R_A1_6_MX, C_QN6_C | column x≈2939, y 1260–1530 |
| +16 V rail | R_QN2_B, QN2.C, R_Z1, R_B4, R_QN4_C, R_RAIL | y≈1413 at x 1650 to y≈1390 at x 3250, then up x≈3239 to "+16 v" at the cut right edge (3240,690,3300,715); dots (1706), (1817), (2380), (2435), (2773); a lone dot (2997,1390) with no wire (U14) |
| QB | QN1.C, QN2.B, R_QN2_B | column x≈1650, dot (1651,1580) |
| QE | QN2.E, R_QE | y≈1510 at x 1764 to y≈1499 at x 2690; plain crossings at x 1817, 2073, 2437 |
| V | R_QE, R_V, C_V, R_B6, R_QN6_C | dot (2773,1492), T (2775,1648), dot (2830,1491) |
| K3 | R_Z1, R_Z2, QN3.C, C_K3 | dots (1817,1537), (1960,1537) |
| N | R_Z2, C_N, D_Z.K | dot (1820,1663) |
| M | C_K3, R_M_J | x≈2016 |
| J | R_M_J, C_J, R_J, R_LC_J | wire y≈1673 from x 2016 to 2298; dot read at (2241,1673) (U11); plain crossings at x 2073 and 2157 |
| LA | QN4.C, R_QN4_C, R_LA, C_LA_LB, C_LA_B5 | QN4 collector, T (2437,1527), wire y≈1530 left to x 2073, down: dot (2073,1574), 2.2K to ground (stub U15) |
| LB, LC | the ladder nodes | dots (2157,1575), (2241,1572) |
| B4 | C_LC_B4, R_B4, R_B4_G, QN4.B | x≈2380, y≈1635 |
| R2 | R_RAIL, C_R2, R_B5, R_QN5_C | wire y≈1438, dots (2548), (2605) |
| B5, P, B6 | QN5 base, the 10 MF/100K joint, QN6 base | B6: T (2832,1606) |
| −12 row | C_B1_4.2 (and B1.4) | boxed "−12" (2798,1122,2838,1160) |
| +12 row | C_A1_14.1 (and A1.14) | boxed "+12" (3012,850,3052,890) |

## What the blocks do (as far as the wiring shows)

**Score count.** RPM (sheet 10's speed voltage) reaches node S through the
1N914 and is loaded by 100K. F1 a is an integrator (0.47 MF Mylar from 6 to
5) fed by 820K from node S, plus 470K more through F2 b while HI SHFT is
high. F1 d is a comparator with hysteresis (+ input biased by 470K from +5
and 270K from its own output) watching the integrator through 100K. Its
output [SCOREOSC] closes F2 a, which feeds +5 through 47K into the
integrator's + input and reverses the ramp: a triangle/square oscillator
whose rate follows RPM and is faster in high gear (TP95 "Pulse rate varies
with C Car speed"). F3 c passes it as GTSCR (GATED SCORE PULSES, TP96) only
while TRIPP is low.

**Crash detection and timing.** A4 c NANDs R CAR, C CAR and CRSHEN (crash
enable from sheet 10): low while a robot car's video and the controlled car's
video coincide with crash enabled (TP92 "Pulses LO during crash"). Each low
pulse triggers the 555 one-shot B2 (82K, 3.3 MF: about 0.3 s). E4 inverts
B2's output to [B2OUT_n]; its falling edge triggers the second one-shot D1
(120K, 10 MF: about 1.3 s), whose output is CRASH (to sheet 2's D3.3).
F4 a = NAND(CRASH, [B2OUT_n]) leaves the sheet at the bottom right (TP93
"Drops LO during crash; returns HI when C Car is redisplayed"); F3 d =
NOR(D4, [B2OUT_n]) leaves at the bottom right too (TP94 "Pulses HI and LO
during crash"). The TP93 and TP94 leaders end on those outputs as drawn
((1250,1440,1700,2120)); with B2 low between crash pulses the notes could
fit either way, so no swap is assumed.

**Motor tone (the manual's "R-car audio" rows: C1, C2, B1, D1, A1).** C1 d
is a relaxation oscillator: its output charges node T (0.1 MF, plus 0.047 MF
in series towards C2.11) through 120K; the − input watches node T through
1.8M; the + input is set by 5.6M from +5 and 5.6M from the output. C1 c is
an integrator (0.01 MF) whose − input sums 6.8M from +5, 680K from RPM and
the two 5.6M from C2 d's pins (C2 d, control BDSHFT, shorts them while a
bad shift is signalled). C1 b is a comparator with hysteresis (470K from
+5, 220K feedback); its − input watches the integrator through 100K and
CASTOP through another 100K. Its output closes C2 c, which feeds the
integrator's + input from a node set by 470K from +5 and 47K from RPM: a
second triangle/square oscillator whose rate rises with RPM, held by
CASTOP. C1.4's square wave goes through the 2.7K/270 Ω divider to a
Sallen-Key low-pass (33K, 33K, 0.1 MF to the output, 110 pF to ground;
B1 741 as the follower) and through 5.6K to the LM380's − input.

**Crash noise.** QN3's base is driven through a reverse-connected zener
(1N5239, cathode at node N: 6.8K from QN3's collector node, 22 MF to
ground), the usual zener-noise source; QN3's collector couples (10 MF, 22K)
into node J, the bottom leg of an RC ladder (.022, .01, .01 MF; 2.2K, 22K,
22K + 33K) that runs from QN4's collector back to its base, in the shape of
a phase-shift oscillator. QN4's collector couples (10 MF) to QN5 (common
emitter, fed from the +16 V rail through 470 Ω, decoupled by 47 MF 25V),
then (10 MF, 100K) to QN6. QN6's bias (100K) and collector (4.7K) hang on
node V, which QN2 (emitter follower, 2.2K, 22K and 10 MF on node V) powers
only while QN1 is off, i.e. while [B2OUT_n] is low (B2 timing, during a
crash). QN6's collector reaches the LM380's − input through 0.1 MF and 22K.

**Mixer and output.** The LM380's − input (pin 6) sums the motor tone
(5.6K) and the crash noise (22K); the 5K pot "AUDIO VOL." from that node to
ground (wiper strapped to its top end) sets the level. The + input is
grounded; pin 14 at +12 with 47 MF; the output (pin 8) drives AUDIO OUT
through 500 MF 16V, with 27 Ω + 0.1 MF to ground (U8). Note on the drawing:
"MINIMUM OF 3 SQ. IN. HEAT SINK AREA" (marked by an asterisk at A1).

## Test points

| TP | Logic probe note (sheet top) | Attached to | Confidence |
|---|---|---|---|
| 92 | Pulses LO during crash. | A4.8 / B2.2 wire, leader end (960,1542) | certain |
| 93 | Drops LO during crash; returns HI when C Car is redisplayed. | F4.3, leader end (1557,1472) | certain |
| 94 | Pulses HI and LO during crash. | F3.13, leader (thick, near-vertical x≈1575) ends at F3.13's corner (1579,1399) | certain |
| 95 | Pulse rate varies with C Car speed. | F1.10 node, leader end (1520,1035) | certain |
| 96 | Pulse rate varies wi... (cut off at the right edge) | GTSCR, leader end at the top of its riser (704,720) | certain |

No video-probe notes on this sheet.

## Off-sheet labels and edge pins

| Label (drawn) | Netlist label | Dir | Box | Here | Join | Confidence |
|---|---|---|---|---|---|---|
| ZRIPP / TRIPP (overbar?) | TRIPP | in (chevron) | (600,690,700,730) | F3.9 | none found | unresolved (U2) |
| B?TSCR | GTSCR | out (arrow) | (700,700,775,722) | F3.10, TP96 | sheet 7 GTSCR (C11.14, TP106 "pulse rate varies with C car acceleration") | probable (U3) |
| CRASH | CRASH | out (arrow, pointing left) | (590,725,650,765) | D1.3, F4.1 | sheet 2 CRASH (D3.3, input) | probable (U3) |
| C?STOP | CASTOP | in (chevron) | (2280,680,2420,730) | R_CA_C1_3 | sheets 2, 9, 10 CASTOP | probable (U5) |
| AUDIO OUT | AUDIOOUT | out, to a circled pin cut off by the scan edge | (3150,630,3300,665) | C_OUT.2 | edge pin (number cut off) | label certain |
| +16 v | (part-only net, comment) | in (rail) | (3240,690,3300,715) | the +16 V rail | supply; ops manual harness "16 V. REG." | probable (cut off) |
| +12 (boxed, twice), −12 (boxed) | (comments) | rails | (2795,855,2835,890), (3012,850,3052,890), (2798,1122,2838,1160) | B1.7, A1.14; B1.4 | supply | certain |
| D4 | D4 | in | (475,1975,525,1995) | F3.12 | sheet 4 C4.8 | probable (U4) |
| HI SHFT | HISHFT | in | (575,2005,660,2025) | F2.5 | sheet 10 edge pin 15 | probable (U4) |
| RPM | RPM | in | (620,1975,680,1995) | D_F2_4.A, R_C1_8_RPM, R_C2_8_RPM | sheet 10 C1.5 | probable (U4) |
| BDSHFT | BDSHFT | in | (640,1945,720,1965) | C2.12 | sheet 10 D2.3 | probable (U4) |
| R CAR | RCAR | in | (680,1915,745,1945) | A4.10 | sheet 4 F6.10 | probable (U4) |
| C CAR | CCAR | in | (775,2000,835,2020) | A4.9 | sheet 8 H2.6 | probable (U4) |
| CRSHEN (drawn like CRSHSN) | CRSHEN | in | (800,1972,880,1992) | A4.11 | sheet 10 E1.5 | probable (U4) |
| (one blot) | [S6OUTL] | out (arrow left) | (2960,1800,3050,1860) | F3.13 (TP94), riser x≈3039 | unknown | unresolved (U9) |
| (one blot) | [S6OUTR] | out (arrow right) | (3080,1800,3180,1860) | F4.3 (TP93), riser x≈3094 | unknown | unresolved (U9) |

All bottom-left inputs enter at the bottom edge and run up as risers
(x ≈ 544 D4, 566 HI SHFT, 596 RPM, 625 BDSHFT, 684 R CAR, 767 C CAR, 797
CRSHEN); the top-left ones run down (x ≈ 649 CRASH, 677 TRIPP, 705 GTSCR).
All crossings among them are plain (no dot), crops (480,1180,1080,1500) and
(1050,1180,1650,1500); the only dot is the RPM row on the 1N914 riser
(792,1340). The CRASH riser has a 7 px pen skip at y 925–931 (620,890,730,970),
read as unbroken.

## Corrections to the index

- The three LM3900 sections at (1700,1130,1820,1220), (2135,980,2240,1080),
  (2460,985,2545,1080) are **C1** (b, c, d), settled: the glyph has no middle
  bar, and E1 is fully used on sheet 10.
- "CRSTOP" is read C?STOP and joined to **CASTOP** (U5).
- F2's switch at (995,1135,1065,1230) is pins 1, 2, 13 as the index says;
  it clashed with sheet 10 (U1), which the index did not see; settled by
  the review (sheet 10 moved to F2 c).
- The +16V supply is the rail of the crash-noise transistors (the index did
  not place it).
- The two "unlabelled outputs" at the bottom right are F3.13 (TP94) and
  F4.3 (TP93); each has a one-glyph label that is a blot.
- TP93 is at F4.3 and TP94 at F3.13 (the index had both near F4).
  TP96 is on GTSCR; TP92 on A4.8 / B2.2.
- The zener is 1N5239 (U12), between the 6.8K/22 MF node and QN3's base,
  not near (1890,1640) as a free part.
- The cap by the 741 read "1/0 pf" is 110 pF (U7). "2.7?" at the LM380
  output is 27 Ω (U8).
- The index's resistor list: also 15K, 4.7K (twice), 3.3K, 2.2K (twice),
  1K, 330K, 27K, 680K, 6.8M, 1.8M; transistor positions as in the parts
  table (QN1..QN6).

## Unresolved

U1. **Settled by the review: sheet 10's switch is F2 c
    (8, 9, 6), probable; this sheet's F2 a stands.** Original note: This sheet draws F2 pins 1 (I), 2 (O), 13 (C)
    clearly (985,1130,1080,1260), as does `SHEET_10.net` (F2.1 270 Ω, F2.2
    ground, F2.13 CASTOP). A crop of sheet 10's F2 (wheels-sch-p10.png
    (2740,780,2880,910)) shows the pin glyphs there as blots, the control
    digit looking like 12 or 13; if it were 12, sheet 10's switch would be
    d (11, 10, 12) and the clash would go. Not settled here; sheet 10 not
    edited. net2v fails on this until it is settled.
U2. Top-left input label (600,690,700,730): five glyphs under what may be an
    overbar; read TRIPP / ZRIPP; /IGNTN (sheet 2, five letters) is an
    alternative that would also fit the logic (score passes while it is
    low). Kept as TRIPP, joined to nothing.
U3. B?TSCR (700,700,775,722): B or G first, T S C R; netlisted as GTSCR, the spelling sheet 7 reads clearly, which the drawn note GATED SCORE PULSES supports; CRASH (590,725,650,765):
    last letter H or W. CRASH is joined to sheet 2's CRASH.
U4. Bottom labels (460,1880,900,2040): CRSHEN drawn like CRSHSN; BDSHFT's B
    like 8; R CAR's R like A; D4 like Q4/04. Joined to the existing labels.
U5. C?STOP (2280,680,2420,730): CASTOP or CRSTOP; joined to CASTOP.
U6. Score 1N914 (760,1180,830,1235): a blot; cathode read at the top from a
    bar at (785,1203). The alternative (anode at node S) would block RPM.
U7. C_B1_3 "110 pF" (2680,1110,2790,1200): alternatives "1/0 pF", ".01 MF".
U8. R_A1_8 "27 Ω" (3100,1060,3200,1140): no decimal point seen; 2.7 Ω
    is the alternative.
U9. Bottom-right outputs (2960,1800,3180,1860): one blot glyph each,
    unreadable; destinations unknown.
U10. LM380 input pin digits (2980,990,3110,1120) are blots: taken as 6 (−)
    and 2 (+) from the drawn signs and the data sheet. Ground bracket read
    [3,4,5 / 10,11,12] (probable); pin 7 not listed. Review: [3,4,5,7 / 10,11,12]
    is an alternative (the top row may hold four numbers).
U11. Node J: the 22K/33K crossing at (2241,1673) has a bulge read as a dot
    (2040,1640,2320,1710); without it the 33K would hang from the 22K only
    and node J would be just 22K + 0.1 MF.
U12. Zener number (1800,1600,1990,1720): 1N5239 or 1N5235.
U13. QN4/QN5 emitter resistors "47On" (2420,1560,2560,1740): 470 Ω or 47 Ω.
U14. A lone dot on the +16 V rail at (2997,1390), no wire on it
    (2960,1360,3040,1420).
U15. A 12 px stub down from the ladder feed wire at (2137,1533–1545)
    (1990,1480,2320,1700), ending in empty space by the ".022 MF" label.
U16. Edge pin numbers of AUDIO OUT and +16 v are cut off by the scan edge.
U17. (Review, 19 November 2026.) The R CAR riser x≈682 has a 1 px break at
    y 1557 (674,1548,694,1566): a pen skip (taken); a real break would
    leave A4.10 open.

## Netlist and net2v

`docs/trace/SHEET_06.net`: 12 chips (A1 LM380, A4 7410, B1 741, B2 555,
C1 3900, C2 4016, D1 555, E4 7404, F1 3900, F2 4016, F3 7402, F4 7400),
94 parts, `note` after every `chip`. On 19 November 2026 net2v refused the
file first for the missing LM380 type (not yet added). With the 741 and
LM380 types patched in a scratch copy only, net2v fails on U1 (F2.13 on
sheet 6 and sheet 10); with F2 a moved to free pins in that scratch copy,
every sheet passes (sheets 1-11, with sheet 7's new netlist) and GTSCR joins sheet 7's C11.14 (F3_pin10_GTSCR). Nothing in
`tests/` was written. After the review net2v, with the
741 and LM380 types now in `scripts/net2v.py`, runs clean on the real
netlists (sheets 1-11, sheet 7's file under review included), written to a
scratch directory only.
