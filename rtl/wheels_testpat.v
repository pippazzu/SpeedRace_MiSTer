// SPDX-License-Identifier: GPL-3.0-or-later
// NOT ORIGINAL CIRCUITRY. Placeholder picture for the Wheels core until the
// video sheets are traced and implemented.
//
// Since 11 November 2026 the raster is the real one: this module takes the
// H and V counts and the blanking of sheet 1 (wheels_timing.v) and only
// paints a test pattern into the unblanked area: a white border round it, a
// grey grid every 32 pixels, eight colour bars in the middle and a white
// square that moves one pixel per frame. Nothing of the pattern is read
// from the schematics.
//
// The unblanked area as the framework samples it is 374 x 246: H counts 80..453
// and V counts 16..261 (docs/SHEET_01_LOGIC.md). x and y below count from
// its top left corner. The colour is combinational in the counts, so it is
// in step with the blanking.
module wheels_testpat(
    input            clk,
    input            pxl_cen,
    input      [8:0] h,        // 256(H)..1(H)
    input      [8:0] v,        // 256(V)..1(V)
    input            hblank,   // H BLNK
    input            vblank,   // V BLNK
    output     [3:0] red,
    output     [3:0] green,
    output     [3:0] blue
);
    localparam [8:0] H0 = 9'd80,  W  = 9'd374;
    localparam [8:0] V0 = 9'd16,  HT = 9'd246;

    reg [7:0] frame = 8'd0;
    reg       vb_d  = 1'b0;
    always @(posedge clk) if (pxl_cen) begin
        vb_d <= vblank;
        if (vblank && !vb_d) frame <= frame + 8'd1;
    end

    wire [8:0] x = h - H0;
    wire [8:0] y = v - V0;
    wire border = x == 9'd0 || x == W - 9'd1 || y == 9'd0 || y == HT - 9'd1;
    wire grid   = x[4:0] == 5'd0 || y[4:0] == 5'd0;
    wire bars   = y >= 9'd96 && y < 9'd144;
    wire [2:0] bar = x[7:5] ^ 3'd7;   // white on the left
    wire [8:0] sq_x = {1'b0, frame} + 9'd16;
    wire square = x >= sq_x && x < sq_x + 9'd16 && y >= 9'd168 && y < 9'd184;

    reg [11:0] rgb;
    always @* begin
        if (hblank || vblank)     rgb = 12'h000;
        else if (border | square) rgb = 12'hfff;
        else if (bars)            rgb = {{4{bar[2]}}, {4{bar[1]}}, {4{bar[0]}}};
        else if (grid)            rgb = 12'h777;
        else                      rgb = 12'h000;
    end
    assign {red, green, blue} = rgb;
endmodule
