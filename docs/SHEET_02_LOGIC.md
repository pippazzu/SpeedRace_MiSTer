# Sheet 2 logic: COURSE GENERATION & SPEED CONTROL / VIDEO SUMMATION

What the circuit of sheet 2 does, from the trace
(`docs/trace/SHEET_02_TRACE.md`, 15 November 2026, reviewed
18 November 2026) and its netlist. The code is `rtl/wheels_course.v`; the
tests are in `tests/tb_sheet_02.v`. Nothing here comes from MAME or another emulator. Readings marked U<n> are open items of the
trace.

## The sheet in short

- **C car stop (C3, D3).** CASTOP is high in game over and after a crash;
  it falls on the first frame (at the rise of 128(V)) on which the player
  is in low gear.
- **Speed bar (A4) and C car in motion (B4).** Sheet 10's DSPED1 and
  DSPED2 pulses start at /V RST and last longer the faster the car goes;
  A4 makes from them a bar at the top of each frame, low on every line where
  both are high. B4 latches "in motion" (CAMTN) on the first bar and
  clears it while the car is stopped. TH (E4 pin 4) is the bar inverted.
- **Course counter (J5, J6, J9, L5).** An 8-bit counter clocked by the
  pixel clock. It runs from its load value to 255, wraps once to 0 and
  runs to 255 again, then loads. Load value 0x39 gives a cycle of
  (256 - 57) + 256 = **455 pixels, one line** (U2). On a bar line the
  load value is 0x38 and that cycle is 456: the whole course pattern moves
  one pixel to the right for each line of the bar, every frame. At speed
  zero it stands still. So the speed of the scrolling is the width of the
  bar.
- **Boundaries (J4, H4, K5, H2).** Lines 64-65 (upper boundary, H4.8) and
  206-207 (lower boundary, K5.8) from the V count; 16-line bars below the
  upper one (CRSBR, lines 64-79) and above the lower one (CRSBL, lines
  192-207) for sheet 3; the latch H2 is low between the two boundaries
  (inside the course) and high outside (?DG-STY, to sheet 7).
- **Course window (L5, L6).** Open (L5 pin 2 high) from H count 160 to
  the end of each line; closed from H RST to 160.
- **Columns and hay bales (L6, K7, HAYBALE, K6).** J6's lowest bit makes
  16-pixel light and dark columns that move with the course, inside the
  window (L6.11, TP29). Outside the course (H2 high), on the lines where
  8(V) is high and was high at the previous 2(V) edge (K7, the HAYBALE gate), where J6's
  three bits are zero (16 pixels in every 128), the hay bales light up
  (K6.6, L6.6, through the 2.7K).
- **Car and course video (H3, E3, K1, D3).** E3 darkens the picture for the
  R cars, the C car and the boundary lines where the columns cross them;
  K1 can invert it (its second input, U6, is unknown); D3 blanks it; F4
  pins 4-6 combine it with the score video (/SCRVID) for the 820 ohm.
- **Video summation (F4, E4, four resistors).** 2.7K: hay bales. 2.2K:
  the course inside the window and between the boundaries, gated off
  during sync. 820 ohm: cars, boundaries and score. 270 ohm: /COMP SYNC
  (U5). One bus, coupled to VIDEO OUT by 4.7 MF.

## What the sheet does

### C car stop

