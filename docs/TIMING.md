# Clocking of the core

Decided on 12 November 2026, when the core moved from
its first framework to the MiSTer-devel template. This file is about the FPGA clock
only. What the board does with its crystal (C3's divide by two, the H and
V counters) is in `docs/SHEET_01_LOGIC.md`.

## The choice: one clock, four times the crystal, and a clock enable

- **PLL** (`rtl/pll`, Altera PLL from the template, integer mode): the
  template's `CLK_50M` times 63, divided by 5 and by 11.
  **clk_sys = 630/11 MHz = 57.272727 MHz.**
- **Crystal enable** (`rtl/wheels_cen.v`): a 2-bit counter on clk_sys;
  `cen_xtal` is high on one clk_sys cycle in four, always.
  **Crystal rate = 315/22 MHz = 14.318182 MHz exactly.**
- Everything else (the sheet modules, the framework's `hps_io`, the video
  path through `arcade_video`) runs on clk_sys, so there is one clock
  domain. `CLK_VIDEO` is clk_sys and `CE_PIXEL` is the board's pixel
  enable.

Why a clock enable rather than a 14.318 MHz clock: the sheet modules are
written as "settled layers, one pixel late", with two events per pixel on
`cen_xtal` (`rtl/wheels_timing.v`); with an enable they are unchanged. And
the four clk_sys cycles per crystal period give the asynchronous parts
(the one-shots and the asynchronous clears) room to settle inside one half
pixel. Pong in MiSTer-devel (`Arcade-Pong_MiSTer`) uses the same 57.27 MHz
video clock for its 7.159 MHz pixel; only that frequency was taken from
it, nothing of its circuitry.

Why 630/11 MHz: it is exactly four times 315/22 MHz, and 50 MHz reaches it
with integer counters (VCO 630 MHz = 50 MHz x 63 / 5, then / 11), so the
divide is exact and has no jitter. The phase accumulator of the earlier
version (48 MHz clock, enable periods of 3 or 4 cycles) is gone.

## The crystal frequency

The ops manual, page 14, prints **14.318 MHz**; sheet 1's own print is
unreadable (trace U1). The core runs at 315/22 MHz = 14.318182 MHz, which
is **12.7 ppm above** the printed value. That is the nearest rate the
integer PLL gives with a clock four times the crystal; it is not a claim
about the part on the board. The difference moves the frame rate from
60.053687 Hz (at 14.318000 MHz) to 60.054449 Hz.

## The exact rates

| What | Formula | Exact | Decimal |
|---|---|---|---|
| clk_sys | 50 MHz x 63 / 5 / 11 | 630/11 MHz | 57.272727 MHz |
| crystal (`cen_xtal`) | clk_sys / 4 | 315/22 MHz | 14.318182 MHz |
| **pixel** (`pxl_cen`, `CE_PIXEL`) | crystal / 2 (C3, sheet 1) | **315/44 MHz** | **7.159091 MHz** |
| line | pixel / 455 | 2 250 000/143 Hz | 15 734.2657 Hz |
| frame | line / 262 | 1 125 000/18 733 Hz | 60.054449 Hz |

One pixel is 8 clk_sys cycles, one line 3 640, one frame 953 680.
`tests/tb_testpat.v` checks three frames to the cycle (2 861 040 clk_sys
cycles) and `tests/tb_cen.v` the one-in-four enable over 4 000 000 cycles.

## Not checked

- The PLL setting is written into the template's generated files
  (`rtl/pll/pll_0002.v`, `rtl/pll.v`, `rtl/pll.qip`) by hand, not by the
  Quartus IP editor. The Quartus 17.0.2 build of 12 November 2026 reports
  an integer PLL with M 63, N 5, C 11 (VCO 630 MHz, 57.272727 MHz), as
  intended, and timing met on clk_sys (setup slack 4.771 ns).
- The raster has not been seen on a MiSTer or a CRT.
