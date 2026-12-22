# Wheels schematic sheet 05 — index

Source image: `schematics/wheels/wheels-sch-p05.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 5 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): R CAR PROGRAM: a program counter (M12 7493, clocked via M11 555 one-shot from K5 when a dark bar crosses H RST) drives L11 74154; a 5-row x 16-column diode matrix decodes the counter state into lane/program lines; score thresholds (200, 300) via H12; five latch groups (7410 + cross-coupled 7400 + 7404) gate the R car column strobes to RCR outputs. Probe notes give the counter values decoded per row.

## Titles of functional blocks (as printed)

- R CAR PROGRAM
- note 'BLOCK RESISTOR 8 - 15K 5%'
- note 'ALL DIODES - IN914'
- 74154 label 'OUTPUTS'
- note 'PULSATING = 0 - 299, H = 300+' (by H12 pin 11)
- note 'PULSATING 0 - 199, H = 200+' (by H12 pin 3)
- note 'PROGRAM COUNTER ODD' (by ODD output)

## ICs (41 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| K5 | 7420 | (885, 865, 970, 985) | certain | 4-input NAND pins 4,5,1,2->6 (TP75); other section on sheet 2 |
| M11 | 555 | (1090, 890, 1190, 1015) | certain | timer, pins 2,7,6,4,8,3,5,1; 100K, 1 uF, 0.1 uF, 1N914 (TP76 on pin 3, 'pulses HI approx 0.1 sec') |
| M12 | 7493 | (1260, 905, 1390, 975) | certain | program counter; printed 'M12 7493' (M vs N glyph); layout M12 = 7493; confirmed (trace, 19 November 2026) |
| L11 | 74154 | (1640, 1160, 2565, 1260) | certain | 4-to-16 decoder, outputs 0-15 (pins 1-11,13-17) drive the diode-matrix columns; inputs D,C,B,A pins 20,21,22,23; G1/G2 pins 18,19 to ground |
| K11 | 7404 | (2630, 945, 2690, 1000) | certain | inverter 3->4 |
| K11 | 7404 | (2630, 1060, 2690, 1110) | certain | inverter 1->2 |
| H12 | 7400 | (2800, 890, 2890, 950) | certain | NAND 13,12->11; printed 'N12' (no row N); layout H12 = 7400; confirmed (trace, 19 November 2026) |
| H12 | 7400 | (2800, 1010, 2890, 1070) | certain | NAND 2,1->3; printed 'N12'; confirmed (trace, 19 November 2026) |
| J7 | 7404 | (1000, 1235, 1065, 1295) | certain | inverter 11->10 |
| F9 | 7410 | (980, 1612, 1065, 1705) | certain | group 1: NAND 3,4,5->6 |
| F9 | 7410 | (980, 1752, 1065, 1845) | certain | group 1: NAND 9,11,10->8 |
| J7 | 7404 | (995, 1885, 1060, 1940) | certain | group 1: inverter 1->2 |
| F8 | 7400 | (1145, 1642, 1235, 1700) | certain | group 1: NAND 9,10->8 (latch) |
| F8 | 7400 | (1145, 1782, 1235, 1845) | certain | group 1: NAND 13,12->11 (latch) |
| F8 | 7400 | (1145, 1898, 1235, 1950) | certain | group 1: NAND 1,2->3 |
| H9 | 7410 | (1372, 1612, 1462, 1705) | certain | group 2: NAND 2,1,13->12; printed 'N9'; layout H9 = 7410; confirmed (trace, 19 November 2026) |
| F9 | 7410 | (1372, 1748, 1462, 1835) | certain | group 2: NAND 2,1,13->12; two 0.1 uF caps to ground on H9/F9 outputs |
| J8 | 7400 | (1552, 1645, 1632, 1700) | certain | group 2: NAND 4,5->6 (latch) |
| F8 | 7400 | (1552, 1788, 1632, 1838) | certain | group 2: NAND 4,5->6 (latch) |
| J7 | 7404 | (1388, 1892, 1452, 1938) | certain | group 2: inverter 5->6 |
| J8 | 7400 | (1552, 1902, 1632, 1955) | certain | group 2: NAND 1,2->3 |
| K8 | 7400 | (1552, 2012, 1632, 2065) | certain | group 2: NAND 4,5->6 |
| K9 | 7410 | (1762, 1614, 1854, 1705) | certain | group 3: NAND 3,4,5->6 |
| K9 | 7410 | (1762, 1754, 1854, 1846) | certain | group 3: NAND 9,11,10->8 |
| J7 | 7404 | (1775, 1889, 1848, 1936) | certain | group 3: inverter 9->8 |
| K8 | 7400 | (1928, 1645, 2016, 1702) | certain | group 3: NAND 9,10->8 (latch) |
| K8 | 7400 | (1928, 1782, 2016, 1846) | certain | group 3: NAND 13,12->11 (latch) |
| K8 | 7400 | (1928, 1901, 2016, 1952) | certain | group 3: NAND 1,2->3 |
| H9 | 7410 | (2162, 1615, 2252, 1705) | certain | group 4: NAND 3,4,5->6; printed 'N9'; confirmed (trace, 19 November 2026) |
| H9 | 7410 | (2162, 1755, 2252, 1845) | certain | group 4: NAND 9,11,10->8; printed 'N9'; confirmed (trace, 19 November 2026) |
| J7 | 7404 | (2178, 1888, 2245, 1938) | certain | group 4: inverter 3->4 |
| H8 | 7400 | (2332, 1645, 2418, 1702) | certain | group 4: NAND 9,10->8 (latch); printed 'N8'; layout H8 = 7400; confirmed (trace, 19 November 2026) |
| H8 | 7400 | (2332, 1785, 2418, 1842) | certain | group 4: NAND 13,12->11 (latch); confirmed (trace, 19 November 2026) |
| H8 | 7400 | (2332, 1898, 2418, 1952) | certain | group 4: NAND 1,2->3; confirmed (trace, 19 November 2026) |
| H8 | 7400 | (2332, 2012, 2418, 2065) | certain | group 4: NAND 4,5->6; confirmed (trace, 19 November 2026) |
| J9 | 7410 | (2562, 1614, 2642, 1705) | certain | group 5: NAND 3,4,5->6 |
| J9 | 7410 | (2562, 1754, 2642, 1846) | certain | group 5: NAND 9,11,10->8 (third section on sheet 2) |
| J7 | 7404 | (2572, 1889, 2635, 1936) | certain | group 5: inverter 13->12 |
| J8 | 7400 | (2731, 1645, 2810, 1702) | certain | group 5: NAND 9,10->8 (latch) |
| J8 | 7400 | (2731, 1785, 2810, 1842) | certain | group 5: NAND 13,12->11 (latch) |
| H3 | 7402 | (2731, 1898, 2813, 1952) | certain | group 5: NOR 3,2->1; printed 'N3'; layout H3 = 7402; confirmed (trace, 19 November 2026) |

## Off-sheet / named signals (19)

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `/H SYNC` | in (vertical, top) | (748, 705, 770, 775) | uncertain | overlined; letters blurred |
| `H RST` | in (vertical, top) | (805, 705, 828, 775) | uncertain | TP75 note mentions H RST; bar not visible |
| `CRY 4` | in (chevron) | (650, 895, 700, 912) | certain | to K5 |
| `CRY 6` | in (chevron) | (675, 922, 727, 940) | uncertain | digit 6 vs 5 vs 8 (matches sheet 4 CRY outputs) |
| `CRY 5` | in (chevron) | (700, 950, 750, 968) | uncertain | digit 5 vs 8 |
| `L@300` | named wire | (2830, 975, 2900, 995) | uncertain | named wire on the ADCR2 input (H12.12), TP83 (score 300); digit 3 or 1 (U5) (trace, 19 November 2026) |
| `L@200` | named wire | (2830, 1080, 2900, 1100) | uncertain | named wire on the ADCR1 input (H12.1), TP82 (score 200) (trace, 19 November 2026) |
| `ODD` | out (arrow) | (745, 2250, 820, 2275) | certain | annotated 'PROGRAM COUNTER ODD' |
| `R5` | in (chevron) | (855, 2192, 905, 2212) | uncertain | sheet 4's H6 output R5, to J7.1 (group 1) (trace, 19 November 2026) |
| `R9` | in (chevron) | (1255, 2220, 1305, 2240) | uncertain | sheet 4's R9, to J7.5 (group 2) (trace, 19 November 2026) |
| `RCR 59` | out (arrow) | (1585, 2195, 1665, 2215) | uncertain | K8.6; label partly under an ink blot (U4); sheet 3's RCR 59 (trace, 19 November 2026) |
| `R12` | in (chevron) | (1660, 2252, 1710, 2270) | uncertain | sheet 4's R12, to J7.9 (group 3) (trace, 19 November 2026) |
| `R8` | in (chevron) | (2045, 2278, 2090, 2298) | uncertain | sheet 4's R8, to J7.3 (group 4) (trace, 19 November 2026) |
| `RCR 812` | out (arrow) | (2365, 2228, 2450, 2245) | uncertain | H8.6; drawn like ACR 812; sheet 3's RCR 812 (trace, 19 November 2026) |
| `R3` | in (chevron) | (2450, 2305, 2495, 2322) | uncertain | sheet 4's R3, to J7.13 and H3.2 (group 5) (trace, 19 November 2026) |
| `RCR 3` | out (arrow) | (2770, 2253, 2845, 2272) | uncertain | H3.1; sheet 3's RCR 3 (trace, 19 November 2026) |
| `20` | out (arrow) | (2875, 2283, 2905, 2300) | uncertain | J9.6, group 5's S; destination unknown (U6) (trace, 19 November 2026) |
| `ADCR 1` | in (chevron) | (3062, 2222, 3130, 2242) | uncertain | H12.1; sheet 11's /ADCAR1 (U5) (trace, 19 November 2026) |
| `ADCR 2` | in (chevron) | (3035, 2252, 3110, 2272) | uncertain | H12.12; last glyph 2, 23 or 2B (U5); sheet 11's /ADCAR2 (trace, 19 November 2026) |

## Edge connector, pots, switches, crystal, power, other

- M11 555 timing parts: 100K to +5, 1 uF timing capacitor, 0.1 uF on pin 5, 1N914 diode on trigger, box (1000,820,1200,1120)
- Two 0.1 uF capacitors to ground on H9 pin 12 and F9 pin 12 (group 2), box (1470,1720,1520,1860)
- No edge connector pins, pots, switches or crystal

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 75 | HI pulsing LO when dark bar in TP69 crosses H RST. |  | K5 pin 6 |
| 76 | Pulses HI for approximately 0.1 sec. when TP75 pulses LO. |  | M11 pin 3 |
| 77 | Changes state when TP76 has pulsed HI twice. |  | vertical line x~920 to ODD output (program counter), approx |
| 78 | Rises HI when the program counter reaches 6, 11 or 13. |  | diode-matrix row 5 line, approx |
| 79 | Drops LO when the program counter reaches 1, 2, 4, 5, 7, 9, 10, 12 or 14. |  | diode-matrix row 4 line / H12 pin 2, approx |
| 80 | Rises HI when the program counter reaches 1, 3, 5, 6, 11 or 13. |  | K11 pin 4 (row 3 inverted), approx |
| 81 | Drops LO when the program counter reaches 0, 2, 8 or 15. |  | not found as '81' on the drawing; a circle printed '61' at (2630,820,2730,880) points to diode-matrix row 2, whose diodes sit on outputs 0,2,8,15 - so '61' is probably TP81 (drafting slip), unresolved |
| 82 | Drops LO when the score counter reaches a count of 200. |  | right-side vertical line x~3060 (ADCR input?), approx |
| 83 | Drops LO when the score counter reaches a count of 300. |  | right-side vertical line x~3040, approx |
| 84 | HI and pulsing. | Horizontally moving dark vertical column containing a car image when program counter reaches 6, 11 or 13. | R5 input line |
| 85 | HI and pulsing. | Horizontally moving dark vertical column containing a car image when program counter reaches 1, 2, 4, 5, 7, 9, 10, 12 or 14. Remains inside when score reaches 200. | R9 input line |
| 86 | LO and pulsing. | Combination of TP84 and TP85 with light horizontally moving vertical columns over cars. | RCR (59) output |
| 87 | HI and pulsing. | Horizontally moving dark vertical column containing a car image when program counter reaches 1, 3, 5, 6, 11 or 13. | R12 input line |
| 88 | HI and pulsing. | Horizontally moving dark vertical column containing a car image wh[en ... counter] reaches 0, 2, 8 or 15. Remain[s ... score] reaches 300. (partly cut off) | R8 input line |
| 89 | LO and pulsing. | Combination of T[P87 and TP88 with] light horizontally moving vertical c[olumns ...] (cut off) | RCR 812 output |
| 90 | HI and pulsing. | Dark horizontally [moving vertical col]umns containing a car image whe[n program coun]ter reaches 0, 1, 3, 4, 5, 6, 7, 8, 10 [...] (cut off) | R3 input line |
| 91 | LO and pulsing. | Same as TP90 excep[t ...] (cut off) | RCR 3 output |

## PROMs / ROMs

none

## Diode matrices

- 5 rows x 16 columns, 1N914 ('ALL DIODES - IN914'), box (1560,830,2720,1260). Columns = L11 74154 outputs 0-15 (selector L11, address from M12 7493 program counter). Rows pulled up through an 8-unit 15K 5% block resistor (box (1440,840,1580,1300), 5 of 8 used as drawn). Row lines at y ~859, 914, 971, 1026, 1083.
- Diodes as drawn (visual, crops (1580,830,2140,1250) and (2100,830,2720,1250)): row 1: outputs 2, 9, 11 (no TP note); row 2: 0, 2, 8, 15 (= TP81 note); row 3: 1, 3, 5, 6, 11, 13 (= TP80 note); row 4: 1, 2, 4, 5, 7, 9, 10, 12, 14 (= TP79 note); row 5: 6, 11, 13 (= TP78 note). Rows 2-5 agree exactly with the printed probe notes; row 1 has no independent check.

## Unresolved

- Circled '61' at (2630,820,2730,880) on this sheet, while sheet 3 also has TP61; behaviour matches TP81 - drafting slip suspected.
- Diode-matrix row 1 (outputs 2, 9, 11) has no probe note to confirm; diode placements are a visual count.
- RCR output near TP86 (1585,2195,1665,2215) partly hidden by an ink blot.
- R5/R9/R12/R8/R3 inputs: R vs A, 5 vs 6, 3 vs 1 (cross-check with sheet 4 H6 outputs).
- ADCR 1 / ADCR 23 inputs and output '20' (2875,2283,2905,2300) unclear.
- Printed N8/N9/N12/N3 read as H8/H9/H12/H3 (layout glance).
- TP88-TP91 video notes cut off at right scan edge.
