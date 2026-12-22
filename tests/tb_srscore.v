// Speed Race's score (SR_SCORE_DIST, NOT ORIGINAL CIRCUITRY; rtl/wheels_game.v,
// docs/SPEED_RACE.md "Speed Race's score").
// sources: rtl/wheels_game.v rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_testpat.v rtl/wheels_course.v rtl/wheels_rcar_v.v rtl/wheels_rcar_h.v rtl/wheels_rcar_prog.v rtl/wheels_audio.v rtl/wheels_score.v rtl/wheels_ccar.v rtl/wheels_credit.v rtl/wheels_speed.v rtl/wheels_extplay.v rtl/wheels_srpanel.v rtl/wheels_gearosd.v rtl/wheels_motor.v rtl/wheels_crash.v rtl/wheels_sndmix.v rtl/wheels_flip.v
// top: tb_srscore
// slow
//
// A video of a restored Speed Race cabinet shows the score climbing one
// point every 8 game frames at full speed (7.5 points a second). The core
// counts one point per SR_SCORE_PX = 64 pixels of course: 8 frames at 8
// pixels a frame. Here SR_SCORE_PX = 16, a point every 2 frames at
// full speed, so that the whole game need not run for 36 frames (about 15 minutes
// in Icarus); the counting is the same.
//
// 14 frames: a coin in frames 1-2, the pedal down from frame 4 with
// SR_HALF_FRAMES = 3, so the course runs 4 pixels a frame for three frames
// and 8 from then on; the steering centred, so the car stays on the road
// and no crash stops it (checked: CASTOP stays low once moving).
//
// The testbench counts the course's movement itself: each frame, the lines
// of sheet 2's bar (A4.12 low) less one (a bar of n lines moves the course
// n - 1 pixels). Checked once a frame, at V RST:
//   - in a game, sheet 7's score (B11 tens, C11 units) is the distance
//     travelled since the game began, divided by 16, rounded down; the
//     score may lag the distance by one frame (the point is counted at
//     the next V RST);
//   - no point before the game starts: the score keeps its power-up
//     value (sheet 7's counters power up as the board's INIT says; start
//     clears them);
//   - never two points in a frame or in consecutive frames (at most 8
//     pixels a frame), and at least two whole intervals of exactly 2
//     frames (16 pixels at the top).
`timescale 1ns/1ps

module tb_srscore;
    reg clk = 0;
    always #8.730159 clk = ~clk;    // 57.272727 MHz

    reg        coin = 0;
    reg  [7:0] gas = 0;
    wire pxl2_cen, pxl_cen, hsync, vsync, hblank, vblank;
    wire [3:0] r, g, b;
    localparam PX = 16;
    wheels_game #(.SR_HALF_FRAMES(3), .SR_SLOW_FRAMES(1), .SR_SCORE_PX(PX)) u(
        .clk(clk),.coin(coin),.start(1'b0),.tilt(1'b0),.gas(gas),.steer(8'd128),
        .gear_high(1'b0),.dip(8'b0000_1000),.jp7_to_8(1'b0),.jp1_to_2(1'b0),.jp4_to_5(1'b0),
        .test_pattern(1'b0),.grey_picture(1'b0),.linear_levels(1'b0),.brightness(2'd3),.speedrace(1'b1),.speed_pot(3'd0),.time_pot(3'd3),.champion(1'b0),.gear_osd(1'b0),.flip(1'b0),
        .pxl2_cen(pxl2_cen),.pxl_cen(pxl_cen),
        .HSync(hsync),.VSync(vsync),.HBlank(hblank),.VBlank(vblank),
        .red(r),.green(g),.blue(b));

    integer errors = 0, frames = 0;
    task fail(input [8*64-1:0] what);
        begin
            errors = errors + 1;
            if (errors < 20) $display("FAIL %0s at frame %0d", what, frames);
        end
    endtask

    // bar lines of this frame, sampled on each line's H RST
    integer bar_lines = 0, travel = 0, last_pt = -1, intervals = 0, pts_prev = 0;
    reg     hr_d = 0, vr_d = 0, bar_line = 0, moved = 0;
    wire [7:0] score = u.B11_pin12_9_8_11 * 8'd10 + u.C11_pin12_9_8_11;
    integer expect_now, expect_prev;
    integer score0 = -1;            // the score at power-up
    always @(posedge clk) if (pxl_cen) begin
        if (!u.u_course.A4_pin12_SPEED) bar_line = 1;
        hr_d <= u.K7_pin6_HRST;
        if (u.K7_pin6_HRST && !hr_d) begin
            if (bar_line) bar_lines = bar_lines + 1;
            bar_line = 0;
        end
        vr_d <= u.K2_pin6_VRST;
        if (u.K2_pin6_VRST && !vr_d) begin
            if (u.E10_pin5_IGNTN) begin
                expect_prev = travel / PX;
                if (bar_lines > 1) travel = travel + bar_lines - 1;
                expect_now = travel / PX;
                if (bar_lines > 1) moved = 1;
                if (moved && u.C3_pin2_CASTOP) fail("CASTOP high once moving (a crash?)");
            end else begin
                if (score0 < 0) score0 = score;
                expect_prev = 0; expect_now = 0;
                if (score != score0) fail("score changed before the game");
            end
            $display("frame %0d: IGNTN %b bar %0d travel %0d score %0d",
                     frames, u.E10_pin5_IGNTN, bar_lines, travel, score);
            bar_lines = 0;
            frames = frames + 1;
            coin = (frames >= 1 && frames <= 2);
            gas  = (frames >= 4) ? 8'd255 : 8'd0;
        end
    end
    // the score, a little after V RST (the point is counted on V RST's rise)
    always @(negedge u.K2_pin6_VRST) if (frames > 2 && u.E10_pin5_IGNTN) begin
        if (score < expect_prev || score > expect_now) begin
            errors = errors + 1;
            $display("FAIL frame %0d: score %0d, distance gives %0d-%0d", frames, score, expect_prev, expect_now);
        end
        if (score != pts_prev) begin
            if (score != pts_prev + 1) begin
                errors = errors + 1;
                $display("FAIL frame %0d: score %0d after %0d", frames, score, pts_prev);
            end
            if (last_pt >= 0 && frames - last_pt < 2) begin
                errors = errors + 1;
                $display("FAIL frame %0d: %0d frames since the last point, want 2 or more", frames, frames - last_pt);
            end
            if (last_pt >= 0 && frames - last_pt == 2) intervals = intervals + 1;
            last_pt = frames;
            pts_prev = score;
        end
    end

    initial begin
        wait (frames == 14);
        if (intervals < 2) begin errors = errors + 1; $display("FAIL only %0d 2-frame intervals between points", intervals); end
        if (errors == 0) $display("PASS srscore: one point per SR_SCORE_PX (16) pixels of course, every 2 frames at the top speed, %0d points", pts_prev);
        else $display("FAIL srscore: %0d errors", errors);
        $finish;
    end
endmodule
