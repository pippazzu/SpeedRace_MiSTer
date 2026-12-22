# Sheet 6 logic: SCORE COUNT / AUDIO GEN.

What the circuit of sheet 6 does, from the trace
(`docs/trace/SHEET_06_TRACE.md`, 19 November 2026, reviewed the
same day by an independent reading with no wiring change) and its
netlist. The code is `rtl/wheels_audio.v`; the tests are in
`tests/tb_sheet_06.v`. Nothing here comes from MAME or another emulator. Readings marked U<n> are open items of the trace.

The sheet is mostly analog. This note and the module cover what leaves
the sheet as logic: the score pulses and the crash timing. The sound
(motor tone, crash noise, the output amplifier) is in `docs/SHEET_06_SOUND.md`.

## The sheet in short

- **Score count**: an LM3900 oscillator (F1 a and d with the CD4016 F2)
  whose rate follows the engine speed (sheet 10's RPM voltage) and is
  higher in high gear. Gated by TRIPP (F3c), its pulses are GTSCR, the
  score clock of sheet 7.
- **Crash timing**: when R CAR, C CAR and CRSH EN are all high (A4c, a
  collision while crashes are enabled), the 555 B2 fires for about 0.25 s;
  its start fires the 555 D1, whose 1.1 s output is CRASH (to sheet 2).
  F4a and F3d make two more outputs from them (labels unreadable, U9).
- **Sound**: two LM3900 oscillators (C1 b/c/d with C2) make
  the motor tone, rising with RPM, switched by BD SHFT and CASTOP; a
  low-pass filter around the 741; a zener noise source and four 2N3394
  stages on the +16 V rail make the crash noise, gated by B2; both meet at
  the LM380's input, with the 5K AUDIO VOL. pot, and drive AUDIO OUT.

## The score oscillator

F1a is an integrator: its 0.47 MF Mylar capacitor is charged down by the
current from node S (the RPM wire less a 1N914) through 820K, plus 470K
more through F2b while HI SHFT is high, and up by +5 through 47K and F2a
while F1d's output is high. F1d is a comparator with hysteresis: its +
input has 470K from +5 and 270K from its own output, its - input 100K from
F1a's output. With the LM3900 constants of sheet 10's model (inputs at
-0.23 V, the -0.7 V row being the chips' ground; output 3.5 V high, -0.6 V
low) F1a's output swings between 0.746 V and 2.264 V. The period is the
slow down-ramp plus the short up-ramp:

| Node S (RPM - 0.6 V) | Gear | Period |
|---|---|---|
| 0 V | low | 2.55 s |
| 1.4 V | low / high | 0.37 s / 0.14 s |
| 2.6 V | low / high | 0.21 s / 0.08 s |

So the score climbs faster with speed and in high gear (TP95 "pulse rate
varies"). Because the inputs sit 0.23 V below ground, a small current flows
even with RPM at 0: about one point in 2.6 s at standstill, unless TRIPP
(U2: perhaps /IGNTN) blocks it. Not established on a real board.

GTSCR = NOR(F1d's output, TRIPP): a fall per oscillator cycle, which sheet
7's 7490 counts.

## The crash timing

B2 (555 monostable, trigger A4.8): 82K and 3.3 MF from about 0.8 V (the
1N914 into pin 7 holds the capacitor there between pulses) to 2/3 of 5 V,
0.250 s. While the trigger stays low the output stays high. D1, triggered
by E4.2 (B2's output inverted) at the start of B2's pulse: 120K and 10 MF,
1.109 s: CRASH. S6OUTR = NAND(CRASH, /B2) is low from the end of B2's pulse
to the end of CRASH; S6OUTL = NOR(/B2, D4) is high during B2's pulse while
D4 is low (TP93, TP94).

## Timing model

The 555s are registers with the 555's priority (trigger, then threshold),
their capacitors counted in pixels. F1a's output is a signed fixed-point
voltage (2^32 per volt) stepped once a pixel by (I+ - I-) x dt / C, each
current a voltage times a constant dt / (R C) in Q32; F1d is a register
with the two thresholds. The sound section's outputs are held low and
AUDIO OUT has no model.

## Tests

`tests/tb_sheet_06.v`: the module against the reference
generated from `docs/trace/SHEET_06.net`, its analog inputs driven from
the module's decisions: 3 097 672 half pixels, 0 mismatches. With the 555
times shortened and the oscillator constants scaled by 64, the periods
match the formula within 0.4% in low and high gear, at two speeds and at
standstill; TRIPP blocks GTSCR; the crash chain and its times; S6OUTR and
S6OUTL.

These tests prove that the module follows the netlist and that the
netlist does what this note says. They cannot prove the readings the
trace marks uncertain, nor the LM3900 constants (taken from sheet 10's
model, which was checked against ngspice).

## Not established

- **The standstill trickle** and the exact rates (LM3900 input voltage,
  output swing, switch resistance, the 100K's load on node S).
- **U2** TRIPP; **U3** GTSCR (drawn B?TSCR) and CRASH; **U9** the two
  bottom-right outputs, their labels and destinations; **U5** CASTOP or
  CRSTOP; **U6** the score diode's direction; **U10** the LM380's input
  pins and ground bracket; values **U7, U8, U12, U13**.
- **The sound** and the edge pin of AUDIO OUT (U16).
- **Power-up state**; **no FPGA build**; not connected in `wheels_game.v`.
