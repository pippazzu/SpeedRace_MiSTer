// Sheet 7 (game time, score, multiplexer): wheels_score against the
// pin-wired reference generated from docs/trace/SHEET_07.net, and what the
// sheet does.
// sources: rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_score.v tests/sheet_07_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_07
//
// Sheet 1's module makes the V and H counts at the core's rate. The other
// inputs come from this file and change on a cen_xtal (the score ripples
// through three counters in three of the four clk cycles before the next
// comparison):
// GTCNT and GTSCR pulse low once a line while enabled (so the time and the
// score move fast), TILT, TLT STR, /START, IGNTN and ?DG-STY. L9 pin 10 is
// sheet 1's /H RST (U9, 22 November 2026).
//
// Two modules: dut1 with GLITCH_LOAD = 1 is compared with the reference on
// every cen_xtal (the reference, with its 1 ns cells, reloads the time on
// the 100 -> 099 glitch, module header); dut0, the default, is checked for
// behaviour. Both start with E11 at 2 and the reference's E11 is set so.
//
// Behaviour (dut0):
// - the time loads 120 on TILT, counts down one per GTCNT pulse (V, W =
//   the units' QA, QB), OT goes high below 100, and on passing 000 GMCKLD
//   (TP105) pulses once and the time reloads; dut1 reloads at 100 instead;
// - the score counts in BCD on GTSCR's falls; Z = units QD; SA-SD = the
//   hundreds; C12b's /Q (TP108) goes low at 100 and /START sets it back;
//   TLT STR clears the score;
// - the multiplexer: where the strobe is low, the code into F10 is the
//   digit selected by 16(V), 32(V), 128(V) (time below 128(V), score above);
// - leading zeros (TP97): a zero in the tens or hundreds is blanked while
//   the score is below 100 (score half) or the time below 100 (time half);
// - the output window (U5, U9, U20; 22 November 2026): /SCRVID only on H
//   counts 128-143 and only where BI lets it (8(V) high), in the time half
//   and in the score half; a digit 8 (time 088 or score 8xx) draws the
//   rows a, g, d on H 128-129, 134-135, 142-143 (2(H), 4(H), 8(H)), each
//   two adjacent pixels, checked pixel by pixel (U6, 19 December 2026).
`timescale 1ns/1ps

module tb_sheet_07;
    reg clk = 0;
    always #9 clk = ~clk;
    wire cen_xtal;
    wheels_cen cen(.clk(clk),.cen_xtal(cen_xtal));

    // ---- sheet 1 ------------------------------------------------------------
    wire pxl_cen, CLK, hrst_n, hrst, hblnk, hsync_n, vrst_n, vrst, vblnk_n,
         vblnk, vsync_n, csync, csync_n, h256, h256_n, h8_n, h64_n, v256,
         v256_n, v2_n, v4_n, v64_n, v128_n, v8_n;
    wire [3:0] h_lo, h_hi, v_lo, v_hi;
    wheels_timing #(.INIT_H(9'd0),.INIT_V(9'd250)) tim(
        .clk(clk),.cen_xtal(cen_xtal),.pxl_cen(pxl_cen),.C3_pin5_CLK(CLK),
        .M8_pin12_9_8_11_H(h_lo),.M7_pin12_9_8_11_H(h_hi),
        .J3_pin5_256H(h256),.J3_pin6_256H_n(h256_n),.K4_pin6_8H_n(h8_n),
        .K4_pin4_64H_n(h64_n),.K7_pin5_HRST_n(hrst_n),.K7_pin6_HRST(hrst),
        .M5_pin6_HBLNK(hblnk),.M5_pin8_HSYNC_n(hsync_n),
        .L7_pin12_9_8_11_V(v_lo),.L8_pin12_9_8_11_V(v_hi),
        .J3_pin3_256V(v256),.J3_pin2_256V_n(v256_n),.K4_pin2_2V_n(v2_n),
        .K4_pin12_4V_n(v4_n),.K4_pin10_64V_n(v64_n),.K4_pin8_128V_n(v128_n),
        .M1_pin6_8V_n(v8_n),.K2_pin5_VRST_n(vrst_n),.K2_pin6_VRST(vrst),
        .F3_pin4_VBLNK_n(vblnk_n),.F3_pin1_VBLNK(vblnk),
        .K3_pin8_VSYNC_n(vsync_n),.D4_pin6_COMPSYNC(csync),
        .E4_pin8_COMPSYNC_n(csync_n));
    wire [8:0] h = {h256, h_hi, h_lo};
    wire [8:0] v = {v256, v_hi, v_lo};

    // ---- the inputs of this file ----------------------------------------------
    reg cnt_en = 0, scr_en = 0, tilt = 0, tltstr = 0, start_n = 1, igntn = 0,
        dgsty = 1;
    reg cen_d1 = 0, cen_d2 = 0, gtcnt = 1, gtscr = 1;
    always @(posedge clk) begin
        cen_d1 <= cen_xtal; cen_d2 <= cen_d1;
        if (cen_xtal) begin
            gtcnt <= ~(cnt_en && h >= 9'd100 && h < 9'd110);
            gtscr <= ~(scr_en && h >= 9'd200 && h < 9'd205);
        end
    end

    // ---- the modules -------------------------------------------------------------
    wire [3:0] t0u, t0t, s0u, s0t, s0h, t1u, t1t, s1u, s1t, s1h;
    wire o_ot, o_gm, o_ld, o_ub, o_tb, o_hund, o_strobe, o_rown, o_rc, o_lc, o_sw, o_scr;
    wire [6:0] o_seg;
    wheels_score #(.GLITCH_LOAD(1)) dut1(
        .clk(clk),.L7_pin8_4V(v_lo[2]),.L7_pin9_2V(v_lo[1]),.L7_pin11_8V(v_lo[3]),
        .L8_pin12_16V(v_hi[0]),.L8_pin9_32V(v_hi[1]),
        .L8_pin11_128V(v_hi[3]),.K4_pin8_128V_n(v128_n),.M8_pin9_2H(h_lo[1]),
        .M8_pin8_4H(h_lo[2]),.M8_pin11_8H(h_lo[3]),.K4_pin6_8H_n(h8_n),
        .M7_pin11_128H(h_hi[3]),.K7_pin5_HRST_n(hrst_n),.H2_pin8_DGSTY(dgsty),.H2_pin3_GTCNT(gtcnt),
        .K11_pin8_TILT(tilt),.D8_pin11_TLTSTR(tltstr),
        .EC4_R_START_START_n(start_n),.E10_pin5_IGNTN(igntn),.F3_pin10_GTSCR(gtscr),
        .D11_pin13_UNITS_BO_n(o_ub),.E11_pin13_TENS_BO_n(o_tb),.E10_pin3_OT(o_ot),
        .E12_pin10_LOAD_n(o_ld),.F11_pin6_GMCKLD(o_gm),.D11_pin3_2_6_7(t1u),
        .E11_pin3_2_6_7(t1t),.E10_pin2_D10_pin1(o_hund),.C11_pin12_9_8_11(s1u),
        .B11_pin12_9_8_11(s1t),.A11_pin12_9_8_11(s1h),.F11_pin12_STROBE(o_strobe),
        .F10_pin13_SEGA(o_seg[6]),.F10_pin12_SEGB(o_seg[5]),.F10_pin11_SEGC(o_seg[4]),
        .F10_pin10_SEGD(o_seg[3]),.F10_pin9_SEGE(o_seg[2]),.F10_pin15_SEGF(o_seg[1]),
        .F10_pin14_SEGG(o_seg[0]),.L10_pin3_ROW_n(o_rown),.K10_pin4_RIGHTCOL(o_rc),
        .K11_pin10_LEFTCOL(o_lc),.J10_pin8_SEGWIND_n(o_sw),.J10_pin11_SCRVID_n(o_scr));
    wire d_ot, d_gm, d_hund, d_strobe, d_scr, d_rbi_n;
    wire [6:0] d_seg;
    wheels_score dut0(
        .clk(clk),.L7_pin8_4V(v_lo[2]),.L7_pin9_2V(v_lo[1]),.L7_pin11_8V(v_lo[3]),
        .L8_pin12_16V(v_hi[0]),.L8_pin9_32V(v_hi[1]),
        .L8_pin11_128V(v_hi[3]),.K4_pin8_128V_n(v128_n),.M8_pin9_2H(h_lo[1]),
        .M8_pin8_4H(h_lo[2]),.M8_pin11_8H(h_lo[3]),.K4_pin6_8H_n(h8_n),
        .M7_pin11_128H(h_hi[3]),.K7_pin5_HRST_n(hrst_n),.H2_pin8_DGSTY(dgsty),.H2_pin3_GTCNT(gtcnt),
        .K11_pin8_TILT(tilt),.D8_pin11_TLTSTR(tltstr),
        .EC4_R_START_START_n(start_n),.E10_pin5_IGNTN(igntn),.F3_pin10_GTSCR(gtscr),
        .D11_pin13_UNITS_BO_n(),.E11_pin13_TENS_BO_n(),.E10_pin3_OT(d_ot),
        .E12_pin10_LOAD_n(),.F11_pin6_GMCKLD(d_gm),.D11_pin3_2_6_7(t0u),
        .E11_pin3_2_6_7(t0t),.E10_pin2_D10_pin1(d_hund),.C11_pin12_9_8_11(s0u),
        .B11_pin12_9_8_11(s0t),.A11_pin12_9_8_11(s0h),.F11_pin12_STROBE(d_strobe),
        .F10_pin13_SEGA(d_seg[6]),.F10_pin12_SEGB(d_seg[5]),.F10_pin11_SEGC(d_seg[4]),
        .F10_pin10_SEGD(d_seg[3]),.F10_pin9_SEGE(d_seg[2]),.F10_pin15_SEGF(d_seg[1]),
        .F10_pin14_SEGG(d_seg[0]),.L10_pin3_ROW_n(),.K10_pin4_RIGHTCOL(),
        .K11_pin10_LEFTCOL(),.J10_pin8_SEGWIND_n(),.J10_pin11_SCRVID_n(d_scr));
    assign d_rbi_n = dut0.D8_pin8_F10_pin5;

    // ---- reference -------------------------------------------------------------
    // 128(H) reaches the reference through the H counter's ripple: on the
    // board M7's QD rises after M8's QD (8(H)) has fallen, so L9 samples J
    // low at H 128. Sheet 1's module changes both in the same instant; this
    // 3 ns delay stands for the ripple (M8 QD -> M7 QA..QD), as the module
    // takes J from before the edge.
    wire #3 h128_ripple = h_hi[3];
    reg observe = 0;
    wire [3:0] r_tu, r_tt, r_su, r_st, r_sh;
    sheet_07_reference refm(
        .observe(observe),.H2_pin3_GTCNT(gtcnt),.K11_pin8_TILT(tilt),
        .F3_pin10_GTSCR(gtscr),.D8_pin11_TLTSTR(tltstr),.EC4_R_START_START_n(start_n),
        .L8_pin12_16V(v_hi[0]),.L8_pin9_32V(v_hi[1]),.L8_pin11_128V(v_hi[3]),
        .K4_pin8_128V_n(v128_n),.E10_pin5_IGNTN(igntn),.H2_pin8_DGSTY(dgsty),
        .M8_pin8_4H(h_lo[2]),.M8_pin9_2H(h_lo[1]),.L7_pin8_4V(v_lo[2]),
        .L7_pin9_2V(v_lo[1]),.M8_pin11_8H(h_lo[3]),.L7_pin11_8V(v_lo[3]),
        .K4_pin6_8H_n(h8_n),.M7_pin11_128H(h128_ripple),.K7_pin5_HRST_n(hrst_n),
        .D11_pin13_UNITS_BO_n(),.E11_pin13_TENS_BO_n(),.E10_pin3_OT(),
        .E12_pin10_LOAD_n(),.F11_pin6_GMCKLD(),.D11_pin3_2_6_7(r_tu),
        .E11_pin3_2_6_7(r_tt),.C11_pin12_9_8_11(r_su),.B11_pin12_9_8_11(r_st),
        .A11_pin12_9_8_11(r_sh),.F11_pin12_STROBE(),.F10_pin13_SEGA(),
        .F10_pin12_SEGB(),.F10_pin11_SEGC(),.F10_pin10_SEGD(),.F10_pin9_SEGE(),
        .F10_pin15_SEGF(),.F10_pin14_SEGG(),.L10_pin3_ROW_n(),
        .K10_pin4_RIGHTCOL(),.K11_pin10_LEFTCOL(),.J10_pin8_SEGWIND_n(),
        .J10_pin11_SCRVID_n());
    initial begin
        #1 refm.e11.r = 4'd2;          // power-up state = the modules' (E11 at 2)
        #2 observe = 1;
    end

    wire [62:0] d_all = {
        o_ub, o_tb, o_ot, o_ld, o_gm, t1u, t1t, o_hund, s1u, s1t, s1h, o_strobe,
        o_seg, o_rown, o_rc, o_lc, o_sw, o_scr,
        dut1.C12_pin6_D8_pin2, dut1.C9_pin12_F11_pin13, dut1.D10_pin5_F10_pin7,
        dut1.C10_pin5_F10_pin1, dut1.B10_pin5_F10_pin2, dut1.A10_pin5_F10_pin6,
        dut1.BLANK_OT_y_D8_pin5, dut1.D8_pin3_D8_pin4, dut1.D8_pin6_D8_pin9,
        dut1.D8_pin8_F10_pin5, dut1.D9_pin8_BI_INV_a, dut1.BI_INV_y_F10_pin4,
        dut1.K10_pin13_H11_pin3, dut1.K10_pin10_J10_pin1, dut1.K10_pin1_J10_pin10,
        dut1.L10_pin6_K11_pin11, dut1.H11_pin6_J11_pin5, dut1.H10_pin6_J11_pin1,
        dut1.H10_pin8_J11_pin3, dut1.H11_pin8_J11_pin6, dut1.H10_pin12_J11_pin2,
        dut1.J10_pin3_J11_pin4, dut1.J11_pin8_J10_pin13, dut1.L9_pin6_L10_pin13,
        dut1.L10_pin11_K11_pin13, dut1.K11_pin12_J10_pin12};
    wire [62:0] r_all = {
        refm.D11_pin13_UNITS_BO_n, refm.E11_pin13_TENS_BO_n, refm.E10_pin3_OT,
        refm.E12_pin10_LOAD_n, refm.F11_pin6_GMCKLD, r_tu, r_tt,
        refm.E10_pin2_D10_pin1, r_su, r_st, r_sh, refm.F11_pin12_STROBE,
        refm.F10_pin13_SEGA, refm.F10_pin12_SEGB, refm.F10_pin11_SEGC,
        refm.F10_pin10_SEGD, refm.F10_pin9_SEGE, refm.F10_pin15_SEGF,
        refm.F10_pin14_SEGG, refm.L10_pin3_ROW_n, refm.K10_pin4_RIGHTCOL,
        refm.K11_pin10_LEFTCOL, refm.J10_pin8_SEGWIND_n, refm.J10_pin11_SCRVID_n,
        refm.C12_pin6_D8_pin2, refm.C9_pin12_F11_pin13, refm.D10_pin5_F10_pin7,
        refm.C10_pin5_F10_pin1, refm.B10_pin5_F10_pin2, refm.A10_pin5_F10_pin6,
        refm.BLANK_OT_y_D8_pin5, refm.D8_pin3_D8_pin4, refm.D8_pin6_D8_pin9,
        refm.D8_pin8_F10_pin5, refm.D9_pin8_BI_INV_a, refm.BI_INV_y_F10_pin4,
        refm.K10_pin13_H11_pin3, refm.K10_pin10_J10_pin1, refm.K10_pin1_J10_pin10,
        refm.L10_pin6_K11_pin11, refm.H11_pin6_J11_pin5, refm.H10_pin6_J11_pin1,
        refm.H10_pin8_J11_pin3, refm.H11_pin8_J11_pin6, refm.H10_pin12_J11_pin2,
        refm.J10_pin3_J11_pin4, refm.J11_pin8_J10_pin13, refm.L9_pin6_L10_pin13,
        refm.L10_pin11_K11_pin13, refm.K11_pin12_J10_pin12};

    reg compare = 0;
    integer errors = 0, compared = 0, fails = 0;
    always @(posedge clk) if (cen_xtal) begin
        if (!compare && v == 9'd10) compare <= 1;
        if (compare) begin
            compared = compared + 1;
            if (d_all !== r_all) begin
                errors = errors + 1;
                if (errors <= 5)
                    $display("FAIL compare at %0t h=%0d v=%0d: module %h, reference %h",
                             $time, h, v, d_all, r_all);
            end
        end
    end

    task check(input cond, input [8*72-1:0] what);
        if (!cond) begin
            fails = fails + 1;
            $display("FAIL behaviour: %0s (at %0t, h=%0d v=%0d)", what, $time, h, v);
        end
    endtask

    // the time and score as decimal numbers (dut0)
    function integer bcd(input [3:0] a, input [3:0] b, input [3:0] c);
        bcd = a * 100 + b * 10 + c;
    endfunction
    wire integer time0 = bcd({3'b000, d_hund}, t0t, t0u);
    wire integer time1 = bcd({3'b000, o_hund}, t1t, t1u);
    wire integer score0 = bcd(s0h, s0t, s0u);

    // continuous checks on dut0
    integer bad_px = 0;
    integer gm_pulses = 0, bad_mux = 0, bad_blank = 0, bad_win = 0, time_shown = 0, score_shown = 0;
    reg was_gm = 0;
    reg [3:0] want;
    reg [2:0] sl;
    always @(posedge clk) if (compare) begin
        if (d_gm && !was_gm) gm_pulses = gm_pulses + 1;
        was_gm = d_gm;
    end
    always @(posedge clk) if (compare && pxl_cen) begin
        sl = {v_hi[3], v_hi[1], v_hi[0]};
        case (sl)
            3'd1: want = t0u;  3'd2: want = t0t;  3'd3: want = {3'b000, d_hund};
            3'd5: want = s0u;  3'd6: want = s0t;  3'd7: want = s0h;
            default: want = 4'd15;
        endcase
        if (!d_strobe && dut0.code !== want) bad_mux = bad_mux + 1;
        if (d_strobe && dut0.code !== 4'd0) bad_mux = bad_mux + 1;
        // leading zeros: tens and hundreds (32(V) high) blanked when zero
        // while the score (128(V) high) or the time (low) is below 100
        if (!d_strobe && v_hi[1] && dut0.code == 4'd0 && dgsty && v_lo[3]) begin
            if (v_hi[3] && s0h == 0 && s0t <= 9 && dut0.C12_q == 0 && d_seg != 0)
                bad_blank = bad_blank + 1;
            if (!v_hi[3] && d_ot && d_seg != 0) bad_blank = bad_blank + 1;
        end
        if ((!dut1.J10_pin11_SCRVID_n || !d_scr) && (h < 9'd128 || h > 9'd143 || !v_lo[3]))
            bad_win = bad_win + 1;
        // each pixel of a digit from its segments a-g (d_seg[6:0]): strokes
        // two pixels thick and solid, rows a 0-1, g 6-7, d 14-15 of the 16,
        // columns right (b, c) 0-1, left (f, e) 6-7 of the 8 lines
        if (h >= 9'd128 && h <= 9'd143) begin
            if (!d_scr !== ((d_seg[6] && h[3:1] == 3'd0) || (d_seg[0] && h[3:1] == 3'd3)
                         || (d_seg[3] && h[3:1] == 3'd7)
                         || (v_lo[2:1] == 2'd0 && (h[3] ? d_seg[4] : d_seg[5]))
                         || (v_lo[2:1] == 2'd3 && (h[3] ? d_seg[2] : d_seg[1])))) bad_px = bad_px + 1;
        end
        if (!d_scr && !v_hi[3]) time_shown = time_shown + 1;
        if (!d_scr &&  v_hi[3]) score_shown = score_shown + 1;
    end

    task next_frame;
        begin
            @(posedge clk); while (!(pxl_cen && v == 9'd261 && h == 9'd301)) @(posedge clk);
            #1;
        end
    endtask
    task wait_lines(input integer n);
        integer i;
        for (i = 0; i < n; i = i + 1) begin
            @(posedge clk); while (!(pxl_cen && h == 9'd300)) @(posedge clk);
        end
    endtask

    integer prev, k, steps;
    initial begin
        next_frame;
        // ---- the time: load 120 on TILT
        tilt = 1; wait_lines(2); tilt = 0; wait_lines(2);
        check(time0 == 120 && time1 == 120, "TILT loads the time: 120");
        check(d_ot == 0, "OT low at 120");
        // count down one per line; follow it
        cnt_en = 1;
        prev = time0; steps = 0;
        for (k = 0; k < 125; k = k + 1) begin
            wait_lines(1);
            steps = steps + 1;
            if (prev == 0) begin
                check(time0 == 119, "past 000: reload (then the GTCNT rise counts: 119)");
            end else begin
                check(time0 == prev - 1, "the time counts down one per GTCNT pulse");
            end
            check(t0u[0] == dut0.D11_pin3_2_6_7[0], "V = units QA");
            check(d_ot == (time0 < 100), "OT high below 100");
            if (prev == 100) check(time1 == 119, "GLITCH_LOAD = 1: reload at 100 -> 099");
            prev = time0;
        end
        cnt_en = 0;
        $display("time after %0d pulses: dut0 %0d, dut1 %0d; GMCKLD pulses %0d", steps, time0, time1, gm_pulses);
        check(gm_pulses == 1, "TP105: GMCKLD pulses once, at game end");

        // ---- the score
        tltstr = 1; wait_lines(1); tltstr = 0; start_n = 0; wait_lines(1); start_n = 1;
        check(score0 == 0, "TLT STR clears the score");
        check(dut0.C12_pin6_D8_pin2 == 1, "TP108: C12b /Q high below 100");
        scr_en = 1;
        prev = 0;
        for (k = 0; k < 130; k = k + 1) begin
            wait_lines(1);
            check(score0 == (prev + 1) % 1000, "the score counts one per GTSCR pulse (BCD)");
            check(s0u[3] == dut0.C11_pin12_9_8_11[3], "Z = units QD");
            check(dut0.C12_pin6_D8_pin2 == (score0 < 100), "TP108: C12b /Q low from 100");
            prev = score0;
        end
        scr_en = 0;
        check(s0h == 4'd1, "SA-SD: hundreds digit 1 at 130");
        start_n = 0; wait_lines(1); start_n = 1;
        check(dut0.C12_pin6_D8_pin2 == 1, "/START sets C12b's /Q back");
        // ---- random inputs for the comparison
        cnt_en = 1; scr_en = 1; dgsty = 0;
        next_frame; dgsty = 1; igntn = 1;
        next_frame; igntn = 0; tilt = 1; wait_lines(3); tilt = 0;
        next_frame; next_frame; next_frame;

        check(bad_mux == 0, "the multiplexer: time below 128(V), score above, blank at 0 and 4");
        check(bad_blank == 0, "TP97: leading zeros blanked below 100");
        check(bad_win == 0, "the output window: /SCRVID only on H 128-143 with 8(V) high");
        check(bad_px == 0, "digits drawn with solid two-pixel strokes (U6)");
        check(time_shown > 0, "the time half is drawn");
        check(score_shown > 0, "the score half is drawn");
        check(compared > 1000000, "enough half pixels compared");
        $display("mux %0d, blank %0d, window %0d bad; video pixels: time %0d, score %0d", bad_mux, bad_blank, bad_win, time_shown, score_shown);
        $display("compared %0d half pixels, %0d mismatches; %0d behaviour failures",
                 compared, errors, fails);
        if (errors == 0 && fails == 0) $display("PASS tb_sheet_07");
        $finish;
    end
endmodule
