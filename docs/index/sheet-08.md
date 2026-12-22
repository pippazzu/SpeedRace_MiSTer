# Wheels schematic sheet 08 — index

Source image: `schematics/wheels/wheels-sch-p08.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 6 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): Controlled car ('C car') picture generation: steering-controlled position timer (M2 555), H/V-count decoding, C-car image read from a diode matrix through a 74150 multiplexer, output gating (probe notes: bars over wheels of C car, adjustable band set by steering pot, darkens image of C car).

**Scan note:** Right edge of the scan cut at x~3290: probe notes 133-135 truncated; about six horizontal wires leave the right edge unlabelled at y 1620-1950.

## Titles of functional blocks (as printed)

- CONTROLLED CAR. "C CAR" GENERATION
- note 'WHEEL MODULATION' (input C)
- note 'x = RESISTOR IN BLOCK RB5, y = RESISTOR IN BLOCK RB4'
- note '(2) BLOCK RESISTORS 8-UNITS @ 13K OHM 5% EA.'
- note 'ALL DIODES IN914'

## ICs (22 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| M2 | 555 | (755, 1155, 865, 1305) | certain | timer, printed '355' (5 drawn like 3); pins 8, 7, 6, 2, 4, 3 (out), 1, 5; 100 ohm, 270 ohm, 0.33 uF, 100 uF, 0.1 uF around it; layout M2 = 555; TP131 on pin 3 |
| L2 | 7420 | (780, 1600, 865, 1715) | certain | 1 NAND4, pins 1,2,4,5 -> 6 (TP128) |
| L2 | 7420 | (780, 1775, 865, 1895) | certain | 1 NAND4, pins 13,12,10,9 -> 8 (TP129) |
| M1 | 7404 | (895, 915, 1005, 1005) | certain | 1 inverter pins 1 -> 2, printed '04', glyph 'M1' looks like 'H1'; layout M1 = 7404 |
| M1 | 7404 | (1735, 1075, 1785, 1135) | certain | 1 inverter pins 3 -> 4 |
| M1 | 7404 | (1735, 1210, 1785, 1270) | certain | 1 inverter pins 9 -> 8 |
| J1 | 7400 | (1065, 950, 1145, 1005) | certain | 1 NAND, pins 13,12 -> 11 |
| J1 | 7400 | (1345, 1825, 1425, 1885) | certain | 1 NAND, pins 2,1 -> 3 (TP130) |
| L1 | 7493 | (1090, 1185, 1215, 1270) | certain | 4-bit counter, pins 14, 1, 2, 3, 12, 9, 8, 11; layout L1 = 7493 |
| H1 | 74107 | (1315, 1180, 1400, 1305) | uncertain | 1 JK section printed '(107)', pins 1 J, 12 CK, 4 K, 2 /Q, CLR 13; glyph 'N1'/'H1' - H1 per layout (H1 = 74107, layout glanced) |
| K1 | 7486 | (1565, 1065, 1645, 1125) | certain | 1 XOR pins 4,5 -> 6 |
| K1 | 7486 | (1565, 1210, 1645, 1270) | certain | 1 XOR pins 10,9 -> 8 |
| J2 | 74107 | (980, 1775, 1050, 1905) | certain | 1 JK section, pins 8 J, 9 CK, 11 K, 10 CLR, 5 Q |
| J2 | 74107 | (1165, 1780, 1235, 1905) | certain | 1 JK section, pins 1 J, 12 CK, 4 K, 13 CLR, 2 /Q |
| K3 | 7410 | (1920, 1055, 1990, 1145) | certain | 1 NAND3, pins 2,13,1 -> 12 (TP132) |
| L3 | 7400 | (1915, 1210, 1990, 1265) | certain | 1 NAND, pins 1,2 -> 3 (TP133) |
| L3 | 7400 | (1915, 1365, 1990, 1425) | certain | 1 NAND, pins 5,4 -> 6 (TP134) |
| L3 | 7400 | (1645, 1370, 1715, 1430) | certain | 1 NAND, output pin 11 |
| M3 | 74150 | (2105, 1265, 3050, 1380) | certain | 16-to-1 multiplexer; data inputs pins 8,7,6,5,4,3,2,1,23,22,21,20,19,18,17,16 each pulled up by a 13K block resistor and fed by the diode matrix; ST pin 9 grounded; select A 15, B 14, C 13, D 11 from the right-hand wires; OUT pin 10 |
| H2 | 7400 | (2230, 1575, 2305, 1635) | uncertain | 1 NAND, pins 4,5 -> 6 (inputs tied); glyph 'N2' - H2 per layout (H2 = 7400, layout glanced); 0.001 uF cap on its input/output line |
| H4 | 7420 | (2425, 1575, 2495, 1635) | uncertain | 1 NAND4, pins 5,2,4,1 -> 6; glyph 'N4' - H4 per layout (H4 = 7420) |
| K6 | 7425 | (2595, 1660, 2670, 1735) | uncertain | 1 NOR4-with-strobe section, pins 9,12,13,10 + strobe 11 (to +5) -> 8; part read '7425'; designator illegible; layout has 7425 at J4 and K6 (layout glanced); **K6** by pin usage (sheet 8 trace U5) (corrected by the sheet 8 trace and review, 19 November 2026) |

## Off-sheet / named signals (18)

Direction convention as drawn on these sheets: open chevron at the outer end of a label = in; filled arrowhead pointing away = out; a plain tick end = named wire (bus), no arrow.

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `CAMTN` | in | (275, 635, 375, 670) | certain | open chevron ('C car in motion' per sheet 2 note); arrives also on sheet 9 |
| `/VRST` | in (named wire) | (375, 690, 395, 745) | uncertain | vertical label with overline; reads 'VRST' (alternative 'RAST'); sheet 10 has the same label |
| `4(V)` | in (named wire) | (405, 690, 420, 745) | certain |  |
| `8(V)` | in (named wire) | (435, 690, 450, 745) | certain |  |
| `128(V)` | in (named wire) | (462, 690, 478, 745) | uncertain | digits blurred |
| `2(V)` | in (named wire) | (492, 690, 508, 745) | certain |  |
| `16(V)` | in (named wire) | (520, 690, 535, 745) | certain |  |
| `32(V)` | in (named wire) | (548, 690, 563, 745) | certain |  |
| `1(V)` | in (named wire) | (576, 690, 592, 745) | certain |  |
| `C` | in | (255, 2190, 355, 2220) | certain | open chevron; note 'WHEEL MODULATION' |
| `STEER` | in (edge pin 23) | (590, 2180, 705, 2220) | certain | drawn with arrowhead toward circled 23 (edge connector pin 23; sheet 11: 25K STEERING pot) |
| `D` | unknown | (3210, 600, 3290, 625) | uncertain | open chevron pointing right, line continues off the cut right edge; could be a single letter or a cut label |
| `ACTIVE` | unknown | (3180, 625, 3290, 650) | uncertain | open chevron pointing right, line continues off the cut right edge; sheet 9 outputs ACTIVE, so likely in |
| `16(H)` | in (named wire) | (3150, 715, 3165, 790) | uncertain | vertical label; letter in parentheses looks like H; feeds 74150 select side |
| `8(H)` | in (named wire) | (3175, 715, 3190, 790) | uncertain | digit 8 vs 1 |
| `4(H)` | in (named wire) | (3205, 715, 3220, 790) | uncertain |  |
| `2(H)` | in (named wire) | (3230, 715, 3245, 790) | uncertain |  |
| `(unlabelled, ~6 wires)` | unknown | (3150, 1600, 3300, 1960) | uncertain | horizontal wires from M3/H4/7425 area run to the cut right edge with no visible label |

## Edge connector pins, pots, switches, crystal, lamp drivers, power

- Block resistors RB5 (x) and RB4 (y), 8 units each, 13K 5% (2105,880,3110,1000)
- Edge connector pin 23 (STEER) at (690,2180,720,2215)
- Timer M2 555 with 100 ohm / 270 ohm / 0.33 uF / 100 uF / 0.1 uF (steering pot sets its timing via STEER, not traced)
- 0.001 uF capacitor at (2160,1720,2220,1790)

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 128 | HI and pulsing. | Two sets of four narrow black horizontal bars at the bottom of the CRT. | L2 pin 6 |
| 129 | HI and pulsing. | Four equally spaced narrow dark horizontal bars. | L2 pin 8 |
| 130 | HI and pulsing. | Single dark narrow horizontal bar just above upper course boundary. | J1 pin 3 |
| 131 |  | Light adjustable horizontal band extending from TP130 to TP128. Position of band corresponds to setting of steering pot. | M2 pin 3 output line |
| 132 | HI and pulsing. | Two dark narrow bars over wheels of C Car which become serrated during game. | K3 pin 12 |
| 133 | HI and pulsing. | Two dark narrow b[ars ...] C Car. (cut at scan edge) | L3 pin 3 |
| 134 | HI and pulsing. | Single dark narrow [...] C Car. (cut) | L3 pin 6 |
| 135 | Darkens image of C [Car ...] (cut) |  | H4 pin 6 -> H2 pins 4,5 wire |

## PROMs / ROMs

none

## Diode matrices

- C-car image diode matrix, (2105,880,3060,1270): 3 row wires (from K3 pin 12 / TP132, L3 pin 3 / TP133, L3 pin 6 / TP134, by position, not traced) x 16 column wires into M3 74150 data inputs; 16 pull-up resistors (13K, two 8-unit blocks RB5 'x' and RB4 'y') to +5; diodes 1N914 ('ALL DIODES IN914'). Diode count about 23 (row 1: 6, row 2: 5, row 3: 12) - count uncertain, read at 1.3x. Selector: M3 74150 (select A-D from the right-hand H-count wires).

## Unresolved

The pin-level trace is `docs/trace/SHEET_08_TRACE.md`; its Unresolved list supersedes this one.


- Scan cut at right edge: probe notes 133-135 truncated; labels D and ACTIVE and ~6 horizontal wires leave the cut edge (3150-3300, 600-1960).
- H1, H2, H4 printed with an N-like H glyph; resolved by layout glance (no N row exists).
- 7425 gate designator at (2595,1660,2670,1735): J4 or K6. Settled K6 by pin usage (corrected by the sheet 8 trace and review, 19 November 2026).
- /VRST spelling (375,690,395,745).
- (H) vs (V) letter in the right-edge labels 16/8/4/2 (3150,715,3245,790).
- Exact diode positions/count in the matrix (needs a trace at 2-3x zoom).
