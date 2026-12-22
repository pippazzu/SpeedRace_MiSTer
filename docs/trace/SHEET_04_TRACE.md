# Sheet 4: R CAR HORIZONTAL POSITION

Source: Midway Wheels schematics, sheet 4. Image:
`schematics/wheels/wheels-sch-p04.png`, 3300 × 2550 pixels, 300 dpi. The
right edge is not cut on this sheet except for the probe-note text of
TP72/TP73 (top right).

**Status:** pin-level trace of every drawn symbol and wire, read on 19 November 2026 from full-resolution crops (enlarged 1.6 to
12 times, rotated 90° for the upward-reading labels, never reduced). It
starts from `docs/index/sheet-04.md` and corrects it in several places
(see "Corrections to the index"). Reviewed on 19 November 2026 by an independent reading: **no wiring change**;
corrections to coordinates, confidence and notes only.

Nothing here comes from MAME, another emulator or another core.

## Independent review

Reviewed in an independent second reading, without MAME or any other
emulator or core.
Source: `schematics/wheels/wheels-sch-p04.png`, with the layout and the
troubleshooting lines (`wheels-ops-p06.png`, `p09`-`p11`) and, for the TR
question only, the already-reviewed `SHEET_02.net`.

**How.** The whole circuit in full-resolution tiles at 1× with a 100 px
grid ((600,580,1900,1500), (1800,580,3300,1500), (600,1450,1900,2350),
(1800,1450,3300,2350)); every chip, pin digit and label at 2× to 16×, with
a 10-50 px grid; pin digits also binarised (grey < 110-150) at 8× to 16×;
the upward-reading top labels rotated 90° at 5× and 10×. Wire extents by a
script that lists dark vertical runs per column (grey < 140, at least 3 of
5 pixels dark) and by pixel dumps at the doubtful crossings and breaks;
junctions by eye at 2.5× to 4× and by the pixel dumps (a dot widens a
5-6 px line to 10-13 px over several rows; a plain crossing does not).

**What was checked, and the result.**

- **Every pin against the drawing and the 74xx pinout** of the printed
  part: 7493 (C4: CKA 14 ← VRST, CKB 1 ← QA, R0 2/3 and GND 10 to the
  ground symbol at (1210,850), VCC 5 to "+5"), 7400 (B4c 9,10→8; L3c
  9,10→8; D7c 9,10→8, D7d 12,13→11), 7404 (D6c 5→6, D6d 9→8, D6e 11→10;
  E4c 5→6), 7486 (D4a 1,2→3, D4c 9,10→8, D4d 12,13→11), 7420 (E6a
  2,4,1,5→6; E6b 13,9,12,10→8), 74107 (E5a J1 K4 CK12 CLR13 Q3 /Q2; E5b J8
  K11 CK9 CLR10 Q5 /Q6), 74161 (F5, H5), 74150 (F6), 74154 (H6), 7410
  (H11a 13,1,2→12). **All agree with the trace.** Gate symbols: NANDs
  drawn as AND with bubble, XORs with the double back, inverters as
  triangles with bubble; no De Morgan forms on this sheet.
- **Every junction** in the trace's list, plus the crossings that decide
  a connection: plain at (1002,1003), (1185,1496), (1450,1284), (1535,1143),
  (1535,1170), (1535,1200), (1535,1284), (1535,1311), (1535,1340), (1535,
  1397), (1535,1430), (1535,1481), (1535,1508), (2114,1746), (2114,1775),
  (2420,1772), (2420,1858), (2420,1942), (2490,1942), (1830,1943), and
  every crossing of the y≈1943, 1971 and 2000 wires with the F5/H5
  output risers (crop (1800,1920,2400,2100) at 2×; dots there only at
  (1900,1943), (2114,1971), (2323,2000)); the E5.5→F5.4 wire y≈1776 over
  x≈1535, 1676, 1704, 1732, 1761, 1786 (crop (1510,1590,1920,1800)); the
  four select wires y≈1607-1693 over the CLK and TR risers. Separate wire
  ends confirmed by pixel dump: QA's y≈1003 wire ends at the dot x≈1100,
  QC's starts at x≈1157 (C4); D3 riser x≈1532 (705-973) and C riser
  x≈1535 (1058-2212) are two wires; x≈1507 is two wires (1167-1397 to
  D7.13, 1424-1511 to D7.12); x≈2114 is two wires (1718-1848 RCO, 1873-
  1970 H5 CLR); x≈2042 is two wires (F5 LD to y≈2000, and 2029-2087 on
  the H5 QA route); the row risers x≈1672/1701/1729/1757 (973-1156,
  1057-1294, 1142-1409, 1227-1494) and the select risers x≈1676/1705/
  1733/1761 (1692-2087, 1607-2058, 1635-2029, 1663-2000) do not meet.
  **One dot was missing from the list**, (2660,1772) (H11.2 on the CRY 5
  wire); added below.
