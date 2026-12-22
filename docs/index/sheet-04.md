# Wheels schematic sheet 04 — index

Source image: `schematics/wheels/wheels-sch-p04.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 5 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): R CAR HORIZONTAL POSITION: horizontal counters F5/H5 (74161) with E5 flip-flops, H6 (74154) decoder producing R-car column strobes, car-shape generation through a 4 x 16 diode matrix (1N914, block resistors) read by F6 (74150) multiplexer, giving R CAR VIDEO; wheel stripes (WHEEL MODULATION). Probe notes: light stripe over body of each R car, serrated stripes over halves of the wheels, dark vertical line moving horizontally with the R cars, lightens car images.

## Titles of functional blocks (as printed)

- R CAR HORIZONTAL POSITION
- note 'R CAR VIDEO' (by RCAR outputs)
- note 'WHEEL MODULATION' (by output E)
- note 'BLOCK RESISTORS  8 UNITS EACH   VALUE = 15 K ohm 5 %'
- note 'ALL DIODES 1N914'
- 74150 label 'DATA SELECTS'

## ICs (21 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| C4 | 7493 | (1065, 890, 1210, 970) | certain | 4-bit counter; layout C4 = 7493 |
| E4 | 7404 | (1435, 890, 1495, 945) | certain | inverter 5->6 |
| B4 | 7400 | (1285, 1015, 1360, 1080) | certain | NAND pins 10,9->8 |
| D4 | 7486 | (1430, 1030, 1510, 1090) | certain | XOR pins 9,10->8 (TP65) |
| D6 | 7404 | (1200, 1120, 1275, 1170) | certain | inverter 11->10 |
| D4 | 7486 | (1200, 1255, 1290, 1315) | certain | XOR pins 12,13->11 (TP66) |
| D4 | 7486 | (1200, 1480, 1290, 1540) | certain | XOR pins 1,2->3 (TP67) |
| D6 | 7404 | (1355, 1145, 1420, 1195) | certain | inverter 9->8 |
| D6 | 7404 | (1355, 1375, 1420, 1420) | certain | inverter 5->6 |
| E6 | 7420 | (1545, 1095, 1645, 1205) | certain | 4-input NAND pins 2,4,1,5->6 (TP70), drives a diode-matrix row |
| E6 | 7420 | (1545, 1240, 1645, 1350) | certain | 4-input NAND pins 13,9,12,10->8 (TP71), drives a diode-matrix row |
| D7 | 7400 | (1565, 1380, 1645, 1440) | certain | NAND pins 13,12->11 (TP72), drives a diode-matrix row |
| D7 | 7400 | (1565, 1465, 1645, 1520) | certain | NAND pins 9,10->8 (TP73), drives a diode-matrix row |
| F6 | 74150 | (2100, 1495, 2600, 1575) | certain | 16-to-1 mux; data inputs E0-E15 from the diode-matrix columns; selects A-D pins 15,14,13,11 from F5/H5 lines; strobe pin 9 to ground; output pin 10 (TP74) with .001 uF to ground |
| E5 | 74107 | (1385, 1645, 1460, 1770) | certain | JK section pins 8,9,11,5,6,10 (TP68 on Q) |
| L3 | 7400 | (1215, 1770, 1295, 1835) | certain | NAND pins 10,9->8, to E5 clear |
| F5 | 74161 | (1865, 1800, 2075, 1905) | certain | R car horizontal counter |
| H5 | 74161 | (2145, 1810, 2355, 1905) | certain | printed like 'N5' (drafter's H); layout H5 = 74161; confirmed by the trace and review |
| E5 | 74107 | (2455, 1795, 2525, 1920) | certain | JK section pins 1,12,4,3,2,13 |
| H11 | 7410 | (2595, 1790, 2670, 1880) | certain | 3-input NAND pins 13,1,2->12 drawn vertically; printed like 'N11'; layout H11 = 7410 (TP69); confirmed by the trace and review |
| H6 | 74154 | (2200, 2040, 2385, 2120) | certain | 4-to-16 decoder, only 5 outputs drawn, to R3/R8/R12/R9/R5 (pins 4, 9, 14, 10, 6 per the trace); printed like 'N6'; layout H6/H7 = 74154 (double-width); confirmed by the trace and review |

## Off-sheet / named signals (26)

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `1(V)` | in (vertical, top) | (808, 685, 828, 750) | uncertain | digit blurred |
| `2(V)` | in (vertical, top) | (838, 685, 858, 750) | uncertain | 2 vs 8 |
| `/V RST` | in (vertical, top) | (864, 685, 884, 750) | uncertain | overlined VRST |
| `1(H)` | in (vertical, top) | (990, 685, 1010, 750) | uncertain | reads '1(H)' / '1(V)' |
| `V RST` | in (vertical, top) | (1016, 685, 1036, 750) | uncertain | no bar seen; the index read /H RST; C4's clock (trace U4, U10) |
| `D2` | out (arrow) | (930, 655, 960, 685) | uncertain | D2 vs Q2 |
| `D4` | out (arrow) | (1278, 675, 1340, 695) | uncertain | D4 vs Q4 |
| `D1` | out (arrow) | (1490, 635, 1540, 652) | uncertain | D1 vs Q1 |
| `D3` | out (arrow) | (1460, 690, 1515, 710) | uncertain | D3 vs Q3; E4 pin 6 |
| `TR` | in (chevron) | (1725, 615, 1785, 640) | uncertain | TR vs TH (sheet 2 has output 'TH ~ C CAR SPEED') |
| `CLK` | in (vertical, top) | (1765, 680, 1790, 740) | uncertain | vertical text, 'CLK' best guess |
| `RCAR` | out (arrow) | (2955, 615, 3030, 640) | uncertain | first of two; annotated 'R CAR VIDEO'; first letter R drawn like A |
| `RCAR` | out (arrow) | (2955, 645, 3030, 670) | uncertain | second; possibly barred version |
| `CRY 4` | out (arrow) | (3055, 865, 3130, 885) | certain |  |
| `CRY 6` | out (arrow) | (3085, 893, 3160, 913) | uncertain | digit 6 vs 5 vs E |
| `CRY 5` | out (arrow) | (3110, 920, 3185, 940) | uncertain | digit 5 vs F vs 8 |
| `CRY 1` | in (chevron) | (640, 850, 700, 870) | uncertain | digit 1 vs 2 |
| `CRY 2` | in (chevron) | (640, 1185, 700, 1205) | certain |  |
| `CRY 3` | in (chevron) | (640, 1525, 700, 1545) | certain |  |
| `CRY 4` | in (chevron) | (640, 1862, 700, 1882) | uncertain | digit 4 vs 9; kept apart from the output CRY 4 as [CRY4IN] (trace U5) |
| `R5` | out (arrow) | (2365, 2165, 2420, 2185) | clear | H6 Y5 pin 6; R drawn like A; to sheet 5; settled by the trace |
| `R9` | out (arrow) | (2340, 2195, 2395, 2213) | clear | H6 Y9 pin 10; to sheet 5; settled by the trace |
| `R12` | out (arrow) | (2310, 2223, 2370, 2242) | clear | H6 Y12 pin 14; to sheet 5; settled by the trace |
| `R8` | out (arrow) | (2280, 2252, 2340, 2270) | clear | H6 Y8 pin 9; to sheet 5; settled by the trace |
| `R3` | out (arrow) | (2265, 2280, 2310, 2298) | clear | H6 Y3 pin 4; R3, not R1 (trace U3 and review); to sheet 5 |
| `C` | out (arrow) | (1560, 2195, 1590, 2215) | clear | C, not E (trace U8): D4.8 = D3 xor 1(H), WHEEL MODULATION; also read by sheet 8 (L3.13) |

## Edge connector, pots, switches, crystal, power, other

- Capacitor .001 uF ('.001 MF') from F6 output (pin 10) to ground, box (2720,1520,2820,1580)
- Two 8-unit resistor blocks to +5 at the top of the diode matrix, box (1850,790,2880,920)
- No edge connector pins, pots, switches or crystal

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 64 | Same as TP38. |  | B4 pin 8 / D4 pin 9 node |
| 65 | HI, LO and pulsing. | Flickering narrow vertical columns. | D4 pin 8 output |
| 66 | LO and pulsing. | Light stripe over the body of each R Car and a light stripe over half of each wheel. | D4 pin 11 output |
| 67 | LO and pulsing. | Light stripe of the body of each R Car. | D4 pin 3 output |
| 68 | LO and pulsing. |  | E5 pin 5 (Q) line |
| 69 | HI and pulsing. | Dark vertical line moving horizontally with the R Cars. | H11 pin 12 output |
| 70 | HI and pulsing. | Dark serrated stripe over half of each R Car wheel. | E6 pin 6 |
| 71 | HI and pulsing. | Dark serrated stripe over the other half of the wheels. | E6 pin 8 |
| 72 | HI and pulsing. | Dark stripe over the [...] (cut off at right edge of scan) | D7 pin 11 |
| 73 | HI and pulsing. | Dark stripe over the [...] (cut off) | D7 pin 8 |
| 74 | LO and pulsing. | Lightens car images. | F6 pin 10 output |

## PROMs / ROMs

none

## Diode matrices

- 4 rows x 16 columns, 1N914 diodes ('ALL DIODES 1N914'), box (1840,780,2900,1240). Rows (horizontal lines at y ~972, 1056, 1141, 1225) are driven from E6 pin 6, E6 pin 8, D7 pin 11, D7 pin 8 (row-to-driver order not traced). Columns: two blocks of 8 pulled up to +5 through block resistors ('BLOCK RESISTORS 8 UNITS EACH, VALUE = 15 K ohm 5 %', value 15K vs 1.5K uncertain), each column wired to one 74150 data input of F6 (selector/reader = F6 74150, selects from F5/H5 counter lines).
- Diode positions as drawn (columns counted left to right, 1-8 left block at x ~1880..2275, 9-16 right block at x ~2415..2810; NOT traced to 74150 input numbers, uncertain): row 1: 3,4,5,12,13,14,15; row 2: 3,4,5,12,13,14,15; row 3: 4,8,9,10,11,13; row 4: 1-8,11,12,13,14. Crops (1800,760,2380,1260) and (2330,760,2900,1260).

## Unresolved

- Diode matrix: column order versus 74150 inputs E0-E15 and row-to-driver mapping not traced; diode pattern above is a visual count only.
- Block resistor value '15 K' vs '1.5 K' (2350,800,2560,830).
- H6 output labels A5/A9/A12/A8/A1 (2265,2165,2420,2298): R vs A, 12 vs 13, 1 vs 3.
- Top vertical input labels (808,685,1036,750) and CLK (1765,680,1790,740): doubtful.
- CRY 5/6 output digits (3085,893,3185,940).
- D1-D4 outputs could be Q1-Q4.
- Designators printed N5/N6/N11 read as H5/H6/H11 (layout glance).
- TP72/TP73 video notes cut off at the right scan edge.
