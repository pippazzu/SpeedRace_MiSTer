# Sheet 10 logic: CONTROLLED CAR SPEED GEN. & CONTROL

Written on 15 November 2026 from
`docs/trace/SHEET_10_TRACE.md` (trace 13 November, independent review
15 November 2026). Nothing here comes from MAME, another
emulator or core. Voltages below are worked out from
the drawn values with the model's data-sheet levels (LM3900 input at
−0.23 V, output −0.6 to 3.5 V; see "Not established").

## The sheet in short

The controlled car is the player's car. This sheet turns the accelerator
pedal and the two-speed shifter into a **speed voltage** (C1.5, also the
analog RPM to the tachometer), and turns that voltage into a **pulse width
once per frame**: DSPED1 and DSPED2 both start at /VRST; DSPED1 lasts a
fixed time set by the 50K "C CAR SPEED ADJ" pot (the top speed), DSPED2
falls earlier the lower the speed. A sheet not traced yet presumably
counts the time both are high. Around that it makes **CRSH EN** (high
above a speed threshold, TP147), **BD SHFT** (about 3 s after shifting up
too early) and takes **CASTOP** (stop the car).

## What the sheet does

### The accelerator node N1

The pedal is a 5K pot on sheet 11 between −0.7 V (edge pin 17) and a
supply row of sheet 11 (taken as +5 V, a stand-in). Its wiper (edge pin
18, ACCELERATOR) charges the 10 MF at N1 through 100K and discharges it
through 27K and a 1N914 as well: the speed builds with a time constant of
about 0.85 s (100K against the 470K into C1) and falls about four times
faster when the pedal is released. Two 4016 switches pull N1 down:
C2 through 330 Ω while **CASTOP** is high (the speed collapses in a few
ms) and E2 switch d through 33K while **BD SHFT** is high (the speed sags
to about 1.2 V at full pedal).

### C1: the speed voltage

C1 amplifier a is a Norton follower: its two 2.7M bias resistors cancel
and its 470K input and 470K feedback make C1.5 ≈ N1 (up to the output
limit, about 3.5 V). Its − input has a second feedback branch: 470K to
node T, then a capacitor (value unreadable, U5) to node X. E2 switch c
joins X to C1.5 in high gear; E2 switch a puts a 10K across the capacitor
when E1.10 is high (in low gear, or with CASTOP).

- **Low gear:** switch c off, the branch carries no current, C1.5 = N1;
  switch a keeps the capacitor discharged.
- **Shifting up:** switch c closes with the capacitor empty, so C1.5 drops
  at once to half of N1, then rises back to N1 with a time constant of
  2 × 470K × C (3.1 s with the 3.3 MF stand-in). In high gear the speed
  responds that much more slowly.

C1.5 is also RPM: through the 5K "RED LINE ADJ" rheostat to edge pin 11
and the 1 mA tachometer (ops manual: set to 8000 RPM in low gear).

### DSPED1, DSPED2: A2 and F1 amplifier b

A2 is a one-shot triggered by /VRST (sheet 1, one line per frame). Its
capacitor (0.1 MF, node B) charges from +12 V through the 50K rheostat;
at 2/3 of 5 V A2 ends and discharges it through 270 Ω. DSPED1 (A2.3,
TP146) lasts 0.325 × R × 0.1 MF: 0.30 ms (4.7 lines) at 10K, 0.80 ms
(12.6 lines) at 25K, 1.66 ms (26 lines) at 50K. This is "MAX SPEEDS OF C
CAR", and the ops manual's high gear speed adjustment ("to increase
speed, rotate counter-clockwise").

F1 amplifier b compares the speed current, C1.5 through 440K (both 220K)
into its + input, with node B's ramp through 280K (U6) into its − input.
DSPED2 (F1.4, TP145) is high until the ramp current passes the speed
current, so it falls later at a higher speed; after A2 ends, B is back
near 0 V and DSPED2 high again. E2 switch b shorts one 220K in high gear,
doubling the speed current: at the moment of an up-shift that exactly
offsets C1.5 dropping to half, so DSPED2 does not jump, then it grows as
C1.5 recovers. At full pedal in low gear DSPED2 falls at 60 % of DSPED1
(7.5 of 12.6 lines at 25K); in high gear the ramp never catches up and
the width is all of DSPED1: the top speed is the pot's.

A 470K from node P into F1.3 adds the slow wobble described next.

### F1 amplifier c and nodes Q, P

