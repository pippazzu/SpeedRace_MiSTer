// Sheet 2 (course generation, speed control, video summation):
// wheels_course against the pin-wired reference generated from
// docs/trace/SHEET_02.net, and what the sheet does.
// sources: rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_course.v tests/sheet_02_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_02
//
// Sheet 1's module (wheels_timing) makes CLK and the H and V counts, at
// the core's own rate (cen_xtal one clk cycle in four), and feeds both the
// module and the reference. The other inputs (COIN, /IGNTN, CRASH, DSPED1,
// DSPED2, LO SHFT, R CAR, C CAR, K1 pin 2, /SCRVID) come from this file and
// change one clk cycle after a cen_xtal, never on a clock edge of sheet 1.
//
// 1. Comparison. After every half pixel has settled (on each cen_xtal), 42
//    wires of module and reference are compared: every gate output, every
//    flip-flop and latch output, J5's count and J6's outputs. Comparison
//    starts once the reference's two latches are defined (after its first
//    upper and lower boundary) and runs to the end: nine frames, through
//    game over, game start, three speeds, a crash and random car inputs.
// 2. Behaviour, measured on the module: the course stands still at speed
//    zero and moves exactly k pixels a frame when the speed bar is k lines
//    (trace U2); the boundaries fall on lines 64-65 and 206-207 and the
//    latch between them; the course window opens at H count 160; the
//    columns are 16 pixels; CASTOP, CAMTN and TH as the probe notes say.
// 3. VIDEO_LEVEL (added 20 November 2026, when the mix became a
//    table): at every compared half pixel it equals round(g x 255 / 574),
//    g the conductances (10 uS units) of the four driven resistors: 2.7K
//    37, 2.2K 45, 820 122, 270 (COMPSYNC) 370.
`timescale 1ns/1ps

module tb_sheet_02;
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
    reg coin = 0, igntn_n = 1, crash = 0, dsped1 = 0, dsped2 = 0, loshft = 0,
        rcar = 0, ccar = 0, k1 = 0, scrvid_n = 1;
    reg random_cars = 0;
    integer bar = 0;                  // speed bar: DSPED1 and DSPED2 high on lines 20 .. 20+bar-1
    reg [15:0] lfsr = 16'hACE1;
    reg [1:0] tick = 0;
    always @(posedge clk) begin
        tick <= cen_xtal ? 2'd0 : tick + 2'd1;
        // one clk cycle after each cen_xtal (three before the next)
        if (cen_xtal) begin
            dsped1 <= (v >= 20 && v < 20 + bar);
            dsped2 <= (v >= 20 && v < 20 + bar);
            lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
            if (random_cars && lfsr[4:0] == 5'd7) begin
                case (lfsr[7:6])
                    2'd0: rcar <= ~rcar;
                    2'd1: ccar <= ~ccar;
                    2'd2: k1 <= ~k1;
                    2'd3: scrvid_n <= ~scrvid_n;
                endcase
            end
        end
    end

    // ---- module and reference ----------------------------------------------
    wire [3:0] d_j6;
    wire [7:0] level;
    wire d_castop, d_speed, d_camtn, d_crmtn, d_th, d_load_n, d_j5rco, d_j6rco,
         d_window, d_crsbr, d_upper_n, d_crsbl, d_lower_n, d_dgsty, d_columns_n,
         d_27k, d_22k, d_820;
    wheels_course dut(
        .clk(clk),.C3_pin5_CLK(CLK),.M7_pin9_32H(h_hi[1]),.M7_pin11_128H(h_hi[3]),
        .K7_pin6_HRST(hrst),.K2_pin5_VRST_n(vrst_n),.L7_pin9_2V(v_lo[1]),
        .L7_pin8_4V(v_lo[2]),.L7_pin11_8V(v_lo[3]),.L8_pin12_16V(v_hi[0]),
        .L8_pin9_32V(v_hi[1]),.L8_pin11_128V(v_hi[3]),.K4_pin2_2V_n(v2_n),
        .K4_pin12_4V_n(v4_n),.M1_pin6_8V_n(v8_n),.K4_pin10_64V_n(v64_n),
        .K4_pin8_128V_n(v128_n),.F3_pin1_VBLNK(vblnk),.M5_pin6_HBLNK(hblnk),
        .E4_pin8_COMPSYNC_n(csync_n),.A3_pin3_COIN(coin),
        .E10_pin6_IGNTN_n(igntn_n),.A2_pin3_DSPED1(dsped1),
        .F1_pin4_DSPED2(dsped2),.EC16_R_LO_R_E1_12_LO_LOSHFT(loshft),
        .D1_pin3_CRASH(crash),.F6_pin10_RCAR(rcar),.H2_pin6_CCAR(ccar),.NET_K1_PIN2(k1),
        .J10_pin11_SCRVID_n(scrvid_n),.SR_MARKS(1'b0),
        .C3_pin2_CASTOP(d_castop),.A4_pin12_SPEED(d_speed),.B4_pin3_CAMTN(d_camtn),
        .B4_pin6_CRMTN(d_crmtn),.E4_pin4_TH(d_th),.J9_pin12_LOAD_n(d_load_n),
        .J5_pin15_J5RCO(d_j5rco),.J6_pin15_J6RCO(d_j6rco),
        .J6_pin14_13_12_11(d_j6),.L5_pin2_WINDOW(d_window),
        .J4_pin6_CRSBR(d_crsbr),.H4_pin8_UPPER_n(d_upper_n),
        .J4_pin8_CRSBL(d_crsbl),.K5_pin8_LOWER_n(d_lower_n),
        .H2_pin8_DGSTY(d_dgsty),.L6_pin11_COLUMNS_n(d_columns_n),
        .E4_pin12_R_VID_27K(d_27k),.F4_pin11_R_VID_22K(d_22k),
        .F4_pin6_R_VID_820(d_820),.VIDEO_LEVEL(level));

    // The same sheet with K7's /Q into the hay-bale gate (HAYBALE_K7_QN = 1,
    // trace U14's alternative, chosen in wheels_game from photos of a real
    // screen). Only its hay-bale lines are checked; the comparison above
    // keeps the drawn Q.
    wheels_course #(.HAYBALE_K7_QN(1)) dut_qn(
        .clk(clk),.C3_pin5_CLK(CLK),.M7_pin9_32H(h_hi[1]),.M7_pin11_128H(h_hi[3]),
        .K7_pin6_HRST(hrst),.K2_pin5_VRST_n(vrst_n),.L7_pin9_2V(v_lo[1]),
        .L7_pin8_4V(v_lo[2]),.L7_pin11_8V(v_lo[3]),.L8_pin12_16V(v_hi[0]),
        .L8_pin9_32V(v_hi[1]),.L8_pin11_128V(v_hi[3]),.K4_pin2_2V_n(v2_n),
        .K4_pin12_4V_n(v4_n),.M1_pin6_8V_n(v8_n),.K4_pin10_64V_n(v64_n),
        .K4_pin8_128V_n(v128_n),.F3_pin1_VBLNK(vblnk),.M5_pin6_HBLNK(hblnk),
        .E4_pin8_COMPSYNC_n(csync_n),.A3_pin3_COIN(coin),
        .E10_pin6_IGNTN_n(igntn_n),.A2_pin3_DSPED1(dsped1),
        .F1_pin4_DSPED2(dsped2),.EC16_R_LO_R_E1_12_LO_LOSHFT(loshft),
        .D1_pin3_CRASH(crash),.F6_pin10_RCAR(rcar),.H2_pin6_CCAR(ccar),.NET_K1_PIN2(k1),
        .J10_pin11_SCRVID_n(scrvid_n),.SR_MARKS(1'b0),
        .C3_pin2_CASTOP(),.A4_pin12_SPEED(),.B4_pin3_CAMTN(),
        .B4_pin6_CRMTN(),.E4_pin4_TH(),.J9_pin12_LOAD_n(),
        .J5_pin15_J5RCO(),.J6_pin15_J6RCO(),
        .J6_pin14_13_12_11(),.L5_pin2_WINDOW(),
        .J4_pin6_CRSBR(),.H4_pin8_UPPER_n(),
        .J4_pin8_CRSBL(),.K5_pin8_LOWER_n(),
        .H2_pin8_DGSTY(),.L6_pin11_COLUMNS_n(),
        .E4_pin12_R_VID_27K(),.F4_pin11_R_VID_22K(),
        .F4_pin6_R_VID_820(),.VIDEO_LEVEL());

    reg observe = 0;
    wire [3:0] r_j6;
    sheet_02_reference refm(
        .observe(observe),.A3_pin3_COIN(coin),.E10_pin6_IGNTN_n(igntn_n),
        .D1_pin3_CRASH(crash),.EC16_R_LO_R_E1_12_LO_LOSHFT(loshft),
        .K4_pin8_128V_n(v128_n),.F1_pin4_DSPED2(dsped2),.A2_pin3_DSPED1(dsped1),
        .K2_pin5_VRST_n(vrst_n),.C3_pin5_CLK(CLK),.M7_pin9_32H(h_hi[1]),
        .M7_pin11_128H(h_hi[3]),.K7_pin6_HRST(hrst),.L8_pin11_128V(v_hi[3]),
        .L8_pin9_32V(v_hi[1]),.K4_pin10_64V_n(v64_n),.L8_pin12_16V(v_hi[0]),
        .K4_pin2_2V_n(v2_n),.K4_pin12_4V_n(v4_n),.M1_pin6_8V_n(v8_n),
        .L7_pin11_8V(v_lo[3]),.L7_pin8_4V(v_lo[2]),.L7_pin9_2V(v_lo[1]),
        .F6_pin10_RCAR(rcar),.H2_pin6_CCAR(ccar),.NET_K1_PIN2(k1),.F3_pin1_VBLNK(vblnk),
        .M5_pin6_HBLNK(hblnk),.E4_pin8_COMPSYNC_n(csync_n),
        .J10_pin11_SCRVID_n(scrvid_n),.C3_pin2_CASTOP(),.A4_pin12_SPEED(),
        .B4_pin3_CAMTN(),.B4_pin6_CRMTN(),.E4_pin4_TH(),.J9_pin12_LOAD_n(),
        .J5_pin15_J5RCO(),.J6_pin15_J6RCO(),.J6_pin14_13_12_11(r_j6),
        .L5_pin2_WINDOW(),.J4_pin6_CRSBR(),.H4_pin8_UPPER_n(),.J4_pin8_CRSBL(),
        .K5_pin8_LOWER_n(),.H2_pin8_DGSTY(),.L6_pin11_COLUMNS_n());

    // The reference's power-up state = the module's (INIT defaults)
    initial begin
        #1;
        refm.j5.r = 4'h9; refm.j6.r = 4'h3;
        refm.c3a.r = 1'b0; refm.l5a.r = 1'b0; refm.l5b.r = 1'b0; refm.k7b.r = 1'b0;
        #2 observe = 1;
    end

    wire [41:0] d_all = {
        d_castop, d_speed, d_camtn, d_crmtn, d_th, d_load_n, d_j5rco, d_j6rco,
        d_j6[2:0], d_window, d_crsbr, d_upper_n, d_crsbl, d_lower_n, d_dgsty,
        d_columns_n, d_27k, d_22k, d_820,
        dut.D3_pin6_C3_pin13, dut.C3_pin3_B4_pin5, dut.B4_pin11_E4_pin3,
        dut.L5_pin5_J9_pin1, dut.L6_pin8_L5_pin13, dut.H2_pin11_H2_pin10,
        dut.K7_pin9_HAYBALE_b, dut.HAYBALE_y_K6_pin1, dut.K6_pin6_L6_pin5,
        dut.L6_pin6_E4_pin13, dut.H3_pin13_E3_pin13, dut.H3_pin10_E3_pin12,
        dut.E3_pin8_K1_pin1, dut.K1_pin3_D3_pin1, dut.D3_pin12_E4_pin11,
        dut.F4_pin8_F4_pin12, dut.E4_pin10_F4_pin5, dut.j5};
    wire [41:0] r_all = {
        refm.C3_pin2_CASTOP, refm.A4_pin12_SPEED, refm.B4_pin3_CAMTN,
        refm.B4_pin6_CRMTN, refm.E4_pin4_TH, refm.J9_pin12_LOAD_n,
        refm.J5_pin15_J5RCO, refm.J6_pin15_J6RCO, r_j6[2:0],
        refm.L5_pin2_WINDOW, refm.J4_pin6_CRSBR, refm.H4_pin8_UPPER_n,
        refm.J4_pin8_CRSBL, refm.K5_pin8_LOWER_n, refm.H2_pin8_DGSTY,
        refm.L6_pin11_COLUMNS_n, refm.E4_pin12_R_VID_27K,
        refm.F4_pin11_R_VID_22K, refm.F4_pin6_R_VID_820,
        refm.D3_pin6_C3_pin13, refm.C3_pin3_B4_pin5, refm.B4_pin11_E4_pin3,
        refm.L5_pin5_J9_pin1, refm.L6_pin8_L5_pin13, refm.H2_pin11_H2_pin10,
        refm.K7_pin9_HAYBALE_b, refm.HAYBALE_y_K6_pin1, refm.K6_pin6_L6_pin5,
        refm.L6_pin6_E4_pin13, refm.H3_pin13_E3_pin13, refm.H3_pin10_E3_pin12,
        refm.E3_pin8_K1_pin1, refm.K1_pin3_D3_pin1, refm.D3_pin12_E4_pin11,
        refm.F4_pin8_F4_pin12, refm.E4_pin10_F4_pin5, refm.j5.r};

    reg compare = 0;
    integer errors = 0, compared = 0, fails = 0;
    always @(posedge clk) if (cen_xtal) begin
        if (!compare && refm.H2_pin8_DGSTY !== 1'bx && refm.B4_pin3_CAMTN !== 1'bx
            && refm.H2_pin11_H2_pin10 !== 1'bx && refm.B4_pin6_CRMTN !== 1'bx
            && v == 9'd210)
            compare <= 1;
        if (compare) begin
            compared = compared + 1;
            if (d_all !== r_all) begin
                errors = errors + 1;
                if (errors <= 5)
                    $display("FAIL compare at %0t h=%0d v=%0d: module %h, reference %h, differ %h",
                             $time, h, v, d_all, r_all, d_all ^ r_all);
            end
        end
    end

    // the resistor mix against its formula
    integer level_bad = 0, level_g = 0;
    reg [15:0] level_seen = 16'd0;
    always @(posedge clk) if (cen_xtal && compare) begin
        level_g = (d_27k ? 37 : 0) + (d_22k ? 45 : 0) + (d_820 ? 122 : 0) + (csync_n ? 370 : 0);
        level_seen[{csync_n, d_820, d_22k, d_27k}] = 1'b1;
        if (level !== (level_g * 255 + 287) / 574) begin
            level_bad = level_bad + 1;
            if (level_bad <= 3) $display("VIDEO_LEVEL %0d for g=%0d at h=%0d v=%0d", level, level_g, h, v);
        end
    end

    task check(input cond, input [8*72-1:0] what);
        if (!cond) begin
            fails = fails + 1;
            $display("FAIL behaviour: %0s (at %0t, h=%0d v=%0d)", what, $time, h, v);
        end
    endtask

    // ---- raster bookkeeping on pxl_cen (the module's settled pixel) -----------
    integer frame = 0;
    integer load_h = -1;              // H count of the /LOAD pulse on line 150
    integer upper_bad = 0, lower_bad = 0, dg_bad = 0, win_bad = 0;
    integer col_edges = 0, col_last = -1, col_bad = 0;
    reg last_col = 1;
    integer hay_q_bad = 0, hay_qn_bad = 0, hay_q_lines = 0, hay_qn_lines = 0;
    always @(posedge clk) if (pxl_cen && compare) begin
        // hay-bale gate, mid-line outside the course (?DG-STY high): low on
        // lines 10-15 of every 16 with Q, on lines 8-9 with /Q (U14)
        if (h == 300 && (v > 208 || v < 64)) begin
            if (!dut.HAYBALE_y_K6_pin1 != (v[3:0] >= 4'd10)) hay_q_bad = hay_q_bad + 1;
            if (!dut_qn.HAYBALE_y_K6_pin1 != (v[3:0] == 4'd8 || v[3:0] == 4'd9)) hay_qn_bad = hay_qn_bad + 1;
            if (!dut.HAYBALE_y_K6_pin1) hay_q_lines = hay_q_lines + 1;
            if (!dut_qn.HAYBALE_y_K6_pin1) hay_qn_lines = hay_qn_lines + 1;
        end
        if (v == 9'd150 && !d_load_n) load_h = h;
        // boundaries: low exactly on lines 64-65 and 206-207 (any H)
        if (!d_upper_n != (v == 64 || v == 65)) upper_bad = upper_bad + 1;
        if (!d_lower_n != (v == 206 || v == 207)) lower_bad = lower_bad + 1;
        // the latch, away from the boundary lines: low inside the course
        if (h == 300 && v > 66 && v < 206 && d_dgsty !== 1'b0) dg_bad = dg_bad + 1;
        if (h == 300 && (v > 208 || v < 64) && d_dgsty !== 1'b1) dg_bad = dg_bad + 1;
        // window: closed from just after H RST to H 160, open from 161 to
        // the end of the line (H RST ends two half pixels into count 0)
        if (v == 100 && ((h > 1 && h < 159 && d_window) || (h > 161 && !d_window))) begin
            win_bad = win_bad + 1;
            if (win_bad <= 3) $display("window %b at h=%0d", d_window, h);
        end
        // columns on line 100 inside the window: 16 pixels between edges
        if (v == 100 && h > 170) begin
            if (d_columns_n != last_col) begin
                if (col_last >= 0 && h - col_last != 16) col_bad = col_bad + 1;
                col_last = h; col_edges = col_edges + 1;
            end
        end
        if (v != 100) col_last = -1;
        last_col = d_columns_n;
    end

    task wait_line(input integer line);
        begin
            @(posedge clk); while (!(pxl_cen && v == line && h == 9'd200)) @(posedge clk);
            #1;   // just after a cen_xtal: inputs set now settle before the next one
        end
    endtask
    task next_frame; begin wait_line(240); frame = frame + 1; end endtask

    integer prev_load_h, shift, k;
    initial begin
        // ---- game over: C3 held clear by D3.6
        next_frame;
        while (!compare) next_frame;
        next_frame;
        check(d_castop === 1'b1, "CASTOP high in game over (TP17)");
        check(dut.D3_pin6_C3_pin13 === 1'b0, "D3.6 low in game over (TP16)");
        check(d_camtn === 1'b0, "CAMTN low when stopped and no speed");
        // ---- the game: /IGNTN low; LO SHFT sets C3 on the next /128(V) fall
        igntn_n = 0; loshft = 1;
        next_frame;
        check(dut.D3_pin6_C3_pin13 === 1'b1, "D3.6 high in the game (TP16)");
        check(d_castop === 1'b0, "CASTOP low after LO SHFT in the game");
        loshft = 0;
        // ---- speed zero: the course stands still
        bar = 0;
        next_frame; prev_load_h = load_h;
        next_frame;
        check(load_h == prev_load_h && load_h >= 0, "speed zero: course stands still");
        check(d_camtn === 1'b0, "CAMTN low with no speed pulse yet");
        // ---- speeds 5 and 37: the course moves bar pixels a frame
        for (k = 0; k < 2; k = k + 1) begin
            bar = k ? 37 : 5;
            next_frame; prev_load_h = load_h;
            next_frame;
            shift = (load_h - prev_load_h + 455) % 455;
            $display("speed bar %0d lines: course moved %0d pixels in a frame", bar, shift);
            check(shift == bar, "course moves one pixel per speed-bar line (trace U2)");
            check(d_camtn === 1'b1, "CAMTN latched high after a speed pulse");
            check(d_th === 1'b1, "TH high outside the speed bar (TP19)");
        end
        // ---- random car inputs, and a crash
        random_cars = 1;
        next_frame;
        crash = 1; repeat (20) @(posedge clk); #1 crash = 0;
        repeat (20) @(posedge clk);
        check(d_castop === 1'b1, "CASTOP high after a crash (TP17)");
        next_frame;
        check(d_castop === 1'b1, "CASTOP stays high without LO SHFT");
        check(d_camtn === 1'b0, "CAMTN low again when stopped, outside the bar");
        random_cars = 0;

        check(upper_bad == 0, "upper boundary on lines 64-65 only");
        check(lower_bad == 0, "lower boundary on lines 206-207 only");
        check(dg_bad == 0, "?DG-STY low inside the course, high outside");
        check(win_bad == 0, "course window opens at H count 160");
        check(col_edges > 10 && col_bad == 0, "columns 16 pixels wide in the window");
        check(hay_q_lines > 50 && hay_q_bad == 0, "hay bales on lines 10-15 of 16 with K7 Q");
        check(hay_qn_lines > 20 && hay_qn_bad == 0, "hay bales on lines 8-9 of 16 with K7 /Q (U14)");
        check(compared > 1000000, "enough half pixels compared");
        check(level_bad == 0, "VIDEO_LEVEL = round(g x 255 / 574)");
        $display("VIDEO_LEVEL checked for wire states %b ({270, 820, 2.2K, 2.7K} = bit index)", level_seen);
        $display("compared %0d half pixels over %0d frames, %0d mismatches; %0d behaviour failures",
                 compared, frame, errors, fails);
        if (errors == 0 && fails == 0) $display("PASS tb_sheet_02");
        $finish;
    end
endmodule
