# Sheet 11 logic: EXTENDED PLAY & ADDED CARS

What the circuit of sheet 11 does, from the trace
(`docs/trace/SHEET_11_TRACE.md`, 19 November 2026, reviewed the
same day by an independent reading with no wiring change) and its
netlist. The code is `rtl/wheels_extplay.v`; the tests are in
`tests/tb_sheet_11.v`. Nothing here comes from MAME or another emulator. Readings marked U<n> are open items of the trace.

## The sheet in short

The sheet reads the score's hundreds digit (SA-SD, from sheet 7's A11)
and makes two things from it:

- **extended play**: through the DIP switch B12, a line /ST XPLY ("SET
  XTRA PLAY") that is low while the hundreds digit equals the switch
  position that is on;
- **added cars**: /ADCAR1 and /ADCAR2, which force sheet 5's car programs
  on: one more car from 200 points, another from 300 (alternating with the
  program counter) and for good from 400.

It also draws the edge connector and the cabinet: the pots, switches,
lamps, meters, speaker and power supply. Those are in the netlist and the
trace (edge connector table) and settle the far ends that earlier sheets
left open: STEER (edge pin 23) is the wiper of a 25K pot wired as a
rheostat from +5 V; ACCEL. (18) is the wiper of a 5K pot between +5 and
-0.7 V; VIDEO OUT is edge pin 20; the tilt switch (19) goes to +5.

## What the sheet does

### The digit decode

A12 (7445, BCD-to-decimal, open-collector outputs) takes SA SB SC SD on A
B C D (SB is printed "SA": U1; SD's pin is under a blot: U2). Output n is
low while the hundreds digit is n; outputs 0, 1, 8 and 9 are not drawn,
and codes 10-15 leave every output off.

### Extended play

DIP positions 2-7 join A12's outputs 2-7 to one line pulled up by 5.6K:
/ST XPLY. With position n on, the line is low from n00 to n99 points. The
module has the switch as the parameter `DIP` (bit n = position n). The
manual (ops pages 2 and 3) gives "SW 2 ON = 200" up to "SW 8 ON = 800"
and "SW 1 OPEN", but positions 1 and 8 are drawn with both contacts free
and A12's output 8 is not drawn (U5). No traced sheet reads /ST XPLY yet;
sheet 9's F12.9 is the candidate (U4).

### Added cars

C12a and D12a, D12b (74107 halves) have J at +5 and K at ground, and are
cleared by /START: each is set by the fall of one A12 output and stays set
for the rest of the game.

- C12a, clocked at digit 2: its /Q is /ADCAR1, low from 200 points.
- D12a at digit 3 and D12b at digit 4.
- /ADCAR2 = NOR(NOR(D12a /Q, ODD), D12b Q): high below 300; equal to ODD
  (sheet 5's program counter bit 0) from 300 to 399; low from 400.

Sheet 5 reads them as ADCR1 and ADCR2 (the names differ: U3) and keeps
the R9 car (from 200) and the R8 car (from 300) on. The review notes (U16)
that sheet 5's TP83 says ADCR2 "drops LO" at 300; by this wiring it
alternates with ODD from 300 and stays low only from 400.

## Decided (19 November 2026)

- `MANUAL_SW8 = 1` (default): position 8 joins A12's output 8 to /ST XPLY,
  as the operations manual says ("SW 8 ON = 800"): NOT ON THE DRAWING. 0
  keeps the drawing (position 8 does nothing).
- U16: the wiring wins over TP83's wording.

## Timing model

Each 74107 half is a register that acts on /START by level and on the
fall of its clock wire (an A12 output) since the clk cycle before. A12,
the DIP line and E12 are gates. Nothing here runs on the pixel clock.

## Tests

`tests/tb_sheet_11.v`: the module against the reference
generated from `docs/trace/SHEET_11.net`, compared on every clock once the
inputs are settled, through every digit and a random walk of digits, ODD
and /START: 0 mismatches. /ST XPLY is a wired AND, so the reference takes
it as an input, driven from the module. Behaviour: /ADCAR1 and /ADCAR2
high below 200; /ADCAR1 low from 200; /ADCAR2 equal to ODD from 300 to 399
and low from 400; both held after the digit wraps; /START clears both; one
module per DIP position: /ST XPLY low only at its own digit, positions 1
and 8 doing nothing.

These tests prove that the module follows the netlist and that the
netlist does what this note says. They cannot prove the readings the
trace marks uncertain.

## Not established

- **U5**: the manual's 800 setting and "SW 1 OPEN" against the drawing.
- **U3**: /ADCAR1, /ADCAR2 against sheet 5's ADCR1, ADCR2 (one spelling
  for both sheets); **U16**: TP83 against the ODD gating.
- **U1, U2**: the SB and SD labels; **U4**: the reader of /ST XPLY.
- The cabinet parts (lamps, speaker, meters, power supply) have no part
  kind and are described only; the coin meter is a kind-L part so the
  diode across it has two wires (a modelling choice). **U8-U15** in the
  trace: the coin meter's supply, ratings, the coin switch's dashed
  common, the shifter, edge pin 3, overlines.
- **Power-up state** of the three flip-flops; **no FPGA build**; not
  connected in `wheels_game.v`.
