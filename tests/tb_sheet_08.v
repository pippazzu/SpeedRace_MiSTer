// Sheet 8 (controlled car "C car" generation): wheels_ccar against the
// pin-wired reference generated from docs/trace/SHEET_08.net, and what the
// sheet does.
// sources: rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_ccar.v tests/sheet_08_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_08
//
// Sheet 1's module (wheels_timing) makes the H and V counts and /V RST at
// the core's own rate and feeds both the module and the reference. The
// other inputs (CAMTN, C, D, ACTIVE, K6's four inputs, M2's time) come from
// this file and change one clk cycle after a cen_xtal.
//
// The reference has no diodes: its sixteen column wires are inputs. This
// file drives them from the reference's own row wires by the diode table
// of the trace, typed again here (not taken from the module). M2's pin 6
// is an analog node: the reference gets 1 when the module's stand-in says
// it is above 2/3, z otherwise (tests/ttl_ref_cells.v, ref_555).
//
// 1. Comparison. On every cen_xtal (each settled half pixel) 27 wires of
//    module and reference are compared: every gate output, every
//    flip-flop output, L1's count, M2's output. From the second frame to
//    the end: three steering times (short, middle, past the reset line),
//    CAMTN and C on and off, random D, ACTIVE and K6 inputs.
// 2. Behaviour, measured on the module, against the probe notes: TP128
//    (L2.6 low on two sets of four lines at the bottom), TP129 (L2.8 low
//    on four equally spaced sets), TP130 (J1.3 low on one pair of lines
//    just above the upper course boundary), TP131 (M2's band from TP130
//    for M2_PX pixels, cut at the TP128 line), the 30-32 line C car window
//    and its rows (TP132-TP134), the picture of each row across the line,
//    the wheel rows switched off by CAMTN and C (TP132 "serrated").
`timescale 1ns/1ps

module tb_sheet_08;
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
    reg camtn = 0, c = 0, d = 1, active = 1, k9 = 0, k13 = 0, k10 = 0, k12 = 0;
    reg random_gate = 0;
    reg [16:0] m2_px = 17'd20000;
    reg [15:0] lfsr = 16'hBEEF;
    always @(posedge clk) if (cen_xtal) begin
        lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
        if (random_gate && lfsr[4:0] == 5'd3) begin
            case (lfsr[8:6])
                3'd0: d <= ~d;
                3'd1: active <= ~active;
                3'd2: k9 <= ~k9;
                3'd3: k13 <= ~k13;
                3'd4: k10 <= ~k10;
                3'd5: k12 <= ~k12;
                3'd6: c <= ~c;
                3'd7: camtn <= ~camtn;
            endcase
        end
    end

    // ---- module ------------------------------------------------------------------
    wire [3:0] d_l1;
    wire [15:0] d_e;
    wire d_j2q, d_trig, d_m2, d_m2out_n, d_l1rst, d_qbxqd, d_qcxqd, d_rowa_n,
         d_rowb_n, d_rowc_n, d_w, d_ccar_n, d_ccar, d_pin6;
    wheels_ccar dut(
        .clk(clk),.pxl_cen(pxl_cen),.L7_pin12_1V(v_lo[0]),.L7_pin9_2V(v_lo[1]),
        .L7_pin8_4V(v_lo[2]),.L7_pin11_8V(v_lo[3]),.L8_pin12_16V(v_hi[0]),
        .L8_pin9_32V(v_hi[1]),.L8_pin11_128V(v_hi[3]),.K2_pin5_VRST_n(vrst_n),
        .M8_pin9_2H(h_lo[1]),.M8_pin8_4H(h_lo[2]),.M8_pin11_8H(h_lo[3]),
        .M7_pin12_16H(h_hi[0]),.B4_pin3_CAMTN(camtn),.JP7_ACTIVE(active),
        .D4_pin8_C(c),.NET_D(d),.NET_K6_PIN9(k9),.NET_K6_PIN13(k13),
        .NET_K6_PIN10(k10),.NET_K6_PIN12(k12),.M2_PX(m2_px),
        .J2_pin5_J2Q(d_j2q),.J1_pin3_M2_pin2(d_trig),.M2_pin3_M1_pin1(d_m2),
        .M1_pin2_M2OUT_n(d_m2out_n),.J1_pin11_L1RST(d_l1rst),
        .L1_pin12_9_8_11(d_l1),.K1_pin6_QBXQD(d_qbxqd),.K1_pin8_QCXQD(d_qcxqd),
        .K3_pin12_ROWA_n(d_rowa_n),.L3_pin3_ROWB_n(d_rowb_n),
        .L3_pin6_ROWC_n(d_rowc_n),.M3_E(d_e),.M3_pin10_H4_pin5(d_w),
        .H4_pin6_CCAR_n(d_ccar_n),.H2_pin6_CCAR(d_ccar),.M2_PIN6_HIGH(d_pin6));

    // ---- reference -------------------------------------------------------------
    reg observe = 0;
    wire ra, rb, rc;                  // the reference's rows
    // the diode table of the trace: row A E3 E4 E5 E11 E12 E13; row B E4 E8
    // E9 E10 E12; row C E1-E8 E10-E13
    wire [15:0] re;
    assign re[0]  = 1'b1;           assign re[1]  = rc;
    assign re[2]  = rc;             assign re[3]  = ra & rc;
    assign re[4]  = ra & rb & rc;   assign re[5]  = ra & rc;
    assign re[6]  = rc;             assign re[7]  = rc;
    assign re[8]  = rb & rc;        assign re[9]  = rb;
    assign re[10] = rb & rc;        assign re[11] = ra & rc;
    assign re[12] = ra & rb & rc;   assign re[13] = ra & rc;
    assign re[14] = 1'b1;           assign re[15] = 1'b1;
    wire m2_thr = d_pin6 ? 1'b1 : 1'bz;
    wire [3:0] r_l1;
    sheet_08_reference refm(
        .observe(observe),.L8_pin9_32V(v_hi[1]),.L8_pin12_16V(v_hi[0]),
        .L7_pin9_2V(v_lo[1]),.L8_pin11_128V(v_hi[3]),.L7_pin11_8V(v_lo[3]),
        .L7_pin8_4V(v_lo[2]),.K2_pin5_VRST_n(vrst_n),.L7_pin12_1V(v_lo[0]),
        .R_M2_7_6_C_M2_6_M2_pin6(m2_thr),.B4_pin3_CAMTN(camtn),.D4_pin8_C(c),
        .RB5_E0_M3_pin8(re[0]),.RB5_E1_D_C_E1_M3_pin7(re[1]),
        .RB5_E2_D_C_E2_M3_pin6(re[2]),.RB5_E3_D_A_E3_D_C_E3_M3_pin5(re[3]),
        .RB5_E4_D_A_E4_D_B_E4_D_C_E4_M3_pin4(re[4]),
        .RB4_E5_D_A_E5_D_C_E5_M3_pin3(re[5]),.RB4_E6_D_C_E6_M3_pin2(re[6]),
        .RB4_E7_D_C_E7_M3_pin1(re[7]),.RB4_E8_D_B_E8_D_C_E8_M3_pin23(re[8]),
        .RB4_E9_D_B_E9_M3_pin22(re[9]),.RB4_E10_D_B_E10_D_C_E10_M3_pin21(re[10]),
        .RB4_E11_D_A_E11_D_C_E11_M3_pin20(re[11]),
        .RB4_E12_D_A_E12_D_B_E12_D_C_E12_M3_pin19(re[12]),
        .RB5_E13_D_A_E13_D_C_E13_M3_pin18(re[13]),.RB5_E14_M3_pin17(re[14]),
        .RB5_E15_M3_pin16(re[15]),.M8_pin9_2H(h_lo[1]),.M8_pin8_4H(h_lo[2]),
        .M8_pin11_8H(h_lo[3]),.M7_pin12_16H(h_hi[0]),.JP7_ACTIVE(active),
        .NET_D(d),.NET_K6_PIN9(k9),.NET_K6_PIN13(k13),.NET_K6_PIN10(k10),
        .NET_K6_PIN12(k12),.J2_pin5_J2Q(),.M1_pin2_M2OUT_n(),
        .J1_pin11_L1RST(),.L1_pin12_9_8_11(r_l1),.K1_pin6_QBXQD(),
        .K1_pin8_QCXQD(),.K3_pin12_ROWA_n(ra),.L3_pin3_ROWB_n(rb),
        .L3_pin6_ROWC_n(rc),.H4_pin6_CCAR_n(),.H2_pin6_CCAR());

    initial begin
        #3 observe = 1;               // power-up state: every cell's INIT, = the module's
    end

    wire [26:0] d_all = {
        d_j2q, d_trig, d_m2, d_m2out_n, d_l1rst, d_l1, d_qbxqd, d_qcxqd,
        d_rowa_n, d_rowb_n, d_rowc_n, d_w, d_ccar_n, d_ccar,
        dut.L2_pin6_M2_pin4, dut.L2_pin8_J2_pin9, dut.J2_pin2_J1_pin1,
        dut.H1_pin2_J1_pin12, dut.M1_pin4_L3_pin1, dut.M1_pin8_K3_pin1,
        dut.L3_pin11_K3_pin13, dut.K6_pin8_H4_pin1, dut.J2_pin6_NC};
    wire [26:0] r_all = {
        refm.J2_pin5_J2Q, refm.J1_pin3_M2_pin2, refm.M2_pin3_M1_pin1,
        refm.M1_pin2_M2OUT_n, refm.J1_pin11_L1RST, r_l1, refm.K1_pin6_QBXQD,
        refm.K1_pin8_QCXQD, ra, rb, rc, refm.M3_pin10_H4_pin5,
        refm.H4_pin6_CCAR_n, refm.H2_pin6_CCAR,
        refm.L2_pin6_M2_pin4, refm.L2_pin8_J2_pin9, refm.J2_pin2_J1_pin1,
        refm.H1_pin2_J1_pin12, refm.M1_pin4_L3_pin1, refm.M1_pin8_K3_pin1,
        refm.L3_pin11_K3_pin13, refm.K6_pin8_H4_pin1, refm.J2_pin6_NC};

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

    // ---- per-line bookkeeping, at H count 300 of each line (module) -----------
    // Each frame: the lines on which a wire is low, as a bit map over 262.
    reg [261:0] trig_lo, l2a_lo, l2b_lo, m2_hi, ra_lo, rb_lo, rc_lo, win;
    reg [261:0] f_trig, f_l2a, f_l2b, f_m2, f_ra, f_rb, f_rc, f_win;
    integer frame = 0;
    always @(posedge clk) if (pxl_cen && h == 9'd300) begin
        trig_lo[v] = ~d_trig;
        l2a_lo[v]  = ~dut.L2_pin6_M2_pin4;
        l2b_lo[v]  = ~dut.L2_pin8_J2_pin9;
        m2_hi[v]   = d_m2;
        ra_lo[v]   = ~d_rowa_n;
        rb_lo[v]   = ~d_rowb_n;
        rc_lo[v]   = ~d_rowc_n;
        win[v]     = ~d_l1rst;
        if (v == 9'd261) begin
            f_trig = trig_lo; f_l2a = l2a_lo; f_l2b = l2b_lo; f_m2 = m2_hi;
            f_ra = ra_lo; f_rb = rb_lo; f_rc = rc_lo; f_win = win;
            frame = frame + 1;
        end
    end

    // the picture across one line: W at each of 32 pixels from H 256
    reg [31:0] pic;
    integer pic_line = -1;
    always @(posedge clk) if (pxl_cen && v == pic_line && h >= 256 && h < 288)
        pic[h - 256] = d_w;

    task next_frame;
        begin
            @(posedge clk); while (!(pxl_cen && v == 9'd261 && h == 9'd301)) @(posedge clk);
            #1;
        end
    endtask

    function integer first_set(input [261:0] m);
        integer i;
        begin
            first_set = -1;
            for (i = 261; i >= 0; i = i - 1) if (m[i]) first_set = i;
        end
    endfunction
    function integer count_set(input [261:0] m);
        integer i;
        begin
            count_set = 0;
            for (i = 0; i < 262; i = i + 1) if (m[i]) count_set = count_set + 1;
        end
    endfunction

    reg [261:0] want;
    integer i, k, top, fall, wtop, line_c;
    reg [15:0] row_bits;
    initial begin
        next_frame;
        next_frame;
        // ---- fixed decodes (probe notes)
        want = 0;
        for (i = 0; i < 262; i = i + 1)
            if (i[7] && i[5] && i[4] && i[1]) want[i] = 1;
        check(f_l2a == want, "TP128: L2.6 low on 178-179 ... 254-255, two sets of four");
        check(count_set(f_l2a) == 16, "TP128: sixteen lines");
        want = 0;
        for (i = 0; i < 262; i = i + 1)
            if (i[5] && i[4] && i[3] && i[2]) want[i] = 1;
        check(f_l2b == want, "TP129: L2.8 low on 60-63, 124-127, 188-191, 252-255");
        want = 0; want[60] = 1; want[61] = 1;
        check(f_trig == want, "TP130: J1.3 low on lines 60-61 only");

        // ---- three steering times
        for (k = 0; k < 3; k = k + 1) begin
            m2_px = k == 0 ? 17'd20000 : k == 1 ? 17'd300 : 17'd70000;
            next_frame; next_frame;
            top  = first_set(f_m2);
            fall = top + count_set(f_m2);
            $display("M2_PX %0d: M2 high on lines %0d to %0d; window from line %0d, %0d lines",
                     m2_px, top, fall - 1, first_set(f_win), count_set(f_win));
            check(top == 60, "TP131: the band starts on the TP130 line");
            if (k == 0) check(fall == 60 + (20000 + 300) / 455 + 1 || fall == 60 + (20000 + 300) / 455,
                              "TP131: band ends M2_PX pixels after the trigger");
            if (k == 1) check(fall == 62, "a time shorter than the trigger ends with the trigger");
            if (k == 2) check(fall == 178, "TP131: band cut at the TP128 line (M2 reset)");
            // the window: from M2's fall to the 16th fall of 1(V). Count 0
            // lasts up to the first fall (0 to 2 lines), counts 1-15 two
            // lines each: 30 to 32 lines. The rows sit on counts 2-13.
            wtop = first_set(f_win);
            check(count_set(f_win) >= 30 && count_set(f_win) <= 32, "window: 16 counts of 1(V), 30 to 32 lines");
            check(first_set(f_win) + count_set(f_win) - first_set(f_ra) == 28,
                  "row A starts 28 lines before the window closes (count 2)");
            check(wtop >= fall && wtop <= fall + 1, "window opens when M2 falls");
            // rows inside the window (CAMTN low: wheels on)
            check(count_set(f_rc) == 8, "row C (TP134): 8 lines");
            check(count_set(f_rb) == 8, "row B (TP133): two sets of 4 lines");
            check(count_set(f_ra) == 8, "row A (TP132): two sets of 4 lines");
            check(first_set(f_ra) < first_set(f_rb) && first_set(f_rb) < first_set(f_rc),
                  "rows A, B, C from the top of the window");
            check(((f_ra | f_rb | f_rc) & ~f_win) == 0, "rows only inside the window");
        end

        // ---- the picture of each row across the line (M2_PX 20000)
        m2_px = 17'd20000;
        next_frame; next_frame;
        line_c = first_set(f_rc) + 1;
        for (k = 0; k < 3; k = k + 1) begin
            pic_line = k == 0 ? first_set(f_ra) + 1 : k == 1 ? first_set(f_rb) + 1 : line_c;
            next_frame;
            row_bits = 0;
            for (i = 0; i < 16; i = i + 1) row_bits[i] = pic[2 * i];
            for (i = 0; i < 16; i = i + 1)
                check(pic[2 * i + 1] == pic[2 * i], "each column is two pixels wide");
            $display("row %s on line %0d: W over E0..E15 = %b", k == 0 ? "A" : k == 1 ? "B" : "C",
                     pic_line, row_bits);
            if (k == 0) check(row_bits == 16'b0011_1000_0011_1000, "row A: E3 E4 E5 E11 E12 E13");
            if (k == 1) check(row_bits == 16'b0001_0111_0001_0000, "row B: E4 E8 E9 E10 E12");
            if (k == 2) check(row_bits == 16'b0011_1101_1111_1110, "row C: E1-E8 E10-E13");
        end
        // ---- wheels off with CAMTN and C (TP132 serrated in the game)
        camtn = 1; c = 1;
        next_frame; next_frame;
        check(count_set(f_ra) == 0, "row A off while CAMTN and C are high");
        check(count_set(f_rc) == 8, "row C unchanged");
        camtn = 0; c = 0;
        // ---- the output gate: CCAR follows W only with ACTIVE, D high, K6 inputs low
        pic_line = line_c;
        next_frame;
        // ---- random gate inputs for the comparison
        random_gate = 1;
        m2_px = 17'd45000;
        next_frame; next_frame; next_frame;
        random_gate = 0;

        check(compared > 1000000, "enough half pixels compared");
        $display("compared %0d half pixels over %0d frames, %0d mismatches; %0d behaviour failures",
                 compared, frame, errors, fails);
        if (errors == 0 && fails == 0) $display("PASS tb_sheet_08");
        $finish;
    end

    // CCAR = W while ACTIVE and D are high and K6's inputs are low (checked
    // on every pixel of the module)
    integer gate_bad = 0;
    always @(posedge clk) if (pxl_cen && compare) begin
        if (d_ccar !== (d_w & active & d & ~(k9 | k13 | k10 | k12))) gate_bad = gate_bad + 1;
    end
    always @(posedge clk) if (gate_bad == 1) begin
        $display("FAIL behaviour: CCAR is not W gated by ACTIVE, D and K6 (h=%0d v=%0d)", h, v);
        fails = fails + 1; gate_bad = 2;
    end
endmodule
