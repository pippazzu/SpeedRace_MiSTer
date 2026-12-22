// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 7: GAME TIME GEN. / SCORE GEN. &
// MULTIPLEXER.
//
// Every gate of the sheet. Source: docs/trace/SHEET_07_TRACE.md (trace,
// 19 November 2026, and its review the same day) and its netlist
// docs/trace/SHEET_07.net; what the circuit does is in
// docs/SHEET_07_LOGIC.md. Nothing here is from MAME or any other emulator
// or core. Part behaviour (74192, 7490, 74151, 7448) follows the TI data
// sheets, as tests/tb_ttl_cells.v checks the cells.
//
// Wire names: docs/NET_NAMES.md. Each wire is named by its ends on the
// drawing, chips by board position: D11_pin3_2_6_7 is D11's output bus,
// QA first; E10_pin3_OT is E10 pin 3 with the label OT. BLANK_OT and
// BI_INV are gates whose package the drawing does not settle (printed D8
// and C9, sections other sheets use: trace U2, U3). A wire whose driver is
// on a sheet not transcribed yet is NET_<label>.
//
// Timing model. Each counter and flip-flop is a register; on every clk
// cycle it acts on its asynchronous inputs by level (74192 load, 7490 R0,
// 74107 clear) and on an edge of its clock wire since the cycle before.
// What a flip-flop samples on an edge is its input one clk cycle before.
// A 7490's internal QA -> clock B ripple is taken in the same cycle; one
// counter's QD clocking the next takes a cycle.
//
// GLITCH_LOAD (trace, game time). When the time passes 100 -> 099 both
// borrows go low while E10's Q (OT) is still low, for as long as E10 takes
// to toggle; F11's NOR (GMCKLD) can pass that as a pulse and reload the
// time (the generated reference, with its 1 ns cells, does). 0 (default):
// the settled state is taken, E10 already toggled, no reload at 100: TP105
// says GMCKLD pulses "when game ends". 1: the pulse reloads, as the
// reference. The real board's gate delays decide; not established.
//
// The bottom-row labels' (H)/(V) letters are blots (trace U5). Settled by
// function on 22 November 2026, checked against a photo of a real
// Wheels screen: the segment rows and halves are H counts (2, 4, 8,
// /8 (H)), the two columns V counts (4, 2 (V)), and the output window is
// L9b with J = 128(H), clock = 8(H), /CLR = /H RST (U9): one 16-pixel
// window, H counts 128-143, once a line. The digit is 16 pixels by 8 lines,
// upright on the rotated monitor; BI (D9.9 = 8(V)) keeps one of the two
// 8-line copies in each 16-line digit band. docs/SHEET_07_LOGIC.md.
// The row decode is 2(H), not 1(H) (trace U6, 19 December 2026):
// each horizontal stroke is two adjacent pixels. With 1(H) it was two
// lines with a gap.
//
// There is no reset: the board has none. INIT_* set the power-up state.
module wheels_score #(
    parameter       GLITCH_LOAD = 0,
    parameter [3:0] INIT_D11 = 4'd0,
    parameter [3:0] INIT_E11 = 4'd2,
    parameter [3:0] INIT_C11 = 4'd0,
    parameter [3:0] INIT_B11 = 4'd0,
    parameter [3:0] INIT_A11 = 4'd0,
    parameter [2:0] INIT     = 3'b000    // bit 0 first: E10a Q, C12b Q, L9b Q
) (
    input  clk,                          // system clock (wheels_cen.v)
    // sheet 1
    input  L7_pin8_4V,                   // 4(V): column decode (U5)
    input  L7_pin9_2V,                   // 2(V): column decode (U5)
    input  L7_pin11_8V,                  // 8(V): D9.9 only (U7)
    input  L8_pin12_16V,                 // 16(V)
    input  L8_pin9_32V,                  // 32(V)
    input  L8_pin11_128V,                // 128(V)
    input  K4_pin8_128V_n,               // /128(V)
    input  M8_pin9_2H,                   // 2(H): row decode (U5, U6)
    input  M8_pin8_4H,                   // 4(H): row decode (U5)
    input  M8_pin11_8H,                  // 8(H): rows, lower half, L9 clock (U5)
    input  K4_pin6_8H_n,                 // /8(H): upper half (U5, U8)
    input  M7_pin11_128H,                // 128(H): L9 J and L10.12 (U5)
    input  K7_pin5_HRST_n,               // /H RST: L9 clear (U9)
    // sheet 2
    input  H2_pin8_DGSTY,                // ?DG-STY
    // sheet 9
    input  H2_pin3_GTCNT,                // GTCNT, the game time count (TP100)
    input  K11_pin8_TILT,                // TILT
    input  D8_pin11_TLTSTR,              // TLT STR
    input  EC4_R_START_START_n,          // /START (U12)
    input  E10_pin5_IGNTN,               // IGNTN
    // sheets not transcribed yet
    input  F3_pin10_GTSCR,                    // GTSCR, gated score pulses (sheet 6: U22)
    // outputs
    output D11_pin13_UNITS_BO_n,         // TP102
    output E11_pin13_TENS_BO_n,          // TP103
    output E10_pin3_OT,                  // OT (TP104: U18)
    output E12_pin10_LOAD_n,             // TP101
    output F11_pin6_GMCKLD,              // GMCKLD, TP105
    output [3:0] D11_pin3_2_6_7,         // time units; QA = V, QB = W
    output [3:0] E11_pin3_2_6_7,         // time tens
    output E10_pin2_D10_pin1,            // time hundreds
    output [3:0] C11_pin12_9_8_11,       // score units; QD = Z
    output [3:0] B11_pin12_9_8_11,       // score tens
    output [3:0] A11_pin12_9_8_11,       // score hundreds, SA SB SC SD
    output F11_pin12_STROBE,             // TP98
    output F10_pin13_SEGA, F10_pin12_SEGB, F10_pin11_SEGC, F10_pin10_SEGD,
    output F10_pin9_SEGE, F10_pin15_SEGF, F10_pin14_SEGG,   // TP113-TP119
    output L10_pin3_ROW_n,
    output K10_pin4_RIGHTCOL,
    output K11_pin10_LEFTCOL,
    output J10_pin8_SEGWIND_n,
    output J10_pin11_SCRVID_n            // /SCRVID, score video
);
    // ---- registers --------------------------------------------------------
    reg [3:0] d11 = INIT_D11, e11 = INIT_E11;            // 74192: QD QC QB QA
    reg [3:0] c11 = INIT_C11, b11 = INIT_B11, a11 = INIT_A11;   // 7490
    reg E10_q = INIT[0], C12_q = INIT[1], L9_q = INIT[2];

    assign D11_pin3_2_6_7   = d11;
    assign E11_pin3_2_6_7   = e11;
    assign C11_pin12_9_8_11 = c11;
    assign B11_pin12_9_8_11 = b11;
    assign A11_pin12_9_8_11 = a11;

    // ---- game time: D11, E11 (74192, counting down), E10a, F11b, E12c -------
    // /BO = low while the count is 0 and DOWN is low; UP is at +5, so /CO
    // stays high (drawn on the +5 line: U1)
    assign D11_pin13_UNITS_BO_n = |d11 | H2_pin3_GTCNT;
    assign E11_pin13_TENS_BO_n  = |e11 | D11_pin13_UNITS_BO_n;
    /* verilator lint_off UNUSEDSIGNAL */
    wire   D11_pin12_NC = 1'b1, E11_pin12_NC = 1'b1;
    /* verilator lint_on UNUSEDSIGNAL */
    reg  was_tens_bo = 1'b1;
    wire tens_fall = was_tens_bo & ~E11_pin13_TENS_BO_n;
    // OT: E10a's Q; with GLITCH_LOAD = 0, in the cycle of the borrow's fall
    // it is taken as already toggled (the settled state)
    assign E10_pin3_OT       = (GLITCH_LOAD == 0 && tens_fall) ? ~E10_q : E10_q;
    assign E10_pin2_D10_pin1 = ~E10_pin3_OT;
    // F11 7427 3,4,5 -> 6 and E12 7402 8,9 -> 10
    assign F11_pin6_GMCKLD  = ~(D11_pin13_UNITS_BO_n | E11_pin13_TENS_BO_n | E10_pin3_OT);
    assign E12_pin10_LOAD_n = ~(K11_pin8_TILT | F11_pin6_GMCKLD);

    // ---- the multiplexer: C9f, F11a, D10 C10 B10 A10 (74151) ---------------
    wire C9_pin12_F11_pin13 = ~L8_pin9_32V;
    assign F11_pin12_STROBE = ~(E10_pin5_IGNTN | L8_pin11_128V | C9_pin12_F11_pin13);
    wire [2:0] sel = {L8_pin11_128V, L8_pin9_32V, L8_pin12_16V};
    // data D0-D7 per bit: blank, time units, tens, hundreds, blank, score
    // units, tens, hundreds (the blanks at +5: code 15)
    wire [7:0] m0 = {a11[0], b11[0], c11[0], 1'b1, E10_pin2_D10_pin1, e11[0], d11[0], 1'b1};
    wire [7:0] m1 = {a11[1], b11[1], c11[1], 1'b1, 1'b0, e11[1], d11[1], 1'b1};
    wire [7:0] m2 = {a11[2], b11[2], c11[2], 1'b1, 1'b0, e11[2], d11[2], 1'b1};
    wire [7:0] m3 = {a11[3], b11[3], c11[3], 1'b1, 1'b0, e11[3], d11[3], 1'b1};
    wire D10_pin5_F10_pin7 = ~F11_pin12_STROBE & m0[sel];
    wire C10_pin5_F10_pin1 = ~F11_pin12_STROBE & m1[sel];
    wire B10_pin5_F10_pin2 = ~F11_pin12_STROBE & m2[sel];
    wire A10_pin5_F10_pin6 = ~F11_pin12_STROBE & m3[sel];

    // ---- blanking: BLANK_OT, D8, D9c, BI_INV --------------------------------
    wire BLANK_OT_y_D8_pin5 = ~(E10_pin3_OT & K4_pin8_128V_n);
    wire C12_pin6_D8_pin2   = ~C12_q;                            // C12b /Q, TP108
    wire D8_pin3_D8_pin4    = ~(L8_pin11_128V & C12_pin6_D8_pin2);
    wire D8_pin6_D8_pin9    = ~(D8_pin3_D8_pin4 & BLANK_OT_y_D8_pin5);
    wire D8_pin8_F10_pin5   = ~(D8_pin6_D8_pin9 & L8_pin9_32V);    // RBI, TP97
    wire D9_pin8_BI_INV_a   = ~(L7_pin11_8V & H2_pin8_DGSTY);
    wire BI_INV_y_F10_pin4  = ~D9_pin8_BI_INV_a;                 // BI

    // ---- F10 7448 (TI SDLS111 table T2); LT at +5, pin 4 used as BI --------
    localparam [15:0] SA = 16'b0010_0011_1010_1101, SB = 16'b0001_0011_1001_1111,
                      SC = 16'b0000_1011_1111_1011, SD = 16'b0110_1101_0110_1101,
                      SE = 16'b0100_0101_0100_0101, SF = 16'b0111_0011_0111_0001,
                      SG = 16'b0111_1111_0111_1100;
    wire [3:0] code = {A10_pin5_F10_pin6, B10_pin5_F10_pin2, C10_pin5_F10_pin1, D10_pin5_F10_pin7};
    wire blank = ~BI_INV_y_F10_pin4 | (~D8_pin8_F10_pin5 & (code == 4'd0));
    assign F10_pin13_SEGA = ~blank & SA[code];
    assign F10_pin12_SEGB = ~blank & SB[code];
    assign F10_pin11_SEGC = ~blank & SC[code];
    assign F10_pin10_SEGD = ~blank & SD[code];
    assign F10_pin9_SEGE  = ~blank & SE[code];
    assign F10_pin15_SEGF = ~blank & SF[code];
    assign F10_pin14_SEGG = ~blank & SG[code];

    // ---- segment windows: L10, K10, K11, H11, H10, J10, J11 ----------------
    assign L10_pin3_ROW_n     = ~(M8_pin8_4H & M8_pin9_2H);
    wire   L10_pin6_K11_pin11 = ~(L7_pin8_4V & L7_pin9_2V);
    assign K11_pin10_LEFTCOL  = ~L10_pin6_K11_pin11;
    wire   K10_pin13_H11_pin3 = ~(M8_pin9_2H | M8_pin8_4H);           // row a
    wire   K10_pin10_J10_pin1 = ~(L10_pin3_ROW_n | M8_pin11_8H);       // row g
    wire   K10_pin1_J10_pin10 = ~(L10_pin3_ROW_n | K4_pin6_8H_n);      // row d
    assign K10_pin4_RIGHTCOL  = ~(L7_pin8_4V | L7_pin9_2V);
    wire H11_pin6_J11_pin5  = ~(K10_pin13_H11_pin3 & K4_pin6_8H_n & F10_pin13_SEGA);   // a, TP120
    wire H11_pin8_J11_pin6  = ~(F10_pin9_SEGE & K11_pin10_LEFTCOL & M8_pin11_8H);      // e, TP124
    wire H10_pin12_J11_pin2 = ~(K4_pin6_8H_n & F10_pin15_SEGF & K11_pin10_LEFTCOL);    // f, TP125
    wire H10_pin6_J11_pin1  = ~(K4_pin6_8H_n & K10_pin4_RIGHTCOL & F10_pin12_SEGB);    // b, TP121
    wire H10_pin8_J11_pin3  = ~(F10_pin11_SEGC & M8_pin11_8H & K10_pin4_RIGHTCOL);     // c, TP122
    assign J10_pin8_SEGWIND_n = ~(F10_pin10_SEGD & K10_pin1_J10_pin10);                // d, TP123
    wire J10_pin3_J11_pin4  = ~(K10_pin10_J10_pin1 & F10_pin14_SEGG);                  // g, TP126
    wire J11_pin8_J10_pin13 = ~(H10_pin6_J11_pin1 & H10_pin12_J11_pin2 & H10_pin8_J11_pin3 &
                                J10_pin3_J11_pin4 & H11_pin6_J11_pin5 & H11_pin8_J11_pin6 &
                                J10_pin8_SEGWIND_n);                                    // TP127
    // the output window: 128(H) and L9b /Q, H counts 128-143 (U9, U20)
    wire L9_pin6_L10_pin13  = ~L9_q;
    wire L10_pin11_K11_pin13 = ~(M7_pin11_128H & L9_pin6_L10_pin13);
    wire K11_pin12_J10_pin12 = ~L10_pin11_K11_pin13;
    assign J10_pin11_SCRVID_n = ~(K11_pin12_J10_pin12 & J11_pin8_J10_pin13);

    // ---- counters and flip-flops --------------------------------------------
    reg was_gtcnt = 1'b1, was_units_bo = 1'b1, was_gtscr = 1'b1,
        was_c11qd = 1'b0, was_b11qd = 1'b0, was_8h = 1'b0, h128_d = 1'b0,
        l9clr_d = 1'b0;

    // 74192 counting down (TI SDLS074; next state as the cell)
    function [3:0] down192(input [3:0] q);
        down192 = {~((q[0] | q[1] | q[2]) ^ q[3]),
                   q[2] ^ (~q[0] & ~q[1] & (q[2] | q[3])),
                   q[1] ^ (~q[0] & (q[1] | q[2] | q[3])),
                   ~q[0]};
    endfunction
    // 7490 with QA into clock B, on a fall of clock A (TI SDLS940A)
    function [3:0] up90(input [3:0] q);
        // QA toggles; when it falls, clock B: QB = QD ? 0 : not QB, QD = QD ?
        // 0 : QB and QC, and QC toggles when QB falls (QB high before)
        up90 = q[0] ? {~q[3] & q[1] & q[2],
                       q[1] ? ~q[2] : q[2],
                       ~q[3] & ~q[1],
                       1'b0}
                    : {q[3:1], 1'b1};
    endfunction

    always @(posedge clk) begin
        was_gtcnt    <= H2_pin3_GTCNT;
        was_units_bo <= D11_pin13_UNITS_BO_n;
        was_tens_bo  <= E11_pin13_TENS_BO_n;
        was_gtscr    <= F3_pin10_GTSCR;
        was_c11qd    <= c11[3];
        was_b11qd    <= b11[3];
        was_8h       <= M8_pin11_8H;
        h128_d       <= M7_pin11_128H;
        l9clr_d      <= K7_pin5_HRST_n;

        // D11, E11: /LOAD low loads (D11 0, E11 2); else count down on the
        // rise of DOWN (UP at +5)
        if (!E12_pin10_LOAD_n) begin
            d11 <= 4'd0;
            e11 <= 4'd2;
        end else begin
            if (H2_pin3_GTCNT & ~was_gtcnt)               d11 <= down192(d11);
            if (D11_pin13_UNITS_BO_n & ~was_units_bo)     e11 <= down192(e11);
        end
        // E10a 74107: J = K = +5, clock = E11's /BO falling, /CLR = /LOAD
        if (!E12_pin10_LOAD_n) E10_q <= 1'b0;
        else if (tens_fall)    E10_q <= ~E10_q;

        // C11, B11, A11 7490: R0 = TLT STR (both pins), R9 grounded
        if (D8_pin11_TLTSTR) begin
            c11 <= 4'd0; b11 <= 4'd0; a11 <= 4'd0;
        end else begin
            if (~F3_pin10_GTSCR & was_gtscr) c11 <= up90(c11);
            if (~c11[3] & was_c11qd)    b11 <= up90(b11);
            if (~b11[3] & was_b11qd)    a11 <= up90(a11);
        end
        // C12b 74107: J = +5, K = ground, clock = B11's QD falling, /CLR = /START
        if (!EC4_R_START_START_n)       C12_q <= 1'b0;
        else if (~b11[3] & was_b11qd)   C12_q <= 1'b1;
        // L9b 74107: J = 128(H), K = ground, clock = 8(H) falling, /CLR = /H RST.
        // J and the clear are taken as they were before the edge: sheet 1
        // changes 8(H) and 128(H) in one cycle, where on the board 128(H)
        // follows through the counter's ripple.
        if (!K7_pin5_HRST_n)                                  L9_q <= 1'b0;
        else if (~M8_pin11_8H & was_8h && h128_d && l9clr_d)  L9_q <= 1'b1;
    end
endmodule