F1 amplifier c with 6.8M hysteresis, 1.0M from node Q to its − input and
100K from its output back to Q (100 MF) is a slow relaxation oscillator:
Q swings between about 0.5 and 1.1 V, with a period of several seconds.
Node P is coupled to Q by 10 MF, clamped by a 1N914 at about −0.35 V,
and feeds F1.3 through 470K, so DSPED2 wanders by a few per cent. With
CASTOP, F2 switch a shorts Q through 270 Ω; when CASTOP ends, Q climbs
back and P, pushed up through the 10 MF, holds the speed a little lower
for a few seconds. What this is for in the game is not on the sheet; it
is modelled as drawn.

### E1: crash enable, low shift, bad shift

- **E1 amplifier c** (E1.9) is high when C1.5 is above about 1.44 V
  (150K against 470K from +5).
- **E1 amplifier a** (CRSH EN, TP147) follows E1.9 with 680K hysteresis;
  CASTOP through 820K (U7) on its − input keeps it from rising, but with
  820K does not force it low (with 220K it would).
- **E1 amplifier d** (E1.10) is high while LO SHFT or CASTOP is high: it
  closes E2 switch a.
- **E1 amplifier b** (E1.4) compares C1.5 through 220K (plus 1.0M from
  +5) with a pulse through 470K and .033 MF (U9) from the HI SHFT row. A
  rising HI SHFT (an up-shift) gives a pulse of about 11 µA decaying in
  15 ms; if C1.5 is below about 1.27 V, E1.4 goes low and triggers D2.

### D2: BAD SHIFT

D2 is a one-shot: trigger E1.4, reset HI SHFT, 470K + 100K and 4.7 MF:
BD SHFT lasts about 2.9 s, unless the driver shifts back down (reset).
It closes E2 switch d: the 33K pulls N1 down.

### The shifter (U11)

