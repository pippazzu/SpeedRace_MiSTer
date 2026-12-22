// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 8: CONTROLLED CAR "C CAR" GENERATION.
//
// Every gate of the sheet. Source: docs/trace/SHEET_08_TRACE.md (trace and
// review, 19 November 2026) and its netlist docs/trace/SHEET_08.net; what
// the circuit does is in docs/SHEET_08_LOGIC.md. Nothing here is from MAME
// or any other emulator or core.
//
// Wire names: docs/NET_NAMES.md. Each wire is named by its ends on the
// drawing, chips by board position: L2_pin8_J2_pin9 runs from L2 pin 8 to
// J2 pin 9, L1_pin12_9_8_11 is L1's output bus, QA first. Names in
// brackets in the netlist ([ROWA_n], [CCAR_n], ...) are the tracer's, for
// unlabelled wires with several loads. A wire whose driver is on a sheet
// not transcribed yet is NET_<label>. The diode-matrix columns are named
// after their pull-up, their diodes and their M3 pin
// (RB5_E3_D_A_E3_D_C_E3_M3_pin5: pull-up unit E3 of block RB5, the diodes
// of rows A and C, M3 pin 5).
//
// The gate printed "K3 7410" is K3 section a; sheet 2's hay-bale gate,
// also printed K3, is placed at K9 (trace U1, provisional). The 7425
// printed "J4 or K6" is K6 (trace U5).
//
// Timing model. As on sheet 2: each flip-flop is a register that holds
// the settled Q of the chip, and on every clk cycle it looks at its
// asynchronous inputs (by level) and at the edge of its clock wire since
// the cycle before. What a flip-flop samples on an edge is its input as it
// was before the edge (the `_d` copies, one clk cycle old). L1 (7493) is
// one 4-bit register that counts the falls of 1(V): its QA drives its own
// clock B, so the ripple adds one. Its reset (pins 2 and 3 together) and
// H1's /CLR act by level.
//
// The diode matrix. A column wire is pulled up by 13K and pulled down
// through a 1N914 by each row wire (active low) that has a diode on it, so
// each column is the AND of its rows, and 1 with no diode. Diodes, as
// traced: row A (K3.12) E3 E4 E5 E11 E12 E13; row B (L3.3) E4 E8 E9 E10
// E12; row C (L3.6) E1-E8 E10-E13.
//
// M2 (555): the comparators and the flip-flop are a register; the timing
// parts are a count of pixels. The trigger (pin 2) is J1.3, a TTL pulse.
// The capacitor (0.33 MF on pin 6) charges from the STEER row (edge pin
// 23) through 270 + 270 ohm while the output is high, and is emptied
// through the discharge pin while it is low. The time from the trigger to
// pin 6 reaching 2/3 of the supply depends on the steering pot (sheet 11,
// not transcribed), so it is an input, M2_PX, in pixels. M2_PX is not a
// wire of the board; the game top works it out. The stand-in
// empties the capacitor at once when the output falls (270 ohm x 0.33 MF
// is 89 us, 1.4 lines; the next trigger is 200 lines later).
//
// There is no reset: the board has none. INIT sets the power-up state.
module wheels_ccar #(
    // bit 0 first: J2 pin 5 (Q, pins 5-11), J2 pin 3 (Q, pins 1-4, 12, 13),
    // H1 pin 3 (Q), M2 pin 3
    parameter [3:0] INIT = 4'b0000,
    parameter [3:0] INIT_L1 = 4'd0
)(
    input  clk,                          // system clock (wheels_cen.v)
    input  pxl_cen,                      // one clk cycle per pixel; time base of M2
    // sheet 1
    input  L7_pin12_1V,                  // 1(V)
    input  L7_pin9_2V,                   // 2(V)
    input  L7_pin8_4V,                   // 4(V)
    input  L7_pin11_8V,                  // 8(V)
    input  L8_pin12_16V,                 // 16(V)
    input  L8_pin9_32V,                  // 32(V)
    input  L8_pin11_128V,                // 128(V)
    input  K2_pin5_VRST_n,               // /V RST
    input  M8_pin9_2H,                   // 2(H) (letter: trace U2)
    input  M8_pin8_4H,                   // 4(H)
    input  M8_pin11_8H,                  // 8(H)
    input  M7_pin12_16H,                 // 16(H)
    // sheet 2
    input  B4_pin3_CAMTN,                // CAMTN: C car in motion
    // sheet 9
    input  JP7_ACTIVE,                   // ACTIVE (label reading: trace U7)
    // sheets not transcribed yet
    input  D4_pin8_C,                    // C, WHEEL MODULATION (sheet 4)
    input  NET_D,                        // D (trace U7)
    input  NET_K6_PIN9,                  // K6's four inputs: their labels are
    input  NET_K6_PIN13,                 // cut off at the right edge of the
    input  NET_K6_PIN10,                 // scan (trace U4)
    input  NET_K6_PIN12,
    // not a board wire: M2's time from trigger to 2/3, in pixels (see above)
    input  [16:0] M2_PX,
    // outputs
    output J2_pin5_J2Q,                  // J2 Q (pins 5-11)
    output J1_pin3_M2_pin2,              // M2 trigger, TP130
    output M2_pin3_M1_pin1,              // M2 output, TP131
    output M1_pin2_M2OUT_n,
    output J1_pin11_L1RST,               // L1 reset
    output [3:0] L1_pin12_9_8_11,        // L1 QA QB QC QD
    output K1_pin6_QBXQD,
    output K1_pin8_QCXQD,
    output K3_pin12_ROWA_n,              // row A, wheels, TP132
    output L3_pin3_ROWB_n,               // row B, TP133
    output L3_pin6_ROWC_n,               // row C, TP134
    output [15:0] M3_E,                  // the sixteen column wires, E0 first (see below)
    output M3_pin10_H4_pin5,             // M3 W
    output H4_pin6_CCAR_n,               // TP135
    output H2_pin6_CCAR,                 // C CAR, to sheet 2 (off the cut edge: trace U3)
    output M2_PIN6_HIGH                  // not a board wire: pin 6 above 2/3 (for the testbench)
);
    // ---- registers: the settled state of each flip-flop -------------------
    reg J2_pin5_J2Q_r      = INIT[0];
    reg J2_pin3_NC         = INIT[1];   // J2 Q (pins 1-4, 12, 13); only /Q is drawn on
    reg H1_pin3_NC         = INIT[2];   // H1 Q; only /Q is drawn on
    reg M2_pin3_M1_pin1_r  = INIT[3];
    reg [3:0] l1           = INIT_L1;

    assign J2_pin5_J2Q     = J2_pin5_J2Q_r;
    assign M2_pin3_M1_pin1 = M2_pin3_M1_pin1_r;
    assign L1_pin12_9_8_11 = l1;
    /* verilator lint_off UNUSEDSIGNAL */
    wire J2_pin6_NC        = ~J2_pin5_J2Q_r;     // J2 /Q (pins 5-11), not drawn on
    /* verilator lint_on UNUSEDSIGNAL */
    wire J2_pin2_J1_pin1   = ~J2_pin3_NC;        // J2 /Q (pins 1-4, 12, 13)
    wire H1_pin2_J1_pin12  = ~H1_pin3_NC;        // H1 /Q

    // ---- gates ---------------------------------------------------------------
    // L2 7420 1,2,4,5 -> 6 and 9,10,12,13 -> 8
    wire L2_pin6_M2_pin4 = ~(L8_pin9_32V & L8_pin12_16V & L8_pin11_128V & L7_pin9_2V);
    wire L2_pin8_J2_pin9 = ~(L7_pin8_4V & L7_pin11_8V & L8_pin12_16V & L8_pin9_32V);
    // J1 7400 1,2 -> 3 and 12,13 -> 11
    assign J1_pin3_M2_pin2 = ~(J2_pin2_J1_pin1 & J2_pin5_J2Q_r);
    // M1 7404 1 -> 2
    assign M1_pin2_M2OUT_n = ~M2_pin3_M1_pin1_r;
    assign J1_pin11_L1RST  = ~(H1_pin2_J1_pin12 & M1_pin2_M2OUT_n);
    // K1 7486 4,5 -> 6 and 9,10 -> 8
    assign K1_pin6_QBXQD = l1[3] ^ l1[1];
    assign K1_pin8_QCXQD = l1[2] ^ l1[3];
    // M1 7404 3 -> 4 and 9 -> 8
    wire M1_pin4_L3_pin1 = ~K1_pin6_QBXQD;
    wire M1_pin8_K3_pin1 = ~K1_pin8_QCXQD;
    // L3 7400 12,13 -> 11; 1,2 -> 3; 4,5 -> 6
    wire L3_pin11_K3_pin13 = ~(B4_pin3_CAMTN & D4_pin8_C);
    assign L3_pin3_ROWB_n  = ~(M1_pin4_L3_pin1 & K1_pin8_QCXQD);
    assign L3_pin6_ROWC_n  = ~(K1_pin6_QBXQD & K1_pin8_QCXQD);
    // K3 7410 1,2,13 -> 12
    assign K3_pin12_ROWA_n = ~(M1_pin8_K3_pin1 & K1_pin6_QBXQD & L3_pin11_K3_pin13);

    // ---- the diode matrix: each column is the AND of its rows --------------
    wire a = K3_pin12_ROWA_n, b = L3_pin3_ROWB_n, c = L3_pin6_ROWC_n;
    wire RB5_E0_M3_pin8                          = 1'b1;
    wire RB5_E1_D_C_E1_M3_pin7                   = c;
    wire RB5_E2_D_C_E2_M3_pin6                   = c;
    wire RB5_E3_D_A_E3_D_C_E3_M3_pin5            = a & c;
    wire RB5_E4_D_A_E4_D_B_E4_D_C_E4_M3_pin4     = a & b & c;
    wire RB4_E5_D_A_E5_D_C_E5_M3_pin3            = a & c;
    wire RB4_E6_D_C_E6_M3_pin2                   = c;
    wire RB4_E7_D_C_E7_M3_pin1                   = c;
    wire RB4_E8_D_B_E8_D_C_E8_M3_pin23           = b & c;
    wire RB4_E9_D_B_E9_M3_pin22                  = b;
    wire RB4_E10_D_B_E10_D_C_E10_M3_pin21        = b & c;
    wire RB4_E11_D_A_E11_D_C_E11_M3_pin20        = a & c;
    wire RB4_E12_D_A_E12_D_B_E12_D_C_E12_M3_pin19 = a & b & c;
    wire RB5_E13_D_A_E13_D_C_E13_M3_pin18        = a & c;
    wire RB5_E14_M3_pin17                        = 1'b1;
    wire RB5_E15_M3_pin16                        = 1'b1;
    assign M3_E = {
        RB5_E15_M3_pin16, RB5_E14_M3_pin17, RB5_E13_D_A_E13_D_C_E13_M3_pin18,
        RB4_E12_D_A_E12_D_B_E12_D_C_E12_M3_pin19, RB4_E11_D_A_E11_D_C_E11_M3_pin20,
        RB4_E10_D_B_E10_D_C_E10_M3_pin21, RB4_E9_D_B_E9_M3_pin22,
        RB4_E8_D_B_E8_D_C_E8_M3_pin23, RB4_E7_D_C_E7_M3_pin1, RB4_E6_D_C_E6_M3_pin2,
        RB4_E5_D_A_E5_D_C_E5_M3_pin3, RB5_E4_D_A_E4_D_B_E4_D_C_E4_M3_pin4,
        RB5_E3_D_A_E3_D_C_E3_M3_pin5, RB5_E2_D_C_E2_M3_pin6, RB5_E1_D_C_E1_M3_pin7,
        RB5_E0_M3_pin8};

    // M3 74150, strobe (pin 9) grounded: W = not E[D C B A]
    assign M3_pin10_H4_pin5 = ~M3_E[{M7_pin12_16H, M8_pin11_8H, M8_pin8_4H, M8_pin9_2H}];
    // K6 7425 13,12,10,9 -> 8, strobe at +5
    wire K6_pin8_H4_pin1 = ~(NET_K6_PIN13 | NET_K6_PIN12 | NET_K6_PIN10 | NET_K6_PIN9);
    // H4 7420 1,2,4,5 -> 6
    assign H4_pin6_CCAR_n = ~(K6_pin8_H4_pin1 & JP7_ACTIVE & NET_D & M3_pin10_H4_pin5);
    // H2 7400 4,5 -> 6 (0.001 MF to ground on the output, not modelled)
    assign H2_pin6_CCAR = ~(H4_pin6_CCAR_n & H4_pin6_CCAR_n);

    // ---- flip-flops, counter and timer -----------------------------------------
    // Clock wires as they were one clk cycle ago, and the inputs sampled on
    // an edge as they were before it. Not wires of the board.
    reg was_l2_8 = 1'b1, was_1v = 1'b0, was_qd = 1'b0;
    reg j2q_d = 1'b0;
    reg [16:0] m2_cnt = 17'd0;
    reg        m2_pin6_high = 1'b0;
    assign M2_PIN6_HIGH = m2_pin6_high;

    wire l2_8_fall = ~L2_pin8_J2_pin9 & was_l2_8;
    wire v1_fall   = ~L7_pin12_1V     & was_1v;
    wire qd_fall   = ~l1[3]           & was_qd;

    always @(posedge clk) begin
        was_l2_8 <= L2_pin8_J2_pin9;
        was_1v   <= L7_pin12_1V;
        was_qd   <= l1[3];
        j2q_d    <= J2_pin5_J2Q_r;

        // J2 74107 (pins 5, 6, 8-11): J = +5, K = ground, clock = L2.8
        // falling, /CLR = /V RST
        if (!K2_pin5_VRST_n)  J2_pin5_J2Q_r <= 1'b0;
        else if (l2_8_fall)   J2_pin5_J2Q_r <= 1'b1;
        // J2 74107 (pins 1-4, 12, 13): J = J2 pin 5, K = ground, clock =
        // 1(V) falling, /CLR = /V RST
        if (!K2_pin5_VRST_n)       J2_pin3_NC <= 1'b0;
        else if (v1_fall && j2q_d) J2_pin3_NC <= 1'b1;

        // L1 7493: counts the falls of 1(V); reset while J1.11 is high
        if (J1_pin11_L1RST)  l1 <= 4'd0;
        else if (v1_fall)    l1 <= l1 + 4'd1;

        // H1 74107 (pins 1-4, 12, 13): J = K = +5, clock = L1 QD falling,
        // /CLR = M1.2
        if (!M1_pin2_M2OUT_n) H1_pin3_NC <= 1'b0;
        else if (qd_fall)     H1_pin3_NC <= ~H1_pin3_NC;

        // M2 555: reset (pin 4) first, then trigger (pin 2), then threshold
        // (pin 6)
        if (!L2_pin6_M2_pin4)        M2_pin3_M1_pin1_r <= 1'b0;
        else if (!J1_pin3_M2_pin2)   M2_pin3_M1_pin1_r <= 1'b1;
        else if (m2_pin6_high)       M2_pin3_M1_pin1_r <= 1'b0;
        // the capacitor: charges while the output is high, empty while low
        if (!M2_pin3_M1_pin1_r) begin
            m2_cnt       <= 17'd0;
            m2_pin6_high <= 1'b0;
        end else if (pxl_cen) begin
            if (m2_cnt >= M2_PX) m2_pin6_high <= 1'b1;
            else m2_cnt <= m2_cnt + 17'd1;
        end
    end
endmodule
