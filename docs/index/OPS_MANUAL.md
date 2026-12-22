# Wheels operations manual: summary

Read on 5-6 November 2026 from `schematics/wheels/wheels-ops-p01.png`
.. `p14.png` (300 dpi, 2550x3300 portrait; p06 is 3300x2550). Every fact
gives its page and crop box `(x0,y0,x1,y1)` in that page image. Quoted
text is verbatim, including the manual's own errors. p06 (layout) and the
p08-p14 tables are in `BOARD_LAYOUT.md` / `board.json`.

Several pages carry a "GOLD MINE / PERU MALL / ROUTE 51 AT WENZEL ROAD /
PERU, ILLINOIS 61354" dealer stamp (p01, p03, p04, ghost on p05). It is not
manual content.

## p01: "GENERAL INSTRUCTIONS FOR 'WHEELS'"

| Topic | Text / value | Box (p01) |
|---|---|---|
| Installation | "Fasten four provided leg levelers to bottom of cabinet." Power switch "located on the lower back wall of the cabinet. Plug into A.C. only, 115 volts, 60 cycles." | (100,380,2450,700) |
| Extended play adjustment switch | "Located on Logic Unit (PC 591-901) and is adjustable from 200 to 800 points." Instructions in back box area. | (100,750,2450,980) |
| Coin control adjustments | On Logic Unit (PC 591-901); "may be set at one coin per play, two coins per play, and two plays per coin." | (100,1050,2450,1300) |
| Game time pot | On Logic Unit (PC 591-901); "may be increased by rotating pot as indicated by instructions in back box area." | (100,1350,2450,1560) |
| Tachometer adjustment pot | On Logic Unit (PC 591-901); "should be adjusted to 8000 RPM in low gear." | (100,1600,2450,1860) |
| High gear speed adjustment pot | On Logic Unit (PC 591-901); "may be adjusted to desired high speed by rotating pot". | (100,1920,2450,2170) |
| Volume control pot | On Logic Unit (PC 591-901); may be increased by rotating pot. | (100,2220,2450,2430) |
| Voltage control pot | "Located on Power Supply (PC 591-905). This voltage is pre-set at the factory and should not be tampered with. In the event the Power Supply must be changed, adjust voltage to 5.1V". | (100,2470,2450,2840) |
| Footer | "MIDWAY MFG. CO." | (700,3020,1800,3110) |

Note: p01 calls the logic board "PC 591-901"; the troubleshooting tables
(p08-p14) and p07 call it "591-903". p03's sketch reads "P.C. 591-90:3"
(last digit apparently overwritten, 1 or 3; uncertain), box (1500,540,1810,600).

## p02 and p03: "ADJUSTMENT INSTRUCTIONS"

p03 is a second copy of p02 with the same text, except: the board sketch is
labelled "P.C. 591-90:3" instead of "P.C. 591-901", and the game-time NOTE
line is missing from p03.

Pot directions (p02 box (0,150,1250,960); p03 box (0,250,1250,1050)):

- "IMPORTANT: Clockwise is defined as the direction viewed from the pot face."
- "A. Volume: To increase, rotate pot clockwise."
- "B. Tachometer: Should be set at 8000 RPM in low gear. To increase, rotate clockwise."
- "C. High Gear Speed: To increase speed, rotate counter-clockwise."
- "D. Game Time: To increase game time, rotate counter-clockwise."

**Game time.** p02 only: "NOTE: 1 minute and 15 seconds recommended time for
400 score extended play." Box (40,1030,2450,1100). The manual gives no
other game-time figure. (p14 lists "Game ends when timer reaches 100" as a
fault symptom, cured by changing the 74107 at E-10, so it is not a setting.)

Board sketch "P.C. 591-901 LOGIC UNIT" (p02 box (1380,240,2420,1020)):
pots A and B on the left edge, C at the top, D bottom right; an 8-switch DIP
block labelled "7 5 3 1" above and "8 6 4 2" below, "OFF" up / "ON" down;
jumper pads 1..9 with 1-3 and 4-6 drawn solid, 8-7 dashed, 9-7 solid, pads
2 and 5 unconnected; the sketch is marked with row "E" and columns "8", "9"
(matching the hand jumper notes at E8/E9 on the p06 layout).