Each shift line has a 2.2K pull-up and goes to the shifter on sheet 11.
The circuit only makes sense if **HI SHFT is high in high gear and LO
SHFT high in low gear**: then low gear gives about 60 % of the top speed
with a quick response, high gear the full speed with a 3 s lag, and an
early up-shift is punished (troubleshooting tables: E2 "Fast track motion
in low shift", F1 "Very fast track in low shift"). This is inferred from
the circuit, not read from a drawing of the shifter.

## The analog model

### Choice

A stepped, fixed-point difference equation (explicit Euler), in
`scripts/speed_model.py`; `rtl/wheels_speed.v` does the
same integer arithmetic, bit for bit.

- **State:** N1, C1's feedback capacitor (T − X), Q, P − Q, the bad-shift
  capacitor Z, D2's capacitor (once per line); node B (every pixel).
  The comparators and flip-flops are registers.
- **C1** is algebraic: from the current balance at its − input,
  C1.5 = N1 in low gear and C1.5 = (N1 − VIN − (T − X))/2 + VIN in high
  gear, clamped to the output swing; the capacitor's current follows.
- **LM3900 inputs** sit at VIN; each comparator compares the sums of the
  currents V/R into its two inputs, an input that would take a negative
  current gives none.
- **Diodes** are ideal with a 0.35 V drop (the 1N914 at 1–100 µA); the
  P clamp moves the charge between the 10 MF and the 100 MF exactly.
- **4016 switches** are their control wire plus RON (1 kΩ) in series.
- **555s** are their two comparators at 1/3 and 2/3 of 5 V and their
  flip-flop: reset, then trigger, then threshold.

### Rates and numbers

- Slow step: one line, 455 pixels = 63.556 µs. The fastest slow time
  constants (N1 through 330 Ω + RON, 13 ms; the bad-shift capacitor,
  15.5 ms) are more than 200 steps. The step is computed during the line
  by a sequencer with one multiplier (32 steps of three clk: operands,
  product and result registered for timing) and committed
  at the next tick: a slow input acts one line (64 µs) late.
- Fast step: one pixel, 139.68 ns, for node B (discharge 27 µs = 193
  steps; charge ≥ 1 ms) and the DSPED2 comparator, so DSPED widths have
  pixel resolution. Four multipliers.
- Fixed point: 1 LSB = 2⁻²⁶ V (range ±32 V); rate constants dt/RC and
  ratios Q2.30; comparator currents V × 2⁴⁰/R in 64 bits. Every product is
  rounded on its own, in the same order in Python and Verilog.
- The line counter is the module's own (from `pxl_cen`), not sheet 1's.

### How it was checked

`tests/test_speed_model.py`, 15 November 2026:

1. **Verilog = Python** on every line of a 12 000-line (0.76 s) drive:
   all slow state, node B and the DSPED pixel counts. Passes.
2. **Python against ngspice-47** on the drawn circuit
   (`scripts/spice_sheet10.py`): every part of the trace with its value;
   LM3900 as diode inputs to −0.7 V and a current-comparing output stage,
   555 and 4016 behavioural from the data sheets, 1N914 as the usual
   1N4148 model. Two long runs (6 s: floor the pedal in low gear, shift
   up at 2 s, release at 4 s, CASTOP 5.0–5.3 s; 4.5 s: shift up at 0.4 s,
   a bad shift) and twelve constant-speed runs (N1 0.5 to 3.0 V, both
   gears). Worst differences: N1 65 mV, C1.5 31 mV, Q 37 mV, P 39 mV,
   D2's capacitor 1 mV; edges: BD SHFT 0.401–3.344 s in SPICE, matched
   within 30 ms; CRSH EN within 30 ms; F1.9 within 0.25 s (its threshold
   moves with the LM3900 input voltage); DSPED1 within 0.24 %, the time
   both DSPEDs are high within 1.7 %.
3. The two data-sheet levels VIN and VD were set (−0.23 V, 0.35 V) to
   match the SPICE diode models; with VD = 0.6 V the released-pedal tail
   of N1 was 0.17 V off.

What this proves: the model computes what the drawn circuit computes,
given the SPICE device models. It does not prove the device levels of the
real board, nor the values the trace could not read.

### Parameters that only the real game can settle

| Parameter | Default | What it sets |
|---|---|---|
| `VR_A2` | 25K (mid-way) | the 50K high gear speed pot: DSPED1, the top speed. Since 23 November 2026 the game top can choose other settings at run time (input `VR_A2_SEL`, OSD "Speed adjust"; `docs/GAME_TOP.md`); 0 keeps this parameter |
| `VACC_HI_MV` | 5000 | the pedal pot's top end (sheet 11 row not identified) |
| `C_T_X` | 3.3 MF | U5: the high-gear lag (3.1 s); alternatives 1, 2.2, 10, 22 MF |
| `R_F1_3_B` | 280K | U6: speed scaling of DSPED2; 270K or 220K |
| `R_E1_6_CA` | 820K | U7: whether CASTOP forces CRSH EN low; 220K or 120K |
| `R_E1_12_LO` | 180K | U8; 280K changes nothing in the decisions |
| `R_E1_3`, `R_E1_3_Z`, `C_Z_HI` | 5.6M, 470K, .033 MF | U9: the bad-shift speed threshold and pulse |
| `VIN_MV`, `VOH_MV`, `VOL_MV`, `VD_MV`, `RON`, `VCA_MV` | −230, 3500, −600, 350, 1000, 3500 | data-sheet levels (U12) |

## Tests

- `tests/tb_sheet_10.v`: the module against the pin-wired reference on
  13 signals after every pixel (the reference fed with the module's
  analog state, so this checks the logic wiring and the 555s), and the
  behaviour of TP145–TP147, BD SHFT and CASTOP.
- `tests/test_speed_model.py`: the three checks above.
- Lint: Verilator clean.

## Not established

- Every reading in the trace's Unresolved list (U1–U13); the values U5–U9
  are parameters.
- **The shifter's polarity** (U11): inferred from the circuit.
- **The pedal pot's top voltage** and the LM3900, 1N914 and 4016 levels:
  data-sheet stand-ins, chosen to agree with the SPICE models, not
  measured.
- **What reads DSPED1, DSPED2, CRSH EN, BD SHFT and RPM**: sheets not
  traced yet; `docs/NETS.md` finds no other sheet with these labels.
- **CASTOP's driver** and the power-up state (all capacitors empty here).
- **Not connected in `wheels_game.v`**: its inputs do not exist in the
  game top yet. No FPGA build includes it yet; its four pixel
  multipliers and the sequencer have not been through Quartus timing.
  *Superseded 20 November 2026:* connected. The first build failed timing
  here; the sequencer is now
  pipelined (above) and the pixel path (`vb`, `a2q` into `vb`, `a2q`,
  `dsped2`) has an 8-cycle multicycle constraint in `Wheels.sdc`, since
  those registers load only on `pxl_cen`, once in 8 clk.
