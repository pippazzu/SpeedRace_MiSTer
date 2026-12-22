# Sheet 9 — START UP & CREDIT CONTROL

Source: Midway Wheels schematics, sheet 9. Image:
`schematics/wheels/wheels-sch-p09.png`, 3300 × 2550 pixels, 300 dpi.

**Status:** pin-level trace of every drawn symbol and wire, read
on 12 November 2026 from full-resolution crops (enlarged 3 to
14 times, never reduced). It starts from `docs/index/sheet-09.md` and
corrects it in several places (see "Corrections to the index").

Nothing here comes from MAME, another emulator or another core.

**Netlist:** `docs/trace/SHEET_09.net` is the machine-readable half of this
trace (format: `docs/NET_NAMES.md`).

## Independent review

12 November 2026. An independent second reading, without MAME or any other core.

**Method.** New crops of `wheels-sch-p09.png` were made at full
resolution, enlarged 3 to 20 times: first the whole drawing in overlapping
tiles at 3 times, then every symbol, label and doubtful crossing at 6 to
20 times. For every row of every table the pin was found on the scan and the
wire followed to its end. For junctions the ink was also measured: at each
crossing the dark pixels (grey level under 140) were counted across the
vertical line in the rows just above and below the horizontal line. A
drawn dot widens the 5 to 6 px line to 9 to 13 px over three or four rows
on each side (measured on the dots (2378,1607), (1790,1657), (1247,1550),
(899,1420)); a plain crossing does not widen it at all.

**Result.** The wiring in the tables is right. No wrong pin, no wrong
junction and no missing wire was found. One label reading changes the logic
(correction 1). The other corrections are boxes, descriptions and one
uncertainty that can be closed.

**Corrections.**

1. **The label on F12.9 is read /START, not /ST XPLY (changes the
   logic; still uncertain).** Box (735,2003,800,2030). There are five ink
   shapes under one overbar 53 px long: S, T, a slanted shape, a wider
   slanted shape with two legs, and a T with a flat top. The /START label
   at edge pin 4, (2030,1962,2095,1988), has the same five shapes, the
   same slant of the third and fourth and the same 53 px overbar. The
   real /ST XPLY on sheet 11, `wheels-sch-p11.png` (1300,420,1415,450), is
   66 px long, has a clear word gap after "ST", four letters after it and
   a forked Y; the X PLY label on this sheet, (1920,1408,1990,1438), shows
   how this drafter draws X, P, L and Y, and none of those shapes is in
   the F12.9 label. Alternatives kept: **/START** (by the glyphs) or **/ST
   XPLY** (only if P and L have run together and the
   word gap is lost). The trace's argument from TP140 stands as an
   argument about behaviour and is not answered: with /START on
   F12.9 the X PLY wire would rise at the start of a game, which does not
   fit "Rises HI when extended play score is reached". So the glyphs and
   the probe note disagree. The drawn wire itself
   is certain: F12.9 goes only to this label.
2. **U6 can be closed: (2349,1832) is a plain crossing.** The D8.11 riser
   is 5 px wide in every row from y=1818 to y=1847 except the three rows
   of the horizontal line itself. The slight thickening is the size of the
   one at the plain crossing (2322,1777). No change to the wiring.
3. **The ANTI-STATIC block has no dashed outline of its own.** The dashed
   lines at x≈2938 and y≈1933 are the right side and the bottom of one
   dashed frame around the whole circuit: left side x≈867–875, top
   y≈903 (left) to y≈923 (right), right side x≈2938–2950, bottom y≈1913
   (left) to y≈1935 (right); corners (875,903), (2950,923), (2938,1935),
   (867,1913). The trace does not mention this frame. Everything drawn
   outside it is a label, an edge pin or a riser to one. It carries no
   visible caption. No change to the wiring.
4. **Box of the /COIN label.** (1195,790,1300,830) is in the pixels of a
   crop, not of the page. On the page the label is at (838,820,885,845)
   and the circled 5 at (930,820,970,860). The riser x≈823 is right.
5. **H2 input bracket.** It is at x≈2730, from (2730,1528) to
   (2730,1555), not x≈2687. The connection is right.
6. **J12 on the layout.** The layout print (200,760,460,880) does not
   read a sure "7408": its last digit can be 6 or 8 (as
   `docs/index/BOARD_LAYOUT.md` already says). The sheet settles it
   without the layout: no output bubble, so not a 7400; two-input gates on
   pins 4,5→6 and 9,10→8, so not a 7406; the printed last digit on both
   symbols is a filled double loop, unlike the open 0 of J10 and H12.
   J12 = 7408 stands.
7. **Bubbles drawn as blots.** The output bubbles of H12 9,10→8
   (1365,1655,1385,1678) and of H2 (2825,1530,2845,1555) are solid ink
   blots, not open circles. They are read as bubbles because both gates
   are printed 7400 and the blot sits where the bubble belongs; J12's
   outputs have no ink there at all. H2's printed "7400" has its last two
   digits filled in (2770,1540,2830,1560). No change.
8. **Smaller notes.** (a) The designator inside the second E8 box,
   (1745,1055,1780,1085), is a blot; it is E8 by its pins 10, 11, 12, 13,
   9, 8. (b) The pin numbers 8 and 9 of F12 (1120,1400,1140,1450) and of
   E10 (1940,1700,1965,1750) are blots; they follow from the other pins
   of each half. (c) There is a small swelling on the A3.3 riser at
   (1297,990), 8 px wide against 6, with no wire to it: an ink spot, not
   a junction. (d) The tiny label under the M9.3 wire,
   (2590,1330,2635,1345), is lower-case handwriting that looks like
   "Warning"; uncertain. (e) The node (2770,1821) of the ANTI-STATIC
   block is a drawn dot (the line widens to 12 px), so the +5 capacitor,
   the capacitor to ground, the 1K and the row to the 470 Ω do meet
   there, as the trace says.

**Netlist.** Every `chip`, `part` and `net` line was compared with the
tables: they agree, pin for pin. Lines that must change:

