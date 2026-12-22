// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 6: the CRASH NOISE.
//
// The 1N5239 zener and QN3 (the noise source), the RC ladder round QN4,
// QN5 and QN6, the envelope at node V (QN1, QN2, 2.2K, 10 MF, 22K) and the
// 0.1 MF and 22K into the LM380's input, from docs/trace/SHEET_06.net. How
// it is modelled and checked: docs/SHEET_06_SOUND.md. This module is the
// fixed-point twin of scripts/crash_model.py (run_fixed), step for step and
// bit for bit (tests/sound/tb_crash.v); that model was checked against
// ngspice with transient zener noise (scripts/spice_sheet06_noise.py).
//
// NOT ORIGINAL CIRCUITRY in two places, both stand-ins for what an FPGA
// cannot do: the zener's avalanche noise is a 32-bit xorshift (13, 17, 5),
// its four bytes summed (close to Gaussian), at 40 uV / sqrt Hz (a typical
// 9.1 V zener at low current; the level is not on the drawing); and the
// linear chain from the zener to QN5's collector is SPICE's small-signal
// response fitted with five first-order sections (0.69 dB rms).
//
// One step per `step` strobe (447 443 Hz in the core), about 60 clk cycles
// on one multiplier; `step` must come at most once per 64 clk. Voltages Q24,
// constants Q30, products (a * k) >>> 30.
//
// Input: B2's output (the 0.25 s crash pulse, high during it); the board
// takes it inverted ([B2OUT_n], E4.2) into QN1. Output: the crash's share of
// node A1.6 (the LM380's input), Q24; rtl/wheels_sndmix.v adds the motor's.
//
// There is no reset: every state starts at 0 and the noise at its seed.
module wheels_crash (
    input                    clk,
    input                    step,                // one model step
    input                    B2_pin3,             // B2's output: high during a crash
    output reg signed [31:0] A1_pin6_crash = 32'sd0,  // the crash's share of A1.6, Q24
    output reg signed [31:0] node_V = 32'sd0      // node V (QN6's supply), Q24
);
    // ---- constants: scripts/crash_model.py consts() --------------------------
    localparam signed [31:0] VQE = 32'sd248806113, K1 = 32'sd109079, K2 = 32'sd12797, K3 = 32'sd51058;
    localparam signed [31:0] KD = 32'sd804672268, KV = 32'sd36666606, KLO = 32'sd228455707;
    localparam signed [31:0] V02 = 32'sd3355443, KX = 32'sd756987986;
    localparam signed [31:0] KN = 32'sd2148, G0 = 32'sd14169677;
    localparam signed [63:0] X5LO = -64'sd164752261, X5HI = 64'sd76000788;
    localparam signed [31:0] HB0 = 32'sd1073162390, HA0 = -32'sd1072582956;
    localparam signed [31:0] HB1 = 32'sd1073162390, HA1 = -32'sd1072582956;
    localparam signed [31:0] HB2 = 32'sd1070648468, HA2 = -32'sd1067555112;
    localparam signed [31:0] LB0 = 32'sd3093356,    LA0 = -32'sd1067555112;
    localparam signed [31:0] LB1 = 32'sd3093356,    LA1 = -32'sd1067555112;
    localparam signed [31:0] OB = 32'sd1073236004,  OA = -32'sd1072730184;
    localparam signed [31:0] KDIV = 32'sd77439836;
    localparam [31:0] SEED = 32'h2545F491;

    // ---- state ----------------------------------------------------------------
    reg [31:0] rng = SEED;
    reg signed [31:0] vrc = 0;                        // QN6's collector current x 4.7K
    reg signed [31:0] hx0 = 0, hy0 = 0, hx1 = 0, hy1 = 0, hx2 = 0, hy2 = 0;
    reg signed [31:0] lx0 = 0, ly0 = 0, lx1 = 0, ly1 = 0;
    reg signed [31:0] ox = 0, oy = 0;

    // the noise: next xorshift value and the sum of its four signed bytes
    wire [31:0] r1 = rng ^ (rng << 13);
    wire [31:0] r2 = r1 ^ (r1 >> 17);
    wire [31:0] rnext = r2 ^ (r2 << 5);
    wire signed [9:0] nz = $signed({{2{rnext[7]}},  rnext[7:0]})  + $signed({{2{rnext[15]}}, rnext[15:8]})
                         + $signed({{2{rnext[23]}}, rnext[23:16]}) + $signed({{2{rnext[31]}}, rnext[31:24]});

    // ---- the step's working registers ---------------------------------------------
    reg               b2 = 1'b0;
    reg signed [31:0] xs = 0, ta = 0, m0 = 0, m1 = 0, x5 = 0, vre = 0, lo = 0, vc = 0;

    // one multiplier: operands at phase 0, product at phase 1, used at phase 2
    reg signed [31:0] ma, mk;
    reg signed [31:0] ma_r = 0, mk_r = 0;
    reg signed [63:0] prod = 0;
    reg [4:0] st = 5'd31;                             // 31: idle
    reg [1:0] ph = 2'd0;
    wire signed [31:0] q = prod[61:30];               // (a * k) >>> 30
    wire signed [63:0] q12 = prod >>> 12;             // (x * G0) >>> 12

    always @* begin
        ma = 0; mk = 0;
        case (st)
            5'd0:  begin ma = VQE - node_V;  mk = K1;   end
            5'd1:  begin ma = node_V;        mk = K2;   end
            5'd2:  begin ma = vrc;           mk = K3;   end
            5'd3:  begin ma = xs - hx0;      mk = HB0;  end
            5'd4:  begin ma = hy0;           mk = HA0;  end
            5'd5:  begin ma = xs - hx1;      mk = HB1;  end
            5'd6:  begin ma = hy1;           mk = HA1;  end
            5'd7:  begin ma = xs - hx2;      mk = HB2;  end
            5'd8:  begin ma = hy2;           mk = HA2;  end
            5'd9:  begin ma = xs + lx0;      mk = LB0;  end
            5'd10: begin ma = ly0;           mk = LA0;  end
            5'd11: begin ma = xs + lx1;      mk = LB1;  end
            5'd12: begin ma = ly1;           mk = LA1;  end
            5'd13: begin ma = xs;            mk = G0;   end
            5'd14: begin ma = node_V;        mk = KD;   end
            5'd15: begin ma = vre;           mk = KLO;  end
            5'd16: begin ma = x5;            mk = KX;   end
            5'd17: begin ma = vc - ox;       mk = OB;   end
            5'd18: begin ma = oy;            mk = OA;   end
            5'd19: begin ma = oy;            mk = KDIV; end
            default: ;
        endcase
    end
    always @(posedge clk) begin
        if (ph == 2'd0) begin ma_r <= ma; mk_r <= mk; end
        if (ph == 2'd1) prod <= ma_r * mk_r;
    end

    wire signed [31:0] v_sum  = node_V + (b2 ? m0 : 32'sd0) - m1 - q;   // at st 2
    wire signed [31:0] drive  = q <<< 2;                                // at st 16
    wire signed [31:0] vre_d  = vre - drive;
    wire signed [31:0] vrc_on = (vre_d[31] ? 32'sd0 : vre_d);
    wire signed [31:0] vrc_mx = node_V - lo;

    always @(posedge clk) begin
        if (step) begin
            b2  <= B2_pin3;
            rng <= rnext;
            xs  <= nz * KN;
            st  <= 5'd0;
            ph  <= 2'd0;
        end else if (st != 5'd31) begin
            if (ph != 2'd2) ph <= ph + 2'd1;
            else begin
                ph <= 2'd0;
                case (st)
                    5'd0:  m0 <= q;
                    5'd1:  m1 <= q;
                    5'd2:  node_V <= v_sum[31] ? 32'sd0 : v_sum;
                    5'd3, 5'd5, 5'd7, 5'd9, 5'd11: ta <= q;
                    5'd4:  begin hx0 <= xs; hy0 <= ta - q; xs <= ta - q; end
                    5'd6:  begin hx1 <= xs; hy1 <= ta - q; xs <= ta - q; end
                    5'd8:  begin hx2 <= xs; hy2 <= ta - q; xs <= ta - q; end
                    5'd10: begin lx0 <= xs; ly0 <= ta - q; xs <= ta - q; end
                    5'd12: begin lx1 <= xs; ly1 <= ta - q; xs <= ta - q; end
                    5'd13: x5 <= (q12 > X5HI) ? X5HI[31:0] : (q12 < X5LO) ? X5LO[31:0] : q12[31:0];
                    5'd14: vre <= (q - KV < 0) ? 32'sd0 : q - KV;
                    5'd15: lo <= q + V02;
                    5'd16: begin
                        if (node_V > lo) begin
                            vrc <= (vrc_on > vrc_mx) ? vrc_mx : vrc_on;
                            vc  <= node_V - ((vrc_on > vrc_mx) ? vrc_mx : vrc_on);
                        end else begin
                            vrc <= 32'sd0;
                            vc  <= node_V;
                        end
                    end
                    5'd17: ta <= q;
                    5'd18: begin ox <= vc; oy <= ta - q; end
                    5'd19: A1_pin6_crash <= q;
                    default: ;
                endcase
                st <= (st == 5'd19) ? 5'd31 : st + 5'd1;
            end
        end
    end
endmodule
