# Wheels schematic sheet 07 — index

Source image: `schematics/wheels/wheels-sch-p07.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 6 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): Game time generator (time counter, decremented; LO pulses at game end / tilt), score counters (incremented; score MSD lines SA-SD leave the sheet), and score generator & multiplexer that builds the on-screen score and time numbers (7-segment decoder plus segment-window gating) and outputs SCORE VIDEO.

**Scan note:** The right edge of the scan cuts the page at x~3290: probe notes 120-127 are truncated mid-sentence, and the SCORE VIDEO output label is cut ('SCORE VID...'). Any circuitry beyond x~3290 is missing from this image.

## Titles of functional blocks (as printed)

- GAME TIME GEN.
- SCORE GEN. & MULTIPLEXER
- note 'GAME CLOCK LOAD' (by GMCKLD output)
- note '"SA", "SB", "SC", "SD" SCORE MSD'
- note '"V", "W", "R"  VERT.  R CAR  VEL  DITHER' (bottom left, meaning of the three letters not clear)
- note 'SCORE VID[EO]' (cut at edge)

## Score / time counters vs SCORE VIDEO picture (index-level split)

(a) **Counters (state that the Speed Race LEDs need).** Time counter: D11 74192 and E11 74192 (down counters; TP100 'pulses when time counter is decremented', TP102 'tens counter is decremented') plus E10 74107 half (TP103 'hundreds counter of time'). Score counter: C11, B11, A11 7490 (up counters; TP104 'hundreds score counter incremented'), plus C12 74107 half (TP108 'drops LO if score exceeds 100'). Confidence: certain for part types and positions; which decade is units/tens/hundreds is uncertain from this sheet alone (the ops troubleshooting table, as indexed in docs/index/BOARD_LAYOUT.md, says D11 = timer 1-9, E11 = timer 10-90, E10 = timer 100 blanking, C11 = score 1-9, B11 = 10-90, A11 = 100).

(a) **Digit outputs (BCD) as drawn.** Each counter's Q outputs run as vertical wires down to the four 74151A multiplexers: D10 takes bit 0 of every digit (TP109 'LSB of each number'), C10 bit 1 (TP110 'LSB+1'), B10 bit 2 (TP111 'LSB+2'), A10 bit 3 (TP112 'MSB'). The score MSD BCD also leaves the sheet as SA, SB, SC, SD (note 'SCORE MSD'; goes to sheet 11 A12 7445 inputs labelled H@100..H@800). No other counter output is labelled; individual wires are not traced here.

(b) **SCORE VIDEO only (not needed for LEDs).** Digit multiplexers D10, C10, B10, A10 74151A (select by vertical count lines; strobe from F11 7427); 7-segment decoder F10 7448 (outputs a-g at TP113-119); segment-window gates H11 7410, H10 7410, J10 7400 (TP120-126), segment OR J11 7430 (TP127); window/position logic K10 7402, L10 7400, K11 7404, C9 7404, D8 7400, D9 7400, L9 74107, J10 7400 (output gate to SCORE VIDEO). Confidence: certain for the 74151A/7448/7410/7430 group (probe notes say so); the K10/L10/K11/C9/D8/D9/L9 window logic is assigned to score video by position and probe/troubleshooting notes only (uncertain).

Shared/control (both): F11 7427 and E12 7402 in the GAME TIME GEN. block; D8 7400 gates near D10 (TP98 'game over' bars) - uncertain whether they gate counters or only the picture.


## ICs (40 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| D11 | 74192 | (890, 1235, 1040, 1355) | certain | up/down decade counter, printed pins 4 C.DN, 5 C.UP, 14 CLR, 11 LD, 13 BW, 12 CY; time counter (count-down input from GTCNT); layout D11 = 74192 |
| E11 | 74192 | (1140, 1235, 1290, 1355) | certain | second time-counter decade, same pinout; layout E11 = 74192 |
| E10 | 74107 | (1390, 1240, 1465, 1360) | certain | 1 JK section, printed '(107)', pins 1 J, 12 CK, 4 K, 13 CLR, 3 Q, 2 /Q; TP103 here; other half on sheet 9; layout E10 = 74107 |
| F11 | 7427 | (1580, 1205, 1670, 1290) | certain | 1 NOR3 section, pins 3,4,5 -> 6 (GAME TIME GEN.) |
| F11 | 7427 | (935, 1855, 1030, 1935) | certain | 1 NOR3 section, pins 13,1,2 -> 12 (drives D10 strobe area; TP98 on its output line) |
| E12 | 7402 | (1545, 1325, 1650, 1395) | certain | 1 NOR section, drawn with inputs on the right (pins 9, 8) and output pin 10 on the left; printed 7402 (layout says 7402; ops troubleshooting table says 74192 - this sheet supports 7402) |
| C11 | 7490 | (1770, 1220, 1900, 1325) | certain | decade counter; designator 'C11' legible; score counter (layout reads 7450? for C11, table says 7490) |
| B11 | 7490 | (1990, 1220, 2135, 1325) | uncertain | decade counter; printed '7490' certain; designator mostly hidden by crossing wires, reads '?11' - B11 taken from layout order (C11, B11, A11 in column 11) (layout glanced) |
| A11 | 7490 | (2205, 1220, 2350, 1325) | uncertain | decade counter; designator hidden by a wire, reads '?11'/'?1?' - A11 from layout (layout glanced); TLT STR (TP107) wire runs down into this counter (pin not read) |
| C12 | 74107 | (2435, 1245, 2525, 1385) | certain | 1 JK section, pins 8 J, 9 CK, 11 K, 10 CLR, 6 /Q, printed '(107)'; TP108 on pin 6 line; other half on sheet 11 |
| D10 | 74151A | (925, 1760, 1165, 1840) | certain | 8-to-1 mux, D0-D7 pins 4,3,2,1,15,14,13,12, select C 9, B 10, A 11, strobe 7, Y out 5; TP109 (bit 0 of each digit) |
| C10 | 74151A | (1320, 1765, 1555, 1840) | certain | 8-to-1 mux; TP110 (bit 1) |
| B10 | 74151A | (1710, 1765, 1965, 1845) | certain | 8-to-1 mux, designator printed '810' (drafter's B like 8); layout B10 = 74151A; TP111 (bit 2) |
| A10 | 74151A | (2100, 1770, 2345, 1850) | certain | 8-to-1 mux; TP112 (bit 3, MSB) |
| F10 | 7448 | (2470, 1485, 2570, 1695) | certain | BCD to 7-segment decoder, inputs pins 7 A, 1 B, 2 C, 6 D; outputs 13 a, 12 b, 11 c, 10 d, 9 e, 15 f, 14 g to TP113-119; a 7-segment legend (a-g) is drawn next to it |
| H11 | 7410 | (2955, 1110, 3025, 1175) | certain | 1 NAND3, pins 3,4,5 -> 6 (segment a window); glyph looks like 'N11', H11 per layout (layout glanced) |
| H10 | 7410 | (2955, 1205, 3025, 1275) | certain | 1 NAND3, pins 5,3,4 -> 6 (segment b) |
| H10 | 7410 | (2955, 1300, 3025, 1365) | certain | 1 NAND3, pins 9,10,11 -> 8 (segment c) |
| J10 | 7400 | (2950, 1395, 3020, 1460) | certain | 1 NAND2, pins 9,10 -> 8 (segment d) |
| H11 | 7410 | (2955, 1470, 3025, 1550) | certain | 1 NAND3, pins 9,11,10 -> 8 (segment e) |
| H10 | 7410 | (2955, 1565, 3025, 1645) | certain | 1 NAND3, pins 2,1,13 -> 12 (segment f) |
| J10 | 7400 | (2955, 1660, 3025, 1720) | certain | 1 NAND2, pins 2,1 -> 3 (segment g) |
| J11 | 7430 | (3140, 1300, 3225, 1520) | certain | 8-input NAND, inputs 5,1,3,11,12,6,2,4 -> 8 (TP127) |
| C9 | 7404 | (845, 1765, 905, 1835) | certain | 1 inverter pins 13 -> 12 (printed '04') |
| C9 | 7404 | (2505, 1775, 2560, 1845) | certain | 1 inverter pins 9 -> 8 |
| D8 | 7400 | (865, 1935, 955, 2050) | uncertain | 2 NAND2 sections (13,12 -> 11; 2,1 -> 3); designator read 'D8'/'DB' (B vs 8); layout D8 = 7400 |
| D8 | 7400 | (1015, 1965, 1095, 2030) | uncertain | 1 NAND2 (5,4 -> 6), 'D8'/'DB' |
| D8 | 7400 | (1145, 1985, 1215, 2045) | uncertain | 1 NAND2 (9,10 -> 8), 'D8'/'DB' |
| D9 | 7400 | (2500, 1905, 2555, 1980) | uncertain | 1 NAND2, output pin 8, inputs at bottom; designator glyph 'D9' / 'D3' / 'D8'; ops table D9 = 'No score display - no timer display', so D9 likely |
| K10 | 7402 | (2605, 1735, 2665, 1810) | certain | 1 NOR, output pin 10 (drawn pointing up) |
| K10 | 7402 | (2715, 1735, 2775, 1810) | certain | 1 NOR, output pin 1 |
| K10 | 7402 | (2730, 1900, 2785, 1980) | uncertain | 1 NOR, output pin 13; designator glyph 'K10'/'K/0' |
| K10 | 7402 | (2825, 1900, 2880, 1980) | certain | 1 NOR, output pin 4 |
| L10 | 7400 | (2585, 1900, 2645, 1980) | certain | 1 NAND, output pin 3 |
| L10 | 7400 | (2900, 1900, 2955, 1980) | certain | 1 NAND, output pin 6 |
| L10 | 7400 | (3045, 1790, 3115, 1850) | certain | 1 NAND, pins 12,13 -> 11 |
| K11 | 7404 | (2900, 1775, 2955, 1845) | certain | 1 inverter (pins 11 / 10), printed '04', designator 'K11' |
| K11 | 7404 | (3165, 1795, 3215, 1845) | uncertain | 1 inverter printed '04', both pins read '12' (one must be 13); designator 'K11' (glyph 'R11') |
| L9 | 74107 | (3075, 1915, 3145, 2005) | certain | 1 JK section printed '(107)', pins 8 J, 9 CK, 11 K, 10 CLR, 6 /Q; other half on sheet 9 |
| J10 | 7400 | (3230, 1940, 3285, 2005) | certain | 1 NAND2, pins 13,12 -> 11, output to SCORE VIDEO label (drawn pointing down) |

## Off-sheet / named signals (34)

Direction convention as drawn on these sheets: open chevron at the outer end of a label = in; filled arrowhead pointing away = out; a plain tick end = named wire (bus), no arrow.

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `GTCNT` | in | (685, 950, 790, 990) | certain | open chevron; to D11 pin 4 (count down); TP100 |
| `OT` | out | (1560, 985, 1640, 1015) | certain | filled arrowhead; TP104 line; arrives on sheet 9 as OT |
| `GTSCR` | in | (1650, 960, 1745, 995) | certain | open chevron; TP106 ('pulse rate varies with C car acceleration') - score count clock |
| `GMCKLD` | out | (1785, 980, 1895, 1015) | uncertain | printed like 'OMCKLO'; first letter G vs O and last letter D vs O doubtful; note 'GAME CLOCK LOAD'; sheet 9 has the same label (in), read 'GMCKLD' |
| `TLT STR` | in | (2285, 990, 2405, 1020) | certain | open chevron; TP107 ('LO pulsing HI at start or if tilt occurs'); sheet 9 outputs TLTSTR |
| `W` | out | (515, 2115, 595, 2140) | certain | filled arrowhead pointing left; see note 'V, W, R' |
| `V` | out | (540, 2145, 615, 2170) | uncertain | drawn with filled arrowheads; direction ambiguous (arrowhead at the left end only seen); see note 'V, W, R' |
| `SA` | out | (650, 2145, 720, 2170) | certain | filled arrowhead pointing right; SCORE MSD bit (note) |
| `32(V)` | in (named wire) | (660, 2070, 680, 2125) | uncertain | vertical label, tick end; parenthesised letter drawn like V or W at this size; sheet 1 names the vertical chain n(V), so (V) is the likely reading |
| `IGNTN` | in | (700, 2100, 785, 2130) | uncertain | open chevron at right end; I vs 1 doubtful; sheet 9 outputs IGNTN |
| `/128(V)` | in (named wire) | (795, 2060, 815, 2125) | uncertain | vertical label with heavy overstrike/overline; could be 128(V) without bar |
| `128(V)` | in (named wire) | (825, 2060, 845, 2125) | uncertain | vertical label; parenthesised letter drawn like V or W at this size; sheet 1 names the vertical chain n(V), so (V) is the likely reading |
| `SA` | out | (1215, 2150, 1280, 2185) | uncertain | second label reading 'SA' (filled arrowhead left); by the note it may be SB (drafter's B looks like A/8); alternatives SA / SB |
| `128(V)` | in (named wire) | (1430, 2075, 1455, 2135) | uncertain | vertical label; parenthesised letter drawn like V or W at this size; sheet 1 names the vertical chain n(V), so (V) is the likely reading |
| `32(V)` | in (named wire) | (1490, 2075, 1515, 2135) | uncertain | vertical label; parenthesised letter drawn like V or W at this size; sheet 1 names the vertical chain n(V), so (V) is the likely reading |
| `16(V)` | in (named wire) | (1515, 2075, 1540, 2135) | uncertain | vertical label; parenthesised letter drawn like V or W at this size; sheet 1 names the vertical chain n(V), so (V) is the likely reading |
| `TILT` | in | (1665, 2145, 1765, 2180) | certain | open chevron |
| `SB` | out | (1960, 2155, 2000, 2185) | uncertain | only one character legible ('B' or '8'); S assumed from the note SA/SB/SC/SD; filled arrowhead |
| `SC` | out | (1990, 2185, 2030, 2215) | certain | filled arrowhead |
| `SD` | out | (2020, 2215, 2060, 2245) | certain | filled arrowhead |
| `?DG-STY` | in | (2420, 2090, 2530, 2125) | uncertain | open chevron; printed like '1DG-STY' / 'SDG-STY' / 'ADG-STV'; first character and last letter (Y/V) doubtful |
| `START` | in | (2370, 2145, 2470, 2180) | uncertain | open chevron; overline not certain (sheet 9 shows /START) |
| `8(V)` | in (named wire) | (2535, 2075, 2555, 2140) | uncertain | vertical label; digit 8 vs 3; parenthesised letter drawn like V or W at this size; sheet 1 names the vertical chain n(V), so (V) is the likely reading |
| `4(V)` | in (named wire) | (2590, 2075, 2610, 2140) | uncertain | vertical label; parenthesised letter drawn like V or W at this size; sheet 1 names the vertical chain n(V), so (V) is the likely reading |
| `1(V) or 2(V)` | in (named wire) | (2620, 2075, 2640, 2140) | uncertain | vertical label, digit unclear |
| `8(V)` | in (named wire) | (2675, 2075, 2695, 2140) | uncertain | vertical label, digit 8 vs 2 unclear |
| `/64(V)` | in (named wire) | (2785, 2075, 2805, 2140) | uncertain | vertical label with overline; digits blurred |
| `4(V)` | in (named wire) | (2830, 2075, 2850, 2140) | uncertain | vertical label |
| `2(V)` | in (named wire) | (2855, 2075, 2875, 2140) | uncertain | vertical label |
| `128(V)` | in (named wire) | (2970, 2075, 2990, 2140) | uncertain | vertical label, digits blurred |
| `8(V)` | in (named wire) | (2995, 2075, 3015, 2140) | uncertain | vertical label |
| `/?? (overlined)` | in (named wire) | (3090, 2075, 3115, 2140) | uncertain | heavy overlined vertical label at L9 pin 10 line, illegible |
| `/SCRVID (SCORE VIDEO)` | out | (3165, 2120, 3265, 2155) | uncertain | filled arrowhead left; label printed like 'SCRVID' with an overline; note under it 'SCORE VID...' cut at scan edge |
| `a, b, c, d, e, f, g` | in (named wire) | (2895, 1100, 2960, 1700) | certain | lowercase segment letters on one input of each segment-window gate (H11/H10/J10); presumably F10 outputs, not traced |

## Edge connector pins, pots, switches, crystal, lamp drivers, power

- +5 and ground symbols only; no edge connector pins, pots, switches, crystal or lamp drivers on this sheet
- 7-segment legend (a-g) drawn beside F10 at (2490,1440,2560,1520) - a drawing aid, not a part

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 97 | HI and pulsing going to HI when a score of 11 is reached. | When game is started, two wide bars appear in lower half of CRT which disappear when a score of 100 is reached. Two identical bars appear in lower half of CRT when the time is less than 100. | vertical wire x~1370 below C10, ends at TP circle (1380,2210); approx |
| 98 | HI, LO and pulsing when game over; remains LO during game. | Two wide light horizontal bars appear in top half of CRT when game over. | F11 pin 12 output line (leader to D8 area); approx |
| 99 | HI, LO and pulsing. | Light horizontal bars over each score and time number. | circle not found on the sheet (possibly in the cut-off right strip) |
| 100 | Pulses when time counter is decremented. |  | GTCNT line into D11 pin 4 |
| 101 | Pulses LO when the game ends or if a tilt occurs. |  | D11 right side (pin 13/12 wire); approx |
| 102 | LO during game over going to HI during game. Pulses LO when tens counter is decremented. |  | E11 top wire; approx |
| 103 | HI pulsing LO when hundreds counter of time is decremented. |  | E10 output wire; approx |
| 104 | Pulses when hundreds score counter incremented. |  | OT output line |
| 105 | LO pulsing HI when game ends. |  | GMCKLD output line |
| 106 | Pulse rate varies with C Car acceleration. |  | GTSCR input line |
| 107 | LO pulsing HI at start or if tilt occurs. |  | TLT STR input line |
| 108 | HI at game start; drops LO if score exceeds 100. |  | C12 pin 6 output line |
| 109 | HI, LO and pulsing. | Represents the LSB of each number. Signal is displayed over the number it represents. | D10 pin 5 output |
| 110 |  | Same as TP109 except LSB+1 bit. | C10 output pin 5 |
| 111 |  | Same as TP109 except LSB+2 bits. | B10 output |
| 112 |  | Same as TP109 except MSB. | A10 output |
| 113 |  | Light horizontal bar appears over the number whenever that number contains an A segment. | F10 pin 13 (a) |
| 114 |  | Same as TP113 except for the B segment. | F10 pin 12 (b) |
| 115 |  | Same as TP113 except for the C segment. | F10 pin 11 (c) |
| 116 |  | Same as TP113 except for the D segment. | F10 pin 10 (d) |
| 117 |  | Same as TP113 except for the E segment. | F10 pin 9 (e) |
| 118 |  | Same as TP113 except for the F segment. | F10 pin 15 (f) |
| 119 |  | Same as TP113 except for the G segment. | F10 pin 14 (g) |
| 120 |  | A row of dark A s[egments ...] ever a number containing an A [...] (cut at scan edge). | H11 pin 6 (segment a window) |
| 121 |  | Same as TP120 [except for the B seg]ment (cut). | H10 pin 6 |
| 122 |  | Same as TP120 [...]ment (cut). | H10 pin 8 |
| 123 |  | Same as TP120 [...]ment (cut). | J10 pin 8 |
| 124 |  | Same as TP120 [...]ment (cut). | H11 pin 8 |
| 125 |  | Same as TP120 [...]ment (cut). | H10 pin 12 |
| 126 |  | Same as TP120 [...]ment (cut). | J10 pin 3 |
| 127 |  | Rows of displayed [...] (cut). | J11 pin 8 |

## PROMs / ROMs

none

## Diode matrices

none

## Unresolved

- Right edge of scan cut at x~3290: TP120-127 video notes truncated; SCORE VIDEO label cut; any circuitry right of the J11/J10 column missing. Needs another scan of this page.
- TP99 circle not found on the image (notes exist).
- B11 and A11 designators hidden by wires at (2030,1260,2110,1310) and (2250,1260,2330,1310); taken from layout column order (layout glanced).
- Second 'SA' at (1215,2150,1280,2185) vs 'SB' at (1960,2155,2000,2185): which is SB is not certain.
- Parenthesised letter on the many small vertical labels: (V) vs (W); digits on the bottom-right strip (2530-3115, 2075-2140) blurred at 300 dpi.
- '?DG-STY' label (2420,2090,2530,2125) illegible first character.
- GMCKLD vs OMCKLO spelling (1785,980,1895,1015).
- Meaning of note '"V", "W", "R" VERT. R CAR VEL DITHER' (300,2020,500,2100).
- D9 vs D8/D3 designator for the gate at (2500,1905,2555,1980).
- K11 inverter at (3165,1795,3215,1845): both pins printed '12'.
- Which decade (units/tens/hundreds) each counter is: not settled from this sheet; troubleshooting table assignment quoted in the split section.
