// The gear shown as "HI" or "LO" in the bottom left corner, as the Monaco
// GP core shows its gear (23 November and 11 December 2026). NOT
// ORIGINAL CIRCUITRY: a display aid, switched off with the OSD item "Gear
// display"; Wheels only.
//
// Drawn upright in the cabinet's view, as sheet 7's digits stand (the
// monitor is turned: H runs down the screen, V from right to left,
// docs/SHEET_07_LOGIC.md). As the Speed Race panel (wheels_srpanel.v),
// x = 261 - V (0 at the left) and y = H - 80 (0 at the top). Two 5 x 7
// letters, one pixel per dot as Monaco GP's (each dot one line by one
// pixel), a column apart, on a black box one pixel larger all round:
// the box at x 24-36, y 324-332 (V 225-237, H 404-412), the first letter on
// x 25-29, the second on x 31-35, both on y 325-331 (H 405-411). That is on
// the left shoulder (V 208-261), in from the left edge and up from the
// bottom by about as much as the Speed Race score box is from the top left,
// and as Monaco GP's gear (about 32 pixels in). The game top draws a lit
// dot at level 15, in the picture's own colour (green or grey).
//
// History: on 23 November 2026 the letters were drawn twice as tall
// (two pixels a dot), first at H 84-111, lines 238-255 (in the CRT's
// overscan), then between the score and the time (H 129-142, V 130-141).
// Moved to the bottom left corner and made smaller on 11 December 2026.
//
module wheels_gearosd(
    input  [8:0] h,       // H count (sheet 1)
    input  [8:0] v,       // V count (sheet 1)
    input        high,    // the shifter is in high gear
    output       on,      // this pixel is the indicator's box
    output       lit      // and it is a letter's
);
    // 5 x 7 letters, row 0 at the top, bit 4 the leftmost column
    function [4:0] glyph(input [1:0] ch, input [2:0] row);
        case (ch)
            2'd0: glyph = (row == 3'd3) ? 5'b11111 : 5'b10001;                   // H
            2'd1: glyph = (row == 3'd0 || row == 3'd6) ? 5'b01110 : 5'b00100;    // I
            2'd2: glyph = (row == 3'd6) ? 5'b11111 : 5'b10000;                   // L
            default: glyph = (row == 3'd0 || row == 3'd6) ? 5'b01110 : 5'b10001; // O
        endcase
    endfunction

    wire [8:0] x = 9'd261 - v;
    wire [8:0] y = h - 9'd80;
    assign on = (x >= 9'd24) && (x <= 9'd36) && (y >= 9'd324) && (y <= 9'd332);

    wire       in_rows = (y >= 9'd325) && (y <= 9'd331);
    wire       first   = (x >= 9'd25) && (x <= 9'd29);
    wire       second  = (x >= 9'd31) && (x <= 9'd35);
    /* verilator lint_off UNUSEDSIGNAL */
    wire [8:0] col     = x - (second ? 9'd31 : 9'd25);     // 0-4 inside a letter
    wire [8:0] row     = y - 9'd325;                       // 0-6
    /* verilator lint_on UNUSEDSIGNAL */
    wire [1:0] ch      = high ? (second ? 2'd1 : 2'd0) : (second ? 2'd3 : 2'd2);
    wire [4:0] bits    = glyph(ch, row[2:0]);
    assign lit = on && in_rows && (first || second) && bits[3'd4 - col[2:0]];
endmodule
