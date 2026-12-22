// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 11: EXTENDED PLAY & ADDED CARS.
//
// Every gate of the sheet. Source: docs/trace/SHEET_11_TRACE.md (trace,
// 19 November 2026, and its review the same day) and its netlist
// docs/trace/SHEET_11.net; what the circuit does is in
// docs/SHEET_11_LOGIC.md. Nothing here is from MAME or any other emulator
// or core. The sheet also draws the edge connector and the cabinet (pots,
// switches, lamps, meters): those are in the netlist and the trace, not
// here.
//
// Wire names: docs/NET_NAMES.md. Each wire is named by its ends on the
// drawing, chips by board position: A12_pin3_C12_pin12 runs from A12 pin 3
// to C12 pin 12, C12_pin2_ADCR1 is C12 pin 2 with the label ADCR1 (drawn
// /ADCAR1, trace U3). A wire whose driver is on a sheet not transcribed yet
// is NET_<label>.
//
// The DIP switch B12 is the input DIP (bit n = position n ON). Its
// positions 2-7 join A12's open-collector outputs 2-7 to one line pulled up
// by 5.6K, /ST XPLY: a wired AND, which the generated reference cannot
// make (it takes the line as an input; the testbench drives it from this
// module). Positions 1 and 8 are drawn with both contacts free, so DIP[1]
// does nothing.
//
// MANUAL_SW8 (trace U5; decided 19 November 2026). The operations manual
// (ops pages 2 and 3, a source
// document of the project) gives "SW 8 ON = 800", but the drawing wires
// neither position 8 nor A12's output 8 (pin 10). 1 (default): position 8
// joins A12's output 8 to /ST XPLY as the manual says: NOT ON THE DRAWING.
// 0: as drawn, position 8 does nothing.
//
// Timing model. Each 74107 half is a register; on every clk cycle it acts
// on its clear (/START) by level and on a fall of its clock wire (an A12
// output) since the cycle before.
//
// There is no reset: the board has none. INIT sets the power-up state.
module wheels_extplay #(
    parameter       MANUAL_SW8 = 1,
    parameter [2:0] INIT = 3'b000        // bit 0 first: C12a Q, D12a Q, D12b Q
) (
    input  clk,                          // system clock (wheels_cen.v)
    // the DIP switch B12: bit n = position n ON (an input since
    // 20 November 2026, so the OSD can set it)
    /* verilator lint_off UNUSEDSIGNAL */
    input  [8:1] DIP,                    // DIP[1]: position 1 is drawn free
    /* verilator lint_on UNUSEDSIGNAL */
    // sheet 7 (not transcribed yet): the score's hundreds digit
    input  A11_pin12_SA,                       // SA, 100s bit 1 (H@100)
    input  A11_pin9_SB,                       // SB, bit 2 (drawn "SA": trace U1)
    input  A11_pin8_SC,                       // SC, bit 4
    input  A11_pin11_SD,                       // SD, bit 8 (trace U2)
    // sheet 9
    input  EC4_R_START_START_n,          // /START
    // sheet 5
    input  M12_pin12_ODD,                // ODD, the R car program counter's QA
    // outputs
    output C12_pin2_ADCR1,               // /ADCAR1: low from score 200
    output E12_pin4_ADCR2,               // /ADCAR2: follows ODD from 300, low from 400
    output SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n, // /ST XPLY
    output [9:0] A12_Y                   // A12 outputs 0-9 (low at the digit)
);
    reg C12_q = INIT[0], D12a_q = INIT[1], D12b_q = INIT[2];

    // A12 7445: output n low when D C B A = n; codes 10-15 all off
    wire [3:0] digit = {A11_pin11_SD, A11_pin8_SC, A11_pin9_SB, A11_pin12_SA};
    /* verilator lint_off UNUSEDSIGNAL */   // bits 15-10: codes 10-15, no output
    wire [15:0] sel = 16'h0001 << digit;
    /* verilator lint_on UNUSEDSIGNAL */
    assign A12_Y = ~sel[9:0];
    wire A12_pin3_C12_pin12 = A12_Y[2];
    wire A12_pin4_D12_pin12 = A12_Y[3];
    wire A12_pin5_D12_pin9  = A12_Y[4];
    wire A12_pin6_SW_B12_5  = A12_Y[5];
    wire A12_pin7_SW_B12_6  = A12_Y[6];
    wire A12_pin9_SW_B12_7  = A12_Y[7];

    // the DIP switch and the 5.6K: low while a closed position's output is low
    assign SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n =
        ~((DIP[2] & ~A12_pin3_C12_pin12) | (DIP[3] & ~A12_pin4_D12_pin12) |
          (DIP[4] & ~A12_pin5_D12_pin9)  | (DIP[5] & ~A12_pin6_SW_B12_5) |
          (DIP[6] & ~A12_pin7_SW_B12_6)  | (DIP[7] & ~A12_pin9_SW_B12_7) |
          ((MANUAL_SW8 != 0) & DIP[8] & ~A12_Y[8]));   // from the manual, not drawn

    // the 74107 outputs
    assign C12_pin2_ADCR1     = ~C12_q;                  // C12a /Q
    wire   D12_pin2_E12_pin2  = ~D12a_q;                 // D12a /Q
    wire   D12_pin5_E12_pin5  = D12b_q;                  // D12b Q
    // outputs with no wire on the drawing, kept for the comparison
    /* verilator lint_off UNUSEDSIGNAL */
    wire   C12_pin3_NC = C12_q, D12_pin3_NC = D12a_q, D12_pin6_NC = ~D12b_q;
    /* verilator lint_on UNUSEDSIGNAL */
    // E12 7402 2,3 -> 1 and 5,6 -> 4
    wire   E12_pin1_E12_pin6  = ~(D12_pin2_E12_pin2 | M12_pin12_ODD);
    assign E12_pin4_ADCR2     = ~(D12_pin5_E12_pin5 | E12_pin1_E12_pin6);

    reg was_y2 = 1'b1, was_y3 = 1'b1, was_y4 = 1'b1;
    always @(posedge clk) begin
        was_y2 <= A12_pin3_C12_pin12;
        was_y3 <= A12_pin4_D12_pin12;
        was_y4 <= A12_pin5_D12_pin9;
        // C12a, D12a, D12b 74107: J = +5, K = ground, clock = an A12 output
        // falling, /CLR = /START
        if (!EC4_R_START_START_n)               C12_q  <= 1'b0;
        else if (was_y2 & ~A12_pin3_C12_pin12)  C12_q  <= 1'b1;
        if (!EC4_R_START_START_n)               D12a_q <= 1'b0;
        else if (was_y3 & ~A12_pin4_D12_pin12)  D12a_q <= 1'b1;
        if (!EC4_R_START_START_n)               D12b_q <= 1'b0;
        else if (was_y4 & ~A12_pin5_D12_pin9)   D12b_q <= 1'b1;
    end
endmodule
