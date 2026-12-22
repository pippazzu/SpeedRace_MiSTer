# Sheet 7: GAME TIME GEN. / SCORE GEN. & MULTIPLEXER

Source: Midway Wheels schematics, sheet 7. Image:
`schematics/wheels/wheels-sch-p07.png`, 3300 × 2550 pixels, 300 dpi. The
right edge of the scan cuts the page at x≈3290. On this sheet the cut takes
only text: the ends of the TP120-TP127 probe notes and the caption under
the output label ("SCORE VID..."). Every drawn wire ends inside the image
(checked along x 3100-3300, y 950-2250); no wire runs off the cut, so no
wire needs a cut-off name of the SHEET_08 kind.

**Status:** pin-level trace of every drawn symbol and wire, read on 19 November 2026 from full-resolution crops (enlarged 1.5 to
10 times, never reduced; labels on the bottom row rotated 90° for
reading). The bus between the counters and the multiplexers was also
followed with a line finder on a copy of the page deskewed by 0.59° (the
scan's lines fall about 1 px per 97 px); every connection it gave was
checked on the crops, and all boxes here are in the original page's
pixels. It starts from `docs/index/sheet-07.md` and settles most of its
open items (see "Corrections to the index"). Reviewed the same day by an independent reading: **no wiring change**;
one pair of junction coordinates corrected, evidence added to U2, U3, U5,
U9, U11, U16 and U20. The netlist is `docs/trace/SHEET_07.net`.

Nothing here comes from MAME, another emulator or another core. For labels
and section use, the other netlists
(`SHEET_01`-`05`, `08`-`11`, and the new `SHEET_06`/`SHEET_11` written the
same day), the chip list comments in `rtl/wheels_game.v` and
`docs/index/BOARD_LAYOUT.md` were read.

## Independent review

Reviewed in an independent second reading, without MAME or any other
emulator or core.
Source: `schematics/wheels/wheels-sch-p07.png`; for the D8 clash only, the
TLTSTR gate on `wheels-sch-p09.png`; `docs/index/BOARD_LAYOUT.md` for the
layout and troubleshooting lines; for section use only, the other netlists.

**How.** Full-resolution crops, enlarged 2× to 12×, never reduced: D11
(870,1110,1150,1420) 3×; E11 (1080,1110,1360,1420) 3×; the CO riser
(1060,1130,1160,1310) 6×; E10/F11/E12 (1300,1100,1720,1420) 2.5×; the
OT/GTSCR/GMCKLD labels (1440,880,1960,1130) 2.5×; the probe notes
(150,50,3300,900) 1×; the four multiplexers (820,1680,1200,1880),
(1280,1700,1600,1880), (1680,1700,2000,1880), (2060,1700,2380,1880) 3×; the
bus (880,1340,1400,1780), (1380,1340,1900,1780), (1880,1300,2440,1780) 2×
and (1440,1360,1840,1700) 3×; C11/B11 (1700,1130,2140,1420) 2.5×; A11/C12
(2120,960,2600,1440) 2×; D8, C9, F11a (640,1840,1260,2240) 2× and
(840,1920,980,2060) 6×; F10 and BI_INV (2380,1380,2720,2010) 2×; the
segment windows (2620,1080,3060,1740) 2.2× and J11 (3000,1080,3300,1560)
2×; K10/L10/K11 (2570,1700,2960,2000) 2.5×, (2600,1830,2830,1890) 6×,
(2580,1950,2980,2090) 2.5×; the output (2940,1740,3300,2200) 2×; D9
(2400,1890,2700,2140) 3×; every bottom-row label rotated 90° at 5× to 10×.

**What was checked, and the result.**

- **Every pin against the drawing and the data sheet.** 74192 D11 and E11:
  4 DN, 5 UP, 14 CLR, 11 LD, 15/1/10/9 A-D, 3/2/6/7 QA-QD, 13 BO, 12 CO
  (printed beside the right-hand pins: D11 has 13 above 12, E11 12 above
  13; the trace's wiring already follows that). 74107 E10a 1 J, 4 K, 12 CK,
  13 CLR, 3 Q, 2 /Q; C12b and L9b 8 J, 11 K, 9 CK, 10 CLR, 6 /Q (5 not
  drawn). 7490 C11, B11, A11: 14 A, 1 B, 2/3 R0, 6/7 R9, 5 VCC, 10 GND,
  12/9/8/11 QA-QD. 74151 all four: in-box names D0-D7 on pins 4, 3, 2, 1,
  15, 14, 13, 12; 9 C, 7 strobe, 10 B, 11 A, 5 Y; 6 unused. 7448 F10:
  7/1/2/6 A-D, 3 LT, 4 BI, 5 RBI, 13/12/11/10/9/15/14 a-g. 7427 F11 3,4,5→6
  and 13,1,2→12; 7402 E12 8,9→10, K10 2,3→1, 5,6→4, 8,9→10, 11,12→13;
  7400 D8 1,2→3, 4,5→6, 9,10→8, 13,12→11, D9 9,10→8, J10 9,10→8, 2,1→3,
  13,12→11, L10 1,2→3, 4,5→6, 12,13→11; 7410 H10 5,3,4→6, 9,10,11→8,
  2,1,13→12, H11 5,4,3→6, 9,11,10→8; 7430 J11 5,1,3,11,12,6,2,4→8; 7404 C9
  13→12, BI_INV 9→8, K11 11→10 and 12(sic)→12. **All agree with the
  trace.** Symbols: NAND as AND with bubble, NOR as OR with bubble,
  inverters as triangles; no De Morgan forms.
- **Game time counter.** D11's A-D (15, 1, 10, 9) are on the line y≈1196,
  which carries the ground symbol at x≈1050: **D11 loads 0**. E11's D, C,
  A (9, 10, 15) are on the same ground line and B (1) rises to a dot on
  the +5 line y≈1168: **E11 loads 2**. E10a's CLR (13) is on the load line
  y≈1395 with J and K on +5, so the load clears it (Q = 0, /Q = 1) and /Q
  is the hundreds digit (E10.2 → D10.1, the D3 input of bit 0; D3 of the
  other three bits is grounded): **the time loads 120**. Borrows: D11.13 →
  E11.4 (dot (1078,1266)) and, by the riser x≈1078 and the line y≈1140, to
  F11.3; E11.13 → E10.12 (dot (1331,1296)) and, by x≈1331, y≈1199,
  x≈1497, to F11.4. Carries (U1): D11.12's line has a dot on the riser
  x≈1107 that runs from E11.5 (dot (1107,1293)) up to a **dot on the +5
  line at (1107,1168)** (6×); D11 CO → E11 UP is the usual cascade, with an
  extra tie to +5 drawn. E11.12 runs to the dot (1359,1270) on E10's J/K
  riser, which turns into the +5 line at y≈1171. U1 confirmed as drawn.
  OT = E10.3 (dot (1554,1270), up to the OT arrow, on to F11.5). GMCKLD =
  F11.6 (dot (1709,1246)), also E12.9; E12.8 ← TILT; E12.10 → the load line
  (corner (1526,1356), down to y≈1396). Agrees.
- **Bus to the multiplexers.** Followed by eye, riser by riser, in the
  crops above (lines fall about 1 px per 100 px): every one of the 24
  counter outputs lands on the data input the trace's mux table gives,
  and the four Y outputs reach F10 7, 1, 2, 6 as given. Agrees, including
  A10 (U4: its digits are blots, but each of its eight pins is reached by
  the wire the trace gives, and the +5 pair and ground pin sit where the
  pattern needs them).
- **Score counters.** CKB from own QA, R9 to ground, R0 on the line y≈1177
  to the TLT STR riser (dot (2300,1180)); C11 QD → B11.14 and the Z line
  (dot (2015,1460)) → A10.14; B11 QD → A11.14 (dot), C12.9 (dot
  (2100,1375)), A10.13; A11 QA-QD → SA/D10.12, SB/C10.12 (dot
  (1480,1623)), SC/B10.12 (dot (2042,1603)), SD/A10.12 (dot (2239,1715)).
  C12b J +5, K ground, CLR ← START, /Q → TP108 → D8.2. Agrees.
- **F10 and the blanking gates.** RBI and BI paths, the D8 chain and C9f
  as the trace gives. D9.10 ← ?DG-STY (printed ADG-STV-like), D9.9 ← the
  label at x≈2540. Agrees.
- **Segment windows, row and column decodes, output.** Every riser of the
  window table re-followed (x≈2804 /8(V), 2831 row a, 2859 right column,
  2776/2687 8(V), 2745 row d, 2886 left column, y≈1707 row g); dots and
  corners as the trace gives. L10.1 and L10.2 meet the 4(V) and 1(V)
  risers at dots that also feed K10.12 and K10.11; L10.4/L10.5 and
  K10.5/K10.6 share the 4/2 risers the same way. J11's inputs and J10d
  as given. Agrees, with one coordinate correction (below).
- **Test points.** TP97-TP127 notes re-read from the page header; every
  circle and leader end found where the trace puts it. TP99 has no circle
  on the page (U21, confirmed by a sweep of the free areas). TP101/TP102
  (U17) and TP104 (U18) confirmed: TP104's note is "pulses when hundreds
  score counter incremented" and its leader ends on the OT corner
  (1556,1006).
- **Designators and types.** All agree with the layout lines in
  `docs/index/BOARD_LAYOUT.md`. E12 is 7402 on the layout and on this
  sheet, but the troubleshooting table (ops p10) gives 74192; this sheet's
  drawn NOR with pins 8,9→10 agrees with the layout's 7402 (the table
  disagreement stays open in `BOARD_LAYOUT.md`). C11's layout print is 7450-like;
  the sheet prints 7490.
- **Section use against the other netlists.** E10 (sheet 9 half B), C12
  (sheet 11 half A), L9 (sheet 9 half A), F11 (sheet 9 9,10,11→8), E12
  (sheet 11 1-6), H11 (sheet 4 1,2,13→12), J10 (sheet 9 4,5→6), L10
  (sheet 9 9,10→8), K11 (sheets 5 and 9: 1-6, 8, 9), C9 (sheet 1 1-4, 8, 9;
  sheet 9 10, 11): only the two recorded clashes (D8, C9).

**Corrections** (marked in place):

1. L10a's input dots are at (2601,2030) and (2629,2058), not (2600,1852)
   and (2630,1880) (crop (2580,1950,2980,2090) 2.5×). Coordinates only.

**Evidence added to open items** (marked "[Review ...]" in place): U2 and
U3 (the digits re-read; neither clash settled from this sheet's ink), U5
(the 4/2 pair's letter looks like V), U9 (L9.10's label probably
/128(V), and a 9 px gap), U10, U11 (the "SA, SB, SC, SD" note), U16
(possible dot), U20 (with /128(V) at L9.10 the window is exactly the
128(V)-high half).

**Wiring changes:** none. The netlist was left as it was apart from its
header (review status and the evidence above); `scripts/net2v.py` runs
clean on it (with every netlist except `SHEET_06.net`).

**Still open:** U1 (carries on +5, NC in the netlist), U2 (D8 13,12→11
against sheet 9), U3 (C9 9→8 against sheet 1), U4 (A10 digits by
position), U5 (bracketed letters; the 4/2 pair taken as (H) by function),
U6 (1(V) or 2(V)), U7 (D9.9's 8(V) would blank the upper half of every
digit), U8 (/8(V) or /64(V)), U9 (L9.10, probably /128(V)), U10 (Z), U12
(START overline), U13 (GMCKLD spelling), U14 (K11 12→12), U15 (K10
input order, logic-neutral), U16 (T junction), U17, U18 (test point
leaders), U19 (a-g names), U20 (output window), U21 (TP99), U22 (GTSCR
driver).

## What the sheet does

1. **Game time counter** (GAME TIME GEN.). D11 (units) and E11 (tens) are
   74192 decade counters counting down; E10a (74107, J = K = +5) toggles
   on each tens borrow and holds the hundreds digit. GTCNT (sheet 9)
   clocks D11 down; D11's borrow clocks E11 down; E11's borrow clocks
   E10a. On load (E12c low) D11 takes 0 (A-D grounded), E11 takes 2 (B on
   +5, A, C, D grounded) and E10a is cleared (Q = 0, /Q = 1, and /Q is
   the hundreds digit), so the time starts at **120** counts. At 100 → 099
   E10a sets: Q (OT, TP104 line) goes high and stays high below 100. When
   the time passes 000 the tens borrow toggles E10a back; with both
   borrows low and Q low, F11a's NOR (GMCKLD, TP105 "LO pulsing HI when
   game ends") goes high, E12c (NOR of GMCKLD and TILT) pulls the load
   line low (TP101 "pulses LO when the game ends or if a tilt occurs") and
   the counters reload 120, which ends the GMCKLD pulse. This reading
   follows the drawing; it has not been simulated.
2. **Score counter.** C11 (units), B11 (tens), A11 (hundreds) are 7490s
   wired as BCD counters (CKB from QA, R9 grounded). GTSCR clocks C11;
   each QD clocks the next decade. TLTSTR (sheet 9) on both R0 inputs
   clears all three. C12b (74107, J = +5, K = ground) is clocked by B11's
   QD, so it sets at the first tens wrap (score 100): /Q (TP108 "HI at
   game start; drops LO if score exceeds 100") goes low. /START clears
   it. A11's outputs leave as SA, SB, SC, SD (note "SCORE MSD"; sheet 11's
   A12 7445). C11's QD leaves as Z (sheet 3, "score units reach 8"). D11's
   QA and QB leave as V and W (sheet 3; note "V, W, R VERT. R CAR VEL
   DITHER").
3. **Digit multiplexer.** D10, C10, B10, A10 (74151) take bit 0, 1, 2, 3
   of every digit (TP109-TP112). All four share the selects A = 16(V),
   B = 32(V), C = 128(V) and the strobe from F11c. The data inputs, the
   same in all four:

   | Input | Pin | Digit |
   |---|---|---|
   | D0 | 4 | blank: +5 in D10, C10, B10, A10 (code 15, which the 7448 shows blank) |
   | D1 | 3 | time units (D11) |
   | D2 | 2 | time tens (E11) |
   | D3 | 1 | time hundreds: E10a /Q on bit 0, ground on bits 1-3 |
   | D4 | 15 | blank: +5 in all four |
   | D5 | 14 | score units (C11) |
   | D6 | 13 | score tens (B11) |
   | D7 | 12 | score hundreds (A11) |

   So with 128(V) low the time is selected (16(V), 32(V) step through
   blank, units, tens, hundreds) and with 128(V) high the score. 64(V)
   is not used, so the pattern repeats every 64 lines in each half; what
   picks one copy is the blanking and output windows below (not settled).
   The strobe F11c = NOR(C9.12 = /32(V), IGNTN, 128(V)) is high (outputs
   low) only on 32(V)-high lines of the upper half while IGNTN is low:
   TP98 "two wide light horizontal bars appear in top half of CRT when game
   over" agrees.
4. **Decoder and blanking.** F10 (7448) takes bit 0-3 on A, B, C, D (pins
   7, 1, 2, 6), LT on +5. RBI (pin 5) = D8.8 = NAND(32(V),
   (OT AND /128(V)) OR (C12 /Q AND 128(V))): it blanks a zero tens or
   hundreds digit (the 32(V)-high digits) while the time is below 100
   (upper half) or the score below 100 (lower half): TP97's note (bars
   that go when the score reaches 100 and come when the time falls below
   100) agrees, though it puts both in the lower half. BI (pin 4, used as
   an input) = BI_INV(D9.8) = ?DG-STY AND 8(V) (U7: the 8(V) reading
   would blank the upper half of every digit).
5. **Segment windows.** Each 7448 output (named wires a-g) is ANDed with
   a window and the seven are ORed in J11 (7430, TP127):
   a = /8(V) & NOR(4(V), 1(V)); b = /8(V) & right column; c = 8(V) &
   right column; d = 8(V) & 4(V) & 1(V); e = 8(V) & left column;
   f = /8(V) & left column; g = /8(V) & 4(V) & 1(V); right column =
   NOR(4(H), 2(H)) (K10b), left column = AND(4(H), 2(H)) (L10b, K11e).
   With 1(V) as read, a, g, d are lines 0/2, 5/7, 13/15 of a 16-line
   digit; with 2(V) (U6) they would be 0-1, 6-7, 14-15.
6. **Output.** J10d = NAND(J11.8, K11.12) drives /SCRVID (SCORE VIDEO,
   to sheet 2). K11.12 = 128(V) AND L9b /Q; L9b has J = 128(V), K =
   ground, CK = 8(V) (falling edge), clear from an unreadable overlined
   label (U9). As read this window passes video only where 128(V) is high
   (U20); not settled.

## Chips and sections

Gate symbols: NAND as AND with bubble, NOR as OR with bubble (F11, E12,
K10), inverters as triangles; no De Morgan forms on this sheet. All
designators and types agree with the layout (`wheels-ops-p06.png`, as
indexed in `docs/index/BOARD_LAYOUT.md`).

| Pos | Type | Sections used here | Box | Elsewhere | Confidence |
|---|---|---|---|---|---|
| D11 | 74192 | whole | (890,1235,1040,1355) | — | certain |
| E11 | 74192 | whole | (1140,1235,1290,1355) | — | certain |
| E10 | 74107 | half A (1, 2, 3, 4, 12, 13) | (1390,1240,1465,1360) | sheet 9 half B (5, 6, 8-11) | certain |
| F11 | 7427 | b (3,4,5 → 6), a (13,1,2 → 12) | (1580,1205,1670,1290), (935,1855,1030,1935) | sheet 9 c (9,10,11 → 8) | certain |
| E12 | 7402 | c (8,9 → 10) | (1545,1325,1650,1395) | sheet 11 a, b | certain |
| C11 | 7490 | whole | (1770,1220,1900,1325) | — | certain |
| B11 | 7490 | whole | (1990,1220,2135,1325) | — | type certain; designator hidden, from the layout |
| A11 | 7490 | whole | (2205,1220,2350,1325) | — | type certain; designator hidden, from the layout |
| C12 | 74107 | half B (6, 8, 9, 10, 11) | (2435,1245,2525,1385) | sheet 11 half A | certain |
| D10 | 74151 | whole | (925,1760,1165,1840) | — | certain |
| C10 | 74151 | whole | (1320,1765,1555,1840) | — | certain |
| B10 | 74151 | whole | (1710,1765,1965,1845) | — | certain (printed 810) |
| A10 | 74151 | whole | (2100,1770,2345,1850) | — | certain; data pin digits blurred (U4) |
| F10 | 7448 | whole | (2470,1485,2570,1695) | — | certain |
| H11 | 7410 | b (5,4,3 → 6), c (9,11,10 → 8) | (2955,1110,3025,1175), (2955,1470,3025,1550) | sheet 4 a | certain (printed like N11) |
| H10 | 7410 | b (5,3,4 → 6), c (9,10,11 → 8), a (2,1,13 → 12) | (2955,1205,3025,1645) | — | certain (printed like N10) |
| J10 | 7400 | c (9,10 → 8), a (2,1 → 3), d (13,12 → 11) | (2950,1395,3020,1460), (2955,1660,3025,1720), (3230,1940,3285,2005) | sheet 9 b | certain |
| J11 | 7430 | whole | (3140,1300,3225,1520) | — | certain |
| C9 | 7404 | f (13 → 12) | (845,1765,905,1835) | sheet 1 a, b, d; sheet 9 e | certain |
| (C9) | 7404 | printed "C9", 9 → 8: **gate BI_INV** | (2505,1775,2560,1845) | clashes with sheet 1's C9 9 → 8 (U3) | unresolved |
| D8 | 7400 | a (2,1 → 3), b (5,4 → 6), c (9,10 → 8) | (865,1990,955,2050), (1015,1965,1095,2030), (1145,1985,1215,2045) | — | certain (printed D8/DB/DR) |
| (D8) | 7400 | printed "D8", 13,12 → 11: **gate BLANK_OT** | (865,1935,955,2000) | clashes with sheet 9's D8 12,13 → 11 (U2) | unresolved |
| D9 | 7400 | c (9,10 → 8) | (2500,1905,2555,1980) | — | probable (printed like D3/D9; layout and ops table D9) |
| K10 | 7402 | a (2,3 → 1), b (5,6 → 4), c (8,9 → 10), d (11,12 → 13) | (2605,1735,2665,1810), (2715,1735,2775,1810), (2825,1900,2880,1980), (2730,1900,2785,1980) | — | certain; input pin digits blurred on a and c (U15) |
| L10 | 7400 | a (1,2 → 3), b (4,5 → 6), d (12,13 → 11) | (2585,1900,2645,1980), (2900,1900,2955,1980), (3045,1790,3115,1850) | sheet 9 c | certain |
| K11 | 7404 | e (11 → 10), f (13 → 12, printed 12 → 12) | (2900,1775,2955,1845), (3165,1795,3215,1845) | sheet 5 a, b; sheet 9 c, d | certain; U14 |
| L9 | 74107 | half B (6, 8, 9, 10, 11) | (3075,1915,3145,2005) | sheet 9 half A | certain |

## Pin tables

Boxes are crops used for the reading; "dot" means a junction dot was seen.

### D11 74192 (time units), box (890,1235,1040,1355); pins (900,1110,1110,1420) at 2-5×

| Pin | Name | Connection | Confidence |
|---|---|---|---|
| 4 | DOWN | GTCNT (open chevron, (685,950,790,990)), TP100 | certain |
| 5 | UP | +5 line y≈1167 (+5 dot at (1009,1137), junction dot at (1009,1167)) | certain |
| 14 | CLR | ground symbol, left | certain |
| 11 | LD | load line y≈1395 (E12.10) | certain |
| 1, 9, 10, 15 | B, D, C, A | ground line y≈1196 (dots on 9, 10, 15; corner on 1; ground symbol at x≈1050) | certain |
| 3 | QA | down to dot y≈1560: left to V, right to D10.3 | certain |
| 2 | QB | down to dot y≈1476: left to W, right to C10.3 | certain |
| 6 | QC | y≈1533 right to B10.3 | certain |
| 7 | QD | y≈1505 right to A10.3 | certain |
| 13 | BO | dot (1078,1266): E11.4 and up to y≈1140, right to F11.3 | certain |
| 12 | CO | drawn on the riser x≈1108 that joins the +5 line (dot (1108,1167)) and E11.5 (dot (1108,1294)) | certain as drawn; U1 |

Pin digits along the bottom are blurred; the order 3, 2, 6, 7 is the
74192's QA-QD and agrees with the legible top and side digits.

### E11 74192 (time tens), box (1140,1235,1290,1355); crop (1030,1120,1330,1360) 3.3×

| Pin | Name | Connection | Confidence |
|---|---|---|---|
| 4 | DOWN | D11.13 | certain |
| 5 | UP | +5 (riser x≈1108) | certain |
| 14 | CLR | ground | certain |
| 11 | LD | load line y≈1395 (vertical x≈1330 from y 1327) | certain |
| 9, 10, 15 | D, C, A | ground line y≈1196 | certain |
| 1 | B | up to the +5 line y≈1168 (dot) | certain |
| 3, 2, 6, 7 | QA-QD | D10.2, C10.2, B10.2, A10.2 (bus y≈1620, 1452, 1593, 1565) | certain |
| 13 | BO | dot (1332,1297): E10.12, and up x≈1332 to y≈1200, right, down x≈1500 to F11.4; TP103 on y≈1200 | certain |
| 12 | CO | to the dot (1360,1270) on E10's J riser, which goes up to the +5 line | certain as drawn; U1 |

### E10a 74107, box (1390,1240,1465,1360); crop (1300,1100,1600,1400) 3×

| Pin | Name | Connection | Confidence |
|---|---|---|---|
| 1 | J | riser x≈1360 to the +5 line y≈1170 (dot) | certain |
| 4 | K | same riser | certain |
| 12 | CK | E11.13 | certain |
| 13 | CLR | load line y≈1395 (dot (1427,1395)) | certain |
| 3 | Q | dot (1556,1270): F11.5 and up x≈1556 to OT (dot (1556,1115) on the line to x≈825, D8 pin 13) | certain |
| 2 | /Q | y≈1328 → x≈1497 → bus y≈1425 → x≈1117 → y≈1592 → D10.1 | certain |

### F11 7427, sections b and a

| Pin | Connection | Box | Confidence |
|---|---|---|---|
| 3 | D11 BO (x≈1526 from y≈1145) | (1450,1130,1680,1290) | certain |
| 4 | E11 BO (x≈1500 from y≈1200) | same | certain |
| 5 | E10 Q | same | certain |
| 6 | dot (1710,1246): up to GMCKLD (x≈1795 riser), down to E12.9 | (1550,1150,1950,1450) | certain |
| 13 | C9.12 | (700,1800,1100,2200) | certain |
| 1 | IGNTN (x≈703 riser) | same | certain |
| 2 | 128(V) (x≈845 riser, also D8.1, dot) | (770,1920,900,2060) | certain wire; label U5 |
| 12 | strobe line y≈1900: D10.7 (dot), C10.7 (dot), B10.7 (dot), A10.7 (corner); TP98 | (1000,1790,1450,2250) | certain |

### E12c 7402: 9 ← GMCKLD; 8 ← y≈1372 → x≈1680 → down to TILT (open chevron, (1665,2145,1765,2180)); 10 → load line. Box (1545,1325,1650,1395). Certain.

### C11, B11, A11 7490, crops (1550,1150,1950,1450) 2.5×, (1900,1000,2400,1400) 2×

| Pin | Name | C11 | B11 | A11 |
|---|---|---|---|---|
| 14 | CKA | GTSCR (x≈1738 riser) | C11.11 (dot (1876,1346), x≈1946) | B11.11 (dot (2100,1345)) |
| 1 | CKB | own QA (loop x≈1738, dot (1792,1346)) | own QA (dot (2016,1347)) | own QA |
| 2, 3 | R0 | line y≈1177 | dots on y≈1177 | dot and TLT STR riser x≈2300 |
| 6, 7 | R9 | ground (riser to the ground line) | ground | ground |
| 5 | VCC | +5 | +5 | +5 |
| 10 | GND | ground | ground | ground |
| 12 | QA | D10.14 | D10.13 (y≈1404, x≈1932, y≈1685) | D10.12 and SA (y≈1688, x≈1957, y≈1700; dot (1142,1702)) |
| 9 | QB | C10.14 (y≈1458, x≈1426) | C10.13 (y≈1489) | C10.12 and SB (y≈1632, x≈1282; dot (1480,1622)) |
| 8 | QC | B10.14 (straight down x≈1846) | B10.13 (y≈1546) | B10.12 and SC (y≈1605; dot (2042,1601)) |
| 11 | QD | B11.14, A10.14 (y≈1459, x≈2182) and Z (dot (2016,1459)) | A11.14 (dot), C12.9 (dot (2100,1375)), A10.13 (y≈1405, x≈2213) | SD (y≈1718, x≈2069) and A10.12 (dot (2238,1714)) |

Line y≈1177 runs from C11 pins 2/3 through B11 and A11 to the TLT STR
riser (dot (2300,1180)), TP107 on the riser. Printed types "7490" on all
three; bottom pin digits blurred, the order 12, 9, 8, 11 is the 7490's
QA-QD with 9 and 8 legible on C11. Certain except the B11/A11 designators.

### C12b 74107, crop (2300,1000,2700,1450) 2×

| Pin | Name | Connection | Confidence |
|---|---|---|---|
| 8 | J | +5 | certain |
| 11 | K | ground | certain |
| 9 | CK | B11.11 (x≈2380 riser, y≈1310) | certain |
| 10 | CLR | down to y≈1407, left to x≈2380, down to START (open chevron, (2370,2145,2470,2180)) | certain wire; label U12 |
| 6 | /Q | right x≈2550, up to y≈1097, left along y≈1081-1098 to x≈802, down to D8.2; TP108 | certain |

### Multiplexers D10, C10, B10, A10 (74151)

Top pins, left to right, with what they take (page x of each pin):

| Mux | 1st | 2nd | 3rd | 4th | 5th | 6th | 7th | 8th |
|---|---|---|---|---|---|---|---|---|
| D10 (945-1143) | 4: +5 | 15: +5 | 1: E10 /Q | 3: D11 QA | 2: E11 QA | 14: C11 QA | 13: B11 QA | 12: A11 QA |
| C10 (1339-1535) | 1: ground | 3: D11 QB | 2: E11 QB | 14: C11 QB | 13: B11 QB | 12: A11 QB | 4: +5 | 15: +5 |
| B10 (1732-1927) | 4: +5 | 15: +5 | 3: D11 QC | 2: E11 QC | 14: C11 QC | 13: B11 QC | 12: A11 QC | 1: ground |
| A10 (2117-2321) | 3: D11 QD | 2: E11 QD | 14: C11 QD | 13: B11 QD | 12: A11 QD | 4: +5 | 15: +5 | 1: ground |

Crops: D10 (820,1700,1180,1870) 3× and (930,1755,1160,1795) 6×; C10
(1300,1730,1580,1860) 4×; B10 (1710,1755,1970,1800) 4×; A10
(2080,1730,2360,1860) 4×. Legible digits: D10 4, 15, 1, 14, 13, 12 and
in-box names D0, D4, D3, D1, D2; C10 1, 3, 2, 4 and names D3, D1, D2, D0;
B10 4, 3, 2, 1. The rest are blurred and taken from the position the same
inputs take in the legible muxes (U4). Each assignment is also the only one
that puts the same digit on the same select code in all four.

Bottom pins, all four: 9 (C) on the line y≈1872-1885, 7 (strobe) on
y≈1900-1910, 10 (B) on y≈1927-1937, 11 (A) on y≈1957-1965. D10's pins
turn into the lines (corners; strobe dot), C10's and B10's pins have dots,
A10's turn into them (corners). The drivers come up from the labels under
C10: C10.9's riser continues through its dot to **128(V)**, C10.10's to
**32(V)**, C10.11's to **16(V)** (crop (1370,1830,1590,2150) 3×; labels
(1420,2080,1545,2140) rotated 6×). Y (pin 5): D10 → TP109 → y≈1985 →
x≈2436 → F10.7; C10 → x≈1596 riser → bus y≈1428 → x≈2355 → y≈1516 →
F10.1; B10 → x≈1986 → y≈1657 → x≈2352 → y≈1549 → F10.2; A10 → x≈2407 →
y≈1576 → F10.6. W (pin 6) unused. Certain.

### F10 7448, crops (2380,1380,2780,1760) 2.2×, (2440,1660,2700,2000) 3×

| Pin | Name | Connection | Confidence |
|---|---|---|---|
| 7, 1, 2, 6 | A, B, C, D | D10.5, C10.5, B10.5, A10.5 | certain |
| 3 | LT | +5 | certain |
| 5 | RBI | x≈2503 down to y≈1732, left to x≈2462, down to y≈2026, left along the D8.8 line (TP97) | certain |
| 4 | BI (input) | C9-printed inverter output (pin 8) | certain |
| 13, 12, 11, 10, 9, 15, 14 | a-g | to the lowercase labels a-g at x≈2646; TP113-TP119 | certain |

Pin 4 is used as the BI input only (no RBO use).

### Blanking gates D8, D9, BLANK_OT, BI_INV; C9f

| Gate | Inputs | Output | Box | Confidence |
|---|---|---|---|---|
| BLANK_OT (printed D8 13,12 → 11) | 13 ← OT (x≈816), 12 ← /128(V) (x≈815 riser, label (795,2060,815,2125)) | 11 → D8.5 | (770,1920,900,2060) 5×, (860,1930,1230,2060) 4× | pins certain; package U2 |
| D8a | 2 ← C12 /Q (x≈791), 1 ← 128(V) (dot) | 3 → D8.4 | same | certain |
| D8b | 5, 4 | 6 → D8.9 | same | certain |
| D8c | 9 ← D8.6, 10 ← 32(V) (x≈1110 riser, label (1095,2075,1125,2140)) | 8 → F10.5; TP97 (dot (1370,2016)) | (1000,1790,1450,2250) 2× | certain |
| C9f | 13 ← 32(V) (x≈678 riser via y≈1742) | 12 → F11.13 | (550,1350,900,1960) 1.6× | certain |
| D9c | 10 ← ?DG-STY (open chevron, (2420,2090,2530,2125)), 9 ← 8(V) (label U7) | 8 → BI_INV | (2480,1880,2980,2160) 2× | wire certain |
| BI_INV (printed C9 9 → 8, drawn pointing up) | 9 ← D9.8 | 8 → F10.4 | (2490,1760,2580,1860) 7× | U3 |

### Segment window gates

Crops (2640,1080,3060,1420) and (2640,1400,3060,1740) 2.2×, (3000,1080,3300,1560) 2×.

| Gate | Segment input | Window inputs | Output → J11 | TP |
|---|---|---|---|---|
| H11b | 5 ← a | 4 ← /8(V) (x≈2805, corner), 3 ← K10.13 (x≈2832, corner) | 6 → J11.5 | 120 |
| H10b | 5 ← b | 3 ← /8(V) (dot), 4 ← right column (x≈2860, corner) | 6 → J11.1 | 121 |
| H10c | 9 ← c | 10 ← 8(V) (x≈2775, corner), 11 ← right column (dot) | 8 → J11.3 | 122 |
| J10c | 9 ← d | 10 ← K10.1 (x≈2745, corner) | 8 → J11.11 and J11.12 (dot) | 123 |
| H11c | 9 ← e | 11 ← 8(V) (dot), 10 ← left column (x≈2885, corner) | 8 → J11.6 | 124 |
| H10a | 2 ← f | 1 ← /8(V) (dot), 13 ← left column (dot) | 12 → J11.2 | 125 |
| J10a | 2 ← g | 1 ← K10.10 (y≈1707, no dots on the risers it crosses) | 3 → J11.4 | 126 |

The x≈2775 riser turns at y≈1664 to x≈2686 and runs to the label 8(V)
(2675,2075,2695,2140); the x≈2805 riser runs straight to the label read
/8(V) (U8). J11.8 → right to x≈3278, down to J10.13; TP127. All pin
digits legible and on the 7410/7400/7430 pinouts. Certain.

### Row and column decodes K10, L10a, L10b, K11e

Crops (2580,1640,3000,1920) 2.3×, (2590,1790,2840,1900) 4×, (2480,1880,2980,2160) 2×.

| Gate | Inputs | Output | Confidence |
|---|---|---|---|
| L10a (1,2 → 3) | 1 ← 4(V) (dot (2601,2030)), 2 ← 1(V) (dot (2629,2058)) [Review 19 Nov: the dots are at these points, crop (2580,1950,2980,2090) 2.5×; the trace had (2600,1852), (2630,1880)] | 3 → K10.8 (left leg) and, by a T without dot, K10.2 | certain; U6, U16 |
| K10d (11,12 → 13) | 12 ← 4(V), 11 ← 1(V) | 13 → up x≈2827 → H11.3 (row a) | certain |
| K10c (8,9 → 10) | left ← L10.3, right ← 8(V) (dot (2686,1875)) | 10 → y≈1707 → J10.1 (row g) | U15 |
| K10a (2,3 → 1) | left ← L10.3 (T), right ← /8(V) (dot (2799,1846)) | 1 → x≈2745 → J10.10 (row d) | U15, U16 |
| L10b (4,5 → 6) | 4 ← 4(H) (dot), 5 ← 2(H) (dot) | 6 → K11.11 | certain wire; labels U5 |
| K10b (5,6 → 4) | 5 ← 4(H), 6 ← 2(H) | 4 → x≈2855 → H10.4, H10.11 (right column) | certain wire; labels U5 |
| K11e (11 → 10) | 11 ← L10.6 | 10 → y≈1752 → x≈2882 → H11.10, H10.13 (left column) | certain |

### Output window L10d, K11f, L9b, J10d; crop (2960,1760,3300,2190) 2.3×

| Pin | Connection | Confidence |
|---|---|---|
| L10.12 | x≈2981 riser to label 128(V) (2965,2075,2990,2140); dot (2981,1947) to L9.8 | wire certain; label U5 |
| L10.13 | L9.6 (/Q) via x≈3175 | certain |
| L10.11 | K11 input (printed 12) | certain; U14 |
| K11.12 | x≈3247 down to J10.12 | certain |
| L9.8 J | 128(V) | certain |
| L9.9 CK (bubble) | x≈3008 riser to label 8(V) (2995,2075,3015,2140) | wire certain; label U5 |
| L9.11 K | ground | certain |
| L9.10 CLR | x≈3105 riser to an overlined label (3085,2070,3125,2140) | U9 |
| L9.5 Q | not drawn | — |
| J10.13 | J11.8 | certain |
| J10.11 | down to the output label (filled arrowhead, (3165,2120,3265,2155)), printed /SCRVID-like with an overline, caption "SCORE VID..." | certain wire |

## Test points

| TP | Note (scan) | Attached to | Confidence |
|---|---|---|---|
| 97 | HI and pulsing going to HI when a score of 11 is reached; video: two wide bars in the lower half from game start until score 100, and when the time is below 100 | D8.8 (dot (1370,2016), circle (1380,2210)) | certain |
| 98 | HI, LO and pulsing when game over, LO during game; two wide light bars in the top half when game over | F11.12 strobe line | certain |
| 99 | HI, LO and pulsing; light bars over each score and time number | circle not found on the page | unresolved (U21) |
| 100 | pulses when the time counter is decremented | GTCNT | certain |
| 101 | pulses LO when the game ends or if a tilt occurs | leader ends on the +5 riser x≈1108 at y≈1225; note fits the load line | U17 |
| 102 | LO during game over, HI during game; pulses LO when the tens counter is decremented | leader ends at (1227,1164), 4 px above the +5 line, 24 px below the D11 BO line; note fits D11 BO | U17 |
| 103 | HI pulsing LO when the hundreds counter of time is decremented | E11 BO line (1413,1198) | certain |
| 104 | pulses when the hundreds score counter is incremented | OT corner (1556,1006) | attachment certain; note does not fit (U18) |
| 105 | LO pulsing HI when the game ends | GMCKLD corner | certain |
| 106 | pulse rate varies with C car acceleration | GTSCR riser | certain |
| 107 | LO pulsing HI at start or if tilt occurs | TLT STR riser | certain |
| 108 | HI at game start; drops LO if score exceeds 100 | C12 /Q line | certain |
| 109-112 | the LSB, LSB+1, LSB+2, MSB of each number, shown over the number | D10.5, C10.5, B10.5, A10.5 | certain |
| 113-119 | a light bar over a number whenever it contains segment A ... G | F10.13, 12, 11, 10, 9, 15, 14 | certain |
| 120-126 | a row of dark A ... segments (notes cut at the edge) | H11.6, H10.6, H10.8, J10.8, H11.8, H10.12, J10.3 | certain |
| 127 | "Rows of displayed ..." (cut) | J11.8 | certain |

## Off-sheet labels

| Label (netlist) | Drawn | Dir | Box | Pins here | Other sheets | Confidence |
|---|---|---|---|---|---|---|
| GTCNT | GTCNT | in | (685,950,790,990) | D11.4 | sheet 9 H2.3 | certain |
| OT | OT | out | (1560,985,1640,1015) | E10.3 | sheet 9 J10.4 | certain |
| GTSCR | GTSCR | in | (1650,960,1745,995) | C11.14 | no driver yet; sheet 6's new BTSCR (GATED SCORE PULSES, letters doubtful there) is probably the same wire | label certain; join U22 |
| GMCKLD | OMCKLO-like | out | (1785,980,1895,1015) | F11.6 | sheet 9 H12.4/10 | U13 |
| TLTSTR | TLT STR | in | (2285,990,2405,1020) | C11/B11/A11 R0 | sheet 9 D8.11 | certain |
| TILT | TILT | in | (1665,2145,1765,2180) | E12.8 | sheet 9 K11.8 | certain |
| IGNTN | IGNTN | in | (700,2100,785,2130) | F11.1 | sheet 9 E10.5 | probable (I/1) |
| W | W | out | (515,2115,595,2140) | D11.2 | sheet 3 C8.2 | certain |
| V | V | out | (540,2145,615,2170) | D11.3 | sheet 3 C8.14 | certain (filled arrowhead left) |
| SA | SA | out | (650,2145,720,2170) | A11.12 | sheet 11 A12.15 | certain |
| SB | SA (sic) | out | (1215,2150,1280,2185) | A11.9 | sheet 11 A12.14 (also drawn SA there) | U11 |
| Z | one glyph | out | (1940,2150,2020,2190) | C11.11 | sheet 3 B9.11 | U10 |
| SC | SC | out | (1990,2185,2030,2215) | A11.8 | sheet 11 A12.13 | certain |
| SD | SD | out | (2020,2215,2060,2245) | A11.11 | sheet 11 A12.12 | certain |
| ?DG-STY | ADG-STV-like | in | (2420,2090,2530,2125) | D9.10 | sheet 2 H2.8 | spelling as sheet 2 |
| /START | START | in | (2370,2145,2470,2180) | C12.10 | sheet 9 /START | U12 |
| /SCRVID | /SCRVID, caption SCORE VID... | out | (3165,2120,3265,2155) | J10.11 | sheet 2 F4.4 | probable |
| 16(V), 32(V), 128(V), /128(V), 1(V), 4(V), 8(V), /8(V), 4(H), 2(H) | vertical labels, tick ends | in | bottom row y 2060-2145 | see netlist | sheet 1 | letter in brackets a blot (U5); digits U6-U8 |
| [L9_PIN10] | overlined, unreadable | in | (3085,2070,3125,2140) | L9.10 | ? | U9 |

## Corrections to the index (`docs/index/sheet-07.md`)

- The second "SA" (1215,2150,1280,2185) is A11 QB: **SB**. The label the
  index read as SB (1960,2155,2000,2185) is **C11 QD**, one glyph, read
  as **Z** (sheet 3's "score units reach 8"), not SB.
- The vertical label at x≈2797 is read **/8(V)** (four glyphs under the
  overline), not /64(V).
- "1(V) or 2(V)" at x≈2630: the glyph is a narrow stroke, read 1(V)
  (U6).
- The column pair at x≈2837/2867 is taken as **4(H), 2(H)**, not 4(V),
  2(V) (U5).
- The overlined label at L9.10 is unreadable (index: "illegible").
- E12's 7402 is confirmed (8,9 → 10 drawn as NOR).
- The C9 at (2505,1775) is pins 9 → 8 and clashes with sheet 1 (U3); the
  index gave the pins without the clash.
- D8: four gates drawn here, one of which (13,12 → 11) sheet 9 also uses
  (U2).
- TP101 and TP102 leaders end at or beside the +5 lines, not on the wires
  their notes describe (U17); TP104's note does not fit OT (U18).
- The 74192 load values are D11 = 0, E11 = 2 (B on +5) and E10 cleared,
  i.e. 120 (the index did not read them).
- The bottom-left note reads "V", "W", "R" ... VERT. R CAR VEL DITHER: V
  and W are D11 QA and QB (sheet 3 reads them as time counter bits for the
  dither); "R" has no wire on this sheet.
- Decades: D11 units, E11 tens, E10 hundreds; C11 units, B11 tens, A11
  hundreds (settled from the carries; agrees with the troubleshooting
  table).

## Section clashes and stale references

- **D8 (U2):** sheet 7 draws all four D8 gates with legible pins; sheet 9
  (`SHEET_09.net`, reviewed) uses D8 12,13 → 11 for TLTSTR. Written here
  as `gate BLANK_OT 7400`. One of the two readings (designator or
  section) is wrong; settle on the scans of both sheets.
- **C9 (U3):** sheet 1 uses C9 9 → 8 in the oscillator; sheet 7 prints
  C9 9 → 8 for the BI inverter. Free C9 section: 5 → 6. Written here as
  `gate BI_INV 7404`.
- No other clash: E10, C12, L9 halves; F11, E12, H11, J10, L10, K11
  sections are all distinct from the other sheets' (see the chip table).
- Stale after this trace: `docs/index/sheet-07.md` (the corrections
  above); `docs/NETS.md` / `docs/SHEET_INDEX.md` (generated, rerun
  `scripts/build_index.py`); the chip list in `rtl/wheels_game.v` (gains
  sheet 7 notes when `scripts/ic_count.py` is run; B11, A11, D10-A10, D11,
  E11, F10, H10, J11, K10, D9 are new); sheet 3's comments call W "time
  counter bit 2" and V "bit 1": they are D11 QB and QA (values 2 and 1),
  which agrees.

## Unresolved

**Update, 22 November 2026:** U5, U9 and U20 are settled by
function, with a photo of a real Wheels screen. The segment rows
and halves and L9's J and clock are H counts, the column pair V counts,
L9.10 is /H RST, and labels with the same digits are separate nets.
`docs/SHEET_07_LOGIC.md`, "Re-lettered labels", gives the table and the
evidence; `docs/trace/SHEET_07.net` carries it. The glyphs themselves are
still blots: the items below record what the ink shows.


1. **U1** D11.12 and E11.12 (carry outputs) are drawn tied to the +5 line:
   D11.12 on the riser x≈1108 between dots (1108,1167) and (1108,1294);
   E11.12 to the dot (1360,1270) on E10's J/K riser
   (980,1130,1370,1300). An output on a rail is an error for net2v, so the
   netlist lists them as NC. Functionally harmless (CO stays high with UP
   held high). Alternative: the +5 junction dot at (1009,1167) is not a
   junction and the line is something else; the dot is clear at 8×, so
   this is unlikely.
2. **U2** D8 section clash with sheet 9 (above). Box (865,1935,955,2000).
   [Review: pins 13, 12, 11 are legible here (840,1920,980,2060) 6×. The
   designator (885,1945,935,1975) 12× is an oval and a blot: "08", "D8"
   or "O8"; the D8 below it (885,2000,935,2030) has the clearer straight
   D stem. On sheet 9 the TLTSTR gate's designator
   (wheels-sch-p09.png (1990,1840,2240,1940) 4×) is also a blot ("DB"),
   its pins 12, 13 legible, 11 faint. Neither sheet's ink settles it.]
3. **U3** C9 9 → 8 clash with sheet 1. Box (2505,1775,2560,1845); the
   input digit reads 9 (or 13), the output 8.
   [Review: at 10× (2525,1772,2560,1852) the output digit is two stacked
   lobes, the same shape as D8's printed 8 at (1220,1995); it is not a 6.
   The input digit is a square blot (9, 5 or 3). The only free C9
   section is 5 → 6, which needs a 6 on the output: the ink is against
   it. The designator's second glyph (2480,1760,2590,1870) 7× is a loop
   with a tail, 9 or 8; C8 is a 74153 on sheet 3, so "C8" does not help.
   Not settled from this sheet.]
4. **U4** A10's data pin digits are blurred (2100,1760,2350,1805); taken
   by position from the legible D10, C10, B10 pattern. Some B10/C10/D10
   digits are blurred too (listed under the multiplexers).
5. **U5** The letter in brackets on every bottom-row label is a blot at
   300 dpi (V, H, W and N all possible). Taken as (V) for 16, 32, 128,
   /128, 1, 4, 8, /8 (TP98 and TP97 describe horizontal bars in the top
   and lower halves for the 32/128 gates, which fits V), and as **(H)** for
   the pair at x≈2837, 2867 (2830,2075,2875,2140), because those two make
   the left and right segment columns, which need a horizontal decode;
   alternative 4(V), 2(V), which would make K10b/L10b repeat K10d/L10a.
   [Review: rotated at 7-10× (2805,2055,2870,2145), the bracketed letters
   of the 4/2 pair have the same heart-shaped glyph as the clearest label
   on the sheet, 32(V) at D8.10 (1087,2070,1109,2130). The ink leans to V;
   the (H) reading rests on function alone. Kept as (H), uncertain.]
6. **U6** L10.2/K10.11 label "1(V)" (2620,2075,2640,2140); alternative
   2(V), which would make rows a, g, d two adjacent lines each.
   **Re-read 19 December 2026: 2(H).** Turned upright at 10x
   (crop (2580,2095,2640,2145)) the digit has a hook on top and a foot,
   like the 2 of the pair at x≈2867 (crop (2818,2095,2878,2145)); sheet
   1's own 1(H) (crop (1365,1180,1465,1262)) is a bare stroke. The photos
   of a real screen show solid end strokes about as thick as the side
   strokes (which are two lines), and with 1(H) every horizontal stroke is
   double on the MiSTer. The glyph alone stays *uncertain*
   (alternative 1(H)); function and photos settle it.
7. **U7** D9.9 label "8(V)" (2530,2075,2560,2140), first glyph narrow;
   alternatives 1(V), 2(V), 4(V). With 8(V) the BI gate would blank the
   upper half (b, f, a, g) of every digit, so this reading or the D9
   function is doubtful.
8. **U8** The label at x≈2797 (2780,2060,2815,2145) read /8(V) (overline,
   four glyphs; the b/f window is the complement of the 8(V) c/e window);
   the index read /64(V).
9. **U9** L9.10's clear label is overlined and unreadable
   (3085,2070,3125,2140), about three glyphs; written [L9_PIN10].
   [Review 19 Nov: side by side with the /128(V) label at D8.12
   (780,2050,820,2150) at 8×, the L9 label (3075,2050,3115,2150) shows the
   same pattern (thick overline, slanted 1, a Z-like 2, a blot 8, a short
   tail) and the same length: **probably /128(V)**, not settled;
   alternatives /64(V), /IGNTN-like. The riser from L9.10 stops about
   9 px short of the label's end, at y≈2109 against y≈2100 (print
   dropout or no connection). Netlist name kept as [L9_PIN10].]
10. **U10** Z is one glyph, B, Z or 2 (1940,2150,2020,2190); the wire is
    C11 QD, which sheet 3 names Z. [Review: the label (1930,2150,2030,2195)
    is a solid blot at 8×; not settled from this sheet. The bottom-left
    note (310,2035,500,2105) reads "V", "W", "R" (the third letter is the
    R of RCAR, not Z), so it does not help.]
11. **U11** SB is printed "SA" (1215,2150,1280,2185); the wire is A11 QB.
    [Review: the note beside it, "SA", "SB", "SC", "SD" SCORE MSD
    (1080,2190,1260,2260), lists four names for the four labels; the
    second "SA" is SB with near certainty, a drafting slip.]
12. **U12** No overline seen on START (2370,2145,2470,2180); taken as
    /START (sheet 9's output; sheet 11 clears its C12 half from /START).
13. **U13** GMCKLD is printed like OMCKLO (1785,980,1895,1015); joined
    with sheet 9's GMCKLD.
14. **U14** K11's inverter (3165,1795,3215,1845) prints 12 on both pins;
    taken as 13 → 12 (the only free K11 section).
15. **U15** The input pin digits of K10a and K10c are blots
    (2590,1730,2800,1820); the left leg is taken as the lower pin (2, 8).
    A NOR is symmetric, so the logic does not depend on it.
16. **U16** K10.2's input line ends on the L10.3 riser at (2616,1846) in a
    T without a dot (2600,1840,2640,1850). Taken as joined (the line has no
    other end). Alternative: open input (would float high).
    [Review: at 6× (2600,1830,2830,1890) the riser is thicker where the
    line meets it, at (2617,1847), possibly a small dot; the line ends
    there in any case. Joined, probable.]
17. **U17** TP101's leader ends on the +5 riser (1108,1225) and TP102's
    beside the +5 line (1227,1164) (1080,1100,1300,1200). The notes fit the
    load line (E12.10) and the units borrow (D11.13); attached there in the
    netlist comments.
18. **U18** TP104's leader ends on OT (1556,1006) but its note ("pulses
    when hundreds score counter incremented") describes a score signal.
19. **U19** The 7448 outputs and the segment gate inputs are joined by
    drawn lowercase labels a-g (2620,1500,2660,1690) and
    (2895,1100,2960,1700). net2v compares labels without case, so "c" and
    "d" would join sheet 4's C and D; the netlist names them
    [SEGA]-[SEGG].
20. **U20** The output window K11.12 = 128(V) AND L9 /Q (L9: J = 128(V),
    CK = 8(V) falling, K = 0) passes video only where 128(V) is high, i.e.
    only the score half if the label letters are V; the time half would
    never show. The labels at L10.12, L9.8, L9.9 and L9.10 are blots
    (2960,2060,3130,2145). Not settled.
   [Review 19 Nov: the wiring that leads to this is confirmed (L10.12 and
   L9.8 on one riser with a dot at (2981,1947); L10.13 ← L9.6; L10.11 →
   K11 → J10.12; L9.11 to ground). If L9.10's label is /128(V) (U9,
   probable), it is worse: L9 is cleared whenever 128(V) is high, and with
   128(V) low J = K = 0 holds it, so /Q stays 1 and K11.12 = 128(V)
   exactly: the window is the 128(V)-high half, and the time (selected
   with 128(V) low) never reaches /SCRVID. A flip-flop wired to do
   nothing points to a misread label (L9.8's 128(V), L9.10's, or the
   letters in brackets, U5), not to the wires. Note that every probe note
   on the sheet (TP97, TP98, TP99) speaks of horizontal bars, which fits
   V-derived selects. Still not settled.]
21. **U21** TP99 (light bars over each score and time number) has a note
    but no circle on the page; the cut strip at x > 3290 shows no circle
    either.
22. **U22** GTSCR has no driver on any netlist yet; sheet 6's new netlist
    names its gated score pulse output BTSCR (letters doubtful there). If
    that is GTSCR, the spelling must be made the same on one sheet.
