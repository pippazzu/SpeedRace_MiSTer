# Sheet 9 logic: START UP & CREDIT CONTROL

What `rtl/wheels_credit.v` does and why. Source:
`docs/trace/SHEET_09_TRACE.md` (trace and review, 12 November 2026) and the
netlist `docs/trace/SHEET_09.net`. Written on 12 November 2026. Nothing here comes from MAME, another emulator or another core.
Wire names: `docs/NET_NAMES.md`.

## The sheet in short

- A coin fires a one-shot (A3). Its pulse gives **credit** (E9) and counts
  **coins per play** (E8). Three jumpers choose one or two coins per play
  and one or two games per coin.
- With ACTIVE high, the start switch sets **IGNTN** (E10): the game is on.
  IGNTN releases the game-time oscillator (M10), whose pulses leave as
  **GTCNT** once CAMTN has clocked L9.
- **GMCKLD** from sheet 7 ends the game: it clears IGNTN and uses up one
  game of the credit. If extended play was earned (F12), the first GMCKLD
  starts the extended play instead and the second one ends the game.
- A low /TILT rail ends the game and removes the credit at once.
- Four lamps: game over, credit, extended play, and a warning lamp that
  blinks (M9) while CASTOP is high.
- 19 chips, 35 on the chip list so far.

## What the sheet does

### Coin

/COIN (edge pin 5) is pulled up by 10K. A falling edge passes the .001 MF
and pulls A3 pin 2 low for an instant. A3 (555 one-shot) answers with a
high pulse on **COIN** (TP136) that lasts 1.1 × (2.2M + 10K) × .01 MF =
**24.3 ms**. C9 inverts it: the coin clock, low during the pulse.

- **E9** (credit). The low coin clock presets both halves. E9 pin 5 has
  D = ground, E9 pin 9 has D = E9 pin 5, and both are clocked by K11 pin 6
  (game end, below). So a coin gives 1, 1; the first game end 0, 1; the
  second 0, 0. **CRDT** is pad 6 (E9 pin 5: one game per coin) or pad 5
  (E9 pin 9: two games per coin). The /TILT rail clears both.
- **E8** (coins). Clocked by the rising coin clock, that is the end of the
  coin pulse. E8 pin 5 has D = +5, E8 pin 9 has D = E8 pin 5: a two-stage
  shift of ones. Both are held clear while CRDT is low, and CRDT rises at
  the start of the same pulse, so the first coin's end is counted.
  **ACTIVE** is pad 9 (E8 pin 5: after one coin) or pad 8 (E8 pin 9: after
  two). **G.O.** is pad 3 (E8 pin 8) or pad 2 (E8 pin 6).

### Start

/START (edge pin 4, pulled up) clocks **E10** on its falling edge. J =
ACTIVE, K = ground: E10 pin 5, **IGNTN**, goes high if a credit is ready
(TP141). **TLTSTR** = D8 pin 11 = start pressed or tilt.

### Game time

M10 (555 oscillator) is held by its reset pin while IGNTN is low. Its
output (TP142) is gated by L9: L9 is set by the first falling edge of
**CAMTN** during a game, and then **GTCNT** = M10 pin 3 (L6 and H2 make
an AND). M10's control pin hangs on F12 pin 2 through 5.6K (see "The
555s").

### Game end and extended play

- H12 pin 8 = /(GMCKLD · F12 pin 6). J12 pin 8 = H12 pin 8 · /TILT. This
  wire (named GMEND_n here; no drawn label) is the game-end pulse, active
  low. It clears F12's second half, L9 and, through K11 and F11, E10.
  K11 pin 6 is its inverse and clocks E9: one game of credit is used when
  the pulse **begins**.
- F11 pin 8 = /(K11.6 + K11.6 + TILT) is the same as J12 pin 8; the tilt
  term is already in it.
- **F12, pins 8-11** ("extended play earned"): J = ACTIVE, clocked by the
  wire on pin 9 (see U1 below), cleared by J12 pin 6 = /(OT · F12 pin 3)
  · /TILT.
- **F12, pins 1-4** ("extended play running"): J = +5, clocked by H12
  pin 6 = /(GMCKLD · F12 pin 5), cleared by the game-end pulse.
