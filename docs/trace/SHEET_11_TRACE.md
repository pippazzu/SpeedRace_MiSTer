# Sheet 11: EXTENDED PLAY & ADDED CARS, and the edge connector

Source: Midway Wheels schematics, sheet 11. Image:
`schematics/wheels/wheels-sch-p11.png`, 3300 × 2550 pixels, 300 dpi. The
whole drawing is inside the scan. The left half is the logic (a dashed box
titled EXTENDED PLAY & ADDED CARS, (580,550,1560,1960), with the
off-sheet labels outside it); the right half is the edge connector and cabinet wiring.

**Status:** pin-level trace of every drawn symbol and wire, read on 19 November 2026 from full-resolution crops enlarged 2 to 7
times (never reduced). It starts from `docs/index/sheet-11.md` and settles
its open items (see "Corrections to the index"). Reviewed the same day by
an independent reading: **no wiring change**;
coordinates and descriptions corrected (marked "Review:" in place), one
observation added (U16). The netlist is `docs/trace/SHEET_11.net`.

Nothing here comes from MAME, another emulator or another core. For labels
and section use, the other netlists
(`SHEET_01/02/03/04/05/08/09/10.net`), their traces (edge pins only),
`docs/index/sheet-07.md` (sections of C12 and E12 on sheet 7),
`docs/index/BOARD_LAYOUT.md` (layout and troubleshooting-table readings)
and `docs/index/OPS_MANUAL.md` were read; the manual's extended-play table
was re-read on the page (ops p02).

All boxes are `(x0,y0,x1,y1)` page pixels of `wheels-sch-p11.png`.

## Independent review

Reviewed in an independent second reading, without MAME or any other
emulator or core. Source: `schematics/wheels/wheels-sch-p11.png`; the layout
(`wheels-ops-p06.png`), the troubleshooting table page p10 and the
manual's switch table (ops p02) on the page; for labels, edge pins and
section use only, `SHEET_02/05/08/09/10.net`, the sheet 5 and sheet 9
traces and `docs/index/sheet-07.md`.

**How.** Full-resolution crops, enlarged 1.5× to 10× (never reduced): the
input labels (540,395,820,500) 4×; A12 (730,770,960,990) 4×; the output
risers and their dots (930,780,1080,1060) 4×; the DIP switch and pull-up
(1050,660,1310,1010) 3×; the output labels (1280,400,1620,470) 4×; D12a
(940,1030,1180,1240), D12b (940,1230,1180,1440), C12a (940,1430,1180,1630)
3×; D12b's top right corner (1130,1250,1170,1290) 10×; E12 and the
crossings (1150,1120,1520,1440) 2.5×, (1160,1500,1330,1560) 4×; the
bottom labels (1080,1980,1500,2070) 3.5×, /ADCAR1 (1215,1990,1300,2025)
and /ADCAR2 (1370,2020,1475,2055) 8×, thresholded 10×; L@200 / L@300
(1230,1490,1490,1550) 5×; the stray marks (560,720,780,800) 5×; the edge
connector (2350,700,2970,1140), (2350,1120,2970,1560), (2350,1540,2970,1980)
1.6×; the power supply (2720,720,2960,930) 4×; the switches
(2500,1300,2800,1420) and (2500,1400,2800,1580) 4×; the +12 / +5 REG /
meter corner (2770,1050,2900,1270) 4×; the speaker (2610,1570,2700,1630)
8×; the coin meter and diode (2640,1840,2800,1940) 5×; an ink profile of
the meter riser (x 2838-2856, y 1060-1870). The rest of the page (below
y 2040 and the title strip) has no drawing.

**What was checked, and the result.**

- **A12 7445.** Inputs: SA (first label) → A pin 15, second label → B
  pin 14, SC → C pin 13, SD → D pin 12 (pin number under the blot); the
  riser order (x≈637, 665, 707, 735) and the row order agree. Outputs:
  printed 2-7 inside, pins 3, 4, 5, 6, 7, 9 outside, as the 7445 pinout
  (output 2 = pin 3 … output 7 = pin 9). The three dots are on the right
  rows: x≈971 on pin 3, x≈1028 on pin 4, x≈1000 on pin 5; each riser
  crosses the lower rows without a dot. **Agrees.**
