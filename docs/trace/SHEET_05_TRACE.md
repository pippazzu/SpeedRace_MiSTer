# Sheet 5: R CAR PROGRAM

Source: Midway Wheels schematics, sheet 5. Image:
`schematics/wheels/wheels-sch-p05.png`, 3300 × 2550 pixels, 300 dpi. The
whole drawing is inside the scan (the right edge cuts only the end of the
TP88-TP91 probe notes).

**Status:** pin-level trace of every drawn symbol and wire, read on 19 November 2026 from full-resolution crops (enlarged 1.3 to
12 times, never reduced), with pixel dumps (grey < 110 `#`, < 170 `+`) at
the doubtful dots and crossings. It starts from `docs/index/sheet-05.md`
and settles its open items (see "Corrections to the index"). Reviewed the
same day by an independent reading: **no
wiring change**; one test point position corrected (TP80), the block
resistor identified as the layout's RB1 (probable), notes added. The
netlist is `docs/trace/SHEET_05.net`.

Nothing here comes from MAME, another emulator or another core. For labels
and section use, the other netlists
(`SHEET_01/02/03/04/08/09/10.net`), the chip list comments in
`rtl/wheels_game.v` and `docs/index/BOARD_LAYOUT.md` were read.

## Independent review

Reviewed in an independent second reading, without MAME or any other
emulator or core.
Source: `schematics/wheels/wheels-sch-p05.png`, the layout
(`wheels-ops-p06.png`), `docs/index/BOARD_LAYOUT.md` for the
troubleshooting lines, and, for labels and section use only, the other
netlists (`SHEET_01/02/03/04/08/09/10.net`), `docs/index/sheet-11.md` and
the chip list comments in `rtl/wheels_game.v`.

**How.** Every block in full-resolution crops at 1× to 2.5×: K5 and the
input labels (620,680,1050,1100) 2×; M11/M12 (950,780,1420,1120) 2×; the
matrix (1580,820,2110,1280) and (2080,820,2640,1280) 2×; the block
resistor (1400,770,1720,1370) 1.6×; the counter wires (1240,960,1960,1470)
1.4×; K11/H12 (2580,790,3120,1140) 2×; the bus lines (2440,1380,2980,1620)
2.5×; J7f (700,1180,1350,1620) 1.6×; groups 1-5 (860,1420,1310,2110),
(1250,1420,1710,2110), (1650,1420,2100,2110), (2040,1420,2490,2110),
(2440,1420,2960,2110) 1.8×; the bottom labels (820,2160,1730,2290) 2× and
(1730,2160,2950,2330) 1.6×; the right column (2700,1100,3200,2340) 1×.
Details at 4× to 10×: the M11 diode (990,900,1110,1000) 8×, the M12 pin
digits (1250,830,1400,1000) 6×, a matrix diode (2250,850,2320,920) 10×, the
group 2 capacitors (1420,1640,1560,1930) 4×, the group 1 F9.8 crossing
(1050,1760,1180,1840) 8×, the vertical labels rotated (740,700,840,790) 7×,
the CRY labels (620,880,780,990) 6×, ADCR (3000,2190,3160,2290) 6×, L@300 /
L@200 (2800,960,2900,1000) and (2800,1072,2900,1110) 8×.

**What was checked, and the result.**

- **Every pin against the drawing and the 74xx pinout.** 7420 K5a 4,5,1,2
  → 6. 555 M11: 2 trigger, 7 discharge, 6 threshold, 4 and 8 to +5, 5 to
  0.1 MF, 1 to ground, 3 out. 7493 M12: top 5 (+5), 10, 2, 3 (ground bus:
  corner on 10, dots on 2 and 3); 14 A and 1 B (bubbles); bottom 12 QA,
  9 QB, 8 QC, 11 QD. 74154 L11: 1-11 and 13-17 = outputs 0-15, D 20, C 21,
  B 22, A 23, G1 18, G2 19 and 12 to ground, 24 to +5. 7404: J7 1→2, 3→4,
  5→6, 9→8, 13→12, 11→10; K11 3→4, 1→2. 7400: F8 9,10→8, 13,12→11,
  1,2→3, 4,5→6; J8 4,5→6, 1,2→3, 9,10→8, 13,12→11; K8 and H8 9,10→8,
  13,12→11, 1,2→3, 4,5→6; H12 13,12→11, 2,1→3. 7410: F9 3,4,5→6,
  9,11,10→8, 2,1,13→12; H9 2,1,13→12, 3,4,5→6, 9,11,10→8; K9 and J9
  3,4,5→6, 9,11,10→8. 7402 H3 3,2→1. **All agree with the trace.**
  Symbols: NAND as AND with bubble, H3 as OR with bubble (NOR), inverters
  as triangles; no De Morgan forms.