- **The diode matrix**, crossing by crossing at 2× ((1820,900,2330,1260),
  (2330,900,2840,1260)): rows y≈971, 1056, 1141, 1226; columns x≈1882,
  1938, 1995, 2050, 2107, 2163, 2219, 2275 and 2415, 2470, 2527, 2583,
  2640, 2696, 2752, 2808. **All 32 diodes are where the trace says**
  (table below). Polarity at 10× on two diodes, (1945,920,2005,980) and
  (2640,1170,2710,1235): the triangle widens toward the column end and
  the bar is at the row end, so cathode on the row, as the trace says.
  The staircase ((1850,1240,2380,1600), (2350,1240,2880,1600) at 2×):
  column n goes to the n-th pin of F6's top row, left to right, no
  crossing; the inside labels E0-E15 are printed under the pins; the pin
  digits are blots, so the pin numbers come from the 74150 pinout
  (E0-E7 = 8-1, E8-E15 = 23-16), as the trace says.
- **The 74161 F5/H5 wiring** (crops (1640,1560,2140,2100), (2100,1690,
  2700,2140), (1800,1690,2130,1800) at 2-4×; digits at 6-8×): CLR, LD,
  ENP, ENT, A-D, CK and RCO all as the trace says. F5's first two top
  digits binarised ((1885,1798,2050,1835) at 8×): the first has a closed
  triangular loop (4), the second an open-left zigzag (3), and the inside
  letter under the second is an A; so A = TR, B = E5b.Q, as taken. The Q
  pins: see U1 below.
- **Labels**: all checked at 6-16×; agree with the trace except where
  U3, U4 and U5 below add evidence. Spelling agrees with the other
  netlists (`1(H)`, `1(V)`, `2(V)`, `/VRST`, `VRST`, `CLK`, `C`, `RCAR`;
  `CRY1`-`CRY6` without the space, as `docs/NET_NAMES.md` writes labels).
- **Test points 64-74**: every leader ends on the wire the trace says,
  and the probe notes read as transcribed ((150,280,3300,540) at 1×).
- **Designators and part numbers**: all fourteen agree with the layout and
  with the troubleshooting lines; C4 "No C-car wheel modulation", E5 and F5
  "No R-cars - distorted video", E6 "R-car wheels missing", F6 "No R-cars -
  No C-cars", H5 and H6 "No R-cars" read on the scans themselves
  (`wheels-ops-p09.png` (100,1370,1500,1470), `p10` (100,1855,1500,2055),
  `p11` (100,695,1500,895), (100,2045,1500,2245) at 1×). None contradicts
  the trace; C4 and E6 support it (C4 makes C = WHEEL MODULATION; E6 drives
  the two wheel rows).

**Final diode table** (agrees with the trace; E = F6 data input):

| Row | Driver | TP | Diodes on |
|---|---|---|---|
| 1 | E6.6 | 70 | E2 E3 E4 E11 E12 E13 E14 |
| 2 | E6.8 | 71 | E2 E3 E4 E11 E12 E13 E14 |
| 3 | D7.11 | 72 | E3 E7 E8 E9 E10 E12 |
| 4 | D7.8 | 73 | E0 E1 E2 E3 E4 E5 E6 E7 E10 E11 E12 E13 |

**Corrections** (each also marked "Review:" in place below):

1. The +5 riser x≈2420 **ends at y≈1954**; the dot at (2420,1970) on the
   CLR wire sits 12 px below it with no ink between, box
   (2410,1950,2430,1975). Read as joined (a dot is drawn there). If it is
   not, F5.1, H5.1 and E5.13 float, which a TTL input reads as high: no
   behaviour change. New open item U11.
2. F5.6 (D): the riser tops out at y≈1747, x≈1958-1963, and the +5 wire
   starts at x≈1968; a 4 px gap, box (1950,1738,1975,1756). Read as a
   corner (joined); a floating D is also high. U11.
3. The CLK and TR breaks (U7) are staggered, not at one height: CLK
   x≈1781 is broken at y 809-829, TR x≈1811 at y 786-814; box
   (1770,780,1825,835). Nothing crosses either gap; still one wire each.
4. H6: "inside letters A B C D legible" is too strong. At 9× only a C
   under the first pin is readable, (2228,2052,2246,2068); the others are
   blots. The pin digits above read 21 (a narrow 1 last), then blots, then
   20 (2222,2036,2362,2062). The order 21, 22, 23, 20 stays, as clear, not
   certain (part of U1).
5. Missing dot (2660,1772) added to "Junctions".
6. A dashed outline, not in the trace: from (765,748) right to x≈2948,
   down to y≈2157, back to x≈765 (tiles (600,580,1900,1500),
   (1800,580,3300,1500), (600,1450,1900,2350)). It encloses all the
   circuitry; the top labels, the CRY inputs and outputs, C, RCAR and the
   five R labels are outside. No electrical meaning (as on sheet 8).

**Verdicts on the open items.**

- **U1 (74161 Q pins): kept, with more evidence.** The digits stay blots,
  but at 8× ((2165,1888,2335,1925) and (1880,1880,2060,1922)) H5's first
  Q digit is the widest, with a horizontal stroke (a 4: "14"), its second
  is two thin strokes ("11"), and F5's first Q digit has the same two-stroke
  shape as H5's second; F5's second and third look like H5's third and
  fourth. That fits F5 = 11, 12, 13 (14 not drawn, its slot x≈2012 empty)
  and H5 = 14, 11, 12, 13, as taken. Function agrees exactly: F6 A-D =
  count bits 1-4, so the 16 columns span 32 clocks, and H6 A-D = bits
  5-8, so one H6 output is a 32-clock window, the width of one car image.
  Still uncertain.