- Header line `#   U1  the label on F12.9 is taken as /ST XPLY; the
  alternative is /START.`: turn it round (taken as /START by the
  glyphs; the alternative is /ST XPLY).
- `net /STXPLY F12.9 BOARD   # label reading: U1`: the label is /START.
  Either `net /START F12.9 BOARD` as a net of its own with the drawn
  label, or F12.9 added to `net /START EC4 R_START E10.9 D8.12 BOARD`.
  The scan shows no wire between the two; they share only the name. The
  /START row has two output labels, (1960,1997,2010,2010) and
  (1960,2023,2010,2037), and the F12.9 label is an input with an open
  chevron, so joining them by name is the natural reading, but it is a
  reading of labels and not of a wire.
- Header line `#   U6  the /TILT rail does not join the D8.11 riser where
  they cross.`: no longer open; it is a plain crossing.
- Not wrong, but uneven: E9.6 and E9.8 have no wire and are not in the
  file, while L9.2 is listed as `net NC`. If unconnected pins are meant
  to be listed, add `net NC E9.6 E9.8`.

**Checked and confirmed** (each on new crops):

- A3: pins 8 and 4 to +5 (1185,945), 1 to ground, 7 at the node
  (1072,1045), 6 at the node (1072,1157), 2 by x≈1012, y≈1270, x≈1222;
  output 3 to COIN and to C9.11; C9 11→10 to the dot (1517,1176).
  Crops (960,780,1520,1320), (440,780,1000,1260).
- E8 and E9, every pin row, and Q against /Q: E8.5 (Q) to E8.12 and pad
  9, E8.6 (/Q) to pad 2, E8.9 (Q) to pad 8, E8.8 (/Q) to pad 3, E9.5 (Q)
  to E9.12 and pad 6, E9.9 (Q) to pad 5, E9.6 and E9.8 (/Q) without a
  wire. Crops (1540,1000,1800,1230), (1530,1280,1800,1470).
- The nine pads: 9–7 solid and 8–7 dashed; 3–1 solid and 2–1 dashed;
  5–4 solid and 6–4 dashed. Crops (1810,960,2030,1180),
  (1810,1250,2030,1370). The digits of pads 8 and 9 are blots (U2
  stands).
- The dots (1587,1234), (1685,1235) and (1755,1207) are drawn dots; the
  E8.1 line ends at y≈1205 and does not reach (1587,1234); nothing joins
  (1755,1207) to the corner (1755,1236). Crop (1500,1160,1790,1280).
- (898,1420) is a drawn dot; (1792,1712) and (1995,1112) are plain
  crossings; the corners (1625,1487) and (1654,1488) are 23 px of white
  paper apart. Crops (860,1385,940,1460), (1750,1640,1880,1760),
  (1950,1070,2040,1150), (1590,1450,1700,1520).
- The E8.5 loop crosses the +5 line of E8.10 at (1758,982) without a dot.
- The /TILT rail: all seven pieces, the dots (1375,1315), (1583,1458),
  (922,1717), (1075,1720), (920,1843), (2055,1900).
- F12, both halves: 5 (Q) to H12.5, 6 (/Q) to H12.9 and L10.10, 3 (Q) to
  J10.5, 2 (/Q) to L10.9 and the 5.6K; 10 to J12.6, 13 to the J12.8 row,
  12 from H12.6, 8 from ACTIVE, 1 to +5, 4 and 11 to ground.
  Crops (1080,1380,1320,1620), (1470,1490,1700,1730).
- J10, both J12 gates (no bubble, 7408), both H12 gates, K11 5→6 and
  9→8, L10, F11 (NOR symbol, pins 9, 11, 10 from the top, 9 and 10 tied
  on x≈1369; pin 11's row crosses that vertical at (1369,1835) without
  a dot), with all their wires.
  Crops (980,1600,1220,1710), (1310,1490,1550,1760), (960,1720,1520,2080).
- E10: 8 from ACTIVE at the dot (1862,1713), 9 from /START, 11 to
  ground, 10 from F11.8, 5 (Q) to the IGNTN vertical, 6 (/Q) to /IGNTN.
  D8 12,13→11 to TLTSTR. The D8.13 riser crosses the /START row at
  (2054,1870) without a dot, and the /START vertical crosses the /TILT
  row at (2027,1898) without a dot.
- M10: pins 7, 2, 6 on the left, 8 on top, 3 and 4 on the right, 1 and 5
  below; all wires as in the table. The digits 2 and 5 are blots (U7
  stands). L9: 1, 12, 4, 13, 3 as in the table; /Q has no wire.
- The designator at (2610,1495,2700,1585): an L and a figure that is
  filled below and open at the upper right. That is a 6 rather than an
  8, but it is a blot and the glyph alone does not exclude 8 or B. With
  the layout row L (1000,330,1900,460), which reads 7493, 7493, 7400,
  74107 from L8 to L5, L6 stands.
- B3's four inverters and the four TIP32 stages; the B3.8, B3.4 and B3.6
  risers cross the emitter rail at (2300,1187), (2453,1187) and
  (2610,1187) without dots. M9: all pins.
- The ANTI-STATIC block's wiring as described (values not).
- All off-sheet labels and their risers, and the nine probe notes.
- The right edge: the CASTOP riser at x≈3293–3297 from y≈828 to y≈1502
  is the last ink before the paper's edge; nothing else is drawn right
  of x≈3190 between y=780 and y=2080. Crop (3200,780,3300,1560).
- More than 40 further crossings measured as plain, among them all crossings of the
  long risers x≈573, 648, 813, 897, 927, 955 with the rows y≈1420,
  1450, 1548, 1657, 1777, and of the right-hand risers with the rows
  y≈1502, 1543, 1625.

**Could not verify.**

- Which reading of the F12.9 label is the true one (correction 1).
- The digits of pads 8 and 9 (U2), of M10 pins 2 and 5 (U7), B3's "04"
  or "06" (U8), the /START pull-up's value (U9: three or four shapes at
  (1819,1850,1857,1862) that cannot be read), the spellings in U10, the
  small label on the K11.9 wire (U5; it is 33 px long, like the /TLT
  label at pin 19, which favours /TLT), the overbar of /TLT at pin 19.
