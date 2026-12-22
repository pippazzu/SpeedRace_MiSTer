// Sheet 1 (clock, H and V counters, sync, blanking): wheels_timing against
// the pin-wired reference, and the raster it makes. Since 12 November 2026 the reference is
// generated from docs/trace/SHEET_01.net by scripts/net2v.py, and both
// sides use the wire names of docs/NET_NAMES.md; the checks are unchanged.
// sources: rtl/wheels_timing.v tests/sheet_01_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_01
//
// 1. Comparison. Five module/reference pairs start from different power-up
//    counts, legal and illegal. In each, every output (CLK, the 18 counter
//    bits, the 9 inverted counter labels, both resets and their inverses,
//    blanking, sync, composite sync) is compared after every half pixel has
//    settled, from the moment the reference's two latches are defined (its
//    first V RST) to the end of the run: more than two frames each.
// 2. Raster, measured on the module in half pixels (crystal cycles):
//    line 910 (455 pixels), H RST 2, H BLNK 161, /H SYNC 64 starting 65
//    after H BLNK; frame 262 lines, V RST one line, V BLNK 16 lines + 2,
//    /V SYNC 4 lines starting 4 lines + 2 after V BLNK; counts 0..454 and
//    0..261; and, as the framework samples it on pxl_cen, 374 x 246 unblanked.
`timescale 1ns/1ps

module tb_sheet_01_pair #(
    parameter [8:0] INIT_H = 9'd0,
    parameter [8:0] INIT_V = 9'd0
)(
    input          clk, cen, osc, observe,
    output integer errors,
    output integer compared,
    output         pxl_cen,
    output [8:0]   h, v,
    output         hrst, vrst, hblnk, hsync_n, vblnk, vsync_n
);
    // The module, with the wire names of docs/NET_NAMES.md
    wire        d_clk, d_h256_n, d_v256_n, d_h8_n, d_h64_n, d_v2_n, d_v4_n,
                d_v64_n, d_v128_n, d_v8_n, d_hrst_n, d_vrst_n, d_vblnk_n,
                d_comp, d_comp_n;
    wire [3:0]  d_m8, d_m7, d_l7, d_l8;
    wire        d_h256, d_v256;
    wheels_timing #(.INIT_H(INIT_H),.INIT_V(INIT_V)) dut(
        .clk(clk),.cen_xtal(cen),.pxl_cen(pxl_cen),.C3_pin5_CLK(d_clk),
        .M8_pin12_9_8_11_H(d_m8),.M7_pin12_9_8_11_H(d_m7),
        .J3_pin5_256H(d_h256),.J3_pin6_256H_n(d_h256_n),
        .K4_pin6_8H_n(d_h8_n),.K4_pin4_64H_n(d_h64_n),
        .K7_pin5_HRST_n(d_hrst_n),.K7_pin6_HRST(hrst),
        .M5_pin6_HBLNK(hblnk),.M5_pin8_HSYNC_n(hsync_n),
        .L7_pin12_9_8_11_V(d_l7),.L8_pin12_9_8_11_V(d_l8),
        .J3_pin3_256V(d_v256),.J3_pin2_256V_n(d_v256_n),
        .K4_pin2_2V_n(d_v2_n),.K4_pin12_4V_n(d_v4_n),
        .K4_pin10_64V_n(d_v64_n),.K4_pin8_128V_n(d_v128_n),
        .M1_pin6_8V_n(d_v8_n),.K2_pin5_VRST_n(d_vrst_n),.K2_pin6_VRST(vrst),
        .F3_pin4_VBLNK_n(d_vblnk_n),.F3_pin1_VBLNK(vblnk),
        .K3_pin8_VSYNC_n(vsync_n),.D4_pin6_COMPSYNC(d_comp),
        .E4_pin8_COMPSYNC_n(d_comp_n));
    assign h = {d_h256, d_m7, d_m8};
    assign v = {d_v256, d_l8, d_l7};

    // The reference, generated from docs/trace/SHEET_01.net. Its ports are
    // the same wires under the same names. The crystal loop is analog: the
    // testbench drives node A (C9 pin 3), and C9.8 follows it two inverters
    // later; node D (C9 pin 1) feeds only the loop and gets the opposite
    // level, as a stand-in.
    wire        r_clk, r_h256_n, r_v256_n, r_h8_n, r_h64_n, r_v2_n, r_v4_n,
                r_v64_n, r_v128_n, r_v8_n, r_hrst, r_hrst_n, r_vrst, r_vrst_n,
                r_hblnk, r_hsync_n, r_vblnk, r_vblnk_n, r_vsync_n, r_comp,
                r_comp_n;
    wire [3:0]  r_m8, r_m7, r_l7, r_l8;
    wire        r_h256, r_v256;
    sheet_01_reference reference(
        .observe(observe),
        .XTAL_R_C9_3_4_C9_pin3(osc),.C_C9_4_1_R_C9_1_2_C9_pin1(~osc),
        .C3_pin5_CLK(r_clk),
        .M8_pin12_9_8_11_H(r_m8),.M7_pin12_9_8_11_H(r_m7),
        .J3_pin5_256H(r_h256),.J3_pin6_256H_n(r_h256_n),
        .K4_pin6_8H_n(r_h8_n),.K4_pin4_64H_n(r_h64_n),
        .K7_pin5_HRST_n(r_hrst_n),.K7_pin6_HRST(r_hrst),
        .M5_pin6_HBLNK(r_hblnk),.M5_pin8_HSYNC_n(r_hsync_n),
        .L7_pin12_9_8_11_V(r_l7),.L8_pin12_9_8_11_V(r_l8),
        .J3_pin3_256V(r_v256),.J3_pin2_256V_n(r_v256_n),
        .K4_pin2_2V_n(r_v2_n),.K4_pin12_4V_n(r_v4_n),
        .K4_pin10_64V_n(r_v64_n),.K4_pin8_128V_n(r_v128_n),
        .M1_pin6_8V_n(r_v8_n),.K2_pin5_VRST_n(r_vrst_n),.K2_pin6_VRST(r_vrst),
        .F3_pin4_VBLNK_n(r_vblnk_n),.F3_pin1_VBLNK(r_vblnk),
        .K3_pin8_VSYNC_n(r_vsync_n),.D4_pin6_COMPSYNC(r_comp),
        .E4_pin8_COMPSYNC_n(r_comp_n));
    // the same power-up counts as the module
    defparam reference.m8.INIT  = INIT_H[3:0];
    defparam reference.m7.INIT  = INIT_H[7:4];
    defparam reference.j3b.INIT = INIT_H[8];
    defparam reference.l7.INIT  = INIT_V[3:0];
    defparam reference.l8.INIT  = INIT_V[7:4];
    defparam reference.j3a.INIT = INIT_V[8];
    wire [8:0]  r_h = {r_h256, r_m7, r_m8};
    wire [8:0]  r_v = {r_v256, r_l8, r_l7};

    wire [39:0] d_all = {d_clk, h, v, d_h256_n, d_v256_n, d_h8_n, d_h64_n,
        d_v2_n, d_v4_n, d_v64_n, d_v128_n, d_v8_n, hrst, d_hrst_n, vrst,
        d_vrst_n, hblnk, hsync_n, vblnk, d_vblnk_n, vsync_n, d_comp, d_comp_n};
    wire [39:0] r_all = {r_clk, r_h, r_v, r_h256_n, r_v256_n, r_h8_n, r_h64_n,
        r_v2_n, r_v4_n, r_v64_n, r_v128_n, r_v8_n, r_hrst, r_hrst_n, r_vrst,
        r_vrst_n, r_hblnk, r_hsync_n, r_vblnk, r_vblnk_n, r_vsync_n, r_comp,
        r_comp_n};

    reg armed = 0, seen_vrst = 0;
    initial begin errors = 0; compared = 0; end
    // 50 ns after each clk edge: the reference (1 ns per stage) has settled
    always @(negedge clk) begin
        // arm after the reference's first V RST: by then H RST and V RST
        // have set both of its latches, and the module's too
        if (r_vrst === 1'b1) seen_vrst = 1;
        if (!armed && seen_vrst && (^r_all) !== 1'bx) armed = 1;
        if (armed) begin
            compared = compared + 1;
            if (d_all !== r_all) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("FAIL start h=%0d v=%0d at %0t: module %h, reference %h (h %0d/%0d v %0d/%0d)",
                        INIT_H, INIT_V, $time, d_all, r_all, h, r_h, v, r_v);
            end
        end
    end
endmodule

module tb_sheet_01;
    reg clk = 0, cen = 0, osc = 1, observe = 0;
    reg [1:0] gap = 0;
    reg tog = 0;
    always #50 clk = ~clk;
    // cen_xtal every 2 or 3 clk cycles, alternating (never two running)
    always @(posedge clk) begin
        if (gap == 0) begin cen <= 1; gap <= tog ? 2'd2 : 2'd1; tog <= ~tog; end
        else begin cen <= 0; gap <= gap - 2'd1; end
        osc <= ~cen;    // the oscillator falls on the clk edge where the module sees cen
    end
    initial #3 observe = 1;

    wire        pxl_cen, hrst, vrst, hblnk, hsync_n, vblnk, vsync_n;
    wire [8:0]  h, v;
    integer     e0, e1, e2, e3, e4, c0, c1, c2, c3, c4;

    // Pair 0 starts just before the end of a frame; it is the one measured
    tb_sheet_01_pair #(.INIT_H(9'd440),.INIT_V(9'd261)) p0(clk, cen, osc, observe,
        e0, c0, pxl_cen, h, v, hrst, vrst, hblnk, hsync_n, vblnk, vsync_n);
    wire [4:1] nc_p;
    wire [5:0] nc_s [4:1];
    wire [8:0] nc_h1, nc_h2, nc_h3, nc_h4, nc_v1, nc_v2, nc_v3, nc_v4;
    tb_sheet_01_pair #(.INIT_H(9'd0),  .INIT_V(9'd0))   p1(clk, cen, osc, observe,
        e1, c1, nc_p[1], nc_h1, nc_v1, nc_s[1][0], nc_s[1][1], nc_s[1][2], nc_s[1][3], nc_s[1][4], nc_s[1][5]);
    tb_sheet_01_pair #(.INIT_H(9'd500),.INIT_V(9'd300)) p2(clk, cen, osc, observe,
        e2, c2, nc_p[2], nc_h2, nc_v2, nc_s[2][0], nc_s[2][1], nc_s[2][2], nc_s[2][3], nc_s[2][4], nc_s[2][5]);
    tb_sheet_01_pair #(.INIT_H(9'd511),.INIT_V(9'd511)) p3(clk, cen, osc, observe,
        e3, c3, nc_p[3], nc_h3, nc_v3, nc_s[3][0], nc_s[3][1], nc_s[3][2], nc_s[3][3], nc_s[3][4], nc_s[3][5]);
    tb_sheet_01_pair #(.INIT_H(9'd454),.INIT_V(9'd123)) p4(clk, cen, osc, observe,
        e4, c4, nc_p[4], nc_h4, nc_v4, nc_s[4][0], nc_s[4][1], nc_s[4][2], nc_s[4][3], nc_s[4][4], nc_s[4][5]);

    // ---- raster measurements on pair 0, in half pixels ------------------
    integer errors = 0;
    integer t = 0;                       // half-pixel count
    integer t_hrst = -1, t_hblnk = -1, t_hsync = -1;
    integer t_vrst = -1, t_vblnk = -1, t_vsync = -1;
    integer lines = 0, lines_checked = 0, frames = 0;
    integer n_cen = 0, n_pxl = 0, act = 0, act_line = 0;
    integer hmax = 0, vmax = 0;
    reg hrst_d = 0, hblnk_d = 0, hsync_d = 1, vrst_d = 0, vblnk_d = 0, vsync_d = 1;
    reg pxl_d = 0, pxl_seen = 0, primed = 0, started = 0;

    task want(input integer got, input integer exp, input [255:0] what);
        if (got !== exp) begin
            errors = errors + 1;
            if (errors <= 20) $display("FAIL %0s: %0d, want %0d (h=%0d v=%0d)", what, got, exp, h, v);
        end
    endtask

    // Sampled on the clk edge of each cen: the values of the half pixel
    // that is ending
    always @(posedge clk) if (cen) begin
        t <= t + 1;
        n_cen <= n_cen + 1;
        if (pxl_cen) n_pxl <= n_pxl + 1;
        pxl_seen <= 1;
        if (pxl_seen && pxl_cen == pxl_d) begin errors = errors + 1; $display("FAIL pxl_cen is not every second cen_xtal"); end
        pxl_d <= pxl_cen;
        hrst_d <= hrst; hblnk_d <= hblnk; hsync_d <= hsync_n;
        vrst_d <= vrst; vblnk_d <= vblnk; vsync_d <= vsync_n;

        if (started) begin
            if (h > hmax) hmax = h;
            if (v > vmax) vmax = v;
        end
        // as the framework samples the picture
        if (pxl_cen && !hblnk && !vblnk) begin act <= act + 1; act_line <= act_line + 1; end

        // H
        if (hrst && !hrst_d) begin
            if (started && t_hrst >= 0) begin
                want(t - t_hrst, 910, "line length");
                lines_checked <= lines_checked + 1;
                if (!vblnk) want(act_line, 374, "unblanked pixels in a line");
            end
            act_line <= 0;
            t_hrst <= t;
            lines <= lines + 1;
            if (!hblnk) want(0, 1, "H BLNK rises with H RST");
        end
        if (!hrst && hrst_d && started) want(t - t_hrst, 2, "H RST width");
        if (hblnk && !hblnk_d) t_hblnk <= t;
        if (!hblnk && hblnk_d && started) begin
            want(t - t_hblnk, 161, "H BLNK width");
            want(h, 80, "count at the end of H BLNK");
        end
        if (!hsync_n && hsync_d) begin
            t_hsync <= t;
            if (started) want(t - t_hblnk, 65, "H BLNK to /H SYNC");
        end
        if (hsync_n && !hsync_d && started) want(t - t_hsync, 64, "/H SYNC width");

        // V
        if (vrst && !vrst_d) begin
            if (started) begin
                want(t - t_vrst, 262 * 910, "frame length");
                want(lines, 262, "lines in a frame");
                want(act, 374 * 246, "unblanked pixels in a frame");
                want(hmax, 454, "highest H count");
                want(vmax, 261, "highest V count");
                frames <= frames + 1;
            end
            // measure from the second V RST: the first frame after power-up
            // starts from the forced counts
            primed <= 1;
            if (primed) started <= 1;
            t_vrst <= t;
            lines <= 1;      // this H RST starts line 1 of the new frame
            act <= 0;
            if (!(hrst && !hrst_d)) want(0, 1, "V RST rises with H RST");
        end
        if (!vrst && vrst_d && started) want(t - t_vrst, 910, "V RST width");
        if (vblnk && !vblnk_d) t_vblnk <= t;
        if (!vblnk && vblnk_d && started) begin
            want(t - t_vblnk, 16 * 910 + 2, "V BLNK width");
            want(v, 16, "count at the end of V BLNK");
        end
        if (!vsync_n && vsync_d) begin
            t_vsync <= t;
            if (started) want(t - t_vblnk, 4 * 910 + 2, "V BLNK to /V SYNC");
        end
        if (vsync_n && !vsync_d && started) want(t - t_vsync, 4 * 910, "/V SYNC width");
    end

    initial begin
        wait (frames == 2);
        repeat (20) @(posedge clk);
        $display("compared samples per pair (one per clk cycle): %0d %0d %0d %0d %0d", c0, c1, c2, c3, c4);
        $display("mismatches per pair: %0d %0d %0d %0d %0d", e0, e1, e2, e3, e4);
        $display("measured: %0d frames, %0d lines, %0d crystal cycles, %0d pixel strobes", frames, lines_checked, n_cen, n_pxl);
        // every pair: more than two frames, at 2.5 clk cycles per half pixel
        if (c0 < 5 * 262 * 910 || c1 < 5 * 262 * 910 || c2 < 5 * 262 * 910 ||
            c3 < 5 * 262 * 910 || c4 < 5 * 262 * 910) begin
            errors = errors + 1;
            $display("FAIL too few samples compared");
        end
        if (lines_checked < 2 * 262) begin errors = errors + 1; $display("FAIL too few lines measured"); end
        if (n_pxl * 2 < n_cen - 1 || n_pxl * 2 > n_cen + 1) begin errors = errors + 1; $display("FAIL pixel rate is not half the crystal rate"); end
        errors = errors + e0 + e1 + e2 + e3 + e4;
        if (errors == 0) $display("PASS sheet 1: module equals the pin-wired reference; 455 x 262 raster, 374 x 246 unblanked, H sync 32 pixels, V sync 4 lines");
        else $display("FAIL sheet 1: %0d mismatches or wrong measurements", errors);
        $finish;
    end
endmodule