- **B12 and the 5.6K.** Positions 2-7 take pins 3, 4, 5, 6, 7, 9 on the
  left; right contacts on the common x≈1210 with dots at positions 2-6 and
  a corner at 7; positions 1 and 8 are stubs inside the box on both sides.
  The 5.6K runs from the "+5" dot to the position 2 dot, from which the
  /ST XPLY wire leaves (overlined, filled arrowhead out, note "SET XTRA
  PLAY"). **Agrees.**
- **74107 halves.** C12a: J 1 (+5), CK 12 (bubble) from output 2, K 4
  (ground), CLR 13 (bubble), /Q 2 out, Q 3 not drawn. D12a: the same pins,
  CK from output 3, /Q 2 → E12.2. D12b: J 8, CK 9 from output 4, K 11, CLR
  10, Q 5 → E12.5, /Q 6 not drawn. Every pin number is printed and fits
  the 74107 pinout. **Agrees.** Review addition: the small circle at the
  top right of D12b (1140,1260,1160,1280) is the letter Q, drawn like the
  "Q" of D12a and C12a, not an inversion bubble: pin 5 is Q by the
  pinout.
- **CLR wiring and the /START row.** Dots at (1024,1411) and (1123,1411)
  are drawn (D12b crop at 3×); the x≈1024 line runs up to D12a.13 and down
  to C12a.13; the clock riser of D12a at x≈1026 ends at its corner
  (y≈1115) above the CLR piece's corner (y≈1215). The row crosses the ODD
  riser (x≈1192) and the /ADCAR2 riser (x≈1476) without dots. **Agrees.**
- **E12 7402.** Both symbols are OR with an output bubble (NOR), "E12
  7402" inside: a = 2, 3 → 1; b = 6, 5 → 4, as the 7402 pinout. ODD
  enters pin 3 from below; D12b Q (y≈1284) and C12a /Q (y≈1539) cross the
  ODD riser without dots. **Agrees.**
- **Sections against sheet 7.** `docs/index/sheet-07.md` gives C12's
  other half as pins 8, 9, 11, 10, 6 (TP108) and E12's gate as 9, 8 → 10.
  Here C12 uses a (1, 12, 4, 13, 2) and E12 uses a and b. **No clash.**
  The sheet 7 netlist being written in parallel (`SHEET_07.net`, not yet
  reviewed, read on 19 November 2026) agrees: C12 pins 6, 8-11, E12 pins
  8, 9, 10; SA-SD driven by A11 pins 12, 9, 8, 11 (QA-QD), with the same
  doubled "SA" print for SB on its side (its U11), which supports U1 here;
  /START also clears C12b there. net2v runs clean with it.
- **Logic.** Re-derived from the wiring (below in "What the sheet does"):
  /ADCAR1 low from 200; /ADCAR2 high below 300, = ODD from 300 to 399,
  low from 400. **Agrees.**
- **Edge connector.** Every circled number and label re-read: 10, 22, 7,
  1, 21, 2, 24, 6, 11, 23, 17, 18, 16, 15, 19, 4, 5, 12, 8, 9, 14, 13, 3,
  20, labels as in the table. Every cabinet connection re-traced. The edge
  pins named on other netlists agree: EC4 /START (sheet 9), pin 5 /COIN
  (sheet 9), pins 8, 9, 13, 14 the lamp collectors and pin 10 the
  +PULS. D.C. emitter rail (sheet 9), pin 2 SCR.K G.O. RELEASE (sheet 9),
  pin 19 /TLT (sheet 9 trace), EC15 HISHFT, EC16 LOSHFT, EC18 ACCELERATOR,
  pin 11 RPM, pins 7 and 17 (sheet 10), pin 23 STEER (sheet 8), the
  circled 20 VIDEO OUT (sheet 2). **No disagreement.**
- **Part lines.** Kinds, values and pins agree with the drawing; the
  lamps, speaker, tachometer, power supply and monitor are described in
  the netlist header and not declared (no part kind). COIN_METER is
  declared as kind L, the nearest kind for its coil, so that the 1N4004
  across it has two nets; that is a modelling choice, stated in the
  netlist, not a reading.
- **Designators and types.** Layout (p06, column 12, crop
  (200,1430,420,2400) at 1×): E12 7402, D12 74107, C12 74107, B12 "SW1",
  A12 7445. **Agrees.** Table p10, row (100,2440,2500,2620) at 1.5×: it
  prints **"E-12 74192 Fails to add extra R-car 300 score"**. The symptom
  is this sheet's E12 (the 300 phase of /ADCAR2); the type is that of the
  row just above, "E-11 74192 No 10-90 …" (300,2380,1300,2460), so the
  table's 74192 is most likely a copy slip. The drawing (twice "7402") and
  the layout settle E12 as a 7402.

**Corrections (marked "Review:" in the body; none changes a wire).**

1. Power supply: the three labelled terminals on its left (+PUL. D.C.,
   +16V, −12V) are supplies from the power supply to the board, not
   inputs of the supply.
2. U8: the gaps in the coin meter riser x≈2845, measured by ink profile,
   are at y 1310-1319, 1334-1358, 1486-1490 and 1648-1651 (the trace gave
   1290-1300, 1332-1358, 1484-1492 and missed the fourth); x≈2845 has no
   ink between the +12V corner (2846,1075) and the corner (2846,1244), so
   the meter is not on +12V.
3. U10: the dashed COIN SW common runs at y≈1525, not 1515 (the G.O.
   RELEASE wire runs at y≈1515 above it); the G.O. RELEASE wire
   (2537..2645,1515) is itself drawn broken, so a broken line here can be
   pen work and is weaker evidence for a mechanical link.
4. The switch symbols carry a lug dot on each pin line at x≈2607 and on
   each common line at x≈2671 (switch crops at 4×). They are terminals,
   with no branch; not junctions.
5. Stray marks near y≈760: a tick on the dashed box edge (575,750,600,770),
   a blob (615,750,630,762), a short stroke across the SC riser
   (697,756,728,768) that stops about 7 px short of the SD riser x≈735, and
   a hook (752,755,768,775). No dot, nothing joined; not wires.
6. U3: glyph count added (the first label has five glyph groups, the
   second six).
7. The layout prints two "5.6K" in column 12, between D12 and C12
   (275,1822,350,1842) and between C12 and B12 (275,2028,350,2048); one is
   probably R_B12, which one is not settled from the layout alone.

**Observation added: U16** (TP83 against the logic).

**Remaining open.** U1 (second label "SA"), U2 (blotted H@800 / pin 12),
U3 (ADCAR/ADCR spelling and the bar, to settle with sheet 5), U4 (/ST XPLY
reader, sheet 9 U1), U5 (DIP position 8 and A12 pin 10 not drawn against
the manual's "SW 8 ON = 800"; manual re-read on p02, (100,1500,2450,1900):
SW 2-8 = 200-800 and "SW 1 OPEN"), U6, U7, U8 (meter supply), U9, U10,
U11, U12 (edge pin 3), U13, U14, U15, U16.

## What the sheet does (from the wiring)

**Extended play.** A12 (7445, BCD-to-decimal, open-collector outputs)
decodes the score hundreds digit SA (1), SB (2), SC (4), SD (8) from
sheet 7 (inputs also named H@100, H@200, H@400, H@800 at the pins).
Outputs 2 to 7 (pins 3, 4, 5, 6, 7, 9) go to the left contacts of DIP
positions 2 to 7 of B12. The right contacts of positions 2 to 7 are joined
on one common, pulled up to +5 by 5.6K and sent off the sheet as
**/ST XPLY** ("SET XTRA PLAY"). With position n ON, /ST XPLY is low while
the hundreds digit equals n, that is from score n00 until n99. Positions 1
and 8 are drawn with both contacts free. The manual (ops p02, box
(100,1540,2450,1880), and p03 (100,1620,2450,1950)) gives "SW 2 ON = 200"
up to "SW 8 ON = 800" and "SW 1 OPEN"; the drawing has no 800 (A12 output
8, pin 10, is not drawn) — U5. If more than one position is ON, the
selected 7445 outputs are joined through the common, so each also pulls
the other's line low (a C12 or D12 clock would then also fall at the other
digit): the manual's one-switch setting avoids that.

