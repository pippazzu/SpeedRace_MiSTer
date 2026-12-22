# Wheels logic board: layout and troubleshooting index

Read on 5-6 November 2026 from the Midway Wheels "General
Operations and IC Diagnostics" manual only:

- layout: `schematics/wheels/wheels-ops-p06.png` (3300x2550, upright, columns
  run 12 on the left to 1 on the right, row M at the top, row A at the bottom);
- troubleshooting tables: `wheels-ops-p08.png` .. `wheels-ops-p14.png`
  ("WHEELS & RACER, Trouble Shooting Logic P.C. 591-903", pages 1-7).

Machine-readable copy: `docs/index/board.json`.

## Summary

| | count |
|---|---|
| Chip slots drawn on the layout | 125 (124 ICs + SW1 in the B12 slot) |
| Rows in the troubleshooting tables | 124 |
| Stated total (p08 heading, box (300,430,2050,520)) | "Total 124 Chips" (not 126) |
| Positions on the layout but not in the tables | B12 (SW1, a switch, not an IC) |
| Positions in the tables but not on the layout | none |
| Part-number disagreements | E12 (definite), C11 and J12 (layout reading uncertain) |
| Suffix-only differences | 74151A (layout) vs 74151 (table) at A10, B10, C10, D10; "380" vs "LM380" at A1 |

Empty slots (no IC drawn, none in the tables): E7, F7, H7, K12, L4, L12, M4.
E7, K12 and L4 hold 1N914 diode groups; F7, H7, M4 and L12 are covered by
the 74150/74154 large packages drawn across F7-F6, H7-H6, M4-M3 and
L12-L11, which the tables name F6, H6, M3 and L11.

**No PROM.** No 74188 or any other ROM/PROM appears on the layout or in the
tables. The 74188 appears only in the generic chip-function list on p05
(see `OPS_MANUAL.md`), with no position.

### Disagreements and uncertain readings

1. **E12**: layout reads `7402` clearly (crop (240,1448,390,1505)); table p10
   (crop (100,2455,2400,2555)) says `74192`, "Fails to add extra R-car 300
   score". Unresolved; settle on the schematic sheets.
2. **C11**: layout reads `7450`? (third digit has a flat top like a 5; the last
   digit is open like a C) (crop (420,1891,568,1948)); the table says `7490`, "No 1-9
   score display - double scores". The neighbours B11 and A11 read 7490 on both.
   Uncertain: 7450 or 7490.
3. **J12**: the layout's last digit is ambiguous: `7408` (closed upper loop) or
   `7406` (compare B3, which reads a clear 7406) (crop (253,796,404,853)); the table says `7408`.
   Uncertain.
4. **B12**: `SW1` is drawn in the chip slot. It is not in the tables.

### Box conventions

Layout boxes are `(x0,y0,x1,y1)` in `wheels-ops-p06.png`. "detected" boxes
are the chip outlines found by edge detection; "estimated" boxes (chips
whose outlines touch pencil wires or have nearby labels) are taken from the
row/column grid and padded, and were checked by eye against an overlay.
Table boxes are in the page named in the table (p08..p14), full width
x 100..2400.

## Cross-check: layout vs troubleshooting table

