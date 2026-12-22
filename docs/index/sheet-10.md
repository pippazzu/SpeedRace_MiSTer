# Wheels schematic sheet 10 — index

Source image: `schematics/wheels/wheels-sch-p10.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 6 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): Controlled car speed generation and control (analog): shifter and accelerator inputs switched by CD4016 analog switches into LM3900 integrator/comparators, A2 555 (max speeds of C car, 50K C CAR SPEED ADJ pot), D2 555, red-line adjust and analog RPM voltage to the tachometer, crash enable and bad-shift outputs.

**Scan note:** Not cut: the right-hand dashed border is visible.

## Titles of functional blocks (as printed)

- CONTROLLED CAR SPEED GEN. & CONTROL
- note 'MAX SPEEDS OF C CAR'
- note 'C CAR SPEED ADJ' (50K POT)
- note 'RED LINE ADJ' (5K POT)
- note 'BAD SHIFT'
- note 'CRASH ENABLE'
- note 'ANALOG RPM VOLTAGE'
- note 'POWER TYPICAL TO ALL LM3900's'

## ICs (16 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| C2 | 4016 | (920, 1225, 995, 1325) | uncertain | 1 analog switch section, pins 4,3, control 5; printed 'CD4016'; designator C vs E/F glyph doubtful; layout C2 = 4016 |
| E2 | 4016 | (920, 1430, 995, 1530) | uncertain | 1 section pins 8,9, control 6; glyph 'F2'/'E2'; E2 completes the four E2 sections (1/2/13, 11/10/12, 4/3/5, 8/9/6) |
| E2 | 4016 | (1170, 1430, 1250, 1530) | uncertain | 1 section pins 1,2, control 13; glyph 'E2'/'F2' |
| E2 | 4016 | (1355, 1430, 1435, 1530) | uncertain | 1 section pins 11,10, control 12 |
| E2 | 4016 | (1535, 1430, 1615, 1530) | uncertain | 1 section pins 4,3, control 5 |
| F2 | 4016 | (2780, 805, 2855, 905) | uncertain | 1 section pins 1,2, control 13 (TP147 / CRSH EN wire); glyph 'F2'/'E2' |
| C1 | LM3900 | (1530, 910, 1615, 1000) | uncertain | 1 Norton amp section, pins 6,1 -> 5; glyph 'C1'/'E1'; layout C1 = 3900 |
| F1 | LM3900 | (1910, 955, 1995, 1045) | uncertain | 1 section, pins 3,2 -> 4 (to DSPED2 / TP145); glyph 'F1' |
| F1 | LM3900 | (2595, 955, 2685, 1045) | uncertain | 1 section, pins ?,13 -> 9 |
| E1 | LM3900 | (2080, 1220, 2170, 1305) | uncertain | 1 section, pins 6,1 -> 5 |
| E1 | LM3900 | (2290, 1220, 2375, 1305) | uncertain | 1 section, pins 11,12 -> 10 |
| E1 | LM3900 | (2560, 1220, 2645, 1305) | uncertain | 1 section, pins 3,2 -> 4 (to D2) |
| E1 | LM3900 | (1845, 1335, 1925, 1415) | uncertain | 1 section, pins 8?,13 -> 9; glyph 'E1'/'E2' |
| A2 | 555 | (2180, 930, 2285, 1055) | certain | pins 8,4,7,6,2,3,1,5; 270 ohm, 0.1 uF mylar, 50K pot; TP146 on pin 3 line; layout A2 = 555 |
| D2 | 555 | (2830, 1195, 2940, 1320) | certain | pins 8,4,7,6,2,3,1; 470K, 100K, 4.7 uF; layout D2 = 555 |
| LM3900 (power) | LM3900 | (1945, 1850, 2070, 1915) | certain | power symbol only: pin 14 to +5, pin 7 to ground via 1N4004 / 470 ohm 1/2 W; 'POWER TYPICAL TO ALL LM3900's' |

## Off-sheet / named signals (16)

Direction convention as drawn on these sheets: open chevron at the outer end of a label = in; filled arrowhead pointing away = out; a plain tick end = named wire (bus), no arrow.

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `LO SHFT` | out | (420, 600, 505, 630) | certain | filled arrowhead left |
| `LO SHFT` | in (edge pin 16) | (545, 600, 640, 630) | certain | arrow to circled 16 |
| `HI SHFT` | out | (660, 630, 745, 660) | certain | filled arrowhead left |
| `HI SHFT` | in (edge pin 15) | (760, 630, 855, 660) | certain | arrow to circled 15 |
| `ACCELERATOR` | in (edge pin 18) | (775, 2120, 925, 2160) | certain | arrow to circled 18 |
| `DSPED2` | out | (1940, 575, 2030, 600) | uncertain | filled arrowhead; printed like 'DGPER2'/'DSPED 2'; TP145 (dark bar width = C car velocity) |
| `DSPED1` | out | (2220, 545, 2310, 570) | uncertain | filled arrowhead; last digit 1 vs 2 doubtful; TP146 line (A2 pin 3) |
| `/VRST` | in (named wire) | (2330, 610, 2360, 675) | uncertain | vertical overlined label, reads 'VRST' |
| `+12` | power | (2065, 690, 2115, 720) | certain | boxed '+12' supply to the 50K pot |
| `CASTOP` | in | (2960, 485, 3045, 505) | uncertain | arrowhead too small to read; no driver on this sheet, so an input (sheet 10 trace U4, 15 November 2026); sheet 9 CASTOP in |
| `BD SHFT` | out | (2910, 565, 3015, 590) | certain | filled arrowhead; note 'BAD SHIFT' |
| `CRSH EN` | out | (2870, 595, 2975, 620) | certain | filled arrowhead; note 'CRASH ENABLE'; TP147 |
| `RPM` | out | (3090, 600, 3175, 620) | certain | filled arrowhead; note 'ANALOG RPM VOLTAGE' |
| `-.7V` | in/power (edge pin 17) | (1730, 2120, 1840, 2155) | certain | arrow to circled 17 (sheet 11: 5K ACCELERATOR pot) |
| `+12V or -12V` | power (edge pin 7) | (1955, 2120, 2055, 2155) | uncertain | sign doubtful; sheet 11 pin 7 = '-12V DC FILTERED' |
| `RPM` | out (edge pin 11) | (2560, 2105, 2705, 2150) | certain | arrow to circled 11 (tachometer) |

## Edge connector pins, pots, switches, crystal, lamp drivers, power

- Edge pins: 16 LO SHFT, 15 HI SHFT, 18 ACCELERATOR, 17 -.7V, 7 +/-12V, 11 RPM
- Pots: 50K POT 'C CAR SPEED ADJ' (2065,720,2135,830); 5K POT 'RED LINE ADJ' (2470,1860,2650,1960)
- Diodes: IN914 (two, at (900,930) and (2390,980)), 1N4004 at (2130,1880)
- 470 ohm 1/2 W resistor to pin 7 supply (1950,1930,2010,2010)

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 145 |  | Dark horizontal bar at top of CRT where the width changes with C Car velocity. | DSPED2 line from F1 pin 4 |
| 146 |  | Light horizontal bar at top of CRT where the width changes with the setting of the C Car speed adjustment pot. | DSPED1 line from A2 pin 3 |
| 147 | LO going HI when the C Car reaches a predetermined speed. |  | CRSH EN output line |

## PROMs / ROMs

none

## Diode matrices

none

## Unresolved

- C/E/F first letter of the 4016 and LM3900 designators (drafter's C, E and F look alike); readings above are best guesses, layout has 4016 at C2/E2/F2 and 3900 at C1/E1/F1 (layout glanced).
- DSPED1 vs DSPED2 and exact spelling (1940-2310, 545-600).
- Sign of the pin-7 supply label (1955,2120,2055,2155).
- LM3900 section pin numbers partly illegible (some '?').
