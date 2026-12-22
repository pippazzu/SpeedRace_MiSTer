// SPDX-License-Identifier: GPL-3.0-or-later
// Harness for tests/test_speed_model.py (not a self-checking testbench):
// runs rtl/wheels_speed.v with one pixel per clk, takes its inputs from a
// stimulus file (one line per line tick: accelerator, HI SHFT, LO SHFT,
// CASTOP, in hex) and prints, for every line, the committed slow state and
// a summary of the pixels of the line. /VRST is low for the first line of
// every 262-line frame. The Python test runs scripts/speed_model.py on the
// same stimulus and compares the two, line by line.
`timescale 1ns/1ps
`default_nettype none
module speed_dump;
    reg clk = 1'b0;
    reg [7:0] acc = 8'd0;
    reg hi = 1'b0, lo = 1'b0, ca = 1'b0, vrst_n = 1'b1;
    wire dsped1, dsped2, crshen, bdshft, e110, e14, f19;
    wire signed [15:0] rpm;
    wheels_speed dut(
        .clk(clk), .pxl_cen(1'b1),
        .EC18_R_ACC_N1_R_ACC_D_ACCELERATOR(acc),
        .EC15_R_HI_C_Z_HI_HISHFT(hi), .EC16_R_LO_R_E1_12_LO_LOSHFT(lo),
        .C3_pin2_CASTOP(ca), .K2_pin5_VRST_n(vrst_n),.VR_A2_SEL(4'd0),
        .A2_pin3_DSPED1(dsped1), .F1_pin4_DSPED2(dsped2),
        .E1_pin5_CRSHEN(crshen), .D2_pin3_BDSHFT(bdshft), .C1_pin5_RPM(rpm),
        .E1_pin10_E2_pin13(e110), .E1_pin4_D2_pin2(e14),
        .F1_pin9_R_F1_9_13_R_Q_F1_9(f19));
    reg [15:0] stim [0:65535];
    integer lines, line, x, n1, n2;
    initial begin
        if (!$value$plusargs("LINES=%d", lines)) lines = 100;
        $readmemh("build/tests/speed_stim.hex", stim, 0, lines - 1);
        for (line = 0; line < lines; line = line + 1) begin
            {acc, hi, lo, ca} = {stim[line][10:3], stim[line][2], stim[line][1], stim[line][0]};
            vrst_n = (line % 262) != 0;
            n1 = 0; n2 = 0;
            for (x = 0; x < 455; x = x + 1) begin
                #1 clk = 1'b1; #1 clk = 1'b0;
                n1 = n1 + dsped1; n2 = n2 + dsped2;
            end
            $display("L %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",
                line, dut.s_vn1, dut.s_vc, dut.s_vq, dut.s_vpq, dut.s_vz, dut.s_v6,
                dut.s_vo, dut.s_ipx, dut.s_f1c, dut.s_e1c, dut.s_e1a, dut.s_e1d,
                dut.s_e1b, dut.s_d2q, dut.vb, n1, n2);
        end
        $finish;
    end
endmodule
`default_nettype wire