| Pos | Layout part | Table part | Agree | Layout box (p06) | Note |
|---|---|---|---|---|---|
| A1 | 380 | LM380 | yes | (2431, 2343, 2611, 2423) | Layout prints "380", table "LM380" (prefix only). |
| A2 | 555 | 555 | yes | (2237, 2342, 2417, 2422) |  |
| A3 | 555 | 555 | yes | (2014, 2340, 2194, 2420) |  |
| A4 | 7410 | 7410 | yes | (1826, 2357, 1977, 2413) |  |
| A5 | 74161 | 74161 | yes | (1629, 2354, 1797, 2410) |  |
| A6 | 74161 | 74161 | yes | (1432, 2350, 1600, 2406) |  |
| A7 | 74161 | 74161 | yes | (1243, 2347, 1409, 2402) |  |
| A8 | 7400 | 7400 | yes | (1046, 2343, 1192, 2399) |  |
| A9 | 7400 | 7400 | yes | (836, 2338, 985, 2394) |  |
| A10 | 74151A | 74151 | yes | (600, 2334, 773, 2390) | Layout prints 74151A, table 74151 (suffix only). |
| A11 | 7490 | 7490 | yes | (412, 2330, 558, 2387) |  |
| A12 | 7445 | 7445 | yes | (223, 2328, 395, 2384) |  |
| B1 | 741 | 741 | yes | (2435, 2127, 2615, 2207) |  |
| B2 | 555 | 555 | yes | (2238, 2126, 2418, 2206) |  |
| B3 | 7406 | 7406 | yes | (2027, 2142, 2172, 2198) |  |
| B4 | 7400 | 7400 | yes | (1829, 2138, 1979, 2197) |  |
| B5 | 74161 | 74161 | yes | (1632, 2135, 1800, 2194) |  |
| B6 | 74161 | 74161 | yes | (1434, 2131, 1603, 2190) |  |
| B7 | 74161 | 74161 | yes | (1246, 2127, 1412, 2186) |  |
| B8 | 7400 | 7400 | yes | (1023, 2113, 1243, 2193) |  |
| B9 | 7474 | 7474 | yes | (840, 2121, 989, 2179) |  |
| B10 | 74151A | 74151 | yes | (604, 2116, 776, 2175) | Layout 74151A, table 74151 (suffix only). |
| B11 | 7490 | 7490 | yes | (416, 2112, 564, 2172) |  |
| B12 | SW1 | — | NO | (226, 2110, 397, 2168) | SW1 (switch) drawn in the B12 chip slot; not an IC, not in the table. |
| C1 | 3900 | 3900 | yes | (2442, 1925, 2592, 1981) |  |
| C2 | 4016 | 4016 | yes | (2219, 1903, 2439, 1983) |  |
| C3 | 74107 | 74107 | yes | (2031, 1916, 2177, 1975) |  |
| C4 | 7493 | 7493 | yes | (1834, 1914, 1982, 1973) |  |
| C5 | 7400 | 7400 | yes | (1635, 1912, 1786, 1969) |  |
| C6 | 7400 | 7400 | yes | (1437, 1908, 1588, 1967) |  |
| C7 | 7400 | 7400 | yes | (1217, 1894, 1437, 1974) |  |
| C8 | 74153 | 74153 | yes | (1051, 1902, 1221, 1960) |  |
| C9 | 7404 | 7404 | yes | (844, 1898, 992, 1956) | Hand note "LIFT PINS 10 & 11" (anti-static change step 5). |
| C10 | 74151A | 74151 | yes | (606, 1894, 780, 1953) | Layout 74151A, table 74151 (suffix only). |
| C11 | 7450? | 7490 | uncertain | (420, 1891, 568, 1948) | Layout reads "7450" (third digit has a flat top like 5) but could be 7490 (B11/A11 read 7490); uncertain, crop (420,1891,568,1948). Table says 7490. |
| C12 | 74107 | 74107 | yes | (232, 1888, 379, 1945) |  |
| D1 | 555 | 555 | yes | (2439, 1681, 2619, 1761) |  |
| D2 | 555 | 555 | yes | (2240, 1680, 2420, 1760) |  |
| D3 | 7427 | 7427 | yes | (2001, 1680, 2221, 1760) |  |
| D4 | 7486 | 7486 | yes | (1835, 1693, 1983, 1752) |  |
| D5 | 7410 | 7410 | yes | (1639, 1690, 1792, 1751) |  |
| D6 | 7404 | 7404 | yes | (1441, 1688, 1592, 1748) |  |
| D7 | 7400 | 7400 | yes | (1219, 1674, 1439, 1754) |  |
| D8 | 7400 | 7400 | yes | (1056, 1681, 1207, 1741) |  |
| D9 | 7400 | 7400 | yes | (815, 1667, 1035, 1747) | Drawn with splayed leads and hand-added wiring for the anti-static change (p07). |
| D10 | 74151A | 74151 | yes | (612, 1674, 784, 1734) | Layout 74151A, table 74151 (suffix only). |
| D11 | 74192 | 74192 | yes | (423, 1671, 592, 1729) |  |
| D12 | 74107 | 74107 | yes | (235, 1667, 386, 1727) |  |
| E1 | 3900 | 3900 | yes | (2449, 1483, 2601, 1541) |  |
| E2 | 4016 | 4016 | yes | (2251, 1480, 2403, 1539) |  |
| E3 | 7425 | 7425 | yes | (2036, 1476, 2184, 1536) |  |
| E4 | 7404 | 7404 | yes | (1839, 1473, 1990, 1532) |  |
| E5 | 74107 | 74107 | yes | (1641, 1470, 1794, 1530) |  |
| E6 | 7420 | 7420 | yes | (1446, 1468, 1596, 1525) |  |
| E8 | 7474 | 7474 | yes | (1027, 1447, 1247, 1527) | Hand jumper notes "7-9" solid, "7---8" dashed, "3-1" solid, "2---1" dashed (coin jumpers, p02). |
| E9 | 7474 | 7474 | yes | (849, 1458, 1001, 1516) | Hand jumper notes "6-4" solid (first digit uncertain, could be "c"), "5---4" dashed (coin jumpers, p02); .001 capacitor to ground drawn from pin 4. |
| E10 | 74107 | 74107 | yes | (613, 1453, 765, 1511) |  |
| E11 | 74192 | 74192 | yes | (426, 1451, 596, 1509) |  |
| E12 | 7402 | 74192 | NO | (240, 1448, 390, 1505) | Layout clearly reads 7402, crop (240,1448,390,1505); table p10 says 74192. Unresolved disagreement. |
| F1 | 3900 | 3900 | yes | (2452, 1260, 2606, 1317) |  |
| F2 | 4016 | 4016 | yes | (2254, 1257, 2405, 1315) |  |
| F3 | 7402 | 7402 | yes | (2040, 1252, 2186, 1310) |  |
| F4 | 7400 | 7400 | yes | (1804, 1241, 2024, 1321) |  |
| F5 | 74161 | 74161 | yes | (1645, 1246, 1816, 1307) |  |
| F6 | 74150 | 74150 | yes | (1383, 1238, 1613, 1363) | Large package drawn spanning columns 7 and 6; table names it F-6. |
| F8 | 7400 | 7400 | yes | (1063, 1236, 1214, 1297) |  |
| F9 | 7410 | 7410 | yes | (854, 1233, 1006, 1293) |  |
| F10 | 7448 | 7448 | yes | (618, 1230, 789, 1288) |  |
| F11 | 7427 | 7427 | yes | (431, 1226, 582, 1285) |  |
| F12 | 74107 | 74107 | yes | (203, 1221, 423, 1301) |  |
| H1 | 74107 | 74107 | yes | (2454, 1045, 2608, 1104) |  |
| H2 | 7400 | 7400 | yes | (2256, 1043, 2408, 1102) |  |
| H3 | 7402 | 7402 | yes | (2043, 1040, 2190, 1099) |  |
| H4 | 7420 | 7420 | yes | (1847, 1037, 1996, 1096) |  |
| H5 | 74161 | 74161 | yes | (1620, 1028, 1840, 1108) |  |
| H6 | 74154 | 74154 | yes | (1378, 974, 1620, 1090) | Large package drawn spanning columns 7 and 6; table names it H-6. |
| H8 | 7400 | 7400 | yes | (1068, 1027, 1219, 1086) |  |
| H9 | 7410 | 7410 | yes | (860, 1025, 1010, 1082) |  |
| H10 | 7410 | 7410 | yes | (624, 1020, 778, 1078) |  |
| H11 | 7410 | 7410 | yes | (440, 1018, 588, 1074) |  |
| H12 | 7400 | 7400 | yes | (251, 1016, 401, 1071) |  |
| J1 | 7400 | 7400 | yes | (2459, 825, 2613, 884) |  |
| J2 | 74107 | 74107 | yes | (2257, 822, 2411, 882) |  |
| J3 | 74107 | 74107 | yes | (2048, 820, 2193, 878) |  |
| J4 | 7425 | 7425 | yes | (1851, 817, 2001, 874) |  |
| J5 | 74161 | 74161 | yes | (1652, 814, 1823, 872) |  |
| J6 | 74161 | 74161 | yes | (1457, 814, 1622, 871) |  |
| J7 | 7404 | 7404 | yes | (1265, 810, 1418, 869) |  |
| J8 | 7400 | 7400 | yes | (1072, 807, 1223, 865) |  |
| J9 | 7410 | 7410 | yes | (863, 803, 1014, 862) |  |
| J10 | 7400 | 7400 | yes | (627, 800, 781, 858) |  |
| J11 | 7430 | 7430 | yes | (442, 797, 591, 855) |  |
| J12 | 7408? | 7408 | uncertain | (253, 796, 404, 853) | Layout last digit ambiguous: reads 7408 (closed upper loop) but could be 7406 (compare B3 "7406"); uncertain, crop (253,796,404,853). Table says 7408. |
| K1 | 7486 | 7486 | yes | (2463, 605, 2612, 664) | Hand note "LIFT THIS END AWAY FROM PC BOARD" points at a 470 ohm resistor right of K1 (anti-static change step 4). |
| K2 | 7474 | 7474 | yes | (2264, 604, 2414, 663) |  |
| K3 | 7410 | 7410 | yes | (2049, 600, 2199, 659) |  |
| K4 | 7404 | 7404 | yes | (1852, 598, 2004, 658) |  |
| K5 | 7420 | 7420 | yes | (1655, 596, 1805, 655) |  |
| K6 | 7425 | 7425 | yes | (1460, 593, 1608, 652) |  |
| K7 | 7474 | 7474 | yes | (1266, 591, 1421, 649) |  |
| K8 | 7400 | 7400 | yes | (1037, 580, 1257, 660) |  |
| K9 | 7410 | 7410 | yes | (865, 584, 1018, 644) |  |
| K10 | 7402 | 7402 | yes | (629, 582, 783, 640) |  |
| K11 | 7404 | 7404 | yes | (443, 579, 592, 638) |  |
| L1 | 7493 | 7493 | yes | (2465, 386, 2616, 444) |  |
| L2 | 7420 | 7420 | yes | (2268, 384, 2419, 442) |  |
| L3 | 7400 | 7400 | yes | (2008, 364, 2228, 444) |  |
| L5 | 74107 | 74107 | yes | (1659, 375, 1810, 434) |  |
| L6 | 7400 | 7400 | yes | (1463, 373, 1612, 431) |  |
| L7 | 7493 | 7493 | yes | (1269, 370, 1423, 430) |  |
| L8 | 7493 | 7493 | yes | (1077, 368, 1228, 428) |  |
| L9 | 74107 | 74107 | yes | (867, 365, 1020, 424) |  |
| L10 | 7400 | 7400 | yes | (634, 361, 785, 422) |  |
| L11 | 74154 | 74154 | yes | (375, 363, 613, 475) | Large package drawn spanning columns 12 and 11; table names it L-11. |
| M1 | 7404 | 7404 | yes | (2469, 162, 2621, 221) |  |
| M2 | 555 | 555 | yes | (2246, 141, 2426, 221) |  |
| M3 | 74150 | 74150 | yes | (1988, 145, 2213, 270) | Large package drawn spanning columns 4 and 3; table names it M-3. |
| M5 | 7400 | 7400 | yes | (1662, 152, 1815, 211) |  |
| M6 | 7430 | 7430 | yes | (1467, 149, 1616, 209) |  |
| M7 | 7493 | 7493 | yes | (1274, 147, 1427, 205) |  |
| M8 | 7493 | 7493 | yes | (1082, 145, 1232, 204) |  |
| M9 | 555 | 555 | yes | (850, 136, 1030, 216) |  |
| M10 | 555 | 555 | yes | (615, 135, 795, 215) |  |
| M11 | 555 | 555 | yes | (426, 134, 606, 214) |  |
| M12 | 7493 | 7493 | yes | (268, 135, 413, 193) |  |
## Other items on the layout (p06)

