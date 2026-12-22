// The game top's video outputs: wheels_game, with inside it
// wheels_cen (14.318 MHz enable), wheels_timing (sheet 1) and
// wheels_testpat (placeholder picture, NOT ORIGINAL CIRCUITRY).
// Rewritten on 11 November 2026 when the placeholder raster was
// replaced by sheet 1's; on 12 November 2026 it tests the game
// top itself instead of a copy of its wiring, since the earlier framework's port list
// (and its elaboration test) are gone.
// sources: rtl/wheels_game.v rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_testpat.v rtl/wheels_course.v rtl/wheels_rcar_v.v rtl/wheels_rcar_h.v rtl/wheels_rcar_prog.v rtl/wheels_audio.v rtl/wheels_score.v rtl/wheels_ccar.v rtl/wheels_credit.v rtl/wheels_speed.v rtl/wheels_extplay.v rtl/wheels_srpanel.v rtl/wheels_gearosd.v rtl/wheels_motor.v rtl/wheels_crash.v rtl/wheels_sndmix.v rtl/wheels_flip.v
// top: tb_testpat
//
// Sampled on pxl_cen, at the game top's ports (HSync, VSync, HBlank and
// VBlank all high when active), over three frames:
//   - every line is 455 pixels with one 32-pixel H sync and 374 unblanked
//     pixels; H sync sits 17 pixels after blanking starts and 32 before
//     it ends (16 early against sheet 1's /H SYNC, for a broadcast-like
//     back porch: wheels_game, 27 November 2026); every frame is 262 lines with one 4-line V sync and 246
//     unblanked lines (374 x 246 = 92 004 unblanked pixels);
//   - no colour in blanking; the border is white on all four edges of the
//     unblanked area (first and last pixel of each line, whole first and
//     last line, V counts 16 and 261);
//   - pxl_cen is half of pxl2_cen (the crystal enable), and three frames
//     take exactly 3 * 455 * 262 * 2 * 4 = 2 861 040 clk cycles: the clock
//     is four times the crystal (docs/TIMING.md). Under the earlier 48 MHz
//     clock (before 12 November 2026) this was within 8 of
//     2 397 854.
`timescale 1ns/1ps

module tb_testpat;
    reg clk = 0;
    always #8.730159 clk = ~clk;    // 57.272727 MHz

    wire pxl2_cen, pxl_cen, hsync, vsync, hblank, vblank;
    wire [3:0] r, g, b;
    // test_pattern high: the placeholder replaces the board's picture; the cabinet is idle.
    wheels_game u_game(
        .clk(clk),.coin(1'b0),.start(1'b0),.tilt(1'b0),.gas(8'd0),.steer(8'd128),
        .gear_high(1'b0),.dip(8'b0000_1000),.jp7_to_8(1'b0),.jp1_to_2(1'b0),.jp4_to_5(1'b0),.test_pattern(1'b1),.grey_picture(1'b0),.linear_levels(1'b0),.brightness(2'd3),.speedrace(1'b0),.speed_pot(3'd0),.time_pot(3'd0),.champion(1'b0),.gear_osd(1'b0),.flip(1'b0),.pxl2_cen(pxl2_cen),.pxl_cen(pxl_cen),
        .HSync(hsync),.VSync(vsync),.HBlank(hblank),.VBlank(vblank),
        .red(r),.green(g),.blue(b));
    // the counts, for the messages and the top and bottom border check
    wire [8:0] h = {u_game.J3_pin5_256H, u_game.M7_pin12_9_8_11_H, u_game.M8_pin12_9_8_11_H};
    wire [8:0] v = {u_game.J3_pin3_256V, u_game.L8_pin12_9_8_11_V, u_game.L7_pin12_9_8_11_V};
    wire hs = hsync, vs = vsync, lhbl = ~hblank, lvbl = ~vblank;

    integer errors = 0, frames = 0;
    integer px = 0, hs_len = 0, act_px = 0, act_line = 0, lines = 0, vs_lines = 0;
    integer hs_edges = 0, lines_checked = 0, act_lines = 0;
    integer n_clk = 0, clk_at_vs = 0, clk_at_vs3 = 0, n_p2 = 0, n_p1 = 0;
    reg hs_d = 0, vs_d = 0, lhbl_d = 0, u_was_white = 0;
    wire white = r == 4'hf && g == 4'hf && b == 4'hf;

    always @(posedge clk) begin
        n_clk <= n_clk + 1;
        if (pxl2_cen) n_p2 <= n_p2 + 1;
        if (pxl_cen)  n_p1 <= n_p1 + 1;
        if (pxl_cen && !pxl2_cen) begin errors = errors + 1; $display("FAIL pxl_cen without pxl2_cen"); end
    end

    always @(posedge clk) if (pxl_cen) begin
        // the values the framework samples on this enable
        px <= px + 1;
        if (hs) hs_len <= hs_len + 1;
        if (lhbl && lvbl) begin act_px <= act_px + 1; act_line <= act_line + 1; end
        if ((!lhbl || !lvbl) && (r != 0 || g != 0 || b != 0)) begin
            errors = errors + 1;
            $display("FAIL colour in blanking at h=%0d v=%0d", h, v);
        end
        if (frames > 0 && lvbl) begin
            // border: first and last unblanked pixel of the line, and the
            // whole first and last unblanked line
            if (lhbl && !lhbl_d && !white) begin errors = errors + 1; $display("FAIL left border at h=%0d v=%0d", h, v); end
            if (!lhbl && lhbl_d && !u_was_white) begin errors = errors + 1; $display("FAIL right border at v=%0d", v); end
            if (lhbl && (v == 9'd16 || v == 9'd261) && !white) begin
                errors = errors + 1;
                if (errors < 10) $display("FAIL top or bottom border at h=%0d v=%0d", h, v);
            end
        end
        u_was_white <= white;
        lhbl_d <= lhbl;
        hs_d <= hs;
        vs_d <= vs;
        if (lhbl && !lhbl_d && lvbl) act_lines <= act_lines + 1;
        // porches, from the start of H sync (px is 0 on its first pixel):
        // the first unblanked pixel after 32 of sync and 32 of back porch,
        // the first blanked one 374 later, leaving 17 of front porch
        if (hs_edges > 1 && lhbl && !lhbl_d && px != 64) begin
            errors = errors + 1; $display("FAIL back porch %0d pixels, want 32", px - 32);
        end
        if (hs_edges > 1 && !lhbl && lhbl_d && px != 438) begin
            errors = errors + 1; $display("FAIL front porch %0d pixels, want 17", 455 - px);
        end
        if (hs && !hs_d) begin   // start of H sync: one line done
            hs_edges <= hs_edges + 1;
            if (hs_edges > 0) begin
                lines_checked <= lines_checked + 1;
                if (px != 455) begin errors = errors + 1; $display("FAIL line length %0d", px); end
                if (frames > 0 && act_line != 0 && act_line != 374) begin errors = errors + 1; $display("FAIL %0d unblanked pixels in a line", act_line); end
            end
            px <= 1;
            act_line <= 0;
            lines <= lines + 1;
            if (vs) vs_lines <= vs_lines + 1;
        end
        if (!hs && hs_d) begin
            if (hs_edges > 0 && hs_len != 32) begin errors = errors + 1; $display("FAIL H sync %0d pixels", hs_len); end
            hs_len <= 0;
        end
        // Frame checks at the start of V sync. V sync starts two half pixels
        // after H RST, H sync 32 pixels later, so these never share an edge
        // with the above.
        if (vs && !vs_d) begin
            if (frames > 0) begin
                if (lines != 262) begin errors = errors + 1; $display("FAIL frame %0d lines", lines); end
                if (act_px != 374 * 246) begin errors = errors + 1; $display("FAIL %0d unblanked pixels, want %0d", act_px, 374*246); end
                if (act_lines != 246) begin errors = errors + 1; $display("FAIL %0d unblanked lines", act_lines); end
            end
            if (frames == 0) clk_at_vs <= n_clk;
            if (frames == 3) clk_at_vs3 <= n_clk;
            frames <= frames + 1;
            lines <= 0;
            act_px <= 0;
            act_lines <= 0;
        end
        if (!vs && vs_d && frames > 0) begin
            if (vs_lines != 4) begin errors = errors + 1; $display("FAIL V sync %0d lines", vs_lines); end
            vs_lines <= 0;
        end
    end

    integer want_clk, got_clk;
    initial begin
        wait (frames == 4);
        @(posedge clk);
        // three frames, in clk cycles: 3 * 455 * 262 * 2 * 4
        want_clk = 2861040;
        got_clk = clk_at_vs3 - clk_at_vs;   // first to fourth V sync start
        // frame rate: 3 frames * 630/11 MHz / got_clk
        $display("frames %0d, lines checked %0d, three frames in %0d clk (want %0d): %0.4f Hz", frames, lines_checked,
                 got_clk, want_clk, 3.0 * 630.0e6 / 11.0 / got_clk);
        if (lines_checked < 3 * 262) begin errors = errors + 1; $display("FAIL too few lines"); end
        if (got_clk != want_clk) begin errors = errors + 1; $display("FAIL frame rate"); end
        if (n_p1 * 2 < n_p2 - 1 || n_p1 * 2 > n_p2 + 1) begin errors = errors + 1; $display("FAIL pxl_cen is not half of pxl2_cen"); end
        if (errors == 0) $display("PASS video chain: 455 x 262 raster at 60.05 Hz, 32-pixel H sync with 17/32 porches, 4-line V sync, 374 x 246 unblanked, bordered");
        else $display("FAIL video chain: %0d errors", errors);
        $finish;
    end
endmodule