- The values and part types in the ANTI-STATIC block (U12) and the three
  10K at A3 (U13).
- Whether the solid and dashed jumper links mean "fitted" and
  "alternative" (U3, U4): the sheet does not say.
- The cut ends of probe notes 142, 143 and 144 (U11).

## After the review

12 November 2026, by the session that wrote the trace. All of the review's
corrections are accepted. For U1 the glyphs (the review) and the function
(test point 140, this trace) disagree, so neither reading is built in:
the netlist keeps the wire on F12.9 as a net of its own under its drawn
label /START, the module has a separate input for it, and the testbench
runs both connections (`docs/SHEET_09_LOGIC.md`, "Not established"). U6 is
closed. The netlist also lists E9.6 and E9.8 as not connected.

## Conventions

- Boxes are `(x0,y0,x1,y1)` in pixels of the sheet image. Single points are
  `(x,y)`, good to about 4 px.
- `/NAME` is an overbar. `Xn.p` is pin p of the IC at board position Xn.
- **Check** column: "clear" means read without doubt. "wire" means the
  printed number or label is blurred but the wire was followed end to end.
  "uncertain" rows point to the Unresolved list (U1…).
- A junction needs a dot. Thick lines ending in a circled number are
  test-point leaders, not wires.
- The scan is cut at the right edge at x≈3298. Nothing right of x≈3290 can
  be read (U11).

## Evidence boxes

| What | Box |
|---|---|
| Probe notes 136–141 | (150,300,1900,470) |
| Probe notes 142–144 (cut at the edge) | (1880,300,3300,520) |
| OT, GMCKLD, /COIN labels and their risers | (440,780,1000,1260) |
| A3 555 and its parts, COIN label, TP136, C9 | (960,780,1500,1320) |
| E8, E9, jumper pads 1–9 | (1460,940,2060,1460); pads (1820,960,2060,1200) |
| Coin clock junctions between E8 and E9 | (1480,1160,1820,1300) |
| 1N4004, 2.2K, /TILT rail | (1280,1200,1560,1480) |
| Long risers at the left | (440,1240,1000,1700); junction (780,1290,1000,1470) |
| F12 (first half), J10, J12, H12 | (960,1300,1500,1760); gate prints (980,1610,1200,1710), (1320,1490,1540,1750) |
| F12 (second half), L10, K11, E9 clears | (1460,1400,2000,1900); (1590,1440,1890,1740) |
| ACTIVE and "/START" labels, bottom left | (440,1660,1000,2060); label (700,1980,840,2050) |
| K11 9→8, F11, TILT label | (960,1720,1500,2060) |
| /START pull-up, edge pin 4, /START labels | (1460,1860,2100,2060); (1940,1940,2160,2050) |
| B3 inverters, TIP32 drivers | (1960,960,2520,1480), (2480,960,3000,1480) |
| Lamp labels and edge pins 8, 9, 13, 14 | (2180,780,2900,1000) |
| M10 555, GAME TIME pot, E10, D8 | (1880,1440,2420,1960); M10 pins (2180,1490,2420,1690) |
| Crossing of the /TILT rail and the D8.11 riser | (2280,1770,2440,1920) |
| L9, "L6" gate, H2 | (2380,1440,2900,1960); (2440,1490,2880,1660); designator (2610,1495,2700,1585) |
| M9 555, B3 5→6, TP144 | (2480,960,3000,1480); (2500,1280,2660,1370) |
| ANTI-STATIC block | (2640,1690,3040,1960) |
| Top-right labels | (2860,780,3300,1200); (2880,790,3300,890) |
| Right-hand risers and where they turn | (2860,1160,3300,1640), (2860,1600,3300,2000) |
| IGNTN label, G.O. RELEASE, /TLT, edge pins 2 and 19 | (2300,1900,2700,2010), (2440,1900,3300,2060) |
| Board layout, J12 | `wheels-ops-p06.png` (200,760,460,880) |
| Board layout, row L (L9 … L5) | `wheels-ops-p06.png` (1000,330,1900,460) |

## Designators and parts

| Pos | Part printed | Sections on this sheet | Layout | Check |
|---|---|---|---|---|
| A3 | 555 | whole | 555 | clear |
| C9 | "04" | 1 inverter (11→10) | 7404 | clear |
| E8 | "(74)" | both D flip-flops | 7474 | clear |
| E9 | "(74)" | both D flip-flops | 7474 | clear |
| F12 | "(107)" | both JKs | 74107 | clear |
| H12 | 7400 | 2 NANDs (4,5→6; 9,10→8) | 7400 | clear; the H is drawn like an N (no row N) |
| J10 | 7400 | 1 NAND (4,5→6) | 7400 | clear |
| **J12** | **7408** | 2 **AND** gates (4,5→6; 9,10→8) | 7408? | settled, see below |
| K11 | "04" | 2 inverters (5→6; 9→8) | 7404 | clear |
| L10 | 7400 | 1 NAND (9,10→8) | 7400 | clear |
| F11 | 7427 | 1 NOR (9,10,11→8) | 7427 | clear |
| E10 | "(107)" | 1 JK (8,9,10,11,5,6) | 74107 | clear |
| D8 | 7400 | 1 NAND (12,13→11) | 7400 | clear |
| B3 | "04" or "06" | 4 inverters (11→10; 9→8; 3→4; 5→6) | 7406 | type from the layout and table (U8) |
| M10 | 555 | whole | 555 | clear |
| L9 | (no type printed) | 1 JK (1,12,4,13,3) | 74107 | clear |
| **L6** | 7400 | 1 NAND (1,2→3) | 7400 | settled, see below |
| H2 | 7400 | 1 NAND (1,2→3), inputs tied | 7400 | clear; H drawn like N |
| M9 | "555" (blurred) | whole | 555 | clear |