**Coin settings** (p02 box (100,1280,2400,1500); p03 box (100,1320,2400,1570)):

| Setting | Jumpers |
|---|---|
| "1 Coin per Play" | "1 to 3 .. 4 to 6 .. 7 to 9" |
| "2 Play per Coin" | "1 to 3 .. 4 to 5 .. 7 to 9" |

No jumper setting is given for "two coins per play" although p01 lists it.

**Extended play** (p02 box (100,1560,2400,1860); p03 box (100,1640,2400,1930)):

| Switch | Threshold |
|---|---|
| "SW 2 ON" | 200 |
| "SW 3 ON" | 300 |
| "SW 4 ON" | 400 |
| "SW 5 ON" | 500 |
| "SW 6 ON" | 600 |
| "SW 7 ON" | 700 |
| "SW 8 ON" | 800 |
| "SW 1 OPEN" | (no value given; meaning not stated) |

**Power supply wiring** (p02 box (800,2050,1700,2950)), "P.C. 591-905 POWER
SUPPLY", pot "A". Top terminals (wire colour / label): R-W "12 V. PULS.",
Y-R "12 V.DC.", ORNG. "5 V. REG.", BL-B (no label), BR-Y "5 V. DECOUP.",
YEL "5 V. GRND.", B-Y "16 V. REG.", G-Y "12 V. D.C.", one unlabelled.
Bottom terminals: O-B "12 V.", BL-R "12 V.", RED (no label), GRAY "C. TAP",
BLK "10 V.", WHT "10 V.", G-B "16V.", BL-W "C".

Fuses (p02 box (1850,1880,2550,2950)), printed with hand-written notes:

| Fuse | Hand note |
|---|---|
| LINE VOLTS 2 AMP SLO-BLO | — |
| 16 VOLTS 1 AMP SLO-BLO | "CRASH AUDIO" |
| 12 VOLTS 2 AMP | "LAMPS & AUDIO" |
| 10 VOLTS 4 AMP SLO-BLO (two fuses, bracketed) | "LOGIC" |
| 12 VOLTS 2 AMP | "LAMPS & AUDIO" |

Voltage (p02 box (100,2950,2400,3200); same on p03 box (100,3020,2400,3250)):
"A. Voltage Control: To increase voltage, rotate counter-clockwise."
"Voltage at logic PC 588-910 should be 5VDC (pins #1 and #24)." (p03 prints
"588-9.10". The board number 588-910 does not match 591-901/903 elsewhere;
reproduced as printed.)

## p04-p05: "CHIP NUMBER / FUNCTION" list

A generic list, not tied to positions. Verbatim, including its errors
(for example 7408 "Nand", 7474 "J-K", 7486 "Or-gate", 7489 "Random only memory").

p04 (row y-centres; each row box is (200,y-50,2450,y+50)):

| Chip | Function | y |
|---|---|---|
| 7400 | Quad two input Nand gate | 595 |
| 7402 | Quad two input Nor gate | 700 |
| 7404 | Hex inverter | 800 |
| 7406 | Hex inverter 30V | 900 |
| 7408 | Quad two input Nand gate | 1000 |
| 7410 | Triple Nand gate | 1105 |
| 7413 | Dual Nand schmitt trigger | 1205 |
| 7416 | Hex inverter | 1310 |
| 7420 | Dual input Nand gate | 1410 |
| 7425 | Dual four input Nor gate with strobe | 1510 |
| 7427 | Postiive Nor gate | 1615 |
| 7430 | Eight input Or gate | 1720 |
| 7432 | Quad two input Or gate | 1820 |
| 7437 | Quad input positive Nand buffers | 1920 |
| 7442 | BCD to decimal | 2025 |
| 7445 | BCD to decoder | 2125 |
| 7448 | BDD to seven segment decoder | 2230 |
| 7450 | Expandable dual two input and/or inverter gate | 2330 |
| 7451 | Dual two input and/or inverter gate | 2480 |
| 7454 | Four wide and/or invert gate | 2585 |
| 7474 | J-K flip flop | 2690 |
| 7483 | A four-bit binary full adder | 2790 |

p05 ("Page No. 2"):

