# Wheels schematic sheet 02 — index

Source image: `schematics/wheels/wheels-sch-p02.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 5 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): Course generation and speed control (course position counters J5/J6, control-car speed and stop logic, course boundary and hay-bale decoding) and video summation (resistor mixer to VIDEO OUT). Probe notes: dark bar widens as control car accelerates; lines move with course; boundaries of course; hay bales; darkens R cars / C car.

## Titles of functional blocks (as printed)

- COURSE GENERATION & SPEED CONTROL
- VIDEO SUMMATION
- note 'C CAR STOPPED' (by CRSTOP outputs)
- note '~ C CAR SPEED' (by TH output)
- note 'C CAR IN MOTION' (by CAMTN output)

## ICs (34 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| D3 | 7427 | (1270, 900, 1360, 990) | certain | 3-input NOR, pins 3,4,5->6 |
| C3 | 74107 | (1470, 920, 1550, 1050) | certain | JK section pins 1,12,4,3,2,13 (other section on sheet 1) |
| A4 | 7410 | (1270, 1130, 1360, 1225) | uncertain | 3-input NAND pins 1,2,13->12; designator read A4 (first glyph blurred; layout A4 = 7410 agrees) |
| B4 | 7400 | (1470, 1160, 1560, 1220) | certain | NAND pins 2,1->3 |
| B4 | 7400 | (1610, 1140, 1700, 1210) | certain | NAND pins 5,4->6 |
| B4 | 7400 | (1785, 1155, 1870, 1220) | certain | NAND pins 13,12->11 |
| E4 | 7404 | (1790, 1260, 1860, 1320) | certain | inverter, pins 4 and 3 printed |
| J5 | 74161 | (1925, 1150, 2140, 1250) | certain | 4-bit counter |
| J6 | 74161 | (2205, 1150, 2420, 1250) | certain | 4-bit counter, cascaded from J5 carry |
| L5 | 74107 | (2545, 1120, 2615, 1250) | certain | JK section pins 8,9,11,5,10 |
| J9 | 7410 | (2560, 970, 2650, 1045) | certain | 3-input NAND pins 2,13,1->12 (pin 2 as printed; 7410 section is 1,2,13->12) |
| L6 | 7400 | (2790, 1260, 2875, 1320) | certain | NAND pins 13,12->11 |
| J4 | 7425 | (1420, 1370, 1500, 1460) | uncertain | dual 4-input NOR with strobe, pins 2,1,4,5 (strobe 3)->6; designator partly hidden by +5 strobe wire, reads J4 (layout J4 = 7425); .01? uF capacitor to ground on its output |
| J4 | 7425 | (1420, 1580, 1500, 1660) | uncertain | second section pins 13,10,9,12 (strobe 11)->8; designator hidden by strobe wire |
| H4 | 7420 | (1650, 1355, 1745, 1475) | uncertain | 4-input NAND pins 9,12?,13,10->8; designator printed like 'N4' - no row N on Wheels, read as H4 (drafter's H looks like N; layout H4 = 7420) |
| H3 | 7402 | (1800, 1400, 1880, 1460) | uncertain | NOR pins 12,11->13; printed like 'N3', read H3 (layout H3 = 7402) |
| K7 | 7474 | (2040, 1400, 2115, 1545) | certain | D-FF section pins 12,11,10,13,9 ('(74)'); other section on sheet 1 |
| K5 | 7420 | (1655, 1635, 1740, 1725) | certain | 4-input NAND pins 13,12,9,10->8 |
| H3 | 7402 | (1800, 1675, 1890, 1730) | uncertain | NOR pins 8,9->10; printed like 'N3', read H3 |
| K3 | 7410 | (2195, 1395, 2290, 1485) | certain | 3-input NAND pins 13,2,1->12 (other two sections on sheet 1) |
| K6 | 7425 | (2415, 1390, 2500, 1510) | uncertain | 4-input NOR with strobe pins 2,1,4,5 (strobe 3)->6; K6 vs K8 (layout K6 = 7425) |
| H2 | 7400 | (2200, 1545, 2285, 1610) | certain | NAND pins 12,13->11 |
| H2 | 7400 | (2335, 1560, 2420, 1620) | certain | NAND pins 10,9->8 |
| L6 | 7400 | (2575, 1405, 2660, 1465) | certain | NAND pins 4,5->6 |
| F4 | 7400 | (2575, 1565, 2665, 1630) | certain | NAND pins 9,10->8 |
| D3 | 7427 | (2340, 1660, 2430, 1750) | certain | 3-input NOR pins 2?,13,1->12 (7427 section 1,2,13->12) |
| K1 | 7486 | (2170, 1705, 2250, 1765) | certain | XOR pins 1,2->3 |
| E3 | 7425 | (2035, 1660, 2120, 1770) | uncertain | 4-input NOR with strobe pins 13,10,9,12 (strobe 11)->8; designator partly hidden, read E3 (layout E3 = 7425) |
| E4 | 7404 | (2595, 1675, 2660, 1730) | certain | inverter pins 11->10 |
| E4 | 7404 | (2765, 1410, 2835, 1470) | certain | inverter pins 13->12, feeds 2.7K video resistor |
| F4 | 7400 | (2755, 1590, 2835, 1640) | certain | NAND pins 12,13->11, feeds 2.2K video resistor |
| F4 | 7400 | (2755, 1680, 2835, 1740) | certain | NAND pins 5,4->6, feeds 820 ohm video resistor |
| L5 | 74107 | (1425, 1675, 1500, 1800) | certain | JK section pins 1,12,4,2?,13 (Q pin 3 not seen) |
| L6 | 7400 | (1260, 1730, 1330, 1810) | certain | NAND drawn vertically, pins 10,9->8 |

## Off-sheet / named signals (41)

Corrected from the pin-level trace (`docs/trace/SHEET_02_TRACE.md`, 15 November 2026; reviewed 18 November 2026). The first reading of this index is in git history.

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `COIN` | in (chevron) | (1150, 725, 1200, 750) | uncertain | D3.5; letters blurred (trace 15 Nov 2026 U10) |
| `/IGNTN` | in (chevron) | (1165, 755, 1230, 785) | uncertain | D3.4; index read /EXTND (trace 15 Nov 2026 U10) |
| `CRASH` | in (chevron) | (1195, 785, 1250, 810) | uncertain | D3.3 (trace 15 Nov 2026 U10) |
| `CASTOP` | out (arrow) | (1612, 735, 1690, 755) | certain | C3.2 (/Q); note 'C CAR STOPPED'; index read CRSTOP |
| `CASTOP` | out (arrow) | (1612, 760, 1690, 782) | certain | same wire as the label above, no overbar |
| `CRMTN` | out (arrow) | (1735, 728, 1830, 755) | uncertain | B4.6, complement of CAMTN (trace 15 Nov 2026 U8) |
| `VIDEO OUT` | out (arrow) | (2945, 690, 3060, 715) | certain | through 4.7 MF from the resistor bus; circled 20 beside it is not TP20 (trace 15 Nov 2026 U11) |
| `CRSBR` | out (arrow, pointing left) | (610, 1910, 690, 1935) | uncertain | J4.6; glyphs CRS?R, placed by sheet 3's TP33 (trace 15 Nov 2026 U7) |
| `DSPED1` | in (chevron) | (770, 1950, 860, 1980) | clear | A4.2; index read PAPER A |
| `DSPED2` | in (chevron) | (745, 1980, 835, 2010) | clear | A4.1; index read PAPER B |
| `LO SHFT` | in (chevron) | (728, 2012, 800, 2030) | certain | C3.1 (J) |
| `TH` | out (arrow) | (915, 1955, 950, 1972) | clear | E4.4; note '~ C CAR SPEED' |
| `CAMTN` | out (arrow) | (865, 1985, 920, 2000) | clear | B4.3; note 'C CAR IN MOTION' |
| `CRSBL` | out (arrow, pointing left) | (1465, 1880, 1530, 1900) | uncertain | J4.8; glyphs CRS?A, index read SA?RA; placed by sheet 3's TP32 (trace 15 Nov 2026 U7) |
| `C CAR` | in (chevron) | (2015, 1945, 2080, 1965) | clear | E3.10 |
| `R CAR` | in (chevron) | (1990, 1975, 2065, 1995) | clear | E3.9; drawn R like A, index read A CAR |
| `(illegible)` | in (chevron) | (2170, 1885, 2195, 1905) | uncertain | K1.2; one blot, index read 9 (trace 15 Nov 2026 U6) |
| `/SCRVID` | in (chevron) | (2740, 1880, 2830, 1905) | certain | F4.4; overbar clear |
| `CASTOP` | out (arrow) | (3065, 1875, 3130, 1900) | clear | same wire as C3.2, via y~797 and x~3060 |
| `?DG-STY` | out (arrow) | (3125, 1855, 3215, 1872) | uncertain | H2.8 latch; same shapes as sheet 7's ?DG-STY (trace 15 Nov 2026 U9); index read 20?-43V |
| `/VRST` | in (named wire end, vertical) | (805, 1845, 841, 1940) | uncertain | bottom row x~835; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `CLK` | in (named wire end, vertical) | (888, 1845, 924, 1940) | clear | bottom row x~918; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `128(V)` | in (named wire end, vertical) | (916, 1845, 952, 1940) | uncertain | bottom row x~946; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `32(V)` | in (named wire end, vertical) | (944, 1845, 980, 1940) | uncertain | bottom row x~974; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `16(V)` | in (named wire end, vertical) | (971, 1845, 1007, 1940) | uncertain | bottom row x~1001; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `/2(V)` | in (named wire end, vertical) | (999, 1845, 1035, 1940) | uncertain | bottom row x~1029; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `/4(V)` | in (named wire end, vertical) | (1028, 1845, 1064, 1940) | uncertain | bottom row x~1058; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `/8(V)` | in (named wire end, vertical) | (1055, 1845, 1091, 1940) | uncertain | bottom row x~1085; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `/64(V)` | in (named wire end, vertical) | (1084, 1845, 1120, 1940) | uncertain | bottom row x~1114; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `/128(V)` | in (named wire end, vertical) | (1112, 1845, 1148, 1940) | uncertain | bottom row x~1142; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `32(H)` | in (named wire end, vertical) | (1139, 1845, 1175, 1940) | uncertain | bottom row x~1169; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `128(H)` | in (named wire end, vertical) | (1167, 1845, 1203, 1940) | uncertain | bottom row x~1197; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `HRST` | in (named wire end, vertical) | (1363, 1845, 1399, 1940) | uncertain | bottom row x~1393; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `8(V)` | in (named wire end, vertical) | (1531, 1845, 1567, 1940) | uncertain | bottom row x~1561; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `4(V)` | in (named wire end, vertical) | (1559, 1845, 1595, 1940) | uncertain | bottom row x~1589; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `2(V)` | in (named wire end, vertical) | (1587, 1845, 1623, 1940) | uncertain | bottom row x~1617; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `8(V)` | in (named wire end, vertical) | (1893, 1845, 1929, 1940) | uncertain | bottom row x~1923; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `2(V)` | in (named wire end, vertical) | (1923, 1845, 1959, 1940) | clear | bottom row x~1953; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `V BLNK` | in (named wire end, vertical) | (2259, 1845, 2295, 1940) | uncertain | bottom row x~2289; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `H BLNK` | in (named wire end, vertical) | (2287, 1845, 2323, 1940) | uncertain | bottom row x~2317; read by glyph shape and sheet 1's signals (trace 15 Nov 2026 U1) |
| `/COMPSYNC` | in (named wire end, vertical) | (2683, 1835, 2700, 1900) | uncertain | F4.13 and the 270 ohm; a black strip under an overbar (trace 15 Nov 2026 U5) |

## Edge connector, pots, switches, crystal, power, other

- Video summation resistors: 2.7K (from E4 pin 12), 2.2K (from F4 pin 11), 820 ohm (from F4 pin 6), 270 ohm (from a named input line); boxes around (2850,1400,3000,1800)
- Capacitor 4.7 uF (printed '4.7MF', polarised) near (2930,1120,2990,1170) on the video bus
- Capacitor '.01 MF' (value uncertain) from J4 pin 6 to ground near (1520,1440,1560,1480)
- Dashed box outlines the COURSE GENERATION & SPEED CONTROL / VIDEO SUMMATION area (approx (720,800)-(3000,1860))
- No edge-connector pin numbers are printed except possibly the circled 20 by VIDEO OUT; no pots, switches or crystal

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 16 | LO during game over going to HI during game. Pulses LO during crash. |  | D3.6 (trace 15 Nov 2026) |
| 17 | HI during game over going to LO during game. Rises HI during crash. |  | C3.2 (CASTOP) (trace 15 Nov 2026) |
| 18 | HI and pulsing. | Dark horizontal bar increases in width as control car is accelerated. | A4.12 (trace 15 Nov 2026) |
| 19 | HI and pulsing. | Similar to TP18. | E4.4 (TH) (trace 15 Nov 2026) |
| 20 | LO and pulsing. | Narrow light vertical lines moving with with course. | J5.15 (RCO) (trace 15 Nov 2026) |
| 21 | LO and pulsing. | Two vertical columns approximately 1/2 inch wide moving with course. | J6.15 (RCO) (trace 15 Nov 2026) |
| 22 | HI, LO and pulsing. | Wide light and dark vertical columns moving with course. | L5.5 (trace 15 Nov 2026) |
| 23 | HI and pulsing. | Thin dark line moving with course | J9.12 (/LOAD) (trace 15 Nov 2026) |
| 24 | LO and pulsing | Intensifies hay bales. | K6.6 (trace 15 Nov 2026) |
| 25 | HI and pulsing. | Dark line defining upper boundary of course. | H4.8 (trace 15 Nov 2026) |
| 26 | LO and pulsing. | Light horizontal bar 1/2 inch wide and above lower boundary of course. | J4.8 (trace 15 Nov 2026) |
| 27 | HI and pulsing. | Dark line defining lower boundary of course. | K5.8 (trace 15 Nov 2026) |
| 28 | HI and pulsing. | Darkens R Cars, C Ca[r ...] (cut off at right edge of scan) | E3.8 (trace 15 Nov 2026) |
| 29 | HI, LO and pulsing. | Light and dark vertic[al ... approxi]mately 1/2 inch wide inside course. (partly cut off) | L6.11 (trace 15 Nov 2026) |
| 30 | HI and pulsing. | Inverts hay bales. | L6.6 (trace 15 Nov 2026) |
| 31 | HI, LO and pulsing. | Dark rectangles over [...] (cut off at right edge of scan) | F4.8 (trace 15 Nov 2026) |

## PROMs / ROMs

none

## Diode matrices

none

## Unresolved

- See docs/trace/SHEET_02_TRACE.md, Unresolved U1-U14 (trace 15 November
  2026, review 18 November 2026).
- TP28, TP29, TP31 video notes cut off at right scan edge.