**J12 is a 7408 (settled, 12 November 2026).** Both J12 symbols,
(1090,1625,1190,1700) and (1440,1670,1530,1745), are AND bodies with **no
output bubble**: the output line leaves the curve directly. On the same
crops J10, H12, L10, D8 and the L6 gate have a clear bubble. The printed
number under "J12" ends in a closed double loop, "7408", while the gates
next to it end in an open "0" ("7400"); crops (980,1610,1200,1710) and
(1320,1490,1540,1750). Pins 4,5→6 and 9,10→8 fit the 7408. The
troubleshooting table says 7408, and the layout print (200,760,460,880)
reads "7408" with a double-loop last digit. The index's "7400" was a
misreading. [Review: the layout digit can be 6 or 8; the sheet alone
settles 7408, see Review, correction 6.]

**"L8 7400" is L6 (settled, 12 November 2026).** The designator at
(2610,1495,2700,1585), enlarged 14 times, is an "L" and a figure with an
open curved top and one closed lower loop: a **6**, not an 8 [Review:
the figure is a blot, filled below and open at the upper right; 6 is the
better reading but the glyph alone does not exclude 8; the layout
evidence below is what settles L6]. Evidence
beyond the glyph: (a) L8 is a 7493 on sheet 1, on the layout and in the
table; (b) the layout's row L reads, from L9 to L5, 74107, 7493, 7493,
**7400**, 74107 (crop above), so the 7400 is L6, next to L7; (c) the sheet 2
index uses three gates of L6 (13,12→11; 4,5→6; 10,9→8), which leaves
exactly the gate 1,2→3, and the gate drawn here has pins 2, 1 and 3. L7
and L8 are the V counter on sheet 1 and are not on this sheet.

## Coin input: A3 555, C9

Box (960,780,1500,1320). No part has a drawn reference; the names in the
netlist are made from what each part connects to.

| Part / pin | Connection | Check |
|---|---|---|
| /COIN, edge pin 5 | label (1195,790,1300,830) [Review: that box is in crop pixels; on the page the label is at (838,820,885,845)] with an arrow to the circled 5; riser x≈823 from y≈842 down to y≈1182, then right | clear |
| 10K (first) | +5 (932,945) to the /COIN row, dot (932,1182) | value blurred ("10K"), wire clear |
| .001 MF | on the row y≈1182, between x≈965 and x≈985 | clear |
| 10K (second) | +5 (1015,935) down x≈1015 to the dot (1015,1183), the capacitor's right side | value blurred, wire clear |
| A3.2 (trigger) | from the dot (1015,1183) down x≈1012 to y≈1270, right to x≈1222, up to pin 2 at the box bottom (1222,1118) | wire (digit blurred) |
| 2.2M | +5 (1072,940) to the node (1072,1045) | clear |
| A3.7 | the node (1072,1045), on y≈1045 | clear |
| 10K (third) | from the node (1072,1045) to the node (1072,1157) | value blurred |
| A3.6 | from the node (1072,1157) right to x≈1113, up to y≈1087, right to the pin | clear |
| .01 MF | from the node (1072,1157) to ground | clear |
| A3.8, A3.4 | +5 (1185,945); pin 4 by a loop on y≈975 | clear |
| A3.1 | ground | clear |
| A3.5 | not drawn | – |
| A3.3 (output) | dot (1295,1087); up x≈1297 to y≈807 and left to the label **COIN** (1205,785,1290,815), arrow out; down to y≈1175 and right to C9.11. TP136 leader ends at (1297,1085) [Review: confirmed; the swelling on this riser at (1297,990) is an ink spot with no wire, not a junction] | clear |
| C9 11→10 | "04"; output on y≈1175 to the dot (1517,1176) | clear |

A3 is a one-shot: a falling /COIN makes a negative spike on pin 2 through
the .001 MF. The timing parts are 2.2M + 10K into .01 MF.

## E8 and E9, 7474, and the jumper pads

Box (1460,940,2060,1460). Pinout check (7474): 1 /CLR, 2 D, 3 CK, 4 /PR,
5 Q, 6 /Q; 13 /CLR, 12 D, 11 CK, 10 /PR, 9 Q, 8 /Q. The boxes mark pins
4/10 "PR" with a bubble at the top and 1/13 "CLR" with a bubble at the
bottom, Q at the upper right, /Q at the lower right: correct.

Net **coin clock** (unlabelled): C9.10, dot (1517,1176); the vertical
x≈1517 runs up to E8.3 (y≈1077) and down to y≈1234; the row y≈1234 runs
right through the dots (1587,1234) and (1685,1235) to the corner x≈1755.

| Pin | Connects to | Check |
|---|---|---|
| E8.4 (/PR) | +5 (1592,945); dot (1592,980) | clear |
| E8.2 (D) | the same +5, by the loop y≈980, x≈1520, y≈1048 | clear |
| E8.3 (CK) | coin clock | clear |
| E8.1 (/CLR) | down x≈1587 to y≈1205, right on y≈1207 through the dot (1755,1207) to x≈1965, down to the dot (1963,1335) on the CRDT row | clear |
| E8.5 (Q) | row y≈1050 to the dot (1687,1050), then E8.12; from the dot up x≈1687 to y≈982, right to x≈1827, down to pad **9** at (1870,1010) | clear |
| E8.6 (/Q) | right to x≈1658, down to y≈1179, right to x≈1825, up to y≈1152, right to pad **2** (1868,1152) | clear |
| E8.10 (/PR) | +5 (1760,945) | clear |
| E8.12 (D) | E8.5 | clear |
| E8.11 (CK) | down x≈1685 to the dot (1685,1235): coin clock. The vertical ends at that dot; the line below it at x≈1685, y 1263–1332, is E9's loop and is separate (white paper y 1240–1260) | clear |
| E8.13 (/CLR) | down to the dot (1755,1207): same net as E8.1 | clear |
| E8.9 (Q) | row y≈1053 to pad **8** (1870,1053) | clear |
| E8.8 (/Q) | row y≈1110 to pad **3** (1868,1110) | clear |
| E9.4 (/PR) | up x≈1587 to the dot (1587,1234): coin clock. The E8.1 line above (x≈1587, ends y≈1205) is separate | clear |
| E9.2 (D) | left to a ground symbol (1472,1345) | clear |
| E9.3 (CK) | left to x≈1515, up to y≈1262, right to x≈1657, down: the vertical x≈1657 (net K11.6, below) | clear |
| E9.1 (/CLR) | down to the dot (1583,1458) on the /TILT rail | clear |
| E9.5 (Q) | row y≈1332 to the dot (1685,1332), then E9.12; from the dot up x≈1685 to y≈1263, right to x≈1823, down to y≈1292, right to pad **6** (1865,1292) | clear |
| E9.6 (/Q) | not connected | clear |
| E9.10 (/PR) | up x≈1755 to the corner (1755,1236): coin clock | clear |
| E9.12 (D) | E9.5 | clear |
| E9.11 (CK) | row y≈1362 to the dot (1657,1362) on the vertical x≈1657 | clear |
| E9.13 (/CLR) | down to y≈1458, the right end of the /TILT rail | clear |
| E9.9 (Q) | row y≈1335 to pad **5** (1865,1337) | clear |
| E9.8 (/Q) | not connected | clear |

