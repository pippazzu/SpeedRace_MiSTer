# Wheels schematic sheet 09 — index

Source image: `schematics/wheels/wheels-sch-p09.png` (3300 x 2550, 300 dpi). Index only (no gate-to-gate trace). Read from full-resolution crops on 6 November 2026. Boxes are (x0,y0,x1,y1) pixel boxes in the sheet image, approximate to about 20 px.

Function (from printed titles and probe notes only): Start-up and credit control: coin input (A3 555), coin-per-play and games-per-coin jumpers with flip-flops E8/E9, credit / game-over / extended-play / warning lamp drivers (TIP32), game time timer M10 555 with GAME TIME 500K pot, start, tilt, anti-static network, game clock (pulsating DC).

**Scan note:** Right edge of the scan cut at x~3290: probe notes 142-144 truncated; label CASTOP at the top right is at the cut edge.

## Titles of functional blocks (as printed)

- START UP & CREDIT CONTROL
- ANTI-STATIC
- note 'GAME CLOCK' (by edge pin 10)
- note 'TILT OR START' (by TLTSTR)
- note 'GAME TIME' (500K pot)

## ICs (28 symbols/entries)

| Pos | Part | Box | Confidence | Notes |
|---|---|---|---|---|
| A3 | 555 | (1150, 1010, 1260, 1120) | certain | timer on the coin input; 2.2M, 10K and .001 uF among the parts around it (values not all read); TP136 on pin 3; layout A3 = 555 |
| C9 | 7404 | (1395, 1140, 1450, 1180) | certain | 1 inverter pins 11 -> 10, printed '04' |
| E8 | 7474 | (1555, 1020, 1625, 1140) | certain | 1 D-FF printed '(74)', pins 2 D, 3 CK, 4 PR, 1 CLR, 5 Q, 6 /Q |
| E8 | 7474 | (1725, 1020, 1795, 1140) | certain | 1 D-FF, pins 12, 11, 10, 13, 9, 8 |
| E9 | 7474 | (1550, 1285, 1620, 1420) | certain | 1 D-FF '(74)', pins 2,3,4,1,5,6 |
| E9 | 7474 | (1720, 1285, 1790, 1420) | certain | 1 D-FF, pins 12,11,10,13,9,8 |
| F12 | 74107 | (1130, 1390, 1200, 1515) | certain | 1 JK section '(107)', pins 8,9,11,10 -> 5,6 |
| F12 | 74107 | (1520, 1510, 1590, 1630) | certain | 1 JK section, pins 1,12,4,13 -> 3,2 |
| H12 | 7400 | (1335, 1505, 1410, 1565) | uncertain | 1 NAND pins 5,4 -> 6; glyph 'N12'/'H12' - H12 per layout |
| H12 | 7400 | (1335, 1635, 1410, 1695) | uncertain | 1 NAND pins 10,9 -> 8; glyph 'N12'/'H12' |
| J12 | 7408 | (1095, 1635, 1175, 1695) | certain | 1 AND pins 4,5 -> 6; drawn without an output bubble and printed 7408 (sheet 9 trace, 12 November 2026) |
| J12 | 7408 | (1445, 1675, 1515, 1735) | certain | 1 AND pins 9,10 -> 8; drawn without an output bubble and printed 7408 (sheet 9 trace, 12 November 2026) |
| J10 | 7400 | (985, 1620, 1055, 1675) | certain | 1 NAND pins 5,4 -> 6 |
| L10 | 7400 | (1675, 1555, 1745, 1615) | certain | 1 NAND pins 10,9 -> 8 |
| K11 | 7404 | (1695, 1645, 1755, 1695) | certain | 1 inverter pins 5 -> 6 |
| K11 | 7404 | (1195, 1815, 1245, 1865) | certain | 1 inverter pins 9 -> 8 (TILT input path) |
| F11 | 7427 | (1435, 1795, 1525, 1865) | certain | 1 NOR3 pins 9,11,10 -> 8 |
| B3 | 7406 | (2050, 1095, 2105, 1145) | uncertain | 1 inverter pins 11 -> 10 (G.O. lamp path); type printed '04' or '06' (blurred); layout B3 = 7406, table B3 = 7406 'game over - credit/extended play and warning lites' |
| B3 | 7406 | (2045, 1305, 2100, 1350) | uncertain | 1 inverter pins 9 -> 8 (CRDT path); '04'/'06' |
| B3 | 7406 | (2050, 1415, 2105, 1455) | uncertain | 1 inverter pins 3 -> 4 (X PLY path); '04'/'06' |
| B3 | 7406 | (2520, 1295, 2575, 1345) | uncertain | 1 inverter pins 6 -> 5, drawn pointing left (warning path to M9); '04'/'06' |
| M10 | 555 | (2205, 1515, 2315, 1645) | certain | game time timer; 10K, 5.6K, 5.6K, 500K pot 'GAME TIME', 5 uF; layout M10 = 555 |
| L9 | 74107 | (2470, 1520, 2540, 1645) | certain | 1 JK section, pins 1 J, 12 CK, 4 K, 13 CLR, 3 Q; TP142 near pin 3 |
| E10 | 74107 | (1950, 1680, 2020, 1805) | certain | 1 JK section '(107)', pins 8,9,11,10 -> 5,6 |
| D8 | 7400 | (2080, 1855, 2165, 1905) | uncertain | 1 NAND pins 12,13 -> 11; 'D8'/'DB' |
| M9 | 555 | (2660, 1295, 2755, 1425) | certain | timer printed '5K5'-like (555); 10K, 100K, 5 uF; TP144 nearby; layout M9 = 555 |
| L6 | 7400 | (2615, 1510, 2685, 1570) | certain | 1 NAND pins 2,1 -> 3; the designator looks like 'L8' but is L6 (sheet 9 trace, 12 November 2026) |
| H2 | 7400 | (2765, 1510, 2835, 1570) | uncertain | 1 NAND pins 1,2(?) -> 3, inputs tied; glyph 'N2' - H2 per layout (7400) |

