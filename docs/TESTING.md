# Testing

Set up on 11 November 2026; the MiSTer template
scripts added on 12 November 2026.

| Script | What it does |
|---|---|
| `scripts/run_tests.py` | Runs every Icarus testbench and Python test under `tests/`, prints a pass/fail table, exits non-zero on any failure |
| `scripts/lint.py` | Runs Verilator `--lint-only -Wall` on the board files and on `Wheels.sv` inside `sys/`, or says plainly that it was skipped |
| `scripts/sim_emu.py` | Simulates the whole core inside the framework with Verilator (`tests/emu/tb_emu.sv`); CI only for now |
| `scripts/check_sys.py` | Compares `sys/` with the pinned `Template_MiSTer` commit, file by file (needs the network) |

`run_tests.py` also runs two generated-file checks every time (added on
12 November 2026). They are listed as kind `check`:

| Check | Command | Fails when |
|---|---|---|
| `check_net2v` | `scripts/net2v.py --check` | a netlist in `docs/trace/` is wrong, or a `tests/sheet_NN_reference.v` does not match its netlist |
| `check_ic_count` | `scripts/ic_count.py --check` | the IC-type count in `wheels_game.v` is stale, or the chip list fails a check (`docs/NET_NAMES.md`) |

To fix a stale file, run the script without `--check`.

Any Python 3 runs the tests:

```bash
PY=python3
$PY -I scripts/run_tests.py            # everything
$PY -I scripts/run_tests.py --fast     # skip tests marked slow
$PY -I scripts/run_tests.py tb_sheet_01   # one test (or several), by name
$PY -I scripts/run_tests.py --list     # what would run
$PY -I scripts/run_tests.py -v         # show every test's output
$PY -I scripts/lint.py
$PY -I scripts/check_sys.py
```

## Icarus Verilog

The runner looks for `iverilog` and `vvp` in this order:

1. the `IVERILOG` environment variable: the `iverilog` executable or the
   directory holding it. If it is set but wrong, that is an error, not a
   silent fallback;
2. `tools/iverilog/iverilog/bin/` (Windows build, Icarus 13.0, git-ignored;
   `tools/iverilog/download-source.json` records the URL and SHA-256);
3. `PATH` (for example `apt install iverilog` on Linux).