**Jumper pads** (1820,960,2060,1340). A drawn solid bracket is a fitted
jumper, a dashed line the alternative.

| Common pad | Net | Solid to | Dashed to | Check |
|---|---|---|---|---|
| 7 | **ACTIVE** (label at the pad) | 9 = E8.5 | 8 = E8.9 | pads 8 and 9: the digits are blots; which is which follows from the order and from the ops sketch (U2) |
| 1 | **G.O.** (label at the pad) | 3 = E8.8 | 2 = E8.6 | digits clear |
| 4 | **CRDT** (label under the pad) | 5 = E9.9 | 6 = E9.5 | digits clear; solid/dashed differ from the ops sketch (U3) |

- ACTIVE: from pad 7 right to x≈1995, down the vertical x≈1995 (TP137
  leader at (1995,1047)) to y≈1392, left to x≈1863, down x≈1863 to the dot
  (1863,1713) (E10.8), on down to y≈1783, left on y≈1778 to x≈893, up
  x≈896 to the dot (898,1420). The row y≈1420 runs from x≈575 to F12.8;
  x≈572 runs down to the label **ACTIVE** (560,1975,660,2000), arrow out.
- G.O.: from pad 1 on y≈1112, across the ACTIVE vertical at (1995,1112)
  with no dot, to B3.11. TP138 leader at (2020,1112).
- CRDT: from pad 4 on y≈1337 through the dot (1963,1335) (the E8 clears)
  to B3.9. TP139 leader at (2018,1337).

## The /TILT rail

One net, pulled up, drawn in several pieces.

| Piece | Where | Check |
|---|---|---|
| 1N4004 | from +5 (1375,1222) down to the dot (1375,1315); the diode bar is toward +5 | clear |
| 2.2K | from +5 (1418,1225) down and left to the same dot | value "2.2K" blurred |
| to the E9 clears | from the dot down x≈1375 to y≈1455, right on y≈1458 through the dot (1583,1458) to x≈1752 | clear |
| to the left | from the dot left on y≈1312 to x≈927, down x≈925 through the dots (922,1717) and (920,1843) to y≈1887 | clear |
| J12.5, J12.10 | from the dot (922,1717) right on y≈1720 through the dot (1075,1720) (up to J12.5) to J12.10 | clear |
| K11.9 | from the dot (920,1843) right on y≈1845; the wire carries a small label (1085,1825,1140,1845), read **/TLT** or **/TILT** (U5) | wire clear |
| D8.13 and beyond | from (922,1887) right on y≈1890–1898 to the dot (2055,1900): D8.13; up x≈2053 to y≈1830, right on y≈1832 across x≈2349 and x≈2377 (U6) to x≈2630, up to y≈1723, right to the anode of the ANTI-STATIC device at (2686,1722) | wire clear, one crossing uncertain (U6) [Review: (2349,1832) is a plain crossing by the pixel profile; U6 can be closed] |

The verticals x≈927 and x≈955 cross the rows y≈1420 and y≈1449 with no
dot (crop (780,1290,1000,1470)).

## F12, 74107, and the gates around it

Pinout check (74107): 1 J, 12 CLK, 4 K, 13 /CLR, 3 Q, 2 /Q; 8 J, 9 CLK,
11 K, 10 /CLR, 5 Q, 6 /Q. Clock on the falling edge.

**F12, pins 8, 9, 10, 11, 5, 6.** Box (1130,1390,1200,1515).

| Pin | Connects to | Check |
|---|---|---|
| 8 (J) | ACTIVE, row y≈1420 | clear |
| 9 (CLK) | row y≈1449 from x≈813; x≈810 runs down to y≈2023 and left to the input label at (715,2000,815,2035), open chevron. The label is read **/ST XPLY**, not /START (U1) [Review: by the glyphs the label is /START: five shapes under a 53 px overbar, like the /START label at edge pin 4; /ST XPLY stays as the alternative; see Review, correction 1] | wire clear, label uncertain |
| 11 (K) | ground (1093,1505) | clear |
| 10 (/CLR) | down x≈1162 to y≈1593, right to x≈1218, down to y≈1663, left to J12.6 | clear |
| 5 (Q) | right to x≈1303, down to y≈1525, right to H12.5 | clear |
| 6 (/Q) | right to x≈1275, down through the dot (1275,1595) to y≈1680, right to H12.9; from the dot right on y≈1595 to x≈1457, down to y≈1667, right to x≈1624, up to y≈1572, right to L10.10 | clear |

**F12, pins 1, 12, 4, 13, 3, 2.** Box (1520,1510,1590,1630).

| Pin | Connects to | Check |
|---|---|---|
| 1 (J) | +5 (1483,1513) | clear |
| 12 (CLK) | H12.6, by x≈1457 (y 1540–1568) and the row y≈1570 | clear |
| 4 (K) | ground (1483,1625) | clear |
| 13 (/CLR) | down x≈1552 to the dot (1552,1712) on the J12.8 row | clear |
| 3 (Q) | right to x≈1625, up to y≈1487, left on y≈1485 to x≈1333, up to y≈1353, left to x≈955, down to y≈1633, right to J10.5. The corner at (1625,1487) is not joined to the E9 clock corner at (1654,1488): white paper between (crop (1590,1440,1890,1740)) | clear |
| 2 (/Q) | right on y≈1600 to the dot (1652,1600), then L10.9; from the dot up x≈1652 to y≈1517, right on y≈1517 to the top of the left 5.6K at (1903,1518) | clear |

