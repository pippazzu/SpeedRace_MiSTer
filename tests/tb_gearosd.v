// The HI / LO gear indicator (rtl/wheels_gearosd.v, NOT ORIGINAL
// CIRCUITRY) through the game top, Wheels mode. First version 23 November 2026;
// moved to the bottom left and made smaller 11 December 2026.
// sources: rtl/wheels_game.v rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_testpat.v rtl/wheels_course.v rtl/wheels_rcar_v.v rtl/wheels_rcar_h.v rtl/wheels_rcar_prog.v rtl/wheels_audio.v rtl/wheels_score.v rtl/wheels_ccar.v rtl/wheels_credit.v rtl/wheels_speed.v rtl/wheels_extplay.v rtl/wheels_srpanel.v rtl/wheels_gearosd.v rtl/wheels_motor.v rtl/wheels_crash.v rtl/wheels_sndmix.v rtl/wheels_flip.v
// top: tb_gearosd
// slow
//
// Seven frames: gear_osd on, high gear in frames 1-2, low gear from frame
// 3; the grey picture in frames 0-4, the green one from frame 5.
// Inside the box (H 404-412, lines 225-237: the bottom left corner in the
// cabinet's view, as Monaco GP's gear; it was between the score and the
// time, twice as tall, until 11 December 2026) every pixel is a
// letter's or black. The letters' pixels per frame are the font's dots,
// one pixel each: "HI" 28, "LO" 27. Every lit pixel is on H 405-411 and
// V 232-236 or 226-230 (the two letters, upright in the cabinet's view).
// With the grey picture a lit pixel is white (15, 15, 15); with the green
// one it is the picture's green: green 15, red and blue below it. Outside
// the box the grey picture is never touched by the indicator: red = green
// = blue on every pixel.
`timescale 1ns/1ps

module tb_gearosd;
    reg clk = 0;
    always #8.730159 clk = ~clk;    // 57.272727 MHz

    reg  gear = 1, grey = 1;
    wire pxl2_cen, pxl_cen, hsync, vsync, hblank, vblank;
    wire [3:0] r, g, b;
    wheels_game u(
        .clk(clk),.coin(1'b0),.start(1'b0),.tilt(1'b0),.gas(8'd0),.steer(8'd128),
        .gear_high(gear),.dip(8'b0000_1000),.jp7_to_8(1'b0),.jp1_to_2(1'b0),.jp4_to_5(1'b0),
        .test_pattern(1'b0),.grey_picture(grey),.linear_levels(1'b0),.brightness(2'd3),.speedrace(1'b0),.speed_pot(3'd0),.time_pot(3'd0),
        .champion(1'b0),.gear_osd(1'b1),.flip(1'b0),
        .pxl2_cen(pxl2_cen),.pxl_cen(pxl_cen),
        .HSync(hsync),.VSync(vsync),.HBlank(hblank),.VBlank(vblank),
        .red(r),.green(g),.blue(b));
    wire [8:0] h = {u.J3_pin5_256H, u.M7_pin12_9_8_11_H, u.M8_pin12_9_8_11_H};
    wire [8:0] v = {u.J3_pin3_256V, u.L8_pin12_9_8_11_V, u.L7_pin12_9_8_11_V};
    wire in_box = h >= 404 && h <= 412 && v >= 225 && v <= 237;
    wire in_letters = h >= 405 && h <= 411 && ((v >= 232 && v <= 236) || (v >= 226 && v <= 230));

    integer errors = 0, frames = 0, lit = 0;
    integer lit_f [0:7];
    task fail(input [8*64-1:0] what);
        begin
            errors = errors + 1;
            if (errors < 20) $display("FAIL %0s at frame %0d h=%0d v=%0d", what, frames, h, v);
        end
    endtask

    reg vs_d = 0;
    always @(posedge clk) if (pxl_cen) begin
        if (!hblank && !vblank) begin
            if (in_box) begin
                if (grey ? !((r == 15 && g == 15 && b == 15) || (r == 0 && g == 0 && b == 0))
                         : !((g == 15 && r < 15 && b < 15) || (r == 0 && g == 0 && b == 0)))
                    fail(grey ? "box pixel neither white nor black" : "box pixel neither green nor black");
                if (g == 15) lit = lit + 1;
                if (g == 15 && !in_letters) fail("lit pixel outside the two letters");
            end else if (grey && (r !== g || g !== b)) fail("picture outside the box changed");
        end
        vs_d <= vsync;
        if (vsync && !vs_d) begin
            $display("frame %0d: gear %b, %0d lit", frames, gear, lit);
            if (frames < 8) lit_f[frames] = lit;
            lit = 0;
            frames <= frames + 1;
        end
    end

    initial begin
        wait (frames == 3);  gear = 0;
        wait (frames == 5);  grey = 0;
        wait (frames == 7);
        @(posedge clk);
        // frames 1-2 drawn in high gear, frames 3-6 in low (frame 0 is
        // partial); frames 5-6 green
        if (lit_f[2] != 28) begin errors = errors + 1; $display("FAIL HI: %0d pixels, want 28", lit_f[2]); end
        if (lit_f[4] != 27) begin errors = errors + 1; $display("FAIL LO: %0d pixels, want 27", lit_f[4]); end
        if (lit_f[6] != 27) begin errors = errors + 1; $display("FAIL LO in green: %0d pixels, want 27", lit_f[6]); end
        if (errors == 0) $display("PASS gearosd: bottom left, HI 28 px, LO 27 px, white or green on black, picture untouched outside");
        else $display("FAIL gearosd: %0d errors", errors);
        $finish;
    end
endmodule
