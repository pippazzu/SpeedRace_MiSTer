// Sheet 4 (R car horizontal position): wheels_rcar_h against the pin-wired
// reference generated from docs/trace/SHEET_04.net, and what the sheet
// does.
// sources: rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_rcar_h.v tests/sheet_04_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_04
//
// Sheet 1's module (wheels_timing) makes CLK, the H and V counts and the
// V resets at the core's own rate and feeds both the module and the
// reference. The other inputs (TR, CRY 1-3 and the input printed CRY 4)
// come from this file and change two clk cycles after a cen_xtal, away
// from the CLK edges on which F5 samples TR.
//
// The reference has no diodes: its sixteen column wires are inputs. This
// file drives them from the reference's own row wires by the diode table
// of the trace, typed again here (not taken from the module).
//
// 1. Comparison. On every cen_xtal (each settled half pixel) 40 wires of
//    module and reference are compared (every gate and flip-flop output,
//    C4, F5 and H5) and the sixteen columns, from line 10 of the first
//    frame to the end.
// 2. Behaviour, on the module, against the trace and the probe notes:
//    - the counter F5/H5/E5a as the trace reads it: after each load
//      (H11.12 low, TP69) it holds 56 + 2 x E5b + TR and counts one per
//      CLK to 511, so its period is 456 - 2 x E5b - TR clocks. This file
//      keeps that count itself and checks LOAD, the five column strobes
//      R3 R5 R8 R9 R12 (low while count bits 8-5 equal the number) and
//      RCAR on every CLK;
//    - TP69, "dark vertical line moving horizontally with the R cars": with
//      TR high the load falls on the same pixel of every line from line 3
//      on, and moves by 2 pixels per load made while E5b is set;
//    - E5b (TP68) set by /V RST, cleared on line 3 (1(V) and 2(V));
//    - C4 counts frames: D2 = QA, D3 = not (QA and QB) (TP64), D1 = not D3,
//      D4 = QC; C = D3 xor 1(H) on every pixel (TP65);
//    - the picture of each matrix row across the line (TP70-TP73), two
//      pixels per column, rows 1 and 2 only on the pixels where C is high
//      (TP70, TP71 "serrated"), and no picture when no row is selected.
`timescale 1ns/1ps

module tb_sheet_04;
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
    reg tr = 1, cry1 = 0, cry2 = 0, cry3 = 0, cry4in = 0;
    reg [3:0] want_in = 4'b0000;      // CRY4IN CRY3 CRY2 CRY1, set by the script
    reg want_tr = 1;
    reg random_in = 0;
    reg cen_d1 = 0, cen_d2 = 0;
    reg [15:0] lfsr = 16'hACE1;
    always @(posedge clk) begin
        cen_d1 <= cen_xtal;
        cen_d2 <= cen_d1;
        if (cen_d2) begin
            lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
            if (random_in) begin
                if (lfsr[5:0] == 6'd7) case (lfsr[9:7])
                    3'd0, 3'd5: tr <= ~tr;
                    3'd1: cry1 <= ~cry1;
                    3'd2, 3'd6: cry2 <= ~cry2;
                    3'd3, 3'd7: cry3 <= ~cry3;
                    3'd4: cry4in <= ~cry4in;
                endcase
            end else begin
                {cry4in, cry3, cry2, cry1} <= want_in;
                tr <= want_tr;
            end
        end
    end

    // ---- module ------------------------------------------------------------------
    wire [3:0] d_c4, d_f5, d_h5;
    wire [15:0] d_e;
    wire d_d3, d_d1, d_c, d_x2, d_x3, d_x2n, d_x3n, d_cry4, d_cry5, d_cry6,
         d_load_n, d_r3, d_r5, d_r8, d_r9, d_r12, d_row1, d_row2, d_row3,
         d_row4, d_rcar;
    wheels_rcar_h dut(
        .clk(clk),.C3_pin5_CLK(CLK),.K2_pin6_VRST(vrst),.K2_pin5_VRST_n(vrst_n),
        .M8_pin12_1H(h_lo[0]),.L7_pin12_1V(v_lo[0]),.L7_pin9_2V(v_lo[1]),
        .NET_TR(tr),.A5_pin15_CRY1(cry1),.A6_pin15_CRY2(cry2),.A7_pin15_CRY3(cry3),
        .NET_CRY4IN(cry4in),
        .C4_pin12_9_8_11(d_c4),.B4_pin8_D3(d_d3),.E4_pin6_D1(d_d1),
        .D4_pin8_C(d_c),.D4_pin11_CRY2X4(d_x2),.D4_pin3_CRY3X4(d_x3),
        .D6_pin8_CRY2X4_n(d_x2n),.D6_pin6_CRY3X4_n(d_x3n),
        .F5_pin15_CRY4(d_cry4),.H5_pin15_CRY5(d_cry5),.E5_pin3_CRY6(d_cry6),
        .H11_pin12_LOAD_n(d_load_n),.F5_pin14_13_12_11(d_f5),
        .H5_pin14_13_12_11(d_h5),.H6_pin4_R3(d_r3),.H6_pin6_R5(d_r5),
        .H6_pin9_R8(d_r8),.H6_pin10_R9(d_r9),.H6_pin14_R12(d_r12),
        .E6_pin6_ROW1_n(d_row1),.E6_pin8_ROW2_n(d_row2),
        .D7_pin11_ROW3_n(d_row3),.D7_pin8_ROW4_n(d_row4),.F6_E(d_e),
        .F6_pin10_RCAR(d_rcar));

    // ---- reference -------------------------------------------------------------
    reg observe = 0;
    wire q1, q2, q3, q4;              // the reference's rows
    // the diode table of the trace: row 1 and row 2 E2 E3 E4 E11 E12 E13
    // E14; row 3 E3 E7 E8 E9 E10 E12; row 4 E0-E7 E10-E13; E15 none
    wire [15:0] re;
    assign re[0]  = q4;                  assign re[1]  = q4;
    assign re[2]  = q1 & q2 & q4;        assign re[3]  = q1 & q2 & q3 & q4;
    assign re[4]  = q1 & q2 & q4;        assign re[5]  = q4;
    assign re[6]  = q4;                  assign re[7]  = q3 & q4;
    assign re[8]  = q3;                  assign re[9]  = q3;
    assign re[10] = q3 & q4;             assign re[11] = q1 & q2 & q4;
    assign re[12] = q1 & q2 & q3 & q4;   assign re[13] = q1 & q2 & q4;
    assign re[14] = q1 & q2;             assign re[15] = 1'b1;
    wire [3:0] r_c4, r_f5, r_h5;
    sheet_04_reference refm(
        .observe(observe),.K2_pin6_VRST(vrst),.M8_pin12_1H(h_lo[0]),
        .A5_pin15_CRY1(cry1),.A6_pin15_CRY2(cry2),.A7_pin15_CRY3(cry3),.NET_CRY4IN(cry4in),
        .K2_pin5_VRST_n(vrst_n),.L7_pin9_2V(v_lo[1]),.L7_pin12_1V(v_lo[0]),
        .C3_pin5_CLK(CLK),.NET_TR(tr),
        .RBL_E0_D_R4_E0_F6_pin8(re[0]),.RBL_E1_D_R4_E1_F6_pin7(re[1]),
        .RBL_E2_D_R1_E2_D_R2_E2_D_R4_E2_F6_pin6(re[2]),
        .RBL_E3_D_R1_E3_D_R2_E3_D_R3_E3_D_R4_E3_F6_pin5(re[3]),
        .RBL_E4_D_R1_E4_D_R2_E4_D_R4_E4_F6_pin4(re[4]),
        .RBL_E5_D_R4_E5_F6_pin3(re[5]),.RBL_E6_D_R4_E6_F6_pin2(re[6]),
        .RBL_E7_D_R3_E7_D_R4_E7_F6_pin1(re[7]),.RBR_E8_D_R3_E8_F6_pin23(re[8]),
        .RBR_E9_D_R3_E9_F6_pin22(re[9]),
        .RBR_E10_D_R3_E10_D_R4_E10_F6_pin21(re[10]),
        .RBR_E11_D_R1_E11_D_R2_E11_D_R4_E11_F6_pin20(re[11]),
        .RBR_E12_D_R1_E12_D_R2_E12_D_R3_E12_D_R4_E12_F6_pin19(re[12]),
        .RBR_E13_D_R1_E13_D_R2_E13_D_R4_E13_F6_pin18(re[13]),
        .RBR_E14_D_R1_E14_D_R2_E14_F6_pin17(re[14]),.RBR_E15_F6_pin16(re[15]),
        .C4_pin12_9_8_11(r_c4),.B4_pin8_D3(),.E4_pin6_D1(),.D4_pin8_C(),
        .D4_pin11_CRY2X4(),.D4_pin3_CRY3X4(),.D6_pin8_CRY2X4_n(),
        .D6_pin6_CRY3X4_n(),.F5_pin15_CRY4(),.H5_pin15_CRY5(),.E5_pin3_CRY6(),
        .H11_pin12_LOAD_n(),.F5_pin14_13_12_11(r_f5),.H5_pin14_13_12_11(r_h5),
        .H6_pin4_R3(),.H6_pin6_R5(),.H6_pin9_R8(),.H6_pin10_R9(),
        .H6_pin14_R12(),.E6_pin6_ROW1_n(q1),.E6_pin8_ROW2_n(q2),
        .D7_pin11_ROW3_n(q3),.D7_pin8_ROW4_n(q4),.F6_pin10_RCAR());

    initial begin
        #3 observe = 1;               // power-up state: every cell's INIT, = the module's
    end

    // C4's QD and F5's QA have no wire on the drawing: the reference's bus
    // leaves those bits open and the pins are on their own wires.
    wire [39:0] d_all = {
        d_c4, d_d3, d_d1, d_c, d_x2, d_x3, d_x2n, d_x3n, d_cry4, d_cry5,
        d_cry6, d_load_n, d_f5, d_h5, d_r3, d_r5, d_r8, d_r9, d_r12,
        d_row1, d_row2, d_row3, d_row4, d_rcar,
        dut.D6_pin10_E6_pin4, dut.L3_pin8_E5_pin10, dut.E5_pin5_F5_pin4,
        dut.E5_pin2_NC, dut.E5_pin6_NC, dut.C4_pin11_NC, dut.F5_pin14_NC};
    wire [39:0] r_all = {
        refm.C4_pin11_NC, r_c4[2:0], refm.B4_pin8_D3, refm.E4_pin6_D1,
        refm.D4_pin8_C, refm.D4_pin11_CRY2X4, refm.D4_pin3_CRY3X4,
        refm.D6_pin8_CRY2X4_n, refm.D6_pin6_CRY3X4_n, refm.F5_pin15_CRY4,
        refm.H5_pin15_CRY5, refm.E5_pin3_CRY6, refm.H11_pin12_LOAD_n,
        r_f5[3:1], refm.F5_pin14_NC, r_h5, refm.H6_pin4_R3, refm.H6_pin6_R5,
        refm.H6_pin9_R8, refm.H6_pin10_R9, refm.H6_pin14_R12, q1, q2, q3, q4,
        refm.F6_pin10_RCAR,
        refm.D6_pin10_E6_pin4, refm.L3_pin8_E5_pin10, refm.E5_pin5_F5_pin4,
        refm.E5_pin2_NC, refm.E5_pin6_NC, refm.C4_pin11_NC, refm.F5_pin14_NC};

    reg compare = 0;
    integer errors = 0, compared = 0, fails = 0;
    always @(posedge clk) if (cen_xtal) begin
        if (!compare && v == 9'd10) compare <= 1;
        if (compare) begin
            compared = compared + 1;
            if (d_all !== r_all || d_e !== re) begin
                errors = errors + 1;
                if (errors <= 5)
                    $display("FAIL compare at %0t h=%0d v=%0d: module %h %h, reference %h %h",
                             $time, h, v, d_all, d_e, r_all, re);
            end
        end
    end

    task check(input cond, input [8*72-1:0] what);
        if (!cond) begin
            fails = fails + 1;
            $display("FAIL behaviour: %0s (at %0t, h=%0d v=%0d)", what, $time, h, v);
        end
    endtask

    // ---- the counter as the trace reads it, kept by this file ---------------
    // Sampled on each rising edge of CLK, before the chips act on it.
    function row_has(input integer row, input integer col);
        reg [15:0] t;
        begin
            case (row)
                1, 2: t = 16'b0111_1000_0001_1100;   // E2-E4, E11-E14
                3:    t = 16'b0001_0111_1000_1000;   // E3, E7-E10, E12
                default: t = 16'b0011_1100_1111_1111; // E0-E7, E10-E13
            endcase
            row_has = t[col];
        end
    endfunction
    reg synced = 0;
    // the picture across 32 pixels, from where the count's low five bits
    // are 0 (taken in the block below, before the count moves on)
    reg [31:0] pic;
    reg [31:0] cpic;                  // C on the same pixels
    reg pic_go = 0, pic_on = 0;
    integer pic_n = 0;
    reg [8:0] cnt = 0;
    integer since = 0, bad_cnt = 0, bad_pic = 0, bad_c = 0;
    integer n453 = 0, n454 = 0, n455 = 0, n456 = 0, loads_b = 0;
    integer k, row;
    reg x2, x3, w_want;
    always @(posedge CLK) begin
        if (synced) begin
            if (d_load_n !== (cnt != 9'd511)) bad_cnt = bad_cnt + 1;
            if (d_r3 !== (cnt[8:5] != 4'd3) || d_r5 !== (cnt[8:5] != 4'd5) ||
                d_r8 !== (cnt[8:5] != 4'd8) || d_r9 !== (cnt[8:5] != 4'd9) ||
                d_r12 !== (cnt[8:5] != 4'd12)) bad_cnt = bad_cnt + 1;
            // the picture: the selected row's diode at column cnt[4:1]
            x2 = cry2 ^ cry4in; x3 = cry3 ^ cry4in;
            w_want = 0;
            if (d_c && !cry1 && !x2 && !x3) w_want = w_want | row_has(1, cnt[4:1]);
            if (d_c && x2 && !x3)           w_want = w_want | row_has(2, cnt[4:1]);
            if (!x2 && x3)                  w_want = w_want | row_has(3, cnt[4:1]);
            if (x2 && x3)                   w_want = w_want | row_has(4, cnt[4:1]);
            if (d_rcar !== w_want) bad_pic = bad_pic + 1;
            if (pic_go && cnt[4:0] == 5'd0 && cnt[8:5] == 4'd6) begin
                pic_on = 1; pic_n = 0; pic_go = 0;
            end
            if (pic_on) begin
                pic[pic_n] = d_rcar; cpic[pic_n] = d_c;
                pic_n = pic_n + 1;
                if (pic_n == 32) pic_on = 0;
            end
        end
        since = since + 1;
        if (!d_load_n) begin
            if (synced) begin
                if (since == 453) n453 = n453 + 1;
                else if (since == 454) n454 = n454 + 1;
                else if (since == 455) n455 = n455 + 1;
                else if (since == 456) n456 = n456 + 1;
                if (dut.E5_pin5_F5_pin4) loads_b = loads_b + 1;
            end
            cnt = 9'd56 + {dut.E5_pin5_F5_pin4, 1'b0} + tr;   // 56 + 2 E5b + TR
            synced = compare;
            since = 0;
        end else begin
            cnt = cnt + 9'd1;
        end
    end
    // No short strobe: on every clk (not only on CLK edges), each of the
    // five column strobes, once low, stays low for a whole column, 32 CLK
    // periods = 256 clk. Before 23 November 2026 E5a toggled one clk after
    // H5 left 1111, so H6 gave R9 for one clk at every load (an R car drawn
    // as a one-pixel line); the checks on CLK edges above did
    // not see it.
    reg [4:0] strb_d = 5'b11111;
    integer strb_len [0:4];
    integer short_strb = 0, si;
    initial for (si = 0; si < 5; si = si + 1) strb_len[si] = 0;
    wire [4:0] strb = {d_r12, d_r9, d_r8, d_r5, d_r3};
    always @(posedge clk) if (compare) begin
        for (si = 0; si < 5; si = si + 1) begin
            if (!strb[si]) strb_len[si] = strb_len[si] + 1;
            else begin
                if (!strb_d[si] && strb_len[si] < 256) short_strb = short_strb + 1;
                strb_len[si] = 0;
            end
        end
        strb_d <= strb;
    end
    // C = D3 xor 1(H) on every pixel (TP65)
    always @(posedge clk) if (pxl_cen && compare)
        if (d_c !== (d_d3 ^ h_lo[0])) bad_c = bad_c + 1;

    // ---- per-line bookkeeping, at H count 300 (module) -------------------------
    reg [261:0] e5b_hi, vrst_lo, f_e5b, f_vrst;
    integer load_h [0:261];
    integer f_load_h [0:261];
    integer frame = 0, i;
    // the H count of the first load in each line
    reg loaded_line = 0;
    always @(posedge CLK) begin
        if (h == 9'd0) loaded_line = 0;
        if (!d_load_n && !loaded_line) begin
            load_h[v] = h;
            loaded_line = 1;
        end
    end
    always @(posedge clk) if (pxl_cen && h == 9'd300) begin
        e5b_hi[v]  = dut.E5_pin5_F5_pin4;
        vrst_lo[v] = ~vrst_n;
        if (v == 9'd261) begin
            f_e5b = e5b_hi; f_vrst = vrst_lo;
            for (i = 0; i < 262; i = i + 1) f_load_h[i] = load_h[i];
            frame = frame + 1;
        end
    end


    function integer count_set(input [261:0] m);
        integer j;
        begin
            count_set = 0;
            for (j = 0; j < 262; j = j + 1) if (m[j]) count_set = count_set + 1;
        end
    endfunction

    task next_frame;
        begin
            @(posedge clk); while (!(pxl_cen && v == 9'd261 && h == 9'd301)) @(posedge clk);
            #1;
        end
    endtask
    task take_pic;
        begin
            #200; pic_go = 1;
            @(posedge clk); while (pic_go || pic_on) @(posedge clk);
        end
    endtask

    reg [3:0] c4_prev;
    integer shift, p100;
    initial begin
        next_frame;
        next_frame;
        // ---- E5b (TP68): set by /V RST, cleared on line 3
            for (i = 261; i >= 0; i = i - 1) if (f_vrst[i]) k = i;
        $display("E5b high on lines: 261=%b 0=%b 1=%b 2=%b 3=%b; /V RST low on line %0d (%0d lines)",
                 f_e5b[261], f_e5b[0], f_e5b[1], f_e5b[2], f_e5b[3], k, count_set(f_vrst));
        check(f_e5b[0] && f_e5b[1] && f_e5b[2] && !f_e5b[3], "E5b set at the frame start, cleared on line 3");
        for (i = 4; i < 261; i = i + 1)
            if (f_e5b[i]) check(0, "E5b low from line 3 to the V RST line");

        // ---- TP69 with TR high: the load on the same pixel of every line
        //      from line 3, and moved by 2 per load made with E5b set
        want_tr = 1; want_in = 4'b0110;
        next_frame;
        p100 = f_load_h[100];
        k = loads_b;
        next_frame;
        for (i = 3; i < 261; i = i + 1)
            if (f_load_h[i] != f_load_h[100]) check(0, "TP69: load on the same pixel of each line (TR high)");
        shift = f_load_h[100] - p100;
        $display("TR high: load at H %0d on line 100; moved %0d pixels in a frame, %0d loads with E5b set",
                 f_load_h[100], shift, loads_b - k);
        check(shift == -2 * (loads_b - k) || shift == 455 - 2 * (loads_b - k),
              "TP69: the load moves 2 pixels per load made with E5b set");
        check(n455 > 400 && n453 > 0 && n456 == 0 && n454 == 0, "periods 455 and 453 only while TR is high");

        // ---- TR low: period 456 (454 with E5b)
        want_tr = 0;
        next_frame; next_frame;
        $display("periods so far: 453 x%0d, 454 x%0d, 455 x%0d, 456 x%0d", n453, n454, n455, n456);
        check(n456 > 200 && n454 > 0, "TR low: periods 456 and 454");
        want_tr = 1;

        // ---- the picture of each row (TP70-TP73)
        //      CRY4IN CRY3 CRY2 CRY1
        for (row = 0; row < 6; row = row + 1) begin
            want_in = row == 0 ? 4'b0000 :    // row 1 (X2 = X3 = 0, CRY1 low)
                      row == 1 ? 4'b0010 :    // row 2 (X2 = 1, X3 = 0)
                      row == 2 ? 4'b0100 :    // row 3 (X2 = 0, X3 = 1)
                      row == 3 ? 4'b0110 :    // row 4 (X2 = X3 = 1)
                      row == 4 ? 4'b1110 :    // CRY4IN inverts: X2 = X3 = 0 -> row 1
                                 4'b0001;     // CRY1 high, X2 = X3 = 0: no row
            take_pic;
            $display("inputs CRY4IN CRY3 CRY2 CRY1 = %b: RCAR over 32 pixels %b (C %b)",
                     want_in, pic, cpic);
            for (i = 0; i < 32; i = i + 1) begin
                case (row)
                    0, 1, 4: check(pic[i] == (row_has(1, i / 2) & cpic[i]),
                                   "rows 1 and 2: wheel columns, only where C is high");
                    2: check(pic[i] == row_has(3, i / 2), "row 3: E3 E7-E10 E12, two pixels each");
                    3: check(pic[i] == row_has(4, i / 2), "row 4: E0-E7 E10-E13, two pixels each");
                    5: check(pic[i] == 0, "no row selected: no picture");
                endcase
            end
            if (row == 0 || row == 1)
                check(cpic == 32'h5555_5555 || cpic == 32'hAAAA_AAAA, "C alternates each pixel (TP70, TP71 serrated)");
        end

        // ---- C4 counts frames: D2 = QA, D3, D1, D4 = QC
        next_frame;
        c4_prev = d_c4;
        for (k = 0; k < 8; k = k + 1) begin
            next_frame;
            check(d_c4 == c4_prev + 4'd1, "C4 adds one each frame");
            check(d_d3 == ~(d_c4[0] & d_c4[1]) && d_d1 == ~d_d3, "D3 = not (QA and QB), D1 = not D3");
            c4_prev = d_c4;
        end

        // ---- random inputs for the comparison
        random_in = 1;
        next_frame; next_frame; next_frame;
        random_in = 0;

        check(bad_cnt == 0, "LOAD and the column strobes follow the count of the trace");
        check(short_strb == 0, "no column strobe shorter than a column, on every clk");
        check(bad_pic == 0, "RCAR follows the selected row and column on every CLK");
        check(bad_c == 0, "C = D3 xor 1(H) on every pixel");
        check(compared > 1000000, "enough half pixels compared");
        $display("counter checks: %0d bad; picture checks: %0d bad; C: %0d bad",
                 bad_cnt, bad_pic, bad_c);
        $display("compared %0d half pixels over %0d frames, %0d mismatches; %0d behaviour failures",
                 compared, frame, errors, fails);
        if (errors == 0 && fails == 0) $display("PASS tb_sheet_04");
        $finish;
    end
endmodule