**Gates.**

| Gate | Inputs | Output | Check |
|---|---|---|---|
| J10 5,4→6 NAND | 5 = F12.3; 4 = **OT** (label (455,820,525,850), open chevron; riser x≈522 down to y≈1657, right) | J12.4 | clear |
| J12 4,5→6 AND | 4 = J10.6; 5 = /TILT | F12.10 | clear |
| H12 5,4→6 NAND | 5 = F12.5; 4 = **GMCKLD** | F12.12 | clear |
| H12 10,9→8 NAND | 10 = GMCKLD; 9 = F12.6 | J12.9, by x≈1412 and y≈1695 | clear [Review: the output bubble at (1365,1655,1385,1678) is a solid blot, read as a bubble because the gate is printed 7400] |
| J12 9,10→8 AND | 9 = H12.8; 10 = /TILT | row y≈1712: dot (1552,1712) F12.13; dot (1650,1712), up to K11.5; on to x≈1832, up to y≈1658, right to x≈2055, down to y≈1802, right to x≈2322, up to y≈1748, right to x≈2504, up to L9.13 | clear |
| K11 5→6 | J12.8 | dot (1790,1657) on the vertical x≈1792 | clear |
| L10 10,9→8 NAND | 10 = F12.6; 9 = F12.2 | right to x≈1821, up to y≈1433, right on the row labelled **X PLY** (1925,1415,1985,1435) to B3.3. TP140 leader at (1990,1433) | clear |
| K11 9→8 | /TILT | dot (1312,1847): to F11.11; down x≈1312 to y≈2002, left to the label **TILT** (1220,1985,1295,2010), arrow out | clear |
| F11 9,11,10→8 NOR | 9 and 10 = net K11.6 (vertical x≈1369, dot (1369,1807)); 11 = K11.8 | right on y≈1837–1842 to x≈1985, up to E10.10 | clear |

- GMCKLD: label (555,820,665,850), open chevron; riser x≈648 down to
  y≈1545, right on y≈1548 through the dot (1247,1550) to H12.4; from the
  dot down x≈1247 to y≈1650, right to H12.10.
- Net K11.6: the vertical x≈1792 runs from the corner (1792,1488) down
  through the dot (1790,1657) to y≈1755. Upward: left on y≈1488 to x≈1655,
  up x≈1657 through the dot (1657,1362) (E9.11) to y≈1262 (E9.3).
  Downward: left on y≈1752 to x≈1370, down x≈1369 to F11.9 and F11.10.
  It crosses the J12.8 row at (1792,1712) with no dot.
- The ACTIVE vertical x≈1863 crosses the rows y≈1433, 1517 and 1658 with
  no dot; the L10.8 riser x≈1821 crosses y≈1517 with no dot.

## Start: E10 74107, D8

| Pin | Connects to | Check |
|---|---|---|
| +5, resistor | +5 (1757,1868), a resistor, then the row y≈1868. The value print is unreadable (U9) | wire clear |
| /START row | y≈1868–1870: dot (1885,1868) up x≈1887 to y≈1743 and right to E10.9; on to the dot (2027,1870): D8.12; down x≈2027 to y≈1983 and right to the label **/START** and the circled **4** (2030,1955,2135,1990); dot (2027,2010) to a **/START** label, arrow out; end (2027,2038) to a second **/START** label, arrow out | clear |
| E10.8 (J) | ACTIVE, dot (1863,1713) | clear |
| E10.9 (CLK) | /START | clear |
| E10.11 (K) | ground (1935,1800) | clear |
| E10.10 (/CLR) | F11.8 | clear |
| E10.5 (Q) | row y≈1717 right to the dot (2378,1718) on the vertical x≈2378 | clear |
| E10.6 (/Q) | row y≈1773 right to x≈2575, up to y≈1625, right to x≈3150, up the riser x≈3157 to the label **/IGNTN** (3090,835,3175,865), arrow out | clear; overbar present |
| D8 12,13→11 NAND | 12 = /START; 13 = /TILT | right on y≈1888 to x≈2349, up to y≈1805, right to x≈2603, up to y≈1653, right to x≈3024, up the riser x≈3031 to the label **TLTSTR** (2950,850,3045,885), arrow out, note "TILT OR START" | clear |

Net **IGNTN** = E10.5: the vertical x≈2378 runs from y≈1553 to y≈1986.
Up: the dot (2378,1607) to M10.4; the corner (2378,1553) right to L9.1.
Down: left to the label **IGNTN** (2330,1960,2375,1990), arrow out. TP141
leader at (2378,1660).

## Game time: M10 555, L9, L6, H2

M10 pins as printed (2180,1490,2420,1690): left side 7, 2, 6 from the top;
top 8; right side 3 (upper) and 4 (lower); bottom 1 and 5.

