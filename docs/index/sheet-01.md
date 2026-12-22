# Wheels schematic sheet 01 — index

Source image: `schematics/wheels/wheels-sch-p01.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 5 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

**Corrected on 11 November 2026 by the sheet 1 trace** (`docs/trace/SHEET_01_TRACE.md`): L7 and L8 (7493, the V counter) added to the IC table; the K4 and M1 labels are outputs, not inputs, and the M1 label is /8(V); the wire label read "CLR" is "CLK" and is dropped as a separate signal; test-point positions and overbar polarities are from the traced wiring. The trace is now the reference for this sheet.

Function (from printed titles and probe notes only): Master clock (crystal oscillator), horizontal sync chain (H counter 1(H)..256(H), H reset, H sync, H blank) and vertical sync chain (V counter 1(V)..256(V), V reset, V sync, V blank), composite sync output.

## Titles of functional blocks (as printed)

- CLOCK
- HORIZ SYNC
- VERT SYNC

## ICs (19 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| C9 | 7404 | (840, 1060, 1130, 1190) | certain | 3 inverter sections drawn (crystal oscillator, pins 1-2, 3-4 (pin 3 read '1'? two sections show '1'), 9-8); type printed '04' inside symbol; layout C9 = 7404 |
| C3 | 74107 | (1160, 1080, 1240, 1200) | certain | 1 JK section (pins 8,9,11,5,10), printed '(107)'; divides oscillator; layout C3 = 74107 |
| M8 | 7493 | (1350, 1060, 1500, 1170) | certain | H counter low nibble, outputs 1(H) 2(H) 4(H) 8(H) |
| M7 | 7493 | (1600, 1060, 1750, 1170) | certain | H counter, outputs 16(H) 32(H) 64(H) 128(H) |
| J3 | 74107 | (1810, 1140, 1890, 1260) | certain | H-side section (pins 8,9,11,5,6,10); outputs 256(H), /256(H) |
| M6 | 7430 | (1780, 1340, 1870, 1560) | certain | 1 x 8-input NAND, output pin 8 |
| K7 | 7474 | (1920, 1380, 2000, 1560) | certain | 1 D flip-flop section, printed '(74)', pins 2,3,4,1,5,6 |
| K4 | 7404 | (1060, 1290, 1140, 1440) | certain | 2 inverter sections on the H side (5->6, 3->4), drawn pointing left: outputs are /8(H) and /64(H) (corrected by the sheet 1 trace, 11 November 2026) |
| K4 | 7404 | (2150, 1300, 2220, 1530) | certain | 4 inverter sections on the V side (1->2, 13->12, 11->10, 9->8), drawn pointing left: outputs are the /(V) labels (corrected by the sheet 1 trace, 11 November 2026) |
| M5 | 7400 | (1310, 1630, 1790, 1820) | certain | 4 NAND sections (12,13->11; 1,2->3 and 4,5->6 cross-coupled latch; 9,10->8) |
| M1 | 7404 | (2200, 1595, 2260, 1660) | certain | 1 inverter 5->6, output /8(V) (corrected by the sheet 1 trace, 11 November 2026) |
| K3 | 7410 | (2670, 1340, 2760, 1430) | certain | 3-input NAND pins 3,4,5->6; designator looks like K1 or K3; layout K1 = 7486 and K3 = 7410, so K3 (layout glance) (confirmed by the sheet 1 trace and review, 11 November 2026) |
| K2 | 7474 | (2820, 1310, 2900, 1520) | certain | 1 D flip-flop section, '(74)', pins 2,3,4,1,5,6; outputs /V RST, V RST |
| F3 | 7402 | (2470, 1620, 2560, 1800) | certain | 2 NOR sections cross-coupled (5,6->4; 2,3->1); designator F3 vs F8 (layout F3 = 7402) (confirmed by the sheet 1 trace and review, 11 November 2026) |
| K3 | 7410 | (2700, 1720, 2800, 1810) | certain | 3-input NAND pins 9,10,11->8 |
| D4 | 7486 | (2870, 1800, 2950, 1870) | certain | 1 XOR section pins 4,5->6; output COMP SYNC |
| E4 | 7404 | (2995, 1790, 3060, 1860) | certain | 1 inverter pins 9->8; output /COMP SYNC |
| L7 | 7493 | (2260, 1060, 2410, 1170) | certain | V counter low nibble, outputs 1(V) 2(V) 4(V) 8(V); added by the sheet 1 trace, 11 November 2026 (the index had left it out) |
| L8 | 7493 | (2510, 1060, 2660, 1170) | uncertain | V counter, outputs 16(V) 32(V) 64(V) 128(V); designator digit blurred, read 8 (trace U7); added by the sheet 1 trace, 11 November 2026 |

## Off-sheet / named signals (39)

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `1(H)` | out (named wire) | (1370, 1180, 1400, 1260) | certain | M8 output |
| `2(H)` | out (named wire) | (1400, 1180, 1430, 1260) | certain | M8 |
| `4(H)` | out (named wire) | (1430, 1180, 1460, 1260) | certain | M8 |
| `8(H)` | out (named wire) | (1460, 1180, 1500, 1260) | certain | M8 |
| `16(H)` | out (named wire) | (1610, 1180, 1640, 1260) | certain | M7 |
| `32(H)` | out (named wire) | (1640, 1180, 1670, 1260) | certain | M7 |
| `64(H)` | out (named wire) | (1670, 1180, 1710, 1260) | certain | M7 |
| `128(H)` | out (named wire) | (1710, 1180, 1750, 1260) | certain | M7 |
| `256(H)` | out | (1880, 1150, 1990, 1180) | certain | J3 pin 5 |
| `/256(H)` | out | (1880, 1205, 1990, 1235) | certain | J3 pin 6 |
| `1(V)` | out (named wire) | (2260, 1190, 2290, 1260) | certain | L7 |
| `2(V)` | out (named wire) | (2290, 1190, 2320, 1260) | certain | L7 |
| `4(V)` | out (named wire) | (2320, 1190, 2350, 1260) | certain | L7 |
| `8(V)` | out (named wire) | (2350, 1190, 2400, 1260) | certain | L7 |
| `16(V)` | out (named wire) | (2510, 1190, 2545, 1260) | certain | L8 |
| `32(V)` | out (named wire) | (2545, 1190, 2580, 1260) | certain | L8 |
| `64(V)` | out (named wire) | (2580, 1190, 2615, 1260) | certain | L8 |
| `128(V)` | out (named wire) | (2615, 1190, 2650, 1260) | certain | L8 |
| `256(V)` | out | (2780, 1155, 2880, 1185) | certain | J3 (V section) pin 3 |
| `/256(V)` | out | (2780, 1210, 2880, 1240) | certain | J3 pin 2 |
| `/8(H)` | out | (965, 1295, 1035, 1330) | certain | K4.6 output; digits fixed by the traced wire (corrected by the sheet 1 trace, 11 November 2026; the index had read it as an input) |
| `/64(H)` | out | (960, 1380, 1045, 1415) | certain | K4.4 output; digits fixed by the traced wire (corrected by the sheet 1 trace, 11 November 2026; the index had read it as an input) |
| `/2(V)` | out | (2120, 1300, 2170, 1340) | certain | K4.2 output; digits fixed by the traced wire (corrected by the sheet 1 trace, 11 November 2026; the index had read it as an input) |
| `/4(V)` | out | (2120, 1360, 2170, 1395) | certain | K4.12 output; digits fixed by the traced wire (corrected by the sheet 1 trace, 11 November 2026; the index had read it as an input) |
| `/64(V)` | out | (2115, 1415, 2170, 1450) | certain | K4.10 output; digits fixed by the traced wire (corrected by the sheet 1 trace, 11 November 2026; the index had read it as an input) |
| `/128(V)` | out | (2110, 1470, 2170, 1505) | certain | K4.8 output; digits fixed by the traced wire (corrected by the sheet 1 trace, 11 November 2026; the index had read it as an input) |
| `/8(V)` | out | (2110, 1595, 2150, 1630) | certain | M1.6 output; also to K3.9 (corrected by the sheet 1 trace, 11 November 2026; the index had "?(V)", input) |
| `CLK` | out (wire end, bottom left) | (1270, 1975, 1335, 1995) | certain | wire from C3 output column |
| `/V RST` | out | (2995, 1355, 3080, 1390) | certain | bar visible but blurred; K2 pin 5; polarity fixed by the traced wiring (corrected by the sheet 1 trace, 11 November 2026) |
| `V RST` | out | (2995, 1415, 3080, 1450) | certain | K2 pin 6 |
| `H RST` | out | (2985, 1520, 3080, 1550) | certain | first letter H read through blur; polarity fixed by the traced wiring (corrected by the sheet 1 trace, 11 November 2026) |
| `/H RST` | out | (2985, 1550, 3080, 1580) | certain | bar presumed (heavy top); first letter H; polarity fixed by the traced wiring (corrected by the sheet 1 trace, 11 November 2026) |
| `/V BLNK` | out | (2970, 1630, 3035, 1660) | certain | heavy top suggests bar; F3 pin 4 line; polarity fixed by the traced wiring (corrected by the sheet 1 trace, 11 November 2026) |
| `V BLNK` | out | (2970, 1665, 3035, 1685) | certain |  |
| `/V SYNC` | out | (2970, 1745, 3035, 1770) | certain | bar uncertain; K3 pin 8 line; polarity fixed by the traced wiring (corrected by the sheet 1 trace, 11 November 2026) |
| `/COMP SYNC` | out | (3060, 1805, 3150, 1830) | certain | E4 pin 8, clear overline |
| `COMP SYNC` | out | (3060, 1840, 3150, 1865) | certain | D4 pin 6; TP15 |
| `/H SYNC` | out | (2970, 1895, 3035, 1920) | certain | overline visible; letters 'H SYNC' blurred; polarity fixed by the traced wiring (corrected by the sheet 1 trace, 11 November 2026) |
| `H BLNK` | out | (2965, 1975, 3035, 1995) | certain | bar presence unclear; polarity fixed by the traced wiring (corrected by the sheet 1 trace, 11 November 2026) |

## Edge connector, pots, switches, crystal, power, other

- Crystal 'XTAL 14.31? MHz' printed as '1 4.314 1? MHz' (probably 14.318 MHz, digits blurred, uncertain), box (830,900,960,940)
- Oscillator parts: two 330 ohm resistors, 0.1 uF coupling capacitor, 100 pF feedback capacitor, box (840,900,1130,1060)
- +5 and ground symbols on counters (power only); no edge connector pins, pots or switches on this sheet

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 1 | HI, LO and pulsing. |  | CLK, C3.5 -> M8.14 wire |
| 2 | HI, LO and pulsing. |  | M8.11 -> M7.14 wire |
| 3 | HI, LO and pulsing. | Alternating light and dark vertical columns approximately 3 1/2 inches wide. | 128(H) wire (M7.11) |
| 4 | HI, LO and pulsing. | Divides CRT approximately in half where left half is light and right half is dark. | J3.5, 256(H) |
| 5 | LO and pulsing. | Narrow white vertical line at extreme right edge of course. | H RST vertical x~2073 (K7.6) |
| 6 | HI, LO and pulsing. | Produces five vertical columns where on[e] is visible to the left of the score, two are in center of CRT. | M5.11 wire |
| 7 | LO and pulsing. |  | H BLNK rail y~1988 (M5.6) |
| 8 | HI and pulsing. |  | M5.8 wire (/H SYNC) |
| 9 | HI, LO and pulsing. | Alternating light and dark horizontal bars approximately 1/2 inch wide. | L7.11 -> L8.14 wire (8(V)) |
| 10 | HI, LO and pulsing. | Divides CRT in half vertically where top half is dark and bottom half is light. | 128(V) wire (L8.11) |
| 11 | LO and pulsing. | Narrow light horizontal bar at bottom of CRT. | J3.3, 256(V) |
| 12 | LO and pulsing. | Single light horizon[tal ...] CRT. (text cut off at right edge of scan) | V RST vertical x~2973 (K2.6) |
| 13 | LO and pulsing. | Narrow light horizo[ntal ...] CRT. (text cut off at right edge of scan) | F3.1 wire (V BLNK) |
| 14 | HI and pulsing. |  | K3.8 (/V SYNC) |
| 15 | LO and pulsing. |  | COMP SYNC (D4.6) |

## PROMs / ROMs

none

## Diode matrices

none

## Unresolved

- Settled or carried forward by docs/trace/SHEET_01_TRACE.md: see its Unresolved list U1-U15.
- Crystal print on the sheet (800,880,980,940) is unreadable; 14.318 MHz is from ops manual p14.
- Test point 4's video note does not fit 256(H) (trace U9); test point 6's note not reconciled (U10).
- Test point 12 and 13 video notes are cut off at the right edge of the scan (x>3290).
