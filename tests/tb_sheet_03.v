// Sheet 3 (R car vertical position): wheels_rcar_v against the pin-wired
// reference generated from docs/trace/SHEET_03.net, and what the sheet
// does.
// sources: rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_rcar_v.v tests/sheet_03_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_03
//
// Sheet 1's module (wheels_timing) makes /H SYNC, /V BLNK and the counts
// at the core's own rate and feeds both the module and the reference.
// CRSBR and CRSBL are made here as sheet 2's logic note gives them (high on
// lines 64-79 and 192-207). The other inputs (Z, 10, D, D2, D3, W, V and
// the three RCR inputs) come from this file and change one clk cycle after
// a cen_xtal.
//
// The reference's three analog wires (A4.4, A4.5, C8.1) are driven from
// the module's stand-ins. The reference's counters and flip-flops start in
// the module's power-up state (set below), and its two NAND latches are
// settled by holding one wire for 2 ns.
//
// 1. Comparison. On every cen_xtal (each settled half pixel) 60 wires of
//    module and reference are compared: every gate, latch and flip-flop
//    output, all six counters.
// 2. Behaviour, on the module, measured once a frame:
//    - each car is a 16-line band (CRY), and its top moves by the period
//      of its counter minus the 246 unblanked lines: one line up (load
//      11), still (10) or one line down (9);
//    - car 3 runs down, meets the lower boundary bar CRSBL and turns up;
//    - car 1 runs up and meets the upper bar CRSBR with 10 high: it turns
//      (B9a set, TP44) but stands still while A4.6 holds C8's strobe high
//      (TP35); with 10 low again it runs down;
//    - car 2 turns at each rising Z (TP50) and stands while C8's 2Y is low
//      (D3 low; TP46), car 1 while 1Y is low (D2 low; TP41);
//    - C8's 1Y on every pixel for both readings of trace U2 (pin 4 = D3,
//      the netlist; = D2, the module's parameter);
//    - in a car's window the bars: D5.12 four, D5.6 two, D5.8 one (TP61-
//      TP63), D3.8 low over the 16 lines (TP60).
`timescale 1ns/1ps

module tb_sheet_03;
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

    // sheet 2's bars (docs/SHEET_02_LOGIC.md)
    wire crsbr = v >= 9'd64  && v <= 9'd79;
    wire crsbl = v >= 9'd192 && v <= 9'd207;

    // ---- the inputs of this file ----------------------------------------------
    reg z = 0, ten = 0, d = 0, d2 = 1, d3 = 1, w = 0, vv = 0;
    reg rcr3 = 1, rcr812 = 1, rcr59 = 1;
    reg random_in = 0;
    reg [15:0] lfsr = 16'h1D0F;
    always @(posedge clk) if (cen_xtal) begin
        lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
        if (random_in && lfsr[6:0] == 7'd5) case (lfsr[11:8])
            4'd0: z <= ~z;
            4'd1: ten <= ~ten;
            4'd2: d <= ~d;
            4'd3: d2 <= ~d2;
            4'd4: d3 <= ~d3;
            4'd5: w <= ~w;
            4'd6: vv <= ~vv;
            4'd7, 4'd10: rcr3 <= ~rcr3;
            4'd8, 4'd11: rcr812 <= ~rcr812;
            4'd9, 4'd12: rcr59 <= ~rcr59;
            default: ;
        endcase
    end

    // ---- module ------------------------------------------------------------------
    localparam [7:0] I1 = 8'd157, I2 = 8'd93, I3 = 8'd73;   // band tops near 86, 150, 170
    wire [3:0] d_b5, d_b6, d_b7;
    wire d_cry1, d_cry2, d_cry3, d_y1, d_y2, d_a9q, d_rco5, d_ld1, d_rco6,
         d_ld2, d_rco7, d_ld3, d_win1, d_win2, d_win3, d_d3o, d_d5a, d_d5b,
         d_d5c, n44, n45, n81;
    wheels_rcar_v #(.INIT_CAR1(I1),.INIT_CAR2(I2),.INIT_CAR3(I3)) dut(
        .clk(clk),.pxl_cen(pxl_cen),.M5_pin8_HSYNC_n(hsync_n),
        .F3_pin4_VBLNK_n(vblnk_n),.J4_pin6_CRSBR(crsbr),.J4_pin8_CRSBL(crsbl),
        .C4_pin12_D2(d2),.B4_pin8_D3(d3),.C11_pin11_Z(z),.NET_10(ten),.NET_D(d),
        .D11_pin2_W(w),.D11_pin3_V(vv),.H3_pin1_RCR3(rcr3),.H8_pin6_RCR812(rcr812),
        .K8_pin6_RCR59(rcr59),
        .A5_pin15_CRY1(d_cry1),.A6_pin15_CRY2(d_cry2),.A7_pin15_CRY3(d_cry3),
        .C8_pin7_C8Y1(d_y1),.C8_pin9_C8Y2(d_y2),.A9_pin11_A9Q(d_a9q),
        .B5_pin15_B5RCO(d_rco5),.C5_pin8_LOAD1_n(d_ld1),.B5_pin14_13_12_11(d_b5),
        .B6_pin15_B6RCO(d_rco6),.C6_pin8_LOAD2_n(d_ld2),.B6_pin14_13_12_11(d_b6),
        .B7_pin15_B7RCO(d_rco7),.C7_pin8_LOAD3_n(d_ld3),.B7_pin14_13_12_11(d_b7),
        .D6_pin4_WIN1(d_win1),.D6_pin12_WIN2(d_win2),.D6_pin2_WIN3(d_win3),
        .D3_pin8_D3_PIN8(d_d3o),.D5_pin12_D5_PIN12(d_d5a),
        .D5_pin6_D5_PIN6(d_d5b),.D5_pin8_D5_PIN8(d_d5c),
        .R_PU_A4_4_C_A8_3_A4_pin4(n44),.R_PU_A4_5_C_B8_3_A4_pin5(n45),
        .R_A4_6_C_C8_1_C8_pin1(n81));

    // the other reading of trace U2 (C8 pin 4 = D2): its 1Y on every pixel
    wire alt_y1, alt_n81;
    wheels_rcar_v #(.C8_1C2_D2(1),.INIT_CAR1(I1),.INIT_CAR2(I2),.INIT_CAR3(I3)) alt(
        .clk(clk),.pxl_cen(pxl_cen),.M5_pin8_HSYNC_n(hsync_n),
        .F3_pin4_VBLNK_n(vblnk_n),.J4_pin6_CRSBR(crsbr),.J4_pin8_CRSBL(crsbl),
        .C4_pin12_D2(d2),.B4_pin8_D3(d3),.C11_pin11_Z(z),.NET_10(ten),.NET_D(d),
        .D11_pin2_W(w),.D11_pin3_V(vv),.H3_pin1_RCR3(rcr3),.H8_pin6_RCR812(rcr812),
        .K8_pin6_RCR59(rcr59),.C8_pin7_C8Y1(alt_y1),.R_A4_6_C_C8_1_C8_pin1(alt_n81));
    // ---- reference -------------------------------------------------------------
    reg observe = 0;
    wire [3:0] r_b5, r_b6, r_b7;
    sheet_03_reference refm(
        .observe(observe),.J4_pin8_CRSBL(crsbl),.J4_pin6_CRSBR(crsbr),
        .C11_pin11_Z(z),.NET_10(ten),.NET_D(d),.C4_pin12_D2(d2),.B4_pin8_D3(d3),
        .D11_pin2_W(w),.D11_pin3_V(vv),.M5_pin8_HSYNC_n(hsync_n),
        .F3_pin4_VBLNK_n(vblnk_n),.H3_pin1_RCR3(rcr3),.H8_pin6_RCR812(rcr812),
        .K8_pin6_RCR59(rcr59),.R_PU_A4_4_C_A8_3_A4_pin4(n44),
        .R_PU_A4_5_C_B8_3_A4_pin5(n45),.R_A4_6_C_C8_1_C8_pin1(n81),
        .A5_pin15_CRY1(),.A6_pin15_CRY2(),.A7_pin15_CRY3(),.C8_pin7_C8Y1(),
        .C8_pin9_C8Y2(),.A9_pin11_A9Q(),.B5_pin15_B5RCO(),.C5_pin8_LOAD1_n(),
        .B5_pin14_13_12_11(r_b5),.B6_pin15_B6RCO(),.C6_pin8_LOAD2_n(),
        .B6_pin14_13_12_11(r_b6),.B7_pin15_B7RCO(),.C7_pin8_LOAD3_n(),
        .B7_pin14_13_12_11(r_b7),.D6_pin4_WIN1(),.D6_pin12_WIN2(),
        .D6_pin2_WIN3(),.D3_pin8_D3_PIN8(),.D5_pin12_D5_PIN12(),
        .D5_pin6_D5_PIN6(),.D5_pin8_D5_PIN8());

    // The reference's power-up state = the module's: counters at INIT_CAR*,
    // B9 Q low (the cell's default is high), the two latches with A9.11
    // and A4.6 low.
    initial begin
        #1;
        refm.b5.r = I1[3:0]; refm.a5.r = I1[7:4];
        refm.b6.r = I2[3:0]; refm.a6.r = I2[7:4];
        refm.b7.r = I3[3:0]; refm.a7.r = I3[7:4];
        refm.b9a.r = 1'b0; refm.b9b.r = 1'b0;
        force refm.A9_pin11_A9Q = 1'b0;
        force refm.A4_pin6_A8_pin5 = 1'b0;
        #2;
        release refm.A9_pin11_A9Q;
        release refm.A4_pin6_A8_pin5;
        observe = 1;
    end

    wire [59:0] d_all = {
        d_cry1, d_cry2, d_cry3, d_y1, d_y2, d_a9q, d_rco5, d_ld1, d_b5[3:1],
        d_rco6, d_ld2, d_b6[3:1], d_rco7, d_ld3, d_b7[3:1], d_win1, d_win2,
        d_win3, d_d3o, d_d5a, d_d5b, d_d5c,
        dut.B5_pin14_NC, dut.B6_pin14_NC, dut.B7_pin14_NC,
        dut.A5_Q, dut.A6_Q, dut.A7_Q,
        dut.A8_pin3_B9_pin4, dut.B8_pin3_B9_pin1, dut.A8_pin11_B9_pin10,
        dut.B8_pin11_B9_pin13, dut.A9_pin6_A9_pin9, dut.A9_pin3_A9_pin12,
        dut.A8_pin6_A4_pin3, dut.A4_pin6_A8_pin5, dut.B9_pin5_B8_pin4,
        dut.B9_pin6_B9_pin2, dut.B9_pin9_B8_pin10, dut.B9_pin8_B9_pin12,
        dut.B8_pin6_B5_pin4, dut.B8_pin8_B6_pin4, dut.A9_pin8_A9_pin13};
    wire [59:0] r_all = {
        refm.A5_pin15_CRY1, refm.A6_pin15_CRY2, refm.A7_pin15_CRY3,
        refm.C8_pin7_C8Y1, refm.C8_pin9_C8Y2, refm.A9_pin11_A9Q,
        refm.B5_pin15_B5RCO, refm.C5_pin8_LOAD1_n, r_b5[3:1],
        refm.B6_pin15_B6RCO, refm.C6_pin8_LOAD2_n, r_b6[3:1],
        refm.B7_pin15_B7RCO, refm.C7_pin8_LOAD3_n, r_b7[3:1],
        refm.D6_pin4_WIN1, refm.D6_pin12_WIN2, refm.D6_pin2_WIN3,
        refm.D3_pin8_D3_PIN8, refm.D5_pin12_D5_PIN12, refm.D5_pin6_D5_PIN6,
        refm.D5_pin8_D5_PIN8,
        refm.B5_pin14_NC, refm.B6_pin14_NC, refm.B7_pin14_NC,
        refm.A5_pin11_NC, refm.A5_pin12_NC, refm.A5_pin13_NC, refm.A5_pin14_NC,
        refm.A6_pin11_NC, refm.A6_pin12_NC, refm.A6_pin13_NC, refm.A6_pin14_NC,
        refm.A7_pin11_NC, refm.A7_pin12_NC, refm.A7_pin13_NC, refm.A7_pin14_NC,
        refm.A8_pin3_B9_pin4, refm.B8_pin3_B9_pin1, refm.A8_pin11_B9_pin10,
        refm.B8_pin11_B9_pin13, refm.A9_pin6_A9_pin9, refm.A9_pin3_A9_pin12,
        refm.A8_pin6_A4_pin3, refm.A4_pin6_A8_pin5, refm.B9_pin5_B8_pin4,
        refm.B9_pin6_B9_pin2, refm.B9_pin9_B8_pin10, refm.B9_pin8_B9_pin12,
        refm.B8_pin6_B5_pin4, refm.B8_pin8_B6_pin4, refm.A9_pin8_A9_pin13};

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

    wire [3:0] c1_main = {d3, d3, d3, d2}, c1_alt = {d3, d2, d3, d2};   // 1C3 .. 1C0
    integer bad_c8 = 0;
    always @(posedge clk) if (pxl_cen && compare) begin
        if (d_y1 !== (~n81 & c1_main[{w, vv}])) bad_c8 = bad_c8 + 1;
        if (alt_y1 !== (~alt_n81 & c1_alt[{w, vv}])) bad_c8 = bad_c8 + 1;
    end

    task check(input cond, input [8*72-1:0] what);
        if (!cond) begin
            fails = fails + 1;
            $display("FAIL behaviour: %0s (at %0t, h=%0d v=%0d)", what, $time, h, v);
        end
    endtask

    // ---- per-line bookkeeping, at H count 300 (module) -------------------------
    reg [261:0] c1, c2, c3, bar4, bar2, bar1, d3lo, strobe;
    reg [261:0] f_c1, f_c2, f_c3, f_bar4, f_bar2, f_bar1, f_d3lo, f_strobe;
    integer frame = 0;
    always @(posedge clk) if (pxl_cen && h == 9'd300) begin
        c1[v] = d_cry1; c2[v] = d_cry2; c3[v] = d_cry3;
        bar4[v] = d_d5a; bar2[v] = d_d5b; bar1[v] = d_d5c; d3lo[v] = ~d_d3o;
        strobe[v] = n81;
        if (v == 9'd261) begin
            f_c1 = c1; f_c2 = c2; f_c3 = c3; f_bar4 = bar4; f_bar2 = bar2;
            f_bar1 = bar1; f_d3lo = d3lo; f_strobe = strobe;
            frame = frame + 1;
        end
    end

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
    function integer runs(input [261:0] m);
        integer i;
        begin
            runs = 0;
            for (i = 1; i < 262; i = i + 1) if (m[i] && !m[i - 1]) runs = runs + 1;
        end
    endfunction

    integer t1, t2, t3, p1, p2, p3, k, turned, stood, hit;
    task tops;
        begin
            p1 = t1; p2 = t2; p3 = t3;
            next_frame;
            t1 = first_set(f_c1); t2 = first_set(f_c2); t3 = first_set(f_c3);
            check(count_set(f_c1) == 16 && count_set(f_c2) == 16 && count_set(f_c3) == 16,
                  "each car is a 16-line band");
        end
    endtask

    initial begin
        next_frame;
        next_frame;
        t1 = first_set(f_c1); t2 = first_set(f_c2); t3 = first_set(f_c3);
        $display("frame %0d: car tops %0d %0d %0d", frame, t1, t2, t3);

        // ---- the bars in each window (RCR inputs high: window = band)
        check(runs(f_bar4) == 12 && count_set(f_bar4) == 24, "TP61: D5.12 four bars in each window");
        check(runs(f_bar2) == 6 && count_set(f_bar2) == 24, "TP62: D5.6 two bars in each window");
        check(runs(f_bar1) == 3 && count_set(f_bar1) == 24, "TP63: D5.8 one bar in each window");
        check(count_set(f_d3lo) == 48 && f_d3lo == (f_c1 | f_c2 | f_c3), "TP60: D3.8 low over the windows");

        // ---- car 3 meets the lower bar; car 1 the upper bar with 10 high
        ten = 1;
        turned = 0; stood = 0; hit = 0;
        for (k = 0; k < 16; k = k + 1) begin
            tops;
            $display("frame %0d: car tops %0d %0d %0d, C8.1 node high on %0d lines",
                     frame, t1, t2, t3, count_set(f_strobe));
            // car 3: down until its band touches line 192, then up. A band
            // starts at the /H SYNC edge (pixel 64) of its first line, so
            // the band of lines 176-191 runs into the start of line 192.
            if (turned == 0 && p3 + 16 < 192) check(t3 == p3 + 1, "car 3 runs down one line a frame");
            else begin check(t3 == p3 - 1, "car 3 turns up at the lower bar"); turned = turned + 1; end
            // car 2: up one line a frame, far from both bars
            check(t2 == p2 - 1, "car 2 runs up one line a frame (B9b low, 2Y high)");
            // car 1: up until its band touches line 79. In that frame B9a is
            // set and A4.6 rises, but the C8.1 node takes about 16 lines to
            // pass 1.4 V, after car 1's load: one step down (load 9), then
            // still (load 10) while 10 holds A4.6 high.
            if (hit == 0 && p1 > 79) check(t1 == p1 - 1, "car 1 runs up one line a frame");
            else begin
                if (hit == 0) begin
                    hit = 1;
                    check(t1 == p1 + 1, "car 1 turns down at the upper bar (load before the node rises)");
                end else begin
                    check(t1 == p1, "car 1 stands at the upper bar while 10 holds A4.6 high");
                    stood = stood + 1;
                end
                check(dut.B9_pin5_B8_pin4 == 1'b1, "TP44: B9a set by the upper bar");
            end
        end
        check(turned > 3, "car 3 turned at the lower bar");
        check(stood > 3, "car 1 stood at the upper bar");
        check(count_set(f_strobe) == 262, "TP35: the C8.1 node stays high while car 1 sits on the bar");
        // 10 low: A4.6 falls, the node discharges, car 1 runs down
        ten = 0;
        tops; tops;
        tops;
        $display("10 low: car tops %0d %0d %0d, C8.1 node high on %0d lines", t1, t2, t3, count_set(f_strobe));
        check(count_set(f_strobe) == 0, "C8.1 node low again with 10 low");
        check(t1 == p1 + 1, "car 1 runs down after the upper bar");

        // ---- Z turns car 2 (TP50), on each rising edge
        z = 1; #1000; z = 0;
        tops; tops;
        check(t2 == p2 + 1, "car 2 runs down after a rising Z");
        z = 1; #1000; z = 0;
        tops; tops;
        check(t2 == p2 - 1, "car 2 runs up after the next rising Z");

        // ---- C8: 1Y = D2 and 2Y = D3 with W = V = 0; a low output stops the car
        d2 = 0; d3 = 0;
        tops; tops;
        check(t1 == p1 && t2 == p2, "cars 1 and 2 stand while 1Y and 2Y are low");
        check(t3 == p3 + 1 || t3 == p3 - 1, "car 3 never stands");
        d2 = 1; d3 = 1;

        // ---- random inputs for the comparison
        random_in = 1;
        next_frame; next_frame; next_frame;
        random_in = 0;

        check(bad_c8 == 0, "C8 1Y: W V select 1C0-1C3, both readings of U2");
        check(compared > 1000000, "enough half pixels compared");
        $display("compared %0d half pixels over %0d frames, %0d mismatches; %0d behaviour failures",
                 compared, frame, errors, fails);
        if (errors == 0 && fails == 0) $display("PASS tb_sheet_03");
        $finish;
    end
endmodule