| Part / pin | Connection | Check |
|---|---|---|
| GAME TIME 500K POT | top to +5 (2003,1500); wiper (2015,1577) right to x≈2058 | clear |
| 10K | from the wiper line up to y≈1478, right to the dot (2115,1478) | clear |
| M10.7 | from the dot (2115,1478) right to x≈2172, down to y≈1548, right to the pin | clear |
| 5.6K (right) | from the dot (2115,1478) down to the dot (2115,1577) | clear |
| M10.2 | the dot (2115,1577) | digit reads 2 or 3 (U7); wire clear |
| M10.6 | from the dot (2115,1577) down x≈2115 to y≈1605, right through the dot (2168,1605) | clear |
| 5 MF | from the dot (2168,1605) to ground; polarity mark on top | value "5 MF" blurred |
| M10.8 | +5 (2240,1480) | clear |
| M10.1 | ground | clear |
| M10.4 (reset) | IGNTN, dot (2378,1607) | clear |
| M10.5 (control) | down x≈2280 to y≈1745, left to x≈2113, up to y≈1632, left to the bottom of the left 5.6K (1903,1632). Top of that 5.6K: F12.2 | digit "5" blurred; by elimination the only pin left (U7) |
| M10.3 (output) | right to x≈2352, up to y≈1482, right to x≈2578, down to y≈1525, right to L6.2. TP142 leader at (2498,1482) | clear |
| L9.1 (J) | IGNTN | clear |
| L9.12 (CLK) | left to x≈2408, down to y≈1680, right on y≈1684 to x≈3177, up the riser x≈3184 to the label **CAMTN** (3105,805,3205,835), open chevron | wire clear; label spelling U10 |
| L9.4 (K) | ground (2437,1640) | clear |
| L9.13 (/CLR) | J12.8 | clear |
| L9.3 (Q) | L6.1 | clear |
| L9.2 (/Q) | a pin stub only | clear |
| L6 2,1→3 NAND | 2 = M10.3; 1 = L9.3 | to H2.1 and H2.2, tied by a bracket (2687,1528)–(2687,1568) [Review: the bracket is at x≈2730, (2730,1528)–(2730,1555); connection confirmed] | clear |
| H2 1,2→3 NAND | L6.3 | right on y≈1543 to x≈3068, up the riser x≈3073 to the label **GTCNT** (2985,825,3065,855), arrow out | wire clear; first letter G or B (U10) [Review: H2's output bubble (2825,1530,2845,1555) is a solid blot and the last two digits of its "7400" are filled in] |

## Lamps: B3 7406, four TIP32, M9 555

All four lamp stages are alike: B3 output, 560 Ω to the base, 10K from the
base to the emitter rail, collector up to the lamp label. The emitter rail
y≈1187 runs right to x≈2767, up to y≈1077, right to x≈2893 and up the
riser x≈2895 to **+PULS. D.C.** and the circled **10**, note "GAME CLOCK"
(2880,790,3060,830).

| B3 gate | Input | Lamp label, edge pin | Check |
|---|---|---|---|
| 11→10 | G.O. | G.O. LITE, 8 | clear |
| 9→8 | CRDT | CRDT LITE, 9 | clear |
| 3→4 | X PLY (L10.8) | XPLY LITE, 13 | label blurred |
| 5→6 (drawn pointing left) | M9.3; a tiny illegible label under the wire (2580,1335,2640,1360) [Review: lower-case handwriting that looks like "Warning"; uncertain] | WARN LITE, 14; TP144 leader at (2613,1232) | label blurred |

| M9 pin | Connection | Check |
|---|---|---|
| 8 | +5 (2722,1255) | clear |
| 1 | ground | clear |
| 3 | B3.5 | clear |
| 4 (reset) | left to x≈2620, down to y≈1457, right to x≈2692, down to y≈1500, right on y≈1504 to x≈3290, up the riser x≈3294–3296 to the label **CASTOP** (3215,805,3300,835), open chevron. The riser is the last thing visible before the cut edge (U11) | wire clear |
| 7 | the node between the 10K (from +5 (2833,1190)) and the 100K, (2833,1290) | clear |
| 2, 6 | tied, dot (2790,1387); the node under the 100K with the 5 MF to ground | clear |
| 5 | not drawn | – |

## ANTI-STATIC block

Box (2640,1690,3040,1960), inside its own dashed outline. [Review: it
has no outline of its own; the dashed lines at x≈2938 and y≈1933 are the
right side and bottom of a dashed frame around the whole circuit, see
Review, correction 3.] Analog; values
are blurred and marked uncertain as a group (U12).

- A three-lead device at (2686,1790), drawn as a filled triangle pointing
  down with letters A (top), K and G: read as an SCR. Anode: the /TILT
  rail. Cathode: the vertical x≈2671 down to y≈1988 and the label **G.O.
  RELEASE**, circled **2** (2675,1965,2775,2005). Gate: through "1K" to the
  node (2770,1821).
- Node (2770,1821): a capacitor ("2.2 MF TANT"?) up to +5 (2770,1722), a
  capacitor ("0.1 MF DISC"?) down to ground, 470 Ω to ground at x≈2811,
  and a capacitor ("2.2 MF TANT"?) to the node (2869,1821).
- Node (2869,1821): a resistor (value unread, "1.5K"?) up to the top rail
  at the dot (2869,1723), and 270 Ω to ground.
- Top rail y≈1723–1726: from a ground symbol (2812,1757) through a
  capacitor ("0.1 MF") to the dot (2869,1723), the dot (2911,1726) (a
  two-lead part down to ground, type unread), the corner (3023,1726), then
  down x≈3023 to the label **/TLT** and the circled **19**
  (3015,1970,3085,2000). TP143 leader at (3023,1835).

So edge pin 19 (the tilt switch) reaches the logic only through this
network and the SCR, which pulls the /TILT rail down toward edge pin 2.

## Off-sheet labels

| Label | Dir | Net | Check |
|---|---|---|---|
| OT | in | J10.4 | clear |
| GMCKLD | in | H12.4, H12.10 | spelling per sheet 7 |
| /COIN → 5 | edge | A3 input network | clear |
| COIN | out | A3.3 | clear, no overbar |
| ACTIVE | out | jumper pad 7 | clear |
| /ST XPLY ("/START" in the index) [Review: read /START by the glyphs; /ST XPLY is the alternative] | in | F12.9 | U1 |
| TILT | out | K11.8 | clear |
| /START → 4, /START ×2 | edge, out | the /START row | clear |
| IGNTN | out | E10.5 | clear |
| /IGNTN | out | E10.6 | clear |
| TLTSTR | out | D8.11 | clear |
| GTCNT | out | H2.3 | U10 |
| CAMTN | in | L9.12 | U10 |
| CASTOP | in | M9.4 | at the cut edge (U11) |
| G.O. LITE 8, CRDT LITE 9, XPLY LITE 13, WARN LITE 14 | edge | TIP32 collectors | – |
| +PULS. D.C. 10 | edge | emitter rail | – |
| G.O. RELEASE 2 | edge | SCR cathode | – |
| /TLT 19 | edge | anti-static network | overbar uncertain |

## Test points

| TP | Probe note (logic probe) | Where the leader ends | Fits the trace? |
|---|---|---|---|
| 136 | "Pulses HI when coin switch is operated." | A3.3 | yes |
| 137 | "Goes HI after the coin switch has been operated once or twice depending on the position of the coin-per-play adjustment." | ACTIVE | yes: pad 9 = one coin, pad 8 = two |
| 138 | "Same as TP137 except drops LO." | G.O. | only with pad 2 for one coin (U4) |
| 139 | "Goes HI when coin switch is operated. Stays HI for one or two games depending on the position of the games-per-coin adjustment." | CRDT | yes: pad 6 = one game, pad 5 = two |
| 140 | "Rises HI when extended play score is reached." | X PLY (L10.8) | yes, with /ST XPLY on F12.9 (U1) [Review: the glyphs read /START, which does not fit this note; unresolved, see Review, correction 1] |
| 141 | "If TP137 is HI, this TP goes HI when start switch is operated." | IGNTN (E10.5) | yes |
| 142 | "Pulses as time count…" (cut) | M10.3 | yes |
| 143 | "HI during game ov… pulsing when C Car is on CRT. F… mode." (cut) | the /TLT line to edge pin 19 | not checked (analog) |
| 144 | "Pulses slowly durin…" (cut) | B3.6 | yes: M9 is a slow oscillator |

## Corrections to the index

1. **L8 7400 → L6 7400** (above).
2. **J12 7400 → 7408**, AND gates (above).
3. The "/START" input at (715,2000,815,2035) is read /ST XPLY (U1).
   [Review: the index's /START fits the glyphs better; see Review,
   correction 1.]
4. X PLY is the output of L10.8, not an input from sheet 11.
5. The "TILT" label at (1220,1985,1295,2010) is an output (K11.8).
6. The "COIN" label is an output (A3.3).
7. The "WARNING?" wire is M9.3 to B3.5.
8. TP141 is on the IGNTN vertical; TP142 on the M10.3 wire; TP144 on B3.6.

## Unresolved

- **U1. The label on F12.9**, (700,1980,840,2050): five or six blotted
  glyphs under an overbar, starting "ST" and ending in a T-like stroke.
  Alternatives: **/ST XPLY** or **/START**. The glyphs cannot settle it.
  Evidence for /ST XPLY: sheet 11 outputs /ST XPLY ("SET XTRA PLAY") and
  no other sheet's index reads it; this sheet already carries /START as a
  net with two output labels, so an input label for it would be redundant;
  and TP140 ("rises HI when extended play score is reached") fits only
  this reading, because with /START on F12.9 the X PLY wire would rise at
  every start. Taken as /ST XPLY; the module keeps a parameter for the
  other reading.
  [Review: five shapes, S T A R T, not "five or six", under a
  53 px overbar, matching the /START label at (2030,1962,2095,1988) and
  not the /ST XPLY of sheet 11 (66 px, word gap, forked Y). By the glyphs
  it is /START. The TP140 argument is not answered. Still unresolved.]
- **U2. Pads 8 and 9**, (1850,985,1900,1075): both digits are blots. The
  upper pad is taken as 9 because the ops manual sketch draws 9–7 solid
  and 8–7 dashed, as here.
- **U3. CRDT jumper as drawn:** solid bracket 5–4, dashed 6–4, at
  (1855,1270,1975,1350). The ops manual sketch draws 4–6 solid. The sheet
  shows the "2 Play per Coin" setting, the sketch "1 Coin per Play".
- **U4. G.O. jumper against TP138.** As drawn (1–3), G.O. = E8.8, which
  drops only after the second coin, while ACTIVE (7–9) rises after the
  first. TP138 says G.O. drops when ACTIVE rises; that holds for 7–9 with
  1–2, or 7–8 with 1–3. The ops manual gives 1–3 with 7–9 for both of its
  settings. Either pads 2 and 3 are swapped on the sheet, or the G.O. lamp
  really stays on in the one-coin setting. Not settled; G.O. only feeds
  the lamp. The jumpers are module parameters.
- **U5. The small label on the K11.9 wire**, (1085,1825,1140,1845): "TLT"
  or "TILT" under a bar that merges with the letters.
- **U6. Crossing at (2349,1832)**: the /TILT row crosses the D8.11 riser.
  There is a slight thickening, smaller than the sheet's dots (compare
  the dot (2378,1607)). Read as no junction: a junction would tie the
  output D8.11 to its own input D8.13. Crop (2280,1770,2440,1920).
  [Review: settled as a plain crossing by the pixel profile: the riser
  is 5 px wide in all rows y=1818–1847 outside the horizontal line.]
