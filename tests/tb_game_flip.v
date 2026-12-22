// The flip screen (rtl/wheels_flip.v, NOT ORIGINAL CIRCUITRY) through the
// game top.
// sources: rtl/wheels_game.v rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_testpat.v rtl/wheels_course.v rtl/wheels_rcar_v.v rtl/wheels_rcar_h.v rtl/wheels_rcar_prog.v rtl/wheels_audio.v rtl/wheels_score.v rtl/wheels_ccar.v rtl/wheels_credit.v rtl/wheels_speed.v rtl/wheels_extplay.v rtl/wheels_srpanel.v rtl/wheels_gearosd.v rtl/wheels_motor.v rtl/wheels_crash.v rtl/wheels_sndmix.v rtl/wheels_flip.v
// top: tb_game_flip
// slow
//
// Two copies of the board with the same inputs (no reset, so they run in
// step): a with flip = 0, b with flip = 1. Speed Race with the green
// picture, so both colourings are stored: the green shoulders, the grey
// road and the grey panel. (Until 11 December 2026 it was Wheels, where
// the gear indicator was the grey pixels; the indicator now takes the
// picture's green.) Checked on every pxl_cen, as the framework samples:
// - b's sync and blanking are a's one pixel late;
// - in b's frames 1-3 every active pixel (r, g, b) is a's pixel F-1-p of
//   the frame before (p in raster order from the end of V blanking):
//   the picture turned 180 degrees, one frame late;
// - every frame has 374 x 246 active pixels;
// - the check is not empty: some pixels lit, some green (red != green),
//   some grey but lit (the road, the panel), and a picture that is not its own
//   180-degree turn.
`timescale 1ns/1ps

module tb_game_flip;
    localparam integer F = 374 * 246;

    reg clk = 0;
    always #8.730159 clk = ~clk;    // 57.272727 MHz

    reg  gear = 1;
    wire pxl2_cen, pxl_cen;
    wire a_hs, a_vs, a_hb, a_vb, b_hs, b_vs, b_hb, b_vb;
    wire [3:0] a_r, a_g, a_b, b_r, b_g, b_b;
    wheels_game a(
        .clk(clk),.coin(1'b0),.start(1'b0),.tilt(1'b0),.gas(8'd0),.steer(8'd128),
        .gear_high(gear),.dip(8'b0000_1000),.jp7_to_8(1'b0),.jp1_to_2(1'b0),.jp4_to_5(1'b0),
        .test_pattern(1'b0),.grey_picture(1'b0),.linear_levels(1'b0),.brightness(2'd0),.speedrace(1'b1),.speed_pot(3'd0),.time_pot(3'd0),
        .champion(1'b0),.gear_osd(1'b1),.flip(1'b0),
        .pxl2_cen(pxl2_cen),.pxl_cen(pxl_cen),
        .HSync(a_hs),.VSync(a_vs),.HBlank(a_hb),.VBlank(a_vb),
        .red(a_r),.green(a_g),.blue(a_b),.audio());
    wheels_game b(
        .clk(clk),.coin(1'b0),.start(1'b0),.tilt(1'b0),.gas(8'd0),.steer(8'd128),
        .gear_high(gear),.dip(8'b0000_1000),.jp7_to_8(1'b0),.jp1_to_2(1'b0),.jp4_to_5(1'b0),
        .test_pattern(1'b0),.grey_picture(1'b0),.linear_levels(1'b0),.brightness(2'd0),.speedrace(1'b1),.speed_pot(3'd0),.time_pot(3'd0),
        .champion(1'b0),.gear_osd(1'b1),.flip(1'b1),
        .pxl2_cen(),.pxl_cen(),
        .HSync(b_hs),.VSync(b_vs),.HBlank(b_hb),.VBlank(b_vb),
        .red(b_r),.green(b_g),.blue(b_b),.audio());

    // a's frames, two banks by frame parity
    reg [11:0] a_pix [0:2*F-1];
    integer a_frame = -1, a_p = 0, b_frame = -1, b_p = 0;
    integer a_count [0:7];
    integer errors = 0, checked = 0, lit = 0, green = 0, grey_lit = 0, asym = 0;
    reg a_vb_q = 1, b_vb_q = 1;
    reg [3:0] a_sync_q = 4'b0011;
    reg sync_ok = 0;

    task fail(input [8*48-1:0] what, input [11:0] got, input [11:0] want);
        begin
            errors = errors + 1;
            if (errors < 20) $display("FAIL %0s: b frame %0d p %0d got %h want %h", what, b_frame, b_p, got, want);
        end
    endtask

    always @(posedge clk) if (pxl_cen) begin
        // sync and blanking one pixel late
        if (sync_ok && {b_hs, b_vs, b_hb, b_vb} !== a_sync_q)
            fail("sync/blank not one pixel late", {8'd0, b_hs, b_vs, b_hb, b_vb}, {8'd0, a_sync_q});
        a_sync_q <= {a_hs, a_vs, a_hb, a_vb};
        if (a_frame >= 0) sync_ok <= 1;

        // a: store
        if (!a_vb && a_vb_q) begin
            if (a_frame >= 0 && a_frame < 8) a_count[a_frame] = a_p;
            a_frame = a_frame + 1;  a_p = 0;
        end
        if (a_frame >= 0 && !a_hb && !a_vb) begin
            if (a_p < F) a_pix[(a_frame % 2) * F + a_p] = {a_r, a_g, a_b};
            a_p = a_p + 1;
        end
        a_vb_q <= a_vb;

        // b: compare with a's frame before
        if (!b_vb && b_vb_q) begin
            b_frame = b_frame + 1;  b_p = 0;
        end
        if (b_frame >= 1 && b_frame <= 3 && !b_hb && !b_vb) begin
            if (b_p < F) begin : cmp
                reg [11:0] want, same;
                want = a_pix[((b_frame - 1) % 2) * F + (F - 1 - b_p)];
                same = a_pix[((b_frame - 1) % 2) * F + b_p];
                if ({b_r, b_g, b_b} !== want) fail("pixel", {b_r, b_g, b_b}, want);
                checked = checked + 1;
                if (want != 12'd0) lit = lit + 1;
                if (want[11:8] != want[7:4]) green = green + 1;
                if (want != 12'd0 && want[11:8] == want[7:4] && want[7:4] == want[3:0]) grey_lit = grey_lit + 1;
                if (want != same) asym = asym + 1;
            end
            b_p = b_p + 1;
        end
        b_vb_q <= b_vb;
        if (a_frame == 2) gear <= 0;   // a different picture from frame 2 on
    end

    initial begin
        wait (b_frame == 4);
        @(posedge clk);
        if (a_count[1] != F || a_count[2] != F || a_count[3] != F) begin
            errors = errors + 1;
            $display("FAIL active pixels per frame: %0d %0d %0d, want %0d", a_count[1], a_count[2], a_count[3], F);
        end
        if (checked != 3 * F || lit == 0 || green == 0 || grey_lit == 0 || asym == 0) begin
            errors = errors + 1;
            $display("FAIL empty check: checked %0d lit %0d green %0d grey %0d asymmetric %0d", checked, lit, green, grey_lit, asym);
        end
        $display("tb_game_flip: %0d pixels checked (lit %0d, green %0d, grey lit %0d, not their own turn %0d), %0d errors",
                 checked, lit, green, grey_lit, asym, errors);
        if (errors == 0) $display("PASS");
        else $display("FAIL");
        $finish;
    end
endmodule
