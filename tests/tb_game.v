// The whole board: wheels_game with the eleven sheet modules joined. docs/GAME_TOP.md lists the joins.
// sources: rtl/wheels_game.v rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_testpat.v rtl/wheels_course.v rtl/wheels_rcar_v.v rtl/wheels_rcar_h.v rtl/wheels_rcar_prog.v rtl/wheels_audio.v rtl/wheels_score.v rtl/wheels_ccar.v rtl/wheels_credit.v rtl/wheels_speed.v rtl/wheels_extplay.v rtl/wheels_srpanel.v rtl/wheels_gearosd.v rtl/wheels_motor.v rtl/wheels_crash.v rtl/wheels_sndmix.v rtl/wheels_flip.v
// top: tb_game
// slow
//
// Ten frames at the core's own clock (Icarus takes several minutes), with
// test_pattern low, so the picture is the board's. The cabinet: a coin in
// frames 1-2, start pressed in frame 4, the pedal floored from frame 5,
// the wheel at 0 in frames 6-7 and at 255 in frames 8-9.
//
// Checked on every pixel (pxl_cen), at the game top's ports and inside it:
//   - the raster, as tests/tb_testpat.v checks it: 455-pixel lines with a
//     32-pixel H sync and 374 unblanked pixels, 262-line frames with a
//     4-line V sync and 246 unblanked lines; nothing in blanking;
//   - the picture is VIDEO_LEVEL of sheet 2 as a brightness: black at
//     164, on the same pixel as sheet 1's blanking; as grey in frames 0-2
//     (grey_picture = 1), in shades of green from frame 3 (red 5/16, blue
//     10/16 of green; 23 November 2026, first red none and blue 7/16);
//     scaled linearly in frames 0-1 (linear_levels = 1), lifted from
//     frame 2: round(15 x ((level - 164) / 91)^0.45), worked out here in
//     real arithmetic; both scales must
//     light pixels, and lifted the 2.2K shoulders (level 184) must be 8
//     (6 at the 75 % brightness below);
//   - the brightness: full in frames 0-5, the default
//     75 % from frame 6: the level the lines above want, scaled to
//     round(x 12 / 16) before it is coloured, and some pixels in frames
//     6-9 dimmed;
//   - the joins the drawing does not settle, with the defaults of
//     wheels_game (docs/GAME_TOP.md): sheet 4's four CRY inputs are sheet
//     3's cut-off outputs, TR is TH, F12 pin 9 is /ST XPLY, sheet 3's D is
//     D1 (settled; D4 until 24 November 2026), sheet 8's D
//     is high, `10` is low, TRIPP is /IGNTN, L9 pin 10 is /H RST (now
//     drawn, sheet 7 U9), K1 pin 2 is sheet 6's S6OUTL (low outside a
//     crash: the crash flash), sheet 9's L9 clock is sheet 2's
//     CRMTN (L9_CLK_CRMTN = 1, U10; 24 November 2026);
//   - R CAR only inside an R car window (D3.8 low): with decision 6 a row
//     of sheet 4's matrix is chosen only inside a window;
//   - C CAR only on H counts 320-351 (the stand-in window of K6,
//     CCAR_H_STANDIN = 2: placed from photos, docs/SPEED_RACE.md);
//   - the GAME TIME pot's "Default" (time_pot = 0) is 140K: M10's high
//     time 4 020 219 pixels, 70.0 s of game time (sheet 9's 250K gave 117.9 s);
// and, once per frame:
//   - ACTIVE after the coin (TP137), IGNTN after start (TP141);
//   - sheet 3's D (car 2's sideways step when W V = 0 1, through C8) is
//     high one frame in four and never two frames running: car 2 then
//     steps evenly, 1 frame in 4, as the Speed Race DVD's R cars do; D4
//     made it step 4 frames and stand 4;
//   - the C car's first line moves down with the wheel: M2's time is
//     1 402 + 254.5 x steer pixels, so between steer 0 and steer 255 the
//     band end moves by 115 lines (from line 63 to the reset line 178).
`timescale 1ns/1ps

module tb_game;
    reg clk = 0;
    always #8.730159 clk = ~clk;    // 57.272727 MHz

    reg        coin = 0, start = 0, grey_pic = 1, lin_lv = 1;
    reg  [1:0] pk = 2'd3;                    // brightness: full, then 75 % from frame 6
    reg  [7:0] gas = 0, steer = 128;
    wire pxl2_cen, pxl_cen, hsync, vsync, hblank, vblank;
    wire [3:0] r, g, b;
    wheels_game u(
        .clk(clk),.coin(coin),.start(start),.tilt(1'b0),.gas(gas),.steer(steer),
        .gear_high(1'b0),.dip(8'b0000_1000),.jp7_to_8(1'b0),.jp1_to_2(1'b0),.jp4_to_5(1'b0),.test_pattern(1'b0),.grey_picture(grey_pic),.linear_levels(lin_lv),.brightness(pk),.speedrace(1'b0),.speed_pot(3'd0),.time_pot(3'd0),.champion(1'b0),.gear_osd(1'b0),.flip(1'b0),
        .pxl2_cen(pxl2_cen),.pxl_cen(pxl_cen),
        .HSync(hsync),.VSync(vsync),.HBlank(hblank),.VBlank(vblank),
        .red(r),.green(g),.blue(b));
    wire [8:0] h = {u.J3_pin5_256H, u.M7_pin12_9_8_11_H, u.M8_pin12_9_8_11_H};
    wire [8:0] v = {u.J3_pin3_256V, u.L8_pin12_9_8_11_V, u.L7_pin12_9_8_11_V};

    integer errors = 0, frames = 0;
    task fail(input [8*96-1:0] what);
        begin
            errors = errors + 1;
            if (errors < 20) $display("FAIL %0s at frame %0d h=%0d v=%0d", what, frames, h, v);
        end
    endtask

    // ---- the joins, on every pixel ------------------------------------------
    always @(posedge clk) if (pxl_cen) begin
        if (u.u_rcar_h.A5_pin15_CRY1 !== u.u_rcar_v.D3_pin8_D3_PIN8)  fail("CRY 1 is not D3.8");
        if (u.u_rcar_h.A6_pin15_CRY2 !== u.u_rcar_v.D5_pin12_D5_PIN12) fail("CRY 2 is not D5.12");
        if (u.u_rcar_h.A7_pin15_CRY3 !== u.u_rcar_v.D5_pin6_D5_PIN6)  fail("CRY 3 is not D5.6");
        if (u.u_rcar_h.NET_CRY4IN    !== u.u_rcar_v.D5_pin8_D5_PIN8)  fail("CRY 4 in is not D5.8");
        if (u.u_rcar_h.NET_TR        !== u.u_course.E4_pin4_TH)       fail("TR is not TH");
        if (u.u_credit.NET_START_n   !== u.u_extplay.SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n)
            fail("F12 pin 9 is not /ST XPLY");
        if (u.u_rcar_v.NET_D         !== u.u_rcar_h.E4_pin6_D1)       fail("sheet 3's D is not D1");
        if (u.u_ccar.NET_D           !== 1'b1)                        fail("sheet 8's D is not high");
        if (u.u_rcar_v.NET_10        !== 1'b0)                        fail("10 is not low");
        if (u.u_audio.NET_TRIPP      !== u.u_credit.E10_pin6_IGNTN_n) fail("TRIPP is not /IGNTN");
        if (u.u_audio.EC15_R_HI_C_Z_HI_HISHFT !== u.EC15_R_HI_C_Z_HI_HISHFT) fail("score oscillator HI SHFT is not the shifter's");
        if (u.u_score.K7_pin5_HRST_n !== u.u_timing.K7_pin5_HRST_n)   fail("L9 pin 10 is not /H RST");
        if (u.u_course.NET_K1_PIN2   !== u.u_audio.F3_pin13_S6OUTL)   fail("K1 pin 2 is not S6OUTL");
        if (u.u_credit.B4_pin3_CAMTN !== u.u_course.B4_pin6_CRMTN)    fail("L9's clock is not CRMTN");
        if (u.E4_pin2_B2OUT_n && u.u_course.NET_K1_PIN2 !== 1'b0)    fail("K1 pin 2 high outside the crash pulse");
        // drawn joins between sheets, spot checks of the wiring
        if (u.u_course.H2_pin6_CCAR  !== u.u_ccar.H2_pin6_CCAR)       fail("C CAR");
        if (u.u_course.F6_pin10_RCAR !== u.u_rcar_h.F6_pin10_RCAR)    fail("R CAR");
        if (u.u_course.D1_pin3_CRASH !== u.u_audio.D1_pin3_CRASH)     fail("CRASH");
        if (u.u_course.J10_pin11_SCRVID_n !== u.u_score.J10_pin11_SCRVID_n) fail("/SCRVID");
        if (u.u_score.F3_pin10_GTSCR !== u.u_audio.F3_pin10_GTSCR)    fail("GTSCR");
        if (u.u_ccar.JP7_ACTIVE      !== u.u_credit.JP7_ACTIVE)       fail("ACTIVE");
        // R CAR only inside a window, C CAR only in K6's stand-in window
        if (u.F6_pin10_RCAR && u.u_rcar_v.D3_pin8_D3_PIN8)             fail("R CAR outside every R car window");
        if (u.H2_pin6_CCAR && (h < 9'd320 || h > 9'd351))              fail("C CAR outside H 320-351");
    end

    // ---- the raster and the picture -------------------------------------------
    integer px = 0, hs_len = 0, act_line = 0, lines = 0, vs_lines = 0, act_lines = 0;
    integer act_px = 0, hs_edges = 0, lit_px = 0, ccar_px = 0, rcar_px = 0;
    reg hs_d = 0, vs_d = 0, lhbl_d = 0;
    reg [3:0] want_grey = 0;
    integer grey_px = 0, green_px = 0, lin_px = 0, lift_px = 0, shoulder_px = 0, held_px = 0;
    wire [3:0] want_held = (pk == 2'd3) ? want_grey : (want_grey * 12 + 8) / 16;
    wire lhbl = ~hblank, lvbl = ~vblank;
    wire [7:0] lvl = u.VIDEO_LEVEL;
    integer ccar_top = -1, top_steer0 = -1, top_steer255 = -1;
    reg [3:0] d_hist = 4'd0;    // sheet 3's D, the last four frames
    integer   d_seen = 0;
    always @(posedge clk) if (pxl_cen) begin
        // the level of this pixel (want_grey is combinational), as grey or
        // in shades of green
        if (grey_pic) begin
            if (r !== want_held || g !== want_held || b !== want_held) fail("picture is not VIDEO_LEVEL as grey");
            grey_px <= grey_px + (want_grey != 0);
        end else begin
            if (r !== (want_held * 5 + 8) / 16 || g !== want_held || b !== (want_held * 10 + 8) / 16) fail("picture is not VIDEO_LEVEL in shades of green");
            green_px <= green_px + (want_grey != 0);
        end
        if (pk != 2'd3 && want_held != want_grey) held_px <= held_px + 1;
        if (lin_lv) lin_px <= lin_px + (want_grey != 0);
        else        lift_px <= lift_px + (want_grey != 0);
        if (!lin_lv && !hblank && !vblank && lvl == 8'd184) begin
            if (g !== ((pk == 2'd3) ? 4'd8 : 4'd6)) fail("lifted 2.2K shoulder is not 8 (6 at 75 %)");
            shoulder_px <= shoulder_px + 1;
        end
    end
    always @* begin
        want_grey = (hblank || vblank) ? 4'd0
                   : (lvl <= 8'd164) ? 4'd0
                   : !lin_lv ? $rtoi($floor(15.0 * ((lvl - 164) / 91.0) ** 0.45 + 0.5))
                   : (((lvl - 8'd164) * 15 + 45) / 91 > 15) ? 4'd15
                   : ((lvl - 8'd164) * 15 + 45) / 91;
    end
    always @(posedge clk) if (pxl_cen) begin
        if ((!lhbl || !lvbl) && (r != 0 || g != 0 || b != 0)) fail("colour in blanking");
        if (lhbl && lvbl && g != 0) lit_px <= lit_px + 1;
        if (u.H2_pin6_CCAR) begin
            ccar_px <= ccar_px + 1;
            if (ccar_top < 0) ccar_top = v;
        end
        if (u.F6_pin10_RCAR) rcar_px <= rcar_px + 1;

        px <= px + 1;
        if (hsync) hs_len <= hs_len + 1;
        if (lhbl && lvbl) begin act_px <= act_px + 1; act_line <= act_line + 1; end
        lhbl_d <= lhbl;
        hs_d <= hsync;
        vs_d <= vsync;
        if (lhbl && !lhbl_d && lvbl) act_lines <= act_lines + 1;
        if (hsync && !hs_d) begin
            hs_edges <= hs_edges + 1;
            if (hs_edges > 0) begin
                if (px != 455) fail("line length");
                if (frames > 0 && act_line != 0 && act_line != 374) fail("unblanked pixels in a line");
            end
            px <= 1;
            act_line <= 0;
            lines <= lines + 1;
            if (vsync) vs_lines <= vs_lines + 1;
        end
        if (!hsync && hs_d) begin
            if (hs_edges > 0 && hs_len != 32) fail("H sync length");
            hs_len <= 0;
        end
        if (vsync && !vs_d) begin
            if (frames > 0) begin
                if (lines != 262) fail("frame length");
                if (act_px != 374 * 246) fail("unblanked pixels in a frame");
                if (act_lines != 246) fail("unblanked lines");
            end
            $display("frame %0d: ACTIVE %b IGNTN %b steer %0d, C car from line %0d (%0d px), R car %0d px, lit %0d px",
                     frames, u.JP7_ACTIVE, u.E10_pin5_IGNTN, steer, ccar_top, ccar_px, rcar_px, lit_px);
            // the frame that ends here began at the edge where frames
            // took its value; the wheel changes at that edge, before
            // M2's trigger on line 60. Frame 7 has the wheel at 0 since
            // frame 6, frame 10 at 255 since frame 8.
            if (frames == 7)  top_steer0   = ccar_top;
            if (frames == 10) top_steer255 = ccar_top;
            // sheet 3's D in the frame that ends here (it changes at V RST)
            if (frames > 0) begin
                d_hist = {d_hist[2:0], u.u_rcar_v.NET_D};
                d_seen = d_seen + 1;
                if (d_seen >= 2 && d_hist[1:0] == 2'b11) fail("sheet 3's D high two frames running");
                if (d_seen >= 4 && d_hist == 4'b0000)    fail("sheet 3's D low four frames running");
            end
            frames <= frames + 1;
            lines <= 0;
            act_px <= 0;
            act_lines <= 0;
            lit_px <= 0;
            ccar_px <= 0;
            rcar_px <= 0;
            ccar_top = -1;
        end
        if (!vsync && vs_d && frames > 0) begin
            if (vs_lines != 4) fail("V sync length");
            vs_lines <= 0;
        end
    end

    // ---- the cabinet ----------------------------------------------------------
    integer active_seen = 0, ignt_seen = 0;
    initial begin
        wait (frames == 1);  coin = 1;
        wait (frames == 2);  lin_lv = 0;
        wait (frames == 3);  coin = 0; grey_pic = 0;
        wait (frames == 4);
        if (u.JP7_ACTIVE) active_seen = 1;
        start = 1;
        wait (frames == 5);  start = 0; gas = 8'd255;
        wait (frames == 6);  steer = 8'd0; pk = 2'd0;
        if (u.E10_pin5_IGNTN) ignt_seen = 1;
        wait (frames == 8);  steer = 8'd255;
        wait (frames == 11);
        @(posedge clk);
        if (!active_seen) begin errors = errors + 1; $display("FAIL no ACTIVE after the coin (TP137)"); end
        if (!ignt_seen)   begin errors = errors + 1; $display("FAIL no IGNTN after start (TP141)"); end
        if (u.u_credit.m10_th !== 28'd4020219 || u.u_credit.m10_th1 !== 28'd6330750 || u.u_credit.m10_thx !== 28'd1800284) begin
            errors = errors + 1; $display("FAIL M10 times %0d %0d %0d at the default, want 140K: 6330750 4020219 1800284",
                                          u.u_credit.m10_th1, u.u_credit.m10_th, u.u_credit.m10_thx);
        end
        if (held_px == 0) begin errors = errors + 1; $display("FAIL no pixel dimmed at the default brightness"); end
        if (grey_px == 0 || green_px == 0) begin errors = errors + 1; $display("FAIL a picture mode had no lit pixel (grey %0d, green %0d)", grey_px, green_px); end
        if (lin_px == 0 || lift_px == 0 || shoulder_px == 0) begin
            errors = errors + 1; $display("FAIL a level scale had no lit pixel (linear %0d, lifted %0d, lifted shoulders %0d)", lin_px, lift_px, shoulder_px);
        end
        $display("C car first line: %0d at steer 0, %0d at steer 255", top_steer0, top_steer255);
        if (top_steer0 < 0 || top_steer255 < 0) begin
            errors = errors + 1; $display("FAIL no C car");
        end else if (top_steer255 - top_steer0 < 110 || top_steer255 - top_steer0 > 120) begin
            errors = errors + 1; $display("FAIL the C car moves %0d lines with the wheel, want 110-120", top_steer255 - top_steer0);
        end
        if (errors == 0) $display("PASS game top: eleven sheets joined, raster, picture, joins, coin, start and wheel");
        else $display("FAIL game top: %0d errors", errors);
        $finish;
    end
endmodule
