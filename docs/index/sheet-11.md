# Wheels schematic sheet 11 — index

Source image: `schematics/wheels/wheels-sch-p11.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 6 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): Extended play and added cars: score MSD (SA-SD) decoded by A12 7445, compared with DIP switch B12 setting to give SET XTRA PLAY; flip-flops D12/C12 and E12 NOR gates add R cars at score thresholds (L@200, L@300 notes). Also the edge-connector / harness diagram with power supply and cabinet controls.

**Scan note:** Not cut; right half of the page is the connector diagram.

## Titles of functional blocks (as printed)

- EXTENDED PLAY & ADDED CARS
- note 'SET XTRA PLAY'
- note 'ADD CARS'
- note 'POWER SUPPLY PC 591-905'

## ICs (7 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| A12 | 7445 | (840, 775, 935, 975) | certain | BCD-to-decimal decoder; inputs D 12?, C 13, B 14, A 15 from SA-SD (labelled H@800, H@400, H@200, H@100); outputs pins 2,3,4,5,6,7,9 to DIP switch B12; layout A12 = 7445 |
| B12 | DIP SW (8 pos) | (1065, 725, 1175, 995) | certain | 'DIP SW', 8 positions, common pulled up by 5.6K to +5, output to /ST XPLY; layout B12 = SW1 |
| D12 | 74107 | (1085, 1050, 1160, 1180) | certain | 1 JK section '(107)', pins 1 J, 12 CK, 4 K, 13 CLR, 2 /Q |
| D12 | 74107 | (1085, 1250, 1160, 1375) | certain | 1 JK section, pins 8 J, 9 CK, 11 K, 10 CLR, 5 Q |
| C12 | 74107 | (1085, 1445, 1160, 1570) | certain | 1 JK section, pins 1,12,4,13 -> 2 (L@200); other half on sheet 7 |
| E12 | 7402 | (1225, 1130, 1310, 1190) | certain | 1 NOR pins 2,3 -> 1; printed 7402 (layout 7402; ops table says 74192 - this sheet supports 7402) |
| E12 | 7402 | (1360, 1140, 1445, 1200) | certain | 1 NOR pins 6,5 -> 4 |

## Off-sheet / named signals (12)

Direction convention as drawn on these sheets: open chevron at the outer end of a label = in; filled arrowhead pointing away = out; a plain tick end = named wire (bus), no arrow.

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `SA` | in | (560, 405, 640, 430) | certain | open chevron; SCORE MSD bit from sheet 7 |
| `SA (SB?)` | in | (680, 405, 745, 430) | uncertain | printed like 'SA' with chevron at right; by order it should be SB (drafter's B like A) |
| `SC` | in | (715, 435, 785, 465) | certain | open chevron |
| `SD` | in | (745, 465, 810, 490) | certain | open chevron |
| `H@800 / H@400 / H@200 / H@100` | named wires | (745, 785, 845, 895) | uncertain | labels on A12 inputs D/C/B/A; the H@800 label is partly under an ink blot |
| `/ST XPLY` | out | (1300, 420, 1415, 445) | certain | overlined, filled arrowhead; note 'SET XTRA PLAY' |
| `/START` | in | (1505, 420, 1595, 450) | certain | overlined, open chevron |
| `ODD` | in | (1095, 2030, 1185, 2055) | uncertain | open chevron; spelling 'ODD' vs 'QDD' |
| `/ADCAR1` | out | (1215, 1995, 1305, 2025) | uncertain | overlined, filled arrowhead; last character 1 vs I; note 'ADD CARS' |
| `/ADCAR2` | out | (1365, 2025, 1470, 2055) | uncertain | overlined, filled arrowhead; last character 2 vs 1/B |
| `L@200` | named wire | (1245, 1520, 1325, 1545) | certain | label on C12 pin 2 wire |
| `L@300` | named wire | (1425, 1490, 1475, 1525) | uncertain | 300 vs 500 |

## Edge connector pins, pots, switches, crystal, lamp drivers, power

- Edge connector pin list (circled numbers, label as printed), column at x 2360-2560: 10 '+PULSATING DC V' (785), 22 '+16V REG.' (820), 7 '-12V DC FILTERED' (860), 1 'GRND' (900), 21 'GRND.' (948), 2 'G.O. RELEASE' (985), 24 '+5V REG.' (1030), 6 '+12V' (1072), 11 'RPM' (1115), 23 'STEER' (1198), 17 '-.7V' (1240), 18 'ACCEL.' (1280), 16 'LO SHFT' (1325), 15 'HI SHFT' (1380), 19 'TILT' (1435), 4 'START' (1490), 5 'COIN' (1550), 12 'AUDIO OUT' (1605), 8 'G.O.' (1650), 9 'CRDT' (1705), 14 'WARN' (1765), 13 'XPLY' (1815), 3 (no label; coin meter return) (1875), 20 'VIDEO OUT' 'TO MONITOR' (1910). Numbers in brackets are approximate y centres; boxes (2360,y-20,2560,y+20). Overlines on TILT/START/COIN not certain.
- Power supply block 'POWER SUPPLY PC 591-905' (2720,725,2950,915), terminals +PUL D.C., +16V, -12V, GND, +5 REG?, +12V, '+5V DECOUPLED' (number 591-905 partly uncertain).
- Tachometer: 1 mA meter on RPM pin 11 (2550,1090,2620,1150).
- Pots: 25K POT STEERING (pin 23), 5K POT ACCELERATOR (pins 17/18).
- Switches: SHIFTER SW (pins 16/15), TILT SW (19), START SW (4), COIN SW (5).
- Speaker on AUDIO OUT pin 12 (2620,1570,2690,1640), rating printed like '8 ohm 5W?' (uncertain).
- Lamps: G.O. LITE (8), CRDT LITE (9), WARN LITE (14), XPLY LITE (13).
- Coin meter '18V? COIN METER' with 1N4004 across it, pin 3 (2580,1850,2800,1950).
- DIP switch B12 (extended play score setting).

## Test points

none

## PROMs / ROMs

none

## Diode matrices

none

## Unresolved

- Second top label 'SA' vs 'SB' (680,405,745,430).
- A12 input D pin number and H@800 label under ink blot (745,785,845,825).
- /ADCAR1 / /ADCAR2 last characters, ODD spelling, L@300 vs L@500.
- Power supply number 591-905 and speaker / coin meter ratings.
- Overlines on connector labels TILT, START, COIN (sheet 9 draws /START, /COIN).
