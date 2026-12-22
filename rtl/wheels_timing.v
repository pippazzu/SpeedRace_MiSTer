// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 1: CLOCK / HORIZ SYNC / VERT SYNC.
//
// Every gate of the sheet. Source: docs/trace/SHEET_01_TRACE.md (trace and
// review, 11 November 2026) and its netlist docs/trace/SHEET_01.net; the
// derived raster is in docs/SHEET_01_LOGIC.md. Nothing here is from MAME
// or any other emulator or core.
//
// Wire names: docs/NET_NAMES.md. Each wire is named by its ends on the
// drawing, chips by board position: M6_pin8_K7_pin2 runs from M6 pin 8 to
// K7 pin 2, K7_pin6_HRST is K7 pin 6 with several loads and the drawn label
// H RST, and M8_pin12_9_8_11_H is the bus of M8's four outputs, QA first.
// Renamed on 12 November 2026; the simulation is unchanged. Values named next_* are the
// settled value a wire takes in the coming half pixel; they are not wires
// of the board.
//
// Timing model. The board has two clock events per pixel: net CLK (C3.5,
// crystal / 2) FALLS, and the 7493 chain M8-M7-J3 counts; CLK RISES, and
// K7 samples the count-454 decode. cen_xtal marks one crystal cycle (the
// oscillator round C9, which is not modelled gate by gate), and this
// module alternates the two events on it. All ripple, gate and latch
// delays inside one half pixel are taken as settled: each register below
// holds the value its net has once that half pixel has settled. The
// asynchronous clears (7493 R0 inputs, 74107 /CLR) act in the half pixel of
// their cause.
//
// There is no reset: the board has none, and nothing waits for one
// (wheels_game.v). From any power-up state the counters reach their
// reset decodes and the two latches are then set by H RST and V RST (checked
// in tests/tb_sheet_01.v from several starting states).
module wheels_timing #(
    // Power-up state, for simulation only (tests/tb_sheet_01.v)
    parameter [8:0] INIT_H = 9'd0,
    parameter [8:0] INIT_V = 9'd0
)(
    input            clk,          // system clock (wheels_cen.v)
    input            cen_xtal,     // one clk cycle per crystal cycle (14.318 MHz)
    output           pxl_cen,      // strobe: the cen_xtal on which CLK falls
    output reg       C3_pin5_CLK = 1'b0,                // CLK (7.159 MHz)
    output reg [3:0] M8_pin12_9_8_11_H = INIT_H[3:0],   // 1(H) 2(H) 4(H) 8(H)
    output reg [3:0] M7_pin12_9_8_11_H = INIT_H[7:4],   // 16(H) 32(H) 64(H) 128(H)
    output reg       J3_pin5_256H = INIT_H[8],          // 256(H)
    output           J3_pin6_256H_n,                    // /256(H)
    output           K4_pin6_8H_n,                      // /8(H)
    output           K4_pin4_64H_n,                     // /64(H)
    output reg       K7_pin5_HRST_n = 1'b1,             // /H RST (K7 Q)
    output           K7_pin6_HRST,                      // H RST (K7 /Q)
    output reg       M5_pin6_HBLNK = 1'b1,              // H BLNK
    output           M5_pin8_HSYNC_n,                   // /H SYNC
    output reg [3:0] L7_pin12_9_8_11_V = INIT_V[3:0],   // 1(V) 2(V) 4(V) 8(V)
    output reg [3:0] L8_pin12_9_8_11_V = INIT_V[7:4],   // 16(V) 32(V) 64(V) 128(V)
    output reg       J3_pin3_256V = INIT_V[8],          // 256(V)
    output           J3_pin2_256V_n,                    // /256(V)
    output           K4_pin2_2V_n,                      // /2(V)
    output           K4_pin12_4V_n,                     // /4(V)
    output           K4_pin10_64V_n,                    // /64(V)
    output           K4_pin8_128V_n,                    // /128(V)
    output           M1_pin6_8V_n,                      // /8(V)
    output reg       K2_pin5_VRST_n = 1'b1,             // /V RST (K2 Q)
    output           K2_pin6_VRST,                      // V RST (K2 /Q)
    output reg       F3_pin4_VBLNK_n = 1'b0,            // /V BLNK
    output reg       F3_pin1_VBLNK = 1'b1,              // V BLNK
    output           K3_pin8_VSYNC_n,                   // /V SYNC
    output           D4_pin6_COMPSYNC,                  // COMP SYNC
    output           E4_pin8_COMPSYNC_n                 // /COMP SYNC
);
    reg M5_pin3_M5_pin4 = 1'b0;    // M5 latch; its other half is H BLNK

    // The two counts as numbers, 256 first (for the arithmetic only)
    wire [8:0] h = {J3_pin5_256H, M7_pin12_9_8_11_H, M8_pin12_9_8_11_H};
    wire [8:0] v = {J3_pin3_256V, L8_pin12_9_8_11_V, L7_pin12_9_8_11_V};

    // M6 7430: 256(H) 128(H) 64(H) 4(H) 2(H), other three inputs at +5
    wire M6_pin8_K7_pin2 = ~(J3_pin5_256H & M7_pin12_9_8_11_H[3] &
        M7_pin12_9_8_11_H[2] & M8_pin12_9_8_11_H[2] &
        M8_pin12_9_8_11_H[1]);                           // low at 454
    // K3 7410 (3,4,5 -> 6): 256(V) 4(V) 1(V)
    wire K3_pin6_K2_pin2 = ~(J3_pin3_256V & L7_pin12_9_8_11_V[2] &
        L7_pin12_9_8_11_V[0]);                           // low at 261

    // Next state of the half pixel that this cen_xtal starts.
    // CLK high: CLK is about to FALL. M8.14 clocks the ripple chain M8,
    //   M7, J3 (each stage on the falling edge of the one before: a binary
    //   count). H RST high (K7.6 on the R0 pins, K7.5 on J3.10) holds it at 0.
    // CLK low: CLK is about to RISE. K7 (7474) takes M6.8, and a low
    //   clears M8, M7 and J3.
    wire [8:0] next_h = C3_pin5_CLK ? (K7_pin5_HRST_n ? h + 9'd1 : 9'd0)
                                    : (M6_pin8_K7_pin2 ? h : 9'd0);
    wire       next_K7_pin5_HRST_n = C3_pin5_CLK ? K7_pin5_HRST_n
                                                 : M6_pin8_K7_pin2;
    // H RST (K7.6) rises: K2 (7474) takes K3.6, and a low clears L7, L8, J3.
    // H RST falls: L7.14 clocks the chain L7, L8, J3, unless V RST holds it.
    wire       hrst_rise = ~C3_pin5_CLK &  K7_pin5_HRST_n & ~M6_pin8_K7_pin2;
    wire       hrst_fall = ~C3_pin5_CLK & ~K7_pin5_HRST_n &  M6_pin8_K7_pin2;
    wire       next_K2_pin5_VRST_n = hrst_rise ? K3_pin6_K2_pin2
                                               : K2_pin5_VRST_n;
    wire [8:0] next_v = (hrst_rise & ~K3_pin6_K2_pin2) ? 9'd0 :
                        hrst_fall ? (K2_pin5_VRST_n ? v + 9'd1 : 9'd0) : v;
    // M5 12,13 -> 11: 16(H) 64(H)
    wire next_M5_pin11_M5_pin1 = ~(next_h[4] & next_h[6]);
    // M5 latch, gates 1,2 -> 3 and 4,5 -> 6 (pin 5 = /H RST), settled gate
    // by gate: pin 6 from the old pin 3, pin 3, then pin 6 again
    wire first_M5_pin6_HBLNK  = ~(M5_pin3_M5_pin4 & next_K7_pin5_HRST_n);
    wire next_M5_pin3_M5_pin4 = ~(next_M5_pin11_M5_pin1 & first_M5_pin6_HBLNK);
    wire next_M5_pin6_HBLNK   = ~(next_M5_pin3_M5_pin4 & next_K7_pin5_HRST_n);
    // F3 latch, NOR gates 5,6 -> 4 (pin 6 = V RST) and 2,3 -> 1
    // (pin 2 = 16(V)), settled the same way
    wire first_F3_pin4_VBLNK_n = ~(~next_K2_pin5_VRST_n | F3_pin1_VBLNK);
    wire next_F3_pin1_VBLNK    = ~(first_F3_pin4_VBLNK_n | next_v[4]);
    wire next_F3_pin4_VBLNK_n  = ~(~next_K2_pin5_VRST_n | next_F3_pin1_VBLNK);

    always @(posedge clk) if (cen_xtal) begin
        C3_pin5_CLK <= ~C3_pin5_CLK;       // C3 74107, J = K = 1
        {J3_pin5_256H, M7_pin12_9_8_11_H, M8_pin12_9_8_11_H} <= next_h;
        {J3_pin3_256V, L8_pin12_9_8_11_V, L7_pin12_9_8_11_V} <= next_v;
        K7_pin5_HRST_n  <= next_K7_pin5_HRST_n;
        K2_pin5_VRST_n  <= next_K2_pin5_VRST_n;
        M5_pin3_M5_pin4 <= next_M5_pin3_M5_pin4;
        M5_pin6_HBLNK   <= next_M5_pin6_HBLNK;
        F3_pin1_VBLNK   <= next_F3_pin1_VBLNK;
        F3_pin4_VBLNK_n <= next_F3_pin4_VBLNK_n;
    end

    assign pxl_cen            = cen_xtal & C3_pin5_CLK;
    assign J3_pin6_256H_n     = ~J3_pin5_256H;           // J3 /Q, H half
    assign J3_pin2_256V_n     = ~J3_pin3_256V;           // J3 /Q, V half
    assign K4_pin6_8H_n       = ~M8_pin12_9_8_11_H[3];   // K4 5 -> 6
    assign K4_pin4_64H_n      = ~M7_pin12_9_8_11_H[2];   // K4 3 -> 4
    assign K4_pin2_2V_n       = ~L7_pin12_9_8_11_V[1];   // K4 1 -> 2
    assign K4_pin12_4V_n      = ~L7_pin12_9_8_11_V[2];   // K4 13 -> 12
    assign K4_pin10_64V_n     = ~L8_pin12_9_8_11_V[2];   // K4 11 -> 10
    assign K4_pin8_128V_n     = ~L8_pin12_9_8_11_V[3];   // K4 9 -> 8
    assign M1_pin6_8V_n       = ~L7_pin12_9_8_11_V[3];   // M1 5 -> 6
    assign K7_pin6_HRST       = ~K7_pin5_HRST_n;         // K7 /Q
    assign K2_pin6_VRST       = ~K2_pin5_VRST_n;         // K2 /Q
    // M5 9,10 -> 8: H BLNK, 32(H)
    assign M5_pin8_HSYNC_n    = ~(M5_pin6_HBLNK & M7_pin12_9_8_11_H[1]);
    // K3 9,10,11 -> 8: /8(V), 4(V), V BLNK
    assign K3_pin8_VSYNC_n    = ~(M1_pin6_8V_n & L7_pin12_9_8_11_V[2] &
                                  F3_pin1_VBLNK);
    // D4 7486 4,5 -> 6; E4 9 -> 8
    assign D4_pin6_COMPSYNC   = K3_pin8_VSYNC_n ^ M5_pin8_HSYNC_n;
    assign E4_pin8_COMPSYNC_n = ~D4_pin6_COMPSYNC;
endmodule