| Item | Where | Box (p06) |
|---|---|---|
| SW1 (switch; p02 shows it as the 8-position extended-play DIP switch) | B12 slot | (226,2110,397,2168) |
| XTAL (crystal; 14.318 MHz per p14), with 330 ohm, 330 ohm, 100PF and 10MF nearby | below C9 | (800,1975,1000,2080) |
| 500K pot (vertical box labelled 500K) | above M10/M9 | (760,40,820,140) |
| 50K pot | between A2 and A1 | (2370,2310,2420,2420) |
| 5K pot boxes (two) | right column near D1; below A1 | (2850,1580,2930,1650); (2670,2400,2760,2470) |
| RB1 pack | under M12 | (250,225,420,265) |
| RB2 and a second pack whose label is smudged ("R:3", probably RB3; uncertain) | between H6 and F6 | (1240,1125,1640,1175) |
| "RF4" (second letter uncertain, could be RB4) and RB5 packs | above M3 | (1840,60,2230,110) |
| 1N914 diode groups with bracketed numbers (3), (5), (9), (10), (11), (13) | M4/L4, L12, K12, F7/E7 | (1830,100,2030,520) and others |
| 4 x TIP32 transistors | right edge, rows D to A | (2840,1810,2960,2320) |
| 2N5061 (SCR) | right of K1 | (2680,650,2760,710) |
| 1N5239 zener | top-right resistor column | (2690,180,2780,220) |
| 1N4004 diodes | left of H12; right of B1 | (250,925,340,965); (2560,2120,2660,2160) |
| box labelled "47M" plus an underlined glyph (47 MΩ or 47 MF; uncertain) | right column near H1 | (2690,1040,2780,1160) |
| vertical text "1N914M"? and "24" by the edge (uncertain) | right board edge | (3000,900,3150,1150) |