- **U7. M10 pin digits** "2" (left middle) and "5" (bottom right) are
  blurred; they follow from the 555's remaining pins and functions.
- **U8. B3's type print** reads "04" or "06" on all four symbols
  (for example (2030,1080,2130,1160)). 7406 from the layout and the
  troubleshooting table; open-collector outputs suit the 560 Ω base
  resistors.
- **U9. The /START pull-up's value**, (1740,1850,1900,1890): unreadable.
- **U10. Spellings:** GTCNT (first letter G or B), CAMTN (second letter A
  or R; sheet 8's index reads CAMTN), /IGNTN, GMCKLD. Crop
  (2880,790,3300,890).
- **U11. The cut right edge.** The page ends at x≈3298. Lost: the ends of
  probe notes 142, 143 and 144 (1880,300,3300,520), and anything drawn
  right of the CASTOP riser at x≈3294–3296 (crop (3200,780,3300,1560)).
  The CASTOP label, its riser and its wire to M9.4 are visible whole, and
  no wire of this sheet runs into the edge, so no net is known to be
  lost.
- **U12. ANTI-STATIC values and part types** (2640,1690,3040,1960): the
  capacitor and resistor values, the two-lead part at (2911,1750) and the
  type of the three-lead device are not read with certainty.
- **U13. Resistor values at A3** (the three "10K") are blurred; "2.2M",
  ".001 MF" and ".01 MF" are legible.
