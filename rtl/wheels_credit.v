// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels, schematic sheet 9: START UP & CREDIT CONTROL.
//
// Every gate of the sheet. Source: docs/trace/SHEET_09_TRACE.md (trace and
// review, 12 November 2026) and its netlist docs/trace/SHEET_09.net; what
// the circuit does is in docs/SHEET_09_LOGIC.md. Nothing here is from MAME
// or any other emulator or core.
//
// Wire names: docs/NET_NAMES.md. Each wire is named by its ends on the
// drawing, chips by board position: F12_pin3_J10_pin5 runs from F12 pin 3
// to J10 pin 5, K11_pin8_TILT is K11 pin 8 with the drawn label TILT. No
// part on this sheet has a drawn reference, so parts are named after what
// they connect to (R_TILT is the 2.2K on the /TILT rail), and the jumper
// pads 1-9 are JP1-JP9. A wire whose driver is on a sheet that is not
// transcribed yet has the provisional name NET_<label>.
//
// Timing model. This sheet has no pixel clock: its inputs are switches,
// three 555 timers and slow signals of other sheets. The flip-flops are
// modelled as registers that hold the settled Q of each chip. On every
// clk cycle (20.8 ns, about one TTL gate delay) each register looks at its
// asynchronous inputs and at the edge of its clock wire since the cycle
// before, so a chain of flip-flops settles one stage per clk cycle.
// Inputs must hold for a few clk cycles; everything that reaches this
// sheet changes far more slowly than that.
//
// The 555s. Each one is its two comparators and flip-flop (a register)
// plus a stand-in for its timing parts: a count of pixels for the time the
// drawn resistors and capacitor take between 1/3 and 2/3 of the supply.
// The counts are parameters, worked out from the drawn values in
// docs/SHEET_09_LOGIC.md. They are estimates: the GAME TIME pot's setting,
// part tolerances and the effect of M10's control pin cannot be read from
// a drawing.
//
// There is no reset: the board has none. The power-up state of the eight
// flip-flops is not established; INIT sets it, for simulation and for the
// FPGA's start (all clear: no credit, no game).
module wheels_credit #(
    // 555 times in pixels (1 pixel = 139.68 ns)
    parameter [27:0]  A3_PX      = 28'd174037,    // 24.3 ms coin pulse
    parameter [27:0]  M10_TH1_PX = 28'd10806216,  // first high, 1.51 s
    parameter [27:0]  M10_TH_PX  = 28'd6862276,   // high, 0.96 s
    parameter [27:0]  M10_THX_PX = 28'd3072978,   // high in extended play, 0.43 s
    parameter [27:0]  M10_TL_PX  = 28'd138944,    // low, 19.4 ms
    parameter [27:0]  M9_TH1_PX  = 28'd4325785,   // first high, 0.60 s
    parameter [27:0]  M9_TH_PX   = 28'd2729267,   // high, 0.38 s
    parameter [27:0]  M9_TL_PX   = 28'd2481152,   // low, 0.35 s
    // Power-up state, bit 0 first: E8.5 E8.9 E9.5 E9.9 F12.5 F12.3 E10.5 L9.3
    parameter [7:0]   INIT = 8'd0,
    // The GAME TIME pot with GT_POT_SEL = 0: 0 keeps the M10 parameters
    // above (made for 250K); otherwise the pot in ohms, as for settings 1-7
    parameter integer GT_DEFAULT_OHMS = 0
)(
    input      clk,                        // system clock (wheels_cen.v)
    input      pxl_cen,                    // one clk cycle per pixel; time base of the 555s
    input      EC5_COIN_n,                 // /COIN, edge pin 5 (coin switch)
    // The jumpers (ops manual: "1 Coin per Play" is 1-3, 4-6, 7-9;
    // "2 Play per Coin" is 1-3, 4-5, 7-9). Each input is 1 when the jumper
    // joins its common pad to the other pad. Inputs, not parameters, since
    // 20 November 2026, so the OSD can set them.
    input      JP7_TO_8,                   // 0: 7 to 9 (one coin), 1: 7 to 8 (two)
    input      JP1_TO_2,                   // 0: 1 to 3, 1: 1 to 2 (trace U4)
    input      JP4_TO_5,                   // 0: 4 to 6 (one game), 1: 4 to 5 (two)
    input      EC4_R_START_START_n,        // /START row, edge pin 4 (start switch)
    input      R_TILT_D_TILT_SCR_TILT_n,   // /TILT rail (low: the anti-static SCR conducts)
    // F12 pin 9's wire. Its label reads /START, but it is drawn apart from
    // the /START row, and as /START it does not fit test point 140: it may
    // be /ST XPLY of sheet 11 (trace U1). The game top chooses.
    input      NET_START_n,
    input      E10_pin3_OT,                     // OT (sheet 7)
    input      F11_pin6_GMCKLD,                 // GMCKLD (sheet 7)
    input      B4_pin3_CAMTN,              // CAMTN (sheet 2, B4 pin 3)
    input      C3_pin2_CASTOP,             // CASTOP (sheet 2, C3 pin 2)
    input      [2:0] GT_POT_SEL,           // GAME TIME pot: 0 = the parameters, else the table below
    output reg A3_pin3_COIN = 1'b0,        // COIN, TP136
    output     C9_pin10_COINCK_n,          // coin clock (no drawn label)
    output reg E8_pin5_PAD9 = INIT[0],     // E8 Q, pad 9
    output     E8_pin6_JP2,                // E8 /Q, pad 2
    output reg E8_pin9_JP8  = INIT[1],     // E8 Q, pad 8
    output     E8_pin8_JP3,                // E8 /Q, pad 3
    output     E9_pin5_PAD6,               // E9 Q, pad 6
    output     E9_pin9_JP5,                // E9 Q, pad 5
    output     JP7_ACTIVE,                 // ACTIVE, TP137
    output     JP1_B3_pin11,               // G.O., TP138
    output     JP4_CRDT,                   // CRDT, TP139
    output     K11_pin8_TILT,              // TILT
    output     L10_pin8_XPLY,              // X PLY, TP140
    output reg E10_pin5_IGNTN = INIT[6],   // IGNTN, TP141
    output     E10_pin6_IGNTN_n,           // /IGNTN
    output     D8_pin11_TLTSTR,            // TLTSTR: tilt or start
    output reg M10_pin3_L6_pin2 = 1'b0,    // game time oscillator, TP142
    output     H2_pin3_GTCNT,              // GTCNT
    output reg M9_pin3_B3_pin5 = 1'b0,     // warning lamp oscillator
    output     B3_pin10_R_B3_10,           // low: G.O. lamp on
    output     B3_pin8_R_B3_8,             // low: CRDT lamp on
    output     B3_pin4_R_B3_4,             // low: XPLY lamp on
    output     B3_pin6_R_B3_6              // low: WARN lamp on, TP144
);
    reg F12_pin5_H12_pin5 = INIT[4];   // F12 Q, pins 8-11 half
    reg F12_pin3_J10_pin5 = INIT[5];   // F12 Q, pins 1-4 half
    reg L9_pin3_L6_pin1   = INIT[7];   // L9 Q

    reg E9_q5 = INIT[2], E9_q9 = INIT[3];   // E9's stored bits (pins 5, 9)

    // ---- gates ----------------------------------------------------------
    assign C9_pin10_COINCK_n = ~A3_pin3_COIN;                // C9 11 -> 10
    assign E8_pin6_JP2       = ~E8_pin5_PAD9;                // E8 /Q
    assign E8_pin8_JP3       = ~E8_pin9_JP8;                 // E8 /Q
    // E9's outputs: /PR (the coin clock) low forces Q high, also while /CLR
    // (/TILT) is low, when the 7474 drives both outputs high (TI SDLS119);
    // the stored bits below keep /CLR first.
    assign E9_pin5_PAD6 = ~C9_pin10_COINCK_n | (R_TILT_D_TILT_SCR_TILT_n & E9_q5);
    assign E9_pin9_JP5  = ~C9_pin10_COINCK_n | (R_TILT_D_TILT_SCR_TILT_n & E9_q9);
    // The three jumpers
    assign JP7_ACTIVE   = JP7_TO_8 ? E8_pin9_JP8 : E8_pin5_PAD9;
    assign JP1_B3_pin11 = JP1_TO_2 ? E8_pin6_JP2 : E8_pin8_JP3;
    assign JP4_CRDT     = JP4_TO_5 ? E9_pin9_JP5 : E9_pin5_PAD6;

    assign K11_pin8_TILT = ~R_TILT_D_TILT_SCR_TILT_n;        // K11 9 -> 8
    wire F12_pin6_XPLYA_n = ~F12_pin5_H12_pin5;              // F12 /Q
    wire F12_pin2_XPLYB_n = ~F12_pin3_J10_pin5;              // F12 /Q
    // J10 4,5 -> 6
    wire J10_pin6_J12_pin4 = ~(E10_pin3_OT & F12_pin3_J10_pin5);
    // J12 7408 4,5 -> 6
    wire J12_pin6_F12_pin10 = J10_pin6_J12_pin4 & R_TILT_D_TILT_SCR_TILT_n;
    // H12 4,5 -> 6 and 9,10 -> 8
    wire H12_pin6_F12_pin12 = ~(F11_pin6_GMCKLD & F12_pin5_H12_pin5);
    wire H12_pin8_J12_pin9  = ~(F11_pin6_GMCKLD & F12_pin6_XPLYA_n);
    // J12 7408 9,10 -> 8; K11 5 -> 6
    wire J12_pin8_GMEND_n = H12_pin8_J12_pin9 & R_TILT_D_TILT_SCR_TILT_n;
    wire K11_pin6_GMEND   = ~J12_pin8_GMEND_n;
    // F11 7427 9,10,11 -> 8
    wire F11_pin8_E10_pin10 = ~(K11_pin6_GMEND | K11_pin6_GMEND | K11_pin8_TILT);
    // L10 9,10 -> 8
    assign L10_pin8_XPLY = ~(F12_pin2_XPLYB_n & F12_pin6_XPLYA_n);
    assign E10_pin6_IGNTN_n = ~E10_pin5_IGNTN;               // E10 /Q
    // D8 12,13 -> 11
    assign D8_pin11_TLTSTR = ~(EC4_R_START_START_n & R_TILT_D_TILT_SCR_TILT_n);
    // L6 1,2 -> 3; H2 1,2 -> 3 with its inputs tied
    wire L6_pin3_GTCNT_n = ~(L9_pin3_L6_pin1 & M10_pin3_L6_pin2);
    assign H2_pin3_GTCNT = ~(L6_pin3_GTCNT_n & L6_pin3_GTCNT_n);
    // B3 7406
    assign B3_pin10_R_B3_10 = ~JP1_B3_pin11;                 // 11 -> 10
    assign B3_pin8_R_B3_8   = ~JP4_CRDT;                     // 9 -> 8
    assign B3_pin4_R_B3_4   = ~L10_pin8_XPLY;                // 3 -> 4
    assign B3_pin6_R_B3_6   = ~M9_pin3_B3_pin5;              // 5 -> 6

    // ---- flip-flops -----------------------------------------------------
    wire f12_pin9 = NET_START_n;
    // The clock wires as they were one clk cycle ago. These are not wires
    // of the board. Start values: no edge at power-up.
    reg was_coinck_n = 1'b1, was_gmend = 1'b0, was_f12_pin9 = 1'b0,
        was_f12_pin12 = 1'b0, was_start_n = 1'b0, was_camtn = 1'b0,
        was_coin_n = 1'b0;
    // The clears and presets one clk cycle ago. A clock edge that comes in
    // the same cycle as the release of a clear or preset is lost, as on the
    // board: the release is the slower path wherever both come from one
    // cause (F12 pins 12 and 13, both from GMCKLD).
    reg was_crdt = 1'b0, was_tilt_n = 1'b0, was_f12_pin10 = 1'b0,
        was_gmend_n = 1'b0, was_e10_pin10 = 1'b0;
    wire coinck_rise    =  C9_pin10_COINCK_n  & ~was_coinck_n;
    wire gmend_rise     =  K11_pin6_GMEND     & ~was_gmend;
    wire f12_pin9_fall  = ~f12_pin9           &  was_f12_pin9;
    wire f12_pin12_fall = ~H12_pin6_F12_pin12 &  was_f12_pin12;
    wire start_fall     = ~EC4_R_START_START_n & was_start_n;
    wire camtn_fall     = ~B4_pin3_CAMTN          &  was_camtn;
    wire coin_fall      = ~EC5_COIN_n         &  was_coin_n;

    always @(posedge clk) begin
        was_coinck_n  <= C9_pin10_COINCK_n;
        was_gmend     <= K11_pin6_GMEND;
        was_f12_pin9  <= f12_pin9;
        was_f12_pin12 <= H12_pin6_F12_pin12;
        was_start_n   <= EC4_R_START_START_n;
        was_camtn     <= B4_pin3_CAMTN;
        was_coin_n    <= EC5_COIN_n;
        was_crdt      <= JP4_CRDT;
        was_tilt_n    <= R_TILT_D_TILT_SCR_TILT_n;
        was_f12_pin10 <= J12_pin6_F12_pin10;
        was_gmend_n   <= J12_pin8_GMEND_n;
        was_e10_pin10 <= F11_pin8_E10_pin10;
        // E8 7474, both halves: /CLR = CRDT, /PR = +5, clock = coin clock.
        // Pins 1-6: D = +5. Pins 8-13: D = E8 pin 5.
        if (!JP4_CRDT) begin
            E8_pin5_PAD9 <= 1'b0;
            E8_pin9_JP8  <= 1'b0;
        end else if (coinck_rise & was_crdt) begin
            E8_pin5_PAD9 <= 1'b1;
            E8_pin9_JP8  <= E8_pin5_PAD9;
        end
        // E9 7474, both halves: /CLR = /TILT, /PR = coin clock, clock =
        // K11 pin 6. Pins 1-6: D = ground. Pins 8-13: D = E9 pin 5.
        if (!R_TILT_D_TILT_SCR_TILT_n) begin
            E9_q5 <= 1'b0;
            E9_q9 <= 1'b0;
        end else if (!C9_pin10_COINCK_n) begin
            E9_q5 <= 1'b1;
            E9_q9 <= 1'b1;
        end else if (gmend_rise & was_tilt_n & was_coinck_n) begin
            E9_q5 <= 1'b0;
            E9_q9 <= E9_q5;
        end
        // F12 74107, pins 8-11, 5, 6: J = ACTIVE, K = ground
        if (!J12_pin6_F12_pin10) F12_pin5_H12_pin5 <= 1'b0;
        else if (f12_pin9_fall & was_f12_pin10 & JP7_ACTIVE) F12_pin5_H12_pin5 <= 1'b1;
        // F12 74107, pins 1-4, 12, 13: J = +5, K = ground
        if (!J12_pin8_GMEND_n) F12_pin3_J10_pin5 <= 1'b0;
        else if (f12_pin12_fall & was_gmend_n) F12_pin3_J10_pin5 <= 1'b1;
        // E10 74107, pins 8-11, 5, 6: J = ACTIVE, K = ground, clock = /START
        if (!F11_pin8_E10_pin10) E10_pin5_IGNTN <= 1'b0;
        else if (start_fall & was_e10_pin10 & JP7_ACTIVE) E10_pin5_IGNTN <= 1'b1;
        // L9 74107, pins 1-4, 12, 13: J = IGNTN, K = ground, clock = CAMTN
        if (!J12_pin8_GMEND_n) L9_pin3_L6_pin1 <= 1'b0;
        else if (camtn_fall & was_gmend_n & E10_pin5_IGNTN) L9_pin3_L6_pin1 <= 1'b1;
    end

    // ---- A3 555: one-shot ------------------------------------------------
    // Pin 2 dips below 1/3 for an instant when /COIN falls (the .001 MF).
    // Pin 6 passes 2/3 after A3_PX pixels of output high (2.2M + 10K into
    // .01 MF) and is discharged at once when the output is low.
    reg [27:0] a3_cnt = 28'd0;
    reg        a3_pin6_high = 1'b0;
    always @(posedge clk) begin
        if (coin_fall) A3_pin3_COIN <= 1'b1;            // trigger first
        else if (a3_pin6_high) A3_pin3_COIN <= 1'b0;
        if (!A3_pin3_COIN) begin
            a3_cnt       <= 28'd0;
            a3_pin6_high <= 1'b0;
        end else if (pxl_cen) begin
            if (a3_cnt >= A3_PX) a3_pin6_high <= 1'b1;
            else a3_cnt <= a3_cnt + 28'd1;
        end
    end

    // ---- M10 and M9 555: oscillators -------------------------------------
    // The node of pins 2 and 6 has three levels: 0 below 1/3, 1 between,
    // 2 above 2/3. A low reset (pin 4) holds the output low and, in this
    // stand-in, empties the capacitor at once.
    reg [1:0]  m10_node = 2'd0, m9_node = 2'd0;
    reg [27:0] m10_cnt = 28'd0, m9_cnt = 28'd0;
    reg        m10_first = 1'b1, m9_first = 1'b1;
    // M10 pin 5 hangs on F12 pin 2 through 5.6K: a low there (extended
    // play) lowers both thresholds and shortens the high time
    // The GAME TIME pot (500K) is the operator's, so the game top sets it
    // at run time (GT_POT_SEL, from the OSD; 23 November 2026). M10's high
    // times are (pot + 10K + 5.6K) x 5 MF times a factor, so each setting
    // scales the parameters (made for 250K) by (pot + 15.6K) / 265.6K:
    // 1-7 are 50K, 100K, 150K, 200K, 300K, 400K, 500K. The ops manual's
    // 1 minute 15 seconds of game time is about 150K. GT_DEFAULT_OHMS sets
    // setting 0 the same way (the game top: 140K, 70 s of time).
    // Game time, the first run of 120 counts: (TH1 + TL) + 119 (TH + TL):
    // 117.9 s at 250K, 74.4 s at 150K, 70.0 s at 140K.
    /* verilator lint_off UNUSEDSIGNAL */
    function [27:0] gt_scale(input [27:0] t, input integer pot);
        reg [63:0] w, r;
        begin
            r = {32'd0, pot};
            w = ({36'd0, t} * (r + 64'd15600) + 64'd132800) / 64'd265600;
            gt_scale = w[27:0];    // the scaled times fit 28 bits
        end
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
    reg [27:0] m10_th1 = M10_TH1_PX, m10_th = M10_TH_PX, m10_thx = M10_THX_PX;
    always @(posedge clk)
        case (GT_POT_SEL)
            3'd1: begin m10_th1 <= gt_scale(M10_TH1_PX, 50000);  m10_th <= gt_scale(M10_TH_PX, 50000);  m10_thx <= gt_scale(M10_THX_PX, 50000);  end
            3'd2: begin m10_th1 <= gt_scale(M10_TH1_PX, 100000); m10_th <= gt_scale(M10_TH_PX, 100000); m10_thx <= gt_scale(M10_THX_PX, 100000); end
            3'd3: begin m10_th1 <= gt_scale(M10_TH1_PX, 150000); m10_th <= gt_scale(M10_TH_PX, 150000); m10_thx <= gt_scale(M10_THX_PX, 150000); end
            3'd4: begin m10_th1 <= gt_scale(M10_TH1_PX, 200000); m10_th <= gt_scale(M10_TH_PX, 200000); m10_thx <= gt_scale(M10_THX_PX, 200000); end
            3'd5: begin m10_th1 <= gt_scale(M10_TH1_PX, 300000); m10_th <= gt_scale(M10_TH_PX, 300000); m10_thx <= gt_scale(M10_THX_PX, 300000); end
            3'd6: begin m10_th1 <= gt_scale(M10_TH1_PX, 400000); m10_th <= gt_scale(M10_TH_PX, 400000); m10_thx <= gt_scale(M10_THX_PX, 400000); end
            3'd7: begin m10_th1 <= gt_scale(M10_TH1_PX, 500000); m10_th <= gt_scale(M10_TH_PX, 500000); m10_thx <= gt_scale(M10_THX_PX, 500000); end
            default:
                if (GT_DEFAULT_OHMS != 0) begin
                    m10_th1 <= gt_scale(M10_TH1_PX, GT_DEFAULT_OHMS);
                    m10_th  <= gt_scale(M10_TH_PX,  GT_DEFAULT_OHMS);
                    m10_thx <= gt_scale(M10_THX_PX, GT_DEFAULT_OHMS);
                end else begin
                    m10_th1 <= M10_TH1_PX; m10_th <= M10_TH_PX; m10_thx <= M10_THX_PX;
                end
        endcase
    wire [27:0] m10_time = !M10_pin3_L6_pin2 ? M10_TL_PX :
                           m10_first         ? m10_th1 :
                           !F12_pin2_XPLYB_n ? m10_thx : m10_th;
    wire [27:0] m9_time  = !M9_pin3_B3_pin5 ? M9_TL_PX :
                           m9_first         ? M9_TH1_PX : M9_TH_PX;
    always @(posedge clk) begin
        // M10: reset = IGNTN
        if (!E10_pin5_IGNTN) M10_pin3_L6_pin2 <= 1'b0;
        else if (m10_node == 2'd0) M10_pin3_L6_pin2 <= 1'b1;
        else if (m10_node == 2'd2) M10_pin3_L6_pin2 <= 1'b0;
        if (!E10_pin5_IGNTN) begin
            m10_node <= 2'd0; m10_cnt <= 28'd0; m10_first <= 1'b1;
        end else if (pxl_cen) begin
            if (m10_node != 2'd1) begin
                m10_node <= 2'd1; m10_cnt <= 28'd1;
            end else if (m10_cnt >= m10_time) begin
                m10_node <= M10_pin3_L6_pin2 ? 2'd2 : 2'd0;
                m10_cnt  <= 28'd0;
                if (M10_pin3_L6_pin2) m10_first <= 1'b0;
            end else m10_cnt <= m10_cnt + 28'd1;
        end
        // M9: reset = CASTOP
        if (!C3_pin2_CASTOP) M9_pin3_B3_pin5 <= 1'b0;
        else if (m9_node == 2'd0) M9_pin3_B3_pin5 <= 1'b1;
        else if (m9_node == 2'd2) M9_pin3_B3_pin5 <= 1'b0;
        if (!C3_pin2_CASTOP) begin
            m9_node <= 2'd0; m9_cnt <= 28'd0; m9_first <= 1'b1;
        end else if (pxl_cen) begin
            if (m9_node != 2'd1) begin
                m9_node <= 2'd1; m9_cnt <= 28'd1;
            end else if (m9_cnt >= m9_time) begin
                m9_node <= M9_pin3_B3_pin5 ? 2'd2 : 2'd0;
                m9_cnt  <= 28'd0;
                if (M9_pin3_B3_pin5) m9_first <= 1'b0;
            end else m9_cnt <= m9_cnt + 28'd1;
        end
    end
endmodule
