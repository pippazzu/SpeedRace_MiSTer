// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 6: the sound output.
//
// Node A1.6 (the LM380's input: the 741's output through 5.6K, the crash
// noise through 22K, the 5K AUDIO VOL. pot and the LM380's 150K), the
// LM380 A1 (gain 50, inverting, clipped at +-4.5 V on its 12 V supply) and
// the 500 MF into the speaker (a 40 Hz high-pass with 8 ohm). The
// fixed-point twin is scripts/sndmix_model.py (run_fixed), bit for bit
// (tests/sound/tb_sndmix.v); its docstring gives the readings and the
// stand-ins: the pot at mid travel (2.5K), the speaker 8 ohm, the 27 ohm
// and 0.1 MF (U8) not modelled.
//
// One step per `step` strobe, 9 clk cycles. Inputs Q24 (rtl/wheels_motor.v,
// rtl/wheels_crash.v, from the same step); output 1 V = 4096 at the speaker.
module wheels_sndmix (
    input                    clk,
    input                    step,
    input      signed [31:0] B1_pin6,             // the motor tone, Q24
    input      signed [31:0] A1_pin6_crash,       // the crash's share of A1.6, Q24
    output reg signed [15:0] audio = 16'sd0
);
    localparam signed [31:0] KM = 32'sd304014347, SWING = 32'sd75497472, KHP = 32'sd1073142227;

    reg signed [31:0] hx = 0, hy = 0, a16 = 0, lm = 0;
    /* verilator lint_off UNUSEDSIGNAL */
    reg signed [63:0] p1 = 0, p2 = 0;             // only bits 61:30 are read
    /* verilator lint_on UNUSEDSIGNAL */
    reg [3:0] st = 4'd15;
    wire signed [31:0] q1 = p1[61:30], q2 = p2[61:30];
    localparam signed [37:0] SWING38 = 38'sd75497472;
    wire signed [63:0] hp_in = {{32{hy[31]}}, hy} + {{32{lm[31]}}, lm} - {{32{hx[31]}}, hx};
    wire signed [37:0] neg50 = -$signed({{6{a16[31]}}, a16}) * 38'sd50;
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [31:0] hy_s = hy >>> 12;
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk) begin
        if (step) st <= 4'd0;
        else if (st != 4'd15) st <= (st == 4'd8) ? 4'd15 : st + 4'd1;
        case (st)
            4'd0: p1 <= B1_pin6 * KM;
            4'd2: a16 <= q1 + A1_pin6_crash;
            4'd3: lm <= (neg50 > SWING38) ? SWING : (neg50 < -SWING38) ? -SWING : neg50[31:0];
            4'd4: p2 <= hp_in * KHP;
            4'd6: begin hy <= q2; hx <= lm; end
            4'd7: audio <= (hy_s > 32'sd32767) ? 16'sd32767
                         : (hy_s < -32'sd32768) ? -16'sd32768 : hy_s[15:0];
            default: ;
        endcase
    end
endmodule