If Icarus is missing, every testbench is reported as **FAIL** ("Icarus
Verilog not available"). A testbench that did not run did not pass.

Testbenches are compiled with `-g2012 -Wall`, with `tests/` and
`rtl/` as include directories. Build output goes to
`build/tests/` (git-ignored).

## Writing a testbench

A testbench is `tests/**/tb_<name>.v`. Its sources are listed in comment
lines within the first 20 lines (paths relative to the repository root):

```verilog
// sources: rtl/wheels_timing.v tests/sheet_01_reference.v
// top: tb_sheet_01        (optional; default is the file stem)
// flags: -DLONG_RUN       (optional extra iverilog flags)
// slow                    (optional: --fast skips it)
```

A testbench **passes only if** all of these hold:

- it compiles;
- `vvp` exits with code 0 (so `$fatal` is a failure);
- its output has a line starting with `PASS`;
- no line of its output contains `FAIL`, `FAILED`, `ERROR` or `FATAL`
  (as whole words).

So a testbench must print `PASS ...` itself after checking, and print
`FAIL ...` (or call `$fatal`) on a mismatch. A testbench that prints
nothing fails. Do not print the word `ERROR` in a passing run, for example
in a column header.

## Writing a Python test

A Python test is `tests/**/test_<name>.py`, run as its own process from
the repository root with the same Python as the runner. Exit code 0 is a
pass. `unittest.main()` does that. A `# slow` line in the first 20 lines
makes `--fast` skip it.

## Core tests

Added on 11 November 2026; `tb_sheet_01` added and the
other two testbenches rewritten for sheet 1 the same day; the clock checks made exact and the template checks added on
12 November 2026.

| File | Checks |
|---|---|
| `tests/tb_cen.v` | `wheels_cen`: over 4 000 000 clocks from the first enable, `cen_xtal` is high on exactly 1 000 000, every gap exactly 4 clocks, first enable within five clocks of power-up; at 630/11 MHz that is 14.318182 MHz. About 4 s |
| `tests/tb_sheet_01.v` | sheet 1: `wheels_timing` equals the pin-wired reference `tests/sheet_01_reference.v` (generated from `docs/trace/SHEET_01.net`; cells in `tests/ttl_ref_cells.v`) after every half pixel, from five power-up states, more than two frames each; and the raster in half pixels (line 910, H RST 2, H BLNK 161, /H SYNC 64; frame 262 lines, V BLNK 16 lines + 2, /V SYNC 4 lines; 374 x 246 unblanked on `pxl_cen`). About 17 s |
| `tests/tb_sheet_09.v` | sheet 9: `wheels_credit` equals the pin-wired reference `tests/sheet_09_reference.v` (generated from `docs/trace/SHEET_09.net`) on 36 wires after every settled pixel, in seven pairs (the jumper alternatives, both connections of F12 pin 9, three power-up states) through a directed game and 20 000 pixels of random inputs, plus a pair with the real coin-pulse time; and the behaviour the probe notes give (TP136 to TP142, TP144), tilt, and the 24.3 ms coin pulse (174 038 pixels). The 555 timing parts of the reference are stand-ins in the testbench. About 60 s |
| `tests/tb_sheet_02.v` | sheet 2: `wheels_course` against the pin-wired reference `tests/sheet_02_reference.v` (generated from `docs/trace/SHEET_02.net`), both driven by sheet 1's real `wheels_timing` at the core's rate (cen_xtal one clk cycle in four). 42 wires (every gate, flip-flop and latch output, J5's count, J6's outputs) compared at the end of every half pixel: 2 411 900 half pixels over 11 frames (game over, game start, speed bars of 0, 5 and 37 lines, random car inputs, a crash). Behaviour: the course stands still at speed zero and moves exactly one pixel a frame per speed-bar line; boundaries on lines 64-65 and 206-207; the boundary latch; the course window at H count 160; 16-pixel columns; CASTOP, CAMTN, TH; VIDEO_LEVEL equal to round(g x 255 / 574) at every compared half pixel (added 20 November 2026; 9 of the 16 wire states occur). About 30 s |
| `tests/tb_sheet_03.v` | sheet 3: `wheels_rcar_v` against the pin-wired reference `tests/sheet_03_reference.v` (generated from `docs/trace/SHEET_03.net`), both driven by sheet 1's real `wheels_timing`; CRSBR and CRSBL made from the V count as sheet 2's note gives them. The reference's three analog wires are driven from the module's stand-ins; its counters, flip-flops and latches start in the module's power-up state. 60 wires compared at the end of every half pixel: 6 904 772 half pixels over 30 frames, then random inputs. Behaviour: 16-line bands moving one line a frame or standing; car 3 turning at the lower bar; car 1 turning at the upper bar and standing while 10 holds C8's strobe (TP35, TP44), moving again with 10 low; car 2 turned by each rising Z (TP50); cars 1 and 2 standing with 1Y/2Y low; the bars TP60-TP63; C8's 1Y for both readings of trace U2 (module parameter). About 100 s |
| `tests/tb_sheet_04.v` | sheet 4: `wheels_rcar_h` against the pin-wired reference `tests/sheet_04_reference.v` (generated from `docs/trace/SHEET_04.net`), both driven by sheet 1's real `wheels_timing`. The reference's sixteen diode-matrix columns are driven from its own rows by the trace's diode table (typed again in the testbench). 40 wires and the 16 columns compared at the end of every half pixel: 4 043 732 half pixels over 18 frames, TR high and low, each matrix row, random TR and CRY inputs. Behaviour: the counter as the trace reads it (load value 56 + 2 E5b + TR, period 456 - 2 E5b - TR), LOAD, the column strobes R3 R5 R8 R9 R12 and RCAR on every CLK; TP69 (the load on the same pixel of every line with TR high, moving 2 pixels per load with E5b set); E5b on lines 0-2; C4 counting frames, D1 D3; C = D3 xor 1(H); each row's picture (TP70-TP73). About 45 s |
| `tests/tb_sheet_05.v` | sheet 5: `wheels_rcar_prog` against the pin-wired reference `tests/sheet_05_reference.v` (generated from `docs/trace/SHEET_05.net`), driven by sheet 1's `wheels_timing`; strobes, CRY 4/5/6 and the score inputs from the testbench; M11's time shortened to 3 000 pixels so the program counter steps once a frame. The reference's five diode rows are driven from its own L11 outputs by the trace's table; its 555 pin 6 from the module's stand-in. 66 wires compared at the end of every half pixel: 5 712 672 half pixels, 0 mismatches. Behaviour: M12 steps once per M11 pulse, the pulse width, the program lines at every count against TP78-TP81 and TP90, the score inputs forcing groups 2 and 4 on, latches changing only during HSYNC and their strobe, each RCR output = strobe and latch. About 55 s |
| `tests/tb_ttl_cells.v` | the reference cells against the function tables of the TI data sheets, typed into the testbench: 74151 (SDLS054), 74192 (SDLS074), 7448 (SDLS111 table T2, all 16 codes and /BI, /LT, /RBI), 7490 (SDLS940A, BCD count and R9 over R0), 7445 (SDLS110), 7474 with /PR and /CLR both low (SDLS119). Under a second |
| `tests/tb_sheet_06.v` | sheet 6 (added 19 November 2026; the sound has its own tests): `wheels_audio` against the pin-wired reference `tests/sheet_06_reference.v` (generated from `docs/trace/SHEET_06.net`); the reference's analog inputs driven from the module's decisions, the sound section held low. The 555 times shortened to 4 000 and 12 000 pixels and the oscillator constants scaled by 64 (the formulas checked with the same values). 3 097 672 half pixels, 0 mismatches. Behaviour: the score period against the formula within 2% (low gear, high gear, higher RPM, standstill trickle); high gear and higher RPM faster; GTSCR blocked by TRIPP; the crash chain (B2 then D1 = CRASH, their times, S6OUTR and S6OUTL). About 20 s |
| `tests/tb_sheet_07.v` | sheet 7: `wheels_score` against the pin-wired reference `tests/sheet_07_reference.v` (generated from `docs/trace/SHEET_07.net`), driven by sheet 1's `wheels_timing`; GTCNT, GTSCR, TILT, TLT STR, /START, IGNTN, ?DG-STY and L9.10 (= /128(V), U9) from the testbench. The module with GLITCH_LOAD = 1 is compared (the reference reloads the time on the 100 -> 099 glitch): 1 182 692 half pixels, 0 mismatches. Behaviour on the default module: the time loads 120, counts down, OT below 100, reloads once at game end with one GMCKLD pulse (TP105); the BCD score, Z, SA-SD, the 100 flag (TP108), /START and TLT STR; the multiplexer's digit per band of V; leading-zero blanking (TP97); /SCRVID only where 128(V) is high (U20). About 25 s |
| `tests/tb_sheet_08.v` | sheet 8: `wheels_ccar` against the pin-wired reference `tests/sheet_08_reference.v` (generated from `docs/trace/SHEET_08.net`), both driven by sheet 1's real `wheels_timing`. The reference's sixteen diode-matrix columns are driven from its own rows by the trace's diode table (typed again in the testbench); M2's pin 6 from the module's stand-in. 27 wires and the 16 columns compared at the end of every half pixel: 4 282 152 half pixels over 19 frames, three steering times, CAMTN and C, random D, ACTIVE and K6 inputs. Behaviour: TP128-TP130 lines, M2's band (to M2_PX, to line 62, cut at line 178), the 30-32 line window, rows A, B, C, each row's picture, C CAR gating. About 45 s |
| `tests/tb_sheet_10.v` | sheet 10: `wheels_speed` against the pin-wired reference `tests/sheet_10_reference.v` (generated from `docs/trace/SHEET_10.net`). The reference is a logic model of an analog sheet, so the testbench feeds it the module's analog state (node B and D2's capacitor as three-level 555 threshold pins, each LM3900 decision on its input wires); 13 signals are compared after every pixel (DSPED1, DSPED2, CRSH EN, BD SHFT, E1.10, E1.4, F1.9 and the six 4016 switches) over 3000 lines with smaller slow capacitors. This proves the wiring of the logic parts and the 555s' priority, not the analog model. Also the probe-note behaviour: DSPED1 from /VRST for the A2 time (TP146, 5741 pixels at the default pot), DSPED2 falling later at a higher speed (TP145), CRSH EN rising with speed (TP147), BD SHFT on an early shift and cleared by shifting down, CASTOP stopping the car. About 25 s |
| `tests/tb_sheet_11.v` | sheet 11: `wheels_extplay` against the pin-wired reference `tests/sheet_11_reference.v` (generated from `docs/trace/SHEET_11.net`); the score digit, /START and ODD from the testbench, /ST XPLY (a wired AND through the DIP switch) driven into the reference from the module. Compared on every clock once the inputs are settled, through every digit and a random walk: 0 mismatches. Behaviour: /ADCAR1 low from 200, /ADCAR2 following ODD from 300 and low from 400, /START clearing both; one instance per DIP position (parameter DIP): /ST XPLY low only at that position's digit, positions 1 and 8 free as drawn. Under a second |
| `tests/tb_testpat.v` | the game top `wheels_game` (with `wheels_cen`, `wheels_timing`, and the placeholder picture `wheels_testpat`, which is not original circuitry) at its ports: 455-pixel lines, 262-line frames, 32-pixel H sync, 4-line V sync, 374 x 246 unblanked, black in blanking, white border, three frames in exactly 2 861 040 clocks (60.0544 Hz). About 4 s |
| `tests/tb_srpanel.v` | the Speed Race panel `wheels_srpanel` (NOT ORIGINAL CIRCUITRY; added 23 November 2026): the 16-LED ring over a game without and one with extended play (LED 1 at the start, LEDs per count, no jump while the time sits at 000, 12 and 16 at the GMCKLDs, held between games); two players (a coin game on row 1, a NEXT PLAY game on row 2 with row 1 kept, row 2 blanked by the next coin game); the lamps; the words 2P (the 2nd player's game), CHAMP (champ) and EXT PLAY (X PLY in a game, never between games), pixel by pixel, and the extended-play tick; what it draws over the visible raster: only inside its two boxes, digit areas, blank leading zeros, lit and dark LEDs. About 18 s |
| `tests/tb_speedrace.v` | the game top with `speedrace = 1` (slow, added 23 November 2026): thirteen frames (half-speed frames shortened to 3, slowing to 1), a coin and never start, the pedal down in frames 5-9. On every pixel: the course window open (no dark strip), /SCRVID high at sheet 2, low gear with the gear input high, the pedal as a switch, the speed pot at setting 8, the GAME TIME pot passed, the motor's RPM x 201/1024, the shoulder marks only on a dash; the panel red only inside its boxes, the board's green picture outside except lit wheel pixels at most 9. Per frame: the speed bar is sr_n lines: 4 for three frames, then 8, 4 for one frame after letting go, then 0. Once: the coin starts the game; M10's time at 150K. CHAMPION pressed before the coin: both added-car lines low into sheet 5 all through the game. Per frame since 11 December 2026: sheet 4's loads with TR low are |s| (or one fewer, a line-boundary crossing), s = max(sr_nr, 1) - 6, and E5b is high only at those loads and only when s is negative. Writes frame 6 to `build/tests/speedrace_frame6.pgm`. About 5 minutes |
| `tests/tb_gearosd.v` | the HI / LO gear display through the game top in Wheels mode (slow, added 23 November 2026; bottom left since 11 December 2026): inside its box (H 404-412, V 225-237) every pixel a letter's or black, lit only on the two letters, 28 pixels in high gear and 27 in low; white with the grey picture, the picture's green with the green one; the grey picture untouched outside. About 2.5 minutes |
| `tests/tb_srscore.v` | Speed Race's score (slow, added 11 December 2026, `SR_SCORE_DIST`): 14 frames of a coin game with the pedal down and no crash, `SR_SCORE_PX` = 16 (64 in the core) to keep it short; sheet 7's score is the course's travel (bar lines less one, counted by the testbench) divided by 16 every frame, none before the game, one point at a time, a point every 2 frames at the top. About 6 minutes |
| `tests/test_project.py` | the template layout: `SpeedRace.qpf`/`.qsf` (revision SpeedRace), `files.qip` lists every `rtl/wheels_*.v`, `Wheels.sv`, `Wheels.sdc` and only existing files; the PLL in integer mode at 57.272727 MHz; `CONF_STR` starts `A.SPEEDRACE;;`, its status bits do not overlap and cover every bit `Wheels.sv` reads; `sys/UPSTREAM_REVISION`; both MRAs are well-formed, name rbf speedrace and send only the variant byte (00 Wheels, 01 Speed Race); no file names the earlier framework (the pattern is in the test) |

### The whole core in the framework: `tests/emu/tb_emu.sv`

`Wheels.sv` (the `emu` module) with the real `sys/hps_io.sv` and
`sys/arcade_video.v` chain (`video_mixer`, `scandoubler`, `hq2x`,
`gamma_corr`, `video_freezer`, and `sync_fix` cut unchanged out of `sys_top.v`), the PLL
stand-in `tests/lint/emu/pll.v` (630/11 MHz) and `build_id.v`. It checks,
in clock cycles at the framework's outputs: `CE_PIXEL` one clock in 8,
lines of 3 640 clocks with a 256-clock `VGA_HS`, frames of 953 680 clocks
with a 4-line `VGA_VS`, 374 `VGA_DE` pixels per line and 246 lines, and a
3:4 aspect ratio. Since 19 December 2026 also the HDMI framebuffer
(`screen_rotate`), from its DDR3 writes: 246 x 374, every pixel the
raster's turned upright with Orientation at CW and at CCW, off with HDMI
rotation off (4:3), and the Integer scaling's size. The HPS side is idle,
so the OSD status is all zeros until the testbench forces these options.
`sim_emu.py` uses a copy of `sys/video_mixer.sv` with three wires declared
outside a generate block, as Quartus reads it (Verilator left them
undriven, so the picture was black).

Icarus cannot read `hps_io.sv` and `video_mixer.sv` (parameters used before
their declaration), so `scripts/sim_emu.py` builds it with Verilator
(`--binary --timing`). On Windows the MSYS2 Verilator needs `-CFLAGS
-D_GLIBCXX_ASSERTIONS` and
`C:/msys64/usr/bin` on PATH to link.

## Sheet 10's analog model

Added on 15 November 2026. The analog half of
`rtl/wheels_speed.v` is the fixed-point difference equation of
`scripts/speed_model.py` (method: `docs/SHEET_10_LOGIC.md`).

| File | Checks |
|---|---|
| `tests/test_speed_model.py` | (1) the Verilog parameters and defaults are the Python model's; (2) the Verilog equals the Python model bit for bit, every committed slow state, node B and the DSPED1/DSPED2 pixel counts of every line, over 12 000 lines (0.76 s) of a drive with an early shift, a CASTOP, a down shift and an up shift (Icarus, harness `tests/speed/speed_dump.v`); (3) the Python model against ngspice on the drawn circuit: slow nodes every 10 ms within 80 mV (N1, C1.5), 60 mV (Q, P), 30 mV (D2's capacitor) over two runs of 6 s and 4.5 s, the edges of F1.9, CRSH EN, E1.10, E1.4 and BD SHFT in the same order and within 0.25 s, 30 ms, 2 ms, 3 ms and 30 ms, and DSPED1 within 1 % and the DSPED1-and-DSPED2 width within 5 % (5 us at least) at twelve constant speeds in both gears. About 20 s |

