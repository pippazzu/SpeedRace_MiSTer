# Sheet 7 logic: GAME TIME GEN. / SCORE GEN. & MULTIPLEXER

What the circuit of sheet 7 does, from the trace
(`docs/trace/SHEET_07_TRACE.md`, 19 November 2026, reviewed the
same day by an independent reading with no wiring change) and its
netlist. The code is `rtl/wheels_score.v`; the tests are in
`tests/tb_sheet_07.v`. Nothing here comes from MAME or another emulator. Readings marked U<n> are open items of the trace.

## The sheet in short

- **Game time**: a three-digit down counter (D11, E11 74192 and E10a)
  loaded with 120, clocked by GTCNT (sheet 9). It reloads at the end of
  the game and makes GMCKLD and OT for sheet 9, and V and W (the units'
  QA and QB, the "time counter bits") for sheet 3.
- **Score**: a three-digit BCD counter (C11, B11, A11 7490) counting the
  gated score pulses GTSCR (sheet 6), cleared by TLT STR. Z (the units'
  QD) goes to sheet 3, SA-SD (the hundreds) to sheet 11; C12b flags
  100 points for the leading-zero blanking.
- **Display**: four 74151s pick one digit at a time by 16(V), 32(V) and
  128(V); F10 (7448) decodes it; segment windows made from the V and H
  counts draw the seven segments; J10 gives /SCRVID to sheet 2's video.

## What the sheet does

### Game time