- So, with F12 pin 5 high, a GMCKLD pulse does not end the game (H12
  pin 8 stays high) but sets F12 pin 3. Then OT clears F12 pin 5, and the
  next GMCKLD ends the game.
- **X PLY** = L10 pin 8 = F12 pin 5 or F12 pin 3 (TP140).

### Tilt

The /TILT rail has a 2.2K pull-up and a 1N4004 to +5. The ANTI-STATIC
block's three-lead device pulls it down when edge pin 19 fires it. Low
/TILT clears E9 (CRDT falls, which clears E8, so ACTIVE falls), forces
the game-end pulse (IGNTN, L9 and F12 clear) and raises TILT and TLTSTR.
The module takes the rail as an input; the analog block is not modelled.

### Lamps

B3 (7406) pulls a TIP32's base low through 560 Ω, so a lamp is on when its
B3 input is high: G.O., CRDT, X PLY, and M9's output. M9 (555 oscillator)
runs while **CASTOP** is high.

## The 555s

Each 555 is modelled as its comparators and flip-flop plus a count of
pixels for the time its capacitor takes between 1/3 and 2/3 of the supply
(1 pixel = 139.68 ns). All values come from the drawn parts.

| Timer | Parts | Time | Pixels (parameter) |
|---|---|---|---|
| A3 pulse | 2.2M + 10K, .01 MF | 1.1 RC = 24.3 ms | 174 037 (`A3_PX`) |
| M9 high | 10K + 100K, 5 MF | 0.693 RC = 0.381 s | 2 729 267 (`M9_TH_PX`) |
| M9 low | 100K, 5 MF | 0.693 RC = 0.347 s | 2 481 152 (`M9_TL_PX`) |
| M9 first high | from an empty capacitor | 1.099 RC = 0.604 s | 4 325 785 (`M9_TH1_PX`) |
| M10 low | 5.6K, 5 MF | 0.693 RC = 19.4 ms | 138 944 (`M10_TL_PX`) |
| M10 high | pot + 10K + 5.6K, 5 MF | see below | `M10_TH_PX`, `M10_THX_PX`, `M10_TH1_PX` |

**M10's high time is an estimate with two unknowns.**

1. The GAME TIME pot (500K) is set by the operator (since 23 November
   2026 on the OSD, input `GT_POT_SEL`, `docs/GAME_TOP.md`; setting 0
   keeps the parameters). The defaults assume
   250K, the middle of its travel. This is a stand-in setting, not a
   reading. The ops manual recommends 1 minute 15 seconds of game time for
   a 400-point extension; how many GTCNT pulses a game has comes from
   sheet 7, so the right default can be set when sheet 7 is done.
2. Pin 5 (the 2/3 threshold) is tied to F12 pin 2 through 5.6K. Taking
   the 555's inner divider as three 5K resistors and TTL levels as 3.5 V
   and 0.2 V, the threshold is 3.40 V with F12 pin 2 high and 2.16 V with
   it low. That gives a high time of 0.724 RC normally (0.96 s at 250K)
   and 0.322 RC (0.43 s) while extended play runs: the game clock then
   runs about twice as fast. The direction is certain from the drawing;
   the sizes are an estimate.

A low reset empties the capacitor at once in this model. On the board it
drains through the timing resistors.

## Timing model

This sheet has no pixel clock. Every flip-flop is a register holding the
settled Q of the chip. On each `clk` cycle (57.27 MHz, 17.5 ns;
about one TTL gate delay) a register looks at its asynchronous inputs, by level, and at
the edge of its clock wire since the cycle before. A chain settles one
flip-flop per cycle; the longest chain here (GMCKLD, E9, CRDT, E8, ACTIVE)
takes four.

Two rules were needed to agree with the reference:

- /PR and /CLR act by level, /CLR first (E9 has both).
- A clock edge in the same cycle as the release of a clear or preset is
  lost. The case that occurs: GMCKLD is high and F12 pin 5 rises. H12
  pin 6 falls (F12 pin 12, a clock edge) one gate later, and the clear on
  F12 pin 13 is released two gates later, so the edge comes while the
  clear still holds.