`scripts/spice_sheet10.py` writes the ngspice deck of the drawn circuit
(behavioural LM3900, 555 and 4016 from their data-sheet function), runs
it and stores what the test needs in `tests/spice/` (the slow nodes every
10 ms, the edges, the DSPED widths; about 50 KB). Rerun it after changing
the circuit or a default in `PARAMS`; it needs ngspice (MSYS2's
`ngspice_con`, ngspice-47; `NGSPICE` overrides). CI does
not run ngspice; it checks the model against the stored results.

## Generator tests

Added on 12 November 2026.

| File | Checks |
|---|---|
| `tests/test_net2v.py` | `scripts/net2v.py`: 16 deliberately wrong netlists are refused (a pin on no gate of its package, such as pin 11 of a 7420; a pin on two wires; two outputs on one wire; a gate input left off; a position in row G; and others); the wire names of each rule in `docs/NET_NAMES.md`; joining across sheets by label; sheet 1's reference is up to date and has the expected instances; `--check` sees a stale reference |
| `tests/test_ic_count.py` | `scripts/ic_count.py`: the count block; an unsorted list, a repeat, an unlisted position in a wire name or instance name, a wrong cell type and a chip never mentioned each fail; `--check` on a stale block; the real game top passes, and fails with one chip removed |

