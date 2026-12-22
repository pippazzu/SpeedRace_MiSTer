# Sheet 1 logic: clock, raster, sync and blanking

Written on 11 November 2026 from
[`trace/SHEET_01_TRACE.md`](trace/SHEET_01_TRACE.md) (trace and independent
review, same day). Module: `rtl/wheels_timing.v`. Reference:
`tests/sheet_01_reference.v`. Test: `tests/tb_sheet_01.v`.

Since 12 November 2026 the module's wires carry endpoint names
(`docs/NET_NAMES.md`): H RST is `K7_pin6_HRST`, the H count is
`M8_pin12_9_8_11_H`, `M7_pin12_9_8_11_H` and `J3_pin5_256H`, and so on. The
reference is generated from `docs/trace/SHEET_01.net` by
`scripts/net2v.py`. The logic and every number below are unchanged.

Every number below follows from the traced gates and the crystal value. The
crystal value, 14.318 MHz, is from the ops manual, page 14; the sheet's own
print of it cannot be read (trace, U1).

## The raster in short

| | Value |
|---|---|
| Crystal | 14.318 MHz |
| Pixel clock (net CLK, C3.5) | crystal / 2 = 7.159 MHz, 139.68 ns per pixel |
| Line | **455 pixels** = 63.556 µs, **15 734.07 Hz** |
| Frame | **262 lines** = 16.652 ms, **60.054 Hz**, not interlaced |
| H blanking | 80.5 pixels (11.24 µs); 374.5 pixels unblanked |
| H sync | 32 pixels (4.47 µs), starting 32.5 pixels after blanking starts; 16 pixels of back porch |
| V blanking | 16 lines (+ 1 pixel); **246 lines** unblanked |
| V sync | 4 lines, starting 4 lines after blanking starts; 8 lines of back porch |
| As the framework samples it | **374 × 246** unblanked pixels (H counts 80–453, V counts 16–261) |

## What the sheet does

**Clock.** Two inverters of C9 with the crystal make the oscillator; a
third buffers it into C3, a 74107 wired J = K = 1, which halves it. C3.5 is
the net CLK. It also leaves the sheet.

**H counter.** M8 and M7 (7493) and half of J3 (74107) form a 9-bit ripple
counter, 1(H) to 256(H), stepping on each falling edge of CLK.

**H reset.** M6 (7430) decodes 256+128+64+4+2 = 454. K7 (7474) samples M6
on the *rising* edge of CLK, half a pixel after the count appears. Its /Q
is H RST (clears M8 and M7 through their R0 pins), its Q is /H RST (clears
J3). The cleared counter makes M6 high again, so K7 ends the reset on the
next rising edge: H RST is one pixel wide. The falling edge in the middle
of that pixel finds the counter held at 0 and does nothing.

With t in pixels, counted from the falling CLK edge that brings count 454:

| t | Event |
|---|---|
| 0 | count 454 appears |
| 0.5 | H RST rises; the counter goes to 0; H BLNK rises |
| 1.5 | H RST falls; the V counter steps (see below) |
| 2 | count 1 (count n appears at t = n + 1) |
| 33 | count 32: /H SYNC falls |
| 65 | count 64: /H SYNC rises |
| 81 | count 80: H BLNK falls |
| 455 | count 454 again |

So the line is 455 pixels: counts 1 to 453 last one pixel each, count 0
lasts 1.5 pixels and count 454 half a pixel.

**H blanking and sync.** Two M5 NANDs are a latch. /H RST sets H BLNK
(M5.6); the first count with 16(H) and 64(H) both high, which is 80, clears
it. /H SYNC (M5.8) is low while H BLNK and 32(H) are both high: counts
32–63.

**V counter.** L7, L8 (7493) and the other half of J3 form a second 9-bit
ripple counter, 1(V) to 256(V). Its clock is H RST: it steps on the falling
edge of H RST, once per line, one pixel after the H counter was cleared and
inside H blanking.

**V reset.** K3 (7410) decodes 256+4+1 = 261. K2 (7474) samples it on the
*rising* edge of H RST, so one full line after count 261 appeared. Its /Q
is V RST (clears L7, L8), its Q is /V RST (clears J3). V RST lasts exactly
one line, until K2 samples K3 high at the next H RST. The falling edge of
H RST inside that line finds the counter held at 0.

With L the line number counted from the H RST that starts V RST:

| When | Event |
|---|---|
| start of L0 | V RST rises; the counter goes to 0; V BLNK rises |
| start of L1 | V RST falls; one pixel later count 1 |
| start of L4 + 1 pixel | count 4: /V SYNC falls |
| start of L8 + 1 pixel | count 8: /V SYNC rises |
| start of L16 + 1 pixel | count 16: V BLNK falls |
| start of L261 + 1 pixel | count 261 |
| start of L262 = L0 | V RST rises again |

So the frame is 262 lines: counts 1 to 260 last one line each, count 0
one line plus one pixel, and count 261 one line less one pixel.