## Off-sheet / named signals (26)

Direction convention as drawn on these sheets: open chevron at the outer end of a label = in; filled arrowhead pointing away = out; a plain tick end = named wire (bus), no arrow.

| Label | Dir | Box | Confidence | Notes |
|---|---|---|---|---|
| `OT` | in | (455, 820, 525, 850) | certain | open chevron (from sheet 7) |
| `GMCKLD` | in | (555, 820, 665, 850) | uncertain | open chevron; G vs O first letter doubtful (sheet 7 'GAME CLOCK LOAD') |
| `/COIN` | in (edge pin 5) | (830, 820, 975, 865) | certain | overlined; arrowhead toward circled 5 (coin switch, sheet 11) |
| `COIN` | out | (1205, 785, 1290, 815) | certain | A3 pin 3 (TP136), filled arrowhead, no overline (sheet 9 trace) |
| `ACTIVE` | out | (560, 1940, 660, 1965) | certain | filled arrowhead |
| `/START` | in | (715, 2000, 815, 2035) | certain | overlined, open chevron |
| `TILT` | out | (1220, 1985, 1295, 2010) | certain | K11 pin 8, filled arrowhead (sheet 9 trace) |
| `X PLY` | named wire | (1925, 1415, 1985, 1435) | uncertain | label on internal wire to B3 pin 3 (TP140 'extended play score reached'); probably from sheet 11 /ST XPLY |
| `G.O. LITE` | out (edge pin 8) | (2240, 835, 2340, 865) | certain | to G.O. lamp |
| `CRDT LITE` | out (edge pin 9) | (2395, 835, 2495, 865) | certain |  |
| `XPLY LITE` | out (edge pin 13) | (2555, 835, 2645, 865) | uncertain | first letters blurred ('SPLY'/'XPLY'); sheet 11 pin 13 = XPLY |
| `WARN LITE` | out (edge pin 14) | (2710, 835, 2805, 865) | uncertain | first letters blurred; sheet 11 pin 14 = WARN |
| `+PULS.D.C.` | in (edge pin 10) | (2880, 795, 2965, 830) | uncertain | note 'GAME CLOCK'; sheet 11 pin 10 '+PULSATING DC V' |
| `GTCNT` | out | (2985, 825, 3065, 855) | uncertain | filled arrowhead; first letter G vs B; to sheet 7 (in) |
| `TLTSTR` | out | (2950, 850, 3045, 885) | certain | filled arrowhead; note 'TILT OR START'; to sheet 7 TLT STR |
| `CAMTN` | in | (3105, 805, 3205, 835) | certain | open chevron |
| `/IGNTN` | out | (3090, 835, 3175, 865) | uncertain | filled arrowhead; overline uncertain |
| `CASTOP` | in | (3215, 805, 3300, 835) | uncertain | open chevron; at cut edge; sheet 10 outputs CASTOP |
| `/START` | out (edge pin 4) | (2030, 1955, 2135, 1990) | certain | overlined; arrow to circled 4 (start switch) |
| `/START` | out | (1955, 1995, 2045, 2020) | certain | overlined, filled arrowhead |
| `/START` | out | (1955, 2020, 2045, 2045) | certain | overlined, filled arrowhead (second) |
| `IGNTN` | out | (2545, 1960, 2655, 1995) | uncertain | filled arrowhead; I vs 1; overline not seen |
| `G.O. RELEASE` | out (edge pin 2) | (2675, 1965, 2775, 2005) | certain |  |
| `/TLT` | out (edge pin 19) | (3015, 1970, 3085, 2000) | uncertain | printed 'TLT' (or 'TKT') with possible overline; sheet 11 pin 19 = TILT |
| `WARNING?` | named wire | (2580, 1335, 2640, 1360) | uncertain | tiny label on B3 pin 5 -> M9 pin 3 wire, illegible |
| `ACTIVE / G.O. / CRDT` | named contacts | (1860, 990, 1990, 1310) | certain | labels on the coin-per-play / games-per-coin jumper contacts (pins 1-9), internal |

