// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 10: CONTROLLED CAR SPEED GEN. & CONTROL.
//
// Source: docs/trace/SHEET_10_TRACE.md (trace and review, 13 and
// 15 November 2026) and its netlist docs/trace/SHEET_10.net; what the
// circuit does and the model are in docs/SHEET_10_LOGIC.md. Nothing here
// is from MAME or any other emulator or core.
//
// Wire names: docs/NET_NAMES.md. Chips by board position; the sheet's
// parts have no drawn references and are named after what they connect to
// (R_N1_E2 is the 33K from node N1 to E2 pin 10). A wire whose driver is
// on a sheet not transcribed yet is NET_<label>.
//
// The sheet is analog: LM3900 Norton amplifiers (C1, E1, F1), CD4016
// switches (C2, E2, F2) and two 555s (A2, D2) around resistors and
// capacitors. The digital parts are modelled as such: the two 555
// flip-flops are registers with the 555's priority (reset, trigger,
// threshold), each 4016 switch is its control wire, each LM3900 used as a
// comparator is a register holding its decision. The analog parts are a
// stepped fixed-point difference equation, the one in
// scripts/speed_model.py, which this module follows bit for bit
// (tests/test_speed_model.py checks it, and checks the Python model
// against an ngspice run of the drawn circuit). In short:
//
// - Every pixel: A2's timing capacitor (node B), A2's flip-flop (DSPED1)
//   and the F1 amplifier b comparator (DSPED2). Four multipliers.
// - Once per line (455 pixels, 63.556 us, counted here, not taken from
//   sheet 1): the accelerator node N1, C1's output and feedback capacitor,
//   nodes Q and P of F1 amplifier c, the bad-shift edge capacitor Z, D2's
//   capacitor, the E1 comparators, D2's flip-flop. At each line tick the
//   state computed during the line before is committed, and the next one
//   is computed from it by a sequencer with one multiplier, one step per
//   three clk (operands, product, result: registered for timing), 32 steps, 96 clk (a line has 3640 clk cycles). So a slow input acts one
//   line late.
//
// Voltages: signed, 1 LSB = 2**-26 V. Rate constants dt/(RC) and ratios:
// Q2.30. Comparator currents: V * (2**40 / R). The constants are worked
// out from the parameters below by constant functions, exactly as
// scripts/speed_model.py's Consts.
//
// Parameters: the drawn values (ohms, pF), the uncertain readings (trace
// U5-U9) and the stand-ins only the real board can settle: the 50K high
// gear speed pot VR_A2, the accelerator pot's top voltage, and data-sheet
// levels of the LM3900, the 1N914 and the 4016 (trace U12). The defaults
// are those of scripts/speed_model.py (a test checks).
//
// There is no reset: the board has none. At power-up every capacitor is
// at 0 V and the flip-flops are clear, as in the model.
module wheels_speed #(
    parameter integer R_ACC_N1 = 100000, R_ACC_D = 27000, C_N1 = 10000000,
    parameter integer R_N1_C2 = 330, R_N1_E2 = 33000, R_N1_C1 = 470000,
    parameter integer R_C1_1 = 2700000, R_C1_6 = 2700000,
    parameter integer R_C1_5_6 = 470000, R_C1_6_T = 470000,
    parameter integer C_T_X = 3300000,      // U5: value unreadable, stand-in
    parameter integer R_T_E2 = 10000,
    parameter integer R_C1_5_M = 220000, R_M_F1 = 220000,
    parameter integer R_F1_3_B = 280000,    // U6: 280K, 270K or 220K
    parameter integer R_F1_3_P = 470000,
    parameter integer VR_A2 = 25000,        // stand-in: 50K pot, high gear speed adjustment
    parameter integer R_A2_7 = 270, C_A2 = 100000,
    parameter integer C_P_Q = 10000000, C_Q = 100000000,
    parameter integer R_Q_F1_8 = 1000000, R_Q_F1_9 = 100000, R_Q_F2 = 270,
    parameter integer R_F1_13 = 6800000, R_F1_9_13 = 6800000,
    parameter integer R_C1_5_E1 = 150000, R_E1_8 = 470000,
    parameter integer R_E1_9_1 = 470000, R_E1_5_1 = 680000,
    parameter integer R_E1_6 = 1000000,
    parameter integer R_E1_6_CA = 820000,   // U7: 820K, 220K or 120K
    parameter integer R_E1_11 = 470000,
    parameter integer R_E1_12_LO = 180000,  // U8: 180K or 280K
    parameter integer R_E1_12_CA = 220000,
    parameter integer R_E1_3 = 5600000, R_E1_3_Z = 470000,  // U9
    parameter integer C_Z_HI = 33000,                        // U9
    parameter integer R_E1_2 = 1000000, R_E1_2_C1 = 220000,
    parameter integer R_D2_7 = 470000, R_D2_7_6 = 100000, C_D2 = 4700000,
    parameter integer RON = 1000,           // CD4016 on-resistance (data sheet)
    parameter integer V5_MV = 5000, V12_MV = 12000,
    parameter integer VIN_MV = -230,        // LM3900 input voltage (data sheet)
    parameter integer VOH_MV = 3500, VOL_MV = -600,  // LM3900 output swing
    parameter integer VD_MV = 350,          // 1N914 drop at these currents
    parameter integer VSH_MV = 5000,        // an open shift line (2.2K pull-up)
    parameter integer VCA_MV = 3500,        // CASTOP high (TTL)
    parameter integer VACC_LO_MV = -700,    // accelerator released
    parameter integer VACC_HI_MV = 5000     // stand-in: accelerator floored
)(
    input              clk,
    input              pxl_cen,                    // one clk cycle per pixel
    input        [7:0] EC18_R_ACC_N1_R_ACC_D_ACCELERATOR, // pedal: 0 released, 255 floored
    input              EC15_R_HI_C_Z_HI_HISHFT,    // HI SHFT row high (not grounded)
    input              EC16_R_LO_R_E1_12_LO_LOSHFT,// LO SHFT row high
    input              C3_pin2_CASTOP,             // CASTOP (sheet 2, C3 pin 2)
    input              K2_pin5_VRST_n,             // /VRST (sheet 1)
    input        [3:0] VR_A2_SEL,                  // the pot's setting: 0 = VR_A2, else the table below
    output             A2_pin3_DSPED1,             // DSPED1, TP146
    output             F1_pin4_DSPED2,             // DSPED2, TP145
    output             E1_pin5_CRSHEN,             // CRSH EN, TP147
    output             D2_pin3_BDSHFT,             // BD SHFT
    output signed [15:0] C1_pin5_RPM,              // the RPM wire, 1 LSB = 1/1024 V
    output             E1_pin10_E2_pin13,          // E2 switch a (low shift)
    output             E1_pin4_D2_pin2,            // D2 trigger (low: bad shift edge)
    output             F1_pin9_R_F1_9_13_R_Q_F1_9  // F1 amplifier c
);
    // ------------------------------------------------------------ constants
    localparam integer LINE_PX  = 455;
    localparam [8:0]   LAST_PX  = 9'd454;
    localparam integer PIXEL_PS = 139683;            // 44/315 us
    localparam integer LINE_PS  = LINE_PX * PIXEL_PS;

    // The functions keep only the low bits of their wide temporaries, by
    // design (the values fit).
    /* verilator lint_off UNUSEDSIGNAL */
    // Constant functions (elaboration only). Integer arguments are widened
    // to 64 bits; rdiv rounds half up, as rdiv() in scripts/speed_model.py.
    function [63:0] w64(input integer a);
        w64 = {{32{a[31]}}, a};
    endfunction
    function [63:0] rdiv(input [63:0] a, input [63:0] b);
        rdiv = (a + b / 64'd2) / b;
    endfunction
    function signed [63:0] sdiv(input signed [63:0] a, input [63:0] b);
        sdiv = (a < 0) ? -$signed(rdiv(-a, b)) : $signed(rdiv(a, b));
    endfunction
    function signed [63:0] mv64(input integer x_mv);       // 2**26 per volt
        mv64 = sdiv($signed(w64(x_mv)) * 64'sd67108864, 64'd1000);
    endfunction
    function signed [35:0] mv(input integer x_mv);
        reg signed [63:0] t;
        begin t = mv64(x_mv); mv = t[35:0]; end
    endfunction
    function [31:0] kg(input integer dt, input integer r, input integer c);
        reg [63:0] t;                                       // dt / (R C), Q2.30
        begin t = rdiv(w64(dt) << 30, w64(r) * w64(c)); kg = t[31:0]; end
    endfunction
    function [31:0] kr(input integer n, input integer d);
        reg [63:0] t;                                       // n / d, Q2.30
        begin t = rdiv(w64(n) << 30, w64(d)); kr = t[31:0]; end
    endfunction
    function [31:0] gc(input integer r);
        reg [63:0] t;                                       // 2**40 / R
        begin t = rdiv(64'd1 << 40, w64(r)); gc = t[31:0]; end
    endfunction
    function signed [35:0] vratio(input integer v_mv, input integer vin_mv,
                                  input integer num, input integer den);
        reg signed [63:0] t;                                // (V - VIN) num / den
        begin t = sdiv((mv64(v_mv) - mv64(vin_mv)) * $signed(w64(num)), w64(den));
              vratio = t[35:0]; end
    endfunction
    function signed [63:0] icur(input integer v_mv, input integer vin_mv, input integer r);
        icur = (mv64(v_mv) - mv64(vin_mv)) * $signed({32'd0, gc(r)});
    endfunction
    function signed [35:0] vfrac(input signed [63:0] v, input integer den);
        reg signed [63:0] t;
        begin t = sdiv(v, w64(den)); vfrac = t[35:0]; end
    endfunction

    // Runtime arithmetic, as mulq() and V * G in the model.
    function signed [35:0] mulq(input signed [35:0] v, input [31:0] k);
        reg signed [71:0] p;
        begin
            p = $signed({{36{v[35]}}, v}) * $signed({40'd0, k}) + 72'sd536870912;
            mulq = p[65:30];
        end
    endfunction
    function signed [63:0] curr(input signed [35:0] v, input [31:0] g);
        curr = $signed({{28{v[35]}}, v}) * $signed({32'd0, g});
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */

    localparam signed [35:0] V5  = mv(V5_MV),  V12 = mv(V12_MV);
    localparam signed [35:0] VIN = mv(VIN_MV), VOH = mv(VOH_MV), VOL = mv(VOL_MV);
    localparam signed [35:0] VD  = mv(VD_MV),  VSH = mv(VSH_MV), VCA = mv(VCA_MV);
    localparam signed [35:0] VACC_LO = mv(VACC_LO_MV);
    localparam signed [35:0] ACC_STEP = vfrac(mv64(VACC_HI_MV) - mv64(VACC_LO_MV), 255);
    localparam signed [35:0] TH_HI = vfrac(64'sd2 * mv64(V5_MV), 3);
    // C1
    localparam [31:0] K_A1 = kr(R_C1_5_6, R_N1_C1);
    localparam signed [35:0] C_B1 = vratio(V5_MV, VIN_MV, R_C1_5_6, R_C1_1);
    localparam signed [35:0] C_XB = vratio(V5_MV, VIN_MV, R_C1_5_6, R_C1_6);
    localparam [31:0] K_1 = kr(R_C1_6_T, R_C1_6_T + R_C1_5_6);
    localparam [31:0] K_2 = kr(R_C1_5_6, R_C1_6_T + R_C1_5_6);
    // N1
    localparam [31:0] G_N1_ACC = kg(LINE_PS, R_ACC_N1, C_N1);
    localparam [31:0] G_N1_D   = kg(LINE_PS, R_ACC_D, C_N1);
    localparam [31:0] G_N1_C2  = kg(LINE_PS, R_N1_C2 + RON, C_N1);
    localparam [31:0] G_N1_E2  = kg(LINE_PS, R_N1_E2 + RON, C_N1);
    localparam [31:0] G_N1_C1  = kg(LINE_PS, R_N1_C1, C_N1);
    // C1's feedback capacitor
    localparam [31:0] G_C_RT   = kg(LINE_PS, R_C1_6_T, C_T_X);
    localparam [31:0] G_C_10K  = kg(LINE_PS, R_T_E2 + RON, C_T_X);
    // Q and P
    localparam [31:0] G_Q_9    = kg(LINE_PS, R_Q_F1_9, C_Q);
    localparam [31:0] G_Q_P    = kg(LINE_PS, R_F1_3_P, C_Q);
    localparam [31:0] G_Q_8    = kg(LINE_PS, R_Q_F1_8, C_Q);
    localparam [31:0] G_Q_F2   = kg(LINE_PS, R_Q_F2 + RON, C_Q);
    localparam [31:0] G_PQ_P   = kg(LINE_PS, R_F1_3_P, C_P_Q);
    localparam [31:0] K_CLQ    = kr(C_P_Q, C_P_Q + C_Q);
    // Z
    localparam [31:0] G_Z      = kg(LINE_PS, R_E1_3_Z, C_Z_HI);
    localparam [31:0] G_ZB     = kg(LINE_PS, R_E1_3_Z + R_E1_3, C_Z_HI);
    // D2
    localparam [31:0] G_D2_UP  = kg(LINE_PS, R_D2_7 + R_D2_7_6, C_D2);
    localparam [31:0] G_D2_DN  = kg(LINE_PS, R_D2_7_6, C_D2);
    // B, every pixel
    // The 50K "C CAR SPEED ADJ" pot is the operator's (the ops manual's high
    // gear speed adjustment), so the game top sets it at run time
    // (VR_A2_SEL, from the OSD; 23 November 2026): 0 is VR_A2, 1-7 are
    // 10K, 15K, 20K, 25K, 30K, 40K, 50K, and 8 is 34.4K, which gives 8
    // lines a frame in low gear at full pedal, Speed Race's measured top
    // speed (docs/SPEED_RACE.md). Registered and loaded only on pxl_cen,
    // so it changes the per-pixel product from the next pixel; kept out of
    // register retiming (preserve), so Wheels.sdc can give its paths into
    // vb, a2q and dsped2 the same 8 cycles as vb's (timing, 23 November
    // 2026).
    localparam [31:0] G_B_POT0 = kg(PIXEL_PS, VR_A2, C_A2);
    (* preserve *) reg [31:0] G_B_POT = G_B_POT0;
    always @(posedge clk) if (pxl_cen)
        case (VR_A2_SEL)
            4'd1: G_B_POT <= kg(PIXEL_PS, 10000, C_A2);
            4'd2: G_B_POT <= kg(PIXEL_PS, 15000, C_A2);
            4'd3: G_B_POT <= kg(PIXEL_PS, 20000, C_A2);
            4'd4: G_B_POT <= kg(PIXEL_PS, 25000, C_A2);
            4'd5: G_B_POT <= kg(PIXEL_PS, 30000, C_A2);
            4'd6: G_B_POT <= kg(PIXEL_PS, 40000, C_A2);
            4'd7: G_B_POT <= kg(PIXEL_PS, 50000, C_A2);
            4'd8: G_B_POT <= kg(PIXEL_PS, 34400, C_A2);
            default: G_B_POT <= G_B_POT0;
        endcase
    localparam [31:0] G_B_DIS  = kg(PIXEL_PS, R_A2_7, C_A2);
    localparam [31:0] G_B_F1   = kg(PIXEL_PS, R_F1_3_B, C_A2);
    // comparator conductances
    localparam [31:0] GC_F1_9_13 = gc(R_F1_9_13), GC_Q_8 = gc(R_Q_F1_8);
    localparam [31:0] GC_E1_13 = gc(R_C1_5_E1), GC_E1_9_1 = gc(R_E1_9_1);
    localparam [31:0] GC_E1_5_1 = gc(R_E1_5_1), GC_E1_6_CA = gc(R_E1_6_CA);
    localparam [31:0] GC_E1_12_LO = gc(R_E1_12_LO), GC_E1_12_CA = gc(R_E1_12_CA);
    localparam [31:0] GC_E1_3_Z = gc(R_E1_3_Z), GC_E1_2_C1 = gc(R_E1_2_C1);
    localparam [31:0] GC_F1P_LO = gc(R_C1_5_M + R_M_F1), GC_F1P_HI = gc(R_C1_5_M + RON);
    localparam [31:0] GC_F1_B = gc(R_F1_3_B), GC_F1_P = gc(R_F1_3_P);
    // constant currents
    localparam signed [63:0] I_F1_13 = icur(V5_MV, VIN_MV, R_F1_13);
    localparam signed [63:0] I_E1_8  = icur(V5_MV, VIN_MV, R_E1_8);
    localparam signed [63:0] I_E1_6  = icur(V5_MV, VIN_MV, R_E1_6);
    localparam signed [63:0] I_E1_11 = icur(V5_MV, VIN_MV, R_E1_11);
    localparam signed [63:0] I_E1_3  = icur(V5_MV, VIN_MV, R_E1_3);
    localparam signed [63:0] I_E1_2  = icur(V5_MV, VIN_MV, R_E1_2);

    // ------------------------------------------------------------ state
    // Committed slow state (s_) and the one being computed (p_), as
    // speed_model.Slow. s_hi/s_lo/s_ca are the inputs the committed state
    // was computed with (for the testbench; s_e1c, s_lo and the unused bits
    // of s_vo are only there).
    /* verilator lint_off UNUSEDSIGNAL */
    reg signed [35:0] s_vn1 = 0, s_vc = 0, s_vq = 0, s_vpq = 0, s_vz = 0, s_v6 = 0, s_vo = 0;
    reg signed [63:0] s_ipx = 0;
    reg s_f1c = 1'b1, s_e1c = 1'b0, s_e1a = 1'b0, s_e1d = 1'b0, s_e1b = 1'b1, s_d2q = 1'b0;
    reg s_hi = 1'b0, s_lo = 1'b0, s_ca = 1'b0;
    reg signed [35:0] p_vn1 = 0, p_vc = 0, p_vq = 0, p_vpq = 0, p_vz = 0, p_v6 = 0, p_vo = 0;
    reg signed [63:0] p_ipx = 0;
    reg p_f1c = 1'b1, p_e1c = 1'b0, p_e1a = 1'b0, p_e1d = 1'b0, p_e1b = 1'b1, p_d2q = 1'b0;
    reg p_hi = 1'b0, p_lo = 1'b0, p_ca = 1'b0;
    /* verilator lint_on UNUSEDSIGNAL */
    // Fast state, as speed_model.Fast
    // Kept out of register retiming (preserve): Wheels.sdc gives the paths
    // between these 8 cycles by name; with the OSD's speed pot the product
    // into vb_next is a real multiplier, and retiming moved vb into the
    // adder, out of the SDC's reach.
    (* preserve *) reg signed [35:0] vb = 0;   // node B
    (* preserve *) reg a2q = 1'b0;             // A2's flip-flop, DSPED1
    (* preserve *) reg dsped2 = 1'b0;
    reg [8:0] px = 9'd0;                 // pixel within the line

    assign A2_pin3_DSPED1 = a2q;
    assign F1_pin4_DSPED2 = dsped2;
    assign E1_pin5_CRSHEN = s_e1a;
    assign D2_pin3_BDSHFT = s_d2q;
    assign E1_pin10_E2_pin13 = s_e1d;
    assign E1_pin4_D2_pin2 = s_e1b;
    assign F1_pin9_R_F1_9_13_R_Q_F1_9 = s_f1c;
    assign C1_pin5_RPM = s_vo[31:16];

    // The 4016 switches: each is its control wire. The slow step reads the
    // same conditions; these names are for the testbench, as are s_e1c,
    // s_lo and the unused bits of s_vo.
    /* verilator lint_off UNUSEDSIGNAL */
    wire c2b_on = s_ca;                      // C2 4-3, control 5: CASTOP
    wire e2a_on = s_e1d;                     // E2 1-2, control 13: E1.10
    wire e2b_on = s_hi;                      // E2 4-3, control 5: HI SHFT
    wire e2c_on = s_hi;                      // E2 8-9, control 6: HI SHFT
    wire e2d_on = s_d2q;                     // E2 11-10, control 12: BD SHFT
    wire f2c_on = s_ca;                      // F2 8-9, control 6: CASTOP (trace U14)
    /* verilator lint_on UNUSEDSIGNAL */

    // ------------------------------------------------------------ every pixel
    wire tick = pxl_cen && px == 9'd0;
    wire signed [63:0] ipx_now = tick ? p_ipx : s_ipx;
    wire signed [35:0] qb1 = mulq(V12 - vb, G_B_POT);
    wire signed [35:0] qb2 = mulq(vb - VIN, G_B_F1);
    wire signed [35:0] qb3 = mulq(vb, G_B_DIS);
    wire signed [35:0] vb_next = vb + qb1 - qb2 - (a2q ? 36'sd0 : qb3);
    wire signed [63:0] i_b = curr(vb_next - VIN, GC_F1_B);

    always @(posedge clk) if (pxl_cen) begin
        vb <= vb_next;
        if (!K2_pin5_VRST_n)     a2q <= 1'b1;   // trigger
        else if (vb_next > TH_HI) a2q <= 1'b0;  // threshold
        dsped2 <= ipx_now > i_b;
        px <= (px == LAST_PX) ? 9'd0 : px + 9'd1;
    end

    // ------------------------------------------------------------ once a line
    // Inputs sampled at the tick; the sequencer then runs steps 0..31,
    // three clk each.
    reg  [7:0] i_acc = 8'd0;
    reg        i_hi = 1'b0, i_lo = 1'b0, i_ca = 1'b0;
    reg  [5:0] st = 6'd63;               // 63: idle
    reg  [1:0] ph = 2'd0;                // phase within a step: 0 operands, 1 product, 2 result
    // working registers
    reg signed [35:0] w_t1 = 0, w_vo = 0, w_a = 0, w_dn = 0, w_dc = 0, w_dpq = 0, w_dq = 0;
    reg signed [35:0] w_dz = 0, w_dv6 = 0, w_delta = 0;
    reg signed [63:0] w_iz = 0, w_in3 = 0, w_ipa = 0, w_ipf = 0, w_ipd = 0, w_ip2 = 0;
    reg               w_clamp = 1'b0;

    // the slow step reads the committed state (s_), which the tick has just
    // set to the previous p_
    wire signed [35:0] vacc = VACC_LO + $signed({28'd0, i_acc}) * ACC_STEP;
    wire signed [35:0] vhi  = i_hi ? VSH : 36'sd0;
    wire signed [35:0] vlo  = i_lo ? VSH : 36'sd0;
    wire signed [35:0] vca  = i_ca ? VCA : 36'sd0;
    wire signed [35:0] v9   = s_f1c ? VOH : VOL;
    wire signed [35:0] d1   = s_vn1 - VIN;
    wire signed [35:0] xp   = (w_t1 > 0) ? w_t1 : 36'sd0;
    wire signed [35:0] e_d  = s_vn1 - vacc - VD;
    wire signed [35:0] ip   = s_vq + s_vpq - VIN;
    wire signed [35:0] iz_v = vhi + s_vz - VIN;
    wire signed [35:0] n_vp = p_vq + p_vpq;      // after the apply step
    wire signed [35:0] v9e  = p_e1c ? VOH : VOL;
    wire signed [35:0] v5e  = s_e1a ? VOH : VOL;

    // the one multiplier: operands by step
    reg signed [35:0] ma;
    reg        [31:0] mk;
    always @* begin
        ma = 36'sd0; mk = 32'd0;
        case (st)
            6'd0:  begin ma = d1;                   mk = K_A1;        end
            6'd1:  begin ma = xp - C_XB;            mk = K_1;         end
            6'd2:  begin ma = s_vc;                 mk = K_2;         end
            6'd3:  begin ma = vacc - s_vn1;         mk = G_N1_ACC;    end
            6'd4:  begin ma = e_d;                  mk = G_N1_D;      end
            6'd5:  begin ma = s_vn1;                mk = G_N1_C2;     end
            6'd6:  begin ma = s_vn1;                mk = G_N1_E2;     end
            6'd7:  begin ma = d1;                   mk = G_N1_C1;     end
            6'd8:  begin ma = w_vo - VIN + s_vc;    mk = G_C_RT;      end
            6'd9:  begin ma = s_vc;                 mk = G_C_10K;     end
            6'd10: begin ma = ip;                   mk = G_PQ_P;      end
            6'd11: begin ma = v9 - s_vq;            mk = G_Q_9;       end
            6'd12: begin ma = ip;                   mk = G_Q_P;       end
            6'd13: begin ma = s_vq - VIN;           mk = G_Q_8;       end
            6'd14: begin ma = s_vq;                 mk = G_Q_F2;      end
            6'd15: begin ma = iz_v;                 mk = GC_E1_3_Z;   end
            6'd16: begin ma = (w_iz + I_E1_3 >= 0) ? iz_v : vhi + s_vz - V5;
                         mk = (w_iz + I_E1_3 >= 0) ? G_Z : G_ZB;      end
            6'd17: begin ma = s_d2q ? V5 - s_v6 : s_v6;
                         mk = s_d2q ? G_D2_UP : G_D2_DN;              end
            6'd19: begin ma = w_delta;              mk = K_CLQ;       end
            6'd20: begin ma = v9 - VIN;             mk = GC_F1_9_13;  end
            6'd21: begin ma = p_vq - VIN;           mk = GC_Q_8;      end
            6'd22: begin ma = w_vo - VIN;           mk = GC_E1_13;    end
            6'd23: begin ma = v9e - VIN;            mk = GC_E1_9_1;   end
            6'd24: begin ma = v5e - VIN;            mk = GC_E1_5_1;   end
            6'd25: begin ma = vca - VIN;            mk = GC_E1_6_CA;  end
            6'd26: begin ma = vlo - VIN;            mk = GC_E1_12_LO; end
            6'd27: begin ma = vca - VIN;            mk = GC_E1_12_CA; end
            6'd28: begin ma = w_vo - VIN;           mk = GC_E1_2_C1;  end
            6'd29: begin ma = w_vo - VIN;           mk = i_hi ? GC_F1P_HI : GC_F1P_LO; end
            6'd30: begin ma = n_vp - VIN;           mk = GC_F1_P;     end
            default: ;
        endcase
    end
    // Registered in two stages (Quartus timing at 57 MHz): the
    // operands at phase 0, the product at phase 1; the step's result is
    // taken at phase 2. Every operand is a register set by an earlier step
    // or at the tick, so the values are those of one step per clk.
    reg signed [35:0] ma_r = 36'sd0;
    reg        [31:0] mk_r = 32'd0;
    reg signed [71:0] prod = 72'sd0;
    always @(posedge clk) begin
        if (ph == 2'd0) begin ma_r <= ma; mk_r <= mk; end
        if (ph == 2'd1) prod <= $signed({{36{ma_r[35]}}, ma_r}) * $signed({40'd0, mk_r});
    end
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [71:0] prnd = prod + 72'sd536870912;
    /* verilator lint_on UNUSEDSIGNAL */
    wire signed [35:0] q    = prnd[65:30];                      // mulq(ma, mk)
    wire signed [63:0] cur  = prod[63:0];                       // ma * mk, a current

    always @(posedge clk) begin
        if (tick) begin
            // commit the state computed during the line before
            s_vn1 <= p_vn1; s_vc <= p_vc; s_vq <= p_vq; s_vpq <= p_vpq;
            s_vz <= p_vz; s_v6 <= p_v6; s_vo <= p_vo; s_ipx <= p_ipx;
            s_f1c <= p_f1c; s_e1c <= p_e1c; s_e1a <= p_e1a; s_e1d <= p_e1d;
            s_e1b <= p_e1b; s_d2q <= p_d2q;
            s_hi <= p_hi; s_lo <= p_lo; s_ca <= p_ca;
            i_acc <= EC18_R_ACC_N1_R_ACC_D_ACCELERATOR;
            i_hi <= EC15_R_HI_C_Z_HI_HISHFT;
            i_lo <= EC16_R_LO_R_E1_12_LO_LOSHFT;
            i_ca <= C3_pin2_CASTOP;
            st <= 6'd0;
            ph <= 2'd0;
        end else if (st != 6'd63 && ph != 2'd2) begin
            ph <= ph + 2'd1;
        end else if (st != 6'd63) begin
            ph <= 2'd0;
            st <= (st == 6'd31) ? 6'd63 : st + 6'd1;
            case (st)
                // S1: C1, the speed voltage
                6'd0:  w_t1 <= q + C_B1;
                6'd1:  w_a <= q;
                6'd2:  w_vo <= clampv(i_hi ? VIN + w_a - q : VIN + xp - C_XB);
                // S2: N1
                6'd3:  w_dn <= q;
                6'd4:  if (e_d > 0)  w_dn <= w_dn - q;
                6'd5:  if (i_ca)     w_dn <= w_dn - q;
                6'd6:  if (s_d2q)    w_dn <= w_dn - q;
                6'd7:  if (w_t1 > 0) w_dn <= w_dn - q;
                // S3: C1's feedback capacitor
                6'd8:  w_dc <= i_hi ? -q : 36'sd0;
                6'd9:  if (s_e1d)    w_dc <= w_dc - q;
                // S4: Q and P
                6'd10: w_dpq <= -q;
                6'd11: w_dq <= q;
                6'd12: w_dq <= w_dq - q;
                6'd13: if (s_vq > VIN) w_dq <= w_dq - q;
                6'd14: if (i_ca)       w_dq <= w_dq - q;
                // S5: Z
                6'd15: w_iz <= cur;
                6'd16: begin
                    w_dz <= -q;
                    w_in3 <= (w_iz + I_E1_3 >= 0) ? w_iz + I_E1_3 : 64'sd0;
                end
                // S6: D2's capacitor
                6'd17: w_dv6 <= s_d2q ? q : -q;
                // apply
                6'd18: begin
                    p_vn1 <= s_vn1 + w_dn; p_vc <= s_vc + w_dc;
                    p_vq <= s_vq + w_dq;   p_vpq <= s_vpq + w_dpq;
                    p_vz <= s_vz + w_dz;   p_v6 <= s_v6 + w_dv6;
                    p_vo <= w_vo;
                    w_clamp <= s_vq + w_dq + s_vpq + w_dpq < -VD;
                    w_delta <= -VD - (s_vq + w_dq + s_vpq + w_dpq);
                end
                // S7: D_P clamps node P
                6'd19: if (w_clamp) begin
                    p_vq <= p_vq + q;
                    p_vpq <= p_vpq + w_delta - q;
                end
                // S8: the comparators
                6'd20: w_ipf <= (I_F1_13 + cur > 0) ? I_F1_13 + cur : 64'sd0;
                6'd21: p_f1c <= w_ipf > ((p_vq > VIN) ? cur : 64'sd0);
                6'd22: p_e1c <= ((w_vo > VIN) ? cur : 64'sd0) > I_E1_8;
                6'd23: w_ipa <= cur;
                6'd24: w_ipa <= (w_ipa + cur > 0) ? w_ipa + cur : 64'sd0;
                6'd25: p_e1a <= w_ipa > ((I_E1_6 + cur > 0) ? I_E1_6 + cur : 64'sd0);
                6'd26: w_ipd <= cur;
                6'd27: p_e1d <= ((w_ipd + cur > 0) ? w_ipd + cur : 64'sd0) > I_E1_11;
                6'd28: p_e1b <= ((I_E1_2 + cur > 0) ? I_E1_2 + cur : 64'sd0) > w_in3;
                6'd29: w_ip2 <= (w_vo > VIN) ? cur : 64'sd0;
                6'd30: p_ipx <= w_ip2 - cur;
                // S9: D2, reset, then trigger, then threshold
                6'd31: begin
                    if (!i_hi)              p_d2q <= 1'b0;
                    else if (!p_e1b)        p_d2q <= 1'b1;
                    else if (p_v6 > TH_HI)  p_d2q <= 1'b0;
                    else                    p_d2q <= s_d2q;
                    p_hi <= i_hi; p_lo <= i_lo; p_ca <= i_ca;
                end
                default: ;
            endcase
        end
    end

    function signed [35:0] clampv(input signed [35:0] v);
        clampv = (v < VOL) ? VOL : (v > VOH) ? VOH : v;
    endfunction
endmodule
