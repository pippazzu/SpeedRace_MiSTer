// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 3: R CAR VERTICAL POSITION.
//
// Every gate of the sheet. Source: docs/trace/SHEET_03_TRACE.md (trace,
// 19 November 2026, and its review the same day) and its netlist
// docs/trace/SHEET_03.net; what the circuit does is in
// docs/SHEET_03_LOGIC.md. Nothing here is from MAME or any other emulator
// or core.
//
// Wire names: docs/NET_NAMES.md. Each wire is named by its ends on the
// drawing, chips by board position: B8_pin6_B5_pin4 runs from B8 pin 6 to
// B5 pin 4, A5_pin15_CRY1 is A5 pin 15 with the drawn label CRY 1, and
// B5_pin14_13_12_11 is B5's output bus, QA first. Names in brackets in the
// netlist ([C8Y1], [WIN1], [LOAD1_n], [D5_PIN12]) are the tracer's. A wire
// whose driver is on a sheet not transcribed yet is NET_<label>.
//
// Timing model. Sheet 1's /H SYNC clocks the six 74161s on its rising edge
// (once a line); B9b is clocked by Z. Each counter or flip-flop is a
// register that holds the settled Q of the chip. On every clk cycle each
// register looks at its asynchronous inputs (by level) and at the edge of
// its clock wire since the cycle before. What it samples on an edge is its
// input as it was before the edge (the `_d` copies, one clk cycle old).
//
// Loop cuts. The two cross-coupled NAND latches (A9 pins 8-13; A8 pins 4-6
// with A4 pins 3-6) are cut into a register pair that takes its settled
// state in one clk cycle: a low input forces its own gate high and the
// other gate to the inverse of that gate's input; with both inputs high
// the pair holds.
//
// Analog nodes (stand-ins, counted in pixels from the drawn parts; the
// testbench drives the reference's three analog wires from these):
// - A4.4 and A4.5 sit on 1K pull-ups and are AC-coupled through 0.1 MF to
//   A8.3 and B8.3. A fall of the gate output pulls the node low; it
//   recovers through the 1K (0.1 ms). The node is low from the fall for
//   AC_PX pixels, or until the gate output rises again, whichever is
//   first. AC_PX = 1K x 0.1 MF x ln(5 / 1.4) = 0.127 ms = 910 pixels, for
//   a full 5 V step and a 1.4 V threshold: an estimate, not established.
// - The C8.1 node is A4.6 through 220 ohm into 10 MF (2.2 ms): a first-
//   order RC charging toward 3.4 V (A4.6 high) or 0.2 V (low), stepped
//   once a pixel with a time constant of 15 750 pixels (RC_MUL =
//   2^24 / 15 750). C8's strobe reads it as high above 1.4 V. The TTL
//   input current of C8.1 and the output resistance of A4.6 are not
//   modelled.
//
// Parameter C8_1C2_D2 (trace U2): C8 pin 4 (1C2) is D3 in the netlist (a
// drawn line); 1 takes D2 instead (a lone dot on the D2 riser).
//
// There is no reset: the board has none. INIT_* set the power-up state.
module wheels_rcar_v #(
    parameter        C8_1C2_D2 = 0,
    parameter [11:0] AC_PX     = 12'd910,
    parameter [15:0] RC_MUL    = 16'd1065,
    parameter [7:0]  INIT_CAR1 = 8'd0,    // A5 (high nibble), B5
    parameter [7:0]  INIT_CAR2 = 8'd0,
    parameter [7:0]  INIT_CAR3 = 8'd0,
    // bit 0 first: B9a Q, B9b Q, A9 pin 11, A4 pin 6
    parameter [3:0]  INIT      = 4'b0000
) (
    input  clk,                          // system clock (wheels_cen.v)
    input  pxl_cen,                      // one clk cycle per pixel; time base of the analog nodes
    // sheet 1
    input  M5_pin8_HSYNC_n,              // /H SYNC (trace U4)
    input  F3_pin4_VBLNK_n,              // /V BLNK (trace U4)
    // sheet 2
    input  J4_pin6_CRSBR,                // CRSBR: bar below the upper boundary
    input  J4_pin8_CRSBL,                // CRSBL: bar above the lower boundary
    // sheet 4
    input  C4_pin12_D2,                  // D2 (C4 QA)
    input  B4_pin8_D3,                   // D3
    // sheets not transcribed yet
    input  C11_pin11_Z,                        // Z, TP34 (score units reach 8)
    input  NET_10,                       // label 10 (trace U8)
    input  NET_D,                        // D (trace U4, U8)
    input  D11_pin2_W,                        // W, TP39 (time counter, second bit)
    input  D11_pin3_V,                        // V, TP40 (time counter, first bit)
    input  H3_pin1_RCR3,                 // RCR 3 (sheet 5)
    input  H8_pin6_RCR812,               // RCR 812 (sheet 5)
    input  K8_pin6_RCR59,                // RCR 59 (sheet 5)
    // outputs
    output A5_pin15_CRY1,                // CRY 1: car 1's 16-line band
    output A6_pin15_CRY2,                // CRY 2
    output A7_pin15_CRY3,                // CRY 3
    output C8_pin7_C8Y1,                 // TP41
    output C8_pin9_C8Y2,                 // TP46
    output A9_pin11_A9Q,                 // TP53
    output B5_pin15_B5RCO,
    output C5_pin8_LOAD1_n,              // TP54
    output [3:0] B5_pin14_13_12_11,      // B5 QA QB QC QD (QA not drawn on)
    output B6_pin15_B6RCO,
    output C6_pin8_LOAD2_n,              // TP55
    output [3:0] B6_pin14_13_12_11,
    output B7_pin15_B7RCO,
    output C7_pin8_LOAD3_n,              // TP56
    output [3:0] B7_pin14_13_12_11,
    output D6_pin4_WIN1,                 // TP57 (inverted)
    output D6_pin12_WIN2,                // TP58 (inverted)
    output D6_pin2_WIN3,                 // TP59 (inverted)
    output D3_pin8_D3_PIN8,              // TP60; off the cut edge (trace U6)
    output D5_pin12_D5_PIN12,            // TP61; off the cut edge
    output D5_pin6_D5_PIN6,              // TP62; off the cut edge
    output D5_pin8_D5_PIN8,              // TP63; off the cut edge
    // the analog nodes as the stand-ins give them (not wires of the board)
    output R_PU_A4_4_C_A8_3_A4_pin4,
    output R_PU_A4_5_C_B8_3_A4_pin5,
    output R_A4_6_C_C8_1_C8_pin1
);
    // ---- registers --------------------------------------------------------
    reg [3:0] b5 = INIT_CAR1[3:0], a5 = INIT_CAR1[7:4];
    reg [3:0] b6 = INIT_CAR2[3:0], a6 = INIT_CAR2[7:4];
    reg [3:0] b7 = INIT_CAR3[3:0], a7 = INIT_CAR3[7:4];
    reg B9a_q             = INIT[0];      // B9a's stored bit
    reg B9b_q             = INIT[1];      // B9b's stored bit
    reg A9_pin11_A9Q_r    = INIT[2];      // A9 pin 11
    reg A4_pin6_A8_pin5   = INIT[3];      // A4 pin 6
    /* verilator lint_off UNUSEDSIGNAL */
    reg A9_pin8_A9_pin13  = ~INIT[2];     // A9 pin 8 (its partner, kept for the comparison)
    reg A8_pin6_A4_pin3   = ~INIT[3];     // A8 pin 6 (its partner, kept for the comparison)
    /* verilator lint_on UNUSEDSIGNAL */

    assign B5_pin14_13_12_11 = b5;
    assign B6_pin14_13_12_11 = b6;
    assign B7_pin14_13_12_11 = b7;
    assign A9_pin11_A9Q      = A9_pin11_A9Q_r;
    // Outputs with no wire on the drawing, kept so that every chip pin of
    // the netlist has its wire (the testbench compares them).
    /* verilator lint_off UNUSEDSIGNAL */
    wire   B5_pin14_NC = b5[0], B6_pin14_NC = b6[0], B7_pin14_NC = b7[0];
    wire [3:0] A5_Q = a5, A6_Q = a6, A7_Q = a7;     // A5-A7 Q, not drawn on
    /* verilator lint_on UNUSEDSIGNAL */

    // ---- gates ------------------------------------------------------------
    // 74161 carries: the low chips' ENT is /V BLNK, the high chips' is +5
    assign B5_pin15_B5RCO = &b5 & F3_pin4_VBLNK_n;
    assign B6_pin15_B6RCO = &b6 & F3_pin4_VBLNK_n;
    assign B7_pin15_B7RCO = &b7 & F3_pin4_VBLNK_n;
    assign A5_pin15_CRY1  = &a5;
    assign A6_pin15_CRY2  = &a6;
    assign A7_pin15_CRY3  = &a7;
    // C5c, C6c, C7c 7400 9,10 -> 8: the loads
    assign C5_pin8_LOAD1_n = ~(B5_pin15_B5RCO & A5_pin15_CRY1);
    assign C6_pin8_LOAD2_n = ~(B6_pin15_B6RCO & A6_pin15_CRY2);
    assign C7_pin8_LOAD3_n = ~(B7_pin15_B7RCO & A7_pin15_CRY3);
    // boundary gates: A8a, B8a (car 1), A8d, B8d (car 2), A9b, A9a (car 3)
    wire A8_pin3_B9_pin4   = ~(A5_pin15_CRY1 & J4_pin6_CRSBR);   // TP43
    wire B8_pin3_B9_pin1   = ~(J4_pin8_CRSBL & A5_pin15_CRY1);   // TP42
    wire A8_pin11_B9_pin10 = ~(A6_pin15_CRY2 & J4_pin6_CRSBR);   // TP47
    wire B8_pin11_B9_pin13 = ~(A6_pin15_CRY2 & J4_pin8_CRSBL);   // TP48
    wire A9_pin6_A9_pin9   = ~(A7_pin15_CRY3 & J4_pin6_CRSBR);   // TP51
    wire A9_pin3_A9_pin12  = ~(J4_pin8_CRSBL & A7_pin15_CRY3);   // TP52
    // B9 7474 outputs: /PR low forces Q high and /CLR low forces /Q high,
    // both at once when both are low (TI SDLS119); the stored bits keep
    // /CLR first.
    wire B9_pin5_B8_pin4   = ~A8_pin3_B9_pin4   | (B8_pin3_B9_pin1   & B9a_q);
    wire B9_pin9_B8_pin10  = ~A8_pin11_B9_pin10 | (B8_pin11_B9_pin13 & B9b_q);
    /* verilator lint_off UNUSEDSIGNAL */
    wire B9_pin6_B9_pin2   = ~B8_pin3_B9_pin1   | (A8_pin3_B9_pin4   & ~B9a_q);  // its own D
    wire B9_pin8_B9_pin12  = ~B8_pin11_B9_pin13 | (A8_pin11_B9_pin10 & ~B9b_q);  // its own D
    /* verilator lint_on UNUSEDSIGNAL */
    // C8 74153: selects B = W, A = V; strobe 1 = the RC node, strobe 2 grounded
    wire [3:0] c8_1 = {B4_pin8_D3, (C8_1C2_D2 != 0) ? C4_pin12_D2 : B4_pin8_D3,
                       B4_pin8_D3, C4_pin12_D2};               // 1C3 .. 1C0
    wire [3:0] c8_2 = {C4_pin12_D2, B4_pin8_D3, NET_D, B4_pin8_D3};   // 2C3 .. 2C0
    assign C8_pin7_C8Y1 = ~R_A4_6_C_C8_1_C8_pin1 & c8_1[{D11_pin2_W, D11_pin3_V}];
    assign C8_pin9_C8Y2 = c8_2[{D11_pin2_W, D11_pin3_V}];
    // B8b 4,5 -> 6 and B8c 9,10 -> 8: the direction into the loads
    wire B8_pin6_B5_pin4 = ~(B9_pin5_B8_pin4 & C8_pin7_C8Y1);   // TP45
    wire B8_pin8_B6_pin4 = ~(C8_pin9_C8Y2 & B9_pin9_B8_pin10);  // TP50
    // windows: D7a, A8c, D7b and D6
    wire D7_pin3_D6_pin3  = ~(H3_pin1_RCR3 & A5_pin15_CRY1);
    wire A8_pin8_D6_pin13 = ~(H8_pin6_RCR812 & A6_pin15_CRY2);
    wire D7_pin6_D6_pin1  = ~(K8_pin6_RCR59 & A7_pin15_CRY3);
    assign D6_pin4_WIN1  = ~D7_pin3_D6_pin3;
    assign D6_pin12_WIN2 = ~A8_pin8_D6_pin13;
    assign D6_pin2_WIN3  = ~D7_pin6_D6_pin1;
    // bars: C5-C7 a (QB), d (QC), b (QD), gated by the windows
    wire C5_pin3_D5_pin13 = ~(D6_pin4_WIN1  & b5[1]);
    wire C6_pin3_D5_pin2  = ~(D6_pin12_WIN2 & b6[1]);
    wire C7_pin3_D5_pin1  = ~(D6_pin2_WIN3  & b7[1]);
    wire C5_pin11_D5_pin4 = ~(b5[2] & D6_pin4_WIN1);
    wire C6_pin11_D5_pin5 = ~(b6[2] & D6_pin12_WIN2);
    wire C7_pin11_D5_pin3 = ~(b7[2] & D6_pin2_WIN3);
    wire C5_pin6_D5_pin9  = ~(D6_pin4_WIN1  & b5[3]);
    wire C6_pin6_D5_pin10 = ~(D6_pin12_WIN2 & b6[3]);
    wire C7_pin6_D5_pin11 = ~(D6_pin2_WIN3  & b7[3]);
    // D5 7410 a, b, c and D3c 7427
    assign D5_pin12_D5_PIN12 = ~(C7_pin3_D5_pin1 & C6_pin3_D5_pin2 & C5_pin3_D5_pin13);
    assign D5_pin6_D5_PIN6   = ~(C7_pin11_D5_pin3 & C5_pin11_D5_pin4 & C6_pin11_D5_pin5);
    assign D5_pin8_D5_PIN8   = ~(C5_pin6_D5_pin9 & C6_pin6_D5_pin10 & C7_pin6_D5_pin11);
    assign D3_pin8_D3_PIN8   = ~(D6_pin2_WIN3 | D6_pin12_WIN2 | D6_pin4_WIN1);

    // ---- analog stand-ins -------------------------------------------------
    reg [11:0] ac4 = AC_PX, ac5 = AC_PX;  // pixels since the fall of A8.3 / B8.3
    assign R_PU_A4_4_C_A8_3_A4_pin4 = A8_pin3_B9_pin4 | (ac4 == AC_PX);
    assign R_PU_A4_5_C_B8_3_A4_pin5 = B8_pin3_B9_pin1 | (ac5 == AC_PX);
    // C8.1: volts x 2^24
    localparam [27:0] V_HI = 28'd57042534, V_LO = 28'd3355443, V_TH = 28'd23488102;
    reg  [27:0] rc_v = 28'd0;
    wire [27:0] rc_target = A4_pin6_A8_pin5 ? V_HI : V_LO;
    /* verilator lint_off UNUSEDSIGNAL */   // bits 23-0: below one step
    wire [43:0] rc_up = {16'd0, rc_target - rc_v} * {28'd0, RC_MUL};
    wire [43:0] rc_dn = {16'd0, rc_v - rc_target} * {28'd0, RC_MUL};
    /* verilator lint_on UNUSEDSIGNAL */
    assign R_A4_6_C_C8_1_C8_pin1 = rc_v > V_TH;

    // ---- flip-flops, counters, latches ------------------------------------
    reg was_hsync_n = 1'b1, was_z = 1'b0;
    reg vblnk_n_d = 1'b0, b5a_d = 1'b0, b5b_d = 1'b0, b6a_d = 1'b0,
        b6b_d = 1'b0, b7b_d = 1'b0;
    wire hsync_rise = M5_pin8_HSYNC_n & ~was_hsync_n;
    wire z_rise     = C11_pin11_Z & ~was_z;
    // the carries and loads as they were before the edge
    wire b5rco_d = &b5 & vblnk_n_d, b6rco_d = &b6 & vblnk_n_d, b7rco_d = &b7 & vblnk_n_d;

    always @(posedge clk) begin
        was_hsync_n <= M5_pin8_HSYNC_n;
        was_z       <= C11_pin11_Z;
        vblnk_n_d   <= F3_pin4_VBLNK_n;
        b5a_d       <= C8_pin7_C8Y1;
        b5b_d       <= B8_pin6_B5_pin4;
        b6a_d       <= C8_pin9_C8Y2;
        b6b_d       <= B8_pin8_B6_pin4;
        b7b_d       <= A9_pin11_A9Q_r;

        // B5/A5, B6/A6, B7/A7 74161: /CLR at +5 (B5.1: trace U3). The low
        // chip loads D C B A = 1 0 b a and counts while /V BLNK is high;
        // the high chip loads 0 and counts when the low one carries.
        if (hsync_rise) begin
            if (b5rco_d & (&a5)) begin b5 <= {2'b10, b5b_d, b5a_d}; a5 <= 4'd0; end
            else if (vblnk_n_d) begin
                b5 <= b5 + 4'd1;
                if (b5rco_d) a5 <= a5 + 4'd1;
            end
            if (b6rco_d & (&a6)) begin b6 <= {2'b10, b6b_d, b6a_d}; a6 <= 4'd0; end
            else if (vblnk_n_d) begin
                b6 <= b6 + 4'd1;
                if (b6rco_d) a6 <= a6 + 4'd1;
            end
            if (b7rco_d & (&a7)) begin b7 <= {2'b10, b7b_d, 1'b1}; a7 <= 4'd0; end
            else if (vblnk_n_d) begin
                b7 <= b7 + 4'd1;
                if (b7rco_d) a7 <= a7 + 4'd1;
            end
        end

        // B9a 7474 (pins 1-6): clock grounded, so only /PR (upper boundary)
        // and /CLR (lower boundary); /CLR wins, as in the cell.
        if (!B8_pin3_B9_pin1)      B9a_q <= 1'b0;
        else if (!A8_pin3_B9_pin4) B9a_q <= 1'b1;
        // B9b 7474 (pins 8-13): the same, and D = /Q clocked by Z rising
        if (!B8_pin11_B9_pin13)      B9b_q <= 1'b0;
        else if (!A8_pin11_B9_pin10) B9b_q <= 1'b1;
        else if (z_rise)             B9b_q <= ~B9b_q;

        // A9 latch: 9,10 -> 8 (input A9.6, upper) and 12,13 -> 11 (input
        // A9.3, lower)
        if (!A9_pin6_A9_pin9) begin
            A9_pin8_A9_pin13 <= 1'b1;
            A9_pin11_A9Q_r   <= ~A9_pin3_A9_pin12;
        end else if (!A9_pin3_A9_pin12) begin
            A9_pin11_A9Q_r   <= 1'b1;
            A9_pin8_A9_pin13 <= 1'b0;
        end
        // A4b / A8b latch: 3,4,5 -> 6 (inputs A4.4, A4.5) and 4,5 -> 6
        // (input 10)
        if (!R_PU_A4_4_C_A8_3_A4_pin4 || !R_PU_A4_5_C_B8_3_A4_pin5) begin
            A4_pin6_A8_pin5 <= 1'b1;
            A8_pin6_A4_pin3 <= ~NET_10;
        end else if (!NET_10) begin
            A8_pin6_A4_pin3 <= 1'b1;
            A4_pin6_A8_pin5 <= 1'b0;
        end

        // the AC-coupled nodes: reset while the gate output is high, count
        // pixels from its fall
        if (A8_pin3_B9_pin4)               ac4 <= 12'd0;
        else if (pxl_cen && ac4 != AC_PX)  ac4 <= ac4 + 12'd1;
        if (B8_pin3_B9_pin1)               ac5 <= 12'd0;
        else if (pxl_cen && ac5 != AC_PX)  ac5 <= ac5 + 12'd1;
        // the RC node, one step a pixel
        if (pxl_cen) begin
            if (rc_target >= rc_v) rc_v <= rc_v + {8'd0, rc_up[43:24]};
            else                   rc_v <= rc_v - {8'd0, rc_dn[43:24]};
        end
    end
endmodule
