// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 6: the MOTOR TONE.
//
// LM3900 C1 amplifiers b (comparator), c (integrator) and d (slow
// relaxation oscillator), CD4016 C2 switches c and d, node D (2.7K / 270
// ohm) and the Sallen-Key low-pass around the 741 B1, from
// docs/trace/SHEET_06.net. What it does and how the model was checked:
// docs/SHEET_06_SOUND.md. This module is the fixed-point twin of
// scripts/motor_model.py (run_fixed), step for step and bit for bit
// (tests/sound/tb_motor.v); that model was checked against ngspice
// (scripts/spice_sheet06_motor.py) within 5% in frequency.
//
// One step per `step` strobe (57.272727 MHz / 128 = 447 443 Hz in the core).
// Voltages are Q24 (1 V = 2**24), constants Q30; every product is
// (a * k) >>> 30. A step takes about 40 clk cycles on one multiplier
// (operands registered, product registered); `step` must come at most once
// per 64 clk.
//
// Inputs: RPM is sheet 10's C1_pin5_RPM (1 LSB = 1/1024 V), CASTOP high
// silences the tone, BD SHFT doubles the slow oscillator's coupling.
// Output: the filter output, B1.6, in Q24 (1 V = 2**24); the LM380 and the
// speaker's 500 MF are in rtl/wheels_sndmix.v.
//
// There is no reset: the board has none; every state starts at 0.
module wheels_motor (
    input                    clk,
    input                    step,                // one model step
    input      signed [15:0] C1_pin5_RPM,         // RPM, 1 LSB = 1/1024 V
    input                    C3_pin2_CASTOP,      // CASTOP high: motor off
    input                    D2_pin3_BDSHFT,      // BD SHFT
    output reg               C1_pin4 = 1'b0,      // C1b's output (the tone), high = VOH
    output reg signed [31:0] B1_pin6 = 32'sd0     // B1.6, the filter's output, Q24
);
    // ---- constants: scripts/motor_model.py consts() -------------------------
    localparam signed [31:0] VIN = -32'sd3858760, VOH = 32'sd58720256, VOL = -32'sd10066330;
    localparam signed [31:0] K8C = 32'sd2884, A13 = 32'sd10780124;
    localparam signed [31:0] K8R = 32'sd352901, KW8 = 32'sd42852, KW8_BD = 32'sd85705;
    localparam signed [31:0] KB13 = 32'sd962599784, KUP = 32'sd5487943;
    localparam signed [31:0] KT1 = 32'sd199977, KT2 = 32'sd13332;
    localparam signed [31:0] KTW = 32'sd4285, KTW_BD = 32'sd8570;
    localparam signed [31:0] KU = 32'sd9118, KU_BD = 32'sd18235;
    localparam signed [31:0] THB00 = 32'sd7805300, THB01 = -32'sd50914956;
    localparam signed [31:0] THB10 = 32'sd38758452, THB11 = -32'sd19961804;
    localparam signed [31:0] THD0 = 32'sd22705565, THD1 = 32'sd44642973;
    localparam signed [31:0] XH = 32'sd5338205, XL = -32'sd915121;
    localparam signed [31:0] B0 = 32'sd111016, B1 = 32'sd222033, B2 = 32'sd111016;
    localparam signed [31:0] A1 = -32'sd2145591697, A2 = 32'sd1072293939;

    // ---- state --------------------------------------------------------------
    reg signed [31:0] vo9 = 0, vt = 0, u = 0;     // C1c out, node T, the 0.047 MF
    reg               c1d = 1'b0;                 // C1d's output
    reg signed [31:0] x1 = 0, x2 = 0, y1 = 0, y2 = 0;

    // ---- the step's inputs and working registers -------------------------------
    reg signed [31:0] r14 = 0;                    // RPM << 14 (Q24)
    reg               ca = 1'b0, bd = 1'b0;
    reg signed [31:0] dw = 0, m1 = 0, m2 = 0, m3 = 0, m4 = 0, m5 = 0, m6 = 0, m7 = 0;
    reg signed [31:0] vo9n = 0, vtn = 0, x0 = 0;
    reg               c1bn = 1'b0;
    reg signed [63:0] acc = 0;

    // one multiplier: operands at phase 0, product at phase 1, used at phase 2
    reg signed [31:0] ma = 0, mk = 0;
    reg signed [63:0] prod = 0;
    reg [4:0] st = 5'd31;                         // 31: idle
    reg [1:0] ph = 2'd0;
    wire signed [31:0] q = prod[61:30];           // (a * k) >>> 30
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [63:0] acc_last = acc - prod;     // the biquad's sum at step 12
    /* verilator lint_on UNUSEDSIGNAL */
    function signed [31:0] clampv(input signed [31:0] v);
        clampv = (v > VOH) ? VOH : (v < VOL) ? VOL : v;
    endfunction
    function signed [31:0] pos(input signed [31:0] v);
        pos = v[31] ? 32'sd0 : v;
    endfunction

    // operands for each multiply step
    always @* begin
        ma = 0; mk = 0;
        case (st)
            5'd0:  begin ma = dw;                  mk = bd ? KW8_BD : KW8; end
            5'd1:  begin ma = r14 - VIN;           mk = K8R;  end
            5'd2:  begin ma = r14;                 mk = KB13; end
            5'd3:  begin ma = A13 + m3;            mk = KUP;  end
            5'd4:  begin ma = (c1d ? VOH : VOL) - vt; mk = KT1; end
            5'd5:  begin ma = vt - VIN;            mk = KT2;  end
            5'd6:  begin ma = dw;                  mk = bd ? KTW_BD : KTW; end
            5'd7:  begin ma = dw;                  mk = bd ? KU_BD : KU;   end
            5'd8:  begin ma = x0;                  mk = B0;   end
            5'd9:  begin ma = x1;                  mk = B1;   end
            5'd10: begin ma = x2;                  mk = B2;   end
            5'd11: begin ma = y1;                  mk = A1;   end
            5'd12: begin ma = y2;                  mk = A2;   end
            default: ;
        endcase
    end
    reg signed [31:0] ma_r = 0, mk_r = 0;
    always @(posedge clk) begin
        if (ph == 2'd0) begin ma_r <= ma; mk_r <= mk; end
        if (ph == 2'd1) prod <= ma_r * mk_r;
    end

    // the integrator's and node T's new values, from m1-m8 (used at st 8)
    wire signed [31:0] i8  = pos(K8C + m2 + m1);
    wire signed [31:0] i13 = C1_pin4 ? pos(m4) : 32'sd0;
    wire signed [31:0] vo9_next = clampv(vo9 + i13 - i8);
    wire signed [31:0] vt_next  = vt + m5 - m6 - m7;
    wire signed [31:0] thb = C1_pin4 ? (ca ? THB11 : THB10) : (ca ? THB01 : THB00);

    always @(posedge clk) begin
        if (step) begin
            r14 <= {{2{C1_pin5_RPM[15]}}, C1_pin5_RPM, 14'd0};
            ca  <= C3_pin2_CASTOP;
            bd  <= D2_pin3_BDSHFT;
            dw  <= vt - u - VIN;
            st  <= 5'd0;
            ph  <= 2'd0;
        end else if (st != 5'd31) begin
            if (ph != 2'd2) ph <= ph + 2'd1;
            else begin
                ph <= 2'd0;
                case (st)
                    5'd0:  m1 <= q;
                    5'd1:  m2 <= q;
                    5'd2:  m3 <= q;
                    5'd3:  m4 <= q;
                    5'd4:  m5 <= q;
                    5'd5:  m6 <= q;
                    5'd6:  m7 <= q;
                    5'd7:  begin
                        // m8 is q: the integrator, node T, the 0.047 MF, comparators
                        vo9n <= vo9_next;
                        vtn  <= vt_next;
                        u    <= u + q;
                        c1bn <= vo9_next < thb;
                        x0   <= (vo9_next < thb) ? XH : XL;
                    end
                    5'd8:  acc <= prod;
                    5'd9, 5'd10: acc <= acc + prod;
                    5'd11: acc <= acc - prod;
                    5'd12: begin
                        // the biquad's output; then commit the step
                        B1_pin6 <= acc_last[61:30];
                        vo9 <= vo9n; vt <= vtn;
                        c1d <= vtn < (c1d ? THD1 : THD0);
                        C1_pin4 <= c1bn;
                        x2 <= x1; x1 <= x0; y2 <= y1; y1 <= acc_last[61:30];
                    end
                    default: ;
                endcase
                st <= (st == 5'd12) ? 5'd31 : st + 5'd1;
            end
        end
    end
endmodule
