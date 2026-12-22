// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 6: SCORE COUNT / AUDIO GEN.
//
// Source: docs/trace/SHEET_06_TRACE.md (trace and review, 19 November 2026)
// and its netlist docs/trace/SHEET_06.net; what the circuit does is in
// docs/SHEET_06_LOGIC.md. Nothing here is from MAME or any other emulator
// or core.
//
// Wire names: docs/NET_NAMES.md. Chips by board position; no part on this
// sheet has a printed designator, so the parts are named after what they
// connect to (R_S_F1_6 is the 820K from node S to F1 pin 6). A wire whose
// driver is on a sheet not transcribed yet is NET_<label>.
//
// What is modelled here:
// - the gates (A4c, E4a, F3c, F3d, F4a) and the two 555 one-shots B2 and D1
//   (crash timing, CRASH): registers with the 555's priority (trigger, then
//   threshold), each timing capacitor counted in pixels from the drawn
//   parts, from about 0.8 V (the 1N914 into pin 7 holds it there between
//   pulses) to 2/3 of 5 V: B2 82K x 3.3 MF x ln(4.2 / 1.667) = 0.250 s
//   = 1 790 521 pixels; D1 120K x 10 MF x the same = 1.109 s = 7 940 224;
// - the score oscillator F1a/F1d with F2a/F2b, which sets the scoring rate:
//   F1a integrates (0.47 MF) the RPM current through 820K (and 470K more
//   through F2b in high gear) downwards, and +5 through F2a and 47K upwards
//   while F1d's output is high; F1d is a comparator with hysteresis (470K
//   from +5, 270K from its output, 100K from F1a's output). With the LM3900
//   constants of sheet 10's model (input -0.23 V on the -0.7 V row, output
//   3.5 V high, -0.6 V low) its thresholds on F1a's output are
//   -0.23 + 100K x ((5.23 / 470K) + (VO + 0.23) / 270K): 0.746 V (output
//   low) and 2.264 V (output high). Node S is RPM less the 1N914's 0.6 V (0
//   when RPM is below it), the 100K's load ignored. F1a's output is stepped
//   once a pixel: dV = (I+ - I-) x dt / C, with each current a constant
//   times a voltage (constants below, Q32 of dt / (R C), dt = one pixel).
//   Because the input sits 0.23 V below ground, a current of 0.23 V / 820K
//   flows even with RPM at 0: the score creeps up, about one point in
//   2.6 s, at standstill (not established on a real board).
//
// Not modelled here: the sound (C1 b, c, d motor-tone oscillators, the 741
// filter, the transistor noise source and the LM380). Their
// outputs are held low; AUDIO OUT has no model yet.
//
// The RPM input is sheet 10's C1_pin5_RPM, the RPM wire's voltage (1 LSB =
// 1/1024 V), not a logic level.
//
// There is no reset: the board has none. INIT sets the power-up state.
module wheels_audio #(
    parameter [23:0] B2_PX = 24'd1790521,
    parameter [23:0] D1_PX = 24'd7940224,
    // F1a's output, volts x 2^32: thresholds and the rail swing
    parameter signed [47:0] TH_LO = 48'sd3202881325,    // 0.7457 V
    parameter signed [47:0] TH_HI = 48'sd9724868700,    // 2.2642 V
    // dt / (R C) x 2^32 with dt = 1 / 7.159091 MHz, C = 0.47 MF
    parameter [31:0] K_820 = 32'd1557,        // 820K
    parameter [31:0] K_470 = 32'd2716,        // 470K
    parameter [31:0] K_47  = 32'd27159,       // 47K
    parameter signed [47:0] V_IN = -48'sd987842478,      // -0.23 V
    parameter signed [47:0] V_5  = 48'sd21474836480,     // 5 V
    parameter signed [47:0] V_D  = 48'sd2576980378,      // 0.6 V, the 1N914
    parameter [2:0] INIT = 3'b000           // bit 0 first: B2 Q, D1 Q, F1d output
) (
    input  clk,                          // system clock (wheels_cen.v)
    input  pxl_cen,                      // one clk cycle per pixel
    // sheet 10
    input  signed [15:0] C1_pin5_RPM,    // the RPM wire, 1 LSB = 1/1024 V
    input  EC15_R_HI_C_Z_HI_HISHFT,      // HI SHFT
    input  D2_pin3_BDSHFT,               // BD SHFT (motor tone)
    input  E1_pin5_CRSHEN,               // CRSH EN (drawn like CRSHSN)
    // sheets 2, 4, 8
    input  C3_pin2_CASTOP,               // CASTOP (U5; motor tone)
    input  C4_pin8_D4,                   // D4 (sheet 4)
    input  F6_pin10_RCAR,                // R CAR
    input  H2_pin6_CCAR,                 // C CAR
    // not transcribed yet
    input  NET_TRIPP,                    // TRIPP (U2: or /IGNTN)
    // outputs
    output F1_pin10_SCOREOSC,            // TP95
    output F3_pin10_GTSCR,               // GTSCR, gated score pulses, TP96 (U3)
    output E4_pin2_B2OUT_n,
    output D1_pin3_CRASH,                // CRASH
    output F4_pin3_S6OUTR,               // TP93 (U9)
    output F3_pin13_S6OUTL,              // TP94 (U9)
    // the analog nodes as the stand-ins give them (not wires of the board)
    output B2_PIN6_HIGH,
    output D1_PIN6_HIGH,
    output signed [47:0] F1_PIN5_V       // F1a's output, volts x 2^32
);
    reg B2_q = INIT[0], D1_q = INIT[1], F1d_q = INIT[2];

    // ---- gates ------------------------------------------------------------
    // A4 7410 9,10,11 -> 8 (TP92)
    wire A4_pin8_B2_pin2 = ~(H2_pin6_CCAR & F6_pin10_RCAR & E1_pin5_CRSHEN);
    wire B2_pin3_E4_pin1 = B2_q;
    assign E4_pin2_B2OUT_n = ~B2_pin3_E4_pin1;               // E4 1 -> 2
    assign D1_pin3_CRASH   = D1_q;
    assign F4_pin3_S6OUTR  = ~(D1_pin3_CRASH & E4_pin2_B2OUT_n);  // F4 1,2 -> 3
    assign F3_pin13_S6OUTL = ~(E4_pin2_B2OUT_n | C4_pin8_D4);     // F3 11,12 -> 13
    assign F1_pin10_SCOREOSC = F1d_q;
    assign F3_pin10_GTSCR  = ~(F1_pin10_SCOREOSC | NET_TRIPP);    // F3 8,9 -> 10
    // the 555s' discharge pins (on while the output is low), kept for the
    // comparison
    /* verilator lint_off UNUSEDSIGNAL */
    wire B2_pin7_D_B2 = B2_q, D1_pin7_D_D1 = D1_q;
    // the sound section's outputs, held low
    wire C1_pin4_C2_pin6 = 1'b0, C1_pin9_C_C1_8_9_R_C1_9_3 = 1'b0,
         C1_pin10_R_C1_12_10_R_C1_10_T = 1'b0, B1_pin6_B1_pin2 = 1'b0,
         A1_pin8_C_OUT_R_A1_8 = 1'b0;
    wire sound_inputs = D2_pin3_BDSHFT ^ C3_pin2_CASTOP;      // not used by this module (rtl/wheels_motor.v)
    /* verilator lint_on UNUSEDSIGNAL */

    // ---- the score oscillator ------------------------------------------------
    // node S: RPM less the diode, 0 below it (volts x 2^32)
    wire signed [47:0] v_rpm = {{22{C1_pin5_RPM[15]}}, C1_pin5_RPM, 10'd0} <<< 12;
    wire signed [47:0] v_s   = (v_rpm > V_D) ? v_rpm - V_D : 48'sd0;
    reg  signed [47:0] v5 = 48'sd6442450944;                   // 1.5 V at power-up
    assign F1_PIN5_V = v5;
    wire signed [47:0] dn_v = v_s - V_IN;                      // across 820K / 470K
    wire [31:0] k_dn = K_820 + (EC15_R_HI_C_Z_HI_HISHFT ? K_470 : 32'd0);   // F2b
    wire signed [79:0] i_dn = dn_v * $signed({1'b0, k_dn});
    wire signed [47:0] up_v = V_5 - V_IN;                      // across 47K
    wire signed [79:0] i_up = up_v * $signed({1'b0, K_47});    // F2a
    /* verilator lint_off UNUSEDSIGNAL */
    wire signed [79:0] dv = (F1d_q ? i_up : 80'sd0) - i_dn;
    /* verilator lint_on UNUSEDSIGNAL */

    // ---- the 555 capacitors (pixels) ---------------------------------------------
    reg [23:0] b2_cnt = 24'd0, d1_cnt = 24'd0;
    reg b2_hi = 1'b0, d1_hi = 1'b0;
    assign B2_PIN6_HIGH = b2_hi;
    assign D1_PIN6_HIGH = d1_hi;

    always @(posedge clk) begin
        // B2 555: reset at +5; trigger (pin 2) first, then threshold
        if (!A4_pin8_B2_pin2) B2_q <= 1'b1;
        else if (b2_hi)       B2_q <= 1'b0;
        if (!B2_q) begin b2_cnt <= 24'd0; b2_hi <= 1'b0; end
        else if (pxl_cen) begin
            if (b2_cnt >= B2_PX) b2_hi <= 1'b1; else b2_cnt <= b2_cnt + 24'd1;
        end
        // D1 555, triggered by E4.2 (B2's output inverted)
        if (!E4_pin2_B2OUT_n) D1_q <= 1'b1;
        else if (d1_hi)       D1_q <= 1'b0;
        if (!D1_q) begin d1_cnt <= 24'd0; d1_hi <= 1'b0; end
        else if (pxl_cen) begin
            if (d1_cnt >= D1_PX) d1_hi <= 1'b1; else d1_cnt <= d1_cnt + 24'd1;
        end
        // F1a: one step a pixel; F1d: the comparator with its hysteresis
        if (pxl_cen) begin
            v5 <= v5 + dv[79:32];
            if (!F1d_q && v5 < TH_LO)  F1d_q <= 1'b1;
            if (F1d_q && v5 > TH_HI)   F1d_q <= 1'b0;
        end
    end
endmodule
