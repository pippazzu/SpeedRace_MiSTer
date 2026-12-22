# Wheels schematic sheet 06 — index

Source image: `schematics/wheels/wheels-sch-p06.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 5 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): SCORE COUNT (analog: LM3900 integrator/comparator with CD4016 switches producing gated score pulses at a rate that varies with C car speed) and AUDIO GEN (crash and motor sound: 555 timers B2/D1, LM3900 VCO-like stages, CD4016 switches, 2N3394 transistor noise/filter chain, 741 and LM380 audio amplifier to AUDIO OUT with a 5K volume pot). Probe notes: pulses during crash, pulse rate varies with C car speed.

## Titles of functional blocks (as printed)

- SCORE COUNT
- AUDIO GEN.
- note 'GATED SCORE PULSES' (by BTSCR output)
- note 'MINIMUM OF 3 SQ. IN. HEAT SINK AREA' (by A1)
- note '5K POT AUDIO VOL.'

## ICs (18 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| F1 | LM3900 | (1125, 995, 1215, 1080) | certain | Norton op-amp section, pins 6(-),1(+)->5; 0.47 uF Mylar feedback; layout F1 = 3900 |
| F1 | LM3900 | (1390, 1005, 1480, 1095) | certain | section pins 11,12->10 (TP95 on output) |
| F2 | CD4016 | (825, 1135, 895, 1230) | certain | analog switch, I pin 4, O pin 3, C pin 5; layout F2 = 4016 |
| F2 | CD4016 | (995, 1135, 1065, 1230) | certain | switch I pin 1, O pin 2, C pin 13 |
| C2 | CD4016 | (1875, 980, 1950, 1075) | certain | switch I pin 11, O pin 10, C pin 12; layout C2 = 4016 |
| C1 | LM3900 | (1700, 1130, 1820, 1220) | uncertain | section pins 11,12->10; designator C1 vs E1 (both 3900 on layout) |
| C1 | LM3900 | (2135, 980, 2240, 1080) | uncertain | section pins 8,13->9; designator glyph unclear (C1/E1) |
| C2 | CD4016 | (2255, 1140, 2325, 1240) | certain | switch I pin 8, O pin 9, C pin 6 |
| C1 | LM3900 | (2460, 985, 2545, 1080) | uncertain | section pins 3,2->4; C1 vs E1 |
| B1 | 741 | (2775, 965, 2855, 1060) | uncertain | op-amp pins 2,3->6, supplies +12 / -12 (pins 7, 4); printed '741 B1' blurred; layout B1 = 741 |
| A1 | LM380 | (3000, 1005, 3080, 1095) | uncertain | audio power amp, pin 14 to +12?, output pin 8, ground pins listed in a box '[3,4,5,10,11,12]'; layout A1 = 380 |
| A4 | 7410 | (810, 1430, 900, 1525) | certain | 3-input NAND pins 10,9,11->8 (third section; others on sheet 2/3?) |
| F3 | 7402 | (1275, 1175, 1350, 1235) | certain | NOR pins 8,9->10 |
| F3 | 7402 | (1470, 1370, 1550, 1425) | certain | NOR pins 12,11->13 |
| F4 | 7400 | (1470, 1440, 1550, 1495) | certain | NAND pins 1,2->3 (TP93/TP94 area) |
| E4 | 7404 | (1105, 1505, 1160, 1565) | uncertain | inverter drawn vertically between B2 and D1, pins 1?->2; type text '04' blurred; layout E4 = 7404 |
| B2 | 555 | (1000, 1580, 1100, 1705) | certain | timer with 82K, 1N914, 3.3? uF, 0.1 uF; layout B2 = 555 |
| D1 | 555 | (1280, 1550, 1375, 1675) | certain | timer with 120K, 1N914, 10 uF, 0.1 uF; layout D1 = 555 |

## Off-sheet / named signals (15)

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `TRIPP?` | in (chevron) | (610, 705, 690, 725) | uncertain | illegible: 'TRIPP'/'ZRIPP'/'EXTND'?; TP96 leader nearby |
| `BTSCR` | out (arrow) | (700, 700, 775, 722) | uncertain | annotated 'GATED SCORE PULSES'; letters B/G T S C R |
| `CRASH` | out (arrow, pointing left) | (590, 725, 650, 745) | uncertain | reads 'CRASH'/'CRASW' |
| `CRSTOP` | in (chevron) | (2300, 690, 2390, 715) | certain | to AUDIO GEN 100K |
| `AUDIO OUT` | out (arrow) | (3150, 630, 3260, 660) | certain | followed by a circle cut off at the scan edge (edge connector pin number?) |
| `+16V` | in (supply) | (3240, 690, 3300, 715) | uncertain | '+16 v' partly cut off at the scan edge |
| `D4` | in (chevron) | (475, 1975, 525, 1995) | uncertain | D4 vs Q4 vs 04 (sheet 4 has output D4) |
| `HI SHFT` | in (chevron) | (575, 2005, 660, 2025) | uncertain | reads 'NISHFT'/'HISHFT'; sheet 2 has LO SHFT |
| `RPM` | in (chevron) | (620, 1975, 680, 1995) | uncertain | R P M |
| `BDSHFT` | in (chevron) | (640, 1945, 720, 1965) | uncertain | reads 'BDSHFT'/'BOSHFT' |
| `R CAR` | in (chevron) | (680, 1925, 740, 1945) | uncertain | reads 'R CAR'/'A CAR' |
| `CRSHSN` | in (chevron) | (800, 1972, 880, 1992) | uncertain | reads 'CRSHSN'/'CRSHSW' |
| `C CAR` | in (chevron) | (775, 2000, 835, 2020) | uncertain | reads 'CCAR'/'CSHR' |
| `(unlabelled output, left)` | out (arrow) | (2970, 1820, 3030, 1850) | uncertain | bottom right, wire end with a dot-like glyph, no readable label (speaker lead?) |
| `(unlabelled output, right)` | out (arrow) | (3100, 1820, 3180, 1850) | uncertain | bottom right, second wire end, no readable label |

## Edge connector, pots, switches, crystal, power, other

- Power: +5, +12 and -12 (boxed) supplies on the audio amplifiers; '+16 V' input at top right (cut off)
- 5K POT 'AUDIO VOL.' at about (3060,1240,3160,1320)
- Six 2N3394 transistors: (1640,1540,1720,1620), (1620,1690,1700,1770), (1950,1620,2030,1700), (2400,1600,2480,1690), (2560,1600,2640,1690), (2840,1660,2920,1740) (positions approx)
- Zener/diode '1N5239'? (value uncertain) near (1890,1640,1960,1680); several 1N914 diodes at B2/D1
- Large output capacitor '500 uF 16V' to AUDIO OUT near (3150,800,3210,860); 47 uF decoupling on +12
- Many resistors/capacitors (score count: 820K, 470K, 100K, 47K, 270K, 470K, 0.47 uF Mylar, 0.047 uF; audio: 5.6M x4, 120K, 1.8M, 6.8M, 470K, 680K, 47K, 220K, 33K, 2.7K, 270 ohm, 15K, 330K, 22K, 6.8K, 4.7K, 3.3K, 100K, 27K, 1K ...) - not individually indexed
- No crystal, no edge connector pin numbers legible (circle after AUDIO OUT cut off)

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 92 | Pulses LO during crash. |  | A4 pin 8 / B2 input line, approx |
| 93 | Drops LO during crash; returns HI when C Car is redisplayed. |  | F4 / F3 output area (x~1560,y~1470), approx |
| 94 | Pulses HI and LO during crash. |  | F4 pin 3 output, approx |
| 95 | Pulse rate varies with C Car speed. |  | F1 pin 10 output |
| 96 | Pulse rate varies wi[th ...] (cut off at right edge of scan) |  | top-left input line (TRIPP?/BTSCR), approx |

## PROMs / ROMs

none

## Diode matrices

none

## Unresolved

- LM3900 designators C1 vs E1 at (1700,1130,1820,1220), (2135,980,2240,1080), (2460,985,2545,1080).
- Top-left labels TRIPP?/BTSCR/CRASH (590,700,775,745) and bottom-left labels D4/HI SHFT/RPM/BDSHFT/R CAR/CRSHSN/C CAR (475,1925,880,2025): characters doubtful.
- Two unlabelled outputs at bottom right (2970,1820,3180,1850).
- Right scan edge cuts AUDIO OUT's circle, '+16V', and TP96's note.
- A1 LM380 pin list in a box '[3,4,5,10,11,12]' blurred.
- Test point attachments approximate.