- **U2 (H6 output pins): kept, clear.** Binarised at 10×
  (2225,2090,2365,2128): the inside numbers read 3/5?, 8, 12?, 9, 5/3? and
  the pin digits 4, 9?, 14, 10?, 6, which matches Y3/4, Y8/9, Y12/14,
  Y9/10, Y5/6, and so output n → label Rn.
- **U3 (R3 or R1): R3, clear.** At 14× (2262,2276,2300,2300) the last
  glyph is as wide as the 8 of R8 and wider than the 1 of R12, and the pin
  it comes from reads 4 (Y3).
- **U4 (top labels).** 1(V), 2(V), /VRST (bar) and VRST (no bar at 5× and
  10×, (795,680,1045,760) rotated) agree. TP65 "Flickering narrow vertical
  columns" on C = 1(H) ⊕ D3 supports the **H** of 1(H) (narrow columns need
  a signal that changes along the line) and a **frame** clock for C4
  (VRST or /VRST; /HRST would give a pattern that changes from line to
  line, not columns). **TR**: the second glyph (1755,610,1790,638) at 14×
  is a block with a right leg, R or H; unresolved on the glyph. By
  function it is very likely **TH** (sheet 2's E4.4, note "~ C CAR
  SPEED"): F5.3 here plays exactly the role of J5.3 on sheet 2, where the
  speed wire makes the course counter run 455 or 456 clocks; with Q = 0
  this counter also runs 455 (TR high, cars stand still) or 456 clocks
  per period, so with TH the R cars would move with the course. Not
  changed in the netlist (the scan does not settle it); open.
- **U5 (CRY 4 or CRY 9): favours CRY 4.** Binarised at 16× the digit
  (685,1860,705,1882) has the same shape as the 4 of the output CRY 4
  (3090,865,3112,885): a blob top with a left lobe on a narrow stem; the
  9 of R9 (2350,2190,2372,2212) is a full-height oval. The input is
  still kept apart as `[CRY4IN]`: as the same net as F5.15 it would put a
  one-clock carry pulse into the car-line decode, against TP66/TP67
  (stripes over the body). Unresolved.
- **U6, U8, U9: agree.** CRY 6/CRY 5 (3050,855,3195,945) at 6× read as
  the trace says; C is clear at 8× (1525,2180,1660,2230); diode polarity
  checked on a second diode (above).
- **U7: agree** (one wire each), with the CLK/TR coordinates corrected
  (correction 3). The D6.6 break is y 1346-1349 at x≈1450; the C break
  y 1894-1932 at x≈1535.
- **U10: partly settled** by TP65 (see U4): C4 counts frames. VRST
  against /VRST only shifts the phase.
- **New U11** (corrections 1 and 2): two breaks at power ties, read as
  joined; no behaviour depends on them.

The trace's reading of the counter (period 456 − 2·E5b.Q − TR clocks,
E5a toggled at the load) was rechecked from the pinout and agrees.

**Still open:** U1 (Q pins, by glyph shape and function), U4 (TR or TH;
VRST or /VRST), U5 (CRY 4 or CRY 9), U6, U11. Not done here: the
references in `tests/` are not regenerated (`net2v.py --check` reports
sheet 2 and sheet 8 stale and sheet 4 missing, as the "Netlist" paragraph
below expects).

**Netlist:** `docs/trace/SHEET_04.net` is the machine-readable half of this
trace (format: `docs/NET_NAMES.md`). With the netlists of sheets 1, 2, 8,
9 and 10 it parses with `scripts/net2v.py` (run on 19 November 2026 with
`--tests-dir` pointed at a scratch folder) with no error and no section
clash. Adding it changes two existing references: sheet 2's `NET_RCAR`
becomes `F6_pin10_RCAR` and sheet 8's `NET_C` becomes `D4_pin8_C`, so
`tests/sheet_02_reference.v` and `tests/sheet_08_reference.v` must be
regenerated when this netlist is committed.

All boxes are `(x0,y0,x1,y1)` page pixels.

## How it was read

- Tiles at 1.6× to 2.5× over the whole circuit (600-3200, 580-2320), then
  every gate, pin digit and label at 4× to 12×.
- Upward-reading labels at the top edge rotated 90° and enlarged 5× to 10×
  ((790,670,1050,770), (1750,670,1800,750)).
- Pin digits of F5, H5 and H6 also binarised (grey < 120-130) at 8×; they
  are blots at any enlargement (U1, U2).
- Junctions judged by eye at 4× or more; every one used below is listed
  under "Junctions".

## Corrections to the index

