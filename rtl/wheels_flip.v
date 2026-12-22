// Flip screen: the picture turned 180 degrees for a CRT mounted
// counter-clockwise (CCW). Display choice, NOT ORIGINAL CIRCUITRY.
//
// The cabinet's monitor is on its side with H running down the screen
// (docs/SHEET_07_LOGIC.md: the digits stand upright that way), which is a
// monitor turned clockwise. On a CRT turned the other way (CCW) the game is
// upside down; this module gives each frame with its active pixels in
// reverse order, which is the 180-degree turn (H and V both mirrored). The
// board is untouched: its counters, sync and blanking run as drawn, so the
// game plays exactly the same, one frame later on screen.
//
// One frame of memory, not two. Pixel p of the active area (counted from 0
// at the end of vertical blanking, in raster order) uses address p in one
// frame and F-1-p in the next. At each pixel the slot is read first (the
// previous frame's pixel F-1-p, the one this position shows when flipped)
// and then overwritten with the new pixel, which the next frame reads at
// the same moment of its own reversed scan. No tearing, and F x DW bits:
// 374 x 246 x 5 = 460 kbit in the game, which stores the level before the
// colours (rtl/wheels_game.v, "video out").
//
// Timing: everything leaves one pixel later than it came in (q from the
// clk after ce_pix, the rest at ce_pix). The read is on the clk after
// ce_pix and the write one clk later (clk is 8 x the pixel rate), so read
// and write never meet in one cycle.
`default_nettype none

module wheels_flip #(
    parameter integer W  = 374,   // active pixels per line (docs/SHEET_01_LOGIC.md)
    parameter integer H  = 246,   // active lines per frame
    parameter integer DW = 5      // bits per pixel
) (
    input  wire          clk,
    input  wire          ce_pix,
    input  wire [DW-1:0] d,
    input  wire          hs, vs, hb, vb,
    output wire [DW-1:0] q,          // the flipped pixel, 0 in blanking
    output reg           hs_q = 1'b0, vs_q = 1'b0,
    output reg           hb_q = 1'b1, vb_q = 1'b1
);
    localparam integer F  = W * H;
    localparam integer AW = $clog2(F);
    localparam integer  LAST_I = F - 1;
    localparam [AW-1:0] LAST = LAST_I[AW-1:0];

    (* ramstyle = "no_rw_check, M10K" *) reg [DW-1:0] mem [0:F-1];

    reg [AW-1:0] up = {AW{1'b0}};   // p
    reg [AW-1:0] dn = LAST;         // F-1-p
    reg          dir = 1'b0;        // 0: this frame uses address p, 1: F-1-p
    reg [AW-1:0] addr = {AW{1'b0}};
    reg [DW-1:0] wdata = {DW{1'b0}}, rd = {DW{1'b0}};
    reg          act = 1'b0;        // the pixel now leaving was active
    reg          rd_now = 1'b0, wr_now = 1'b0;

    always @(posedge clk) begin
        rd_now <= 1'b0;
        wr_now <= rd_now;
        if (ce_pix) begin
            hs_q <= hs;  vs_q <= vs;  hb_q <= hb;  vb_q <= vb;
            act  <= !hb && !vb;
            if (vb) begin
                up <= {AW{1'b0}};
                dn <= LAST;
                if (!vb_q) dir <= ~dir;        // once per frame
            end else if (!hb) begin
                addr   <= dir ? dn : up;
                wdata  <= d;
                rd_now <= 1'b1;
                // Stay on the last slot if a frame were ever longer than F
                // (only before the board's counters settle at power-up)
                if (up != LAST) begin
                    up <= up + 1'b1;
                    dn <= dn - 1'b1;
                end
            end
        end
        if (rd_now) rd <= mem[addr];           // the previous frame's pixel
        if (wr_now) mem[addr] <= wdata;        // then this frame's
    end

    assign q = act ? rd : {DW{1'b0}};
endmodule

`default_nettype wire
