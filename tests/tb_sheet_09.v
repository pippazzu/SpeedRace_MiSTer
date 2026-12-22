// Sheet 9 (start up and credit control): wheels_credit against the
// pin-wired reference generated from docs/trace/SHEET_09.net, and what the
// sheet does.
// sources: rtl/wheels_credit.v tests/sheet_09_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_09
//
// 1. Comparison. Seven module/reference pairs: the default, each jumper
//    alternative, the two ways to connect F12 pin 9 (trace U1), and two
//    other power-up states. In six pairs F12 pin 9 has a wire of its own
//    (the hypothesis that it is /ST XPLY); in pair 4 it is on the /START
//    row, as its label reads. All pairs get the same inputs. After every
//    pixel has settled, 36 wires of each pair are compared: every
//    flip-flop output, every gate output, the three 555 outputs and the
//    four lamp drives. The inputs run a directed game sequence and then
//    20 000 pixels of random changes, one input at a time.
// 2. Behaviour of the default pair and of the alternatives, checked against
//    the probe notes of the sheet (TP136 to TP142, TP144).
// 3. The coin pulse with the real A3 time (174 037 pixels, 24.3 ms).
//
// The 555 times of the pairs are a few pixels, to keep the run short; the
// module's default times for M10 and M9 (up to 1.5 s) are not simulated.
// The reference's timing parts are stand-ins in this file (sb_oneshot,
// sb_astable): they count pixels as the module does, because a drawing
// gives no other timing. So the comparison proves the wiring of the 555s,
// not their times.
`timescale 1ns/1ps

// Stand-in for A3's timing parts, for the reference
module sb_oneshot #(parameter [27:0] T = 28'd3)(
    input  clk, pxl_cen, coin_n, out,
    output reg pin2 = 1'b1,      // 1: pulled up; 0 for an instant on a falling /COIN
    output reg pin6 = 1'b0
);
    reg [27:0] cnt = 0;
    always @(negedge coin_n) begin pin2 = 1'b0; #3 pin2 = 1'b1; end
    always @(posedge clk) begin
        if (!out) begin cnt <= 0; pin6 <= 1'b0; end
        else if (pxl_cen) begin
            if (cnt >= T) pin6 <= 1'b1; else cnt <= cnt + 28'd1;
        end
    end
endmodule

// Stand-in for an oscillator's timing parts, for the reference. The node of
// pins 2 and 6: 0 below 1/3, z between, 1 above 2/3.
module sb_astable #(parameter [27:0] TH1 = 28'd6, TH = 28'd4, THX = 28'd2, TL = 28'd2)(
    input  clk, pxl_cen, rst_n, out, fast,
    output node
);
    reg [1:0]  level = 0;
    reg [27:0] cnt = 0;
    reg        first = 1;
    wire [27:0] t = !out ? TL : first ? TH1 : fast ? THX : TH;
    assign node = level == 2'd0 ? 1'b0 : level == 2'd2 ? 1'b1 : 1'bz;
    always @(posedge clk) begin
        if (!rst_n) begin level <= 0; cnt <= 0; first <= 1; end
        else if (pxl_cen) begin
            if (level != 2'd1) begin level <= 2'd1; cnt <= 28'd1; end
            else if (cnt >= t) begin
                level <= out ? 2'd2 : 2'd0; cnt <= 0;
                if (out) first <= 0;
            end else cnt <= cnt + 28'd1;
        end
    end
endmodule

module tb_sheet_09_pair #(
    parameter integer JP_ACTIVE = 9, JP_GO = 3, JP_CRDT = 6,
    parameter         F12_PIN9_IS_START = 1'b0,
    parameter [7:0]   INIT = 8'd0,
    parameter [27:0]  A3_PX = 28'd3
)(
    input  clk, pxl_cen, observe, compare,
    input  coin_n, start_n, tilt_n, stxply_n, ot, gmckld, camtn, castop,
    output integer errors, compared,
    output coin, active, go, crdt, xply, igntn, tltstr, gtcnt, m10, m9,
           lamp_go_n, lamp_crdt_n, lamp_xply_n, lamp_warn_n, tilt
);
    // F12 pin 9's wire (trace U1): the /START row, as its label reads, or
    // a wire of its own (/ST XPLY of sheet 11?)
    wire f12_pin9 = F12_PIN9_IS_START ? start_n : stxply_n;
    // The module
    wire d_coinck_n, d_pad9, d_jp2, d_jp8, d_jp3, d_pad6, d_jp5, d_igntn_n;
    wheels_credit #(
        .INIT(INIT),.A3_PX(A3_PX),
        .M10_TH1_PX(28'd6),.M10_TH_PX(28'd4),.M10_THX_PX(28'd2),.M10_TL_PX(28'd2),
        .M9_TH1_PX(28'd5),.M9_TH_PX(28'd3),.M9_TL_PX(28'd3)) dut(
        .clk(clk),.pxl_cen(pxl_cen),.EC5_COIN_n(coin_n),
        .JP7_TO_8(JP_ACTIVE == 8),.JP1_TO_2(JP_GO == 2),.JP4_TO_5(JP_CRDT == 5),
        .EC4_R_START_START_n(start_n),.R_TILT_D_TILT_SCR_TILT_n(tilt_n),
        .NET_START_n(f12_pin9),.E10_pin3_OT(ot),.F11_pin6_GMCKLD(gmckld),
        .B4_pin3_CAMTN(camtn),.C3_pin2_CASTOP(castop),.GT_POT_SEL(3'd0),
        .A3_pin3_COIN(coin),.C9_pin10_COINCK_n(d_coinck_n),
        .E8_pin5_PAD9(d_pad9),.E8_pin6_JP2(d_jp2),.E8_pin9_JP8(d_jp8),
        .E8_pin8_JP3(d_jp3),.E9_pin5_PAD6(d_pad6),.E9_pin9_JP5(d_jp5),
        .JP7_ACTIVE(active),.JP1_B3_pin11(go),.JP4_CRDT(crdt),
        .K11_pin8_TILT(tilt),.L10_pin8_XPLY(xply),.E10_pin5_IGNTN(igntn),
        .E10_pin6_IGNTN_n(d_igntn_n),.D8_pin11_TLTSTR(tltstr),
        .M10_pin3_L6_pin2(m10),.H2_pin3_GTCNT(gtcnt),.M9_pin3_B3_pin5(m9),
        .B3_pin10_R_B3_10(lamp_go_n),.B3_pin8_R_B3_8(lamp_crdt_n),
        .B3_pin4_R_B3_4(lamp_xply_n),.B3_pin6_R_B3_6(lamp_warn_n));

    // The reference, with the jumpers fitted here and its 555 timing parts
    // as stand-ins
    wire r_coin, r_coinck_n, r_pad9, r_pad6, r_tilt, r_xplya_n, r_xplyb_n,
         r_gmend_n, r_gmend, r_xply, r_igntn, r_igntn_n, r_tltstr,
         r_gtcnt_n, r_gtcnt;
    wire a3_pin2, a3_pin6, m10_node, m9_node;
    wire r_active = JP_ACTIVE == 8 ? refm.E8_pin9_JP8 : r_pad9;
    wire r_go     = JP_GO     == 2 ? refm.E8_pin6_JP2 : refm.E8_pin8_JP3;
    wire r_crdt   = JP_CRDT   == 5 ? refm.E9_pin9_JP5 : r_pad6;
    sheet_09_reference refm(
        .observe(observe),
        .C_EC5_A3_2_R_A3_2_A3_pin2(a3_pin2),.R_A3_7_6_C_A3_6_A3_pin6(a3_pin6),
        .JP7_ACTIVE(r_active),.JP1_B3_pin11(r_go),.JP4_CRDT(r_crdt),
        .R_TILT_D_TILT_SCR_TILT_n(tilt_n),
        .NET_START_n(f12_pin9),
        .E10_pin3_OT(ot),.F11_pin6_GMCKLD(gmckld),.EC4_R_START_START_n(start_n),
        .R_M10_7_2_C_M10_6_M10_pin2_M10_pin6(m10_node),
        .R_F12_2_M10_5_M10_pin5(r_xplyb_n),
        .B4_pin3_CAMTN(camtn),.C3_pin2_CASTOP(castop),
        .R_M9_7_2_C_M9_6_M9_pin2_M9_pin6(m9_node),
        .A3_pin3_COIN(r_coin),.C9_pin10_COINCK_n(r_coinck_n),
        .E8_pin5_PAD9(r_pad9),.E9_pin5_PAD6(r_pad6),.K11_pin8_TILT(r_tilt),
        .F12_pin6_XPLYA_n(r_xplya_n),.F12_pin2_XPLYB_n(r_xplyb_n),
        .J12_pin8_GMEND_n(r_gmend_n),.K11_pin6_GMEND(r_gmend),
        .L10_pin8_XPLY(r_xply),.E10_pin5_IGNTN(r_igntn),
        .E10_pin6_IGNTN_n(r_igntn_n),.D8_pin11_TLTSTR(r_tltstr),
        .L6_pin3_GTCNT_n(r_gtcnt_n),.H2_pin3_GTCNT(r_gtcnt));
    sb_oneshot #(.T(A3_PX)) sb_a3(.clk(clk),.pxl_cen(pxl_cen),.coin_n(coin_n),
        .out(r_coin),.pin2(a3_pin2),.pin6(a3_pin6));
    sb_astable #(.TH1(28'd6),.TH(28'd4),.THX(28'd2),.TL(28'd2)) sb_m10(
        .clk(clk),.pxl_cen(pxl_cen),.rst_n(r_igntn),
        .out(refm.M10_pin3_L6_pin2),.fast(~r_xplyb_n),.node(m10_node));
    sb_astable #(.TH1(28'd5),.TH(28'd3),.THX(28'd3),.TL(28'd3)) sb_m9(
        .clk(clk),.pxl_cen(pxl_cen),.rst_n(castop),
        .out(refm.M9_pin3_B3_pin5),.fast(1'b0),.node(m9_node));

    // The reference's power-up state, set before `observe` rises
    initial begin
        #1;
        refm.e8a.r  = INIT[0]; refm.e8b.r  = INIT[1];
        refm.e9a.r  = INIT[2]; refm.e9b.r  = INIT[3];
        refm.f12b.r = INIT[4]; refm.f12a.r = INIT[5];
        refm.e10b.r = INIT[6]; refm.l9a.r  = INIT[7];
    end

    // Module and reference, wire by wire, same order
    wire [35:0] d_all = {
        coin, d_coinck_n, d_pad9, d_jp2, d_jp8, d_jp3, d_pad6, d_jp5,
        active, go, crdt, tilt,
        dut.F12_pin5_H12_pin5, dut.F12_pin6_XPLYA_n, dut.F12_pin3_J10_pin5,
        dut.F12_pin2_XPLYB_n, dut.J10_pin6_J12_pin4, dut.J12_pin6_F12_pin10,
        dut.H12_pin6_F12_pin12, dut.H12_pin8_J12_pin9, dut.J12_pin8_GMEND_n,
        dut.K11_pin6_GMEND, dut.F11_pin8_E10_pin10, xply, igntn, d_igntn_n,
        tltstr, m10, dut.L9_pin3_L6_pin1, dut.L6_pin3_GTCNT_n, gtcnt, m9,
        lamp_go_n, lamp_crdt_n, lamp_xply_n, lamp_warn_n};
    wire [35:0] r_all = {
        r_coin, r_coinck_n, r_pad9, refm.E8_pin6_JP2, refm.E8_pin9_JP8,
        refm.E8_pin8_JP3, r_pad6, refm.E9_pin9_JP5,
        r_active, r_go, r_crdt, r_tilt,
        refm.F12_pin5_H12_pin5, r_xplya_n, refm.F12_pin3_J10_pin5,
        r_xplyb_n, refm.J10_pin6_J12_pin4, refm.J12_pin6_F12_pin10,
        refm.H12_pin6_F12_pin12, refm.H12_pin8_J12_pin9, r_gmend_n,
        r_gmend, refm.F11_pin8_E10_pin10, r_xply, r_igntn, r_igntn_n,
        r_tltstr, refm.M10_pin3_L6_pin2, refm.L9_pin3_L6_pin1, r_gtcnt_n,
        r_gtcnt, refm.M9_pin3_B3_pin5,
        refm.B3_pin10_R_B3_10, refm.B3_pin8_R_B3_8, refm.B3_pin4_R_B3_4,
        refm.B3_pin6_R_B3_6};

    initial begin errors = 0; compared = 0; end
    // Just before each pixel strobe is used, the pixel before has settled
    always @(posedge clk) if (pxl_cen && compare) begin
        compared = compared + 1;
        if (d_all !== r_all) begin
            errors = errors + 1;
            if (errors <= 5)
                $display("FAIL %m at %0t: module %h, reference %h, differ %h",
                         $time, d_all, r_all, d_all ^ r_all);
        end
    end
endmodule

module tb_sheet_09;
    reg clk = 0;
    always #10 clk = ~clk;
    reg [3:0] div = 0;
    always @(posedge clk) div <= div + 4'd1;
    wire pxl_cen = div == 4'd15;       // 16 clk cycles per pixel in this test

    reg observe = 0, compare = 0;
    reg coin_n = 1, start_n = 1, tilt_n = 1, stxply_n = 1, ot = 0, gmckld = 0,
        camtn = 0, castop = 0;

    localparam NP = 7;
    wire [NP-1:0] coin, active, go, crdt, xply, igntn, tltstr, gtcnt, m10, m9,
                  lgo, lcr, lxp, lwn, tilt;
    integer errs [0:NP-1];
    integer cmps [0:NP-1];
`define PAIR(i, a, g, c, s, init) \
    wire [31:0] e``i, n``i; \
    tb_sheet_09_pair #(.JP_ACTIVE(a),.JP_GO(g),.JP_CRDT(c), \
        .F12_PIN9_IS_START(s),.INIT(init)) p``i( \
        .clk(clk),.pxl_cen(pxl_cen),.observe(observe),.compare(compare), \
        .coin_n(coin_n),.start_n(start_n),.tilt_n(tilt_n),.stxply_n(stxply_n), \
        .ot(ot),.gmckld(gmckld),.camtn(camtn),.castop(castop), \
        .errors(e``i),.compared(n``i), \
        .coin(coin[i]),.active(active[i]),.go(go[i]),.crdt(crdt[i]), \
        .xply(xply[i]),.igntn(igntn[i]),.tltstr(tltstr[i]),.gtcnt(gtcnt[i]), \
        .m10(m10[i]),.m9(m9[i]),.lamp_go_n(lgo[i]),.lamp_crdt_n(lcr[i]), \
        .lamp_xply_n(lxp[i]),.lamp_warn_n(lwn[i]),.tilt(tilt[i]));
    `PAIR(0, 9, 3, 6, 1'b0, 8'h00)     // ops manual "1 Coin per Play"
    `PAIR(1, 9, 3, 5, 1'b0, 8'h00)     // ops manual "2 Play per Coin"
    `PAIR(2, 8, 3, 6, 1'b0, 8'h00)     // two coins per play
    `PAIR(3, 9, 2, 6, 1'b0, 8'h00)     // G.O. on pad 2 (trace U4)
    `PAIR(4, 9, 3, 6, 1'b1, 8'h00)     // F12 pin 9 on the /START row, as labelled (trace U1)
    `PAIR(5, 9, 3, 6, 1'b0, 8'hff)     // power-up: everything set
    `PAIR(6, 8, 2, 5, 1'b0, 8'ha5)     // power-up: mixed

    // the eighth pair (real A3 time), instantiated at the end of this file
    reg  coin2_n = 1;
    wire coin2, x_active, x_crdt;
    wire [11:0] unused2;
    wire [31:0] e_real, n_real;
    integer real_px = 0;

    integer fails = 0;
    task check(input cond, input [8*64-1:0] what);
        if (!cond) begin
            fails = fails + 1;
            $display("FAIL behaviour: %0s (at %0t)", what, $time);
        end
    endtask
    // Inputs change in the middle of a pixel, eight clk cycles after the
    // strobe on which the 555 stand-ins move and eight before the next
    // comparison. Two independent events never fall in the same instant:
    // what the board does then depends on gate delays that no drawing
    // gives (docs/SHEET_09_LOGIC.md, "Not established").
    task px(input integer n);
        integer i;
        for (i = 0; i < n; i = i + 1) begin
            @(posedge clk); while (!pxl_cen) @(posedge clk);
        end
        repeat (8) @(posedge clk);
        #1;
    endtask
    task coin_in;  begin coin_n = 0; px(2); coin_n = 1; px(8); end endtask
    task press_start; begin start_n = 0; px(2); start_n = 1; px(2); end endtask
    task pulse_gmckld; begin gmckld = 1; px(2); gmckld = 0; px(2); end endtask

    integer k, seed, r, highs, toggles;
    reg last;
    initial begin
        seed = 9;
        #25 observe = 1;
        px(4);
        compare = 1;
        px(2);
        // ---- power-up from the all-clear state: no credit, no game
        check(!active[0] && !crdt[0] && !igntn[0] && !xply[0], "idle after power-up");
        check(lgo[0] === 1'b0, "G.O. lamp on at idle (pads 1-3)");
        check(lcr[0] === 1'b1 && lxp[0] === 1'b1 && lwn[0] === 1'b1, "other lamps off at idle");
        // a start without a credit does nothing (TP141)
        press_start;
        check(!igntn[0], "no start without ACTIVE");
        // ---- one coin (TP136, TP137, TP139)
        coin_n = 0; px(1);
        check(coin[0], "TP136 high during the coin pulse");
        px(1); coin_n = 1; px(8);
        check(!coin[0], "coin pulse over");
        check(crdt[0] && crdt[1] && crdt[2], "TP139: CRDT high after a coin");
        check(active[0] && active[1], "TP137: ACTIVE after one coin (pad 9)");
        check(!active[2], "pad 8: not ACTIVE after one coin");
        check(go[0], "G.O. on pad 3 still high after one coin (trace U4)");
        check(!go[3], "G.O. on pad 2 drops with the first coin (TP138)");
        coin_in;
        check(active[2], "pad 8: ACTIVE after two coins");
        check(!go[0], "G.O. on pad 3 drops with the second coin");
        // ---- start (TP141), TILT OR START
        start_n = 0; px(1);
        check(igntn[0] && igntn[2], "TP141: IGNTN at start");
        check(tltstr[0], "TLTSTR high while start is pressed");
        px(1); start_n = 1; px(2);
        check(!tltstr[0], "TLTSTR low again");
        check(!xply[0], "TP140 low before the extended play score");
        check(xply[4], "F12 pin 9 on the /START row: X PLY rises at every start (trace U1)");
        // ---- the game clock runs; GTCNT waits for CAMTN (TP142)
        toggles = 0; last = m10[0];
        for (k = 0; k < 24; k = k + 1) begin
            px(1);
            if (m10[0] !== last) toggles = toggles + 1;
            last = m10[0];
            check(!gtcnt[0], "GTCNT held until CAMTN has clocked L9");
        end
        check(toggles >= 4, "TP142: M10 pulses during the game");
        camtn = 1; px(2); camtn = 0; px(1);
        highs = 0;
        for (k = 0; k < 24; k = k + 1) begin
            px(1);
            check(gtcnt[0] === m10[0], "GTCNT follows M10 after CAMTN");
            if (gtcnt[0]) highs = highs + 1;
        end
        check(highs > 0, "GTCNT pulses");
        // ---- extended play (TP140)
        stxply_n = 0; px(2); stxply_n = 1; px(2);
        check(xply[0] && !lxp[0], "TP140: X PLY high, lamp on, after /ST XPLY");
        pulse_gmckld;
        check(igntn[0] && xply[0], "GMCKLD with extended play earned: the game goes on");
        ot = 1; px(2); ot = 0; px(2);
        check(igntn[0] && xply[0], "OT during extended play: game still on");
        pulse_gmckld;
        check(!igntn[0] && !xply[0], "second GMCKLD: game over");
        check(!gtcnt[0] && !m10[0], "game clock stopped");
        check(!crdt[0] && !active[0], "pads 4-6: the credit is used after one game");
        check(crdt[1] && active[1], "pads 4-5: a second game is left");
        // ---- second game on pair 1, ended at once by GMCKLD (no extended play)
        press_start;
        check(igntn[1] && !igntn[0], "second game starts only with pads 4-5");
        pulse_gmckld;
        check(!igntn[1] && !crdt[1] && !active[1], "pads 4-5: no credit after two games");
        // ---- tilt
        coin_in; coin_in; press_start;
        check(igntn[0] && crdt[0], "third game running");
        tilt_n = 0; px(2);
        check(tilt[0] && tltstr[0] && !igntn[0] && !crdt[0] && !active[0],
              "tilt: game over, credit gone, TLTSTR high");
        tilt_n = 1; px(2);
        // ---- warning lamp (TP144)
        castop = 1; toggles = 0; last = lwn[0];
        for (k = 0; k < 30; k = k + 1) begin
            px(1);
            if (lwn[0] !== last) toggles = toggles + 1;
            last = lwn[0];
        end
        check(toggles >= 4, "TP144: warning lamp pulses while CASTOP is high");
        castop = 0; px(2);
        check(lwn[0] === 1'b1, "warning lamp off when CASTOP is low");
        // ---- random inputs, one change per pixel at most
        for (k = 0; k < 20000; k = k + 1) begin
            r = $urandom(seed) % 24;
            case (r)
                0, 1: coin_n   = ~coin_n;
                2, 3: start_n  = ~start_n;
                4:    tilt_n   = ~tilt_n;
                5, 6: stxply_n = ~stxply_n;
                7, 8: ot       = ~ot;
                9, 10: gmckld  = ~gmckld;
                11, 12: camtn  = ~camtn;
                13:   castop   = ~castop;
                default: ;
            endcase
            if (r == 4 && !tilt_n) begin px(1); tilt_n = 1; end   // tilt is rare and short
            px(1);
        end
        // wait for the real-time coin pulse of the eighth pair to end
        while (real_px == 0 || coin2) px(1000);
        px(4);
        compare = 0;
        errs[0] = e0; errs[1] = e1; errs[2] = e2; errs[3] = e3; errs[4] = e4;
        errs[5] = e5; errs[6] = e6;
        cmps[0] = n0; cmps[1] = n1; cmps[2] = n2; cmps[3] = n3; cmps[4] = n4;
        cmps[5] = n5; cmps[6] = n6;
        for (k = 0; k < NP; k = k + 1) begin
            $display("pair %0d: %0d pixels compared, %0d mismatches", k, cmps[k], errs[k]);
            if (errs[k] != 0 || cmps[k] < 20000) fails = fails + 1;
        end
        $display("coin pulse with the real A3 time: %0d pixels (want 174037 to 174040)", real_px);
        if (real_px < 174037 || real_px > 174040) fails = fails + 1;
        $display("real-time pair: %0d pixels compared, %0d mismatches", n_real, e_real);
        if (e_real != 0 || !x_crdt || !x_active) fails = fails + 1;
        if (fails == 0) $display("PASS tb_sheet_09: 7 pairs equal to the reference, behaviour as the probe notes say");
        else $display("FAIL tb_sheet_09: %0d failures", fails);
        $finish;
    end

    // ---- 3. the coin pulse with the real A3 time, module and reference ----
    tb_sheet_09_pair #(.A3_PX(28'd174037)) preal(
        .clk(clk),.pxl_cen(pxl_cen),.observe(observe),.compare(compare),
        .coin_n(coin2_n),.start_n(1'b1),.tilt_n(1'b1),.stxply_n(1'b1),
        .ot(1'b0),.gmckld(1'b0),.camtn(1'b0),.castop(1'b0),
        .errors(e_real),.compared(n_real),.coin(coin2),.active(x_active),
        .go(unused2[0]),.crdt(x_crdt),.xply(unused2[1]),.igntn(unused2[2]),
        .tltstr(unused2[3]),.gtcnt(unused2[4]),.m10(unused2[5]),.m9(unused2[6]),
        .lamp_go_n(unused2[7]),.lamp_crdt_n(unused2[8]),.lamp_xply_n(unused2[9]),
        .lamp_warn_n(unused2[10]),.tilt(unused2[11]));
    initial begin
        #2101 coin2_n = 0;
        #5000 coin2_n = 1;
    end
    always @(posedge clk) if (pxl_cen && coin2) real_px = real_px + 1;
endmodule