**V blanking and sync.** The two F3 NORs are a latch. V RST sets V BLNK
(F3.1); 16(V) clears it. /V SYNC (K3.8) is low while V BLNK, 4(V) and
/8(V) are all high: counts 4–7. V BLNK starts and ends inside H blanking,
so exactly 16 picture lines are blanked and 246 are shown: V counts 16 to
261.

**Composite sync.** COMP SYNC (D4.6) = /V SYNC ⊕ /H SYNC. Outside V sync it
is high during H sync and low otherwise; during the four V sync lines it is
inverted, which gives the usual serrated vertical sync. /COMP SYNC (E4.8)
is its inverse.

**Inverted counter bits.** K4 and M1 make /8(H), /64(H), /2(V), /4(V),
/64(V), /128(V) and /8(V) for other sheets.

## Timing model

"Settled layers, one half pixel at a time."

- The module runs on the system clock, 630/11 MHz = 57.272727 MHz, four
  times the crystal (`docs/TIMING.md`). `cen_xtal`
  (`wheels_cen.v`, one clock in four) marks one crystal cycle; each one is
  one edge of CLK, alternately rising and falling. `pxl_cen` is the
  `cen_xtal` on which CLK falls, so the H count changes on `pxl_cen`, at
  315/44 MHz = 7.159091 MHz. `pxl2_cen` is `cen_xtal` itself.
- Inside one half pixel everything is taken as settled: the ripple through
  up to nine counter stages, the gates, the two latches, and the
  asynchronous clears, which act in the half pixel of their cause.
- Real TTL delays (tens of nanoseconds against a 70 ns half pixel) are not
  modelled. They shift each edge by a fraction of a pixel and matter only
  where another sheet samples these signals with its own clock.

**Loop cuts.** The only combinational loops on the sheet are the two
cross-coupled latches (M5 3/6 and F3 1/4). The module keeps each as two
registers and evaluates the pair gate by gate, in the order the real gates
settle. The reset paths (counter → M6 → K7 → counter, and counter → K3 →
K2 → counter) pass through a flip-flop and are not loops.

**Glitches.** A ripple counter passes through false counts while it
settles. On this sheet they do no harm: M6 and K3 are only sampled by
flip-flops half a pixel or a line later, and on the paths into the latches
and sync gates the low bit always falls before the high bit rises
(63→64, 79→80, 3→4, 7→8, 15→16), so no false "both high" occurs.

**Power-up.** There is no reset. From any state the H counter reaches a
count with 256, 128, 64, 4 and 2 set within one pass, and the V counter one
with 256, 4 and 1 set; the first H RST and V RST then define both latches.

## Tests

| Test | What it checks |
|---|---|
| `tests/tb_sheet_01.v` | Module against the pin-wired reference: all 40 output bits after every half pixel, from five power-up states (legal and illegal counts), more than two frames each. Then the raster in half pixels: line 910, H RST 2, H BLNK 161, /H SYNC 64 starting 65 after H BLNK; frame 262 lines, V RST one line, V BLNK 16 lines + 2, /V SYNC 4 lines starting 4 lines + 2 after V BLNK; counts 0–454 and 0–261; 374 × 246 unblanked on `pxl_cen` |
| `tests/tb_testpat.v` | The game top's video outputs on the system clock: 455 × 262, 32-pixel H sync, 4-line V sync, 374 × 246 unblanked, three frames in exactly 2 861 040 clocks (60.0544 Hz) |
| `tests/tb_cen.v` | `cen_xtal` is one clock in four, exactly |

On 11 November 2026 two deliberate errors in the module (M6 without 2(H);
the F3 latch cleared by 8(V)) were each caught by `tb_sheet_01`.

## What the probe notes say

The sheet's test-point notes agree with this logic for TP1–3, 5, 7–15
(trace, "Test points"). They show an unrotated monitor: H signals make
vertical columns, V signals horizontal bars, and the high V counts are at
the bottom.

## Not established

- **Test point 4** (256(H)): the note says the left half is light, but
  256(H) is high in the right part of the line (trace, U9).
- **Test point 6** (M5.11): by the equations it is low in six 16-count
  bands per line (80–95, 112–127, 208–223, 240–255, 336–351, 368–383),
  four of them in pairs 16 counts apart; the note speaks of five columns,
  one left of the score. Not reconciled; it needs the score position from
  sheet 7 (trace, U10).
- **The sheet's own crystal print** is unread (U1); 14.318 MHz is from the
  ops manual.
- **Three hairline breaks** in traced wires are read as scan dropouts
  (trace, U15). Two of them, on 16(H) to M5.12 and on 4(V) to K3, carry
  logic used here.
- **Where the picture sits on the tube** and how much of the 374 × 246 a
  real monitor shows: not derivable from this sheet.
- **Whether any other sheet resets or gates these counters**: none does on
  sheet 1, which has no signal inputs. The other sheets' traces will show
  how they use CLK, the counts and the resets.
- **TTL and ripple delays**, and the oscillator's duty cycle, are not
  modelled.
- **No FPGA build was made**: the core has not run on a MiSTer with this
  raster.