**Added cars.** Three J-K flip-flops (74107, falling-edge clock, J tied
high, K grounded, so each sets on its clock and stays set) watch the 7445
outputs directly:
- C12a clocks on output 2 (the digit becomes 2, score 200): /Q (pin 2)
  goes low = **/ADCAR1** (named L@200). This matches sheet 5's TP82 "low
  from score 200" on its ADCR1 input.
- D12a clocks on output 3 (score 300): its /Q (pin 2) goes low.
- D12b clocks on output 4 (score 400): its Q (pin 5) goes high.
- E12a = NOR(D12a /Q, ODD); E12b = NOR(E12a, D12b Q) = **/ADCAR2**
  (named L@300). So /ADCAR2 is high below 300, follows ODD (sheet 5's
  program counter bit, M12.12) from 300 to 399, and is low from 400 on.
  Sheet 5's TP83 says "low from score 300" (its ADCR2 input).
- All three clear on **/START** low (CLR pins 13, 13, 10), from the /START
  input at the top of the sheet (sheet 9's /START row, edge pin 4).

The 7445 output lines have no pull-up of their own except through a
closed DIP position and R_B12; a TTL clock input floats high, so the
flip-flops see a clean fall when the output turns on.

**Edge connector.** The right half draws the 24-pin edge connector with
the cabinet: power supply PC 591-905, pots, switches, lamps, speaker,
tachometer, coin meter, monitor. Table below.

## Chips and sections used

Designators and types checked against the layout (`wheels-ops-p06.png`,
as read in `docs/index/BOARD_LAYOUT.md`: A12 7445 (223,2328,395,2384),
B12 "SW1" (226,2110,397,2168), C12 74107 (232,1888,379,1945), D12 74107
(235,1667,386,1727), E12 7402 (240,1448,390,1505)) and the troubleshooting
tables (A12 7445, C12 74107, D12 74107; E12 "74192" in table p10, which
this sheet and the layout contradict: the drawn symbols are NOR gates
printed 7402 on pins 1-6). Review: the p10 row (100,2440,2500,2620) reads
"E-12 74192 Fails to add extra R-car 300 score": the symptom is this
sheet's E12, the type that of the row above ("E-11 74192"), so a copy
slip. The layout also prints two "5.6K" in column 12, (275,1822,350,1842)
and (275,2028,350,2048); one is probably R_B12 (not settled).

| Pos | Type | Sections used here | Elsewhere | Clash |
|---|---|---|---|---|
| A12 | 7445 | the one unit; inputs 15, 14, 13, 12; outputs 3, 4, 5, 6, 7, 9 | — | none |
| B12 | DIP switch, 8 positions ("SW1") | positions 1-8 as parts SW_B12_1..8 | — | not an IC |
| C12 | 74107 | a (1, 12, 4, 13 → /Q 2; Q 3 not drawn) | b (8, 9, 11, 10 → /Q 6) on sheet 7 (index; TP108) | none |
| D12 | 74107 | a (1, 12, 4, 13 → /Q 2; Q 3 not drawn), b (8, 9, 11, 10 → Q 5; /Q 6 not drawn) | — | none |
| E12 | 7402 | a (2, 3 → 1), b (5, 6 → 4) | c (8, 9 → 10) on sheet 7 (index) | none |

No position of this sheet appears on the committed netlists
(`SHEET_01-05, 08-10.net`) or in the chip list of `rtl/wheels_game.v`.

## Pin tables

Gate function is from the drawn symbol; every pin was checked against the
74xx pinout of the printed type (7445: TI SDLS110 as in net2v; 74107 and
7402 as in net2v).

### A12 7445 (box (845,775,930,973); "A12" and "7445" printed inside; crop (700,760,960,1000) at 3×)

| Pin | Function | Connection | Box | Confidence |
|---|---|---|---|---|
| 15 | A | SA (open chevron, (560,405,640,430)); riser x≈637 down to y≈887; label "H@100" at the pin | (745,875,845,900) | certain |
| 14 | B | second label printed "SA" (680,405,745,430), riser x≈665 to y≈859; label "H@200"; taken as SB | (745,847,845,872) | wire certain, label uncertain (U1) |
| 13 | C | SC (715,435,785,465), riser x≈707 to y≈831; "H@400" | (745,819,845,844) | certain |
| 12 | D | SD (745,465,810,490), riser x≈735 to y≈803; label "H@80" + ink blot; pin number under the blot | (740,780,850,820) | wire certain; label and pin number uncertain (U2): 12 is the only D pin of a 7445 |
| 3 | output 2 | right to DIP position 2; dot (971,805): riser down to C12.12 | (930,795,1075,815) | certain |
| 4 | output 3 | DIP position 3; dot (1028,833): riser down to D12.12 | (930,823,1075,843) | certain |
| 5 | output 4 | DIP position 4; dot (1000,860): riser down to D12.9 | (930,850,1075,870) | certain |
| 6 | output 5 | DIP position 5 only | (930,879,1075,899) | certain |
| 7 | output 6 | DIP position 6 only | (930,907,1075,927) | certain |
| 9 | output 7 | DIP position 7 only | (930,935,1075,955) | certain |
| 1, 2, 10, 11 | outputs 0, 1, 8, 9 | not drawn | — | certain |

Inside the box the drafter wrote the output numbers 2-7 and the input
letters D C B A; outside, the pin numbers. Review: short stray marks at
y≈760 left of A12 ((575,750,600,770), (615,750,630,762), a stroke across
the SC riser (697,756,728,768) that stops short of the SD riser, a hook
(752,755,768,775)) join nothing: no dot, not wires. The risers at x≈971 and
x≈1000 cross the lower output rows with no dot (crop (920,720,1240,1010)
at 2.5×).

### B12 DIP switch (box (1069,735,1170,1003); "DIP SW." at the top, "B12" at the bottom; crop (920,720,1240,1010) at 2.5×)

| Position | Left contact | Right contact | Row y | Confidence |
|---|---|---|---|---|
| 1 | free stub | free stub | 778 | certain |
| 2 | A12.3 | common, dot (1210,806) | 806 | certain |
| 3 | A12.4 | common, dot (1210,834) | 834 | certain |
| 4 | A12.5 | common, dot (1210,862) | 862 | certain |
| 5 | A12.6 | common, dot (1210,890) | 890 | certain |
| 6 | A12.7 | common, dot (1210,919) | 919 | certain |
| 7 | A12.9 | common, corner (1210,947) | 947 | certain |
| 8 | free stub | free stub | 975 | certain |

Common: x≈1210 from y≈947 up through the 5.6K (printed "5.6K") to "+5"
(box (1195,670,1260,800)); from the dot (1210,806) right to x≈1293 and up
to the label **/ST XPLY** (1300,420,1415,445), overlined, filled
arrowhead pointing out; note "SET XTRA PLAY" below it. Crop (1280,400,
1620,470) at 3×.

### D12a 74107 (box (1096,1060,1154,1172); "D12", "(107)" inside; crop (950,1020,1250,1230) at 2.5×)

| Pin | Function | Connection | Confidence |
|---|---|---|---|
| 1 | J | "+5" riser x≈1055 | certain |
| 12 | CK (bubble) | riser x≈1026 from A12.4 (dot (1028,833)), corner at y≈1115 | certain |
| 4 | K | ground symbol (1055,1170) | certain |
| 13 | CLR (bubble) | down to y≈1215, left to x≈1024, down to the dot (1024,1411) (/START) | certain; the clock riser above ends at its corner (y≈1115), so the two pieces at x≈1024-1026 do not touch |
| 2 | /Q | right to E12.2 at y≈1145 | certain |
| 3 | Q | not drawn (a "Q" is printed at the top right) | certain |

### D12b 74107 (box (1095,1257,1152,1370); crop (950,1220,1250,1430) at 2.5×)

| Pin | Function | Connection | Confidence |
|---|---|---|---|
| 8 | J | "+5" | certain |
| 9 | CK (bubble) | riser x≈998 from A12.5 (dot (1000,860)), corner y≈1313 | certain |
| 11 | K | ground | certain |
| 10 | CLR (bubble) | down to the dot (1123,1411) on the /START row | certain |
| 5 | Q | right along y≈1284 to x≈1334, up to E12.5 | certain |
| 6 | /Q | not drawn | certain |

Review: the small circle at the top right inside the box (1140,1260,1160,1280)
is the letter Q (as in D12a and C12a), not a bubble; pin 5 is Q.

### C12a 74107 (box (1093,1454,1150,1566); "C12", "(107)"; crop (950,1420,1350,1620) at 2.2×)

| Pin | Function | Connection | Confidence |
|---|---|---|---|
| 1 | J | "+5" | certain |
| 12 | CK (bubble) | riser x≈968 from A12.3 (dot (971,805)), corner y≈1510 | certain |
| 4 | K | ground | certain |
| 13 | CLR (bubble) | down to y≈1609, left to x≈1023, up to the dot (1024,1411) | certain |
| 2 | /Q | right along y≈1539 (label "L@200" at (1245,1520,1325,1545)) to x≈1304, down to the label **/ADCAR1** (1215,1995,1305,2025), overlined, filled arrowhead out; crosses the ODD riser x≈1192 with no dot | wire certain; label U3 |
| 3 | Q | not drawn | certain |

### E12 7402 (crop (1180,1100,1520,1240) at 2.5×); symbol OR with bubble = NOR, "E12 7402" inside each

| Gate | Pin | Connection | Box | Confidence |
|---|---|---|---|---|
| a | 2 | D12.2 | (1225,1130,1310,1190) | certain |
| a | 3 | riser x≈1192 from **ODD** (label (1095,2030,1185,2055), open chevron in) | | certain |
| a | 1 | right to E12.6 | | certain |
| b | 6 | E12.1 | (1360,1140,1445,1200) | certain |
| b | 5 | riser x≈1334 from D12.5 | | certain |
| b | 4 | right to x≈1476, down to the label **/ADCAR2** (1365,2025,1470,2055), overlined, filled arrowhead out; named "L@300" at (1425,1490,1475,1525) | | wire certain; labels U3, U6 |

### The /START row (crop (1000,1380,1540,1440) at 2.5×)

Label **/START** (1505,420,1595,450), overlined, open chevron in; riser
x≈1502 down to y≈1411, left along y≈1411 through the dot (1123,1411)
(D12.10) to the dot (1024,1411) (D12.13 above, C12.13 below). The row
crosses the ODD riser (x≈1192) and the /ADCAR2 riser (x≈1476) with no dot.

## Edge connector

Circled pin numbers at x≈2380-2420, labels to x≈2560; box per pin
(2370,y−22,2570,y+22) with y the row centre. Crops (2360,720,2960,1060),
(2360,1040,2960,1340), (2360,1300,2960,1600), (2360,1580,2960,1960) at 2×,
details at 3-7×. "Board side" names the sheet and netlist node the pin
joins; none of the existing netlists names the pin as ECn except where
shown.

| Pin | Label as printed | Row y | Cabinet side (this sheet) | Board side | Confidence |
|---|---|---|---|---|---|
| 10 | +PULSATING DC V | 780 | power supply "+PUL. D.C." | sheet 9: lamp-driver emitter rail +PULS. D.C. (net `-` of Q_GO.E ...; "GAME CLOCK" note) | certain |
| 22 | +16V REG. | 820 | power supply "+16V" | not on any netlist yet (manual fuse note "16 VOLTS ... CRASH AUDIO": probably sheet 6) | certain |
| 7 | -12V DC FILTERED | 863 | power supply "-12V" | sheet 10: the 470 Ω to the −.7V row (sheet 10 reads its print as −12 V; this label confirms it) | certain |
| 1 | GRND | 906 | joined to pin 21 at the dot (2539,949) | board GND | certain |
| 21 | GRND. | 949 | to the power supply GND bus x≈2762 | board GND | certain |
| 2 | G.O. RELEASE | 985 | riser x≈2537 (starts at this row; a gap separates it from the pin 1/21 join above, crop (2500,900,2620,1010) at 4×) down to y≈1514, to the COIN SW's upper contact (SW_GOREL), drawn closed, to the common (GND, U10) | sheet 9: SCR cathode (`net - SCR.K`) | wire certain |
| 24 | +5V REG. | 1033 | to the power supply "+5 REG" bus x≈2803 | board +5 (VCC) | certain |
| 6 | +12V | 1074 | from the power supply "+12V" bus x≈2845 | sheet 10: VR_A2.1 ("+12" boxed) | certain |
| 11 | RPM | 1115 | "+" of the 1 mA meter "TACHOMETER"; "−" to the GND bus (dot (2762,1116)) | sheet 10: RPM after VR_RPM (`net - VR_RPM.2`) | certain |
| 23 | STEER | 1201 | wiper of the 25K POT "STEERING"; one end to the power supply "+5V DECOUPLED" bus x≈2887, the other a free stub (2596..2623,1159): a rheostat | sheet 8: R_STEER_M2_7.1 (270 Ω to M2.7) | certain |
| 17 | -.7V | 1242 | left end of the 5K POT "ACCELERATOR" | sheet 10: the −.7V row (LM3900 pin 7, 1N4004 to ground) | certain |
| 18 | ACCEL. | 1285 | wiper of the 5K accelerator pot; its right end on the +5 REG bus at the dot (2803,1244) | sheet 10: ACCELERATOR EC18 | certain |
| 16 | LO SHFT | 1328 | SHIFTER SW, LO contact (drawn closed) to the common line y≈1335, to the GND bus | sheet 10: LOSHFT EC16; sheet 2: LO SHFT | certain; switch form U11 |
| 15 | HI SHFT | 1382 | SHIFTER SW, HI contact (drawn open) to the same common | sheet 10: HISHFT EC15 | certain; U11 |
| 19 | TILT (overlined, probably; "TILT" or "TLT") | 1441 | TILT SW to the line y≈1412, which ends on the **+5 REG** bus (corner (2803,1412)) | sheet 9: the /TLT network (capacitor-coupled to the SCR gate) | wire certain; label U13 |
| 4 | START (overlined) | 1496 | START SW to the line y≈1469, to the GND bus | sheet 9: /START EC4 (R_START pull-up); also sheet 11's /START label | certain |
| 5 | COIN (overlined) | 1552 | COIN SW lower contact (drawn open) to the dashed common y≈1515 (GND, U10); dot (2565,1553): riser x≈2565 down to y≈1875, to the coin meter | sheet 9: the /COIN row (R_COIN, C_EC5_A3_2) | certain |
| 12 | AUDIO OUT | 1608 | speaker (rating unreadable, (2620,1570,2690,1640)) to the GND bus | sheet 6 (AUDIO GEN.), being traced | certain |
| 8 | G.O. | 1651 | "G.O. LITE" lamp to the lamp common x≈2762 (GND) | sheet 9: Q_GO.C | certain |
| 9 | CRDT | 1707 | "CRDT LITE" to GND | sheet 9: Q_CRDT.C | certain |
| 14 | WARN | 1764 | "WARN LITE" to GND | sheet 9: Q_WARN.C | certain |
| 13 | XPLY | 1819 | "XPLY LITE" to GND (the lamp common ends at this row, corner (2761,1819)) | sheet 9: Q_XPLY.C | certain |
| 3 | (no label) | 1875 | **no wire** drawn from the circle | — | certain as drawn; U12 |
| 20 | VIDEO OUT | 1917 | "TO MONITOR" | sheet 2: VIDEO OUT through the 4.7 MF (settles sheet 2's U11: the circled 20 there is this edge pin) | certain |

Review: each switch symbol has a lug dot on its pin line (x≈2607) and on
its common line (x≈2671), crops (2500,1300,2800,1420) and
(2500,1400,2800,1580) at 4×: terminals, not junctions.

Power supply block "POWER SUPPLY PC 591-905" (2720,725,2950,915)
(number as in the manual, ops p01/p02, "PC 591-905"). Terminals on the
left: +PUL. D.C., +16V, −12V (Review: these are supplies from the power
supply to edge pins 10, 22, 7, not inputs of the supply). Outputs at the bottom, read vertically: x≈2762
(label blotted; GND by its joins to pins 21, 1 and the loads, U15),
x≈2803 "+5 REG", x≈2845 "+12V", x≈2887 "+5V DECOUPLED" (crop
(2710,720,2960,920) at 4×).

Coin meter "18V COIN METER" (rating U9) (2560,1840,2800,1940): left end
at the dot (2649,1875) on the COIN riser, right end at the dot
(2762,1875), then right to x≈2845 and up (with pen gaps, U8) to the
corner (2846,1244) on the +5 REG line. A 1N4004 across it, anode on the
COIN side, cathode (bar) on the supply side (crop (2660,1880,2750,1935)
at 6×): a flyback diode.

## Off-sheet labels

| Label | Dir | Net here | Joins | Box |
|---|---|---|---|---|
| SA | in | A12.15 | sheet 7 (score MSD, being traced) | (560,405,640,430) |
| SB (printed "SA") | in | A12.14 | sheet 7 | (680,405,745,430), U1 |
| SC | in | A12.13 | sheet 7 | (715,435,785,465) |
| SD | in | A12.12 | sheet 7 | (745,465,810,490) |
| /ST XPLY | out | DIP common, R_B12 | no reader on any netlist yet; sheet 9 F12.9's label (read /START there, alternative /ST XPLY, sheet 9 U1) is the only candidate | (1300,420,1415,445) |
| /START | in | C12.13, D12.13, D12.10 | sheet 9's /START row (EC4); generated name `EC4_R_START_START_n` | (1505,420,1595,450) |
| ODD | in | E12.3 | sheet 5 M12.12 (`M12_pin12_ODD`) | (1095,2030,1185,2055) |
| /ADCAR1 | out | C12.2 | sheet 5 H12.1, written ADCR1 there; netlisted here as ADCR1 (U3) | (1215,1995,1305,2025) |
| /ADCAR2 | out | E12.4 | sheet 5 H12.12, ADCR2 there (U3) | (1365,2025,1470,2055) |
| H@100, H@200, H@400, H@800 | named wires | A12.15..12 | the SA..SD wires | (745,780,845,900) |
| L@200, L@300 | named wires | C12.2, E12.4 | sheet 5 prints the same names on ADCR1, ADCR2 | (1245,1520,1325,1545), (1425,1490,1475,1525) |

## Test points

None. The sheet has no probe notes and no circled test point numbers; the
circled numbers on the right are edge connector pins.

## Corrections to the index (`docs/index/sheet-11.md`)

1. A12 outputs used are pins 3, 4, 5, 6, 7, 9 (outputs 2-7); the index's
   "pins 2,3,4,5,6,7,9" mixed the printed output numbers with pin numbers.
2. The second top label is taken as SB (it reaches input B); still U1.
3. The A12 input D pin number is under the blot; 12 by the 7445 pinout.
4. DIP positions 1 and 8 are not wired at all.
5. The CLR pins of C12a, D12a, D12b are all on /START (not in the index).
6. Edge pin 3 has no wire; the coin meter is on the COIN row (pin 5) and
   +5 REG, not on pin 3 ("coin meter return" in the index is not drawn).
7. The 25K steering pot is a rheostat (one end free) from +5V DECOUPLED;
   the 5K accelerator pot runs from −.7V (pin 17) to +5 REG.
8. The COIN SW has a second contact, to G.O. RELEASE (pin 2), drawn
   closed; the TILT SW goes to +5 REG, not to ground.
9. Power supply terminal "+5 REG?" reads "+5 REG"; its GND terminal label
   is blotted.
10. ODD is read ODD (O, not Q), L@300 as 300 (both with residual doubt,
    U6, U7).

## Unresolved

- **U1.** The second input label prints "SA" (680,405,745,430). Taken as
  SB: it reaches A12.14 (input B, named H@200), and sheet 7's index has
  the same doubt on its side. Alternative: a second SA (then B would
  duplicate A, which makes no sense for a BCD digit).
- **U2.** A12 input D: "H@80" then an ink blot over the last digit and the
  pin number (740,780,850,820). Taken as H@800 on pin 12 (the only D pin
  of a 7445; the sequence 100/200/400 gives 800).
- **U3.** The outputs print overlined "ADCAR" + a smudged last glyph,
  (1215,1995,1305,2025) and (1365,2025,1470,2055); read /ADCAR1 and
  /ADCAR2 (alternatives for the last glyph: 1 or I; 2, 3 or B). Review
  (8× and thresholded 10×): the first label has five glyph groups (A, D,
  C, then two that may be "A R", "R 1" or a squeezed "AR1"), the second
  six ("ADCAR" + one); so the first may print ADCR1, as sheet 5 does.
  Both carry a bar over the whole label. Sheet 5
  netlisted its inputs as ADCR1 and ADCR2 without a bar (sheet 5 U5). The
  netlist here uses sheet 5's spelling **ADCR1/ADCR2** so that the nets
  join; the drawn labels here are active low (C12 /Q goes low at 200,
  which matches sheet 5's TP82 "low from score 200"). One spelling should
  be settled for both sheets on review (this sheet's print is the
  clearer: /ADCAR1, /ADCAR2).
- **U4.** /ST XPLY is a wired AND of open-collector outputs through
  switches, which net2v does not model: the net has no driver, and the
  reference takes it as an input (`SW_B12_2_..._R_B12_STXPLY_n`). Its
  reader is not found: sheet 9's F12.9 label is read /START there (sheet 9
  U1) with /ST XPLY as the alternative; no other netlist has /ST XPLY.
- **U5.** DIP position 8 is drawn free and A12 output 8 (pin 10) is not
  drawn, but the manual (ops p02 (100,1540,2450,1880)) lists "SW 8 ON =
  800". Either the drawing omits the pin 10 wire to position 8, or the
  manual's 800 setting does not work on this board. Ops p01 also says
  "adjustable from 200 to 800 points" (box (100,750,2450,980), as read in
  `docs/index/OPS_MANUAL.md`); the p02 board sketch numbers the block
  "7 5 3 1" over "8 6 4 2", OFF up, ON down. Position 1 is free
  too; the manual's "SW 1 OPEN" (no value) fits a position with no
  function, or one wired on a later revision. Not settled.
- **U6.** "L@300" (1425,1490,1475,1525): first digit 3 (alternative 5);
  sheet 5 prints the same label on its ADCR2 input. Taken as 300 (the
  D12a/D12b thresholds are 300 and 400, so the name fits 300).
- **U7.** "ODD" (1095,2030,1185,2055): first glyph O (alternative Q, as
  "QDD"). Taken as sheet 5's ODD (M12.12, the program counter's QA).
- **U8.** The coin meter's supply riser x≈2845, from (2846,1244) down to
  (2845,1875), has pen gaps at y 1310-1319, 1334-1358, 1486-1490 and
  1648-1651 (Review: measured by an ink profile of x 2838-2856; the trace
  had 1290-1300, 1332-1358, 1484-1492 and missed the fourth; there is no
  ink on x≈2845 between the +12V corner (2846,1075) and (2846,1244)). Read as one wire (pen skips), which
  puts the coin meter on +5 REG (the corner joins the line from the dot
  (2803,1244)). The rating "18V" (U9) argues for a separate supply; the
  drawing shows none.
- **U9.** Coin meter rating read "18V" ((2700,1840,2800,1890) at 7×; the
  first glyph is a tick, "1" or "+"). Speaker rating unreadable
  ((2620,1570,2690,1640); "8 Ω" possible).
- **U10.** The COIN SW's two contacts (to COIN and to G.O. RELEASE) face a
  common line drawn dashed (2650..2762,1525) that ends on the GND bus
  (Review: y≈1525, not 1515; the G.O. RELEASE wire (2537..2645,1515) just
  above is itself drawn broken, so the dashes may be pen work).
  Taken as a wire to ground. Alternative: the dashes show the mechanical
  link of a two-pole switch, and the common has another connection not
  drawn. The G.O. RELEASE contact is drawn closed (wedge touching), the
  COIN contact open: at rest the SCR cathode (sheet 9) is grounded and a
  coin opens it, which fits the name "G.O. RELEASE".
- **U11.** The SHIFTER SW is drawn as two wedge contacts (LO from above,
  closed; HI from below, open) on one common line to ground; read as one
  lever with two contacts (SPDT). The netlist has two SW parts; it cannot
  say that they are never closed together.
- **U12.** Edge pin 3 is drawn with no label and no wire
  (2370,1853,2570,1897). Not settled whether it is unused or a wire is
  missing from the drawing (the coin meter's lower wire passes at the same
  height, starting at x≈2565).
- **U13.** Overlines on the connector labels TILT, START, COIN: a heavy bar
  along the top of each is read as an overline (sheet 9 draws /START,
  /COIN, /TLT). TILT prints like "TILT" or "TLT" ((2400,1420,2500,1570)
  at 5×).
- **U14.** No reader on any netlist for edge pins 12 (AUDIO OUT, sheet 6)
  and 22 (+16V); sheet 6 is being traced.
- **U15.** The power supply's leftmost output label (x≈2762) is blotted;
  taken as GND by its joins (pins 21 and 1, the lamp, speaker, meter and
  switch commons).
- **U16.** (Review.) Sheet 5's TP83 says ADCR2 "drops LO when the score
  counter reaches a count of 300". The wiring here makes /ADCAR2 follow
  ODD (a free-running program counter bit) from 300 to 399 and stay low
  only from 400 on; a logic probe would show it pulsing at 300. The
  wiring is clear (E12 crop (1150,1120,1520,1440) at 2.5×), so this is
  recorded, not changed: either the probe note simplifies, or a part of
  the circuit is not as drawn. The table's "D-12 … Fails to add extra
  R-cars 300 and 400" (p10) fits two thresholds on one line.

## Notes for the module

- The DIP switch is a setting: the core should give it a menu option with
  the six drawn positions 2-7 (200-700) and say that the manual's 800 is
  not on this drawing (U5).
- /ADCAR2 between 300 and 399 follows ODD, so the added car of group 2 on
  sheet 5 is enabled on alternate program steps only until 400.
- The cabinet parts are in the netlist as parts (no chip pins, so not in
  the reference). The lamps, speaker, tachometer and monitor are not
  declared: net2v has no part kind for them.

## Effect on other sheets

- Sheet 5: ADCR1 and ADCR2 now have drivers (C12.2, E12.4). The generated
  reference of sheet 5 renames its inputs `NET_ADCR1`/`NET_ADCR2` to
  `C12_pin2_ADCR1`/`E12_pin4_ADCR2`; `tests/tb_sheet_05.v` connects
  `.NET_ADCR1(...)`, `.NET_ADCR2(...)` and must follow when this netlist
  is committed and the references regenerated.
- Sheet 8: the far end of STEER (edge pin 23) is the wiper of the 25K
  steering pot, wired as a rheostat to +5V DECOUPLED.
- Sheet 10: the accelerator pot's other ends are −.7V (pin 17) and +5 REG;
  the tachometer on RPM (pin 11) is a 1 mA meter to ground; edge pin 7 is
  −12 V (confirms sheet 10's reading).
- Sheet 9: G.O. RELEASE (pin 2) is grounded through the coin switch's
  closed contact; the tilt switch takes pin 19 to +5 REG.
- Sheet 2: the circled 20 by VIDEO OUT is edge pin 20 (sheet 2 U11).
