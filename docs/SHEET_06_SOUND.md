# Sheet 6 sound

The method, as in the Monaco GP core: for each sound a SPICE reference of
the drawn circuit, then a stepped model,
a fixed-point twin and the Verilog, each checked against the one before.
The circuits are in `docs/trace/SHEET_06.net`; what the rest of the sheet
does is in `docs/SHEET_06_LOGIC.md`.

## The three parts

1. **Motor tone.** LM3900 C1 b, c, d and CD4016 C2 c, d. C1c integrates
   currents from the RPM wire (680K), +5 V (6.8M) and, through C2c, from a
   +5 V / RPM divider (470K / 47K). C1b, a comparator with hysteresis
   (470K, 220K), flips C2c, so the pair is a VCO whose rate follows RPM.
   CASTOP feeds C1b's input through 100K. C1d is a slow relaxation
   oscillator (120K, 0.1 MF at node T) coupled into the integrator through
   0.047 MF and 5.6M, and through a second 5.6M via C2d while BD SHFT is
   high. C1b's output goes through the 2.7K / 270 ohm divider (node D) to a
   Sallen-Key low-pass round the 741 B1 (33K, 33K, 0.1 MF, 110 pF; the
   110 pF is U7).
2. **Crash noise.** A 1N5239 zener (U12) biased from the +16 V rail is the
   noise source; QN3 to QN6 (2N3394) amplify it through an RC ladder; QN1
   and QN2, switched by B2's output (the 0.25 s crash one-shot), power the
   last stage through node V (2.2K, 10 MF, 22K), which gives the envelope.
   The noise joins the motor tone at the LM380's input through 0.1 MF and
   22K (node MX).
3. **Output.** The LM380 A1 (fixed gain), the 5K AUDIO VOL. pot, 27 ohm
   and 0.1 MF (U8), and the 500 MF coupling capacitor to AUDIO OUT.

## Motor tone: done

The chain, each link checked against the one before:

| Link | File | Check |
|---|---|---|
| SPICE of the drawn circuit | `scripts/spice_sheet06_motor.py` | reference: `tests/spice/sheet06_motor.csv` (`--write`) |
| Stepped model, floating point | `scripts/motor_model.py` `run` | within 5% of SPICE (`tests/test_motor_model.py`) |
| Fixed-point twin | `scripts/motor_model.py` `run_fixed` | within 2% of the float model (same test) |
| Verilog | `rtl/wheels_motor.v` | bit for bit with the twin: 160 checkpoints over 160 000 steps, each with a running sum of every sample (`tests/sound/tb_motor.v`, `tests/sound/motor_ref.txt`) |

Settled results (1.5 s runs, measured after 1.2 s, when the 0.047 MF has
charged):

| RPM (V) | BD SHFT | SPICE | Float model | Fixed point |
|---|---|---|---|---|
| 0.0 | 0 | 56.0 Hz | 55.1 Hz | 55.4 Hz |
| 1.0 | 0 | 130.6 Hz | | |
| 2.0 | 0 | 205.2 Hz | 201.6 Hz | 203.0 Hz |
| 3.0 | 0 | 281.1 Hz | | |
| 3.5 | 0 | 321.9 Hz | 309.3 Hz | 313.1 Hz |
| 2.0 | 1 | 205.3 Hz | | |

- **A near-linear VCO**: about 56 Hz with RPM at 0 V, plus about 76 Hz per
  volt; 322 Hz at sheet 10's 3.5 V ceiling. Narrow pulses (C1.4 high 8-9%).
- **CASTOP silences it**: its 100K into C1b's - input holds the comparator
  low.
- **BD SHFT** doubles the slow oscillator's coupling (C1d at node T, about
  54 Hz) into the integrator: a warble around the same mean pitch.
- **The 741 filter barely shapes it**: with the drawn 110 pF the Sallen-Key
  is a low-pass at about 46 kHz with Q 0.48. If the 110 pF (U7, also read
  "1/0 pF") were 0.01 MF, it would be a 150 Hz low-pass with Q 1.6 and the
  tone would sound very different. `motor_model.P["C_SK2"]` keeps it a
  parameter of the model; the Verilog has the drawn value.

**The SPICE LM3900 model was changed for this deck.** Sheet 10's model
puts a diode on the - input as well as the + input. When C2c switches the
integrator's + current from about 15-88 uA to zero, that diode's voltage
collapses by up to 0.8 V, which passes through the 0.01 MF as a step and a
2 ms stall in the ramp (90 Hz at rest instead of 56). In the LM3900 the -
input is the base of the gain transistor and stays put, so this deck holds
it at -0.23 V through 100 ohm (the 100 ohm only for convergence; it leaves
an 8.6 mV step). Sheet 10's deck is unchanged; whether it has the same
artefact anywhere is not checked.

