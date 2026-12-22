// Stand-in for rtl/pll.v (the Altera PLL, which only Quartus can read) in
// the lint of Wheels.sv and in tests/emu/tb_emu.sv. Simulation only.
//
// With PLL_SIM_CLOCK defined (scripts/sim_emu.py) it is a free-running
// clock of 630/11 MHz = 57.272727 MHz (docs/TIMING.md). Without it (the
// lint, which has no timing) it passes refclk through, so that clk_sys
// has a driver and no delay.
`timescale 1ns/1fs
module pll(
    input  refclk,
    input  rst,
    output outclk_0,
    output locked
);
`ifdef PLL_SIM_CLOCK
    reg clk = 1'b0;
    always #8.730159 clk = ~clk;
    assign outclk_0 = clk;
`else
    assign outclk_0 = refclk;
`endif
    assign locked = 1'b1;
    wire unused = rst;
endmodule
