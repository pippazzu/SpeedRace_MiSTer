// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 2: COURSE GENERATION & SPEED CONTROL /
// VIDEO SUMMATION.
//
// Every gate of the sheet. Source: docs/trace/SHEET_02_TRACE.md (trace,
// 15 November 2026, and its review) and its netlist docs/trace/SHEET_02.net;
// what the circuit does is in docs/SHEET_02_LOGIC.md. Nothing here is from
// MAME or any other emulator or core.
//
// Wire names: docs/NET_NAMES.md. Each wire is named by its ends on the
// drawing, chips by board position: D3_pin6_C3_pin13 runs from D3 pin 6 to
// C3 pin 13, C3_pin2_CASTOP is C3 pin 2 with the drawn label CASTOP, and
// J6_pin14_13_12_11 is J6's output bus, QA first. Names in brackets in the
// netlist ([SPEED], [WINDOW], ...) are the tracer's, for unlabelled wires
// with several loads. A wire whose driver is on a sheet not transcribed yet
// is NET_<label>. The video resistors and capacitors have no drawn
// references and are named after what they connect to (R_VID_820).
//
// Timing model. Sheet 1's CLK (the pixel clock, C3_pin5_CLK) clocks the
// course counter J5/J6 on its rising edge; the other flip-flops are clocked
// by sheet 1's count wires (/128(V), H RST, 2(V)) and by J6's carry. Each
// flip-flop is a register that holds the settled Q of the chip. On every
// clk cycle each register looks at its asynchronous inputs (by level) and
// at the edge of its clock wire since the cycle before. What a flip-flop
// samples on an edge is its input as it was before the edge (the `_d`
// copies, one clk cycle old), because sheet 1 changes a count bit in the
// same clk cycle as the clock wire that the board's chips would see a few
// nanoseconds earlier. A chain settles one stage per clk cycle; the longest
// chain here is three stages, inside the four clk cycles of half a pixel.
//
// Loop cuts. The two cross-coupled NAND latches (B4 pins 1-6, H2 pins 8-13)
// are cut into a register pair that takes its settled state in one clk
// cycle: a low input forces its own gate high and the other gate to the
// inverse of that gate's input; with both inputs high the pair holds. The
// release of both inputs at once, where the board's result depends on gate
// delays, does not happen here (the inputs are far apart in time).
//
// VIDEO_LEVEL is not a wire of the board: it is the open-circuit voltage of
// the drawn resistor mix (2.7K, 2.2K, 820, 270 ohm into one node) as a
// fraction of the logic high, scaled to 0-255. The monitor's load and the
// 4.7 MF coupling capacitor are not modelled (trace U13).
//
// There is no reset: the board has none. INIT_* set the power-up state.
//
// HAYBALE_K7_QN (trace U14, K7's output pin): 0 takes K7.9 (Q), as the
// netlist draws it: hay bales on lines 10-15 of every 16. 1 takes K7.8
// (/Q): lines 8 and 9 only, 2 lines wide. Two photos of a real Wheels
// screen show 2-line marks; that is evidence of
// behaviour, not a reading of the scan (docs/SPEED_RACE.md).
module wheels_course #(
    parameter       HAYBALE_K7_QN = 0,
    parameter [7:0] INIT_COUNT = 8'h39,   // J6 (high nibble), J5
    // bit 0 first: C3 Q, L5 pin 2 (/Q), L5 pin 5 (Q), K7 Q,
    // B4 pin 3, B4 pin 6, H2 pin 8, H2 pin 11
    parameter [7:0] INIT = 8'b1010_0010
)(
    input  clk,                          // system clock (wheels_cen.v)
    // sheet 1
    input  C3_pin5_CLK,                  // CLK, the pixel clock
    input  M7_pin9_32H,                  // 32(H)
    input  M7_pin11_128H,                // 128(H)
    input  K7_pin6_HRST,                 // H RST
    input  K2_pin5_VRST_n,               // /V RST
    input  L7_pin9_2V,                   // 2(V)
    input  L7_pin8_4V,                   // 4(V)
    input  L7_pin11_8V,                  // 8(V)
    input  L8_pin12_16V,                 // 16(V)
    input  L8_pin9_32V,                  // 32(V)
    input  L8_pin11_128V,                // 128(V)
    input  K4_pin2_2V_n,                 // /2(V)
    input  K4_pin12_4V_n,                // /4(V)
    input  M1_pin6_8V_n,                 // /8(V)
    input  K4_pin10_64V_n,               // /64(V)
    input  K4_pin8_128V_n,               // /128(V)
    input  F3_pin1_VBLNK,                // V BLNK
    input  M5_pin6_HBLNK,                // H BLNK
    input  E4_pin8_COMPSYNC_n,           // /COMP SYNC (label reading: trace U5)
    // sheet 9
    input  A3_pin3_COIN,                 // COIN
    input  E10_pin6_IGNTN_n,             // /IGNTN
    // sheet 10
    input  A2_pin3_DSPED1,               // DSPED1
    input  F1_pin4_DSPED2,               // DSPED2
    input  EC16_R_LO_R_E1_12_LO_LOSHFT,  // LO SHFT (edge pin 16)
    // sheet 8
    input  H2_pin6_CCAR,                 // C CAR (sheet 8 trace U3)
    // sheets not transcribed yet
    input  D1_pin3_CRASH,                    // CRASH
    input  F6_pin10_RCAR,                // R CAR (sheet 4)
    input  NET_K1_PIN2,                  // K1 pin 2; drawn label unreadable (trace U6)
    input  J10_pin11_SCRVID_n,                 // /SCRVID (score video, sheet 7)
    // Speed Race (NOT ORIGINAL CIRCUITRY, 23 November 2026): 1 takes J6 QA
    // into K6 inverted, so the shoulder marks fall in line with a road-edge
    // dash (Speed Race) instead of in a gap (Wheels); docs/SPEED_RACE.md
    input  SR_MARKS,
    // outputs
    output C3_pin2_CASTOP,               // CASTOP, TP17
    output A4_pin12_SPEED,               // speed bar, TP18
    output B4_pin3_CAMTN,                // CAMTN: C car in motion
    output B4_pin6_CRMTN,                // CRMTN (trace U8)
    output E4_pin4_TH,                   // TH: ~ C car speed, TP19
    output J9_pin12_LOAD_n,              // course counter load, TP23
    output J5_pin15_J5RCO,               // TP20
    output J6_pin15_J6RCO,               // TP21
    output [3:0] J6_pin14_13_12_11,      // J6 QA QB QC QD (QD not drawn)
    output L5_pin2_WINDOW,               // course window
    output J4_pin6_CRSBR,                // bar below the upper boundary (trace U7)
    output H4_pin8_UPPER_n,              // upper boundary, TP25
    output J4_pin8_CRSBL,                // bar above the lower boundary, TP26 (trace U7)
    output K5_pin8_LOWER_n,              // lower boundary, TP27
    output H2_pin8_DGSTY,                // ?DG-STY: between the boundaries (trace U9)
    output L6_pin11_COLUMNS_n,           // course columns, TP29
    output E4_pin12_R_VID_27K,           // to the 2.7K
    output F4_pin11_R_VID_22K,           // to the 2.2K
    output F4_pin6_R_VID_820,            // to the 820 ohm
    output [7:0] VIDEO_LEVEL             // the resistor mix (see above)
);
    // ---- registers: the settled state of each flip-flop and latch -------
    reg [3:0] j5 = INIT_COUNT[3:0];
    reg [3:0] j6 = INIT_COUNT[7:4];
    reg C3_pin3_B4_pin5     = INIT[0];   // C3 Q
    reg L5_pin2_WINDOW_r    = INIT[1];   // L5 /Q (pins 1-4, 12, 13)
    reg L5_pin5_J9_pin1     = INIT[2];   // L5 Q (pins 5, 6, 8-11)
    reg K7_pin9_HAYBALE_b     = INIT[3];   // K7 Q
    reg B4_pin3_CAMTN_r     = INIT[4];
    reg B4_pin6_CRMTN_r     = INIT[5];
    reg H2_pin8_DGSTY_r     = INIT[6];
    /* verilator lint_off UNUSEDSIGNAL */
    reg H2_pin11_H2_pin10   = INIT[7];   // H2 pin 11 (kept for the comparison)
    /* verilator lint_on UNUSEDSIGNAL */

    assign L5_pin2_WINDOW = L5_pin2_WINDOW_r;
    assign B4_pin3_CAMTN  = B4_pin3_CAMTN_r;
    assign B4_pin6_CRMTN  = B4_pin6_CRMTN_r;
    assign H2_pin8_DGSTY  = H2_pin8_DGSTY_r;
    assign C3_pin2_CASTOP = ~C3_pin3_B4_pin5;                // C3 /Q
    // Outputs with no wire on the drawing, kept so that every chip pin of
    // the netlist has its wire (the testbench compares them).
    /* verilator lint_off UNUSEDSIGNAL */
    wire   L5_pin3_NC     = ~L5_pin2_WINDOW_r;               // L5 Q, not drawn on
    wire   L5_pin6_NC     = ~L5_pin5_J9_pin1;                // L5 /Q, not drawn on
    wire   K7_pin8_NC     = ~K7_pin9_HAYBALE_b;                // K7 /Q, not drawn on (U14)
    /* verilator lint_on UNUSEDSIGNAL */

    // ---- gates ------------------------------------------------------------
    // D3 7427 3,4,5 -> 6
    wire D3_pin6_C3_pin13 = ~(D1_pin3_CRASH | E10_pin6_IGNTN_n | A3_pin3_COIN);
    // A4 7410 1,2,13 -> 12
    assign A4_pin12_SPEED = ~(F1_pin4_DSPED2 & A2_pin3_DSPED1 & K2_pin5_VRST_n);
    // B4 7400 12,13 -> 11; E4 3 -> 4
    wire B4_pin11_E4_pin3 = ~(K2_pin5_VRST_n & A4_pin12_SPEED);
    assign E4_pin4_TH = ~B4_pin11_E4_pin3;
    // J5, J6 74161 carries (ENT tied high)
    assign J5_pin15_J5RCO = &j5;
    assign J6_pin15_J6RCO = &j6;
    assign J6_pin14_13_12_11 = j6;
    // J9 7410 1,2,13 -> 12
    assign J9_pin12_LOAD_n = ~(L5_pin5_J9_pin1 & J5_pin15_J5RCO & J6_pin15_J6RCO);
    // L6 7400 9,10 -> 8
    wire L6_pin8_L5_pin13 = ~(M7_pin9_32H & M7_pin11_128H);
    // J4 7425, strobes at +5
    assign J4_pin6_CRSBR = ~(L8_pin9_32V | L8_pin11_128V | K4_pin10_64V_n | L8_pin12_16V);
    assign J4_pin8_CRSBL = ~(L8_pin9_32V | L8_pin12_16V | K4_pin10_64V_n | K4_pin8_128V_n);
    // H4 7420 9,10,12,13 -> 8; K5 7420 9,10,12,13 -> 8
    assign H4_pin8_UPPER_n = ~(J4_pin6_CRSBR & M1_pin6_8V_n & K4_pin2_2V_n & K4_pin12_4V_n);
    assign K5_pin8_LOWER_n = ~(L7_pin8_4V & L7_pin9_2V & L7_pin11_8V & J4_pin8_CRSBL);
    // HAYBALE: one 7410 section, 1,2,13 -> 12, package not settled (printed
    // K3, which sheet 8 uses; K9a is the only free section: netlist U15)
    // Its K7 input: Q as drawn, or /Q with HAYBALE_K7_QN (U14, see above).
    wire K7_out_HAYBALE_b  = HAYBALE_K7_QN ? K7_pin8_NC : K7_pin9_HAYBALE_b;
    wire HAYBALE_y_K6_pin1 = ~(H2_pin8_DGSTY_r & K7_out_HAYBALE_b & L7_pin11_8V);
    // K6 7425 1,2,4,5 -> 6, strobe at +5
    wire K6_pin6_L6_pin5 = ~(HAYBALE_y_K6_pin1 | (J6_pin14_13_12_11[0] ^ SR_MARKS) |
                             J6_pin14_13_12_11[1] | J6_pin14_13_12_11[2]);
    // L6 7400 4,5 -> 6; E4 13 -> 12
    wire L6_pin6_E4_pin13 = ~(L5_pin2_WINDOW_r & K6_pin6_L6_pin5);
    assign E4_pin12_R_VID_27K = ~L6_pin6_E4_pin13;
    // L6 7400 12,13 -> 11
    assign L6_pin11_COLUMNS_n = ~(L5_pin2_WINDOW_r & J6_pin14_13_12_11[0]);
    // H3 7402 11,12 -> 13 and 8,9 -> 10
    wire H3_pin13_E3_pin13 = ~(L6_pin11_COLUMNS_n | H4_pin8_UPPER_n);
    wire H3_pin10_E3_pin12 = ~(K5_pin8_LOWER_n | L6_pin11_COLUMNS_n);
    // E3 7425 13,12,10,9 -> 8, strobe at +5
    wire E3_pin8_K1_pin1 = ~(H3_pin13_E3_pin13 | H3_pin10_E3_pin12 | H2_pin6_CCAR | F6_pin10_RCAR);
    // K1 7486 1,2 -> 3
    wire K1_pin3_D3_pin1 = E3_pin8_K1_pin1 ^ NET_K1_PIN2;
    // D3 7427 1,2,13 -> 12; E4 11 -> 10
    wire D3_pin12_E4_pin11 = ~(K1_pin3_D3_pin1 | F3_pin1_VBLNK | M5_pin6_HBLNK);
    wire E4_pin10_F4_pin5  = ~D3_pin12_E4_pin11;
    // F4 7400 4,5 -> 6; 9,10 -> 8; 12,13 -> 11
    assign F4_pin6_R_VID_820 = ~(J10_pin11_SCRVID_n & E4_pin10_F4_pin5);
    wire F4_pin8_F4_pin12 = ~(H2_pin8_DGSTY_r & L5_pin2_WINDOW_r);
    assign F4_pin11_R_VID_22K = ~(F4_pin8_F4_pin12 & E4_pin8_COMPSYNC_n);

    // ---- the resistor mix ----------------------------------------------------
    // Conductances in units of 10 uS: 2.7K 37, 2.2K 45, 820 122, 270 370.
    // Level = round(g x 255 / 574), g the sum of the driven conductances.
    // Four wires give sixteen levels, so this is a table of constant
    // expressions (worked out at elaboration): the same values as the
    // arithmetic, without a divider in the video path (timing).
    localparam integer G27 = 37, G22 = 45, G820 = 122, G270 = 370, GSUM = 574;
    function [7:0] mix(input [3:0] s);   // s = {270, 820, 2.2K, 2.7K}
        integer g;
        /* verilator lint_off UNUSEDSIGNAL */
        integer l;                       // bits 31-8 are always 0
        /* verilator lint_on UNUSEDSIGNAL */
        begin
            g = (s[0] ? G27 : 0) + (s[1] ? G22 : 0) + (s[2] ? G820 : 0) + (s[3] ? G270 : 0);
            l = (g * 255 + GSUM / 2) / GSUM;   // 0 .. 255
            mix = l[7:0];
        end
    endfunction
    localparam [7:0] L0  = mix(4'd0),  L1  = mix(4'd1),  L2  = mix(4'd2),  L3  = mix(4'd3),
                     L4  = mix(4'd4),  L5  = mix(4'd5),  L6  = mix(4'd6),  L7  = mix(4'd7),
                     L8  = mix(4'd8),  L9  = mix(4'd9),  L10 = mix(4'd10), L11 = mix(4'd11),
                     L12 = mix(4'd12), L13 = mix(4'd13), L14 = mix(4'd14), L15 = mix(4'd15);
    reg [7:0] level;
    always @* begin
        case ({E4_pin8_COMPSYNC_n, F4_pin6_R_VID_820, F4_pin11_R_VID_22K, E4_pin12_R_VID_27K})
            4'd0:  level = L0;  4'd1:  level = L1;  4'd2:  level = L2;  4'd3:  level = L3;
            4'd4:  level = L4;  4'd5:  level = L5;  4'd6:  level = L6;  4'd7:  level = L7;
            4'd8:  level = L8;  4'd9:  level = L9;  4'd10: level = L10; 4'd11: level = L11;
            4'd12: level = L12; 4'd13: level = L13; 4'd14: level = L14; default: level = L15;
        endcase
    end
    assign VIDEO_LEVEL = level;

    // ---- flip-flops and latches --------------------------------------------
    // Clock wires as they were one clk cycle ago, and the inputs that are
    // sampled on an edge, as they were before it. Not wires of the board.
    reg was_clk = 1'b0, was_128v_n = 1'b1, was_hrst = 1'b0, was_2v = 1'b0,
        was_j6rco = 1'b0;
    reg speed_d = 1'b1, loshft_d = 1'b0, v8_d = 1'b0;

    wire clk_rise  =  C3_pin5_CLK    & ~was_clk;
    wire v128_fall = ~K4_pin8_128V_n &  was_128v_n;
    wire hrst_fall = ~K7_pin6_HRST   &  was_hrst;
    wire v2_rise   =  L7_pin9_2V     & ~was_2v;
    wire rco_fall  = ~J6_pin15_J6RCO &  was_j6rco;

    always @(posedge clk) begin
        was_clk    <= C3_pin5_CLK;
        was_128v_n <= K4_pin8_128V_n;
        was_hrst   <= K7_pin6_HRST;
        was_2v     <= L7_pin9_2V;
        was_j6rco  <= J6_pin15_J6RCO;
        speed_d    <= A4_pin12_SPEED;
        loshft_d   <= EC16_R_LO_R_E1_12_LO_LOSHFT;
        v8_d       <= L7_pin11_8V;

        // J5, J6 74161: /CLR at +5; load 1001 / 1100 with J5's A the speed
        // wire (trace U2); J6 counts when J5 carries.
        if (clk_rise) begin
            if (!J9_pin12_LOAD_n) begin
                j5 <= {3'b100, speed_d};
                j6 <= 4'b0011;
            end else begin
                j5 <= j5 + 4'd1;
                if (J5_pin15_J5RCO) j6 <= j6 + 4'd1;
            end
        end

        // C3 74107 (pins 1-4, 12, 13): J = LO SHFT, K = ground,
        // clock = /128(V) falling, /CLR = D3.6
        if (!D3_pin6_C3_pin13)        C3_pin3_B4_pin5 <= 1'b0;
        else if (v128_fall && loshft_d) C3_pin3_B4_pin5 <= 1'b1;

        // L5 74107 (pins 1-4, 12, 13): J = +5, K = ground, clock = H RST
        // falling, /CLR = L6.8. Kept as its /Q.
        if (!L6_pin8_L5_pin13)        L5_pin2_WINDOW_r <= 1'b1;
        else if (hrst_fall)           L5_pin2_WINDOW_r <= 1'b0;

        // L5 74107 (pins 5, 6, 8-11): J = K = /CLR = +5, clock = J6.15
        if (rco_fall) L5_pin5_J9_pin1 <= ~L5_pin5_J9_pin1;

        // K7 7474 (pins 8-13): D = 8(V), clock = 2(V) rising, /PR /CLR at +5
        if (v2_rise) K7_pin9_HAYBALE_b <= v8_d;

        // B4 latch: 1,2 -> 3 (input SPEED) and 4,5 -> 6 (input C3 Q). A low
        // input forces its gate high and the other gate to the inverse of
        // its own input; both high: hold; both low: both high.
        if (!A4_pin12_SPEED) begin
            B4_pin3_CAMTN_r <= 1'b1;
            B4_pin6_CRMTN_r <= ~C3_pin3_B4_pin5;
        end else if (!C3_pin3_B4_pin5) begin
            B4_pin3_CAMTN_r <= 1'b0;
            B4_pin6_CRMTN_r <= 1'b1;
        end
        // H2 latch: 9,10 -> 8 (input LOWER_n) and 12,13 -> 11 (input UPPER_n)
        if (!K5_pin8_LOWER_n) begin
            H2_pin8_DGSTY_r   <= 1'b1;
            H2_pin11_H2_pin10 <= ~H4_pin8_UPPER_n;
        end else if (!H4_pin8_UPPER_n) begin
            H2_pin8_DGSTY_r   <= 1'b0;
            H2_pin11_H2_pin10 <= 1'b1;
        end
    end
endmodule