The stepped model takes each LM3900 + input (the current mirror's diode)
at a fixed voltage for its working current, from the same diode law:
C1c's -0.188 V at RPM 0 rising 0.0126 V per volt, C1b's -0.173 / -0.201 V,
C1d's -0.247 / -0.263 V. The remaining 2-4% against SPICE is mostly in
the high phase (duty 0.073 against 0.089 at full speed), not explained.

**In the core**: `wheels_game` steps the module every 128 clk (447 443 Hz)
from sheet 10's RPM wire, CASTOP and BD SHFT. Its output is B1.6 (Q24),
into the output stage below.

## Crash noise: done

| Link | File | Check |
|---|---|---|
| SPICE of the drawn circuit, with transient zener noise | `scripts/spice_sheet06_noise.py` (`--op`, `--ac`, `--tran`) | reference: `tests/spice/sheet06_noise.csv` |
| Stepped model, floating point | `scripts/crash_model.py` `run` | `tests/test_crash_model.py` (tolerances below) |
| Fixed-point twin | `scripts/crash_model.py` `run_fixed` | within 10% of the float model in rms, 15% in centroid |
| Verilog | `rtl/wheels_crash.v` | bit for bit with the twin: 200 checkpoints over 200 000 steps (`tests/sound/tb_crash.v`) |

What SPICE shows (stand-in parts: a generic NPN for the 2N3394, beta 80;
a 9.1 V zener; +16 V):

- **Bias:** QN3 runs at 0.93 mA with only 10.6 uA through the zener, a
  deliberately starved zener (avalanche noise is strongest there). QN4
  sits near saturation (0.86 V across it), QN5 at 10.7 V. Between crashes
  node V is 0 and QN6 is off: the noise path is silent.
- **Band:** from the zener to the LM380's input the gain is 51 dB at a
  broad peak of 422 Hz, down 6 dB at about 120 Hz and 1.5 kHz. The RC
  ladder round QN4 does not oscillate: no sharp peak.
- **Clipping:** at a typical zener noise (40 uV / sqrt Hz) QN6 swings from
  1.1 V to 10.5 V: the crash is clipped noise. Its level at the LM380's
  input, 0.21 to 0.28 V rms from 40 to 316 uV / sqrt Hz, barely depends on
  the zener; only a much quieter zener (3 uV / sqrt Hz) stays linear and
  faint (0.02 V).
- **Envelope:** node V charges to about 11 V with an 18 ms time constant
  while B2's 0.25 s pulse lasts, then decays (78 ms at first, slower as
  QN6 turns off): a tail of about 0.2 s.

The model: node V from its 2.2K charge and its 22K, 127K and QN6
collector discharge; white zener noise (40 uV / sqrt Hz by default, a
parameter); the chain to QN5's collector as SPICE's small-signal response
fitted with five first-order sections (0.69 dB rms, 20 Hz to 30 kHz) and
QN5's rails; QN6 driven by base current (effective beta 60: SPICE's gain
of 2.8 from QN5 to QN6), clipped between saturation and node V; 0.1 MF
and 22K into the LM380's input. Against SPICE at 40 uV / sqrt Hz: crash
rms 0.204 V against 0.205, tail 0.046 against 0.039, centroid 561 Hz
against 627.

NOT ORIGINAL CIRCUITRY in the Verilog: the noise is a 32-bit xorshift,
its four bytes summed; and the linear chain is the fitted response, not
the transistors.

## Output: done

`rtl/wheels_sndmix.v`, twin `scripts/sndmix_model.py`, bit for bit
(`tests/sound/tb_sndmix.v`, inputs driven into clipping):

- node A1.6: B1.6 through 5.6K and the crash through 22K, with the AUDIO
  VOL. pot at mid travel (2.5K, a stand-in setting) and the LM380's 150K;
- the LM380: gain 50, inverting, clipped at +-4.5 V on its 12 V supply;
- the 500 MF into the speaker (taken as 8 ohm): a 40 Hz high-pass;
- the core's audio: the speaker's voltage, 1 V = 4096, on both channels.

At mid volume the LM380 clips the motor tone and the crash: the input
reaches about 0.4 V peak-to-peak from the motor alone, times 50.

## Still to do

- The AUDIO VOL. pot as an OSD setting (it changes both shares and the
  clipping), if wanted.
- The 27 ohm and 0.1 MF at the LM380's output (U8) and the speaker's
  impedance are not modelled.
- A build and a listen on a MiSTer.
