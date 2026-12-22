// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 4: R CAR HORIZONTAL POSITION.
//
// Every gate of the sheet. Source: docs/trace/SHEET_04_TRACE.md (trace,
// 19 November 2026, and its review the same day) and its netlist
// docs/trace/SHEET_04.net; what the circuit does is in
// docs/SHEET_04_LOGIC.md. Nothing here is from MAME or any other emulator
// or core.
//
// Wire names: docs/NET_NAMES.md. Each wire is named by its ends on the
// drawing, chips by board position: L3_pin8_E5_pin10 runs from L3 pin 8 to
// E5 pin 10, B4_pin8_D3 is B4 pin 8 with the drawn label D3, and
// F5_pin14_13_12_11 is F5's output bus, QA first. Names in brackets in the
// netlist ([CRY2X4], [ROW1_n], [LOAD_n], [CRY4IN]) are the tracer's. A wire
// whose driver is on a sheet not transcribed yet is NET_<label>.
//
// Timing model (as sheet 2's course counter, which has the same shape).
// Sheet 1's CLK (the pixel clock, C3_pin5_CLK) clocks F5 and H5 on its
// rising edge; E5a is clocked by H5's carry, E5b by /V RST, C4 by V RST.
// Each flip-flop or counter is a register that holds the settled Q of the
// chip. On every clk cycle each register looks at its asynchronous inputs
// (by level) and at the edge of its clock wire since the cycle before.
// What it samples on an edge is its input as it was before the edge (the
// `_d` copies, one clk cycle old). C4 (7493 with QA into clock B) is one
// 4-bit register that adds one on each fall of V RST.
//
// No loop needs cutting: F5, H5, E5a and H11a form a loop only through
// clock edges.
//
// The diode matrix is computed: each of F6's sixteen inputs is the AND of
// the rows that have a diode on its column (F6_E, compared by the test).
//
// There is no reset: the board has none. INIT_* set the power-up state.
module wheels_rcar_h #(
    parameter [3:0] INIT_C4  = 4'd0,
    parameter [3:0] INIT_F5  = 4'd0,
    parameter [3:0] INIT_H5  = 4'd0,
    parameter       INIT_E5A = 1'b0,
    parameter       INIT_E5B = 1'b0
) (
    input  clk,                          // system clock (wheels_cen.v)
    // sheet 1
    input  C3_pin5_CLK,                  // CLK, the pixel clock (trace U4)
    input  K2_pin6_VRST,                 // V RST (trace U4, no bar seen)
    input  K2_pin5_VRST_n,               // /V RST
    input  M8_pin12_1H,                  // 1(H) (trace U4)
    input  L7_pin12_1V,                  // 1(V)
    input  L7_pin9_2V,                   // 2(V)
    // sheet 3
    input  A5_pin15_CRY1,                // CRY 1
    input  A6_pin15_CRY2,                // CRY 2
    input  A7_pin15_CRY3,                // CRY 3
    // sheets not transcribed yet
    input  NET_TR,                       // TR, F5's A input (trace U4: TR or TH)
    input  NET_CRY4IN,                   // input printed CRY 4 or CRY 9 (trace U5)
    // outputs
    output [3:0] C4_pin12_9_8_11,        // C4 QA QB QC QD; QA = D2, QC = D4
    output B4_pin8_D3,                   // D3, TP64
    output E4_pin6_D1,                   // D1
    output D4_pin8_C,                    // C, WHEEL MODULATION, TP65
    output D4_pin11_CRY2X4,              // TP66
    output D4_pin3_CRY3X4,               // TP67
    output D6_pin8_CRY2X4_n,
    output D6_pin6_CRY3X4_n,
    output F5_pin15_CRY4,                // CRY 4 out
    output H5_pin15_CRY5,                // CRY 5 (trace U6)
    output E5_pin3_CRY6,                 // CRY 6 (trace U6)
    output H11_pin12_LOAD_n,             // TP69
    output [3:0] F5_pin14_13_12_11,      // F5 QA QB QC QD (QA not drawn on)
    output [3:0] H5_pin14_13_12_11,      // H5 QA QB QC QD
    output H6_pin4_R3,                   // R3 (trace U2, U3)
    output H6_pin6_R5,                   // R5
    output H6_pin9_R8,                   // R8
    output H6_pin10_R9,                  // R9
    output H6_pin14_R12,                 // R12
    output E6_pin6_ROW1_n,               // TP70
    output E6_pin8_ROW2_n,               // TP71
    output D7_pin11_ROW3_n,              // TP72
    output D7_pin8_ROW4_n,               // TP73
    output [15:0] F6_E,                  // F6's data inputs (the diode matrix), E0 first
    output F6_pin10_RCAR                 // RCAR, R CAR VIDEO, TP74
);
    // ---- registers --------------------------------------------------------
    reg [3:0] c4 = INIT_C4;               // C4 7493: QD QC QB QA
    reg [3:0] f5 = INIT_F5;               // F5 74161: QD QC QB QA
    reg [3:0] h5 = INIT_H5;               // H5 74161
    reg E5_pin3_CRY6_r     = INIT_E5A;    // E5a Q (pins 1-4, 12, 13)
    reg E5_pin5_F5_pin4    = INIT_E5B;    // E5b Q (pins 5, 6, 8-11), TP68

    assign C4_pin12_9_8_11   = c4;
    assign F5_pin14_13_12_11 = f5;
    assign H5_pin14_13_12_11 = h5;
    assign E5_pin3_CRY6      = E5_pin3_CRY6_r;
    // Outputs with no wire on the drawing, kept so that every chip pin of
    // the netlist has its wire (the testbench compares them).
    /* verilator lint_off UNUSEDSIGNAL */
    wire   C4_pin11_NC  = c4[3];
    wire   F5_pin14_NC  = f5[0];
    wire   E5_pin2_NC   = ~E5_pin3_CRY6_r;
    wire   E5_pin6_NC   = ~E5_pin5_F5_pin4;
    /* verilator lint_on UNUSEDSIGNAL */

    // ---- gates ------------------------------------------------------------
    // B4 7400 9,10 -> 8; E4 5 -> 6
    assign B4_pin8_D3 = ~(c4[0] & c4[1]);
    assign E4_pin6_D1 = ~B4_pin8_D3;
    // D4 7486 9,10 -> 8 (the wheel modulation)
    assign D4_pin8_C = B4_pin8_D3 ^ M8_pin12_1H;
    // D4 7486 12,13 -> 11 and 1,2 -> 3; D6 7404 9 -> 8, 5 -> 6, 11 -> 10
    assign D4_pin11_CRY2X4  = A6_pin15_CRY2 ^ NET_CRY4IN;
    assign D4_pin3_CRY3X4   = A7_pin15_CRY3 ^ NET_CRY4IN;
    assign D6_pin8_CRY2X4_n = ~D4_pin11_CRY2X4;
    assign D6_pin6_CRY3X4_n = ~D4_pin3_CRY3X4;
    wire   D6_pin10_E6_pin4 = ~A5_pin15_CRY1;
    // E6 7420 1,2,4,5 -> 6 and 9,10,12,13 -> 8 (pins 10 and 12 tied)
    assign E6_pin6_ROW1_n = ~(D6_pin8_CRY2X4_n & D4_pin8_C & D6_pin10_E6_pin4 &
                              D6_pin6_CRY3X4_n);
    assign E6_pin8_ROW2_n = ~(D4_pin11_CRY2X4 & D6_pin6_CRY3X4_n & D4_pin8_C);
    // D7 7400 12,13 -> 11 and 9,10 -> 8
    assign D7_pin11_ROW3_n = ~(D4_pin3_CRY3X4 & D6_pin8_CRY2X4_n);
    assign D7_pin8_ROW4_n  = ~(D4_pin11_CRY2X4 & D4_pin3_CRY3X4);
    // L3 7400 9,10 -> 8 (E5b's clear)
    wire   L3_pin8_E5_pin10 = ~(L7_pin12_1V & L7_pin9_2V);
    // F5, H5 74161 carries (ENT tied high)
    assign F5_pin15_CRY4 = &f5;
    assign H5_pin15_CRY5 = &h5;
    // H11 7410 1,2,13 -> 12
    assign H11_pin12_LOAD_n = ~(E5_pin3_CRY6_r & H5_pin15_CRY5 & F5_pin15_CRY4);
    // H6 74154: D C B A = E5a Q, H5 QD QC QB; enables grounded
    wire [3:0] h6_sel = {E5_pin3_CRY6_r, h5[3], h5[2], h5[1]};
    assign H6_pin4_R3   = h6_sel != 4'd3;
    assign H6_pin6_R5   = h6_sel != 4'd5;
    assign H6_pin9_R8   = h6_sel != 4'd8;
    assign H6_pin10_R9  = h6_sel != 4'd9;
    assign H6_pin14_R12 = h6_sel != 4'd12;

    // ---- the diode matrix (trace: E15 has no diode) ----------------------
    wire r1 = E6_pin6_ROW1_n, r2 = E6_pin8_ROW2_n,
         r3 = D7_pin11_ROW3_n, r4 = D7_pin8_ROW4_n;
    assign F6_E = {
        1'b1,                 // E15
        r1 & r2,              // E14
        r1 & r2 & r4,         // E13
        r1 & r2 & r3 & r4,    // E12
        r1 & r2 & r4,         // E11
        r3 & r4,              // E10
        r3,                   // E9
        r3,                   // E8
        r3 & r4,              // E7
        r4,                   // E6
        r4,                   // E5
        r1 & r2 & r4,         // E4
        r1 & r2 & r3 & r4,    // E3
        r1 & r2 & r4,         // E2
        r4,                   // E1
        r4                    // E0
    };
    // F6 74150: D C B A = H5 QA, F5 QD QC QB; strobe grounded. W is the
    // inverted selected input. The 0.001 MF on pin 10 is not modelled.
    assign F6_pin10_RCAR = ~F6_E[{h5[0], f5[3], f5[2], f5[1]}];

    // ---- flip-flops and counters -----------------------------------------
    reg was_clk = 1'b0, was_vrst = 1'b0, was_vrst_n = 1'b1;
    reg tr_d = 1'b0;

    wire clk_rise    =  C3_pin5_CLK    & ~was_clk;
    wire vrst_fall   = ~K2_pin6_VRST   &  was_vrst;
    wire vrst_n_fall = ~K2_pin5_VRST_n &  was_vrst_n;

    always @(posedge clk) begin
        was_clk    <= C3_pin5_CLK;
        was_vrst   <= K2_pin6_VRST;
        was_vrst_n <= K2_pin5_VRST_n;
        tr_d       <= NET_TR;

        // F5, H5 74161: /CLR at +5 (trace U11); load D C B A = 1 0 E5b TR
        // and 0011; F5 counts always, H5 when F5 carries.
        if (clk_rise) begin
            if (!H11_pin12_LOAD_n) begin
                f5 <= {2'b10, E5_pin5_F5_pin4, tr_d};
                h5 <= 4'b0011;
            end else begin
                f5 <= f5 + 4'd1;
                if (F5_pin15_CRY4) h5 <= h5 + 4'd1;
            end
        end

        // E5a 74107 (pins 1-4, 12, 13): J = K = /CLR = +5, clock = H5.15
        // falling. H5.15 (H5 all ones, ENT high) falls exactly when H5
        // leaves 1111 on a CLK rise, by the load or by F5's carry, so E5a
        // toggles on that same clk cycle. Toggling one clk later (on the
        // registered fall, as before 23 November 2026) left H6's select at
        // {1, 001} = 9 for one clk at every load: a false R9 strobe, a
        // pixel wide, on every line, which sheet 5's group 2 latch and
        // sheet 3's car 3 window took as real (an R car drawn as a
        // one-pixel line). "Settled layers": H6 sees the counter only as
        // settled.
        if (clk_rise && H5_pin15_CRY5 && (!H11_pin12_LOAD_n || F5_pin15_CRY4))
            E5_pin3_CRY6_r <= ~E5_pin3_CRY6_r;

        // E5b 74107 (pins 5, 6, 8-11): J = +5, K = ground, clock = /V RST
        // falling, /CLR = L3.8
        if (!L3_pin8_E5_pin10) E5_pin5_F5_pin4 <= 1'b0;
        else if (vrst_n_fall)  E5_pin5_F5_pin4 <= 1'b1;

        // C4 7493: clock A = V RST falling, QA into clock B, resets grounded
        if (vrst_fall) c4 <= c4 + 4'd1;
    end
endmodule
