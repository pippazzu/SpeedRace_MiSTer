// The game top with speedrace = 1: the Speed Race stand-ins (NOT ORIGINAL
// CIRCUITRY; rtl/wheels_game.v, docs/SPEED_RACE.md "The Speed Race MRA").
// sources: rtl/wheels_game.v rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_testpat.v rtl/wheels_course.v rtl/wheels_rcar_v.v rtl/wheels_rcar_h.v rtl/wheels_rcar_prog.v rtl/wheels_audio.v rtl/wheels_score.v rtl/wheels_ccar.v rtl/wheels_credit.v rtl/wheels_speed.v rtl/wheels_extplay.v rtl/wheels_srpanel.v rtl/wheels_gearosd.v rtl/wheels_motor.v rtl/wheels_crash.v rtl/wheels_sndmix.v rtl/wheels_flip.v
// top: tb_speedrace
// slow
//
// Thirteen frames, with SR_HALF_FRAMES = 3 and SR_SLOW_FRAMES = 1 (27 and
// 7 in the core) to keep it short. The cabinet: a coin in frames 1-2 and
// never the start button; the pedal half pressed (gas 100) in frame 4, at
// 200 in frames 5-9, released from frame 10; the gear button held high.
//
// Checked on every pixel:
//   - sheet 2's course window (L5) is open on every visible pixel: no
//     dark strip;
//   - sheet 2 gets /SCRVID high: sheet 7's digits are not drawn;
//   - the shifter stays in low gear whatever the gear input, the score
//     oscillator (sheet 6) included, and sheet 7's score counter takes its
//     pulses from the game top's distance count (SR_SCORE_DIST, 11 December
//     2026; tb_srscore checks the count);
//   - the pedal reaches sheet 10 as 0 or 255 (a switch at gas 128);
//   - sheet 10's speed pot is setting 8 (34.4K) with speed_pot = 0, and
//     sheet 9's GAME TIME pot follows time_pot;
//   - the panel: inside the score box (x 24-50, y 41-72 in the cabinet's
//     view), between games in the GAME OVER box (x 204-220, y 68-80) and on
//     the ring's 16 pixels the picture is black or white only
//     (red = green = blue, 0 or 15; 23 November 2026, it was red);
//     elsewhere it is the board's level, lifted, as tests/tb_game.v checks it, in
//     white (red = green = blue) on the road lines V 64-207 and in shades
//     of green (red 5/16, blue 10/16 of green) on the shoulder lines V 0-63
//     and 208-261; a lit wheel pixel
//     (C car row A, R car rows 1 and 2) is at most SR_WHEEL_GREY (5; 9 until 23 November 2026, the cars'
//     own level);
//   - the motor gets sheet 10's RPM x 201 / 1024;
//   - the shoulder marks (K6.6) only where J6's QA is 1 and QB, QC are 0:
//     in line with a road-edge dash;
// and per frame:
//   - the speed bar (A4.12 low) is sr_n lines, where sr_n is the half,
//     5, for the first SR_HALF_FRAMES frames after the pedal goes down
//     (with CASTOP low), then the top, 9, then 5 for SR_SLOW_FRAMES frame
//     after letting go, then 0;
//   - at the top the course moves 8 pixels a frame and the R cars 3 (the
//     steps of J9.12 and H11.12 on line 100), as the DVD (docs/SPEED_RACE.md,
//     "The R cars' speed against the player's");
//   - the R cars' own ramp, its DVD table read 40 times
//     faster (SR_RAMP_RATE = 40, the top by frame 3 as the old shortened steps; 1 in the core): while moving off
//     the R cars go slower than the course's bar would move them (a step
//     of -2 or less in a frame with the bar at 5 lines, where the course's
//     bar gives -1), and their step never falls while the pedal is held;
//   - sheet 4's counter moves the R cars one way only: in each
//     frame, of its loads, s or s - 1 (a line-boundary crossing) have TR
//     low, s = |max(sr_nr, 1) - 6|, and E5b is high at a load only when the
//     cars go backwards (sr_nr below 6), then at exactly the loads with TR
//     low. (The board's own wiring has E5b high on 3 loads every frame,
//     and with a forward speed that steps the load point back and forth,
//     which stalls the R cars for about 4 frames every 2.5 s.)
// and once:
//   - the coin alone starts the game: IGNTN rises with start never pressed;
//   - the game time runs from the car's first move, with no crash: sheet
//     9's L9 is set (GTCNT passes M10) by the end, and CASTOP stayed low
//     from the first move on. Its clock is sheet 2's CRMTN (L9_CLK_CRMTN =
//     1, sheet 9 U10); with CAMTN the time stood until the first crash
//     (seen on the MiSTer, 24 November 2026);
//   - CHAMPION, a toggle between games: pressed three times
//     before the coin it is on, off, on; held, a press counts once;
//   - CHAMPION chosen before the coin: in the game both added-car lines
//     into sheet 5 are low (the 400-point traffic);
//   - GAME TIME at 150K scales M10's high time to 4278588 pixels
//     (6 862 276 x 165.6K / 265.6K).
// A picture of frame 6 is written to build/tests/speedrace_frame6.pgm.
`timescale 1ns/1ps

module tb_speedrace;
    reg clk = 0;
    always #8.730159 clk = ~clk;    // 57.272727 MHz

    reg        coin = 0, champ_btn = 0;
    reg  [7:0] gas = 0;
    wire pxl2_cen, pxl_cen, hsync, vsync, hblank, vblank;
    wire [3:0] r, g, b;
    wheels_game #(.SR_HALF_FRAMES(3), .SR_SLOW_FRAMES(1),
                  .SR_RAMP_RATE(40)) u(
        .clk(clk),.coin(coin),.start(1'b0),.tilt(1'b0),.gas(gas),.steer(8'd128),
        .gear_high(1'b1),.dip(8'b0000_1000),.jp7_to_8(1'b0),.jp1_to_2(1'b0),.jp4_to_5(1'b0),
        .test_pattern(1'b0),.grey_picture(1'b0),.linear_levels(1'b0),.brightness(2'd3),.speedrace(1'b1),.speed_pot(3'd0),.time_pot(3'd3),.champion(champ_btn),.gear_osd(1'b1),.flip(1'b0),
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

    // the board's level as the game top shows it, lifted (tests/tb_game.v)
    wire [7:0] lvl = u.VIDEO_LEVEL;
    reg  [3:0] want_grey;
    always @* begin
        want_grey = (hblank || vblank) ? 4'd0
                   : (lvl <= 8'd164) ? 4'd0
                   : $rtoi($floor(15.0 * ((lvl - 164) / 91.0) ** 0.45 + 0.5));
    end
    wire [8:0] x = 9'd261 - v, y = h - 9'd80;
    wire in_box = (x >= 24 && x <= 50 && y >= 41 && y <= 72) || u.u_srpanel.led_here
                || u.u_srpanel.tick || u.u_srpanel.xp_box || u.u_srpanel.p2_box || u.u_srpanel.ch_box
               || (!u.E10_pin5_IGNTN && x >= 204 && x <= 220 && y >= 68 && y <= 80);   // GAME OVER
    wire side   = (v < 9'd64) || (v > 9'd207);

    integer panel_px = 0, frame_fd = 0, wheel_px = 0, mark_px = 0;
    wire [3:0] want_px = (u.sr_wheel && want_grey > 4'd5) ? 4'd5 : want_grey;
    wire signed [25:0] rpm_x = u.C1_pin5_RPM * 26'sd201;
    // the speed bar: lines of this frame with A4.12 low
    integer bar_lines = 0;
    reg     bar_line = 0, hb_d = 0;
    // the per-frame record from the pedal going down
    integer seq [0:15];
    integer nseq = 0, n_frame = 0;
    reg     vr_d = 0;
    // once a frame, at V RST: the bar just drawn against the sr_n it was
    // drawn with (taken when the last V RST ended)
    // where sheet 2's course /LOAD (J9.12) and sheet 4's R car LOAD (H11.12)
    // fall on line 100, per frame: their steps are the course's and the R
    // cars' movement in pixels a frame (docs/SPEED_RACE.md, "The R cars'
    // speed against the player's": 8 and 3 at the top, as the DVD)
    integer cl_h = 0, rl_h = 0, cl_p = 0, rl_p = 0;
    integer cstep [0:15];
    integer rstep [0:15];
    reg     cl_d = 1, rl_d = 1;
    // sheet 4's loads, per frame
    integer ld_tr = 0, ld_e5 = 0, ld_both = 0, nr_frame = 0, sm, ck_seen = 0;
    reg     ck_d = 0;
    always @(posedge clk) begin
        ck_d <= u.u_rcar_h.C3_pin5_CLK;
        if (u.u_rcar_h.C3_pin5_CLK && !ck_d && !u.u_rcar_h.H11_pin12_LOAD_n) begin
            if (!u.u_rcar_h.tr_d) ld_tr = ld_tr + 1;
            if (u.u_rcar_h.E5_pin5_F5_pin4) ld_e5 = ld_e5 + 1;
            if (!u.u_rcar_h.tr_d && u.u_rcar_h.E5_pin5_F5_pin4) ld_both = ld_both + 1;
        end
    end
    always @(posedge clk) begin
        cl_d <= u.u_course.J9_pin12_LOAD_n; rl_d <= u.u_rcar_h.H11_pin12_LOAD_n;
        if (v == 9'd100 && cl_d && !u.u_course.J9_pin12_LOAD_n) cl_h = h;
        if (v == 9'd100 && rl_d && !u.u_rcar_h.H11_pin12_LOAD_n) rl_h = h;
    end
    always @(posedge clk) if (pxl_cen) begin
        vr_d <= u.K2_pin6_VRST;
        if (u.K2_pin6_VRST && !vr_d) begin
            if (frames > 1 && bar_lines != n_frame) fail("speed bar is not sr_n lines");
            if (frames > 1) begin
                sm = (nr_frame < 1 ? 1 : nr_frame) - 6;
                if (sm < 0) begin
                    sm = -sm;
                    if (ld_e5 != ld_both || ld_e5 != ld_tr) fail("R cars backwards: E5b not at exactly the TR-low loads");
                end else if (ld_e5 != 0) fail("R cars forwards or still: E5b high at a load");
                if (ld_tr != sm && ld_tr != sm - 1) fail("sheet 4: TR-low loads are not |s|");
            end
            ld_tr = 0; ld_e5 = 0; ld_both = 0;
            if (frames >= 5 && nseq < 16) begin
                seq[nseq]   = bar_lines;
                cstep[nseq] = (cl_h - cl_p + 455) % 455;
                rstep[nseq] = (rl_h - rl_p + 455 + 227) % 455 - 227;
                nseq = nseq + 1;
            end
            cl_p = cl_h; rl_p = rl_h;
            bar_lines = 0;
        end
        if (!u.K2_pin6_VRST && vr_d) begin n_frame = u.sr_n; nr_frame = u.sr_nr; end
    end
    reg ig_seen = 0;
    always @(posedge clk) if (pxl_cen) begin
        if (!hblank && !vblank) begin
            if (u.u_course.L5_pin2_WINDOW_r !== 1'b1 && frames > 0) fail("course window closed (dark strip)");
            if (in_box) begin
                if (g !== r || b !== r || (r !== 4'd0 && r !== 4'd15)) fail("panel not black and white");
                if (r != 0) panel_px = panel_px + 1;
            end else if (side && (r !== (want_px * 5 + 8) / 16 || g !== want_px || b !== (want_px * 10 + 8) / 16))
                fail("shoulder is not the board's picture in green");
            else if (!side && (r !== want_px || g !== want_px || b !== want_px))
                fail("road is not the board's picture in white");
            if (u.sr_wheel && want_grey != 0) wheel_px = wheel_px + 1;
            if (frame_fd != 0) $fwrite(frame_fd, "%c", {r | g, 4'h0});
        end
        if (u.u_course.J10_pin11_SCRVID_n !== 1'b1)  fail("sheet 2 sees /SCRVID low");
        if (u.EC16_R_LO_R_E1_12_LO_LOSHFT !== 1'b1)  fail("not in low gear");
        if (u.EC15_R_HI_C_Z_HI_HISHFT !== 1'b0)      fail("HI SHFT high");
        if (u.u_speed.EC15_R_HI_C_Z_HI_HISHFT !== 1'b0) fail("sheet 10 sees HI SHFT high");
        if (u.u_audio.EC15_R_HI_C_Z_HI_HISHFT !== 1'b0) fail("score oscillator sees HI SHFT high");
        if (u.u_score.F3_pin10_GTSCR !== u.sr_gtscr)
            fail("sheet 7's score pulses are not SR_SCORE_DIST's");
        if (u.u_speed.EC18_R_ACC_N1_R_ACC_D_ACCELERATOR !== (gas >= 128 ? 8'd255 : 8'd0))
            fail("pedal is not a switch");
        if (u.u_speed.VR_A2_SEL !== 4'd8)            fail("speed pot is not 34.4K");
        if (u.u_credit.GT_POT_SEL !== 3'd3)          fail("GAME TIME pot not passed");
        if (u.E10_pin5_IGNTN) ig_seen = 1;
        if (u.E10_pin5_IGNTN && (u.u_rcar_prog.C12_pin2_ADCR1 !== 1'b0 || u.u_rcar_prog.E12_pin4_ADCR2 !== 1'b0))
            fail("CHAMPION race without both added-car lines low");
        if (u.E10_pin5_IGNTN && !u.sr_champ) fail("CHAMPION not chosen");
        if (u.u_motor.C1_pin5_RPM !== rpm_x[25:10]) fail("motor RPM is not RPM x 201/1024");
        if (u.u_course.K6_pin6_L6_pin5) begin
            mark_px = mark_px + 1;
            if (u.u_course.j6[2:0] !== 3'b001) fail("shoulder mark not in line with a dash");
        end
        if (!u.u_course.A4_pin12_SPEED) bar_line = 1;
        hb_d <= hblank;
        if (hblank && !hb_d) begin
            if (bar_line) bar_lines = bar_lines + 1;
            bar_line = 0;
        end
    end

    reg vs_d = 0;
    always @(posedge clk) if (pxl_cen) begin
        vs_d <= vsync;
        if (vsync && !vs_d) begin
            $display("frame %0d: ACTIVE %b IGNTN %b CASTOP %b gas %0d, sr_n %0d, panel %0d px, wheels %0d px, marks %0d px",
                     frames, u.JP7_ACTIVE, u.E10_pin5_IGNTN, u.C3_pin2_CASTOP, gas, u.sr_n, panel_px, wheel_px, mark_px);
            
            if (frame_fd != 0) begin $fclose(frame_fd); frame_fd = 0; end
            if (frames == 5) begin
                frame_fd = $fopen("build/tests/speedrace_frame6.pgm", "wb");
                if (frame_fd != 0) $fwrite(frame_fd, "P5\n374 246\n255\n");
            end
            frames <= frames + 1;
            panel_px = 0;
        end
    end

    // the car's first move (CAMTN high in a game) and any stop after it
    integer moved = 0, stopped_after = 0;
    always @(posedge clk) if (pxl_cen && u.E10_pin5_IGNTN) begin
        if (u.u_course.B4_pin3_CAMTN) moved = 1;
        if (moved && u.C3_pin2_CASTOP) stopped_after = 1;
    end

    initial begin
        // CHAMPION before the coin: a toggle. Three presses:
        // on, off, on; held presses count once
        #1000 champ_btn = 1;
        #100000 champ_btn = 0;
        #1000 if (u.sr_champ !== 1'b1) begin errors = errors + 1; $display("FAIL CHAMPION's first press did not choose it"); end
        champ_btn = 1;
        #100000 champ_btn = 0;
        #1000 if (u.sr_champ !== 1'b0) begin errors = errors + 1; $display("FAIL CHAMPION's second press did not cancel it"); end
        champ_btn = 1;
        #100000 champ_btn = 0;
        #1000 if (u.sr_champ !== 1'b1) begin errors = errors + 1; $display("FAIL CHAMPION's third press did not choose it again"); end
        wait (frames == 1);  coin = 1;
        wait (frames == 3);  coin = 0;
        wait (frames == 4);  gas = 8'd100;
        wait (frames == 5);  gas = 8'd200;
        wait (frames == 10); gas = 8'd0;
        wait (frames == 13);
        @(posedge clk);
        if (!ig_seen) begin errors = errors + 1; $display("FAIL the coin did not start the game"); end
        if (wheel_px == 0) begin errors = errors + 1; $display("FAIL no wheel pixel seen"); end
        if (mark_px == 0)  begin errors = errors + 1; $display("FAIL no shoulder mark seen"); end
        if (!moved) begin errors = errors + 1; $display("FAIL the car never moved"); end
        else if (stopped_after) begin errors = errors + 1; $display("FAIL the car stopped after moving: the game-time check needs a run with no crash"); end
        else if (u.u_credit.L9_pin3_L6_pin1 !== 1'b1) begin
            errors = errors + 1; $display("FAIL L9 not set after the car moved: the game time waits for a crash");
        end
        // frames 5-12 with CASTOP low: the bar seen at the end of each
        $display("speed bar per frame from frame 5: %0d %0d %0d %0d %0d %0d %0d %0d", seq[0], seq[1], seq[2], seq[3], seq[4], seq[5], seq[6], seq[7]);
        $display("course step per frame:            %0d %0d %0d %0d %0d %0d %0d %0d", cstep[0], cstep[1], cstep[2], cstep[3], cstep[4], cstep[5], cstep[6], cstep[7]);
        $display("R car step per frame:             %0d %0d %0d %0d %0d %0d %0d %0d", rstep[0], rstep[1], rstep[2], rstep[3], rstep[4], rstep[5], rstep[6], rstep[7]);
        // the pedal goes down in frame 5 and up in frame 10 (CASTOP low):
        // 5 for three frames, 9 until the release, 5 for one frame, then 0
        begin : profile
            integer i, k, n4, n8, after, c8, r3;
            k = 0;
            while (k < nseq && seq[k] == 0) k = k + 1;
            n4 = 0; while (k < nseq && seq[k] == 5) begin n4 = n4 + 1; k = k + 1; end
            n8 = 0; while (k < nseq && seq[k] == 9) begin n8 = n8 + 1; k = k + 1; end
            after = (k < nseq) ? seq[k] : -1;
            if (n4 != 3 || n8 < 2 || after != 5 || k + 1 >= nseq || seq[k + 1] != 0) begin
                errors = errors + 1;
                $display("FAIL speed profile: %0d frames at 5, %0d at 9, then %0d", n4, n8, after);
            end
            // top speed: the course 8 pixels a frame (never more), the R
            // cars 3 down the screen, in at least two frames
            c8 = 0; r3 = 0;
            for (i = 0; i < nseq; i = i + 1) begin
                if (cstep[i] == 8) c8 = c8 + 1;
                if (cstep[i] > 8) begin errors = errors + 1; $display("FAIL course step %0d > 8", cstep[i]); end
                if (cstep[i] == 8 && rstep[i] == 3) r3 = r3 + 1;
            end
            // the R cars' ramp
            begin : ramp
                integer slow, j, falls;
                slow = 0; falls = 0;
                for (j = 0; j < nseq; j = j + 1) begin
                    if (seq[j] == 5 && j + 1 < nseq && seq[j + 1] != 0 && rstep[j] <= -2) slow = slow + 1;
                    if (j > 0 && seq[j] == 9 && seq[j - 1] != 0 && rstep[j] < rstep[j - 1]) falls = falls + 1;
                end
                if (slow < 1 || falls != 0) begin
                    errors = errors + 1;
                    $display("FAIL R car ramp: %0d slow frames moving off, %0d falls at the top", slow, falls);
                end
            end
            if (c8 < 2 || r3 < 2) begin
                errors = errors + 1;
                $display("FAIL top speed: %0d frames with the course at 8, %0d with the R cars at 3 too", c8, r3);
            end
            for (i = k + 1; i < nseq; i = i + 1)
                if (seq[i] != 0) begin errors = errors + 1; $display("FAIL bar after stopping"); end
        end
        // GAME TIME at setting 3 (150K): M10's high time x 165.6K / 265.6K
        if (u.u_credit.m10_th !== 28'd4278588) begin
            errors = errors + 1; $display("FAIL M10 high time %0d at 150K, want 4278588", u.u_credit.m10_th);
        end
        if (errors == 0) $display("PASS speedrace: no dark strip, no digits, low gear, score from the distance, pedal switch, pots, panel, start on the coin, game time from the first move, speed profile, R car ramp, sheet 4 one way, motor, grey wheels, marks on a dash");
        else $display("FAIL speedrace: %0d errors", errors);
        $finish;
    end
endmodule
