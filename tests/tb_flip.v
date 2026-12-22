// The flip screen (rtl/wheels_flip.v, NOT ORIGINAL CIRCUITRY) on its own.
// sources: rtl/wheels_flip.v
// top: tb_flip
//
// Two rasters with ce_pix every 8 clk, as in the core: a small one (7 x 5
// active in 10 x 7, 12-bit pixels, so every pixel of every frame has its
// own value) for 6 frames, and the board's (374 x 246 active in 455 x 262,
// 5 bits, 81 pixels of blanking and 16 lines first) for
// 4 frames. From the second frame on, every active pixel must leave one
// pixel late as the previous frame's pixel F-1-p; every blanked one as 0;
// sync and blanking exactly one pixel late.
`timescale 1ns/1ps

module tb_flip;
    reg clk = 0;
    always #8.730159 clk = ~clk;    // 57.272727 MHz
    reg [2:0] div = 3'd0;
    always @(posedge clk) div <= div + 3'd1;
    wire ce = (div == 3'd7);

    integer errors = 0, checked = 0;

    raster #(.W(7),   .H(5),   .HT(10),  .VT(7),   .HB(3),  .VB(2),  .DW(12), .FRAMES(6)) r_small(.clk(clk), .ce(ce));
    raster #(.W(374), .H(246), .HT(455), .VT(262), .HB(81), .VB(16), .DW(5),  .FRAMES(4)) r_board(.clk(clk), .ce(ce));

    initial begin
        wait (r_small.done && r_board.done);
        errors  = r_small.errors + r_board.errors;
        checked = r_small.checked + r_board.checked;
        $display("tb_flip: %0d pixels checked (small %0d, board %0d), %0d errors",
                 checked, r_small.checked, r_board.checked, errors);
        if (errors == 0 && r_small.checked == 4 * 35 && r_board.checked == 2 * 374 * 246)
            $display("PASS");
        else
            $display("FAIL");
        $finish;
    end
endmodule

// A raster driving one wheels_flip, with its own checker. Blanking first in
// each line and frame; sync in the middle of each blanking.
module raster #(
    parameter integer W = 7, H = 5, HT = 11, VT = 9, HB = 3, VB = 2, DW = 12, FRAMES = 6
) (
    input wire clk,
    input wire ce
);
    localparam integer F = W * H;
    integer h = 0, v = 0, frame = 0;
    integer errors = 0, checked = 0;
    reg done = 1'b0;

    wire hb = (h < HB), vb = (v < VB);
    wire hs = (h == HB / 2), vs = (v == VB / 2);
    wire act = !hb && !vb;
    wire [31:0] p = (v - VB) * W + (h - HB);
    // A value per pixel and frame (small raster: all distinct)
    function [DW-1:0] pix(input integer fr, input integer pp);
        pix = (fr * 97 + pp * 13 + 5);
    endfunction
    wire [DW-1:0] d = act ? pix(frame, p) : {DW{1'b0}};

    wire [DW-1:0] q;
    wire hs_q, vs_q, hb_q, vb_q;
    wheels_flip #(.W(W), .H(H), .DW(DW)) dut(
        .clk(clk), .ce_pix(ce), .d(d), .hs(hs), .vs(vs), .hb(hb), .vb(vb),
        .q(q), .hs_q(hs_q), .vs_q(vs_q), .hb_q(hb_q), .vb_q(vb_q));

    // What was sent at the last ce, checked against what leaves at this one
    reg          e_hs = 0, e_vs = 0, e_hb = 1, e_vb = 1, e_act = 0, valid = 0;
    reg [DW-1:0] e_q = 0;

    always @(posedge clk) if (ce && !done) begin
        if (valid) begin
            if ({hs_q, vs_q, hb_q, vb_q} !== {e_hs, e_vs, e_hb, e_vb}) begin
                errors = errors + 1;
                if (errors < 10) $display("sync %0dx%0d: got %b want %b", W, H,
                    {hs_q, vs_q, hb_q, vb_q}, {e_hs, e_vs, e_hb, e_vb});
            end
            if (q !== e_q) begin
                errors = errors + 1;
                if (errors < 10) $display("pixel %0dx%0d frame %0d: got %h want %h", W, H, frame, q, e_q);
            end
            if (e_act && frame >= 2) checked = checked + 1;
        end
        // the pixel this one shows when flipped: the previous frame's F-1-p
        e_hs <= hs; e_vs <= vs; e_hb <= hb; e_vb <= vb; e_act <= act && frame >= 1;
        e_q  <= (act && frame >= 1) ? pix(frame - 1, F - 1 - p) : {DW{1'b0}};
        valid <= (frame >= 1);
        // step the raster
        if (h == HT - 1) begin
            h <= 0;
            if (v == VT - 1) begin
                v <= 0;
                frame <= frame + 1;
                if (frame + 1 == FRAMES) done <= 1'b1;
            end else
                v <= v + 1;
        end else
            h <= h + 1;
    end
endmodule