- **Diode matrix.** Re-read diode by diode: each starts at a dot on its
  row and ends on its column; each column's top is at its highest diode,
  so no diode can belong to a neighbouring column. The trace's table (rows
  1-5 against Y0-Y15) is **exact** and agrees with TP78 (row 5 inverted),
  TP79 (row 4), TP80 (row 3 inverted) and the circle printed "61" (row 2,
  TP81's note). Polarity: triangle toward the column, bar at the column
  end (10×), drawn like the M11 1N914. Rows have dots only at diode ends.
- **Pull-ups.** Eight 15K units, left ends on a common rail that turns at
  the bottom (y≈1306) to the +5 riser, which also feeds L11.24; units 1-5
  to rows 1-5, units 6-8 stop at the outline. Agrees.
- **Row destinations.** Row 1 right to x≈2600, down, jog at y≈1422 to
  x≈2527, down to J9.3; row 2 → H12.13; row 3 → K11.3; row 4 → H12.2; row
  5 → K11.1. The row 1 riser crosses rows 2-5 and the four bus lines
  without dots. Agrees.
- **M11 network.** 100K from +5 to the node; 1 MF with + on the node and
  − to ground; dots at the pin 7 (diode) and pin 6 branches; 1N914 anode
  on the node, cathode on pin 7; the K5.6 wire crosses the riser at
  (1000,926) without a dot. Agrees. The layout prints "1N914" and "100K"
  beside the 555 at M11.
- **M12 counter.** QA → B (pin 1 loop, dot at (1280,1010)); R0(1), R0(2)
  grounded; the four nested L wires go QA → A 23, QB → B 22, QC → C 21,
  QD → D 20; QA also left along y≈1447 to ODD. Agrees.
- **K5 inputs.** HRST (x≈815, no bar), CRY4, CRY6, CRY5 (pins 5, 1, 2,
  top to bottom), crossing the barred /HSYNC riser (x≈760) without dots.
  Agrees (U1, U2 stay open).
- **Latch groups.** All five re-traced gate by gate: strobe inverters,
  S and R gates with HSYNC on the middle input, the cross-coupled pairs
  (the X's), output gates, the gap between each STB vertical (ends
  y≈1869) and its strobe riser (starts y≈1912), the group 2 capacitors
  (two 0.1 MF to ground on H9.12 and F9.12; the upper ground symbol stops
  short of the F9.12 dot; the STB wire passes under the lower one), group
  5's Q' (J8.11, dot) to H3.3, the R3 dot at (2499,1972) to H3.2, group 5's
  STB going to J9.5/J9.10 only, J9.6 to "20" along y≈1592 (no line
  between the HSYNC corner at x≈2472 and x≈2668), the K8b and H8b
  combines, F8.3 and K8.3 along y≈2055. **The latch table is exact.**
  Behaviour checked by hand: with HSYNC and STB high, P = 1 gives Q = 1,
  P = 0 gives Q = 0; otherwise it holds.
- **Bus lines.** y≈1477 from K11.2 (x≈2725), 1505 from H12.3 (x≈2921),
  1532 from K11.4 (x≈2752), 1563 from H12.11 (x≈2950), each ending at its
  group's P riser; the HSYNC bus with dots at x≈1125 (J7.10), 1293, 1686,
  2079 and corners at 899 and 2472. Agrees.
- **Score thresholds.** H12.12 ← L@300 wire → x≈3035 → ADCR 2(?), with
  TP83 on that riser; H12.1 ← L@200 wire → x≈3062 → ADCR 1, with TP82.
  Outputs H12.11 → x≈2950, H12.3 → x≈2922; the PULSATING notes point at
  those risers. Agrees.
- **Test points.** Every leader re-followed; all as the trace says except
  TP80 (correction 1).
- **Labels against the other netlists.** /HSYNC, HRST (sheets 1, 2),
  CRY4/5/6 and R3/R5/R8/R9/R12 (sheet 4), RCR3/RCR812/RCR59 (sheet 3) are
  spelled the same, so they join. ODD, ADCR1, ADCR2 and 20 have no partner
  yet (sheet 11 untraced; its index lists ODD in and /ADCAR1, /ADCAR2 out).
- **Designators and sections.** All 16 positions and types agree with
  `docs/index/BOARD_LAYOUT.md`; the troubleshooting lines for F8, F9, H9,
  J7, J8, K8, L11, M11, M12 name the R cars, H12's "no added cars". No
  section clash with the other netlists or `rtl/wheels_game.v`: H3 c, d,
  J9a, K5b and K9a (provisional, U15 there) on sheet 2; H12 b, c and K11
  c, d on sheet 9. Sheet 2's provisional K9a takes pins 1, 2, 13, 12,
  which this sheet leaves free.
- **Netlist.** Every part line (kind, value, pins), every supply tie, the
  M11 analog node and the five row nets checked against the drawing; every
  chip pin used is on exactly one wire. `scripts/net2v.py --tests-dir`
  (scratch directory) runs clean for all sheets.

**Corrections (also marked in place).**

1. TP80's leader ends on the K11.4 output wire at ≈(2730,972), between
   pin 4 and the x≈2752 riser, not on the riser (same net; test point
   table). Crop (2580,790,3120,1140) at 2×.
2. The block resistor is probably the layout's RB1 (long pack outline
   under the 7493, `wheels-ops-p06.png` (250,225,420,265)); trace and
   netlist said "not checked". Probable, not certain.
3. Added: a stray ink speck above the group 1 F9.8 wire at ≈(1093,1790),
   not a junction; the CRY 5 chevron is a closed triangle (U1); the
   L@300 label's first digit could be 3 or 1 (U5).
4. Netlist: header updated, one `note` line per chip.

No wiring, pin or label change.

**What remains open.** U1 (CRY digits), U2 (vertical labels), U3 (strobe
digits), U4 (RCR 59 blot), U5 (ADCR names, the sheet 11 join, the L@300
digit), U6 ("20" and its destination), U7 (circle printed 61 read as
TP81), U8 (TP77's "pulsed HI twice" against QA), U9 (group 2's 0.1 MF
capacitors, effect not modelled), U10 (M12 pin 10 digit reads "1N" at
6×; the ground tie agrees with the pinout), U11 (diode orientation from
blurred symbols), U12 (K9a, sheet 2). The reviewer agrees with every
reading taken.

## What the sheet does (from the wiring and the probe notes)