Hand-written modification notes (anti-static change, see p07 in `OPS_MANUAL.md`):

| Note | Box (p06) |
|---|---|
| "LIFT THIS END AWAY FROM PC BOARD", arrow to a 470 ohm resistor right of K1 | (2090,450,2790,640) |
| pencil wire from that resistor down to D9 | (880,600,2720,1760) |
| D9 7400 drawn with splayed leads and hand wiring | (850,1667,1000,1747) |
| "+5" -- 1K resistor -- D9 | (450,1700,900,1800) |
| ".001" capacitor to ground from E9 | (450,1520,900,1640) |
| "SOLDER JUMPERS TO PC BOARD", arrow to the D9 lead pair landing on C9 pins 11 and 10 | (1050,1780,1700,1900) |
| "LIFT PINS 10 & 11", arrow to C9 7404 | (350,1850,1000,2080) |
| E9 jumper note: "6 — 4" solid (first glyph could be "c"), "5 - - - 4" dashed, "JUMPER" | (840,1430,1060,1640) |
| E8 jumper note: "7 — 9" solid, "7 - - - 8" dashed, "JUMPER" above; "3 — 1" solid, "2 - - - 1" dashed, "JUMPER" below | (1050,1380,1260,1640) |
| "ANTI STAT CHAN..." and "WHEELS PC591-9.." (both cut off at the page edge) | (3100,200,3300,2450) |