## Runner self-tests

These check the test infrastructure only. They are not Wheels circuitry.

| File | Checks |
|---|---|
| `tests/tb_runner_selftest.v` | the runner compiles and runs a Verilog testbench (a 4-bit counter, 20 counts) |
| `tests/test_runner_selftest.py` | the verdict rules (a silent testbench, a FAIL line or a non-zero exit is a failure), header parsing, name selection |
| `tests/lint/lint_selftest.v` | `scripts/lint.py` can call Verilator (used in CI) |

## Lint

`scripts/lint.py` lints each `rtl/wheels_*.v` as its own top module (the
file stem), with `rtl/` on the module search path, and `Wheels.sv` as the
`emu` module inside the framework: with the real `sys/hps_io.sv`, the
`arcade_video` chain and `sync_fix` (cut unchanged out of `sys/sys_top.v`
into `build/lint/`: the whole file pulls in `sys/mcp23009.sv`, which
Verilator 5.020 cannot parse), and the stand-ins of
`tests/lint/emu/` for the Altera PLL and `build_id.v`. The framework's own
warnings and the template's conventions (the `emu` module in
`Wheels.sv`, hps_io's optional ports left unconnected) are waived in
`scripts/lint_emu.vlt`; nothing of the core's own is waived. Newer
Verilators have the rule PROCASSINIT (an initial value on a variable an
always block assigns); it is turned off when the Verilator knows it,
because those initial values are the deliberate power-up state (the board
has no reset). Give files or directories as arguments to lint something
else.