1. **Program clock.** K5a NANDs H RST with the three carries of the R car
   horizontal position counter (sheet 4's CRY4, CRY5, CRY6): TP75 pulses
   low "when dark bar in TP69 crosses H RST". That pulse triggers the M11
   555 monostable (about 0.1 s, TP76).
2. **Program counter.** M12 7493, a free-running 4-bit counter (QA into B,
   resets grounded) counts the falling edges of M11's pulse. QA is also the
   off-sheet output ODD ("PROGRAM COUNTER ODD", TP77).
3. **Program decoder and matrix.** L11 74154 decodes the count; Yn is low
   at count n. Five pulled-up rows, each joined by 1N914s to the columns of
   its counts, go low at the counts listed below (wired AND).
4. **Thresholds.** H12d and H12a gate rows 2 and 4 with the score inputs
   ADCR2 (L@300) and ADCR1 (L@200): from 300 (200) points the gate output
   stays high, so that car is always on ("Remains inside when score
   reaches 300 / 200").
5. **Five latch groups**, one per R car column strobe from sheet 4's H6
   (R5, R9, R12, R8, R3). Each samples its program line into a NAND
   latch only while HSYNC is high and its own strobe is active, then gates
   the strobe with the latched bit. The groups are paired into the outputs
   RCR59 (R5 + R9), RCR812 (R12 + R8) and RCR3 (R3), read by sheet 3.

## Chips and sections used

Positions checked against the layout (`wheels-ops-p06.png`, through
`docs/index/BOARD_LAYOUT.md`) and the troubleshooting tables: every
position and type below agrees (F8 7400, F9 7410, H3 7402, H8 7400, H9
7410, H12 7400, J7 7404, J8 7400, J9 7410, K5 7420, K8 7400, K9 7410, K11
7404, L11 74154, M11 555, M12 7493). The drafter's H looks like N: N3, N8,
N9 and N12 are H3, H8, H9 and H12 (no row N; the layout has these types
there).

| Chip | Type | Sections on this sheet | Sections on other sheets | Clash |
|---|---|---|---|---|
| F8 | 7400 | a (1,2→3), b (4,5→6), c (9,10→8), d (13,12→11) | none | no |
| F9 | 7410 | a (1,2,13→12), b (3,4,5→6), c (9,10,11→8) | none | no |
| H3 | 7402 | a (2,3→1) | sheet 2: c, d | no |
| H8 | 7400 | a, b, c, d | none | no |
| H9 | 7410 | a, b, c | none | no |
| H12 | 7400 | a (1,2→3), d (13,12→11) | sheet 9: b (4,5→6), c (9,10→8) | no |
| J7 | 7404 | all six (1→2, 3→4, 5→6, 9→8, 11→10, 13→12) | none | no |
| J8 | 7400 | a, b, c, d | none | no |
| J9 | 7410 | b (3,4,5→6), c (9,10,11→8) | sheet 2: a (1,2,13→12) | no |
| K5 | 7420 | a (1,2,4,5→6) | sheet 2: b (9,10,12,13→8) | no |
| K8 | 7400 | a, b, c, d | none | no |
| K9 | 7410 | b (3,4,5→6), c (9,10,11→8) | sheet 2: a (provisional, U15) | no |
| K11 | 7404 | a (1→2), b (3→4) | sheet 9: c (5→6), d (9→8) | no |
| L11 | 74154 | whole | none | no |
| M11 | 555 | whole | none | no |
| M12 | 7493 | whole | none | no |

**K9 and sheet 2's hay-bale gate.** This sheet draws K9 pins 3, 4, 5 → 6
and 9, 11, 10 → 8 only (crop (1750,1600,1870,1860), designator "K9" clear
on both symbols). It does **not** use pins 1, 2, 13, 12. So K9a is free on
sheet 5, which is consistent with sheet 2's provisional placement of its
"K3"-printed gate at K9a, but this sheet gives no evidence for or against
it (U12). The troubleshooting line for K9, "Missing boundary lines", names
a sheet 2 function and not the R cars, which mildly supports a sheet 2
gate in K9.

## Pin tables

Confidence: **c** certain, **p** probable, **u** uncertain (see the U
number).

### K5a 7420 (box (880,860,975,990)); symbol AND with bubble = NAND

| Pin | Signal | From / to | Conf. |
|---|---|---|---|
| 4 | HRST | vertical label H RST, x≈815 (U2) | p |
| 5 | CRY4 | chevron, printed CRY 4 (digit like 9) (U1) | p |
| 1 | CRY6 | chevron, printed CRY 6 / CRY 8 (U1) | p |
| 2 | CRY5 | chevron, printed CRY 5 (U1) | p |
| 6 | out | M11.2; TP75 leader on this wire | c |

The three CRY wires and the K5.4 wire cross the /HSYNC riser (x≈760)
without dots. Pin digits 4, 5, 1, 2, 6 read clearly at 5× (720,700,920,
1000); all on section a of the 7420 pinout.

### M11 555 (box (1080,880,1200,1020))

| Pin | Connection | Conf. |
|---|---|---|
| 2 (trigger) | K5.6 | c |
| 6 (threshold) | timing node: 100K to +5, 1 MF (+ on the node) to ground | c |
| 7 (discharge) | cathode of a 1N914 whose anode is on the timing node (triangle points at pin 7, bar on the pin 7 side, crop (1000,930,1100,970) at 8×) | c |
| 4 (reset), 8 (VCC) | +5 (both joined at the top to +5) | c |
| 5 (control) | 0.1 MF to ground | c |
| 1 (GND) | ground | c |
| 3 (out) | M12.14; TP76 | c |

The K5.6 wire crosses the 100K / 1 MF riser (x≈1000, y 925) with no dot
(dump (985,910,1020,945)); the dots are at the pin 7 (y≈953) and pin 6
(y≈982) branches only.

**Timing.** A monostable: when K5.6 pulses low, pin 3 goes high and the
1 MF charges through 100K until 2/3 of the supply. From 0 V that is
1.1 RC = 0.11 s. The diode keeps the capacitor from discharging below
about one diode drop plus the discharge transistor's saturation (≈0.7 V),
so each pulse starts from ≈0.7 V: t = RC·ln((5 − 0.7)/(5 − 3.33)) ≈ 0.1 s ×
0.95 ≈ 0.095 s. Either value agrees with TP76 "Pulses HI for approximately
0.1 sec". That is about 6 fields at roughly 60 Hz. Triggers during the
pulse are ignored; a trigger still low at the end of the pulse would hold
the output high (the K5 pulse is one H RST wide, so it is not).

### M12 7493 (box (1255,895,1395,990); designator "M12" clear at 7×)

| Pin | Connection | Conf. |
|---|---|---|
| 14 (A clock) | M11.3 | c |
| 1 (B clock) | QA (pin 12): the wire leaves pin 1 to the left, down to y≈1010, right to the QA riser with a dot | c |
| 2, 3 (R0) | ground (dots on the ground bus at the top) | c |
| 5 (VCC) | +5 | c |
| 10 (GND) | ground bus (digits a smudge, "1N"; 10 by the pinout) | p |
| 12 (QA) | riser x≈1279 down to y≈1449 (dot), right to L11.23 (A), left to x≈730 and down to ODD (TP77) | c |
| 9 (QB) | riser x≈1308 to y≈1420, right to L11.22 (B) | c |
| 8 (QC) | riser x≈1335 to y≈1393, right to L11.21 (C) | c |
| 11 (QD) | riser x≈1363 to y≈1364, right to L11.20 (D) | c |

Crops (1200,800,1450,1020) at 3×, (1250,1150,2150,1620) at 1.5×. The
four L-shaped wires nest without crossing. So the count is
D C B A = QD QC QB QA, a plain binary 0-15 counter that advances on each
falling edge of M11's output (the end of each 0.1 s pulse). There is no
reset: the program runs free from power-up.

### L11 74154 (box (1635,1150,2570,1265))

Inside labels 0-15 under OUTPUTS, pin digits 1-11 and 13-17 above them
(13 is drawn like 19); D 20, C 21, B 22, A 23 below; G1 18, G2 19 and pin
12 joined to ground; pin 24 to +5 (the +5 riser at x≈1617 also feeds the
block resistor's common rail). All agree with the 74154 pinout. **c**.

### The diode matrix (box (1560,830,2620,1260))

Crops (1600,830,2120,1200) and (2080,830,2620,1200) at 2×; one diode at
8× (1750,850,1810,920). Every diode starts at a dot on its row and runs
down to the right to a dot on its column; the triangle points to the
column (cathode on the 74154 output), which is the only orientation that
works (a low output pulls the row low). Rows have no dots where they cross
columns other than the diode ends.

| Row | y | Pull-up | Diodes on L11 outputs (pins) | Row goes to | Probe note |
|---|---|---|---|---|---|
| 1 | 857 | RB unit 1 | Y2 (3), Y9 (10), Y11 (13) | right to x≈2600, down, jog left at y≈1423 to x≈2527, down to J9.3 | none; TP90 (on R3) gives the complement 0,1,3,4,5,6,7,8,10,... |
| 2 | 913 | RB unit 2 | Y0 (1), Y2 (3), Y8 (9), Y15 (17) | H12.13 | circle printed "61": "Drops LO ... 0, 2, 8 or 15" = TP81 |
| 3 | 970 | RB unit 3 | Y1 (2), Y3 (4), Y5 (6), Y6 (7), Y11 (13), Y13 (15) | K11.3 | TP80 on K11.4: "Rises HI ... 1, 3, 5, 6, 11 or 13" |
| 4 | 1027 | RB unit 4 | Y1, Y2, Y4, Y5, Y7, Y9, Y10, Y12, Y14 (pins 2,3,5,6,8,10,11,14,16) | H12.2 | TP79: "Drops LO ... 1, 2, 4, 5, 7, 9, 10, 12 or 14" |
| 5 | 1083 | RB unit 5 | Y6 (7), Y11 (13), Y13 (15) | K11.1 | TP78 on K11.2: "Rises HI ... 6, 11 or 13" |

All 16 outputs are used. Per column (count): 0: row 2; 1: rows 3, 4; 2:
rows 1, 2, 4; 3: row 3; 4: row 4; 5: rows 3, 4; 6: rows 3, 5; 7: row 4;
8: row 2; 9: rows 1, 4; 10: row 4; 11: rows 1, 3, 5; 12: row 4; 13: rows
3, 5; 14: row 4; 15: row 2. Every row with a probe note agrees exactly.

**Block resistor** (note "BLOCK RESISTOR 8 - 15K 5%"; crop (1430,800,
1700,1360) at 1.6×): eight units in one outline; their left ends join a
common rail (dots) that runs down to y≈1306 and right to the +5 riser.
Units 1-5 feed rows 1-5; units 6-8 end at the outline with nothing
attached (unused). *Review:* the layout prints a long
resistor-pack outline "RB1" under the 7493 at M12 (`wheels-ops-p06.png`
(250,225,420,265)), next to "1N914 / 100K" under the 555; this block is
probably RB1 (probable: the layout gives no value or unit count).

### Row buffers and thresholds: K11, H12 (crop (2560,840,3100,1130) at 2.2×)

| Gate | Inputs | Output | Conf. |
|---|---|---|---|
| K11b 7404 | 3 = row 3 | 4: down x≈2752 to y≈1532, left (bus line 1532) to K9.3; TP80 | c |
| K11a 7404 | 1 = row 5 | 2: down x≈2725 to y≈1477, left (bus line 1477) to F9.3; TP78 | c |
| H12d 7400 ("N12") | 13 = row 2, 12 = ADCR2 (named wire L@300) | 11: right, down x≈2950 to y≈1563, left (bus line 1563) to H9.3 | c (u for the label, U5) |
| H12a 7400 ("N12") | 2 = row 4, 1 = ADCR1 (named wire L@200) | 3: down x≈2922 to y≈1505, left (bus line 1505) to H9.2 | c (u for the label, U5) |

Crossings without dots: the K11.4 riser over row 4 (2752,1027); the H12
output risers over the L@300 and L@200 wires; row 1's riser (x≈2600, then
x≈2527) over rows 2-5 and bus lines 1477-1563 (dumps at (2527,1477),
(2527,1505), (2527,1532), (2527,1563), (2752,1505): no dots). Notes by the
outputs: "PULSATING = 0 - 299, H = 300+" (arrow to H12.11) and
"PULSATING 0 - 199, H = 200+" (arrow to H12.3).

The L@200 wire runs right to x≈3062 and down to the chevron ADCR 1; the
L@300 wire to x≈3035 and down to ADCR 2(3). TP82 ("Drops LO when the score
counter reaches a count of 200") is on the x≈3062 riser and TP83 (300) on
the x≈3035 riser, so ADCR1 / L@200 is low from 200 points and ADCR2 /
L@300 from 300 points. The "O" of LO is a filled dot, as in sheet 11's
L@200.

So:
- H12.3 = NAND(row 4, ADCR1): high at counts 1, 2, 4, 5, 7, 9, 10, 12,
  14 while the score is under 200, high always from 200.
- H12.11 = NAND(row 2, ADCR2): high at counts 0, 2, 8, 15 under 300,
  high always from 300.

### J7f: HSYNC (crop (600,650,1700,1350))

J7 pin 11 ← /HSYNC (vertical label, x≈760, overline seen, U2); pin 10 →
right to x≈1125, down to the dot at (1125,1588) on the HSYNC bus, which
runs from a corner at x≈899 (down to F9.4/F9.11) right to a corner at
x≈2472 (down to J9.4/J9.11), with dots at x≈1125, 1293, 1685 and 2079
where the risers of groups 2-4 and J7.10 join it. Its riser crosses the QA/ODD
line (1124,1448) and the 1477 line without dots (dumps). It feeds the
middle input of both 7410 gates of every group:
F9.4, F9.11, H9.1, F9.1, K9.4, K9.11, H9.4, H9.11, J9.4, J9.11. **c**.

### The five latch groups

All five have the same core (crops at 1.7-1.8×: group 1 (880,1430,1300,
2080), group 2 (1270,1430,1720,2100), group 3 (1660,1430,2110,2100),
group 4 (2060,1430,2510,2100), group 5 (2460,1430,3150,2100) and
(2640,1620,2880,2000) at 3×):

- an inverter makes STB = NOT Rn (Rn is H6's active-low column strobe);
- gate S = NAND(P, HSYNC, STB) (P = the group's program line);
- gate R = NAND(S, HSYNC, STB);
- a cross-coupled NAND pair: Q = NAND(S, Q'), Q' = NAND(R, Q);
- while HSYNC and STB are both high, P = 1 gives S = 0, R = 1, so Q = 1,
  Q' = 0; P = 0 gives Q = 0, Q' = 1. Otherwise S = R = 1 and the latch
  holds. Q is P sampled during HSYNC with the strobe active.
- output gate: NAND(STB, Q), low while the strobe is active and the car
  is on (groups 1-4); group 5 instead uses NOR(Q', R3).

| Group | Strobe in | P (program line) | Inverter | S, R gates | Latch (Q, Q') | Output gate |
|---|---|---|---|---|---|---|
| 1 | R5 → J7.1 | K11.2 = NOT row 5 (6, 11, 13) | J7a 1→2 | F9b 3=P, 4=HS, 5=STB → 6; F9c 9=F9.6, 11=HS, 10=STB → 8 | F8c 9=F9.6, 10=F8.11 → 8 (Q); F8d 13=F9.8, 12=F8.8 → 11 | F8a 1=STB, 2=F8.8 → 3 → K8.5 |
| 2 | R9 → J7.5 | H12.3 (row 4, all from 200) | J7c 5→6 | H9a 2=P, 1=HS, 13=STB → 12; F9a 2=H9.12, 1=HS, 13=STB → 12 | J8b 4=H9.12, 5=F8.6 → 6 (Q); F8b 4=F9.12, 5=J8.6 → 6 | J8a 1=STB, 2=J8.6 → 3 → K8.4 |
| 3 | R12 → J7.9 | K11.4 = NOT row 3 (1, 3, 5, 6, 11, 13) | J7d 9→8 | K9b 3=P, 4=HS, 5=STB → 6; K9c 9=K9.6, 11=HS, 10=STB → 8 | K8c 9=K9.6, 10=K8.11 → 8 (Q); K8d 13=K9.8, 12=K8.8 → 11 | K8a 1=STB, 2=K8.8 → 3 → H8.5 |
| 4 | R8 → J7.3 | H12.11 (row 2, all from 300) | J7b 3→4 | H9b 3=P, 4=HS, 5=STB → 6; H9c 9=H9.6, 11=HS, 10=STB → 8 | H8c 9=H9.6, 10=H8.11 → 8 (Q); H8d 13=H9.8, 12=H8.8 → 11 | H8a 1=STB, 2=H8.8 → 3 → H8.4 |
| 5 | R3 → J7.13 and H3.2 | row 1 directly (high except at 2, 9, 11) | J7e 13→12 | J9b 3=P, 4=HS, 5=STB → 6; J9c 9=J9.6, 11=HS, 10=STB → 8 | J8c 9=J9.6, 10=J8.11 → 8 (Q); J8d 13=J9.8, 12=J8.8 → 11 (Q') | H3a NOR 3=J8.11, 2=R3 → 1 = RCR3 |

Combining gates: K8b 4 = J8.3 (group 2), 5 = F8.3 (group 1) → 6 =
**RCR59** (TP86); H8b 4 = H8.3 (group 4), 5 = K8.3 (group 3) → 6 =
**RCR812** (TP89). Each is high while either car column is on: TP86
"Combination of TP84 and TP85 with light horizontally moving vertical
columns over cars", logic "LO and pulsing". RCR3 = NOR(Q', R3) is high
while R3 is active and the car is on (TP91 "Same as TP90 except ..." cut).

Details and checks:
- In each group the STB wire leaves the inverter, goes to a dot, up the
  left side to the 7410 pins 5/10 (13/13 in group 2) and on to the output
  gate's first input. The R input wire (x≈927, 1320, 1714, 2106, 2498)
  runs from the chevron up to the inverter input only; in group 1 the gap
  between the STB wire's corner (927,1870) and the R5 riser's corner
  (927,1912) was checked (dump (915,1860,945,1920)): separate wires. In
  group 5 the R3 riser has a dot at y≈1971 that branches to H3.2.
- *Review:* in group 1 a small ink speck sits just above the F9.8 → F8.13
  wire at ≈(1093,1790) (crop (1050,1760,1180,1840) at 8×); it is off the
  line and is not a junction. The wire crosses the Q riser (x≈1124)
  without a dot; the dot below it is the F8.12 branch.
- F8.3 → K8.5 and K8.3 → H8.5 run along y≈2055 and cross the R9 and R8
  risers without dots (dumps (1305,2045,1335,2066), (2092,2045,2122,
  2066)).
- The latch cross-overs are drawn as an X between the two NANDs; in every
  group the upper NAND's output (Q) goes down the right, across, and down
  the left to the lower NAND's second input and (groups 1-4) on to the
  output gate's second input; the lower NAND's output (Q') goes up and
  across to the upper NAND's second input. In group 5 Q' (J8.11, dot on
  its output) also goes down to H3.3, and Q (J8.8) goes only to J8.12.
- Group 2 has two 0.1 MF capacitors to ground, one on the H9.12 (S) wire
  and one on the F9.12 (R) wire (crop (1440,1640,1560,1930) at 4×), and
  the J7.6 wire passes under the lower one without touching it. The other
  groups have none. Purpose not drawn (U9).
- Group 5's S (J9.6) also goes up to y≈1592 and right to x≈2921, then
  down to the output **20** (dump region (2400,1540,2960,1700) at 2.2×:
  the HSYNC bus ends at x≈2472 turning down; the 1592 wire starts at the
  J9.6 riser x≈2668; separate). U6.
- The bus lines and their sources (crop (2100,1150,3150,1620) at 1.3×):
  1449 = QA (ODD), 1477 = K11.2, 1505 = H12.3, 1532 = K11.4, 1563 =
  H12.11, 1588/1592 = HSYNC. Each group's P riser starts at a corner on
  its own line (F9.3 at 1477, H9.2 at 1505, K9.3 at 1532, H9.3 at 1563)
  and crosses HSYNC without a dot (dumps at (955,1588), (1349,1588),
  (1741,1588), (2135,1588)).

Pin checks against the pinouts: every 7400 pin set above is a real gate
(1,2→3; 4,5→6; 9,10→8; 12,13→11); every 7410 set (1,2,13→12; 3,4,5→6;
9,10,11→8); 7402 H3 2,3→1; 7404 J7 all six, K11 1→2 and 3→4. Gate
symbols are drawn as AND with bubble (7400, 7410, 7420), OR with bubble
(7402), triangles (7404); no De Morgan forms.

## Test points

| TP | Logic probe | Video probe | Attached to | Agrees with the trace |
|---|---|---|---|---|
| 75 | HI pulsing LO when dark bar in TP69 crosses H RST. | | K5.6 / M11.2 wire | yes (TP69 = sheet 4's NAND of CRY4, CRY5, CRY6) |
| 76 | Pulses HI for approximately 0.1 sec. when TP75 pulses LO. | | M11.3 / M12.14 wire | yes (0.095-0.11 s) |
| 77 | Changes state when TP76 has pulsed HI twice. | | ODD riser x≈730 (M12 QA) | see U8 |
| 78 | Rises HI when the program counter reaches 6, 11 or 13. | | K11.2 riser x≈2725 | yes (row 5 inverted) |
| 79 | Drops LO when the program counter reaches 1, 2, 4, 5, 7, 9, 10, 12 or 14. | | row 4 near H12.2 | yes |
| 80 | Rises HI when the program counter reaches 1, 3, 5, 6, 11 or 13. | | K11.4 output wire at ≈(2730,972), between pin 4 and the x≈2752 riser (review: the trace had "riser x≈2752"; same net) | yes (row 3 inverted) |
| 81 (printed "61") | Drops LO when the program counter reaches 0, 2, 8 or 15. | | row 2 near H12.13 (circle (2630,820,2730,880)) | yes (U7) |
| 82 | Drops LO when the score counter reaches a count of 200. | | ADCR1 / L@200 riser x≈3062 | yes |
| 83 | Drops LO when the score counter reaches a count of 300. | | ADCR2 / L@300 riser x≈3035 | yes |
| 84 | HI and pulsing. | Dark column with a car image when the counter reaches 6, 11 or 13. | R5 riser x≈927 | yes (group 1) |
| 85 | HI and pulsing. | ... 1, 2, 4, 5, 7, 9, 10, 12 or 14. Remains inside when score reaches 200. | R9 riser x≈1320 | yes (group 2) |
| 86 | LO and pulsing. | Combination of TP84 and TP85 with light columns over cars. | RCR59 (K8.6) | yes |
| 87 | HI and pulsing. | ... 1, 3, 5, 6, 11 or 13. | R12 riser x≈1714 | yes (group 3) |
| 88 | HI and pulsing. | ... 0, 2, 8 or 15. Remain[s ...] reaches 300. (cut) | R8 riser x≈2106 | yes (group 4) |
| 89 | LO and pulsing. | Combination of T[P87 and TP88 ...] (cut) | RCR812 (H8.6) | yes |
| 90 | HI and pulsing. | Dark ... columns ... when [the counter] reaches 0, 1, 3, 4, 5, 6, 7, 8, 10 [...] (cut) | R3 riser x≈2498 | yes (row 1's complement) |
| 91 | LO and pulsing. | Same as TP90 excep[t ...] (cut) | RCR3 (H3.1) | consistent |

The "dark column ... when the program counter reaches n" of TP84-TP90 is
the strobe's column on the screen and its car; it describes the strobe
with the car latched in, so the notes on the input wires describe the
group's output. Read literally (the inputs are the raw H6 strobes) they
would be always present; the trace follows the wiring.

## Off-sheet labels

| Label (netlist) | Printed | Dir. | Pins here | Join | Conf. |
|---|---|---|---|---|---|
| /HSYNC | /H SYNC (vertical) | in | J7.11 | sheet 1 M5.8 | p (U2) |
| HRST | H RST (vertical) | in | K5.4 | sheet 1 K7.6 | p (U2) |
| CRY4 | CRY 4 (like 9) | in | K5.5 | sheet 4 F5.15 | p (U1) |
| CRY6 | CRY 6 / 8 | in | K5.1 | sheet 4 E5.3 | p (U1) |
| CRY5 | CRY 5 | in | K5.2 | sheet 4 H5.15 | p (U1) |
| R5 | A5-like | in | J7.1 | sheet 4 H6.6 | p (U3) |
| R9 | A9-like | in | J7.5 | sheet 4 H6.10 | p (U3) |
| R12 | A12-like | in | J7.9 | sheet 4 H6.14 | p (U3) |
| R8 | A8-like | in | J7.3 | sheet 4 H6.9 | p (U3) |
| R3 | A3-like | in | J7.13, H3.2 | sheet 4 H6.4 | p (U3) |
| ADCR1 | ADCR 1 (+ named wire L@200) | in | H12.1 | probably sheet 11 /ADCAR1 | u (U5) |
| ADCR2 | ADCR 2? (+ named wire L@300) | in | H12.12 | probably sheet 11 /ADCAR2 | u (U5) |
| ODD | ODD, note PROGRAM COUNTER ODD | out (filled arrow) | M12.12 | sheet 11 ODD (in) | c |
| RCR59 | RCR + blot | out | K8.6 | sheet 3 D7.4 | p (U4) |
| RCR812 | ACR 812 | out | H8.6 | sheet 3 A8.9 | p |
| RCR3 | ACR 3 | out | H3.1 | sheet 3 D7.1 | p |
| 20 | 20 / 2D / ZO | out | J9.6 | unknown | u (U6) |

## Corrections to the index (`docs/index/sheet-05.md`)

- The rows' destinations: row 2 → H12.13, row 4 → H12.2, row 3 → K11.3,
  row 5 → K11.1, row 1 → J9.3 directly. The index put TP80 at K11.4
  (right) and TP78/TP79 "approx"; settled above.
- K11's two inverters are 3→4 on row 3 and 1→2 on row 5 (the index gave
  the pins but not the rows).
- "Two 0.1 uF caps to ground on H9/F9 outputs": confirmed, on H9.12 and
  F9.12 (group 2 only).
- Group 2's second 7410 is F9a (pins 2, 1, 13 → 12), so F9 is used
  completely on this sheet; group 2's latch is split over J8b and F8b.
- Group 5's latch output used is J8.11 (Q'), not J8.8, and the H3 NOR's
  pins are 3 = J8.11, 2 = R3.
- "20" is the S output of group 5 (J9.6), not a separate signal.
- LO 200 / LO 300 are printed L@200 / L@300 (filled O) and are named
  wires on the ADCR 1 / ADCR 2 inputs, not separate off-sheet signals.
- M12: the designator is clear (M12), not uncertain; pins 2, 3, 10 to
  ground, 5 to +5, 1 to QA.
- The block resistor uses 5 of its 8 units (as the index said); the
  common rail is +5.
- 74154 pin 12 (GND) is drawn tied to ground with G1 and G2.

## Unresolved

- **U1** K5 inputs (620,880,780,980): CRY 4's digit is drawn like 9
  (as on sheet 4, U5 there); CRY 6 could be CRY 8; CRY 5 could be CRY 8.
  Taken as CRY4, CRY6, CRY5, the three carries of sheet 4 that its H11
  NAND (TP69, LOAD_n) also takes, which TP75 names. Alternatives: CRY9,
  CRY8. *Review:* the CRY 5 chevron is drawn as a closed triangle, the
  other two as open arrows ((620,880,780,990) at 6×); taken as a drafting
  variation, not a different kind of signal.
- **U2** the vertical labels (740,700,840,790): /H SYNC has a bar but
  blurred letters; H RST shows no bar. Taken as /HSYNC (sheet 1 M5.8) and
  HRST (sheet 1 K7.6, active high at the end of the line). Alternative
  for the second: /H RST (sheet 1 K7.5); TP75's "crosses H RST" supports
  the plain one.
- **U3** the five strobe labels R5 (840,2180,940,2230), R9 (1240,2210,
  1330,2250), R12 (1650,2245,1720,2275), R8 (2040,2275,2095,2300), R3
  (2445,2300,2500,2325): first letter drawn like A, digits are blots.
  Taken as sheet 4's R5, R9, R12, R8, R3 (same set; output names RCR 59,
  RCR 812, RCR 3 pair them so). Alternatives per digit: R6, R0/R8, R1.
- **U4** the RCR 59 label (1560,2180,1680,2230) is "RCR" + an ink blot.
  Taken as RCR59 by function and by sheet 3's input.
- **U5** ADCR 1 / ADCR 2 (3020,2210,3150,2280): the second label's last
  glyph is wide and smudged (2, 23 or 2B; the index read 23); a black band
  across the letter tops may be an overline. Names ADCR1, ADCR2 are
  provisional (NET_ADCR1, NET_ADCR2 in the reference). *Review:* the
  named-wire label on the ADCR2 wire reads "L", a filled O drawn like P,
  then three glyphs of which the first could be 3 or 1 ((2800,960,2900,
  1000) at 8×); the one on the ADCR1 wire reads L@200 more cleanly
  ((2800,1072,2900,1110)). TP83 (300) on the same riser supports L@300;
  sheet 11's index has the same 300/500 doubt. Probably sheet 11's
  /ADCAR1 and /ADCAR2 ("ADD CARS"); active low here (TP82, TP83). Which
  of sheet 11's L@200 / L@300 named wires is the same wire is for the
  sheet 11 trace.
- **U6** the output "20" (2860,2270,2930,2310) on J9.6: glyphs 2/Z and
  0/D. No input "20" on any traced sheet; sheet 3's input "10" is printed
  in a different, clean hand. Destination unknown.
- **U7** the circle printed "61" (2630,820,2730,880): its leader ends on
  row 2 at (2658,913), and TP81's note (0, 2, 8, 15) is exactly row 2;
  no "81" is printed anywhere; sheet 3 has its own TP61. Read as TP81, a
  drafting slip (uncertain only because the print says 61).
- **U8** TP77 "Changes state when TP76 has pulsed HI twice" sits on the
  ODD riser, which is QA (dot at (1279,1449) on the M12 pin 12 riser).
  QA changes state after every TP76 pulse; the note fits QB, or QA if it
  means a full cycle (high and low) every two pulses. The wiring (QA →
  ODD, QA → B clock, QA → L11 A) is clear; the note is ambiguous.
- **U9** the two 0.1 MF capacitors on group 2's S and R wires (H9.12,
  F9.12) appear on group 2 only. With TTL outputs they slow the edges
  (an RC of the output resistance); their effect on timing is not
  modelled. Not a reading doubt; listed so the module review sees it.
- **U10** M12 pin 10's digit is a smudge (1255,895,1395,990); 10 by the
  7493 pinout (GND), and it is wired to the ground bus.
- **U11** the matrix diode orientation is read from blurred symbols (one
  checked at 8× (1750,850,1810,920)); the electrical sense (anode on the
  pulled-up row) is the only one that works with active-low 74154
  outputs.
- **U12** K9: this sheet uses K9b and K9c (pins 3,4,5,6,9,10,11,8) only.
  Sheet 2's hay-bale gate, printed K3 and provisionally placed at K9a
  (sheet 2 netlist U15), does not clash; this sheet neither confirms nor
  rules out that placement.

## Notes for the module

- The program advances once per M11 pulse, about 0.1 s after each K5
  trigger; the trigger is once per pass of the R car position counter's
  carries through H RST (TP69 bar). The 555 is the timing stand-in of the
  reference (pin 6 analog input).
- Row polarity: rows are low at their counts; P for groups 1 and 3 is
  inverted (K11), for groups 2 and 4 it is the NAND with the score input,
  for group 5 it is the raw row 1 with the latch's other output and a NOR.
- The latches change only during HSYNC while their strobe is active, so a
  car never appears or vanishes in the middle of a line.

## Effect on other sheets

- Sheet 3's references to `NET_RCR3`, `NET_RCR812`, `NET_RCR59` become
  `H3_pin1_RCR3`, `H8_pin6_RCR812`, `K8_pin6_RCR59` in
  `tests/sheet_03_reference.v`; the hand-written `rtl/wheels_rcar_v.v`
  (ports lines 76-78, uses 162-164) and `tests/tb_sheet_03.v` still use the
  NET_ names and need renaming when this sheet is committed.
- No label on another sheet changes driver otherwise; CRY4/5/6, R3-R12,
  HRST and /HSYNC resolve to their existing drivers.
