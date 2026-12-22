# Wheels schematic sheet 03 — index

Source image: `schematics/wheels/wheels-sch-p03.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 5 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): R CAR VERTICAL POSITION: three pairs of 74161 counters (B5/A5, B6/A6, B7/A7), one per robot car, with up/down direction latches set when a car meets the upper or lower course boundary, a time/random counter selection through C8 (74153), and window/bar decoding (C5/C6/C7, D5, D3). Probe notes: cars change direction at boundaries; dark horizontal line moving with one of the cars.

## Titles of functional blocks (as printed)

- R CAR VERTICAL POSITION
- note 'COURSE BOUNDARIES' (top left, by the CRSB? inputs)
- note 'COURSE BOUNDARIES' (bottom left, by CRSER / CRSRL)

## ICs (44 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| A8 | 7400 | (705, 1115, 790, 1175) | certain | NAND pins 4,5->6, part of cross-coupled latch with the 7410 below |
| A4 | 7410 | (705, 1230, 795, 1300) | certain | 3-input NAND section b (3,4,5->6), latch partner of A8b; printed like A1; A4 by the layout (trace, 19 November 2026) |
| C8 | 74153 | (1090, 1090, 1195, 1245) | certain | section 1: C0-C3 pins 6,5,4,3, out pin 7, strobe pin 1; select pin 2 area; printed '(153)' |
| C8 | 74153 | (1090, 1315, 1190, 1465) | certain | section 2: C0-C3 pins 10,11,12,13, out pin 9, strobe pin 15, select pin 14 shown |
| B8 | 7400 | (1385, 1110, 1460, 1175) | certain | NAND pins 5,4->6 |
| B9 | 7474 | (1385, 1275, 1460, 1400) | certain | D-FF pins 4,2,3,1,5,6 '(74)' |
| B8 | 7400 | (1370, 1590, 1460, 1650) | certain | NAND pins 9,10->8 |
| A8 | 7400 | (700, 1440, 785, 1495) | certain | NAND pins 1,2->3 |
| B8 | 7400 | (885, 1440, 970, 1495) | certain | NAND pins 2,1->3 |
| A8 | 7400 | (690, 1715, 775, 1775) | certain | NAND pins 12,13->11 |
| B8 | 7400 | (920, 1720, 990, 1780) | certain | NAND pins 12,13->11; B8 (two closed loops) (trace, 19 November 2026) |
| A9 | 7400 | (690, 2040, 770, 2105) | certain | NAND pins 4,5->6 |
| A9 | 7400 | (915, 2050, 985, 2105) | certain | NAND pins 2,1->3 |
| B9 | 7474 | (1370, 1745, 1450, 1890) | certain | D-FF section b (pins 8-13); printed like 'A9' but A9's four NANDs are all on this sheet, so B9 (trace, 19 November 2026) |
| A9 | 7400 | (1365, 1925, 1450, 1985) | certain | NAND pins 9,10->8, cross-coupled with next |
| A9 | 7400 | (1365, 2040, 1450, 2100) | certain | NAND pins 13,12->11 |
| B5 | 74161 | (1695, 1110, 1875, 1210) | certain | R car 1 vertical counter low |
| A5 | 74161 | (1985, 1110, 2170, 1210) | certain | R car 1 vertical counter high |
| B6 | 74161 | (1685, 1520, 1875, 1620) | certain | R car 2 counter low |
| A6 | 74161 | (1980, 1520, 2165, 1620) | certain | R car 2 counter high |
| B7 | 74161 | (1675, 1925, 1865, 2020) | certain | R car 3 counter low |
| A7 | 74161 | (1975, 1925, 2160, 2020) | certain | R car 3 counter high |
| C5 | 7400 | (2280, 1135, 2355, 1195) | certain | NAND pins 9,10->8 (TP54) |
| C6 | 7400 | (2275, 1545, 2350, 1605) | certain | NAND pins 9,10->8 (TP55) |
| C7 | 7400 | (2270, 1955, 2340, 2015) | certain | NAND pins 9,10->8 (TP56) |
| D7 | 7400 | (2605, 1045, 2675, 1100) | certain | NAND pins 2,1->3 |
| A8 | 7400 | (2590, 1445, 2670, 1510) | certain | NAND pins 10,9->8; A8 (D7's four gates are taken) (trace, 19 November 2026) |
| D7 | 7400 | (2595, 1860, 2665, 1920) | certain | NAND pins 5,4->6 |
| D6 | 7404 | (2640, 1190, 2705, 1245) | certain | inverter 3->4 |
| D6 | 7404 | (2615, 1600, 2695, 1650) | certain | inverter 13->12 |
| D6 | 7404 | (2635, 2010, 2695, 2055) | certain | inverter 1->2 |
| C5 | 7400 | (2870, 1055, 2945, 1105) | certain | NAND pins 2,1->3 |
| C5 | 7400 | (2870, 1150, 2945, 1205) | certain | NAND pins 12,13->11 |
| C5 | 7400 | (2870, 1250, 2945, 1300) | certain | NAND pins 5,4->6 |
| C6 | 7400 | (2870, 1465, 2940, 1515) | certain | NAND pins 2,1->3 |
| C6 | 7400 | (2870, 1560, 2940, 1610) | certain | NAND pins 12,13->11 |
| C6 | 7400 | (2870, 1640, 2940, 1695) | certain | NAND pins 5,4->6 |
| C7 | 7400 | (2865, 1865, 2935, 1925) | certain | NAND pins 2,1->3 |
| C7 | 7400 | (2865, 1960, 2935, 2020) | certain | NAND pins 12,13->11 |
| C7 | 7400 | (2865, 2060, 2935, 2120) | certain | NAND pins 5,4->6 |
| D3 | 7427 | (3220, 1050, 3295, 1110) | uncertain | 3-input NOR pins 11,10,9->(8); output side cut off at scan edge |
| D5 | 7410 | (3215, 1370, 3295, 1465) | certain | 3-input NAND pins 13,2,1->12 (output pin partly cut) |
| D5 | 7410 | (3205, 1705, 3290, 1795) | certain | 3-input NAND pins 4,5,3->6 (the glyph like 9 is 3) (trace, 19 November 2026) |
| D5 | 7410 | (3205, 2050, 3290, 2125) | certain | 3-input NAND pins 9,11,10->8 |

## Off-sheet / named signals (19)

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `CRSBL` | in (chevron) | (385, 735, 460, 760) | uncertain | reads CASBL/CRSBL/CRSEL; 'COURSE BOUNDARIES' note |
| `CRSBR` | in (chevron) | (410, 765, 490, 790) | uncertain | reads CASRA/CRSBR |
| `Z` | in (chevron) | (455, 795, 480, 820) | uncertain | single glyph Z vs 2 (TP34 'score units counter reaches 8') |
| `D` | in (chevron) | (1000, 830, 1030, 850) | uncertain | glyph like 'a'/'D'/'Q'; TP36 |
| `D2` | in (chevron) | (1040, 855, 1080, 875) | uncertain | reads D2/Q2; TP37 |
| `D3` | in (chevron) | (1085, 880, 1125, 900) | uncertain | reads D3/Q3/D1; TP38 |
| `W` | in (chevron) | (1255, 775, 1285, 795) | certain | time counter bit (TP39 'second bit of time counter') |
| `V` | in (chevron) | (1300, 805, 1325, 825) | uncertain | V vs Y (TP40 'first bit of time counter') |
| `/H SYNC` | in (vertical, arrow at top) | (1530, 880, 1560, 960) | uncertain | vertical text, barred; letters ?SYNC |
| `/V BLNK` | in (vertical) | (1575, 880, 1610, 960) | uncertain | vertical text, barred; letters V?LNK |
| `CRY 1` | out (named wire) | (510, 1350, 555, 1370) | uncertain | A5.15 (car 1 band), to sheet 4 and the boundary gates; label also at (2300,1040,2355,1060) (trace, 19 November 2026); sheet 4 join open (sheet 3 trace U9) |
| `CRY 2` | out (named wire) | (505, 1600, 550, 1620) | certain | A6.15 (car 2 band); label also at (2300,1448,2360,1468) (trace, 19 November 2026); sheet 4 join open (U9) |
| `CRY 3` | out (named wire) | (505, 1970, 550, 1990) | uncertain | A7.15 (car 3 band); label also at (2290,1858,2335,1878) (trace, 19 November 2026); sheet 4 join open (U9) |
| `CRSBR` | annotation | (520, 2070, 580, 2090) | clear | not a wire end: annotation of the CRSBR wire turning right at y~2082 (trace, 19 November 2026) |
| `CRSBL` | annotation | (520, 2125, 585, 2145) | clear | not a wire end: annotation of the CRSBL wire turning right at y~2137 (trace, 19 November 2026) |
| `10` | in (chevron) | (370, 2270, 470, 2300) | clear | 10, no bar; to A8.4, releases the A8b/A4b latch when low (trace, 19 November 2026) |
| `RCR 59` | in (chevron) | (2560, 2245, 2700, 2275) | uncertain | 'RCR S9' / 'RCR 59' |
| `RCR B12` | in (chevron) | (2540, 2290, 2660, 2315) | uncertain | 'RCR 812' / 'RCR B12' |
| `RCR 3` | in (chevron) | (2530, 2330, 2640, 2355) | uncertain | 'RCR 3' / 'RCR S' |

## Edge connector, pots, switches, crystal, power, other

- Two 1K pull-up resistors and two 0.1 uF capacitors at the A8/A4 latch, box (560,1160,700,1350)
- 220 ohm resistor and 10 uF capacitor (printed '10MF') RC network after A4 pin 6, box (830,1260,960,1360)
- No edge connector pins, pots, switches or crystal
- Right edge of the drawing (outputs of D3/D5, x > 3290) is cut off by the scan

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 32 | Same as TP26. |  | CRSBL input line (top left), approx |
| 33 | Same as TP 26 except at top boundary. |  | CRSBR input line, approx |
| 34 | Goes HI when score units counter reaches 8: stays HI until tens counter is incremented. |  | Z input line |
| 35 | LO pulsing HI when one of the R Cars encounters the course. |  | 220 ohm / 10 uF node after A4 pin 6, approx |
| 36 | HI, LO and pulsing. |  | D input line |
| 37 | HI, LO and pulsing. |  | D2 input line |
| 38 | HI, LO and pulsing. |  | D3 input line (C8 data) |
| 39 | Second bit of time counter changes state at half the time decrement rate. |  | W input line |
| 40 | First bit of time counter changes state each time time is decremented. |  | V input line |
| 41 | HI, LO and pulsing going to LO for random intervals. |  | B8 pin 5 input / C8 pin 7 line |
| 42 | Pulses LO when a car encounters the upper course boundary. |  | line below A8/B8 (y~1520), approx |
| 43 | Pulses LO when a car encounters the upper course boundary. |  | line below C8 lower section, approx |
| 44 | Drops LO when a car encounters the lower course boundary and returns HI when the upper boundary is encountered. |  | B9 output (pin 5/6), approx |
| 45 | Inverse of TP41 when TP44 is HI. |  | B8 pin 6 output line |
| 46 | Similar to TP41. |  | line near B8 pin 9 / C8 pin 9, approx |
| 47 | Same as TP42 except a different car will trigger response. |  | line above lower B9 (7474), approx |
| 48 | Same as TP43 except a different car will trigger response. |  | B8 pin 11 output line |
| 49 | Same as TP44 except a different car will trigger response. |  | lower B9 7474 output line, approx |
| 50 | When TP34 goes HI, the car changes direction. Inverse of TP46 when TP44 is HI. |  | vertical line x~1610 left of B6, approx |
| 51 | Similar to TP42 except a different car triggers response. |  | A9 pin 3 line, approx |
| 52 | Similar to TP43 except a different car triggers response. |  | A9 pin 3 line toward A9 pin 12, approx |
| 53 | Similar to TP44 except a different car triggers response. |  | A9 pin 11 output |
| 54 | HI and pulsing. | Dark horizontal line moving with one of the cars. | C5 pin 8 |
| 55 | Same as TP54. |  | C6 pin 8 |
| 56 | Same as TP54. |  | C7 pin 8 |
| 57 | HI and pulsing. | Dark window over o[ne ...] (cut off at right edge of scan) | D7 pin 1 input |
| 58 | Same as TP57. |  | A8 pin 9 input |
| 59 | Same as TP57. |  | D7 pin 4 input |
| 60 | HI and pulsing. | Dark windows over a[...] (cut off) | D3 output (off scan edge) |
| 61 | LO and pulsing. | Four light horizonta[l ...] window. (cut off) | D5 pin 12 output |
| 62 | LO and pulsing. | Two light bars in each [...] (cut off) | D5 pin 6 output |
| 63 | LO and pulsing. | One light bar in each [...] (cut off) | D5 pin 8 output |

## PROMs / ROMs

none

## Diode matrices

none

## Unresolved

- Right scan edge cuts D3/D5 outputs and any output labels there (x > 3290); TP57, TP60-TP63 video notes also cut.
- A4 7410 designator (705,1230,795,1300): glyphs read A1/A4/A9; layout supports A4.
- Lower 7474 printed like 'A9' (1370,1745,1450,1890); layout says B9 = 7474.
- Input labels CRSBL/CRSBR/Z/D/D2/D3/V and CRSER/CRSRL, RCR 59/B12/3: individual characters doubtful (see table).
- Vertical labels at (1530,880,1610,960): look like /H SYNC and /V BLNK but not certain.
- D5 pin printed like '9' at (3205,1705,3290,1795) where 7410 section 3,4,5->6 expects 3.
- Test point attachments approximate.
