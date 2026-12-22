// The whole core as the framework sees it: Wheels.sv (the emu module) with
// the real sys/hps_io.sv and sys/arcade_video.v (video_mixer, scandoubler,
// hq2x, gamma_corr, video_freezer, and sync_fix cut unchanged out of
// sys_top.v by scripts/lint.py), and the
// stand-ins tests/lint/emu/pll.v (630/11 MHz) and build_id.v.
//
// Run by tests/test_emu.py with Verilator (--binary --timing): Icarus
// cannot read hps_io.sv or video_mixer.sv. The HPS side is idle (no OSD
// traffic), so the OSD status is all zeros: original aspect, no
// scandoubler effect.
//
// Over three frames after the first V sync it checks, in clk_sys cycles:
//   - CLK_VIDEO is clk_sys, CE_PIXEL is one cycle in 8 (7.159091 MHz);
//   - VGA_HS: every line 3 640 cycles (455 pixels), sync 256 cycles (32);
//   - VGA_VS: every frame 953 680 cycles (262 lines), sync 4 lines;
//   - VGA_DE on CE_PIXEL: 374 pixels per line, 246 lines, 92 004 a frame;
//   - VIDEO_ARX:VIDEO_ARY = 3:4, the picture turned upright for HDMI; the Integer scaling gives 492 x 748 on 1920 x 1080.
// Then the HDMI framebuffer (sys/arcade_video.v's screen_rotate, NOT
// ORIGINAL CIRCUITRY), from its DDR3 writes: 246 x 374, and every pixel the
// raster's turned a quarter clockwise; with Orientation at CCW, a quarter
// counter-clockwise (the raster is turned by 180 degrees by then); with the
// rotation off the framebuffer is off and the aspect is 4:3. Writes the
// first picture to build/emu_hdmi.ppm.
`timescale 1ns/1fs
module tb_emu;
    reg clk50 = 0;
    always #10 clk50 = ~clk50;
    wire [45:0] hps_bus;
    assign hps_bus[35:16] = 20'd0;   // no strobe, no enable: the HPS is idle
    assign hps_bus[43:38] = 6'd0;
    assign hps_bus[45:44] = 2'd0;

    wire        clk_video, ce_pixel, vga_hs, vga_vs, vga_de;
    wire  [7:0] vga_r, vga_g, vga_b;
    wire [12:0] arx, ary;
    wire [15:0] audio_l, audio_r;
    wire [15:0] sdram_dq;
    wire  [3:0] adc_bus;
    wire  [6:0] user_out;
    wire        ddr_clk, ddr_we, fb_en;
    wire [28:0] ddr_a;
    wire [63:0] ddr_d;
    wire  [7:0] ddr_be;
    wire [11:0] fb_w, fb_h;
    wire [13:0] fb_stride;
    emu emu(
        .CLK_50M(clk50), .RESET(1'b0), .HPS_BUS(hps_bus),
        .CLK_VIDEO(clk_video), .CE_PIXEL(ce_pixel),
        .VIDEO_ARX(arx), .VIDEO_ARY(ary),
        .VGA_R(vga_r), .VGA_G(vga_g), .VGA_B(vga_b),
        .VGA_HS(vga_hs), .VGA_VS(vga_vs), .VGA_DE(vga_de),
        .VGA_F1(), .VGA_SL(), .VGA_SCALER(), .VGA_DISABLE(),
        .HDMI_WIDTH(12'd1920), .HDMI_HEIGHT(12'd1080),
        .HDMI_FREEZE(), .HDMI_BLACKOUT(), .HDMI_BOB_DEINT(),
        .LED_USER(), .LED_POWER(), .LED_DISK(), .BUTTONS(),
        .CLK_AUDIO(1'b0), .AUDIO_L(audio_l), .AUDIO_R(audio_r),
        .AUDIO_S(), .AUDIO_MIX(),
        .ADC_BUS(adc_bus),
        .SD_SCK(), .SD_MOSI(), .SD_MISO(1'b0), .SD_CS(), .SD_CD(1'b0),
        .DDRAM_CLK(ddr_clk), .DDRAM_BUSY(1'b0), .DDRAM_BURSTCNT(), .DDRAM_ADDR(ddr_a),
        .DDRAM_DOUT(64'd0), .DDRAM_DOUT_READY(1'b0), .DDRAM_RD(),
        .DDRAM_DIN(ddr_d), .DDRAM_BE(ddr_be), .DDRAM_WE(ddr_we),
        .FB_EN(fb_en), .FB_FORMAT(), .FB_WIDTH(fb_w), .FB_HEIGHT(fb_h),
        .FB_BASE(), .FB_STRIDE(fb_stride), .FB_VBL(1'b0), .FB_LL(1'b0),
        .FB_FORCE_BLANK(),
        .SDRAM_CLK(), .SDRAM_CKE(), .SDRAM_A(), .SDRAM_BA(),
        .SDRAM_DQ(sdram_dq), .SDRAM_DQML(), .SDRAM_DQMH(), .SDRAM_nCS(),
        .SDRAM_nCAS(), .SDRAM_nRAS(), .SDRAM_nWE(),
        .UART_CTS(1'b0), .UART_RTS(), .UART_RXD(1'b0), .UART_TXD(),
        .UART_DTR(), .UART_DSR(1'b0),
        .USER_IN(7'd0), .USER_OUT(user_out),
        .OSD_STATUS(1'b0));

    wire clk = clk_video;
    integer errors = 0;
    integer n = 0, frames = -1, ce_gap = 0, n_ce = 0;
    integer hs_t = -1, hs_hi = 0, vs_t = -1, vs_lines = 0;
    integer de_line = 0, de_frame = 0, de_lines = 0, lines = 0;
    reg hs_d = 0, vs_d = 0, de_d = 0, seen_ce = 0;

    task fail(input [8*80-1:0] what, input integer got);
        begin
            errors = errors + 1;
            if (errors < 20) $display("FAIL %0s: %0d", what, got);
        end
    endtask

    // the raster's own checks, off while an OSD option changes (the flip
    // screen puts the raster one pixel later)
    reg quiet = 0;
    task tfail(input [8*80-1:0] what, input integer got);
        if (!quiet) fail(what, got);
    endtask

    always @(posedge clk) begin
        n <= n + 1;
        // CE_PIXEL: one cycle in eight
        if (ce_pixel) begin
            if (seen_ce && ce_gap != 7) tfail("CE_PIXEL gap", ce_gap + 1);
            seen_ce <= 1;
            ce_gap <= 0;
            n_ce <= n_ce + 1;
        end else ce_gap <= ce_gap + 1;
        hs_d <= vga_hs;
        vs_d <= vga_vs;
        if (vga_hs) hs_hi <= hs_hi + 1;
        if (vga_hs && !hs_d) begin
            if (frames >= 0 && hs_t >= 0 && n - hs_t != 3640) tfail("line length (clk)", n - hs_t);
            hs_t <= n;
            lines <= lines + 1;
            if (vga_vs) vs_lines <= vs_lines + 1;
        end
        if (!vga_hs && hs_d) begin
            if (frames >= 0 && hs_hi != 256) tfail("H sync width (clk)", hs_hi);
            hs_hi <= 0;
        end
        if (ce_pixel) begin
            de_d <= vga_de;
            if (vga_de) begin de_line <= de_line + 1; de_frame <= de_frame + 1; end
            if (!vga_de && de_d) begin
                if (frames >= 0 && de_line != 374) tfail("DE pixels in a line", de_line);
                de_lines <= de_lines + 1;
                de_line <= 0;
            end
        end
        if (vga_vs && !vs_d) begin
            if (frames >= 0) begin
                if (n - vs_t != 953680) tfail("frame length (clk)", n - vs_t);
                if (lines != 262) tfail("lines in a frame", lines);
                if (de_frame != 374 * 246) tfail("DE pixels in a frame", de_frame);
                if (de_lines != 246) tfail("DE lines in a frame", de_lines);
            end
            vs_t <= n;
            frames <= frames + 1;
            // arcade_video starts V sync on an H sync edge: that line is
            // the first of the new frame
            lines <= (vga_hs && !hs_d) ? 1 : 0;
            de_frame <= 0;
            de_lines <= 0;
        end
        if (!vga_vs && vs_d && frames >= 1) begin
            if (vs_lines != 4) tfail("V sync lines", vs_lines);
            vs_lines <= 0;
        end else if (!vga_vs && vs_d) vs_lines <= 0;
    end

    // the framebuffer memory (three buffers) and the raster of this frame
    reg [23:0] fbm [0:3*262144-1];
    reg [23:0] ras [0:246*374-1], ras_done [0:246*374-1];
    integer rp = 0, wbuf = 0, done_buf = 0, i;
    reg vs_e = 0;
    always @(posedge ddr_clk) if (ddr_we) begin
        fbm[ddr_a[21:20] * 262144 + {ddr_a[16:0], ddr_be[4]}] <= ddr_d[23:0];
        wbuf <= ddr_a[21:20];
    end
    always @(posedge clk) if (ce_pixel) begin
        vs_e <= vga_vs;
        if (vga_de && rp < 246*374) begin ras[rp] <= {vga_b, vga_g, vga_r}; rp <= rp + 1; end
        if (vga_vs && !vs_e) begin
            for (i = 0; i < 246*374; i = i + 1) ras_done[i] <= ras[i];
            done_buf <= wbuf;
            rp <= 0;
        end
    end
    integer bad, lit, sx, sy, f0, fd;
    task check_turn(input ccw);   // just after a frame's end
        begin
            f0 = frames; wait (frames == f0 + 5);
            repeat (40) @(posedge clk);
            if (!fb_en) fail("framebuffer off", 0);
            if (fb_w != 246 || fb_h != 374) fail("framebuffer size", fb_w);
            bad = 0; lit = 0;
            for (sy = 0; sy < 374; sy = sy + 1)
                for (sx = 0; sx < 246; sx = sx + 1) begin
                    // clockwise: screen right is raster up, screen down raster right
                    if (fbm[done_buf * 262144 + sy * (fb_stride / 4) + sx] !==
                        (ccw ? ras_done[sx * 374 + 373 - sy] : ras_done[(245 - sx) * 374 + sy])) bad = bad + 1;
                    if (ras_done[sx * 374 + sy] != 0) lit = lit + 1;
                end
            if (bad != 0) fail("turned pixels that differ", bad);
            if (lit < 1000) fail("picture nearly black", lit);
            $display("turned %0s: %0d of 92004 pixels differ, %0d lit", ccw ? "CCW" : "CW", bad, lit);
        end
    endtask

    initial begin
        wait (frames == 3);
        @(posedge clk);
        if (arx != 13'd3 || ary != 13'd4) fail("aspect ratio ARX", arx);
        check_turn(1'b0);
        fd = $fopen("build/emu_hdmi.ppm", "w");
        $fwrite(fd, "P3\n246 374\n255\n");
        for (sy = 0; sy < 374; sy = sy + 1)
            for (sx = 0; sx < 246; sx = sx + 1) begin
                i = done_buf * 262144 + sy * (fb_stride / 4) + sx;
                $fwrite(fd, "%0d %0d %0d\n", fbm[i][7:0], fbm[i][15:8], fbm[i][23:16]);
            end
        $fclose(fd);
        quiet = 1;
        force emu.status = 128'd1 << 29;
        f0 = frames; wait (frames == f0 + 2); @(posedge clk); quiet = 0;
        check_turn(1'b1);
        quiet = 1;
        force emu.status = 128'd1 << 36;
        repeat (10) @(posedge clk);
        if (arx != 13'h1000 + 13'd492 || ary != 13'h1000 + 13'd748) fail("Integer scaling ARX", arx);
        force emu.status = 128'd1 << 35;
        repeat (10) @(posedge clk);
        if (arx != 13'd4 || ary != 13'd3) fail("aspect ratio, rotation off", arx);
        f0 = frames; wait (frames == f0 + 5); @(posedge clk);
        if (fb_en) fail("framebuffer on with the rotation off", 1);
        if (n_ce == 0) fail("no CE_PIXEL", 0);
        $display("frames %0d, %0d clk, %0d pixel enables, ARX:ARY %0d:%0d", frames, n, n_ce, arx, ary);
        if (errors == 0) $display("PASS emu: arcade_video out 455 x 262 at one pixel in 8 clk, 32-pixel H sync, 4-line V sync, 374 x 246 DE; HDMI turned upright, 3:4");
        else $display("FAIL emu: %0d errors", errors);
        $finish;
    end
    initial begin
        #600_000_000;   // 600 ms: more than thirty frames
        $display("FAIL emu: timeout, frames %0d", frames);
        $finish;
    end
endmodule