| Chip | Function | y |
|---|---|---|
| 7485 | Four bit magnitude comparators | 455 |
| 7486 | Four input Or-gate | 555 |
| 7489 | Random only memory (RAM) | 660 |
| 7490 | Decade counter | 760 |
| 7493 | Four bit binary counter | 860 |
| 74107 | Dual J-K flip flop | 965 |
| 74H21 | Dual four input positive and gate | 1065 |
| 74S112 | Dual J-K negative trigger flip flop | 1170 |
| 74150 | 16 to 1 line data selector and multi-plexer | 1270 |
| 74151 | Data selector and multi-plexers | 1370 |
| 74153 | Dual 4 to 1 data selector multi-plexer 1-16 decoder | 1475 |
| 74154 | 1-16 decoder | 1630 |
| 74155 | Four wide and/or invert gate | 1730 |
| 74157 | Quad two line, one line data selector multi-plexers | 1830 |
| 74161 | Binary counter (9616) | 1985 |
| 74166 | Eight bit shift registers | 2085 |
| 74174 | Hex quad D type flip flop with clear | 2190 |
| 74181 | High speed arithmetic logic | 2290 |
| **74188** | **Read only memory (ROM) pre-programmed** | 2390 |
| 74193 | Four bit counter | 2495 |
| 74194 | Four bit bi-directional shift register | 2595 |
| 9312 | 8 input mili-plexer | 2695 |
| 9316 | Binary counter (74161) | 2800 |
| 9322 | Quad two input multi-plexer | 2900 |
| 9602 | Dual one shot | 3005 |

**ROM/PROM:** 74188 (and the 7489 RAM) appear only in this generic list.
The list gives no position or use, and neither part appears on the
Wheels layout (p06) or in the troubleshooting tables (p08-p14). The list
also names many parts not on this board (7413, 7416, 7432, 7437, 7442,
7451, 7454, 7483, 7485, 7489, 74H21, 74S112, 74155, 74157, 74166, 74174,
74181, 74193, 74194, 9312, 9316, 9322, 9602); it is apparently a shared
Midway list. Conversely 74192, 3900, 4016, 555, 741 and LM380, which are
on the board, are not in the list.

## p07: anti-static modification

Heading "W H E E L S & R A C E R"; "Instructions for anti-static change PC
591-903 (refer to diagram)". Box (150,330,2450,600). Steps, verbatim
(box (150,640,2450,1990)):

1. "Solder a 1K resistor from D-9, pin 1, to 5 VCC."
2. "Solder a .001 capacitor from E-9, pin 4, to ground."
3. "Solder a jumper wire from D-9, pin 2, to E-8, pin 5."
4. "Solder a jumper wire from D-9, pin 3, to 470 ohm resistor near K-1. The resistor end with jumper is lifted from printed circuit board."
5. "Lift C-9, pins 10 and 11, from printed circuit board (eliminate)."
6. "Solder a jumper wire from D-9, pin 4, to printed circuit board C-9, pin 11."
7. "Solder a jumper wire from D-9, pin 5, to E-9, pin 1."
8. "Solder a jumper wire from D-9, pin 6, to printed circuit board C-9, pin 10"
9. "Check out game electrically and for static."

The "diagram" is the hand-drawn mod on the p06 layout (D9 drawn with
splayed leads; see `BOARD_LAYOUT.md`). Whether D-9 here is the existing
D9 7400 (whose table entry is "No score display - no timer display") or an
added chip is not stated; unresolved.

## p14: notes after the table

Box (100,1100,2450,2160) on p14:

- "NOTE: Crystal missing or defective crystal will cause a no video condition (14.318 MHZ)." Box (250,1140,2350,1230).
- "4016 are C-mos chips and should be handled with care. (Static electricity can damage)." Box (450,1280,2200,1380).
- "Game ends when timer reaches 100 - 1. Change 74107 IC E-10 (use Fairchild or T.I.)." Box (250,1470,2050,1640).
- "Distorted Video - 1. Adjust power supply voltage (4.9V to 5.1V). 2. Check vertical hold and horizontal adjustments." Box (250,1670,2100,1940). (The "4.9V" has a stray mark: "4'.9V".)
- "Credit lite fails to stay on - 1. Remove coin switch capacitors (two)." Box (250,1970,1800,2140).
- Footer "AD/r 5/23/75". Box (230,3060,480,3180).