The 555 times are counted on `pxl_cen`. There are no loops to cut.

## Tests

`tests/tb_sheet_09.v`, against `tests/sheet_09_reference.v` (generated
from the netlist; cells in `tests/ttl_ref_cells.v`). Run on 12 November
2026: PASS.

- **Comparison:** seven module/reference pairs (default; pads 4-5; pads
  7-8; pads 1-2; F12 pin 9 on the /START row; two other power-up states),
  36 wires each, after every settled pixel of a directed game and 20 000
  pixels of random input changes, and an eighth pair with the real A3
  time: 175 028 pixels compared in each pair, 0 mismatches.
- **Behaviour**, checked against the probe notes: TP136 (coin pulse),
  TP137 (ACTIVE after one or two coins), TP138 (G.O.), TP139 (CRDT for one
  or two games), TP140 (X PLY), TP141 (start needs ACTIVE), TP142 (game
  clock), TP144 (warning lamp), tilt, and the coin pulse length (174 038
  pixels measured).
- The reference's 555 timing parts are stand-ins in the testbench that
  count pixels as the module does, so the comparison proves the wiring of
  the 555s, not their times. The pairs use times of a few pixels; M10's
  and M9's default times are not simulated.
- For this sheet `ref_7474` and `ref_74107` were made level-sensitive on
  /PR and /CLR (they acted only on the falling edge before), and `ref_555`
  and `ref_7406` were added. Sheet 1's test still passes.

## Not established

- **U1, the wire on F12 pin 9.** Its label reads /START (review), but it
  is drawn apart from the /START row. Taken as /START, X PLY rises at
  every start, which test point 140 contradicts ("Rises HI when extended
  play score is reached"), and every game gets extended play. Sheet 11
  outputs /ST XPLY ("SET XTRA PLAY") and no sheet's index reads it. The
  module therefore has a separate input for this wire (`NET_START_n`), and
  the game top chooses. Both connections are tested. Settle it
  on sheet 11's trace, or on a real board.
- **U10, L9's clock: CAMTN or CRMTN.** The label on L9 pin 12's riser
  is one blot, crop (3100,795,3210,840) of `wheels-sch-p09.png`; its
  second letter can be A or R. L9 is a 74107 and acts on the falling
  edge. As CAMTN (sheet 2 B4.3, high while the car moves) it is set when
  the car first stops, that is at the first crash, and the game time
  stands at 120 until then, as seen on the MiSTer on 24 November 2026. As
  CRMTN (B4.6, CAMTN's complement, with no
  reader on any sheet: sheet 2 U8) it is set when the car first moves
  after the start. The netlist keeps the label as first read; the game
  top joins L9's clock to CRMTN (`L9_CLK_CRMTN` = 1, `docs/GAME_TOP.md`),
  settled on behaviour on 24 November 2026. Uncertain as a
  reading.
- **U4, the G.O. jumper.** As drawn and as the ops manual says (1-3 with
  7-9), the G.O. lamp does not go out with the first coin. `JP_GO`.
- **U3:** the sheet draws CRDT's jumper on pads 4-5, the ops manual's
  sketch on 4-6. The default is the manual's "1 Coin per Play".
- **Power-up.** The board has no reset, and E8, E9, F12, E10 and L9 can
  start either way. The `INIT` default is all clear.
- **M10's times** (above), and the capacitor's discharge on reset.
- **The ANTI-STATIC block** and the tilt switch on edge pin 19: analog,
  not modelled; the module starts from the /TILT rail.
- **Events in the same instant.** When two independent inputs change
  within one gate delay (a coin pulse ending as GMCKLD rises), the board's
  answer depends on gate delays that the drawing does not give. The
  testbench keeps independent events half a pixel apart.
- **Switch bounce** on the coin and start switches is not modelled; A3's
  one-shot covers the coin switch, and E10 ignores repeated starts.
- **The cut right edge:** probe notes 142-144 are incomplete. No wire of
  this sheet is known to be lost.
- **No FPGA build:** the module is not wired into the game top yet (its
  inputs OT, GMCKLD, CAMTN and CASTOP come from sheets that are not
  transcribed).
