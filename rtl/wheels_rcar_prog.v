// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 5: R CAR PROGRAM.
//
// Every gate of the sheet. Source: docs/trace/SHEET_05_TRACE.md (trace,
// 19 November 2026, and its review the same day) and its netlist
// docs/trace/SHEET_05.net; what the circuit does is in
// docs/SHEET_05_LOGIC.md. Nothing here is from MAME or any other emulator
// or core.
//
// Wire names: docs/NET_NAMES.md. Each wire is named by its ends on the
// drawing, chips by board position: F9_pin8_F8_pin13 runs from F9 pin 8 to
// F8 pin 13, K8_pin6_RCR59 is K8 pin 6 with the drawn label RCR 59, and
// M12_pin12_9_8_11 is M12's output bus, QA first. Names in brackets in the
// netlist ([STB5], [LATCH5], [PROW1_n]) are the tracer's. A wire whose
// driver is on a sheet not transcribed yet is NET_<label>. The five diode
// matrix rows are named after their pull-up, diodes and load, as the
// generated reference names them.
//
// Timing model. M12 (7493) counts on the fall of M11's output; the five
// latches are cross-coupled NAND pairs, each cut into a register pair that
// takes its settled state in one clk cycle: a low input forces its own gate
// high and the other gate to the inverse of that gate's input; with both
// inputs high the pair holds.
//
// M11 (555, monostable): the comparators and the flip-flop are a register,
// the timing capacitor a count of pixels. The output rises when K5.6 is low
// and falls M11_PX pixels later. M11_PX = 100K x 1 MF x ln((5 - 0.8) /
// (5 - 3.33)) = 92 ms = 661 700 pixels: the capacitor starts from about
// 0.8 V, where the 1N914 into the discharge pin (pin 7) holds it between
// pulses (0.11 s from 0 V at power-up is not modelled). An estimate from
// the drawn parts; TP76 says "approximately 0.1 sec".
//
// The diode matrix is computed: each row is the AND of the L11 outputs that
// have a diode on it (the rows are compared by the test).
//
// There is no reset: the board has none. INIT_* set the power-up state.
module wheels_rcar_prog #(
    parameter [19:0] M11_PX   = 20'd661700,
    parameter [3:0]  INIT_M12 = 4'd0,
    parameter        INIT_M11 = 1'b0,
    // latch outputs, bit 0 first: LATCH5, LATCH9, LATCH12, LATCH8, LATCH3_n
    parameter [4:0]  INIT     = 5'b10000
) (
    input  clk,                          // system clock (wheels_cen.v)
    input  pxl_cen,                      // one clk cycle per pixel; time base of M11
    // sheet 1
    input  K7_pin6_HRST,                 // H RST (trace U2)
    input  M5_pin8_HSYNC_n,              // /H SYNC (trace U2)
    // sheet 4
    input  F5_pin15_CRY4,                // CRY 4 (trace U1)
    input  H5_pin15_CRY5,                // CRY 5
    input  E5_pin3_CRY6,                 // CRY 6
    input  H6_pin6_R5,                   // R5 (trace U3)
    input  H6_pin10_R9,                  // R9
    input  H6_pin14_R12,                 // R12
    input  H6_pin9_R8,                   // R8
    input  H6_pin4_R3,                   // R3
    // sheet 11
    input  C12_pin2_ADCR1,               // ADCR 1, named wire L@200 (/ADCAR1 on sheet 11; trace U5)
    input  E12_pin4_ADCR2,               // ADCR 2, named wire L@300 (/ADCAR2 on sheet 11; trace U5)
    // outputs
    output [3:0] M12_pin12_9_8_11,       // M12 QA QB QC QD; QA = ODD
    output M11_pin3_M12_pin14,           // TP76
    output K5_pin6_M11_pin2,             // TP75
    output J7_pin10_HSYNC,
    output K8_pin6_RCR59,                // RCR 59, TP86 (trace U4)
    output H8_pin6_RCR812,               // RCR 812, TP89
    output H3_pin1_RCR3,                 // RCR 3, TP91
    output J9_pin6_20,                   // "20" (trace U6)
    output [15:0] L11_Y,                 // L11 outputs Y0-Y15 (low at the count)
    // the diode matrix rows (computed; wire names of the reference)
    output RB_P1_D_P1_Y2_D_P1_Y9_D_P1_Y11_J9_pin3,
    output RB_P2_D_P2_Y0_D_P2_Y2_D_P2_Y8_D_P2_Y15_H12_pin13,
    output RB_P3_D_P3_Y1_D_P3_Y3_D_P3_Y5_D_P3_Y6_D_P3_Y11_D_P3_Y13_K11_pin3,
    output RB_P4_D_P4_Y1_D_P4_Y2_D_P4_Y4_D_P4_Y5_D_P4_Y7_D_P4_Y9_D_P4_Y10_D_P4_Y12_D_P4_Y14_H12_pin2,
    output RB_P5_D_P5_Y6_D_P5_Y11_D_P5_Y13_K11_pin1,
    // M11's pin 6 as the stand-in gives it (not a wire of the board)
    output M11_PIN6_HIGH
);
    // ---- registers --------------------------------------------------------
    reg [3:0] m12 = INIT_M12;             // M12 7493: QD QC QB QA
    reg M11_pin3_r = INIT_M11;
    reg F8_pin8_LATCH5       = INIT[0];
    reg J8_pin6_LATCH9       = INIT[1];
    reg K8_pin8_LATCH12      = INIT[2];
    reg H8_pin8_LATCH8       = INIT[3];
    reg J8_pin11_LATCH3_n    = INIT[4];
    // each latch's partner gate, kept for the comparison
    /* verilator lint_off UNUSEDSIGNAL */
    reg F8_pin11_F8_pin10    = ~INIT[0];
    reg F8_pin6_J8_pin5      = ~INIT[1];
    reg K8_pin11_K8_pin10    = ~INIT[2];
    reg H8_pin11_H8_pin10    = ~INIT[3];
    reg J8_pin8_J8_pin12     = ~INIT[4];
    /* verilator lint_on UNUSEDSIGNAL */

    assign M12_pin12_9_8_11   = m12;
    assign M11_pin3_M12_pin14 = M11_pin3_r;
    // M11's discharge (pin 7) is on while the output is low; no load but
    // the diode, kept for the comparison
    /* verilator lint_off UNUSEDSIGNAL */
    wire   M11_pin7_D_M11_7   = M11_pin3_r;
    /* verilator lint_on UNUSEDSIGNAL */

    // ---- the line decode and the program counter --------------------------
    // K5 7420 1,2,4,5 -> 6
    assign K5_pin6_M11_pin2 = ~(E5_pin3_CRY6 & H5_pin15_CRY5 & K7_pin6_HRST & F5_pin15_CRY4);
    // L11 74154: D C B A = M12 QD QC QB QA, enables grounded
    assign L11_Y = ~(16'h0001 << m12);
    // ---- the diode matrix (each row the AND of its columns) ---------------
    wire [15:0] y = L11_Y;
    wire prow1 = y[2] & y[9] & y[11];
    wire prow2 = y[0] & y[2] & y[8] & y[15];
    wire prow3 = y[1] & y[3] & y[5] & y[6] & y[11] & y[13];
    wire prow4 = y[1] & y[2] & y[4] & y[5] & y[7] & y[9] & y[10] & y[12] & y[14];
    wire prow5 = y[6] & y[11] & y[13];
    assign RB_P1_D_P1_Y2_D_P1_Y9_D_P1_Y11_J9_pin3 = prow1;
    assign RB_P2_D_P2_Y0_D_P2_Y2_D_P2_Y8_D_P2_Y15_H12_pin13 = prow2;
    assign RB_P3_D_P3_Y1_D_P3_Y3_D_P3_Y5_D_P3_Y6_D_P3_Y11_D_P3_Y13_K11_pin3 = prow3;
    assign RB_P4_D_P4_Y1_D_P4_Y2_D_P4_Y4_D_P4_Y5_D_P4_Y7_D_P4_Y9_D_P4_Y10_D_P4_Y12_D_P4_Y14_H12_pin2 = prow4;
    assign RB_P5_D_P5_Y6_D_P5_Y11_D_P5_Y13_K11_pin1 = prow5;

    // ---- the five program lines --------------------------------------------
    // K11 7404 1 -> 2 and 3 -> 4; H12 7400 1,2 -> 3 and 12,13 -> 11
    wire K11_pin2_F9_pin3   = ~prow5;                        // TP78
    wire K11_pin4_K9_pin3   = ~prow3;                        // TP80
    wire H12_pin3_H9_pin2   = ~(C12_pin2_ADCR1 & prow4);          // TP79 on the row
    wire H12_pin11_H9_pin3  = ~(E12_pin4_ADCR2 & prow2);          // TP81 on the row

    // ---- the strobes and HSYNC: J7 7404 ------------------------------------
    assign J7_pin10_HSYNC = ~M5_pin8_HSYNC_n;                // 11 -> 10
    wire   J7_pin2_STB5   = ~H6_pin6_R5;                     // 1 -> 2
    wire   J7_pin6_STB9   = ~H6_pin10_R9;                    // 5 -> 6
    wire   J7_pin8_STB12  = ~H6_pin14_R12;                   // 9 -> 8
    wire   J7_pin4_STB8   = ~H6_pin9_R8;                     // 3 -> 4
    wire   J7_pin12_STB3  = ~H6_pin4_R3;                     // 13 -> 12
    wire   hs = J7_pin10_HSYNC;

    // ---- group 1 (R5): F9b, F9c, F8c/F8d latch, F8a ------------------------
    wire F9_pin6_SET5_n   = ~(K11_pin2_F9_pin3 & hs & J7_pin2_STB5);
    wire F9_pin8_F8_pin13 = ~(F9_pin6_SET5_n & J7_pin2_STB5 & hs);
    wire F8_pin3_K8_pin5  = ~(J7_pin2_STB5 & F8_pin8_LATCH5);
    // ---- group 2 (R9): H9a, F9a, J8b/F8b latch, J8a (0.1 MF on H9.12 and
    // F9.12 not modelled: trace U9) -----------------------------------------
    wire H9_pin12_SET9_n  = ~(hs & H12_pin3_H9_pin2 & J7_pin6_STB9);
    wire F9_pin12_F8_pin4 = ~(hs & H9_pin12_SET9_n & J7_pin6_STB9);
    wire J8_pin3_K8_pin4  = ~(J7_pin6_STB9 & J8_pin6_LATCH9);
    // K8b 7400 4,5 -> 6
    assign K8_pin6_RCR59  = ~(J8_pin3_K8_pin4 & F8_pin3_K8_pin5);
    // ---- group 3 (R12): K9b, K9c, K8c/K8d latch, K8a -----------------------
    wire K9_pin6_SET12_n  = ~(K11_pin4_K9_pin3 & hs & J7_pin8_STB12);
    wire K9_pin8_K8_pin13 = ~(K9_pin6_SET12_n & J7_pin8_STB12 & hs);
    wire K8_pin3_H8_pin5  = ~(J7_pin8_STB12 & K8_pin8_LATCH12);
    // ---- group 4 (R8): H9b, H9c, H8c/H8d latch, H8a ------------------------
    wire H9_pin6_SET8_n   = ~(H12_pin11_H9_pin3 & hs & J7_pin4_STB8);
    wire H9_pin8_H8_pin13 = ~(H9_pin6_SET8_n & J7_pin4_STB8 & hs);
    wire H8_pin3_H8_pin4  = ~(J7_pin4_STB8 & H8_pin8_LATCH8);
    // H8b 7400 4,5 -> 6
    assign H8_pin6_RCR812 = ~(H8_pin3_H8_pin4 & K8_pin3_H8_pin5);
    // ---- group 5 (R3): J9b, J9c, J8c/J8d latch, H3a NOR ---------------------
    assign J9_pin6_20     = ~(prow1 & hs & J7_pin12_STB3);
    wire J9_pin8_J8_pin13 = ~(J9_pin6_20 & J7_pin12_STB3 & hs);
    // H3 7402 2,3 -> 1
    assign H3_pin1_RCR3   = ~(H6_pin4_R3 | J8_pin11_LATCH3_n);

    // ---- M11's capacitor (pixels) -------------------------------------------
    reg [19:0] m11_cnt = 20'd0;
    reg        m11_pin6_high = 1'b0;
    assign M11_PIN6_HIGH = m11_pin6_high;

    reg was_m11 = 1'b0;
    wire m11_fall = ~M11_pin3_r & was_m11;

    always @(posedge clk) begin
        was_m11 <= M11_pin3_r;

        // M11 555: reset (pin 4) at +5; trigger (pin 2) first, then threshold
        if (!K5_pin6_M11_pin2)    M11_pin3_r <= 1'b1;
        else if (m11_pin6_high)   M11_pin3_r <= 1'b0;
        // the capacitor: charges while the output is high, empty while low
        if (!M11_pin3_r) begin
            m11_cnt       <= 20'd0;
            m11_pin6_high <= 1'b0;
        end else if (pxl_cen) begin
            if (m11_cnt >= M11_PX) m11_pin6_high <= 1'b1;
            else m11_cnt <= m11_cnt + 20'd1;
        end

        // M12 7493: clock A = M11.3 falling, QA into clock B, resets grounded
        if (m11_fall) m12 <= m12 + 4'd1;

        // group 1 latch: F8c 9,10 -> 8 (input SET5_n), F8d 12,13 -> 11
        // (input F9.8)
        if (!F9_pin6_SET5_n) begin
            F8_pin8_LATCH5    <= 1'b1;
            F8_pin11_F8_pin10 <= ~F9_pin8_F8_pin13;
        end else if (!F9_pin8_F8_pin13) begin
            F8_pin11_F8_pin10 <= 1'b1;
            F8_pin8_LATCH5    <= 1'b0;
        end
        // group 2 latch: J8b 4,5 -> 6 (input SET9_n), F8b 4,5 -> 6 (input F9.12)
        if (!H9_pin12_SET9_n) begin
            J8_pin6_LATCH9  <= 1'b1;
            F8_pin6_J8_pin5 <= ~F9_pin12_F8_pin4;
        end else if (!F9_pin12_F8_pin4) begin
            F8_pin6_J8_pin5 <= 1'b1;
            J8_pin6_LATCH9  <= 1'b0;
        end
        // group 3 latch: K8c 9,10 -> 8 (input SET12_n), K8d 12,13 -> 11
        if (!K9_pin6_SET12_n) begin
            K8_pin8_LATCH12   <= 1'b1;
            K8_pin11_K8_pin10 <= ~K9_pin8_K8_pin13;
        end else if (!K9_pin8_K8_pin13) begin
            K8_pin11_K8_pin10 <= 1'b1;
            K8_pin8_LATCH12   <= 1'b0;
        end
        // group 4 latch: H8c 9,10 -> 8 (input SET8_n), H8d 12,13 -> 11
        if (!H9_pin6_SET8_n) begin
            H8_pin8_LATCH8    <= 1'b1;
            H8_pin11_H8_pin10 <= ~H9_pin8_H8_pin13;
        end else if (!H9_pin8_H8_pin13) begin
            H8_pin11_H8_pin10 <= 1'b1;
            H8_pin8_LATCH8    <= 1'b0;
        end
        // group 5 latch: J8c 9,10 -> 8 (input "20" = SET3_n), J8d 12,13 -> 11
        // (input J9.8); J8.11 is the inverted latch
        if (!J9_pin6_20) begin
            J8_pin8_J8_pin12  <= 1'b1;
            J8_pin11_LATCH3_n <= ~J9_pin8_J8_pin13;
        end else if (!J9_pin8_J8_pin13) begin
            J8_pin11_LATCH3_n <= 1'b1;
            J8_pin8_J8_pin12  <= 1'b0;
        end
    end
endmodule