D11 (units) and E11 (tens) count down on the rise of their DOWN inputs:
D11 on GTCNT, E11 on D11's borrow. E10a (74107, J = K = +5) toggles on
E11's borrow, and its /Q is the hundreds digit. The load line (E12c =
NOR(TILT, GMCKLD)) loads D11 with 0 and E11 with 2 and clears E10a, so
the time starts at 120. OT (E10a's Q) is high below 100.

GMCKLD = NOR(units borrow, tens borrow, OT) (F11b, TP105 "LO pulsing HI
when game ends"). Passing 000, both borrows go low, E10a toggles back
(OT low) and GMCKLD rises: the load line reloads the counters and the
pulse ends. While GTCNT is still low after the reload, the units stay at 0;
its rise then counts 120 down to 119.

**GLITCH_LOAD.** At 100 -> 099 the borrows go low while OT is still low,
for as long as E10a takes to toggle; GMCKLD can pass that as a short
pulse and reload the time at 100, which would end every game there. The
generated reference, whose cells all take 1 ns, does reload. The module
takes the settled state by default (`GLITCH_LOAD = 0`: no reload at 100),
which fits TP105; `GLITCH_LOAD = 1` reloads as the reference does. Which
one the board does depends on its gate delays: not established.

### Score

C11, B11, A11 are 7490s wired as BCD counters (clock B from QA, R9
grounded, R0 on TLT STR). GTSCR clocks C11; each QD clocks the next. C12b
(J = +5, K = ground, clocked by B11's QD, cleared by /START) sets at the
first tens carry, at 100 points (its /Q is TP108).

### The display multiplexer

D10, C10, B10, A10 (74151) carry bits 0-3 of the digit. Their selects
are 16(V), 32(V), 128(V), so the digit changes every 16 lines:

| 128(V) 32(V) 16(V) | Digit |
|---|---|
| 0 0 0, 1 0 0 | blank (code 15) |
| 0 0 1 / 0 1 0 / 0 1 1 | time units / tens / hundreds |
| 1 0 1 / 1 1 0 / 1 1 1 | score units / tens / hundreds |

Their strobe (TP98) is F11a = NOR(IGNTN, 128(V), /32(V)). F10 (7448, the
TI table) has LT at +5; BI (pin 4, used as an input) is ?DG-STY and 8(V)
through D9c and the gate BI_INV; RBI (TP97) blanks a zero in the tens and
hundreds while the score (score half) or the time (time half) is below
100, through D8 and the gate BLANK_OT.

### Segment windows and /SCRVID

Re-lettered on 22 November 2026 (see "Re-lettered labels" below). The
rows come from the H count inside each 16-pixel cell: a = NOR(2(H),
4(H)) with /8(H), g = 4(H) 2(H) with /8(H), d = 4(H) 2(H) with 8(H); the
upper segments (a, b, f) take /8(H), the lower ones (c, d, e) 8(H). The
columns come from the V count: right column NOR(4(V), 2(V)), left column
4(V) 2(V). H11, H10 and J10 gate each segment with its window, J11 (7430)
joins them, and J10d = NAND(window, J11) is /SCRVID.

The window is K11.12 = 128(H) AND L9b's /Q. L9b (74107, K grounded) has
J = 128(H), clock = 8(H) and /CLR = /H RST: it sets on the fall of 8(H)
at H 144 (at H 128, 128(H) rises through the counter's ripple only after
8(H) has fallen) and is cleared once a line. So the digits are drawn on H
counts 128-143 only, in the dark strip left of the course window (sheet 2
starts it at H 160).

In each 16-line digit band the 8-line column pattern occurs twice; BI
(D9.9 = 8(V), with ?DG-STY) keeps the half with 8(V) high. One digit is
16 pixels (H) by 8 lines (V), with an 8-line gap to the next. On the
rotated monitor (H runs down the screen) the digits stand upright and read
left to right: the score (V 208-255) on the player's left, the time
(V 16-63) on the right. The copies at V 80-127 and 144-191 fall between
the road boundaries, where ?DG-STY blanks them.

### Re-lettered labels

The bracketed letters on the bottom-row labels are blots at 300 dpi (trace
U5). The reading of 19 November (rows V, columns H) drew every digit
across the whole line, one copy every 8 pixels: the garbled sides of the
road on the first MiSTer build, with no readable score or
time. Re-read by function:

| Label | 19 November | 22 November | Loads |
|---|---|---|---|
| 1, 4 (rows) | 1(V), 4(V) | 1(H), 4(H); the 1 is a 2 since 19 December (U6) | L10.1-2, K10.11-12 |
| 8 (rows, lower half) | 8(V) | 8(H) | H10.10, H11.11, K10.9 |
| 8 at D9.9 | 8(V) | 8(V), own riser | D9.9 |
| /8 (upper half) | /8(V) | /8(H) | H11.4, H10.3, H10.1, K10.3 |
| 4, 2 (columns, x≈2837, 2867) | 4(H), 2(H) | 4(V), 2(V) | L10.4-5, K10.5-6 |
| 128 at L9.8 and L10.12 | 128(V) | 128(H), own riser | L9.8, L10.12 |
| 8 at L9.9 | 8(V) | 8(H) | L9.9 |
| L9.10, overlined | [L9_PIN10] | /H RST | L9.10 |

Each of these labels has its own riser on the page, so labels with the
same digits are separate nets (the 19 November netlist had merged them by
name). Evidence:

- The trace review already found that the column pair's glyph leans to V
  (U5); only function had kept it H.
- Sheet 1 makes /8(H) (K4.6) and /H RST (K7.5), and no other sheet reads
  them as transcribed. This reading uses both.
- U7's doubt goes away: BI = 8(V) no longer blanks half of each digit; it
  picks one of the two 8-line copies.
- U20 goes away: the window is horizontal and shows the time and the
  score.
- The probe notes still fit: TP97, TP98 and TP99 are bands of whole lines
  (the V selects); TP120 "a row of dark A segments" and TP127 "rows of
  displayed" numbers are the cell pattern before the window, repeated
  every 16 pixels along the line.
- A photo of a real Wheels screen: sideways
  digits in the dark strip left of the course, stacked along the lines,
  the time near the top of the raster and the score near the bottom, at
  about H 128-143. The simulation now draws that layout.

**U6, settled on 19 December 2026: 2(H).** The 22 November
reading, 1(H), drew each horizontal stroke as two lines with a gap (H 0
and 2 of the cell); on the MiSTer the digits showed double horizontal lines.
With 2(H) each stroke is two adjacent pixels (H
0-1, 6-7, 14-15), as thick as the side strokes. The label's digit has the
hook and foot of a 2 and the photos show solid strokes: trace U6.

## Decided (19 November 2026)

- `DRAWN_WINDOW`: removed on 22 November 2026. With the re-lettered
  labels the drawn window shows both halves; no stand-in is left.
- `GLITCH_LOAD = 0` (default): no reload at 100.

## Timing model

"Settled layers": the counters and flip-flops are registers acting on
their asynchronous inputs by level and on an edge of their clock wire
since the clk cycle before, sampling inputs from before the edge. A
7490's QA -> clock B ripple is taken in one cycle; one counter's QD
clocking the next takes a cycle. L9b samples J and its clear from before
the 8(H) edge: sheet 1 changes 8(H) and 128(H) in one cycle, where on the
board 128(H) follows through the counter's ripple.

## Tests

`tests/tb_sheet_07.v`: sheet 1's module and the
testbench's inputs (GTCNT and GTSCR pulsing once a line, TILT, TLT STR,
/START, IGNTN, ?DG-STY; updated 22 November 2026 for the re-lettered
labels). The module with GLITCH_LOAD = 1
is compared with the reference generated from `docs/trace/SHEET_07.net`:
1 182 692 half pixels, 0 mismatches. On the default module: the time
loads 120, counts down one per GTCNT pulse, OT high below 100, one GMCKLD
pulse at game end and the reload (then 119); with GLITCH_LOAD = 1 the
reload at 100; the score in BCD, Z, SA-SD, C12b's /Q low from 100,
/START and TLT STR; the multiplexer's code per band on every pixel; the
leading-zero blanking; /SCRVID only on H 128-143 with 8(V) high, in both
halves. The reference takes 128(H) through a 3 ns delay, the H counter's
ripple (sheet 1's module changes 8(H) and 128(H) at once).

These tests prove that the module follows the netlist and that the
netlist does what this note says. They cannot prove the readings the
trace marks uncertain.

## Not established

- **U5, U9, U20**: settled by function on 22 November 2026 (above), not
  from the glyphs.
- **GLITCH_LOAD**: the 100 -> 099 race.
- **U2, U3**: the gates BLANK_OT (printed D8 13,12 -> 11, which sheet 9
  uses) and BI_INV (printed C9 9 -> 8, which sheet 1 uses).
- **U7, U8**: the digits of D9.9's label (8) and of the /8 label (or /64).
- **U17, U18**: TP101, TP102, TP104 notes against their leaders; **U21**:
  TP99 has no circle; **U22**: GTSCR is drawn B?TSCR on sheet 6.
- **Power-up state**; **no FPGA build**; not connected in `wheels_game.v`.
