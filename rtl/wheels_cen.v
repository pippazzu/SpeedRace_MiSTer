// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels: the 14.318 MHz crystal as a clock enable.
//
// The system clock is four times the crystal: the PLL (rtl/pll) makes
// 50 MHz x 63 / 5 / 11 = 630/11 MHz = 57.272727 MHz from the template's
// CLK_50M, and this module divides it by four. So cen_xtal is high on one
// clk cycle in four, always, and its rate is exactly 315/22 MHz =
// 14.318182 MHz. The clocking choice and the numbers are in docs/TIMING.md
// (12 November 2026; before that, under the earlier 48 MHz clock,
// this was a phase accumulator with periods of 3 or 4 cycles).
//
// The crystal frequency is from the ops manual, page 14 ("14.318 MHZ").
// Sheet 1's own print of the value cannot be read (trace, U1). 315/22 MHz
// is 13 ppm above the printed 14.318 MHz, the closest that 50 MHz gives
// with an integer PLL and a clock four times the crystal (docs/TIMING.md).
//
// The division from the crystal to the pixel is not here: it is the 74107
// C3 of sheet 1 (J = K = 1, a divide by two), inside wheels_timing.v, which
// makes pxl_cen.
//
// The enable runs freely and has no reset, like the oscillator it stands
// for.
module wheels_cen(
    input      clk,          // 4 x crystal: 57.272727 MHz
    output reg cen_xtal = 1'b0
);
    reg [1:0] div = 2'd0;
    always @(posedge clk) begin
        div      <= div + 2'd1;
        cen_xtal <= div == 2'd3;
    end
endmodule