## Edge connector pins, pots, switches, crystal, lamp drivers, power

- Edge pins: 5 /COIN, 4 /START, 2 G.O. RELEASE, 8 G.O. LITE, 9 CRDT LITE, 13 XPLY LITE, 14 WARN LITE, 10 +PULS.D.C. (GAME CLOCK), 19 TLT
- Lamp drivers: 4 x TIP32 transistors with 560 ohm / 10K bias (2210-2720, 1040-1120), driving G.O., CRDT, XPLY, WARN lites
- Pot: GAME TIME 500K pot at M10 (1990,1490,2020,1600)
- Jumpers: coin-per-play and games-per-coin selection contacts (pins 1-9) at E8/E9 outputs (1840,990,1990,1320)
- Anti-static network (2650,1640,2950,1940): diode/SCR-like symbol, 1K, 0.1 uF, 2.2 uF tant(?), 0.1 uF, 470 ohm, 270 ohm, 1.5K? (values uncertain) - see ops p07 anti-static modification
- 1N4004 diode and 2.2K at E9 (1360,1250,1430,1330)

## Test points

| TP | Logic probe | Video probe | At |
|---|---|---|---|
| 136 | Pulses HI when coin switch is operated. |  | A3 pin 3 output wire |
| 137 | Goes HI after the coin switch has been operated once or twice depending on the position of the coin-per-play adjustment. |  | ACTIVE jumper common wire |
| 138 | Same as TP137 except drops LO. |  | G.O. jumper wire -> B3 pin 11 |
| 139 | Goes HI when coin switch is operated. Stays HI for one or two games depending on the position of the games-per-coin adjustment. |  | CRDT jumper wire -> B3 pin 9 |
| 140 | Rises HI when extended play score is reached. |  | X PLY wire -> B3 pin 3 |
| 141 | If TP137 is HI, this TP goes HI when start switch is operated. |  | vertical wire right of M10 (L9 area); approx |
| 142 | Pulses as time count[s ...] (cut at scan edge) |  | L9 pin 3 area; approx |
| 143 | HI during game ov[er ...] pulsing when C Car is on CRT. F[...] mode. (cut) |  | long vertical wire at x~3020 that ends at TLT -> 19; approx |
| 144 | Pulses slowly durin[g ...] (cut) |  | near B3 pin 5 / M9 (warning lamp path); approx |

## PROMs / ROMs

none

## Diode matrices

none

## Unresolved

- Right edge cut: probe notes 142-144 truncated; CASTOP at edge.
- Settled by the sheet 9 trace: the 'L8 7400' gate is L6; J12 is a 7408. Open there: the wire on F12 pin 9 (trace U1).
- B3 inverter type printed '04' or '06' (2045-2575, 1095-1455); layout says 7406.
- TILT arrow direction (1220,1985,1295,2010) and COIN label (1205,785,1290,815) direction.
- TLT vs TKT and overline at (3015,1970,3085,2000).
- Anti-static component values and the triangular symbol type at (2680,1740,2720,1800).
- H2/H12 drawn with N-like H glyph (no N row) - resolved by layout glance.