| Index said | Trace says | Crop |
|---|---|---|
| output `E`, WHEEL MODULATION | `C` (as sheet 8's input C, WHEEL MODULATION); driven by D4.8 (TP65) | (1520,2180,1880,2230) |
| fifth top label `/H RST` | `V RST`, no overbar seen (U4); clocks C4 | (1005,690,1045,755) |
| H6 labels A5/A9/A12/A8/A1 | R5/R9/R12/R8/R3 (drafter's R looks like A; last one R3 or R1, U3) | (2250,2160,2430,2300) |
| D1-D4 "could be Q1-Q4" | D1-D4; D2 = C4 QA, D4 = C4 QC, D3 = B4.8, D1 = E4.6 | (930,640,1560,720) |
| bottom-left input CRY 4 | CRY 4 or CRY 9 (U5); named `[CRY4IN]` in the netlist | (630,1850,720,1890) |
| diode-row driver order not traced | top to bottom E6.6, E6.8, D7.11, D7.8 | (1640,900,1960,1300) |
| column order to F6 not traced | columns 1-16 left to right = E0-E15 | (1850,1220,2900,1520) |

## Chips

All designators and part numbers agree with `docs/index/BOARD_LAYOUT.md`
(layout page and troubleshooting tables). Sections used here are free on
every other netlist so far.

| Pos | Part | Box | Sections used here | Also used on | Confidence |
|---|---|---|---|---|---|
| B4 | 7400 | (1285,1015,1360,1080) | c (9,10→8) | sheet 2: a, b, d | certain |
| C4 | 7493 | (1065,890,1210,970) | whole | — | certain |
| D4 | 7486 | (1200,1255,1510,1540) | a (1,2→3), c (9,10→8), d (12,13→11) | sheet 1: b | certain |
| D6 | 7404 | (1200,1120,1420,1420) | c (5→6), d (9→8), e (11→10) | — | certain |
| D7 | 7400 | (1565,1380,1645,1520) | c (9,10→8), d (12,13→11) | — | certain |
| E4 | 7404 | (1435,890,1495,945) | c (5→6) | sheet 1: d; sheet 2: b, e, f | certain |
| E5 | 74107 | (1385,1645,1460,1770), (2455,1795,2525,1920) | a and b | — | certain |
| E6 | 7420 | (1545,1095,1645,1350) | a and b | — | certain (printed like "7480") |
| F5 | 74161 | (1865,1800,2075,1905) | whole | — | certain |
| F6 | 74150 | (2100,1495,2600,1575) | whole | — | certain |
| H5 | 74161 | (2145,1810,2355,1905) | whole | — | certain (printed like "N5") |
| H6 | 74154 | (2200,2040,2385,2120) | whole | — | certain (printed like "N6"; layout H7-H6) |
| H11 | 7410 | (2595,1790,2670,1880) | a (1,2,13→12) | — | certain (printed like "N11") |
| L3 | 7400 | (1215,1770,1295,1835) | c (9,10→8) | sheet 8: a, b, d | certain |

## Pin tables

Confidence is "certain" unless marked.

### Frame counter and D lines: C4, B4c, E4c — (950,820,1560,1120)

| Pin | Function | Connects to | Notes |
|---|---|---|---|
| C4.14 | CKA | top label VRST (x≈1029) | label U4 |
| C4.1 | CKB | C4.12 (dot (1030,1003)) | |
| C4.2, C4.3 | R0(1), R0(2) | ground, with C4.10 | free-running |
| C4.5 / C4.10 | VCC / GND | +5 / ground | drawn |
| C4.12 | QA | C4.1, B4.9, label D2 (riser x≈973) | dot (1099,1003); digits 12, 9, 8, 11 by the drawing order of 7493s on sheets 1 and 8, pin 12 and 11 legible |
| C4.9 | QB | B4.10 | |
| C4.8 | QC | label D4 (riser x≈1255) | |
| C4.11 | QD | not wired | stub only |
| B4.8 | NAND out | D4.9, E4.5, label D3 | TP64; dots (1393,1078), (1393,975) |
| E4.6 | inverter out | label D1 | |

The fourth top label, 1(H) (x≈1002), crosses the D2 wire at (1002,1003)
with no dot and runs to D4.10 (y≈1088).

### Wheel modulation: D4c — (1300,1000,1560,1110)

| Pin | Connects to |
|---|---|
| D4.9 | D3 (B4.8) |
| D4.10 | 1(H) |
| D4.8 | TP65; riser x≈1535 to E6.2 (dot (1535,1114)), E6.13 (dot (1535,1256)), down to label C (break U7) |

### Car line decodes: D4a, D4d, D6, E6, D7 — (600,840,1800,1600)

| Pin | Connects to | Notes |
|---|---|---|
| D6.11 | CRY 1 (enters y≈864, riser x≈947) | |
| D6.10 | E6.4 | |
| D4.12 | CRY 2 (y≈1202, riser x≈948) | |
| D4.13, D4.2 | bottom input CRY 4/9 (y≈1877, riser x≈947, then y≈1594 and riser x≈1186) | dot (1185,1525); U5 |
| D4.1 | CRY 3 (y≈1540, riser x≈947, y≈1497) | |
| D4.11 | TP66; D6.9 (dot (1325,1284)), E6.9, D7.9 (dot (1479,1284), riser x≈1479) | |
| D4.3 | TP67; D6.5 (dot (1326,1510)), D7.12 and D7.10 (dot (1507,1509)) | |
| D6.8 | E6.1, D7.13 (dot (1507,1171), riser x≈1507 to y≈1397) | |
| D6.6 | E6.5, E6.12, E6.10 (riser x≈1450, dots (1450,1312), (1450,1340)) | break U7 |
| E6.6 | TP70; riser x≈1673 to diode row 1 (y≈974) | pins 2, 4, 1, 5 → 6 |
| E6.8 | TP71; riser x≈1702 to diode row 2 (y≈1058) | pins 13, 9, 12, 10 → 8 |
| D7.11 | TP72; riser x≈1730 to diode row 3 (y≈1143) | pins 13, 12 → 11 |
| D7.8 | TP73; riser x≈1759 to diode row 4 (y≈1226) | pins 9, 10 → 8 |

The three top verticals 1(V) (x≈823), 2(V) (x≈850) and /VRST (x≈878)
cross the CRY wires with no dot.

In logic (rows active low): with X2 = CRY2 ⊕ CRY4IN and X3 = CRY3 ⊕
CRY4IN, row 1 = NAND(C, /CRY1, /X2, /X3), row 2 = NAND(C, X2, /X3),
row 3 = NAND(/X2, X3), row 4 = NAND(X2, X3).

### Frame latch: L3c, E5b — (1030,1600,1560,1900)

| Pin | Function | Connects to |
|---|---|---|
| L3.10 | in | 2(V) (y≈1793) |
| L3.9 | in | 1(V) (y≈1820) |
| L3.8 | out | E5.10 (CLR) |
| E5.8 | J | +5 |
| E5.9 | CK | /VRST (y≈1707) |
| E5.11 | K | ground |
| E5.5 | Q | TP68; y≈1776 to F5.4 |
| E5.6 | /Q | not wired |

### Horizontal position counter: F5, H5, E5a, H11a — (1740,1560,2700,2010)

F5 and H5 top-row digits are legible (4, 3, 6, 7, 10, 5 on F5; 5, 6, 3, 4,
10 on H5); the side pins are 1 (CLR), 7 (ENP, H5 only, left side) and 15
(RCO, right side); bottom row starts with CK (2) and ends with LD (9).

| Pin | Function | Connects to | Notes |
|---|---|---|---|
| F5.2, H5.2 | CK | CLK (riser x≈1786, y≈1944) | label U4; break U7 |
| F5.1, H5.1, E5.13 | CLR | +5 (wire y≈1972 joined to the +5 riser x≈2419 at (2420,1970)) | Review: the riser ends at y≈1954, 12 px above the dot (2410,1950,2430,1975); read as joined, U11 |
| F5.3 | A | TR (riser x≈1813, y≈1747) | label U4; break U7 |
| F5.4 | B | E5.5 (TP68) | |
| F5.5 | C | ground (y≈1775) | |
| F5.6 | D | +5 (y≈1746) | Review: 4 px gap between the riser top and the +5 wire (1950,1738,1975,1756); read as a corner, U11 |
| F5.7, F5.10 | ENP, ENT | +5 (dots (1985,1746), (2012,1746); "+5" printed at (2005,1700)) | |
| F5.9, H5.9 | LD | H11.12 (y≈2000; dot (2323,1998)) | TP69 |
| F5.15 | RCO | H5.7, H11.13, CRY 4 out (riser x≈2112, y≈1718) | dot (2112,1845) |
| F5 Q, 1st (x≈1930) | QD 11 (uncertain, U1) | F6.13 (C) via y≈2002, riser x≈1761 | |
| F5 Q, 2nd (x≈1957) | QC 12 (uncertain, U1) | F6.14 (B) via y≈2030, riser x≈1732 | |
| F5 Q, 3rd (x≈1986) | QB 13 (uncertain, U1) | F6.15 (A) via y≈2059, riser x≈1704 | |
| F5.14 | QA | not drawn (U1) | |
| H5.3, H5.4, H5.10 | A, B, ENT | +5 (y≈1746) | |
| H5.5, H5.6 | C, D | ground (y≈1775, ground symbol at (2154,1772)) | |
| H5.7 | ENP | F5.15 | |
| H5 Q, 1st (x≈2210) | QA 14 (uncertain, U1) | F6.11 (D) via y≈2029/2087, riser x≈1676 | |
| H5 Q, 2nd (x≈2238) | QD 11 (uncertain, U1) | H6.21 (C) | |
| H5 Q, 3rd (x≈2267) | QC 12 (uncertain, U1) | H6.22 (B) | |
| H5 Q, 4th (x≈2295) | QB 13 (uncertain, U1) | H6.23 (A) | |
| H5.15 | RCO | E5.12, H11.2, CRY 5 out (dot (2392,1858), y≈1773) | |
| E5.1, E5.4 | J, K | +5 (riser x≈2419, dots (2419,1830), (2419,1886)) | |
| E5.12 | CK | H5.15 | |
| E5.3 | Q | H11.1, CRY 6 out (y≈1745 right part), H6.20 (y≈1942, riser x≈2350) | dot (2561,1830) |
| E5.2 | /Q | not wired | |
| H11.13, H11.1, H11.2 → H11.12 | NAND | F5.15, E5.3, H5.15 → LD | TP69 |

The +5 wire y≈1746 (F5 side) and the CRY 6 wire y≈1745 (right of x≈2561)
are two wires: nothing joins them between x 2419 and 2561
(2420,1735,2560,1755).

Reading of the counter (from the wiring only, not checked on a board): F5,
H5 and E5a form a 9-bit counter clocked by CLK. H11 loads it on the clock
after F5 = 15, H5 = 15 and E5a.Q = 1; it loads F5 = D C B A = 1, 0,
E5b.Q, TR and H5 = 0, 0, 1, 1, and the load edge (H5.RCO falling) toggles
E5a to 0. One period is 512 − (56 + 2·E5b.Q + TR) = 456 − 2·E5b.Q − TR
clocks; TP69 is the load pulse.

### Column strobes: H6 — (2150,1930,2700,2320)

| Pin | Function | Connects to | Notes |
|---|---|---|---|
| H6.23, 22, 21, 20 | A, B, C, D | H5 4th, 3rd, 2nd Q; E5.3 | Review: not all legible; only the inside C under the first pin (2228,2052,2246,2068) and the digits 21 and 20 (2222,2036,2362,2062) read; the order is clear, not certain (U1) |
| H6.18, H6.19 | G1, G2 | ground (both sides) | |
| H6.4 | Y3 | R3 | U2, U3 |
| H6.6 | Y5 | R5 | U2 (digit 6 legible) |
| H6.9 | Y8 | R8 | U2 |
| H6.10 | Y9 | R9 | U2 (digit 10 legible) |
| H6.14 | Y12 | R12 | U2 |

The other eleven outputs are not drawn.

### Multiplexer: F6 — (1950,1440,2900,1720)

| Pin | Function | Connects to |
|---|---|---|
| F6.8 … F6.16 | E0 … E15 (printed E0-E15 under the digits 8 7 6 5 4 3 2 1 23 22 21 20 19 18 17 16) | diode columns 1-16 |
| F6.15, 14, 13, 11 | A, B, C, D ("DATA SELECTS") | F5 3rd, 2nd, 1st Q; H5 1st Q |
| F6.9 | strobe | ground |
| F6.12 / F6.24 | GND / VCC | ground / +5 (drawn) |
| F6.10 | W ("OUT") | 0.001 MF to ground, TP74, riser x≈3033 to the two RCAR arrows (one wire, (2950,600,3050,680)) |

## The diode matrix

Box (1830,760,2950,1260); crops (1830,760,2140,1260), (2100,760,2410,1260),
(2380,760,2690,1260), (2640,760,2950,1260) at 2×. Rows are horizontal at
y≈974, 1058, 1143, 1226; columns are vertical at x≈1882, 1939, 1995, 2051,
2107, 2162, 2219, 2275 (left block) and 2415, 2470, 2526, 2582, 2639, 2695,
2751, 2806 (right block). Each column has one 15K unit of an 8-unit block
to a +5 rail (rails tied to +5 at (2330,950) and (2862,950)); note "BLOCK
RESISTORS 8 UNITS EACH VALUE = 15 KΩ 5 %", "ALL DIODES 1N914". A diode is
drawn diagonally from a dot on the row to a dot on the column to its
right; bar at the row end (U9). The columns step down to F6 in a nested
staircase without crossing ((1850,1220,2400,1520), (2350,1220,2900,1520)):
column n → E(n−1).

| Row | Driver | TP | Diodes on columns |
|---|---|---|---|
| 1 | E6.6 | 70 | E2 E3 E4 E11 E12 E13 E14 |
| 2 | E6.8 | 71 | E2 E3 E4 E11 E12 E13 E14 |
| 3 | D7.11 | 72 | E3 E7 E8 E9 E10 E12 |
| 4 | D7.8 | 73 | E0 E1 E2 E3 E4 E5 E6 E7 E10 E11 E12 E13 |

32 diodes. Per column (column high unless a row with a diode on it is low;
F6 W is the inverse of the selected column, so W is high on a car pixel):

| E | pin | rows | E | pin | rows |
|---|---|---|---|---|---|
| E0 | 8 | 4 | E8 | 23 | 3 |
| E1 | 7 | 4 | E9 | 22 | 3 |
| E2 | 6 | 1 2 4 | E10 | 21 | 3 4 |
| E3 | 5 | 1 2 3 4 | E11 | 20 | 1 2 4 |
| E4 | 4 | 1 2 4 | E12 | 19 | 1 2 3 4 |
| E5 | 3 | 4 | E13 | 18 | 1 2 4 |
| E6 | 2 | 4 | E14 | 17 | 1 2 |
| E7 | 1 | 3 4 | E15 | 16 | none |

Select lines: F6 A ← F5 3rd Q, B ← F5 2nd Q, C ← F5 1st Q, D ← H5 1st Q
(wires certain, Q pin numbers U1).

## Junctions

Dots used: (1030,1003), (1099,1003), (1393,975), (1393,1078), (1535,1114),
(1535,1256), (1325,1284), (1479,1284), (1507,1171), (1450,1312),
(1450,1340), (1507,1509), (1326,1510), (1185,1525), (1900,1943),
(1985,1746), (2012,1746), (2266,1746), (2294,1746), (2322,1746),
(2112,1845), (2112,1970), (2210,1775), (2323,1998), (2392,1858),
(2419,1830), (2419,1886), (2420,1970), (2561,1830), (2603,1715),
(2630,1745), (3033,655), and (Review, 19 November 2026) (2660,1772),
H11.2 on the CRY 5 wire, which the list had left out.
Plain crossings checked: (1002,1003); the CRY 1/2/3/4 wires over the
1(V), 2(V), /VRST verticals; the y≈1284 wire over x≈1450 and x≈1535; the
H6 select risers over the y≈1943-2087 wires; the y≈1746 +5 wire over the
F5.15 riser x≈2112.

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 64 | Same as TP38. | | B4.8 = D3 (sheet 3's TP38 is at its D3 input) |
| 65 | HI, LO and pulsing. | Flickering narrow vertical columns. | D4.8 = C |
| 66 | LO and pulsing. | Light stripe over the body of each R Car and a light stripe over half of each wheel. | D4.11 |
| 67 | LO and pulsing. | Light stripe of the body of each R Car. | D4.3 |
| 68 | LO and pulsing. | | E5.5 → F5.4 |
| 69 | HI and pulsing. | Dark vertical line moving horizontally with the R Cars. | H11.12 (LD) |
| 70 | HI and pulsing. | Dark serrated stripe over half of each R Car wheel. | E6.6, row 1 |
| 71 | HI and pulsing. | Dark serrated stripe over the other half of the wheels. | E6.8, row 2 |
| 72 | HI and pulsing. | "Dark stripe over the" (rest cut off at the scan edge) | D7.11, row 3 |
| 73 | HI and pulsing. | "Dark stripe over the" (rest cut off) | D7.8, row 4 |
| 74 | LO and pulsing. | Lightens car images. | F6.10 |

Notes text box (180,300,3300,520). The serration of TP70/71 fits C (1(H)
⊕ D3) on both wheel rows; TP65 "flickering" fits C4 counting frames.
The troubleshooting tables agree: C4 "No C-car wheel modulation", E6
"R-car wheels missing".

## Passive parts

| Part | Value | Between |
|---|---|---|
| left resistor block (RBL) | 8 × 15K | +5 and columns E0-E7 |
| right resistor block (RBR) | 8 × 15K | +5 and columns E8-E15 |
| 32 diodes | 1N914 | rows and columns, as tabled |
| capacitor | .001 MF | F6.10 and ground, (2720,1520,2820,1580) |

No drawn references. The layout names RB2 and a smudged RB3 between H6
and F6; whether those are these blocks is not checked.

## Off-sheet signals

| Label (netlist) | Dir | Box | Here | Likely joins |
|---|---|---|---|---|
| 1(V) | in | (808,685,828,750) | L3.9 | sheet 1 L7.12 |
| 2(V) | in | (838,685,858,750) | L3.10 | sheet 1 L7.9 |
| /VRST | in | (864,685,884,750) | E5.9 | sheet 1 K2.5 |
| 1(H) | in | (990,685,1010,750) | D4.10 | sheet 1 M8.12 (U4) |
| VRST | in | (1016,685,1036,750) | C4.14 | sheet 1 K2.6 (U4; alt /VRST, /HRST) |
| CLK | in | (1765,680,1790,740) | F5.2, H5.2 | sheet 1 C3.5 |
| TR | in | (1725,615,1785,640) | F5.3 | no driver on any sheet yet; glyph TR or TH. Review: by function very likely sheet 2's TH (E4.4), see U4 |
| CRY1, CRY2, CRY3 | in | (640,850,700,870), (640,1185,700,1205), (640,1525,700,1545) | D6.11, D4.12, D4.1 | sheet 3's CRY 1/2/3 named wires (no netlist yet) |
| [CRY4IN] | in | (630,1850,720,1890) | D4.13, D4.2 | printed CRY 4 or CRY 9 (U5; the review favours 4 by glyph); sheet 3 index lists no such label |
| D1 | out | (1490,635,1540,652) | E4.6 | |
| D2 | out | (930,655,960,685) | C4.12 | sheet 3 D2 |
| D3 | out | (1460,690,1515,710) | B4.8 | sheet 3 D3 (TP38 = TP64) |
| D4 | out | (1278,675,1340,695) | C4.8 | sheet 6 D4 (NETS.md) |
| C | out | (1560,2195,1590,2215) | D4.8 | sheet 8 L3.13 (WHEEL MODULATION) |
| CRY4 | out | (3055,865,3130,885) | F5.15 | sheet 5 CRY 4 (to K5) |
| CRY6 | out | (3085,893,3160,913) | E5.3 | sheet 5 CRY 6 (U6) |
| CRY5 | out | (3110,920,3185,940) | H5.15 | sheet 5 CRY 5 (U6) |
| RCAR (two arrows) | out | (2955,615,3030,670) | F6.10 | sheet 2 E3 input RCAR; sheet 6 R CAR |
| R5, R9, R12, R8, R3 | out | (2250,2160,2430,2300) | H6.6, 10, 14, 9, 4 | sheet 5 inputs R5/R9/R12/R8/R3, which become RCR 59, RCR 812, RCR 3 for sheet 3 |

## Unresolved

U1. **74161 Q pin numbers.** The bottom-row digits of F5
(1880,1880,2060,1925) and H5 (2160,1880,2350,1925) are blots. Taken: F5
draws QD 11, QC 12, QB 13 (QA not drawn) and H5 QA 14, QD 11, QC 12, QB
13, so F6 reads count bits 4..1 and H6 decodes bits 8..5 (2-clock image
pixels, like sheet 8's 2H-16H selects). Alternative: F5 QA, QB, QC and H5
QA, QB, QC, QD left to right, which scrambles the select order and leaves
bit 3 unused. The wires themselves are certain.
Review: kept; the glyph shapes support it (H5's first
Q digit is a 14, its second and F5's first are two-stroke 11s) and so does
the 32-clock H6 window; see "Independent review".

U2. **H6 output pins** (2225,2080,2370,2125): digits read 4?, 9?, 1?, 10,
6; taken as Y3 pin 4, Y8 pin 9, Y12 pin 14, Y9 pin 10, Y5 pin 6 (output
number = label number). Alternative: the inside row is not the output
number; then only the wire-to-label pairing is certain.
Review: clear; inside numbers 3/5?, 8, 12?, 9, 5/3? and pin digits 4, 9?,
14, 10?, 6 at 10× (2225,2090,2365,2128).

U3. **R3 or R1** (2255,2270,2320,2305): the second glyph is wider than the
"1" of R12. R3 taken (sheet 5 reads R3 and RCR 3). All five labels read
R, drawn like A.
Review: R3, clear (last glyph as wide as the 8 of R8; pin digit 4 = Y3).

U4. **Top labels** (800,685,1045,755): 1(V), 2(V) clear; /VRST has a bar;
1(H): the letter is a blot (H vs V); the fifth reads V RST with no bar
seen (alternatives /VRST, /HRST). CLK (1765,680,1790,740) and TR
(1725,615,1785,640, alternative TH) blurred.
Review: TP65 supports the H of 1(H) and a frame clock for C4 (VRST or
/VRST, not /HRST). TR stays unresolved on the glyph ((1755,610,1790,638),
R or H), but F5.3 has the role of sheet 2's J5.3 (speed), so by function
it is very likely TH (E4.4, "~ C CAR SPEED"); netlist unchanged, open.

U5. **Bottom-left input** (630,1850,720,1890): CRY 4 or CRY 9. The sheet's
output CRY 4 (F5.15) is a different wire, so the netlist uses `[CRY4IN]`.
Review: the digit has the same shape as the output's 4 (3090,865,3112,885),
not the oval 9 of R9; CRY 4 favoured, still unresolved, still kept apart.

U6. **CRY 6 / CRY 5** (3050,860,3200,950): 6 vs E, 5 vs 8. Same order as
sheet 5's index (CRY 4, 6, 5).

U7. **Breaks with nothing crossing**, each read as one wire: D6.6 riser
(1445,1340,1456,1352); the D4.8 riser to label C (1532,1891,1542,1932);
CLK and TR both at y 782-814 (1775,780,1820,816).
Review correction: the CLK and TR gaps are staggered, CLK x≈1781 at y
809-829 and TR x≈1811 at y 786-814, box (1770,780,1825,835). The D6.6 gap
is y 1346-1349, the C gap y 1894-1932.

U8. **C, not E**: the label by WHEEL MODULATION (1560,2195,1590,2215) is
C; with the ink blot at (1600,2190,1640,2220) over the arrow.

U9. **Diode polarity and resistor value**: cathode bar at the row end, read
at 12× on one diode (1945,920,2005,980), the rest by shape at 2×. Value
printed "15 K" (2350,800,2560,830); no decimal point seen (alternative
1.5K). Neither changes the logic.

U10. **D lines**: D2 = C4 QA, D3 = NAND(QA, QB), D1 = AND(QA, QB), D4 = C4
QC, counted on VRST. If the fifth label is /HRST (U4), C4 counts lines
instead; TP65's "flickering" favours frames. Not settled.
Review: partly settled; TP65's "vertical columns" rule out a line clock,
so C4 counts frames; VRST against /VRST only shifts the phase.

U11. **Breaks at two power ties** (added by the review, 19 November
2026), each read as joined: the +5 riser x≈2420 ends at y≈1954, 12 px
above the dot (2420,1970) on the CLR wire (2410,1950,2430,1975); F5.6's
riser stops 4 px short of the +5 wire at (1964,1747) (1950,1738,1975,1756).
If either is open, the pins float, which TTL reads as high: no behaviour
change.

U12. **Which wires reach sheet 4's CRY inputs** (added 19 November 2026,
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
netlists keep the drawn labels. See docs/trace/SHEET_03_TRACE.md U9.
