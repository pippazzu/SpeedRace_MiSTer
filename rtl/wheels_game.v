// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels (1975) for MiSTer: the game top, the whole board.
//
// The eleven sheet modules wired by their drawn names. Each module is one sheet (rtl/wheels_*.v, checked
// against the reference generated from its netlist); this module only
// joins them. A wire keeps the name its driving sheet gives it, so
// F6_pin10_RCAR here is the same wire as R CAR on sheets 2 and 6.
//
// Joins the drawing does not settle. Each is a parameter; the default is
// the choice recorded in docs/GAME_TOP.md, and the other values keep the alternatives.
// Defaults marked NOT ORIGINAL CIRCUITRY are stand-ins for wires whose far
// end is not on the scans.
//   - Sheet 4's CRY 1, CRY 2, CRY 3 and the input printed CRY 4 are sheet
//     3's four outputs cut off at the scan edge (D3.8, D5.12, D5.6, D5.8):
//     decision 6 of 19 November 2026. CRY_FROM_BANDS = 1 takes the drawn
//     labels instead (sheet 3's bands CRY 1-3; the input printed CRY 4 low).
//   - Sheet 4's TR (glyph R or H, sheet 4 U4): sheet 2's TH (TR_IS_TH = 1),
//     the review's reading; 0 ties TR high (not original circuitry).
//   - Sheet 9's F12 pin 9 (label read /START, sheet 9 U1): sheet 11's
//     /ST XPLY (START_IS_STXPLY = 1); 0 joins it to /START as printed.
//   - Sheet 3's D (sheet 3 U4, U8): sheet 4's D1 (E4.6), settled 24
//     November 2026; no longer a choice. The label is one glyph with no
//     digit to read, crop
//     (960,820,1160,920) of wheels-sch-p03.png, but sheet 4 draws four
//     frame lines and D2, D3 (sheet 3) and D4 (sheet 6) have their
//     readers, while D1 is drawn going out with no reader on any sheet and
//     sheet 3's D comes in with no driver (docs/NETS.md). Behaviour agrees:
//     the Speed Race DVD's R cars step sideways 1 frame in 4, which only
//     D1 gives, and never 4 frames on and 4 off, which D4 (the join until
//     then) gave car 2 (docs/SPEED_RACE.md, "The R cars' sideways steps").
//   - Sheet 8's D (sheet 8 U7): held high (CCAR_D = 0), NOT ORIGINAL
//     CIRCUITRY. As a frame-counter line the player's car would blink;
//     CCAR_D = 1 joins it to sheet 3's D.
//   - Sheet 8's K6 inputs (sheet 8 U4, cut off): 32(H), /64(H), 128(H) and
//     /256(H), a 32-pixel window at H counts 320-351 (CCAR_H_STANDIN = 2):
//     NOT ORIGINAL CIRCUITRY. The horizontal place of the player's car is
//     not on the scans. The window is placed from two photos of a real
//     Wheels screen and the Speed Race DVD capture, which put the car's
//     front at H 317-321 and about H 314 (docs/SPEED_RACE.md, 22 November
//     2026). CCAR_H_STANDIN = 1 is the earlier stand-in, H 256-287 (32(H),
//     64(H), 128(H), /256(H)), the middle of the unblanked line.
//   - Sheet 2's K7 output into the hay-bale gate (sheet 2 U14): /Q
//     (HAYBALE_K7_QN = 1), 2-line marks as in the same photos; 0 takes Q
//     as the netlist draws it (6-line marks). Evidence of behaviour, not a
//     reading of the scan.
//   - Sheet 3's `10` (U8): held low (NET10_SRC = 0), so the latch that
//     stops car 1 never holds: NOT ORIGINAL CIRCUITRY. NET10_SRC = 1 joins
//     it to sheet 5's output "20" (J9.6, group 5, car 1's program; sheet 5
//     U6), whose glyphs differ.
//   - Sheet 6's TRIPP (U2): /IGNTN (TRIPP_IS_IGNTN = 1), so no score
//     outside a game; 0 holds it low.
//   - Sheet 7's L9 pin 10 (U9): /H RST, now in its netlist (22 November
//     2026, with the H/V re-lettering of sheet 7's bottom row, U5).
//   - Sheet 2's K1 pin 2 (U6, one blot): sheet 6's S6OUTL, F3.13 (TP94,
//     "Pulses HI and LO during crash"; its label is one blot too, sheet 6
//     U9), K1_PIN2 = 2 since 23 November 2026: the crash flash. Not a
//     reading: the only unlabelled output that is low outside a crash, so
//     K1 passes the video unchanged in play, and inverts it while B2's
//     pulse is on and D4 is low (twice in 0.25 s). K1_PIN2 = 0 holds it
//     low (no flash), 1 high: both NOT ORIGINAL CIRCUITRY.
//   - Sheet 9's L9 clock (pin 12; label read CAMTN, second letter A or R,
//     sheet 9 U10, crop (3100,795,3210,840) of wheels-sch-p09.png): sheet
//     2's CRMTN, B4.6 (L9_CLK_CRMTN = 1, since 24 November 2026). The glyph is one blot, unreadable either way. As CAMTN,
//     L9 (a 74107, falling edge) is set when the car first stops, that is
//     at the first crash, and the time stands at 120 until then (seen on
//     the MiSTer, 24 November 2026). As CRMTN, the complement of CAMTN, L9
//     is set when the car first moves, and CRMTN (sheet 2 U8) gets the
//     reader no sheet had. L9_CLK_CRMTN = 0 takes CAMTN.
//
// The operator's settings are inputs: the extended play
// switch B12 (dip) and the three jumpers of sheet 9. Wheels.sv sets them
// from the OSD; its defaults are position 4 (400 points, the ops manual's
// recommendation with a 75 s game) and the manual's "1 Coin per Play".
//
// The controls stand for the cabinet of sheet 11 (edge connector): the
// coin and start switches (active high here, inverted to the board's /COIN
// and /START), the tilt switch, the accelerator pot (0 released, 255
// floored), the steering pot (0-255 across its 25K) and the two-position
// shifter (gear_high: HI SHFT high, LO SHFT low; sheet 10 U11). The
// steering pot becomes M2's time (sheet 8): ln 3 x (R + 540 ohm) x 0.33 MF
// in pixels of 139.68 ns, 1 402 + 254.47 x steer.
//
// The picture: VIDEO_LEVEL of sheet 2 (the resistor mix) as a brightness,
// from the black level (sync resistor only, 164) to 255, lifted by a
// power of 0.45 unless linear_levels = 1. That scaling is a
// display choice, not a board wire. It is shown in shades of green (the
// real cabinet's picture is green: docs/GAME_TOP.md;
// the shade is a stand-in, NOT ORIGINAL CIRCUITRY), or as grey with
// grey_picture = 1. test_pattern = 1 shows the placeholder pattern
// wheels_testpat.v (NOT ORIGINAL CIRCUITRY) instead.
//
// Speed Race (speedrace = 1, 23 November 2026: Speed Race is a second
// MRA of this RBF). NOT ORIGINAL CIRCUITRY: no Speed Race circuitry has
// been read. The board stays Wheels, with these stand-ins for the
// differences measured in docs/SPEED_RACE.md: the course fills the line
// (no dark strip), sheet 7's digits are off, the score and a 16-LED time
// ring are drawn over the picture (wheels_srpanel.v), a coin starts the
// game, the pedal is a switch (gas >= 128) and the gear stays low (Speed
// Race has no shifter; its top speed, 8 pixels a frame, is near Wheels'
// low gear, 7.5). docs/SPEED_RACE.md, "The Speed Race MRA".
//
// Sheet 6's sound is in wheels_motor, wheels_crash and wheels_sndmix. No
// SDRAM and no ROM: the board has no PROM.
//
// The framework glue (the MiSTer emu module, Wheels.sv) sits above this
// module and is the only part that knows about the framework.
//
// Wire names: docs/NET_NAMES.md (each wire is named by its ends on the
// drawing). The ports of this module are for the framework, active high.
//
// The one chip list of the board, by board position (row letter, then
// column); the board has 124 chips. The types are the part numbers printed
// on the sheets, checked against the drawn pin numbers and the board
// layout (docs/trace/SHEET_NN_TRACE.md); a gate type that is only inferred
// from its symbol and pins says so in its note. The list is generated from
// the netlists' chip and note lines (docs/trace/SHEET_NN.net): change a
// note there and run python scripts/ic_count.py.
//
// ---- chip list: begin ----
// A1   LM380     sheet 6: sheet 6: LM380 audio amplifier (layout prints 380); - in 6, + in 2 (glyphs U10), out 8, V+ 14 from +12; ground bracket [3,4,5,10,11,12]; MINIMUM OF 3 SQ. IN. HEAT SINK AREA
// A2   555       sheet 10: MAX SPEEDS OF C CAR, DSPED1 (one-shot from /VRST)
// A3   555       sheet 9: coin one-shot
// A4   7410      sheet 2: one gate (1,2,13 -> 12): the speed bar; sheet 3: one (3,4,5 -> 6): boundary pulse latch; printed like A1; sheet 6: sheet 6: one gate (9,10,11 -> 8): crash coincidence of R CAR, C CAR and CRSHEN; TP92
// A5   74161     sheet 3: R car 1 vertical counter, high half
// A6   74161     sheet 3: R car 2 vertical counter, high half
// A7   74161     sheet 3: R car 3 vertical counter, high half
// A8   7400      sheet 3: all four gates (car 1 and 2 boundaries, latch, window 2)
// A9   7400      sheet 3: all four gates (car 3 boundaries and direction latch)
// A10  74151     sheet 7: score/time multiplexer, digit bit 3 (MSB, TP112); pin numbers by position (digits blurred)
// A11  7490      sheet 7: score hundreds; outputs SA-SD (score MSD); designator hidden by wires, A11 from the layout
// A12  7445      sheet 11: BCD-to-decimal on the score hundreds digit (SA-SD); outputs 2-7 to DIP positions 2-7; outputs 0, 1, 8, 9 not drawn
// B1   741       sheet 6: sheet 6: 741 as a follower (6 -> 2) in a Sallen-Key low-pass; +12 on 7, -12 on 4
// B2   555       sheet 6: sheet 6: crash one-shot (82K, 3.3 MF, 1N914 on 7), triggered by A4.8
// B3   7406      sheet 9: lamp drivers; the print reads 04 or 06, 7406 by the layout and table
// B4   7400      sheet 2: three gates: the C car in motion latch, the speed pulse TH; sheet 4: the fourth (9,10 -> 8): D3
// B5   74161     sheet 3: R car 1 vertical counter, low half; pin digits taken from B7 (sheet 3 trace U1)
// B6   74161     sheet 3: R car 2 vertical counter, low half; pin digits taken from B7 (sheet 3 trace U1)
// B7   74161     sheet 3: R car 3 vertical counter, low half
// B8   7400      sheet 3: all four gates (car 1 and 2 boundaries and directions)
// B9   7474      sheet 3: both halves (car 1 and 2 directions); the second printed like A9
// B10  74151     sheet 7: score/time multiplexer, digit bit 2 (TP111); printed 810
// B11  7490      sheet 7: score tens; designator hidden by wires, B11 from the layout
// C1   3900      sheet 6: sheet 6: LM3900; uses amplifiers b (2,3 -> 4: comparator), c (13,8 -> 9: integrator), d (12,11 -> 10: relaxation oscillator): the motor sound; sheet 10: LM3900; uses amplifier a (1,6 -> 5): the speed voltage
// C2   4016      sheet 6: sheet 6: CD4016; uses switches c (8-9, control 6) and d (11-10, control 12 = BDSHFT); sheet 10: CD4016; uses switch b (4-3, control 5): CASTOP pull-down
// C3   74107     sheet 1: one half (pins 5, 8-11); sheet 2: the other (C car stop)
// C4   7493      sheet 4: frame counter (D1-D4)
// C5   7400      sheet 3: all four gates (car 1 load and bars)
// C6   7400      sheet 3: all four gates (car 2 load and bars)
// C7   7400      sheet 3: all four gates (car 3 load and bars)
// C8   74153     sheet 3: R car speed selector (time counter bits, D2, D3, D)
// C9   7404      sheet 1: three inverters (crystal oscillator); sheet 7: one inverter (13 -> 12): 32(V) into the strobe NOR; the second inverter drawn as C9 (9 -> 8) clashes with sheet 1: gate BI_INV; sheet 9: one (11 -> 10)
// C10  74151     sheet 7: score/time multiplexer, digit bit 1 (TP110)
// C11  7490      sheet 7: score units, clocked by GTSCR; QD is Z; layout reads 7450 or 7490, the sheet prints 7490
// C12  74107     sheet 7: one half (pins 6, 8-11): score-over-100 flag (TP108); sheet 11: section a (1,12,4,13 -> /Q 2): set when the hundreds digit becomes 2, /ADCAR1 (L@200); section b is on sheet 7
// D1   555       sheet 6: sheet 6: CRASH one-shot (120K, 10 MF, 1N914 on 7), triggered by E4.2
// D2   555       sheet 10: BAD SHIFT one-shot
// D3   7427      sheet 2: two gates (3,4,5 -> 6 and 1,2,13 -> 12); sheet 3: the third (9,10,11 -> 8): R car windows, output off the cut edge
// D4   7486      sheet 1: one gate (4,5 -> 6); sheet 4: the other three: wheel modulation C, car line decodes
// D5   7410      sheet 3: all three gates (R car bars), outputs off the cut edge
// D6   7404      sheet 3: the other three (1 -> 2, 3 -> 4, 13 -> 12); sheet 4: three inverters (5 -> 6, 9 -> 8, 11 -> 10)
// D7   7400      sheet 3: the other two (1,2 -> 3 and 4,5 -> 6): R car windows; sheet 4: two gates (9,10 -> 8 and 12,13 -> 11): R car matrix rows
// D8   7400      sheet 7: three gates (1,2 -> 3; 4,5 -> 6; 9,10 -> 8): leading-zero blanking to F10 RBI (TP97); the fourth gate (13,12 -> 11) is drawn here too but sheet 9 uses it: gate BLANK_OT; sheet 9: one gate (12,13 -> 11)
// D9   7400      sheet 7: one gate (9,10 -> 8): ?DG-STY window for F10 BI; printed like D3 or D9
// D10  74151     sheet 7: score/time multiplexer, digit bit 0 (LSB, TP109)
// D11  74192     sheet 7: time units, counts down on GTCNT, loads 0; QA is V, QB is W; carry pin 12 drawn on +5
// D12  74107     sheet 11: both sections: a (1,12,4,13 -> /Q 2) set at hundreds digit 3, b (8,9,11,10 -> Q 5) set at digit 4; Q 3 and /Q 6 not drawn
// E1   3900      sheet 10: LM3900; uses all four: crash enable, low shift, bad-shift edge
// E2   4016      sheet 10: CD4016; uses all four switches (shift and bad shift)
// E3   7425      sheet 2: one half (8-13): car video; two pins print like 13 (trace U4)
// E4   7404      sheet 1: one inverter (9 -> 8); sheet 2: three (3 -> 4, 11 -> 10, 13 -> 12); sheet 4: one (5 -> 6); sheet 6: sheet 6: one inverter (1 -> 2): B2's output inverted
// E5   74107     sheet 4: both halves (R car counter's extra bit; frame latch)
// E6   7420      sheet 4: both gates (R car matrix rows)
// E8   7474      sheet 9: coins per play
// E9   7474      sheet 9: games per coin
// E10  74107     sheet 7: one half (pins 1-4, 12, 13): time hundreds; Q is OT (time below 100), /Q is the hundreds digit; sheet 9: one half (pins 5, 6, 8-11)
// E11  74192     sheet 7: time tens, loads 2; carry pin 12 drawn on +5
// E12  7402      sheet 7: one gate (8,9 -> 10): game clock load from GMCKLD or TILT; sheet 11: gates a (2,3 -> 1) and b (6,5 -> 4): /ADCAR2 (L@300); gate c is on sheet 7; layout 7402, ops table p10 says 74192 (row 'E-12 74192 Fails to add extra R-car 300 score': type copied from the E-11 row above; this sheet supports 7402)
// F1   3900      sheet 6: sheet 6: LM3900; uses amplifiers a (1,6 -> 5: integrator) and d (12,11 -> 10: comparator): the score oscillator, TP95; sheet 10: LM3900; uses amplifiers b and c: DSPED2 comparator, slow oscillator
// F2   4016      sheet 6: sheet 6: CD4016; uses switches a (1-2, control 13) and b (4-3, control 5 = HI SHFT); sheet 10 uses c (U1, settled); sheet 10: CD4016; uses switch c (8-9, control 6): CASTOP (moved from a, 19 November 2026: U14)
// F3   7402      sheet 1: two gates (2,3 -> 1 and 5,6 -> 4); sheet 6: sheet 6: two gates (8,9 -> 10: GTSCR; 11,12 -> 13: TP94)
// F4   7400      sheet 2: three gates (4,5 -> 6; 9,10 -> 8; 12,13 -> 11): video drivers; sheet 6: sheet 6: one gate (1,2 -> 3): TP93
// F5   74161     sheet 4: R car counter, low half; Q pin digits unreadable (sheet 4 trace U1)
// F6   74150     sheet 4: R car picture selector (diode matrix)
// F8   7400      sheet 5: all four gates: group 1 latch and output (R5), group 2 latch lower half (R9)
// F9   7410      sheet 5: all three gates: group 1 set/reset (R5), group 2 reset (R9)
// F10  7448      sheet 7: 7-segment decoder for the score/time digits; pin 4 used as BI input; outputs named a-g
// F11  7427      sheet 7: two gates (3,4,5 -> 6: GMCKLD; 13,1,2 -> 12: multiplexer strobe, TP98); sheet 9: one gate (9,10,11 -> 8)
// F12  74107     sheet 9: extended play
// H1   74107     sheet 8: one half (pins 1-4, 12, 13): C car window end; printed like N1
// H2   7400      sheet 2: two (the boundary latch); sheet 8: one (4,5 -> 6); sheet 9: one gate (1,2 -> 3)
// H3   7402      sheet 2: two gates (8,9 -> 10 and 11,12 -> 13); printed like N3; sheet 5: one gate (2,3 -> 1): group 5 output NOR, RCR3; printed like N3
// H4   7420      sheet 2: one gate (9,10,12,13 -> 8): upper boundary; sheet 8: the other (C car gate); printed like N4
// H5   74161     sheet 4: R car counter, high half; printed like N5; Q pin digits unreadable (sheet 4 trace U1)
// H6   74154     sheet 4: R car column strobes R3 R5 R8 R9 R12; printed like N6
// H8   7400      sheet 5: all four gates: group 4 latch and output (R8), RCR812 combine
// H9   7410      sheet 5: all three gates: group 2 set (R9), group 4 set/reset (R8); printed like N9
// H10  7410      sheet 7: three gates: segment windows b, c, f (TP121, TP122, TP125); printed like N10
// H11  7410      sheet 4: one gate (1,2,13 -> 12): the R car counter's load; printed like N11; sheet 7: two gates (3,4,5 -> 6 and 9,11,10 -> 8): segment windows a, e (TP120, TP124); printed like N11
// H12  7400      sheet 5: two gates (1,2 -> 3 and 13,12 -> 11): matrix rows 4 and 2 gated by ADCR1/ADCR2 (L@200/L@300); printed like N12; sheet 9: two gates (4,5 -> 6 and 9,10 -> 8)
// J1   7400      sheet 8: two gates (1,2 -> 3 and 12,13 -> 11)
// J2   74107     sheet 8: both halves (C car start line)
// J3   74107
// J4   7425      sheet 2: the two boundary bars
// J5   74161     sheet 2: course counter, low half; pin digits unreadable (trace U2)
// J6   74161     sheet 2: course counter, high half; pin digits unreadable (trace U2)
// J7   7404      sheet 5: all six inverters: the five strobe inverters and HSYNC (11 -> 10)
// J8   7400      sheet 5: all four gates: group 2 latch upper half and output (R9), group 5 latch (R3)
// J9   7410      sheet 2: one gate (1,2,13 -> 12): the course counter's load; sheet 5: two gates (3,4,5 -> 6 and 9,10,11 -> 8): group 5 set/reset (R3); J9.6 also drives the output 20 (U6)
// J10  7400      sheet 7: three gates (9,10 -> 8: segment d; 2,1 -> 3: segment g; 13,12 -> 11: SCRVID output); sheet 9: one gate (4,5 -> 6)
// J11  7430      sheet 7: segment OR (TP127)
// J12  7408      sheet 9: two gates (4,5 -> 6 and 9,10 -> 8); drawn without bubbles, printed 7408
// K1   7486      sheet 2: one gate (1,2 -> 3); sheet 8: two (4,5 -> 6 and 9,10 -> 8)
// K2   7474      sheet 1: one half (pins 1-6)
// K3   7410      sheet 1: two gates (3,4,5 -> 6 and 9,10,11 -> 8); sheet 8: one (1,2,13 -> 12): wheels row
// K4   7404
// K5   7420      sheet 2: one gate (9,10,12,13 -> 8): lower boundary; sheet 5: one gate (1,2,4,5 -> 6): HRST and CRY4/5/6 trigger the program timer (TP75); CRY digits uncertain (U1)
// K6   7425      sheet 2: one half (1-6): hay bales; sheet 8: the other (8-13), printed "J4 or K6" (trace U5)
// K7   7474      sheet 1: one half (pins 1-6); sheet 2: the other (pins 8-13)
// K8   7400      sheet 5: all four gates: group 3 latch and output (R12), RCR59 combine
// K9   7410      sheet 5: two gates (3,4,5 -> 6 and 9,10,11 -> 8): group 3 set/reset (R12); section a is free here (sheet 2 U15)
// K10  7402      sheet 7: four gates: segment row and column decodes; input pin digits under blots (U15)
// K11  7404      sheet 5: two inverters (1 -> 2 and 3 -> 4): matrix rows 5 and 3; sheet 7: two inverters (11 -> 10: left column; 13 -> 12, printed 12 -> 12: output window); sheet 9: two inverters (5 -> 6 and 9 -> 8)
// L1   7493      sheet 8: C car line counter; pin digits unreadable (sheet 8 trace U6)
// L2   7420      sheet 8: both gates (V decodes)
// L3   7400      sheet 4: the fourth (9,10 -> 8); sheet 8: three gates (1,2 -> 3; 4,5 -> 6; 12,13 -> 11): matrix rows
// L5   74107     sheet 2: both halves (course window; course counter's extra bit)
// L6   7400      sheet 2: the other three gates; sheet 9: one gate (1,2 -> 3); printed like L8 on this sheet
// L7   7493
// L8   7493      sheet 1: designator digit blurred on sheet 1 (trace U7)
// L9   74107     sheet 7: one half (pins 6, 8-11): score video window, H 128-143 (U5, U9); sheet 9: one half (pins 1-4, 12, 13)
// L10  7400      sheet 7: three gates (1,2 -> 3; 4,5 -> 6; 12,13 -> 11): segment decodes and output window; sheet 9: one gate (9,10 -> 8)
// L11  74154     sheet 5: program decoder; outputs drive the 16 diode-matrix columns
// M1   7404      sheet 1: one inverter (5 -> 6); sheet 8: three (1 -> 2, 3 -> 4, 9 -> 8); printed like H1 on sheet 8
// M2   555       sheet 8: steering timer (C car vertical position)
// M3   74150     sheet 8: C car picture selector (diode matrix)
// M5   7400
// M6   7430
// M7   7493
// M8   7493
// M9   555       sheet 9: warning lamp oscillator
// M10  555       sheet 9: game time oscillator
// M11  555       sheet 5: program step timer, monostable about 0.1 s (TP76); 100K, 1 MF, 1N914 on pin 7
// M12  7493      sheet 5: program counter, free-running 4 bits; QA is ODD (TP77 note ambiguous, U8)
// -    7404      BI_INV: sheet 7: printed C9 (pins 9 -> 8), which sheet 1 uses; drives F10 BI (U3)
// -    7400      BLANK_OT: sheet 7: printed D8 (pins 13,12 -> 11), which sheet 9 uses for TLTSTR; OT and /128(V) for time zero blanking (U2)
// -    7410      HAYBALE: sheet 2: hay bales; printed K3 (pins 1,2,13 -> 12), which sheet 8 uses; K9a is the only free 7410 section (U15)
// ---- chip list: end ----
// ---- IC-type count (generated by scripts/ic_count.py; do not edit): begin ----
// 124 ICs, 28 types
// 7400   x23  A8 A9 B4 B8 C5 C6 C7 D7 D8 D9 F4 F8 H2 H8 H12 J1 J8 J10 K8 L3 L6 L10 M5
// 74107  x11  C3 C12 D12 E5 E10 F12 H1 J2 J3 L5 L9
// 74161  x10  A5 A6 A7 B5 B6 B7 F5 H5 J5 J6
// 555    x9   A2 A3 B2 D1 D2 M2 M9 M10 M11
// 7410   x9   A4 D5 F9 H9 H10 H11 J9 K3 K9
// 7404   x7   C9 D6 E4 J7 K4 K11 M1
// 7493   x7   C4 L1 L7 L8 M7 M8 M12
// 7474   x5   B9 E8 E9 K2 K7
// 7402   x4   E12 F3 H3 K10
// 7420   x4   E6 H4 K5 L2
// 74151  x4   A10 B10 C10 D10
// 3900   x3   C1 E1 F1
// 4016   x3   C2 E2 F2
// 7425   x3   E3 J4 K6
// 7490   x3   A11 B11 C11
// 7427   x2   D3 F11
// 7430   x2   J11 M6
// 7486   x2   D4 K1
// 74150  x2   F6 M3
// 74154  x2   H6 L11
// 74192  x2   D11 E11
// 741    x1   B1
// 7406   x1   B3
// 7408   x1   J12
// 7445   x1   A12
// 7448   x1   F10
// 74153  x1   C8
// LM380  x1   A1
// ---- IC-type count: end ----
module wheels_game #(
    parameter       CRY_FROM_BANDS  = 0,
    parameter       TR_IS_TH        = 1,
    parameter       START_IS_STXPLY = 1,
    parameter       CCAR_D          = 0,     // 0: high (stand-in), 1: sheet 3's D
    parameter integer CCAR_H_STANDIN = 2,    // 2: H 320-351 (photos), 1: H 256-287; no reading exists
    parameter       HAYBALE_K7_QN   = 1,     // 1: K7 /Q (photos), 0: K7 Q as drawn (U14)
    parameter       NET10_SRC       = 0,     // 0: low (stand-in), 1: sheet 5's "20"
    parameter       TRIPP_IS_IGNTN  = 1,
    parameter integer K1_PIN2       = 2,     // 2: S6OUTL (crash flash), 0: low, 1: high
    parameter       L9_CLK_CRMTN    = 1,     // 1: sheet 9's L9 clock is CRMTN (U10), 0: CAMTN
    // The GAME TIME pot on the OSD's "Default": 140K, 70 s of game time; 0
    // gives sheet 9's 250K (117.9 s)
    parameter integer GT_DEFAULT_OHMS = 140000,
    // The green picture (display choice, NOT ORIGINAL CIRCUITRY): red and
    // blue as sixteenths of green. 5 and 10: a softer green that lights all
    // three guns (the pure green, 0 and 7, gave a
    // moire on the green sides of the road)
    parameter integer GREEN_R16     = 5,
    parameter integer GREEN_B16     = 10,
    // Speed Race stand-ins (NOT ORIGINAL CIRCUITRY, docs/SPEED_RACE.md)
    parameter integer SR_HALF_FRAMES = 27,   // half speed after moving off: 0.45 s (DVD)
    parameter integer SR_SLOW_FRAMES = 7,    // half speed after letting go (4 x faster, stand-in)
    parameter         SR_RCAR_RAMP   = 1,    // 1: R cars on their own ramp, moved one way; 0: the course's bar through the board's sheet 4
    // steps of the R cars' ramp table per frame (1: the DVD's own pace;
    // testbenches run it faster)
    parameter integer SR_RAMP_RATE   = 1,
    // Speed Race's score (11 December 2026, a video of a restored cabinet):
    // 1: one point per 64 pixels of course travelled, which is one per 8
    // frames at the top speed, 7.5 points a second, as the cabinet; 0: sheet
    // 6's score oscillator, as Wheels
    parameter         SR_SCORE_DIST  = 1,
    parameter integer SR_SCORE_PX    = 64,   // pixels of course per point (testbenches use fewer)
    parameter [3:0]   SR_WHEEL_GREY  = 4'd5  // the wheels' grey, of 15 (stand-in; 9 was the body's own level)
)(
    input        clk,        // 4 x crystal: 57.272727 MHz (docs/TIMING.md)
    // the cabinet (sheet 11's edge connector), active high
    input        coin,       // coin switch closed
    input        start,      // start button pressed
    input        tilt,       // tilt switch closed
    input  [7:0] gas,        // accelerator: 0 released, 255 floored
    input  [7:0] steer,      // steering pot: 0 to 255 across its 25K
    input        gear_high,  // shifter in high gear
    // the operator's settings on the board
    input  [8:1] dip,        // extended play switch B12, bit n = position n ON
    input        jp7_to_8,   // ACTIVE jumper on pad 8: two coins per play
    input        jp1_to_2,   // G.O. jumper on pad 2 (sheet 9 U4)
    input        jp4_to_5,   // CRDT jumper on pad 5: two plays per coin
    input        test_pattern,   // 1: placeholder pattern (not original circuitry)
    input        grey_picture,   // 1: grey picture; 0: shades of green (the cabinet)
    input        linear_levels,  // 1: the level scaled linearly; 0: lifted (see "video out")
    input  [1:0] brightness, // every level scaled: 0 = 75 % (default), 1 = 60 %, 2 = 90 %, 3 = 100 %
    input        speedrace,  // 1: Taito Speed Race stand-ins (NOT ORIGINAL CIRCUITRY, see above)
    input  [2:0] speed_pot,  // C CAR SPEED ADJ (sheet 10, 50K): 0 default, 1-7 10K-50K
    input  [2:0] time_pot,   // GAME TIME (sheet 9, 500K): 0 = 250K, 1-7 50K-500K
    input        champion,   // Speed Race's CHAMPION button (stand-in, see below)
    input        gear_osd,   // 1: show the gear as HI / LO (wheels_gearosd.v; Wheels only)
    input        flip,       // 1: picture turned 180 degrees for a CCW monitor (wheels_flip.v)
    // video
    output       pxl2_cen,   // twice the pixel rate: the crystal
    output       pxl_cen,    // the pixel: C3, the crystal divided by two
    output reg   HSync  = 1'b0,  // high in H sync
    output reg   VSync  = 1'b0,  // high in V sync
    output reg   HBlank = 1'b1,  // high in H blanking
    output reg   VBlank = 1'b1,  // high in V blanking
    output reg [3:0] red   = 4'd0,
    output reg [3:0] green = 4'd0,
    output reg [3:0] blue  = 4'd0,
    output signed [15:0] audio  // sheet 6's sound (wheels_motor, wheels_crash, wheels_sndmix)
);
    // Free-running, like the board's oscillator: there is no reset.
    wire cen_xtal;
    wheels_cen u_cen(.clk(clk),.cen_xtal(cen_xtal));

    /* verilator lint_off PINCONNECTEMPTY */

    // ---- sheet 1: raster timing (wheels_timing.v) -------------------------
    // The pixel is the crystal divided by two (C3), so the twice-pixel
    // enable is the crystal itself.
    wire       C3_pin5_CLK;
    wire [3:0] M8_pin12_9_8_11_H, M7_pin12_9_8_11_H;   // 1(H) ... 128(H)
    wire [3:0] L7_pin12_9_8_11_V, L8_pin12_9_8_11_V;   // 1(V) ... 128(V)
    wire       J3_pin5_256H, J3_pin6_256H_n, J3_pin3_256V;
    wire       K7_pin6_HRST, K7_pin5_HRST_n, M5_pin6_HBLNK, M5_pin8_HSYNC_n, K4_pin6_8H_n, K4_pin4_64H_n;
    wire       K4_pin2_2V_n, K4_pin12_4V_n, K4_pin10_64V_n, K4_pin8_128V_n, M1_pin6_8V_n;
    wire       K2_pin5_VRST_n, K2_pin6_VRST, F3_pin4_VBLNK_n, F3_pin1_VBLNK;
    wire       K3_pin8_VSYNC_n, E4_pin8_COMPSYNC_n;
    assign pxl2_cen = cen_xtal;
    wheels_timing u_timing(
        .clk(clk),.cen_xtal(cen_xtal),.pxl_cen(pxl_cen),.C3_pin5_CLK(C3_pin5_CLK),
        .M8_pin12_9_8_11_H(M8_pin12_9_8_11_H),
        .M7_pin12_9_8_11_H(M7_pin12_9_8_11_H),.J3_pin5_256H(J3_pin5_256H),
        .J3_pin6_256H_n(J3_pin6_256H_n),.K4_pin6_8H_n(K4_pin6_8H_n),.K4_pin4_64H_n(K4_pin4_64H_n),
        .K7_pin5_HRST_n(K7_pin5_HRST_n),.K7_pin6_HRST(K7_pin6_HRST),.M5_pin6_HBLNK(M5_pin6_HBLNK),
        .M5_pin8_HSYNC_n(M5_pin8_HSYNC_n),
        .L7_pin12_9_8_11_V(L7_pin12_9_8_11_V),
        .L8_pin12_9_8_11_V(L8_pin12_9_8_11_V),.J3_pin3_256V(J3_pin3_256V),
        .J3_pin2_256V_n(),.K4_pin2_2V_n(K4_pin2_2V_n),.K4_pin12_4V_n(K4_pin12_4V_n),
        .K4_pin10_64V_n(K4_pin10_64V_n),.K4_pin8_128V_n(K4_pin8_128V_n),
        .M1_pin6_8V_n(M1_pin6_8V_n),
        .K2_pin5_VRST_n(K2_pin5_VRST_n),.K2_pin6_VRST(K2_pin6_VRST),
        .F3_pin4_VBLNK_n(F3_pin4_VBLNK_n),.F3_pin1_VBLNK(F3_pin1_VBLNK),
        .K3_pin8_VSYNC_n(K3_pin8_VSYNC_n),
        .D4_pin6_COMPSYNC(),.E4_pin8_COMPSYNC_n(E4_pin8_COMPSYNC_n));
    // the count bits by their drawn names
    wire M8_pin12_1H  = M8_pin12_9_8_11_H[0], M8_pin9_2H   = M8_pin12_9_8_11_H[1];
    wire M8_pin8_4H   = M8_pin12_9_8_11_H[2], M8_pin11_8H  = M8_pin12_9_8_11_H[3];
    wire M7_pin12_16H = M7_pin12_9_8_11_H[0], M7_pin9_32H  = M7_pin12_9_8_11_H[1];
    wire M7_pin8_64H  = M7_pin12_9_8_11_H[2], M7_pin11_128H = M7_pin12_9_8_11_H[3];
    wire L7_pin12_1V  = L7_pin12_9_8_11_V[0], L7_pin9_2V   = L7_pin12_9_8_11_V[1];
    wire L7_pin8_4V   = L7_pin12_9_8_11_V[2], L7_pin11_8V  = L7_pin12_9_8_11_V[3];
    wire L8_pin12_16V = L8_pin12_9_8_11_V[0], L8_pin9_32V  = L8_pin12_9_8_11_V[1];
    wire L8_pin11_128V = L8_pin12_9_8_11_V[3];

    // ---- the cabinet (sheet 11's edge connector) ----------------------------
    wire EC5_COIN_n                  = ~coin;        // /COIN, edge pin 5
    // Speed Race (speedrace = 1, NOT ORIGINAL CIRCUITRY): the game starts
    // on the coin (sr_start, below), the gear stays low, the pedal is a
    // switch
    reg  sr_start = 1'b0;
    wire gear_in = gear_high & ~speedrace;
    wire [7:0] gas_in = speedrace ? {8{gas[7]}} : gas;
    wire EC4_R_START_START_n         = ~(start | sr_start); // /START, edge pin 4
    wire R_TILT_D_TILT_SCR_TILT_n    = ~tilt;        // /TILT rail
    wire EC15_R_HI_C_Z_HI_HISHFT     = gear_in;      // HI SHFT row high in high gear
    wire EC16_R_LO_R_E1_12_LO_LOSHFT = ~gear_in;     // LO SHFT row high in low gear
    // M2's time from the steering pot (see above): not a board wire
    wire [16:0] steer_x = {9'd0, steer} * 17'd254;
    wire [16:0] M2_PX   = 17'd1402 + steer_x + {9'd0, steer[7:1]};   // + 0.5 x steer

    // ---- the wires between the sheets, by their driving sheet ---------------
    // sheet 2
    wire C3_pin2_CASTOP, B4_pin3_CAMTN, B4_pin6_CRMTN, E4_pin4_TH, J4_pin6_CRSBR, J4_pin8_CRSBL;
    wire H2_pin8_DGSTY;
    wire [7:0] VIDEO_LEVEL;
    // sheet 3
    wire A5_pin15_CRY1, A6_pin15_CRY2, A7_pin15_CRY3;
    wire D3_pin8_D3_PIN8, D5_pin12_D5_PIN12, D5_pin6_D5_PIN6, D5_pin8_D5_PIN8;
    // sheet 4
    /* verilator lint_off UNUSEDSIGNAL */
    wire [3:0] C4_pin12_9_8_11;
    /* verilator lint_on UNUSEDSIGNAL */
    wire B4_pin8_D3, E4_pin6_D1, D4_pin8_C, F6_pin10_RCAR;
    wire F5_pin15_CRY4, H5_pin15_CRY5, E5_pin3_CRY6;
    wire H6_pin4_R3, H6_pin6_R5, H6_pin9_R8, H6_pin10_R9, H6_pin14_R12;
    wire C4_pin12_D2 = C4_pin12_9_8_11[0];
    wire C4_pin8_D4  = C4_pin12_9_8_11[2];
    // sheet 5
    /* verilator lint_off UNUSEDSIGNAL */
    wire [3:0] M12_pin12_9_8_11;
    /* verilator lint_on UNUSEDSIGNAL */
    wire K8_pin6_RCR59, H8_pin6_RCR812, H3_pin1_RCR3, J9_pin6_20;
    wire M12_pin12_ODD = M12_pin12_9_8_11[0];
    // sheet 6
    wire F3_pin10_GTSCR, D1_pin3_CRASH, E4_pin2_B2OUT_n;
    wire signed [31:0] B1_pin6, A1_pin6_crash;
    // sheet 7
    wire E10_pin3_OT, F11_pin6_GMCKLD, J10_pin11_SCRVID_n;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [3:0] D11_pin3_2_6_7, C11_pin12_9_8_11, A11_pin12_9_8_11;
    wire [3:0] E11_pin3_2_6_7, B11_pin12_9_8_11;    // B11 read by the Speed Race panel; E11 by none since 24 November 2026
    /* verilator lint_on UNUSEDSIGNAL */
    wire D11_pin3_V   = D11_pin3_2_6_7[0];
    wire D11_pin2_W   = D11_pin3_2_6_7[1];
    wire C11_pin11_Z  = C11_pin12_9_8_11[3];
    // sheet 8
    wire H2_pin6_CCAR;
    wire K3_pin12_ROWA_n;                    // row A: the wheels (read for Speed Race)
    wire E6_pin6_ROW1_n, E6_pin8_ROW2_n;     // sheet 4 rows 1, 2: the wheels (idem)
    // Speed Race's speed bar and motor (below)
    reg  sr_dsped2 = 1'b0;
    reg  sr_champ = 1'b0;                    // CHAMPION race chosen (below)
    wire sr_wheel;                           // a lit wheel pixel
    wire signed [15:0] rpm_motor;
    // sheet 9
    wire A3_pin3_COIN, JP7_ACTIVE, K11_pin8_TILT, E10_pin5_IGNTN, E10_pin6_IGNTN_n;
    wire D8_pin11_TLTSTR, H2_pin3_GTCNT;
    // sheet 10
    wire A2_pin3_DSPED1, F1_pin4_DSPED2, E1_pin5_CRSHEN, D2_pin3_BDSHFT;
    wire signed [15:0] C1_pin5_RPM;
    // sheet 11
    wire C12_pin2_ADCR1, E12_pin4_ADCR2;
    wire SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n;

    // ---- the joins the drawing does not settle (see above) -------------------
    wire cry1_in   = CRY_FROM_BANDS ? A5_pin15_CRY1 : D3_pin8_D3_PIN8;
    wire cry2_in   = CRY_FROM_BANDS ? A6_pin15_CRY2 : D5_pin12_D5_PIN12;
    wire cry3_in   = CRY_FROM_BANDS ? A7_pin15_CRY3 : D5_pin6_D5_PIN6;
    wire cry4_in   = CRY_FROM_BANDS ? 1'b0          : D5_pin8_D5_PIN8;
    wire sr_tr;                              // Speed Race: the R cars' own TR (below)
    wire sr_e5ck_n, sr_e5clr;                // Speed Race: sheet 4's E5b driven (below)
    wire sr_rmode = speedrace && SR_RCAR_RAMP;
    wire tr_in     = (speedrace && SR_RCAR_RAMP) ? sr_tr : TR_IS_TH ? E4_pin4_TH : 1'b1;
    wire f12_9_in  = START_IS_STXPLY
                   ? SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n
                   : EC4_R_START_START_n;
    wire F3_pin13_S6OUTL;
    wire k1_pin2   = (K1_PIN2 == 2) ? F3_pin13_S6OUTL : (K1_PIN2 != 0);
    wire ccar_d    = CCAR_D ? E4_pin6_D1 : 1'b1;
    wire net10     = NET10_SRC ? J9_pin6_20 : 1'b0;
    wire tripp     = TRIPP_IS_IGNTN ? E10_pin6_IGNTN_n : 1'b0;
    wire A4_pin12_SPEED;                  // sheet 2's speed bar, low on its lines
    wire L10_pin8_XPLY;                   // sheet 9's X PLY: extended play earned or on
    wire sr_gtscr;                        // Speed Race's score pulses (SR_SCORE_DIST)
    // K6's four inputs (stand-in): low together on H counts 320-351
    // (CCAR_H_STANDIN = 2) or 256-287 (1)
    wire k6_9  = M7_pin9_32H;
    wire k6_13 = (CCAR_H_STANDIN == 2) ? K4_pin4_64H_n : M7_pin8_64H;
    wire k6_10 = M7_pin11_128H;
    wire k6_12 = J3_pin6_256H_n;

    // ---- sheet 2: course, speed bar, video summation (wheels_course.v) ------
    wheels_course #(.HAYBALE_K7_QN(HAYBALE_K7_QN)) u_course(
        .clk(clk),.C3_pin5_CLK(C3_pin5_CLK),
        // Speed Race: L6 (9, 10 -> 8) held at 1, 1 keeps L5 set, so the
        // course fills the line (no dark strip); 32(H) and 128(H) have no
        // other load on sheet 2
        .M7_pin9_32H(M7_pin9_32H | speedrace),.M7_pin11_128H(M7_pin11_128H | speedrace),
        .K7_pin6_HRST(K7_pin6_HRST),.K2_pin5_VRST_n(K2_pin5_VRST_n),
        .L7_pin9_2V(L7_pin9_2V),.L7_pin8_4V(L7_pin8_4V),.L7_pin11_8V(L7_pin11_8V),
        .L8_pin12_16V(L8_pin12_16V),.L8_pin9_32V(L8_pin9_32V),.L8_pin11_128V(L8_pin11_128V),
        .K4_pin2_2V_n(K4_pin2_2V_n),.K4_pin12_4V_n(K4_pin12_4V_n),.M1_pin6_8V_n(M1_pin6_8V_n),
        .K4_pin10_64V_n(K4_pin10_64V_n),.K4_pin8_128V_n(K4_pin8_128V_n),
        .F3_pin1_VBLNK(F3_pin1_VBLNK),.M5_pin6_HBLNK(M5_pin6_HBLNK),
        .E4_pin8_COMPSYNC_n(E4_pin8_COMPSYNC_n),
        .A3_pin3_COIN(A3_pin3_COIN),.E10_pin6_IGNTN_n(E10_pin6_IGNTN_n),
        .A2_pin3_DSPED1(A2_pin3_DSPED1),.F1_pin4_DSPED2(speedrace ? sr_dsped2 : F1_pin4_DSPED2),
        .EC16_R_LO_R_E1_12_LO_LOSHFT(EC16_R_LO_R_E1_12_LO_LOSHFT),
        .H2_pin6_CCAR(H2_pin6_CCAR),.D1_pin3_CRASH(D1_pin3_CRASH),
        .F6_pin10_RCAR(F6_pin10_RCAR),.NET_K1_PIN2(k1_pin2),
        .J10_pin11_SCRVID_n(J10_pin11_SCRVID_n | speedrace),   // Speed Race: no digits
        .SR_MARKS(speedrace),                                   // Speed Race: marks on a dash
        .C3_pin2_CASTOP(C3_pin2_CASTOP),.A4_pin12_SPEED(A4_pin12_SPEED),.B4_pin3_CAMTN(B4_pin3_CAMTN),
        .B4_pin6_CRMTN(B4_pin6_CRMTN),.E4_pin4_TH(E4_pin4_TH),.J9_pin12_LOAD_n(),
        .J5_pin15_J5RCO(),.J6_pin15_J6RCO(),.J6_pin14_13_12_11(),.L5_pin2_WINDOW(),
        .J4_pin6_CRSBR(J4_pin6_CRSBR),.H4_pin8_UPPER_n(),.J4_pin8_CRSBL(J4_pin8_CRSBL),
        .K5_pin8_LOWER_n(),.H2_pin8_DGSTY(H2_pin8_DGSTY),.L6_pin11_COLUMNS_n(),
        .E4_pin12_R_VID_27K(),.F4_pin11_R_VID_22K(),.F4_pin6_R_VID_820(),
        .VIDEO_LEVEL(VIDEO_LEVEL));

    // ---- sheet 3: R car vertical position (wheels_rcar_v.v) ------------------
    wheels_rcar_v u_rcar_v(
        .clk(clk),.pxl_cen(pxl_cen),
        .M5_pin8_HSYNC_n(M5_pin8_HSYNC_n),.F3_pin4_VBLNK_n(F3_pin4_VBLNK_n),
        .J4_pin6_CRSBR(J4_pin6_CRSBR),.J4_pin8_CRSBL(J4_pin8_CRSBL),
        .C4_pin12_D2(C4_pin12_D2),.B4_pin8_D3(B4_pin8_D3),
        .C11_pin11_Z(C11_pin11_Z),.NET_10(net10),.NET_D(E4_pin6_D1),
        .D11_pin2_W(D11_pin2_W),.D11_pin3_V(D11_pin3_V),
        .H3_pin1_RCR3(H3_pin1_RCR3),.H8_pin6_RCR812(H8_pin6_RCR812),
        .K8_pin6_RCR59(K8_pin6_RCR59),
        .A5_pin15_CRY1(A5_pin15_CRY1),.A6_pin15_CRY2(A6_pin15_CRY2),
        .A7_pin15_CRY3(A7_pin15_CRY3),
        .C8_pin7_C8Y1(),.C8_pin9_C8Y2(),.A9_pin11_A9Q(),
        .B5_pin15_B5RCO(),.C5_pin8_LOAD1_n(),.B5_pin14_13_12_11(),
        .B6_pin15_B6RCO(),.C6_pin8_LOAD2_n(),.B6_pin14_13_12_11(),
        .B7_pin15_B7RCO(),.C7_pin8_LOAD3_n(),.B7_pin14_13_12_11(),
        .D6_pin4_WIN1(),.D6_pin12_WIN2(),.D6_pin2_WIN3(),
        .D3_pin8_D3_PIN8(D3_pin8_D3_PIN8),.D5_pin12_D5_PIN12(D5_pin12_D5_PIN12),
        .D5_pin6_D5_PIN6(D5_pin6_D5_PIN6),.D5_pin8_D5_PIN8(D5_pin8_D5_PIN8),
        .R_PU_A4_4_C_A8_3_A4_pin4(),.R_PU_A4_5_C_B8_3_A4_pin5(),
        .R_A4_6_C_C8_1_C8_pin1());

    // ---- sheet 4: R car horizontal position (wheels_rcar_h.v) ----------------
    wheels_rcar_h u_rcar_h(
        .clk(clk),.C3_pin5_CLK(C3_pin5_CLK),
        // Speed Race: E5b's clock (/V RST) and clear (1V, 2V) come from the
        // game top (below); Wheels: the board's wires
        .K2_pin6_VRST(K2_pin6_VRST),.K2_pin5_VRST_n(sr_rmode ? sr_e5ck_n : K2_pin5_VRST_n),
        .M8_pin12_1H(M8_pin12_1H),
        .L7_pin12_1V(sr_rmode ? sr_e5clr : L7_pin12_1V),.L7_pin9_2V(sr_rmode ? sr_e5clr : L7_pin9_2V),
        .A5_pin15_CRY1(cry1_in),.A6_pin15_CRY2(cry2_in),.A7_pin15_CRY3(cry3_in),
        .NET_TR(tr_in),.NET_CRY4IN(cry4_in),
        .C4_pin12_9_8_11(C4_pin12_9_8_11),.B4_pin8_D3(B4_pin8_D3),.E4_pin6_D1(E4_pin6_D1),
        .D4_pin8_C(D4_pin8_C),.D4_pin11_CRY2X4(),.D4_pin3_CRY3X4(),
        .D6_pin8_CRY2X4_n(),.D6_pin6_CRY3X4_n(),
        .F5_pin15_CRY4(F5_pin15_CRY4),.H5_pin15_CRY5(H5_pin15_CRY5),.E5_pin3_CRY6(E5_pin3_CRY6),
        .H11_pin12_LOAD_n(),.F5_pin14_13_12_11(),.H5_pin14_13_12_11(),
        .H6_pin4_R3(H6_pin4_R3),.H6_pin6_R5(H6_pin6_R5),.H6_pin9_R8(H6_pin9_R8),
        .H6_pin10_R9(H6_pin10_R9),.H6_pin14_R12(H6_pin14_R12),
        .E6_pin6_ROW1_n(E6_pin6_ROW1_n),.E6_pin8_ROW2_n(E6_pin8_ROW2_n),.D7_pin11_ROW3_n(),.D7_pin8_ROW4_n(),
        .F6_E(),.F6_pin10_RCAR(F6_pin10_RCAR));

    // ---- sheet 5: R car program (wheels_rcar_prog.v) -------------------------
    wheels_rcar_prog u_rcar_prog(
        .clk(clk),.pxl_cen(pxl_cen),
        .K7_pin6_HRST(K7_pin6_HRST),.M5_pin8_HSYNC_n(M5_pin8_HSYNC_n),
        .F5_pin15_CRY4(F5_pin15_CRY4),.H5_pin15_CRY5(H5_pin15_CRY5),.E5_pin3_CRY6(E5_pin3_CRY6),
        .H6_pin6_R5(H6_pin6_R5),.H6_pin10_R9(H6_pin10_R9),.H6_pin14_R12(H6_pin14_R12),
        .H6_pin9_R8(H6_pin9_R8),.H6_pin4_R3(H6_pin4_R3),
        // Speed Race's CHAMPION race forces both added-car lines on
        .C12_pin2_ADCR1(C12_pin2_ADCR1 & ~sr_champ),.E12_pin4_ADCR2(E12_pin4_ADCR2 & ~sr_champ),
        .M12_pin12_9_8_11(M12_pin12_9_8_11),.M11_pin3_M12_pin14(),.K5_pin6_M11_pin2(),
        .J7_pin10_HSYNC(),.K8_pin6_RCR59(K8_pin6_RCR59),.H8_pin6_RCR812(H8_pin6_RCR812),
        .H3_pin1_RCR3(H3_pin1_RCR3),.J9_pin6_20(J9_pin6_20),.L11_Y(),
        .RB_P1_D_P1_Y2_D_P1_Y9_D_P1_Y11_J9_pin3(),
        .RB_P2_D_P2_Y0_D_P2_Y2_D_P2_Y8_D_P2_Y15_H12_pin13(),
        .RB_P3_D_P3_Y1_D_P3_Y3_D_P3_Y5_D_P3_Y6_D_P3_Y11_D_P3_Y13_K11_pin3(),
        .RB_P4_D_P4_Y1_D_P4_Y2_D_P4_Y4_D_P4_Y5_D_P4_Y7_D_P4_Y9_D_P4_Y10_D_P4_Y12_D_P4_Y14_H12_pin2(),
        .RB_P5_D_P5_Y6_D_P5_Y11_D_P5_Y13_K11_pin1(),
        .M11_PIN6_HIGH());

    // ---- sheet 6: score count and crash timing (wheels_audio.v) --------------
    // In Speed Race sheet 7 takes its score pulses from the game top instead
    // of GTSCR (SR_SCORE_DIST, below)
    wheels_audio u_audio(
        .clk(clk),.pxl_cen(pxl_cen),
        .C1_pin5_RPM(C1_pin5_RPM),
        .EC15_R_HI_C_Z_HI_HISHFT(EC15_R_HI_C_Z_HI_HISHFT),
        .D2_pin3_BDSHFT(D2_pin3_BDSHFT),.E1_pin5_CRSHEN(E1_pin5_CRSHEN),
        .C3_pin2_CASTOP(C3_pin2_CASTOP),.C4_pin8_D4(C4_pin8_D4),
        .F6_pin10_RCAR(F6_pin10_RCAR),.H2_pin6_CCAR(H2_pin6_CCAR),.NET_TRIPP(tripp),
        .F1_pin10_SCOREOSC(),.F3_pin10_GTSCR(F3_pin10_GTSCR),.E4_pin2_B2OUT_n(E4_pin2_B2OUT_n),
        .D1_pin3_CRASH(D1_pin3_CRASH),.F4_pin3_S6OUTR(),.F3_pin13_S6OUTL(F3_pin13_S6OUTL),
        .B2_PIN6_HIGH(),.D1_PIN6_HIGH(),.F1_PIN5_V());

    // ---- sheet 6: the sound ---------------------------------------
    // The motor tone, the crash noise and the LM380 (wheels_motor.v,
    // wheels_crash.v, wheels_sndmix.v; docs/SHEET_06_SOUND.md). One model
    // step every 128 clk (447 443 Hz); the slowest module needs 60 clk. The
    // mixer takes the other two's outputs from the step before.
    reg [6:0] snd_div = 7'd0;
    always @(posedge clk) snd_div <= snd_div + 7'd1;
    wheels_motor u_motor(
        .clk(clk),.step(snd_div == 7'd0),.C1_pin5_RPM(rpm_motor),
        .C3_pin2_CASTOP(C3_pin2_CASTOP),.D2_pin3_BDSHFT(D2_pin3_BDSHFT),
        .C1_pin4(),.B1_pin6(B1_pin6));
    wheels_crash u_crash(
        .clk(clk),.step(snd_div == 7'd0),.B2_pin3(~E4_pin2_B2OUT_n),
        .A1_pin6_crash(A1_pin6_crash),.node_V());
    wheels_sndmix u_sndmix(
        .clk(clk),.step(snd_div == 7'd0),.B1_pin6(B1_pin6),
        .A1_pin6_crash(A1_pin6_crash),.audio(audio));

    // ---- sheet 7: game time, score and multiplexer (wheels_score.v) ----------
    wheels_score u_score(
        .clk(clk),
        .L7_pin8_4V(L7_pin8_4V),.L7_pin9_2V(L7_pin9_2V),.L7_pin11_8V(L7_pin11_8V),
        .L8_pin12_16V(L8_pin12_16V),.L8_pin9_32V(L8_pin9_32V),
        .L8_pin11_128V(L8_pin11_128V),.K4_pin8_128V_n(K4_pin8_128V_n),
        .M8_pin9_2H(M8_pin9_2H),.M8_pin8_4H(M8_pin8_4H),.M8_pin11_8H(M8_pin11_8H),
        .K4_pin6_8H_n(K4_pin6_8H_n),.M7_pin11_128H(M7_pin11_128H),.K7_pin5_HRST_n(K7_pin5_HRST_n),
        .H2_pin8_DGSTY(H2_pin8_DGSTY),.H2_pin3_GTCNT(H2_pin3_GTCNT),
        .K11_pin8_TILT(K11_pin8_TILT),.D8_pin11_TLTSTR(D8_pin11_TLTSTR),
        .EC4_R_START_START_n(EC4_R_START_START_n),.E10_pin5_IGNTN(E10_pin5_IGNTN),
        .F3_pin10_GTSCR((speedrace && SR_SCORE_DIST) ? sr_gtscr : F3_pin10_GTSCR),   // Speed Race: per 64 px
        .D11_pin13_UNITS_BO_n(),.E11_pin13_TENS_BO_n(),.E10_pin3_OT(E10_pin3_OT),
        .E12_pin10_LOAD_n(),.F11_pin6_GMCKLD(F11_pin6_GMCKLD),
        .D11_pin3_2_6_7(D11_pin3_2_6_7),.E11_pin3_2_6_7(E11_pin3_2_6_7),.E10_pin2_D10_pin1(),
        .C11_pin12_9_8_11(C11_pin12_9_8_11),.B11_pin12_9_8_11(B11_pin12_9_8_11),
        .A11_pin12_9_8_11(A11_pin12_9_8_11),.F11_pin12_STROBE(),
        .F10_pin13_SEGA(),.F10_pin12_SEGB(),.F10_pin11_SEGC(),.F10_pin10_SEGD(),
        .F10_pin9_SEGE(),.F10_pin15_SEGF(),.F10_pin14_SEGG(),
        .L10_pin3_ROW_n(),.K10_pin4_RIGHTCOL(),.K11_pin10_LEFTCOL(),
        .J10_pin8_SEGWIND_n(),.J10_pin11_SCRVID_n(J10_pin11_SCRVID_n));

    // ---- sheet 8: the controlled car (wheels_ccar.v) -------------------------
    wheels_ccar u_ccar(
        .clk(clk),.pxl_cen(pxl_cen),
        .L7_pin12_1V(L7_pin12_1V),.L7_pin9_2V(L7_pin9_2V),.L7_pin8_4V(L7_pin8_4V),
        .L7_pin11_8V(L7_pin11_8V),.L8_pin12_16V(L8_pin12_16V),.L8_pin9_32V(L8_pin9_32V),
        .L8_pin11_128V(L8_pin11_128V),.K2_pin5_VRST_n(K2_pin5_VRST_n),
        .M8_pin9_2H(M8_pin9_2H),.M8_pin8_4H(M8_pin8_4H),.M8_pin11_8H(M8_pin11_8H),
        .M7_pin12_16H(M7_pin12_16H),
        .B4_pin3_CAMTN(B4_pin3_CAMTN),.JP7_ACTIVE(JP7_ACTIVE),.D4_pin8_C(D4_pin8_C),
        .NET_D(ccar_d),.NET_K6_PIN9(k6_9),.NET_K6_PIN13(k6_13),
        .NET_K6_PIN10(k6_10),.NET_K6_PIN12(k6_12),.M2_PX(M2_PX),
        .J2_pin5_J2Q(),.J1_pin3_M2_pin2(),.M2_pin3_M1_pin1(),.M1_pin2_M2OUT_n(),
        .J1_pin11_L1RST(),.L1_pin12_9_8_11(),.K1_pin6_QBXQD(),.K1_pin8_QCXQD(),
        .K3_pin12_ROWA_n(K3_pin12_ROWA_n),.L3_pin3_ROWB_n(),.L3_pin6_ROWC_n(),.M3_E(),
        .M3_pin10_H4_pin5(),.H4_pin6_CCAR_n(),.H2_pin6_CCAR(H2_pin6_CCAR),
        .M2_PIN6_HIGH());

    // ---- sheet 9: start up and credit control (wheels_credit.v) --------------
    wheels_credit #(.GT_DEFAULT_OHMS(GT_DEFAULT_OHMS)) u_credit(
        .clk(clk),.pxl_cen(pxl_cen),
        .EC5_COIN_n(EC5_COIN_n),
        .JP7_TO_8(jp7_to_8),.JP1_TO_2(jp1_to_2),.JP4_TO_5(jp4_to_5),.EC4_R_START_START_n(EC4_R_START_START_n),
        .R_TILT_D_TILT_SCR_TILT_n(R_TILT_D_TILT_SCR_TILT_n),.NET_START_n(f12_9_in),
        .E10_pin3_OT(E10_pin3_OT),.F11_pin6_GMCKLD(F11_pin6_GMCKLD),
        .B4_pin3_CAMTN(L9_CLK_CRMTN ? B4_pin6_CRMTN : B4_pin3_CAMTN),.C3_pin2_CASTOP(C3_pin2_CASTOP),
        .GT_POT_SEL(time_pot),
        .A3_pin3_COIN(A3_pin3_COIN),.C9_pin10_COINCK_n(),
        .E8_pin5_PAD9(),.E8_pin6_JP2(),.E8_pin9_JP8(),.E8_pin8_JP3(),
        .E9_pin5_PAD6(),.E9_pin9_JP5(),
        .JP7_ACTIVE(JP7_ACTIVE),.JP1_B3_pin11(),.JP4_CRDT(),
        .K11_pin8_TILT(K11_pin8_TILT),.L10_pin8_XPLY(L10_pin8_XPLY),
        .E10_pin5_IGNTN(E10_pin5_IGNTN),.E10_pin6_IGNTN_n(E10_pin6_IGNTN_n),
        .D8_pin11_TLTSTR(D8_pin11_TLTSTR),.M10_pin3_L6_pin2(),.H2_pin3_GTCNT(H2_pin3_GTCNT),
        .M9_pin3_B3_pin5(),.B3_pin10_R_B3_10(),.B3_pin8_R_B3_8(),.B3_pin4_R_B3_4(),
        .B3_pin6_R_B3_6());

    // ---- sheet 10: controlled car speed (wheels_speed.v) ---------------------
    wheels_speed u_speed(
        .clk(clk),.pxl_cen(pxl_cen),
        .EC18_R_ACC_N1_R_ACC_D_ACCELERATOR(gas_in),
        .EC15_R_HI_C_Z_HI_HISHFT(EC15_R_HI_C_Z_HI_HISHFT),
        .EC16_R_LO_R_E1_12_LO_LOSHFT(EC16_R_LO_R_E1_12_LO_LOSHFT),
        .C3_pin2_CASTOP(C3_pin2_CASTOP),.K2_pin5_VRST_n(K2_pin5_VRST_n),
        // the pot's default: 25K (stand-in) for Wheels, 34.4K for Speed Race
        // (8 lines a frame in low gear, docs/SPEED_RACE.md)
        .VR_A2_SEL((speed_pot != 3'd0) ? {1'b0, speed_pot} : speedrace ? 4'd8 : 4'd0),
        .A2_pin3_DSPED1(A2_pin3_DSPED1),.F1_pin4_DSPED2(F1_pin4_DSPED2),
        .E1_pin5_CRSHEN(E1_pin5_CRSHEN),.D2_pin3_BDSHFT(D2_pin3_BDSHFT),
        .C1_pin5_RPM(C1_pin5_RPM),.E1_pin10_E2_pin13(),.E1_pin4_D2_pin2(),
        .F1_pin9_R_F1_9_13_R_Q_F1_9());

    // ---- sheet 11: extended play and added cars (wheels_extplay.v) -----------
    wheels_extplay u_extplay(
        .clk(clk),.DIP(dip),
        .A11_pin12_SA(A11_pin12_9_8_11[0]),.A11_pin9_SB(A11_pin12_9_8_11[1]),
        .A11_pin8_SC(A11_pin12_9_8_11[2]),.A11_pin11_SD(A11_pin12_9_8_11[3]),
        .EC4_R_START_START_n(EC4_R_START_START_n),.M12_pin12_ODD(M12_pin12_ODD),
        .C12_pin2_ADCR1(C12_pin2_ADCR1),.E12_pin4_ADCR2(E12_pin4_ADCR2),
        .SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n(
            SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n),
        .A12_Y());

    /* verilator lint_on PINCONNECTEMPTY */

    wire [3:0] red_c, green_c, blue_c;    // the colours before the output register
    reg  [3:0] grey_s1 = 4'd0;            // stage 1: the board's level (with grey wheels)
    reg        sr_side_q = 1'b0;          // stage 1: a Speed Race shoulder line (green)
    wire [3:0] lvl;                       // stage 2's level, flipped or not (see "flip")
    wire       grn;                       // stage 2: shown green (the picture) or grey
    // ---- video out ------------------------------------------------------------
    // Sync and blanking from sheet 1 and the picture, all two clk late
    // (timing, 23 November 2026: the picture path into the framework was
    // 1.6 ns too long for one clk). Stage 1 registers the board's level as
    // 4 bits (after the grey wheels) and the overlays' decisions (`_q`,
    // below); stage 2 the colours. Sync and blanking take the same two
    // stages, so all stay aligned, and the framework samples them on
    // pxl_cen, 8 clk apart, where each holds the board's picture as it was
    // two clk before.
    //
    // Flip screen (display choice, NOT ORIGINAL CIRCUITRY, 25
    // November 2026): with flip = 1, stage 1's picture
    // as 5 bits (the level and whether it is shown green) goes through
    // wheels_flip, one frame of block RAM that gives each frame turned 180
    // degrees, for a CRT mounted CCW (the cabinet's is CW). Sync and
    // blanking then come from wheels_flip too, so everything is one pixel
    // later and stays aligned. With flip = 0 nothing passes through it. The
    // test pattern is not flipped (it is one pixel late against the sync
    // with flip = 1). The board itself never sees the option.
    //
    // H sync to the framework 16 pixels early (display choice, NOT ORIGINAL
    // CIRCUITRY, 27 November 2026). Sheet 1's
    // /H SYNC (M5.8) is H BLNK and 32(H): counts 32-63, which leaves 4.5 us
    // of front porch and only 2.2 us (16 pixels) of back porch, half a
    // broadcast line's. A TV that takes its black level a few us after
    // sync then samples the picture (Speed Race's full-width green sides).
    // Here the framework's H sync is H BLNK and 16(H) xor 32(H): counts
    // 16-47, the same 32 pixels, giving 2.3 us before and 4.5 us after.
    // The blanking, the picture and the board's own /H SYNC (sheets 2, 3
    // and 5 use it) are unchanged; the picture sits 16 pixels later
    // against sync, so about 2 us to the right on the tube.
    wire       hs_early = M5_pin6_HBLNK & (M7_pin12_16H ^ M7_pin9_32H);
    reg       hs_d = 1'b0, vs_d = 1'b0, hb_d = 1'b1, vb_d = 1'b1;
    wire [4:0] flip_q;
    wire       flip_hs, flip_vs, flip_hb, flip_vb;
    always @(posedge clk) begin
        hs_d <= hs_early;          HSync  <= flip ? flip_hs : hs_d;
        vs_d <= ~K3_pin8_VSYNC_n;  VSync  <= flip ? flip_vs : vs_d;
        hb_d <= M5_pin6_HBLNK;     HBlank <= flip ? flip_hb : hb_d;
        vb_d <= F3_pin1_VBLNK;     VBlank <= flip ? flip_vb : vb_d;
        red    <= red_c;
        green  <= green_c;
        blue   <= blue_c;
    end

    // The resistor mix as grey (display choice, not a board wire): black at
    // 164 (the 270 ohm sync resistor alone), white at 255; nothing in
    // blanking. Not registered: it stays aligned with the blanking and
    // sync wires of sheet 1, which the framework samples with it.
    wire [7:0] above_black = (VIDEO_LEVEL > 8'd164) ? VIDEO_LEVEL - 8'd164 : 8'd0;
    wire [11:0] grey15 = above_black * 4'd15 + 12'd45;    // round(x * 15 / 91)
    // grey15 / 91 as (grey15 x 2881) >> 18: equal for every grey15 up to
    // 3870 (any 8-bit level; checked exhaustively on 20 November 2026), and
    // no divider in the video path (timing).
    /* verilator lint_off UNUSEDSIGNAL */
    wire [23:0] grey_m = grey15 * 12'd2881;
    wire [11:0] grey_q = {6'd0, grey_m[23:18]};
    /* verilator lint_on UNUSEDSIGNAL */
    wire [3:0] grey_lin = (grey_q > 12'd15) ? 4'd15 : grey_q[3:0];
    // Lifted levels (display choice, NOT ORIGINAL CIRCUITRY, 24 November 2026): round(15 x (x / 91)^0.45), x = level - 164,
    // the default. Linear, the 2.2K shoulders come out at 3 of 15 (20 % of
    // the drive): on a CRT they faded towards the sides of the picture,
    // in green and in grey, while the core sends them evenly along the line
    // (tb_speedrace's frame: every shoulder pixel at 3). So dim a drive sits
    // near the tube's cut-off, where its fall-off at the edges shows most;
    // that is the likely cause, not checked on a CRT. A real Wheels screen
    // shows its shoulders at about 0.51-0.57 of the way from the road to
    // white (photos 1 and 2, docs/SPEED_RACE.md, "A white line where the
    // course starts"); the exponent puts them at 8 (0.53). The board's
    // levels then show as: 2.7K 7, 2.2K 8, both 10, 820 12, 820 + 2.7K 13,
    // 820 + 2.2K 14, all 15. linear_levels = 1 gives the linear scale.
    // A compare chain on VIDEO_LEVEL (thresholds + 164): no subtractor or
    // multiplier in the video path.
    wire [3:0] grey_lift = (VIDEO_LEVEL >= 8'd249) ? 4'd15 : (VIDEO_LEVEL >= 8'd237) ? 4'd14
                         : (VIDEO_LEVEL >= 8'd225) ? 4'd13 : (VIDEO_LEVEL >= 8'd215) ? 4'd12
                         : (VIDEO_LEVEL >= 8'd206) ? 4'd11 : (VIDEO_LEVEL >= 8'd197) ? 4'd10
                         : (VIDEO_LEVEL >= 8'd190) ? 4'd9  : (VIDEO_LEVEL >= 8'd184) ? 4'd8
                         : (VIDEO_LEVEL >= 8'd179) ? 4'd7  : (VIDEO_LEVEL >= 8'd174) ? 4'd6
                         : (VIDEO_LEVEL >= 8'd171) ? 4'd5  : (VIDEO_LEVEL >= 8'd168) ? 4'd4
                         : (VIDEO_LEVEL >= 8'd166) ? 4'd3  : (VIDEO_LEVEL >= 8'd165) ? 4'd2
                         : 4'd0;
    wire [3:0] grey = (M5_pin6_HBLNK || F3_pin1_VBLNK) ? 4'd0
                    : linear_levels ? grey_lin : grey_lift;

    // Speed Race's grey wheels (see the Speed Race section below)
    wire [3:0] grey_px = (speedrace && sr_wheel && grey > SR_WHEEL_GREY) ? SR_WHEEL_GREY : grey;

    // Placeholder picture (not original circuitry), on the OSD switch
    wire [3:0] tp_r, tp_g, tp_b;
    wheels_testpat u_testpat(
        .clk(clk),.pxl_cen(pxl_cen),
        .h({J3_pin5_256H, M7_pin12_9_8_11_H, M8_pin12_9_8_11_H}),
        .v({J3_pin3_256V, L8_pin12_9_8_11_V, L7_pin12_9_8_11_V}),
        .hblank(M5_pin6_HBLNK),.vblank(F3_pin1_VBLNK),
        .red(tp_r),.green(tp_g),.blue(tp_b));

    // Shades of green (display choice, not a board wire): green carries the
    // level, red GREEN_R16/16 of it and blue GREEN_B16/16. The first
    // version had red none and blue 7/16, the shoulders' colour in a photo
    // of a real cabinet's CRT, about RGB (5, 110, 48). On a CRT that pure
    // green gave a moire on the green sides
    // of the road, more in Speed Race: with red
    // off only the green phosphor dots light, so the shadow mask's pattern
    // beats with the scanlines. Now red 5/16 and blue 10/16, the photo's
    // colour mixed about 30 % towards white, so all three guns light. A
    // stand-in: whether the cabinet's green is the phosphor or a filter is
    // not established, and the softer green is not checked on a CRT.
    /* verilator lint_off UNUSEDSIGNAL */
    wire [7:0] green_r = {4'd0, lvl} * GREEN_R16[7:0] + 8'd8;   // round(level x R / 16)
    wire [7:0] green_b = {4'd0, lvl} * GREEN_B16[7:0] + 8'd8;   // round(level x B / 16)
    /* verilator lint_on UNUSEDSIGNAL */
    // Speed Race's picture (speedrace = 1, Green on the OSD): white road
    // and cars, green only on the shoulders. Its monitor is black and white
    // with green cellophane at the sides (docs/SPEED_RACE.md); here the
    // sides are the lines outside the boundaries, V 0-63 and 208-261, and
    // the boundary lines themselves stay white. Display choice, NOT ORIGINAL
    // CIRCUITRY. sr_side_q is registered with grey_s1 (stage 1).
    wire [3:0] pic_r = grn ? green_r[7:4] : lvl;
    wire [3:0] pic_g = lvl;
    wire [3:0] pic_b = grn ? green_b[7:4] : lvl;

    // ---- Speed Race (speedrace = 1): NOT ORIGINAL CIRCUITRY ------------------
    // The speed bar. Sheet 2 moves the course one pixel a frame per line of
    // the bar (DSPED1 and DSPED2 both high after /VRST). The DVD capture
    // shows Speed Race at about half speed for 0.45 s after moving off,
    // then at full speed, 8 pixels a frame (docs/SPEED_RACE.md, "Top
    // speed"); sheet 10's RC is slower (half at 0.55 s, 90 % at 1.15 s). So
    // in Speed Race DSPED2 into sheet 2 is made here: high for sr_n lines
    // after /VRST, sr_n = half for SR_HALF_FRAMES frames after the pedal
    // goes down, then top. Letting go: half for SR_SLOW_FRAMES frames,
    // then 0 (Speed Race's slowing down is not measured; Wheels falls about
    // four times faster than it rises). CASTOP stops it. DSPED1 (the pot)
    // stays in the bar, longer than top at every setting. A bar of n lines
    // moves the course n - 1 pixels a frame and the R cars n - 6
    // (simulation, 23 November 2026, docs/SPEED_RACE.md "The R cars'
    // speed against the player's"), so the bars are one line longer than
    // the speed: top 9 lines for the DVD's 8 pixels a frame (R cars down at
    // 3, DVD 2.9-3.0), half 5 lines for 4. The top follows the OSD knob:
    // 8 pixels a frame by default; 10K-50K give 2, 3, 5, 6, 7, 9, 12, the
    // default scaled by the pot (8 x R / 34.4K), half of it (rounded down)
    // first. Sheet 10's model still runs for the motor and the crash enable.
    reg [3:0] sr_top;                       // bar lines = pixels a frame + 1
    always @*
        case (speed_pot)
            3'd1: sr_top = 4'd3;  3'd2: sr_top = 4'd4;  3'd3: sr_top = 4'd6;
            3'd4: sr_top = 4'd7;  3'd5: sr_top = 4'd8;  3'd6: sr_top = 4'd10;
            3'd7: sr_top = 4'd13; default: sr_top = 4'd9;
        endcase
    wire [3:0] sr_half = (sr_top + 4'd1) >> 1;   // (pixels / 2) + 1 lines
    reg [3:0] sr_n = 4'd0;
    wire [3:0] sr_nr;                       // its length in lines
    reg [7:0] sr_run = 8'd0, sr_slow = 8'd0;
    reg [8:0] sr_line = 9'd0;
    reg       sr_vrst_d = 1'b0, sr_hrst_d = 1'b0;
    always @(posedge clk) begin
        sr_vrst_d <= K2_pin6_VRST;
        sr_hrst_d <= K7_pin6_HRST;
        if (K2_pin6_VRST)                    sr_line <= 9'd0;
        else if (K7_pin6_HRST && !sr_hrst_d) sr_line <= sr_line + 9'd1;
        if (K2_pin6_VRST && !sr_vrst_d) begin          // once a frame
            if (C3_pin2_CASTOP) begin
                sr_n <= 4'd0; sr_run <= 8'd0; sr_slow <= 8'd0;
            end else if (gas_in[7]) begin
                sr_slow <= 8'd0;
                if ({24'd0, sr_run} < SR_HALF_FRAMES) begin
                    sr_n   <= sr_half;
                    sr_run <= sr_run + 8'd1;
                end else sr_n <= sr_top;
            end else begin
                sr_run <= 8'd0;
                if (sr_n != 4'd0 && {24'd0, sr_slow} < SR_SLOW_FRAMES) begin
                    sr_n    <= sr_half;
                    sr_slow <= sr_slow + 8'd1;
                end else sr_n <= 4'd0;
            end
        end
        // sr_n lines of bar: sr_line is 0 on the V RST line (/VRST keeps it
        // out of the bar) and on the line after it
        sr_dsped2 <= (sr_line < {5'd0, sr_n});
    end

    // The R cars' ramp (NOT ORIGINAL CIRCUITRY). In the DVD,
    // after moving off the course is at full speed within 0.6 s, but the R
    // cars' speed on the screen climbs smoothly from -4.9 to +2.9 pixels a
    // frame over about 1.4 s; at a standstill and at top speed the two
    // agree with one bar. What gives Speed Race's R cars their slower ramp
    // is not known (no Speed Race circuitry has been read). So the R cars
    // get their own bar length here, sr_nr lines, and move max(sr_nr, 1) - 6
    // pixels a frame, as the course's bar of that length would move them
    // through sheet 4 (since 11 December 2026 sheet 4's TR and E5b are
    // driven to make that step, below).
    //
    // While the pedal is held after moving off, the bar follows the DVD's
    // curve frame by frame: sr_ramp_f is the ramp's progress, 0-64, at each frame from the
    // course's first move, read from the DVD (a least-squares fit of the
    // R cars' position, knots every 0.16 s, docs/SPEED_RACE.md "The R cars'
    // ramp from the DVD"). The R cars' speed is -5 + (top - 1) x f / 64
    // pixels a frame; the fractions carry over from frame to frame
    // (sr_racc), so the R cars stand still only where the DVD's do, at most
    // 3 frames (the eight 1-pixel steps used until then held them still for
    // 6). Otherwise the bar is the course's sr_n.
    function [6:0] sr_ramp_f(input [6:0] i);
        case (i)
            7'd0: sr_ramp_f = 7'd1;
            7'd1: sr_ramp_f = 7'd1;
            7'd2: sr_ramp_f = 7'd1;
            7'd3: sr_ramp_f = 7'd1;
            7'd4: sr_ramp_f = 7'd1;
            7'd5: sr_ramp_f = 7'd1;
            7'd6: sr_ramp_f = 7'd1;
            7'd7: sr_ramp_f = 7'd2;
            7'd8: sr_ramp_f = 7'd2;
            7'd9: sr_ramp_f = 7'd3;
            7'd10: sr_ramp_f = 7'd3;
            7'd11: sr_ramp_f = 7'd4;
            7'd12: sr_ramp_f = 7'd4;
            7'd13: sr_ramp_f = 7'd5;
            7'd14: sr_ramp_f = 7'd5;
            7'd15: sr_ramp_f = 7'd6;
            7'd16: sr_ramp_f = 7'd7;
            7'd17: sr_ramp_f = 7'd8;
            7'd18: sr_ramp_f = 7'd8;
            7'd19: sr_ramp_f = 7'd9;
            7'd20: sr_ramp_f = 7'd10;
            7'd21: sr_ramp_f = 7'd11;
            7'd22: sr_ramp_f = 7'd12;
            7'd23: sr_ramp_f = 7'd13;
            7'd24: sr_ramp_f = 7'd13;
            7'd25: sr_ramp_f = 7'd14;
            7'd26: sr_ramp_f = 7'd14;
            7'd27: sr_ramp_f = 7'd15;
            7'd28: sr_ramp_f = 7'd15;
            7'd29: sr_ramp_f = 7'd15;
            7'd30: sr_ramp_f = 7'd16;
            7'd31: sr_ramp_f = 7'd16;
            7'd32: sr_ramp_f = 7'd17;
            7'd33: sr_ramp_f = 7'd17;
            7'd34: sr_ramp_f = 7'd17;
            7'd35: sr_ramp_f = 7'd18;
            7'd36: sr_ramp_f = 7'd18;
            7'd37: sr_ramp_f = 7'd18;
            7'd38: sr_ramp_f = 7'd19;
            7'd39: sr_ramp_f = 7'd19;
            7'd40: sr_ramp_f = 7'd19;
            7'd41: sr_ramp_f = 7'd20;
            7'd42: sr_ramp_f = 7'd20;
            7'd43: sr_ramp_f = 7'd20;
            7'd44: sr_ramp_f = 7'd21;
            7'd45: sr_ramp_f = 7'd22;
            7'd46: sr_ramp_f = 7'd23;
            7'd47: sr_ramp_f = 7'd23;
            7'd48: sr_ramp_f = 7'd24;
            7'd49: sr_ramp_f = 7'd25;
            7'd50: sr_ramp_f = 7'd26;
            7'd51: sr_ramp_f = 7'd27;
            7'd52: sr_ramp_f = 7'd27;
            7'd53: sr_ramp_f = 7'd28;
            7'd54: sr_ramp_f = 7'd30;
            7'd55: sr_ramp_f = 7'd32;
            7'd56: sr_ramp_f = 7'd34;
            7'd57: sr_ramp_f = 7'd36;
            7'd58: sr_ramp_f = 7'd38;
            7'd59: sr_ramp_f = 7'd40;
            7'd60: sr_ramp_f = 7'd42;
            7'd61: sr_ramp_f = 7'd44;
            7'd62: sr_ramp_f = 7'd46;
            7'd63: sr_ramp_f = 7'd47;
            7'd64: sr_ramp_f = 7'd49;
            7'd65: sr_ramp_f = 7'd50;
            7'd66: sr_ramp_f = 7'd51;
            7'd67: sr_ramp_f = 7'd52;
            7'd68: sr_ramp_f = 7'd53;
            7'd69: sr_ramp_f = 7'd54;
            7'd70: sr_ramp_f = 7'd55;
            7'd71: sr_ramp_f = 7'd56;
            7'd72: sr_ramp_f = 7'd58;
            7'd73: sr_ramp_f = 7'd58;
            7'd74: sr_ramp_f = 7'd59;
            7'd75: sr_ramp_f = 7'd59;
            7'd76: sr_ramp_f = 7'd60;
            7'd77: sr_ramp_f = 7'd61;
            7'd78: sr_ramp_f = 7'd61;
            7'd79: sr_ramp_f = 7'd62;
            7'd80: sr_ramp_f = 7'd63;
            7'd81: sr_ramp_f = 7'd63;
            7'd82: sr_ramp_f = 7'd64;
            default: sr_ramp_f = 7'd64;
        endcase
    endfunction
    reg  [7:0]  sr_rrun = 8'd0;              // frames since moving off, pedal held
    reg         sr_ramp = 1'b0;              // the pedal is held, CASTOP low
    reg  [5:0]  sr_racc = 6'd0;              // the carried fraction, 64ths of a pixel
    reg  [3:0]  sr_nr_q = 4'd0;
    wire [15:0] sr_ri   = {8'd0, sr_rrun} * SR_RAMP_RATE[7:0];
    wire [6:0]  sr_rf   = sr_ramp_f((sr_ri > 16'd127) ? 7'd127 : sr_ri[6:0]);
    /* verilator lint_off UNUSEDSIGNAL */
    wire [10:0] sr_rsum = {7'd0, sr_top - 4'd1} * {4'd0, sr_rf} + {5'd0, sr_racc};
    /* verilator lint_on UNUSEDSIGNAL */
    assign sr_nr = sr_ramp ? sr_nr_q : sr_n;
    always @(posedge clk)
        if (K2_pin6_VRST && !sr_vrst_d) begin          // once a frame, with sr_n
            if (!C3_pin2_CASTOP && gas_in[7]) begin
                sr_ramp <= 1'b1;
                sr_nr_q <= 4'd1 + sr_rsum[9:6];
                sr_racc <= sr_rsum[5:0];
                if (sr_rrun != 8'hFF) sr_rrun <= sr_rrun + 8'd1;
            end else begin
                sr_ramp <= 1'b0; sr_racc <= 6'd0; sr_rrun <= 8'd0;
            end
        end
    // Speed Race's score (SR_SCORE_DIST, NOT ORIGINAL CIRCUITRY). A video
    // of a restored cabinet (South Australia Pinball & Arcade, April 2022)
    // shows the 2nd player's score climbing one point every 4 frames of its
    // 29.94 fps, 7.50 points a second (213 to 232 in 2.53 s, and as steady
    // from 84 to 126 over 5.5 s): one point per 8 game frames, which at the
    // top speed is 64 pixels of course (docs/SPEED_RACE.md, "Speed Race's
    // score"). Wheels' score oscillator follows RPM instead, and in low gear
    // made about 5 points a second. So in Speed Race sheet 7's score counter
    // takes its pulses from here: one per 64 pixels the course moves,
    // counted from sheet 2's bar (A4.12 low on n lines moves the course
    // n - 1 pixels; SR_SCORE_PX, 64), in a game only (TRIPP, as GTSCR). sr_gtscr falls for a
    // frame per point; sheet 7 counts on GTSCR's fall. How the real board
    // scores below the top speed is not known.
    reg  [3:0] sr_bar_n = 4'd0;              // bar lines seen this frame
    reg  [7:0] sr_dist  = 8'd0;              // pixels since the last point
    reg        sr_pt    = 1'b0;
    wire [7:0] sr_dsum  = sr_dist + ((sr_bar_n != 4'd0) ? {4'd0, sr_bar_n - 4'd1} : 8'd0);
    always @(posedge clk) begin
        if (K7_pin6_HRST && !sr_hrst_d && !A4_pin12_SPEED && sr_bar_n != 4'hF)
            sr_bar_n <= sr_bar_n + 4'd1;
        if (K2_pin6_VRST && !sr_vrst_d) begin           // once a frame
            sr_bar_n <= 4'd0;
            if (!E10_pin5_IGNTN) begin
                sr_dist <= 8'd0; sr_pt <= 1'b0;
            end else if (sr_dsum >= SR_SCORE_PX[7:0]) begin
                sr_dist <= sr_dsum - SR_SCORE_PX[7:0]; sr_pt <= 1'b1;
            end else begin
                sr_dist <= sr_dsum; sr_pt <= 1'b0;
            end
        end
    end
    assign sr_gtscr = ~(sr_pt | tripp);

    // Sheet 4's counter, as Speed Race moves the R cars (NOT
    // ORIGINAL CIRCUITRY). The R cars sit where on the line sheet 4's
    // counter loads, and each load's period is 456 - 2 E5b - TR clocks:
    // a line with TR low moves them +1, with E5b high -2. On Wheels' board
    // E5b is high on the first three lines of every frame, so with a
    // forward speed the load point steps back 3 pixels and then forward,
    // every frame. When that back-and-forth straddles a line boundary
    // (every 455 / speed frames, about 2.5 s at the top) one line gets two
    // loads and another none, and every R car loses 2 pixels a frame for
    // about 4 frames (Verilator, 11 December 2026). The DVD shows no such
    // stall in 44 s of steady driving (docs/SPEED_RACE.md, "R cars that
    // stop"), so Speed Race's board does not move its cars this way; its
    // circuit has not been read.
    //
    // So in Speed Race the game top drives sheet 4's TR and E5b (through
    // E5b's clock, /V RST, and clear, 1V and 2V) so that the R cars move
    // one way only: their step s = max(sr_nr, 1) - 6 pixels a frame (as
    // before: -5 standing, +3 at the top) is made of |s| lines from the
    // V RST line on, each with TR low (+1) or, for a negative s, TR low and
    // E5b high (-1). A line-boundary crossing then costs one pixel in one
    // frame. Wheels keeps the board's wiring (its cars do the same in
    // simulation; nothing shows on Wheels).
    wire [3:0] sr_nr1 = (sr_nr == 4'd0) ? 4'd1 : sr_nr;
    wire       sr_sneg = sr_nr1 < 4'd6;
    wire [3:0] sr_sm   = sr_sneg ? 4'd6 - sr_nr1 : sr_nr1 - 4'd6;           // |s|
    // the |s| lines: the V RST line (sr_line 0) and the lines after it
    // (sr_line 1, 2 ... as sheet 4 samples them)
    wire       sr_win  = (sr_sm != 4'd0)
                      && (K2_pin6_VRST || ({5'd0, sr_sm} > sr_line));
    assign sr_tr     = ~sr_win;
    assign sr_e5ck_n = ~(sr_sneg && K2_pin6_VRST);       // sets E5b as V RST rises
    assign sr_e5clr  = ~(sr_sneg && sr_win);             // high: 1V = 2V = 1 clears E5b

    // The motor: Speed Race's pitch rises from about 56 Hz to 106 Hz (DVD),
    // Wheels' VCO from 55.4 Hz at RPM 0 V to 313 Hz at the 3.5 V ceiling
    // (docs/SHEET_06_SOUND.md, fixed point). 106 Hz is 0.687 V, so the
    // motor gets RPM x 201/1024 (0.196). The climb keeps sheet 10's RC in
    // low gear: 3.5 V (106 Hz) after 1.6 s (DVD: 1.9 s, about linear).
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [25:0] rpm_x = C1_pin5_RPM * 26'sd201;
    /* verilator lint_on UNUSEDSIGNAL */
    assign rpm_motor = speedrace ? rpm_x[25:10] : C1_pin5_RPM;

    // The wheels: grey on Speed Race (DVD), white on Wheels. A lit
    // pixel of the C car's row A or the R cars' rows 1 and 2 shows at
    // SR_WHEEL_GREY instead of the cars' level. The level is a stand-in
    // (the DVD's wheel brightness includes the blank dots). It was 9, but
    // the cars themselves come out at 9 of 15 from the resistor mix, so the
    // wheels looked like the body; 5 is about 0.55 of the body, the DVD
    // close-ups' "about half".
    assign sr_wheel = (H2_pin6_CCAR && !K3_pin12_ROWA_n) ||
                    (F6_pin10_RCAR && (!E6_pin6_ROW1_n || !E6_pin8_ROW2_n));

    // Start on the coin: a credit that arrives while no game is on presses
    // start until IGNTN rises (Speed Race has no start button for the
    // first game; manual p. 4). A second credit waits for the start button,
    // which is Speed Race's NEXT PLAY.
    reg sr_act_d = 1'b0;
    always @(posedge clk) begin
        sr_act_d <= JP7_ACTIVE;
        if (!speedrace || E10_pin5_IGNTN || !JP7_ACTIVE) sr_start <= 1'b0;
        else if (JP7_ACTIVE && !sr_act_d)                sr_start <= 1'b1;
    end

    // CHAMPION (Speed Race's "advanced player's race", manual p. 4). The
    // wiring diagram AAR 00080 puts the CHAMPION switch between ground and
    // the main board's connector A pin 22 and the CHAMPION RACE lamp on A
    // pin 7; what the board does with it is not drawn on any available sheet.
    // In the YouTube video the player presses it before starting and the
    // race has more cars, some only seen behind after a crash. Stand-in: while no game is on, each press toggles
    // the CHAMPION race (its lamp shows it), as the Gear button toggles the
    // gear (until 24 November 2026 a press could choose it but never cancel
    // it); presses
    // during a game do nothing. The next game runs with both of sheet 11's
    // added-car lines forced low into sheet 5, the traffic Wheels has from
    // 400 points; the game's end clears it.
    reg sr_ig_d = 1'b0, sr_champ_btn_d = 1'b0;
    always @(posedge clk) begin
        sr_ig_d        <= E10_pin5_IGNTN;
        sr_champ_btn_d <= champion;
        if (!speedrace)                                     sr_champ <= 1'b0;
        else if (!E10_pin5_IGNTN && sr_ig_d)                sr_champ <= 1'b0;   // game over
        else if (!E10_pin5_IGNTN && champion && !sr_champ_btn_d) sr_champ <= ~sr_champ;
    end

    // The score panel and the 16-LED time ring over the picture
    // (wheels_srpanel.v), black and white (the
    // first version drew them in red, as the video's score digits)
    wire       sr_on;
    wire [3:0] sr_lvl;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [4:0] sr_leds;    // the ring's state, for testbenches
    /* verilator lint_on UNUSEDSIGNAL */
    wheels_srpanel u_srpanel(
        .clk(clk),
        .h({J3_pin5_256H, M7_pin12_9_8_11_H, M8_pin12_9_8_11_H}),
        .v({J3_pin3_256V, L8_pin12_9_8_11_V, L7_pin12_9_8_11_V}),
        .score_u(C11_pin12_9_8_11),.score_t(B11_pin12_9_8_11),.score_h(A11_pin12_9_8_11),
        .time_u(D11_pin3_2_6_7),
        .IGNTN(E10_pin5_IGNTN),.GMCKLD(F11_pin6_GMCKLD),.ACTIVE(JP7_ACTIVE),.next_play(start),
        .champ(sr_champ),.xply(L10_pin8_XPLY),
        .on(sr_on),.lvl(sr_lvl),.leds(sr_leds));
    wire sr_pix = speedrace && sr_on && !M5_pin6_HBLNK && !F3_pin1_VBLNK;

    // The gear as HI / LO in the bottom left corner, upright in the
    // cabinet's view (display aid, NOT ORIGINAL CIRCUITRY): letters on a
    // black box, green with the green picture and
    // white with the grey one, on Wheels only (Speed Race has no shifter),
    // switched off with gear_osd = 0
    wire go_on, go_lit;
    wheels_gearosd u_gearosd(
        .h({J3_pin5_256H, M7_pin12_9_8_11_H, M8_pin12_9_8_11_H}),
        .v({J3_pin3_256V, L8_pin12_9_8_11_V, L7_pin12_9_8_11_V}),
        .high(gear_in),.on(go_on),.lit(go_lit));
    wire go_pix = gear_osd && !speedrace && go_on && !M5_pin6_HBLNK && !F3_pin1_VBLNK;
    wire [3:0] go_lvl = go_lit ? 4'd15 : 4'd0;

    // stage 1 (see "video out")
    reg [3:0] tp_r_q = 4'd0, tp_g_q = 4'd0, tp_b_q = 4'd0, go_lvl_q = 4'd0, sr_lvl_q = 4'd0;
    reg       go_pix_q = 1'b0, sr_pix_q = 1'b0;
    wire [8:0] v_now = {J3_pin3_256V, L8_pin12_9_8_11_V, L7_pin12_9_8_11_V};
    // Brightness (display choice, NOT ORIGINAL CIRCUITRY, 25 November
    // 2026: to drive a CRT less hard, linearly). On a CRT, Speed Race's
    // large white areas (the cars, and the crash flash) at the lifted levels
    // of 24 November turned red and darkened the start of each line (the
    // top of the cabinet's view), while the core's colours carry no red
    // (red is never above green). Every level, the overlays and the test
    // pattern included, is scaled by k/16, round(x k / 16): k = 12 (75 %)
    // by default, 10, 14, 16 (full) on the OSD. At 75 % white is 11, the
    // lifted cars 9, the lifted shoulders 6. Applied in stage 2, after the
    // flip screen, before the colours.
    reg  [4:0] bright_k = 5'd12;
    always @(posedge clk)
        bright_k <= (brightness == 2'd1) ? 5'd10 : (brightness == 2'd2) ? 5'd14
                  : (brightness == 2'd3) ? 5'd16 : 5'd12;
    /* verilator lint_off UNUSEDSIGNAL */
    function [3:0] dim(input [3:0] x, input [4:0] k);
        reg [8:0] w;
        begin
            w = {5'd0, x} * {4'd0, k} + 9'd8;
            dim = w[7:4];
        end
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
    always @(posedge clk) begin
        grey_s1  <= grey_px;
        sr_side_q <= (v_now < 9'd64) || (v_now > 9'd207);
        tp_r_q   <= tp_r;   tp_g_q <= tp_g;   tp_b_q <= tp_b;
        go_pix_q <= go_pix; go_lvl_q <= go_lvl;
        sr_pix_q <= sr_pix; sr_lvl_q <= sr_lvl;
        // (the brightness is applied in stage 2, below)
    end

    // Stage 1 as 5 bits: the level (an overlay's, or the picture's) and
    // whether it is shown green (the picture and the gear indicator follow
    // the Picture option; the Speed Race panel is black and white)
    wire [3:0] lvl_s1 = go_pix_q ? go_lvl_q : sr_pix_q ? sr_lvl_q : grey_s1;
    wire       grn_s1 = go_pix_q ? !grey_picture
                      : !sr_pix_q && !(grey_picture || (speedrace && !sr_side_q));

    // The flip screen (see "video out")
    wheels_flip #(.W(374), .H(246), .DW(5)) u_flip(
        .clk(clk),.ce_pix(pxl_cen),.d({grn_s1, lvl_s1}),
        .hs(hs_d),.vs(vs_d),.hb(hb_d),.vb(vb_d),
        .q(flip_q),.hs_q(flip_hs),.vs_q(flip_vs),.hb_q(flip_hb),.vb_q(flip_vb));

    // stage 2: the brightness, then the colours. The brightness is here,
    // not in stage 1: there it made the board -> grey_s1 path 1.7 ns too
    // long for one clk (the build of 080b8ba, 25 November 2026); stage 2
    // starts from registers. A stage of its own would keep timing too, but
    // a third clk of delay lets the framework's pxl_cen sample catch the
    // picture before a change within the pixel (tb_game failed with it).
    assign lvl = dim(flip ? flip_q[3:0] : lvl_s1, bright_k);
    assign grn = flip ? flip_q[4]   : grn_s1;
    assign red_c   = test_pattern ? dim(tp_r_q, bright_k) : pic_r;
    assign green_c = test_pattern ? dim(tp_g_q, bright_k) : pic_g;
    assign blue_c  = test_pattern ? dim(tp_b_q, bright_k) : pic_b;
endmodule