The E8/E9 jumper notes match the coin-jumper diagram on p02 (solid 1-3,
4-6, 7-9; dashed 8-7), whose board sketch is labelled with row "E" and
columns "8" and "9".

## Troubleshooting tables, transcribed (p08-p14)

p08 notes: "All I.C. trouble shooting information is with the I.C. removed
from circuit." Terms: "R - Cars (Race Cars)", "C - Car (Players Control Car)".
Box (100,560,2400,900).

| Pos | Chip | Possible trouble | Page, box |
|---|---|---|---|
| A1 | LM380 | No C-car and R-car audio | p08 (100, 1040, 2400, 1140) |
| A2 | 555 | No track motion | p08 (100, 1145, 2400, 1245) |
| A3 | 555 | No credit lite - stays in game-over | p08 (100, 1248, 2400, 1348) |
| A4 | 7410 | No track motion - no crash audio | p08 (100, 1350, 2400, 1450) |
| A5 | 74161 | R-cars run off track - distorted R-cars | p08 (100, 1453, 2400, 1553) |
| A6 | 74161 | R-cars run off track - distorted R-cars | p08 (100, 1555, 2400, 1655) |
| A7 | 74161 | R-cars run off track - distorted R-cars | p08 (100, 1658, 2400, 1758) |
| A8 | 7400 | R-cars run off track on left side only | p08 (100, 1758, 2400, 1858) |
| A9 | 7400 | R-cars run off left and right sides | p08 (100, 1862, 2400, 1962) |
| A10 | 74151 | Distorted score and timer display | p08 (100, 1965, 2400, 2065) |
| A11 | 7490 | No 100 score display | p08 (100, 2067, 2400, 2167) |
| A12 | 7445 | No extended play | p08 (100, 2170, 2400, 2270) |
| B1 | 741 | No R-car audio | p08 (100, 2320, 2400, 2420) |
| B2 | 555 | Continuous crash audio and flashing screen | p08 (100, 2425, 2400, 2525) |
| B3 | 7406 | No game over - credit/extended play and warning lites | p08 (100, 2525, 2400, 2675) |
| B4 | 7400 | Multiple R-cars distorted vertically | p08 (100, 2678, 2400, 2778) |
| B5 | 74161 | Distorted R-car | p08 (100, 2782, 2400, 2882) |
| B6 | 74161 | Distorted R-car | p08 (100, 2885, 2400, 2985) |
| B7 | 74161 | Distorted R-car | p08 (100, 2987, 2400, 3087) |
| B8 | 7400 | R-car runs off track left and right sides | p09 (100, 610, 2400, 710) |
| B9 | 7474 | R-cars run off track left and right sides | p09 (100, 710, 2400, 810) |
| B10 | 74151 | Distorted score and timer display | p09 (100, 810, 2400, 910) |
| B11 | 7490 | No 10-90 score display | p09 (100, 915, 2400, 1015) |
| C1 | 3900 | No track motion - no R-car audio | p09 (100, 1065, 2400, 1165) |
| C2 | 4016 | Fast track motion - no R-car audio | p09 (100, 1165, 2400, 1265) |
| C3 | 74107 | No video | p09 (100, 1265, 2400, 1365) |
| C4 | 7493 | No C-car wheel modulation | p09 (100, 1370, 2400, 1470) |
| C5 | 7400 | R-cars move horizontally and are distorted | p09 (100, 1470, 2400, 1570) |
| C6 | 7400 | R-cars move horizontally and are distorted | p09 (100, 1570, 2400, 1670) |
| C7 | 7400 | R-cars move horizontally and are distorted | p09 (100, 1670, 2400, 1770) |
| C8 | 74153 | No R-car speed change | p09 (100, 1770, 2400, 1870) |
| C9 | 7404 | No video | p09 (100, 1870, 2400, 1970) |
| C10 | 74151 | Distorted score and timer display | p09 (100, 1970, 2400, 2070) |
| C11 | 7490 | No 1-9 score display - double scores | p09 (100, 2070, 2400, 2170) |
| C12 | 74107 | Fails to add extra R-car 200 score | p09 (100, 2175, 2400, 2275) |
| D1 | 555 | Slow track motion - no R-car audio | p09 (100, 2325, 2400, 2425) |
| D2 | 555 | Slow track motion | p09 (100, 2425, 2400, 2525) |
| D3 | 7427 | No R-cars - no C-car - no boundaries - fast track motion | p09 (100, 2530, 2400, 2680) |
| D4 | 7486 | Distorted video (horizontally) | p09 (100, 2675, 2400, 2775) |
| D5 | 7410 | Distorted R-cars | p09 (100, 2775, 2400, 2875) |
| D6 | 7404 | Distorted video | p10 (100, 595, 2400, 695) |
| D7 | 7400 | Missing and distorted R-cars | p10 (100, 695, 2400, 795) |
| D8 | 7400 | No score display zero blanking | p10 (100, 795, 2400, 895) |
| D9 | 7400 | No score display - no timer display | p10 (100, 895, 2400, 995) |
| D10 | 74151 | Distorted score and timer display | p10 (100, 1005, 2400, 1105) |
| D11 | 74192 | Timer 1-9 display missing | p10 (100, 1105, 2400, 1205) |
| D12 | 74107 | Fails to add extra R-cars 300 and 400 score | p10 (100, 1205, 2400, 1355) |
| E1 | 3900 | No track motion - no C-car and R-car crash | p10 (100, 1405, 2400, 1555) |
| E2 | 4016 | Fast track motion in low shift | p10 (100, 1555, 2400, 1655) |
| E3 | 7425 | No C-car - no R-car - no boundaries | p10 (100, 1655, 2400, 1755) |
| E4 | 7404 | Distorted video - no R-cars - no C-cars | p10 (100, 1755, 2400, 1855) |
| E5 | 74107 | No R-cars - distorted video | p10 (100, 1855, 2400, 1955) |
| E6 | 7420 | R-car wheels missing | p10 (100, 1955, 2400, 2055) |
| E8 | 7474 | No game over lite | p10 (100, 2055, 2400, 2155) |
| E9 | 7474 | No credit lite - no two plays for 1 coin | p10 (100, 2155, 2400, 2255) |
| E10 | 74107 | No track motion - no timer 100 blanking | p10 (100, 2255, 2400, 2355) |
| E11 | 74192 | No 10-90 timer display | p10 (100, 2355, 2400, 2455) |
| E12 | 74192 | Fails to add extra R-car 300 score | p10 (100, 2455, 2400, 2555) |
| F1 | 3900 | Very fast track in low shift | p10 (100, 2605, 2400, 2705) |
| F2 | 4016 | No rapid scoring - no R-car audio gating | p10 (100, 2705, 2400, 2805) |
| F3 | 7402 | No C-car - no R-cars - no boundaries | p10 (100, 2805, 2400, 2905) |
| F4 | 7400 | Distorted video - continuous crash audio | p11 (100, 595, 2400, 695) |
| F5 | 74161 | No R-cars - distorted video | p11 (100, 695, 2400, 795) |
| F6 | 74150 | No R-cars - No C-cars | p11 (100, 795, 2400, 895) |
| F8 | 7400 | No R-car program | p11 (100, 895, 2400, 995) |
| F9 | 7410 | No R-car program | p11 (100, 1000, 2400, 1100) |
| F10 | 7448 | Distorted score and timer display | p11 (100, 1095, 2400, 1195) |
| F11 | 7427 | Distorted score and timer display - no game over | p11 (100, 1195, 2400, 1345) |
| F12 | 74107 | No extended play | p11 (100, 1345, 2400, 1445) |
| H1 | 74107 | Multiple C-cars horizontally | p11 (100, 1495, 2400, 1595) |
| H2 | 7400 | No C-car - no score and timer display - no boundaries | p11 (100, 1595, 2400, 1745) |
| H3 | 7402 | No C-car - no score and timer display - no boundaries | p11 (100, 1745, 2400, 1895) |
| H4 | 7420 | No C-car - no boundaries - distorted track - score and timer display | p11 (100, 1895, 2400, 2045) |
| H5 | 74161 | No R-cars | p11 (100, 2045, 2400, 2145) |
| H6 | 74154 | No R-cars | p11 (100, 2145, 2400, 2245) |
| H8 | 7400 | Multiple distorted R-cars vertically | p11 (100, 2245, 2400, 2345) |
| H9 | 7410 | R-cars fail to program | p11 (100, 2345, 2400, 2445) |
| H10 | 7410 | Distorted score and timer display | p11 (100, 2445, 2400, 2545) |
| H11 | 7410 | No R-cars - distorted score and timer display | p11 (100, 2545, 2400, 2695) |
| H12 | 7400 | No game over - no extended play - no added cars | p11 (100, 2695, 2400, 2845) |
| J1 | 7400 | No C-car | p12 (100, 525, 2400, 625) |
| J2 | 74107 | No C-car | p12 (100, 625, 2400, 725) |
| J3 | 74107 | Distorted video - no horizontal and vertical sync. | p12 (100, 730, 2400, 880) |
| J4 | 7425 | No C-car - distorted track - score and timer display | p12 (100, 880, 2400, 1030) |
| J5 | 74161 | No R-cars | p12 (100, 1030, 2400, 1130) |
| J6 | 74161 | No vertical lines in boundaries | p12 (100, 1130, 2400, 1230) |
| J7 | 7404 | Multiple R-cars vertically | p12 (100, 1235, 2400, 1335) |
| J8 | 7400 | Missing R-cars | p12 (100, 1335, 2400, 1435) |
| J9 | 7410 | Track motion fast in low shift | p12 (100, 1435, 2400, 1535) |
| J10 | 7400 | No score and timer display | p12 (100, 1540, 2400, 1640) |
| J11 | 7430 | No score and timer display (window only) | p12 (100, 1640, 2400, 1740) |
| J12 | 7408 | No game over - extended play lite stays on | p12 (100, 1750, 2400, 1850) |
| K1 | 7486 | No C-car - no boundaries - no R-cars | p12 (100, 1905, 2400, 2005) |
| K2 | 7474 | No video | p12 (100, 2000, 2400, 2100) |
| K3 | 7410 | Video rolls vertically | p12 (100, 2105, 2400, 2205) |
| K4 | 7404 | Distorted score and timer display - no C-car - no boundaries - no track | p12 (100, 2205, 2400, 2355) |
| K5 | 7420 | No score and timer display - no track - missing R-cars | p12 (100, 2355, 2400, 2505) |
| K6 | 7425 | Multiple C-cars vertically. | p12 (100, 2505, 2400, 2605) |
| K7 | 7474 | Distorted video | p12 (100, 2610, 2400, 2710) |
| K8 | 7400 | Multiple R-cars vertically | p12 (100, 2710, 2400, 2810) |
| K9 | 7410 | Missing boundary lines | p12 (100, 2810, 2400, 2910) |
| K10 | 7402 | No score and timer display (windows only) | p13 (100, 590, 2400, 690) |
| K11 | 7404 | No score and timer display - distorted boundaries - no credit lite | p13 (100, 690, 2400, 840) |
| L1 | 7493 | No C-car | p13 (100, 890, 2400, 990) |
| L2 | 7420 | No C-car | p13 (100, 995, 2400, 1095) |
| L3 | 7400 | Distorted R-cars - C-car body missing | p13 (100, 1095, 2400, 1195) |
| L5 | 74107 | Boundaries full length of screen | p13 (100, 1195, 2400, 1295) |
| L6 | 7400 | No boundaries - no track | p13 (100, 1295, 2400, 1395) |
| L7 | 7493 | Distorted score and timer display - no C-car - rolls vertically | p13 (100, 1395, 2400, 1545) |
| L8 | 7493 | Video rolls vertically - no track - no score and timer display | p13 (100, 1550, 2400, 1700) |
| L9 | 74107 | Missing score and timer display - missing R-cars | p13 (100, 1700, 2400, 1850) |
| L10 | 7400 | Missing score and timer display | p13 (100, 1850, 2400, 1950) |
| L11 | 74154 | R-car program | p13 (100, 1950, 2400, 2050) |
| M1 | 7404 | No C-car - double boundaries on right side | p13 (100, 2100, 2400, 2200) |
| M2 | 555 | No C-car | p13 (100, 2200, 2400, 2300) |
| M3 | 74150 | No C-car (windows only) | p13 (100, 2305, 2400, 2405) |
| M5 | 7400 | Distorted video | p13 (100, 2405, 2400, 2505) |
| M6 | 7430 | No video | p13 (100, 2505, 2400, 2605) |
| M7 | 7493 | No video | p13 (100, 2605, 2400, 2705) |
| M8 | 7493 | No video | p13 (100, 2705, 2400, 2805) |
| M9 | 555 | No warning lite | p14 (100, 590, 2400, 690) |
| M10 | 555 | Timer fails to start | p14 (100, 695, 2400, 795) |
| M11 | 555 | No R-car program | p14 (100, 795, 2400, 895) |
| M12 | 7493 | No R-car program | p14 (100, 895, 2400, 995) |
