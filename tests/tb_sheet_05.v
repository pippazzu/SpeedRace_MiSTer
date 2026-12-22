// Sheet 5 (R car program): wheels_rcar_prog against the pin-wired reference
// generated from docs/trace/SHEET_05.net, and what the sheet does.
// sources: rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_rcar_prog.v tests/sheet_05_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_05
//
// Sheet 1's module (wheels_timing) makes /H SYNC and H RST at the core's
// rate. The other inputs come from this file: CRY 4/5/6 high for the whole
// of line 100 (so K5 fires M11 once a frame, during H RST), the five column
// strobes R5 R9 R12 R8 R3 low for 32 pixels on their own lines (line mod 5)
// twice a line: once over the sync pulse (h 20-51, which loads the latch)
// and once on the picture (h 200-231), and the score inputs ADCR1/ADCR2.
// M11's time is shortened to 3 000 pixels (M11_PX) so that the program
// counter steps once a frame; the drawn parts give about 0.1 s (module
// header). The comparison does not depend on it: the reference's pin 6 is
// driven from the module's stand-in (1 above 2/3, z below).
//
// The reference has no diodes: its five row wires are inputs, driven here
// from the reference's own L11 outputs by the diode table of the trace,
// typed again here. Its counter, 555 and latches start in the module's
// power-up state.
//
// 1. Comparison. On every cen_xtal (each settled half pixel) every gate,
//    latch and counter wire, the five rows and the sixteen L11 outputs.
// 2. Behaviour, on the module:
//    - M11 (TP76) rises when K5 (TP75) falls and stays high M11_PX pixels;
//      M12 adds one at its fall; ODD is M12's QA (TP77);
//    - the program lines at each count, against the probe notes: K11.2
//      (TP78) high at 6, 11, 13; row 4 (TP79) low at 1 2 4 5 7 9 10 12 14;
//      K11.4 (TP80) high at 1 3 5 6 11 13; row 2 (TP81, printed 61) low at
//      0 2 8 15; row 1 (group 5's line) high except at 2 9 11 (TP90);
//    - with ADCR1 low (score 200) group 2's line is always high (TP85
//      "remains inside"), with ADCR2 low (300) group 4's (TP88);
//    - a latch changes only while HSYNC and its strobe are both high; each
//      RCR output is high exactly where a strobe and its latch are both
//      high (RCR59 = groups 1, 2; RCR812 = groups 3, 4; RCR3 = group 5).
`timescale 1ns/1ps

module tb_sheet_05;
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
    reg adcr1 = 1, adcr2 = 1;
    wire cry = (v == 9'd100);
    wire win = (h >= 9'd20 && h < 9'd52) || (h >= 9'd200 && h < 9'd232);
    reg [2:0] vmod5 = 0;
    always @(posedge clk) if (pxl_cen && h == 9'd0) vmod5 <= v % 5;
    // strobes active low: group 1 (R5) on lines mod 5 = 0, R9 1, R12 2, R8 3, R3 4
    wire r5  = ~(win && vmod5 == 3'd0);
    wire r9  = ~(win && vmod5 == 3'd1);
    wire r12 = ~(win && vmod5 == 3'd2);
    wire r8  = ~(win && vmod5 == 3'd3);
    wire r3  = ~(win && vmod5 == 3'd4);

    // ---- module ------------------------------------------------------------------
    localparam [19:0] PX = 20'd3000;
    wire [3:0] d_m12;
    wire [15:0] d_y;
    wire d_m11, d_k5, d_hs, d_rcr59, d_rcr812, d_rcr3, d_20, d_p1, d_p2, d_p3,
         d_p4, d_p5, d_pin6;
    wheels_rcar_prog #(.M11_PX(PX)) dut(
        .clk(clk),.pxl_cen(pxl_cen),.K7_pin6_HRST(hrst),.M5_pin8_HSYNC_n(hsync_n),
        .F5_pin15_CRY4(cry),.H5_pin15_CRY5(cry),.E5_pin3_CRY6(cry),
        .H6_pin6_R5(r5),.H6_pin10_R9(r9),.H6_pin14_R12(r12),.H6_pin9_R8(r8),
        .H6_pin4_R3(r3),.C12_pin2_ADCR1(adcr1),.E12_pin4_ADCR2(adcr2),
        .M12_pin12_9_8_11(d_m12),.M11_pin3_M12_pin14(d_m11),
        .K5_pin6_M11_pin2(d_k5),.J7_pin10_HSYNC(d_hs),.K8_pin6_RCR59(d_rcr59),
        .H8_pin6_RCR812(d_rcr812),.H3_pin1_RCR3(d_rcr3),.J9_pin6_20(d_20),
        .L11_Y(d_y),
        .RB_P1_D_P1_Y2_D_P1_Y9_D_P1_Y11_J9_pin3(d_p1),
        .RB_P2_D_P2_Y0_D_P2_Y2_D_P2_Y8_D_P2_Y15_H12_pin13(d_p2),
        .RB_P3_D_P3_Y1_D_P3_Y3_D_P3_Y5_D_P3_Y6_D_P3_Y11_D_P3_Y13_K11_pin3(d_p3),
        .RB_P4_D_P4_Y1_D_P4_Y2_D_P4_Y4_D_P4_Y5_D_P4_Y7_D_P4_Y9_D_P4_Y10_D_P4_Y12_D_P4_Y14_H12_pin2(d_p4),
        .RB_P5_D_P5_Y6_D_P5_Y11_D_P5_Y13_K11_pin1(d_p5),.M11_PIN6_HIGH(d_pin6));

    // ---- reference -------------------------------------------------------------
    reg observe = 0;
    wire [15:0] ry;                   // the reference's L11 outputs
    wire [3:0] r_m12;
    // the diode table of the trace: row 1 Y2 Y9 Y11; row 2 Y0 Y2 Y8 Y15;
    // row 3 Y1 Y3 Y5 Y6 Y11 Y13; row 4 Y1 Y2 Y4 Y5 Y7 Y9 Y10 Y12 Y14;
    // row 5 Y6 Y11 Y13
    wire q1 = ry[2] & ry[9] & ry[11];
    wire q2 = ry[0] & ry[2] & ry[8] & ry[15];
    wire q3 = ry[1] & ry[3] & ry[5] & ry[6] & ry[11] & ry[13];
    wire q4 = ry[1] & ry[2] & ry[4] & ry[5] & ry[7] & ry[9] & ry[10] & ry[12] & ry[14];
    wire q5 = ry[6] & ry[11] & ry[13];
    wire m11_thr = d_pin6 ? 1'b1 : 1'bz;
    sheet_05_reference refm(
        .observe(observe),.K7_pin6_HRST(hrst),.F5_pin15_CRY4(cry),
        .E5_pin3_CRY6(cry),.H5_pin15_CRY5(cry),
        .R_M11_6_C_M11_6_D_M11_7_M11_pin6(m11_thr),.C_M11_5_M11_pin5(1'b1),
        .RB_P1_D_P1_Y2_D_P1_Y9_D_P1_Y11_J9_pin3(q1),
        .RB_P2_D_P2_Y0_D_P2_Y2_D_P2_Y8_D_P2_Y15_H12_pin13(q2),
        .RB_P3_D_P3_Y1_D_P3_Y3_D_P3_Y5_D_P3_Y6_D_P3_Y11_D_P3_Y13_K11_pin3(q3),
        .RB_P4_D_P4_Y1_D_P4_Y2_D_P4_Y4_D_P4_Y5_D_P4_Y7_D_P4_Y9_D_P4_Y10_D_P4_Y12_D_P4_Y14_H12_pin2(q4),
        .RB_P5_D_P5_Y6_D_P5_Y11_D_P5_Y13_K11_pin1(q5),
        .C12_pin2_ADCR1(adcr1),.E12_pin4_ADCR2(adcr2),.M5_pin8_HSYNC_n(hsync_n),
        .H6_pin6_R5(r5),.H6_pin10_R9(r9),.H6_pin14_R12(r12),.H6_pin9_R8(r8),
        .H6_pin4_R3(r3),
        .M12_pin12_9_8_11(r_m12),.L11_pin2_PC1_n(ry[1]),.L11_pin3_PC2_n(ry[2]),
        .L11_pin6_PC5_n(ry[5]),.L11_pin7_PC6_n(ry[6]),.L11_pin10_PC9_n(ry[9]),
        .L11_pin13_PC11_n(ry[11]),.L11_pin15_PC13_n(ry[13]),
        .J7_pin10_HSYNC(),.J7_pin2_STB5(),.F9_pin6_SET5_n(),.F8_pin8_LATCH5(),
        .J7_pin6_STB9(),.H9_pin12_SET9_n(),.J8_pin6_LATCH9(),.K8_pin6_RCR59(),
        .J7_pin8_STB12(),.K9_pin6_SET12_n(),.K8_pin8_LATCH12(),.J7_pin4_STB8(),
        .H9_pin6_SET8_n(),.H8_pin8_LATCH8(),.H8_pin6_RCR812(),.J7_pin12_STB3(),
        .J9_pin6_20(),.J8_pin11_LATCH3_n(),.H3_pin1_RCR3());
    assign ry[0]  = refm.L11_pin1_D_P2_Y0;
    assign ry[3]  = refm.L11_pin4_D_P3_Y3;
    assign ry[4]  = refm.L11_pin5_D_P4_Y4;
    assign ry[7]  = refm.L11_pin8_D_P4_Y7;
    assign ry[8]  = refm.L11_pin9_D_P2_Y8;
    assign ry[10] = refm.L11_pin11_D_P4_Y10;
    assign ry[12] = refm.L11_pin14_D_P4_Y12;
    assign ry[14] = refm.L11_pin16_D_P4_Y14;
    assign ry[15] = refm.L11_pin17_D_P2_Y15;

    // The reference's power-up state = the module's: M12 at 0, M11 low, the
    // latches with Q low (LATCH3_n high), settled by holding one wire 2 ns.
    initial begin
        #1;
        refm.m12.r = 4'd0;
        refm.m11.r = 1'b0;
        force refm.F8_pin8_LATCH5 = 1'b0;
        force refm.J8_pin6_LATCH9 = 1'b0;
        force refm.K8_pin8_LATCH12 = 1'b0;
        force refm.H8_pin8_LATCH8 = 1'b0;
        force refm.J8_pin11_LATCH3_n = 1'b1;
        #2;
        release refm.F8_pin8_LATCH5;
        release refm.J8_pin6_LATCH9;
        release refm.K8_pin8_LATCH12;
        release refm.H8_pin8_LATCH8;
        release refm.J8_pin11_LATCH3_n;
        observe = 1;
    end

    wire [65:0] d_all = {
        d_m12, d_m11, d_k5, d_hs, d_rcr59, d_rcr812, d_rcr3, d_20, d_y,
        d_p1, d_p2, d_p3, d_p4, d_p5,
        dut.J7_pin2_STB5, dut.F9_pin6_SET5_n, dut.F9_pin8_F8_pin13,
        dut.F8_pin3_K8_pin5, dut.F8_pin8_LATCH5, dut.F8_pin11_F8_pin10,
        dut.J7_pin6_STB9, dut.H9_pin12_SET9_n, dut.F9_pin12_F8_pin4,
        dut.J8_pin3_K8_pin4, dut.J8_pin6_LATCH9, dut.F8_pin6_J8_pin5,
        dut.J7_pin8_STB12, dut.K9_pin6_SET12_n, dut.K9_pin8_K8_pin13,
        dut.K8_pin3_H8_pin5, dut.K8_pin8_LATCH12, dut.K8_pin11_K8_pin10,
        dut.J7_pin4_STB8, dut.H9_pin6_SET8_n, dut.H9_pin8_H8_pin13,
        dut.H8_pin3_H8_pin4, dut.H8_pin8_LATCH8, dut.H8_pin11_H8_pin10,
        dut.J7_pin12_STB3, dut.J9_pin8_J8_pin13, dut.J8_pin11_LATCH3_n,
        dut.J8_pin8_J8_pin12, dut.K11_pin2_F9_pin3, dut.K11_pin4_K9_pin3,
        dut.H12_pin3_H9_pin2, dut.H12_pin11_H9_pin3, dut.M11_pin7_D_M11_7};
    wire [65:0] r_all = {
        r_m12, refm.M11_pin3_M12_pin14, refm.K5_pin6_M11_pin2,
        refm.J7_pin10_HSYNC, refm.K8_pin6_RCR59, refm.H8_pin6_RCR812,
        refm.H3_pin1_RCR3, refm.J9_pin6_20, ry, q1, q2, q3, q4, q5,
        refm.J7_pin2_STB5, refm.F9_pin6_SET5_n, refm.F9_pin8_F8_pin13,
        refm.F8_pin3_K8_pin5, refm.F8_pin8_LATCH5, refm.F8_pin11_F8_pin10,
        refm.J7_pin6_STB9, refm.H9_pin12_SET9_n, refm.F9_pin12_F8_pin4,
        refm.J8_pin3_K8_pin4, refm.J8_pin6_LATCH9, refm.F8_pin6_J8_pin5,
        refm.J7_pin8_STB12, refm.K9_pin6_SET12_n, refm.K9_pin8_K8_pin13,
        refm.K8_pin3_H8_pin5, refm.K8_pin8_LATCH12, refm.K8_pin11_K8_pin10,
        refm.J7_pin4_STB8, refm.H9_pin6_SET8_n, refm.H9_pin8_H8_pin13,
        refm.H8_pin3_H8_pin4, refm.H8_pin8_LATCH8, refm.H8_pin11_H8_pin10,
        refm.J7_pin12_STB3, refm.J9_pin8_J8_pin13, refm.J8_pin11_LATCH3_n,
        refm.J8_pin8_J8_pin12, refm.K11_pin2_F9_pin3, refm.K11_pin4_K9_pin3,
        refm.H12_pin3_H9_pin2, refm.H12_pin11_H9_pin3, refm.M11_pin7_D_M11_7};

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

    // ---- continuous checks on the module ----------------------------------
    wire q5_ = dut.F8_pin8_LATCH5, q9_ = dut.J8_pin6_LATCH9, q12_ = dut.K8_pin8_LATCH12,
         q8_ = dut.H8_pin8_LATCH8, q3_ = ~dut.J8_pin11_LATCH3_n;
    reg [4:0] was_q = 5'b00000;
    integer bad_latch = 0, bad_rcr = 0, bad_20 = 0;
    // the latches as they were one pixel before (followed from the start)
    always @(posedge clk) if (pxl_cen) was_q <= {q3_, q8_, q12_, q9_, q5_};
    always @(posedge clk) if (compare && pxl_cen) begin
        // a latch changes only while HSYNC and its strobe are both high
        if (q5_  != was_q[0] && !(d_hs && !r5))  bad_latch = bad_latch + 1;
        if (q9_  != was_q[1] && !(d_hs && !r9))  bad_latch = bad_latch + 1;
        if (q12_ != was_q[2] && !(d_hs && !r12)) bad_latch = bad_latch + 1;
        if (q8_  != was_q[3] && !(d_hs && !r8))  bad_latch = bad_latch + 1;
        if (q3_  != was_q[4] && !(d_hs && !r3))  bad_latch = bad_latch + 1;
        if (d_rcr59  !== ((~r5 & q5_) | (~r9 & q9_)))   bad_rcr = bad_rcr + 1;
        if (d_rcr812 !== ((~r12 & q12_) | (~r8 & q8_))) bad_rcr = bad_rcr + 1;
        if (d_rcr3   !== (~r3 & q3_))                   bad_rcr = bad_rcr + 1;
        if (d_20 !== ~(d_p1 & d_hs & ~r3))              bad_20 = bad_20 + 1;
    end

    // M11's pulse: rise at K5 low, width in pixels
    integer m11_w = 0, m11_last = -1, triggers = 0;
    reg was_m11 = 0;
    always @(posedge clk) if (pxl_cen) begin
        if (d_m11) m11_w = m11_w + 1;
        if (!d_m11 && was_m11) begin m11_last = m11_w; m11_w = 0; end
        was_m11 = d_m11;
    end
    always @(negedge d_k5) if (compare) triggers = triggers + 1;

    task next_frame;
        begin
            @(posedge clk); while (!(pxl_cen && v == 9'd261 && h == 9'd301)) @(posedge clk);
            #1;
        end
    endtask

    // the expected sets of the probe notes, bit n = count n
    localparam [15:0] TP78 = 16'b0010_1000_0100_0000;   // K11.2 high at 6, 11, 13
    localparam [15:0] TP79 = 16'b0101_0110_1011_0110;   // row 4 low at 1 2 4 5 7 9 10 12 14
    localparam [15:0] TP80 = 16'b0010_1000_0110_1010;   // K11.4 high at 1 3 5 6 11 13
    localparam [15:0] TP81 = 16'b1000_0001_0000_0101;   // row 2 low at 0 2 8 15
    localparam [15:0] ROW1 = 16'b0000_1010_0000_0100;   // row 1 low at 2 9 11
    integer k, n, prev;
    initial begin
        next_frame;
        next_frame;
        // ---- one step of M12 per M11 pulse, the program lines at each count
        prev = d_m12;
        for (k = 0; k < 17; k = k + 1) begin
            next_frame;
            n = d_m12;
            check(n == ((prev + 1) % 16), "M12 adds one per M11 pulse (TP76, TP77)");
            check(dut.M12_pin12_9_8_11[0] == n[0], "ODD is M12's QA");
            check(m11_last == PX + 1 || m11_last == PX || m11_last == PX + 2,
                  "M11 stays high M11_PX pixels");
            check(d_y == ~(16'h0001 << n), "L11: output n low at count n");
            check(dut.K11_pin2_F9_pin3 == TP78[n], "TP78: K11.2 high at 6, 11, 13");
            check(d_p4 == ~TP79[n], "TP79: row 4 low at 1 2 4 5 7 9 10 12 14");
            check(dut.K11_pin4_K9_pin3 == TP80[n], "TP80: K11.4 high at 1 3 5 6 11 13");
            check(d_p2 == ~TP81[n], "TP81 (printed 61): row 2 low at 0 2 8 15");
            check(d_p1 == ~ROW1[n], "row 1 (group 5, TP90) low at 2 9 11");
            check(dut.H12_pin3_H9_pin2 == TP79[n], "group 2's line high at row 4's counts");
            check(dut.H12_pin11_H9_pin3 == TP81[n], "group 4's line high at row 2's counts");
            // each latch holds its line as sampled at the last sync overlap
            check(dut.F8_pin8_LATCH5 == TP78[n], "group 1 latched its line");
            check(~dut.J8_pin11_LATCH3_n == ~ROW1[n], "group 5 latched its line");
            prev = n;
        end
        $display("%0d M11 triggers, last pulse %0d pixels; M12 at %0d", triggers, m11_last, d_m12);
        // ---- the score: ADCR1 low keeps group 2's line high, ADCR2 group 4's
        adcr1 = 0; adcr2 = 0;
        for (k = 0; k < 4; k = k + 1) begin
            next_frame;
            check(dut.H12_pin3_H9_pin2 == 1, "ADCR1 low (score 200): group 2 always on");
            check(dut.H12_pin11_H9_pin3 == 1, "ADCR2 low (score 300): group 4 always on");
            check(dut.J8_pin6_LATCH9 == 1 && dut.H8_pin8_LATCH8 == 1, "groups 2 and 4 latched on");
        end
        adcr1 = 1; adcr2 = 1;
        next_frame; next_frame;

        check(bad_latch == 0, "latches change only while HSYNC and their strobe are high");
        check(bad_rcr == 0, "each RCR output = strobe and latch");
        check(bad_20 == 0, "\"20\" = NAND(row 1, HSYNC, strobe 3)");
        check(compared > 1000000, "enough half pixels compared");
        $display("latch %0d, RCR %0d, 20 %0d bad", bad_latch, bad_rcr, bad_20);
        $display("compared %0d half pixels, %0d mismatches; %0d behaviour failures",
                 compared, errors, fails);
        if (errors == 0 && fails == 0) $display("PASS tb_sheet_05");
        $finish;
    end
endmodule