D3 (7427, pins 3-5) is a NOR of COIN, /IGNTN and CRASH (U10): high only in
a game (IGNTN), with no coin pulse and no crash (TP16: "LO during game over
going to HI during game. Pulses LO during crash"). Its output clears C3
(74107, pins 1-4, 12, 13). C3's J is LO SHFT, K is ground, and its clock
is /128(V): on its falling edge, once a frame when the V count reaches 128,
C3 sets if the shifter is in low gear. CASTOP is C3's /Q (TP17: "HI during
game over going to LO during game. Rises HI during crash"). So after a
crash the C car stays stopped until the player shifts down to low gear.
Sheets 9 and 10 read CASTOP.

### Speed bar and C car in motion

A4 (pins 1, 2, 13 to 12) = NAND(DSPED2, DSPED1, /V RST). Sheet 10 starts
DSPED1 and DSPED2 at /V RST and makes them longer with speed, so A4.12
(called SPEED here) is low on the first lines of the frame for as long as
both last: TP18, "Dark horizontal bar increases in width as control car is
accelerated". TH = E4.4 = SPEED and /V RST (B4 12, 13 to 11, then E4), TP19
"Similar to TP18", labelled "~ C CAR SPEED".

B4 pins 1-6 are a NAND latch with SPEED on one side and C3 Q on the other.
A bar sets CAMTN (B4.3, "C CAR IN MOTION"); while C3 holds the car stopped
(Q low) the latch is forced to CRMTN = 1, CAMTN = not SPEED. So CAMTN rises
on the first speed pulse after the car may move, stays high while it moves,
and follows the bar while it is stopped. CRMTN (B4.6, U8) is its
complement; which sheet reads it is not known. Sheets 8 and 9 read CAMTN.

### Course counter

J5 (low nibble) and J6 (high nibble) are 74161s on CLK, sheet 1's pixel
clock, counting on its rising edge. /CLR is tied high; J5 always counts,
J6 counts when J5 carries (ENP from J5's RCO). J9 = NAND(J5 RCO, J6 RCO,
L5 pin 5) loads both at count 255 when L5 Q is high. L5 (pins 5, 6, 8-11,
J = K = 1) toggles when J6's carry falls, that is each time the count
leaves 255. So the counter loads at every second pass through 255:

    load 0x39 ... 255  (199 pixels, L5 Q low)   -> 0
    0 ............ 255  (256 pixels, L5 Q high) -> load

199 + 256 = 455 = one line of sheet 1. The data inputs are J5 = 1 0 0 S
(D C B A, S the speed wire) and J6 = 0 0 1 1 (U2: the digits are blots;
the placement is the only one that gives a stationary course at zero
speed). With S = 0 on the bar lines the load is 0x38 and the cycle 456,
so the pattern is one pixel later on every following line: k bar lines
shift the course k pixels a frame. At 60 frames a second, a bar of 40
lines moves the course 2400 pixels a second, more than five screen widths.

The probe notes fit, counting 16 pixels to half an inch: TP20 (J5 carry,
one pixel in 16, "narrow light vertical lines"), TP21 (J6 carry, 16
pixels twice a line, "two vertical columns approximately ½ inch wide"),
TP22 (L5 Q, 199 and 256 pixels, "wide light and dark vertical columns"),
TP23 (/LOAD, one pixel a line, "thin dark line"), all "moving with course".
The troubleshooting tables say J9 fails as "Track motion fast in low
shift" and J6 as "No vertical lines in boundaries".

### Boundaries

J4 (7425, both halves, strobes high) decodes two 16-line bands of the V
count: pins 1-6 = NOR(128(V), 32(V), /64(V), 16(V)), high on lines 64-79,
and pins 8-13 = NOR(32(V), 16(V), /64(V), /128(V)), high on lines 192-207
(TP26: "Light horizontal bar ½ inch wide and above lower boundary of
course"). H4 = NAND(J4.6, /2(V), /4(V), /8(V)) is low on lines 64-65 (TP25,
the upper boundary); K5 = NAND(J4.8, 8(V), 4(V), 2(V)) is low on lines
206-207 (TP27, the lower boundary). U1: the bottom-row labels are blurred;
these line numbers follow from the readings there.

H2 pins 8-13 are a NAND latch: the upper boundary pulls H2.8 low, the
lower one high. So ?DG-STY (H2.8, U9) is low from line 64 to 205, inside
the course, and high from 206 to 63, outside it. Sheet 7 reads it (the
score and time must be drawn outside the course: H2, H3, H4, J4 and K5 all
fail as "no score and timer display" in the troubleshooting tables).

J4.6 (with a .01 MF to ground, U12) and J4.8 leave the sheet as CRSBR and
CRSBL to sheet 3 (U7).

### Course window, columns, hay bales

L6 pins 8-10 = NAND(32(H), 128(H)) clears L5 (pins 1-4, 12, 13) at H count
160; H RST's falling edge sets it again at the start of the line (J = 1,
K = 0). So L5's /Q (the window) is high from H count 160 to the end of
the line.