Verilator is found through the `VERILATOR` environment variable, then
`PATH`, then MSYS2 (`C:/msys64/ucrt64/bin/verilator_bin.exe`, with
`VERILATOR_ROOT` set). MSYS2's Verilator 5.050 works.

| Exit code | Meaning |
|---|---|
| 0 | every file linted clean |
| 1 | warnings or errors; or Verilator missing with `--require` |
| 3 | **skipped**: Verilator not installed, or no files to lint |

A skip prints `LINT SKIPPED: ...` with the number of files not linted. It
is never reported as a pass. 

## Continuous integration

`.github/workflows/tests.yml` runs on every push and pull request
(Ubuntu 24.04, `apt install iverilog verilator`):

1. `check_sys.py`: `sys/` against the pinned `Template_MiSTer` commit;
2. `run_tests.py --fast`;
3. `lint.py --require tests/lint` (the lint self-test);
4. `lint.py --require` on the core (exit 3, "nothing to lint", is
   accepted; a missing Verilator is not);
5. `sim_emu.py --require`: the whole core in the framework.

A full Quartus build is not possible in CI. It is made on Windows with
`bash scripts/build_mister_windows.sh` (Quartus 17.0), which prints the
fit summary and the slack of every clock and fails on negative slack.

Ubuntu's Icarus is older than the local 13.0, and its Verilator (5.020)
older than the local 5.050. Keep testbenches to plain Verilog-2005 /
SystemVerilog-2012 that both accept.