L6 pins 11-13 = NAND(window, J6 QA): inside the window, columns 16 pixels
light and 16 dark that move with the course (TP29, "Light and dark
vertical columns approximately ½ inch wide inside course"; U3).

K7 (7474, pins 8-13) samples 8(V) on the rising edge of 2(V); the HAYBALE gate (printed K3; a 7410 section whose package is not settled, K9a being the only free one: trace U15) = NAND(
?DG-STY, K7 Q, 8(V)) is low outside the course on the lines where 8(V) is
high and was already high two lines before: 6 lines in every 16. K6 =
NOR(HAYBALE, J6 QA, QB, QC) is high there where J6's three bits are zero (16
pixels in every 128): the hay bales (TP24, "Intensifies hay bales"). L6
pins 4-6 gate them with the window and E4 pins 12-13 drive the 2.7K
(TP30, "Inverts hay bales"). U14: if K7's output is /Q instead of Q, the
bales are on lines 8 and 9 of every 16 (8(V) high, K7 still holding the 0
sampled before it rose): 2 lines, as wide as the course boundaries.
(Corrected on 22 November 2026; this note said "the other
lines of the 16" before.) Two photos of a real Wheels screen show the
marks as thin as the road-edge dashes, which fits /Q. That is evidence
of behaviour, not a reading; see `docs/SPEED_RACE.md`, "A real Wheels
screen against the core and Speed Race".

### Car and course video

H3 = NOR(upper boundary, columns) and NOR(lower boundary, columns): high
on a boundary line where a column is light. E3 (7425, pins 8-13) = NOR of
those two, R CAR and C CAR: low (dark) wherever a car or a lit boundary
dash is (TP28, "Darkens R Cars, C Ca[r ...]"). K1 XORs it with the input
at K1.2 (U6), D3 pins 1, 2, 12, 13 adds V BLNK and H BLNK, E4 pins 10-11
inverts; F4 pins 4-6 = NAND(/SCRVID, that): its output drives the 820 ohm.

F4 pins 8-10 = NAND(?DG-STY, window) (TP31, "Dark rectangles over
[...]"); F4 pins 11-13 = NAND(that, /COMP SYNC) drives the 2.2K.

### Video summation

| Resistor | Driven by | Conductance |
|---|---|---|
| 270 ohm | /COMP SYNC (U5) | 3.70 mS |
| 820 ohm | F4.6: cars, boundary dashes, score, blanking | 1.22 mS |
| 2.2K | F4.11: course region, off in sync | 0.45 mS |
| 2.7K | E4.12: hay bales | 0.37 mS |

The four join on one bus, which reaches VIDEO OUT through a 4.7 MF
capacitor (+ on the resistor side). The open-circuit level of the bus is
the conductance-weighted mean of the four logic levels; `VIDEO_LEVEL` in
the module gives it as 0-255 (all high 255, sync low alone 0, sync high
alone 164). The monitor's input impedance is not drawn, so real voltages
are not established (U13).

## Timing model

"Settled layers": every wire is evaluated as it is once the gates have
settled, and the comparison with the reference is made at the end of
each half pixel.

- The system clock is four times the crystal; each half pixel (one
  crystal cycle) is four clk cycles. Sheet 1 changes CLK and the counts on
  `cen_xtal`.
- Each flip-flop is a register. On every clk cycle it acts on its
  asynchronous clear by level and on an edge of its clock wire since the
  cycle before. What it samples on an edge is its input as it was before
  the edge (a copy one clk cycle old): on the board, sheet 1's count bits
  change a few gate delays after the clock wires the chips here see.
- J6's carry, made by J6 itself, clocks L5 one clk cycle after J6 counts.
  The longest chain (CLK, J6, L5, J9) is three clk cycles, inside the
  half pixel.
- **Loop cuts.** The NAND latches B4 and H2 are register pairs that take
  their settled state in one clk cycle. Their two inputs are never
  released at the same moment here (SPEED rises at the end of the bar, C3
  sets at line 128; the two boundaries are 140 lines apart), which is the
  only case where the board's result would depend on gate delays.
- No 555 or RC network on this sheet sets a time. The .01 MF on J4.6 and
  the 4.7 MF on VIDEO OUT are not modelled.

## Tests

`tests/tb_sheet_02.v`:

- Sheet 1's own module makes CLK and the counts at the core's rate and
  feeds the module and the reference generated from
  `docs/trace/SHEET_02.net`. 42 wires (every gate, flip-flop and latch
  output, J5's count, J6's outputs) are compared at the end of every half
  pixel: 2 411 900 half pixels over 11 frames, 0 mismatches. The scenario:
  game over, game start in low gear, speed bars of 0, 5 and 37 lines,
  random R CAR, C CAR, K1.2 and /SCRVID, a crash.
- Behaviour on the module: the course stands still at speed zero and moves
  exactly 5 and 37 pixels a frame (measured by the H position of /LOAD on
  line 150); boundaries on lines 64-65 and 206-207 only; ?DG-STY low inside
  the course and high outside; the window opening at H count 160; 16-pixel
  columns; CASTOP high in game over and after a crash, low after LO SHFT;
  CAMTN latched by the first bar and low when stopped; TH high outside the
  bar.

These tests prove that the module follows the netlist and that the
netlist does what this note says. They cannot prove the readings the
trace marks uncertain.

## Not established

- **U1, the bottom-row labels**: which count bits feed the boundary
  decodes, the window, C3 and K7. The line numbers and the H count 160
  above depend on them.
- **U2, J5/J6's load value**, settled by function (a stationary course at
  speed zero), not by the glyphs; and the direction of motion (one pixel
  later per bar line) follows from it.
- **U3, U14**: which J6 output feeds the columns, and whether K7's output
  is Q or /Q (which lines the hay bales are on).
- **U5, U6**: the sync label on the 270 ohm and F4.13, and the input at
  K1.2 (an inversion of the car video, perhaps for the crash flash). The
  module has `NET_K1_PIN2` as an input; nothing drives it yet.
- **U7, U8, U9**: CRSBR/CRSBL, CRMTN and ?DG-STY are named by readings
  that the sheets reading them (3, 7, and an unknown one for CRMTN) must
  confirm.
- **The video levels** (U13), the .01 MF on CRSBR (U12) and the edge pin
  of VIDEO OUT (U11).
- **The power-up state** of C3, both L5 halves, K7, J5/J6 and the two
  latches. `INIT` and `INIT_COUNT` set it (all stopped, count 0x39).
- **Not connected** in `rtl/wheels_game.v`: CRASH, R CAR, C CAR, /SCRVID
  and K1.2 come from sheets not transcribed yet; the game top still shows
  the test pattern.
- No FPGA build with this module yet; nothing seen on a screen.
