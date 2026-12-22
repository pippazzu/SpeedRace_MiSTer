// Speed Race (Taito, 1974): the score panel, the lamps and the 16-LED time
// ring, drawn over the picture. NOT ORIGINAL CIRCUITRY.
//
// Speed Race shows its score on a 3-digit LED panel above the screen and
// its time on a ring of 16 LEDs beside it (the Taito service instructions,
// docs/SPEED_RACE.md, "The game"). No Speed Race circuitry has been read,
// so this module is a stand-in that shows those two displays from the
// Wheels board's own counters (sheet 7):
//   - the score: C11, B11, A11 (units, tens, hundreds, BCD), with leading
//     zeros blank, as the video shows the real panel. Two rows, 1st PLAYER
//     and 2nd PLAYER: a game started by a coin is the 1st player's, a game
//     started with NEXT PLAY (the Start button) the 2nd player's (manual
//     p. 4). The board has one score counter, which start clears, so the
//     1st player's score is kept here while the 2nd plays; a new 1st
//     player's game blanks the 2nd row;
//   - three lamps (manual p. 4, wiring diagram AAR 00080): 1st PLAYER (the
//     1st player's game is on), the red NEXT PLAY lamp (a credit waits
//     after a game, or the 2nd player's game is on) and GAME OVER (no game
//     on), and the CHAMPION RACE lamp (wiring diagram AAR 00080). GAME
//     OVER is written under the time ring, "GAME" over "OVER" in 3 x 5
//     letters, since 24 November 2026 (the 3 x 3 lamp in
//     the score box went unseen). Since 11 December 2026 the same letters
//     write "2P" under the score box while
//     the 2nd player's game is on, and "CHAMP" under it while the CHAMPION
//     race is chosen (it replaces the CHAMPION RACE lamp);
//   - extended play: a 3-pixel tick
//     inside the ring on LED 13's row, pointing at LED 13, the first LED
//     of the extended run, at 9 o'clock (as on the cabinet; from 11
//     December it pointed at LED 12); and "EXT" over
//     "PLAY" under the ring once extended play is earned and while it runs
//     (sheet 9's X PLY, L10 pin 8, high with XPLY A or XPLY B set), in
//     GAME OVER's place, which shows only between games;
//   - the ring: the top LED lights at the start, the others one by one
//     clockwise. Without extended play the game ends as the 12th lights;
//     with it, the game runs on to the 16th (manual p. 4). The Wheels time
//     runs 120 counts (D11, E11, OT), and extended play runs the 120
//     counts again (sheet 9). Here LEDs 2-11 light evenly over the first
//     120 counts (LED n at 120 x (n - 1) / 11 counts), the 12th at its
//     end (the first GMCKLD); LEDs 13-15 light every 30 counts of the
//     second run, and the 16th at its end. How the real ring is clocked is
//     not known. The counts are counted, not read from the digits: each
//     count changes D11 (the units) once. Reading the three digits was
//     wrong at 100 -> 099: E10a toggles on the borrow
//     while GTCNT is low, a frame before the units and tens roll on
//     GTCNT's rise, so the counter shows 000 with OT high for about 19 ms.
//     That read as all 120 counts gone: the ring jumped to 11 LEDs and,
//     never going back, stayed there to the end of the game.
// The ring holds its last state while IGNTN is low (between games).
//
// Where it is drawn, in the cabinet's view (the monitor is turned, H runs
// down the screen and V from right to left, as sheet 7's digits stand,
// docs/SHEET_07_LOGIC.md): x = 261 - V (0 at the left), y = H - 80 (0 at
// the top). The scores in a black box at x 24-50, y 41-72 (V 211-237,
// H 121-152): digit cells 5 x 9 with 1-pixel strokes, the 1st row on
// y 43-51, the 2nd on y 55-63; the lamps 3 x 3, 1st PLAYER at (27, 47),
// NEXT PLAY at (27, 59), CHAMPION RACE at (33, 69) (GAME OVER was a lamp
// at (27, 69) until 24 November 2026). GAME OVER, only between games, in a
// black box at x 204-220, y 68-80 under the ring: letter cells 3 x 5 a
// column apart, "GAME" on x 205-219, y 69-73 and "OVER" on y 75-79. "EXT"
// over "PLAY" in the same place and the same way during a game, once
// extended play is earned. The tick: x 206-208, y 57, inside the ring on
// LED 13's row (LED 13 is at (204, 57); one pixel between), always.
// Under the
// score box, each word in its own black box only while it shows: "2P" on
// x 25-31, y 75-79 (box x 24-32, y 74-80) and "CHAMP" on x 25-43, y 81-85
// (box x 24-44, y 80-86).
// The ring is 16 single pixels on a circle round (212, 57) (V 49, H 137),
// with no box. Both on the shoulders, outside the boundary lines (V 64-65
// and 206-207), and in from the screen's edges by about as much as the
// Monaco GP core's score and time, inside a CRT's overscan (they were at
// x 4-30, y 2-33 and round (230, 13)). Black and white only: lit
// segments, LEDs and lamps are level 15, everything else 0, so unlit LEDs
// and lamps are black (the first version had 10 x 18 digits, 5 x 5 lamps
// and LEDs, and grey for
// the unlit ones). The game top draws level 15 as white.
module wheels_srpanel(
    input            clk,
    input      [8:0] h,          // H count 0-454 (sheet 1)
    input      [8:0] v,          // V count 0-261 (sheet 1)
    input      [3:0] score_u,    // C11 QA-QD
    input      [3:0] score_t,    // B11 QA-QD
    input      [3:0] score_h,    // A11 QA-QD
    input      [3:0] time_u,     // D11 QA-QD: changes once per count
    input            IGNTN,      // E10 pin 5: the game is on
    input            GMCKLD,     // F11 pin 6: the time reloads
    input            ACTIVE,     // sheet 9 ACTIVE: a credit is ready
    input            next_play,  // the Start button (Speed Race's NEXT PLAY)
    input            champ,      // the CHAMPION race is chosen: "CHAMP"
    input            xply,       // sheet 9's X PLY (L10 pin 8): extended play earned or on
    output           on,         // this pixel is the panel's
    output     [3:0] lvl,        // its level, 0-15
    output reg [4:0] leds = 5'd0 // LEDs lit, 0-16
);
    // ---- the ring's state ---------------------------------------------------
    // elapsed counts of the current run: D11's changes since the game's
    // start or the last reload (000 -> 120 leaves D11 at 0)
    reg  [6:0] e   = 7'd0;
    reg  [3:0] u_d = 4'd0;
    wire [10:0] e11  = {4'd0, e} * 11'd11;
    // LEDs lit in the first run: 1 + the number of k in 1..10 with 11e >= 120k
    reg  [4:0] lit1;
    reg  [4:0] lit2;
    integer k;
    always @* begin
        lit1 = 5'd1;
        for (k = 1; k <= 10; k = k + 1)
            if ({21'd0, e11} >= 120 * k) lit1 = lit1 + 5'd1;
        lit2 = 5'd12 + ((e >= 7'd30) ? 5'd1 : 5'd0) + ((e >= 7'd60) ? 5'd1 : 5'd0)
                     + ((e >= 7'd90) ? 5'd1 : 5'd0);
    end

    reg ig_d = 1'b0, gm_d1 = 1'b0, gm_d2 = 1'b0, run2 = 1'b0;
    // ---- the players ----------------------------------------------------------
    reg       np_wait = 1'b0;        // NEXT PLAY pressed while no game is on
    reg       p2 = 1'b0;             // the game on (or the last) is the 2nd player's
    reg       p2_shown = 1'b0;       // the 2nd row shows the score
    reg       played = 1'b0;
    reg [3:0] p1_u = 4'd0, p1_t = 4'd0, p1_h = 4'd0;
    always @(posedge clk) begin
        if (IGNTN && !ig_d) begin
            p2       <= np_wait;
            p2_shown <= np_wait;
            np_wait  <= 1'b0;
            played   <= 1'b1;
        end else if (next_play && !IGNTN) np_wait <= 1'b1;
        if (IGNTN && ig_d && !p2) begin   // the 1st player's score
            p1_u <= score_u; p1_t <= score_t; p1_h <= score_h;
        end
    end
    wire lamp1 = IGNTN && !p2;
    wire lamp2 = (IGNTN && p2) || (!IGNTN && ACTIVE && played);
    wire lamp_go = !IGNTN;

    wire [4:0] lit = run2 ? lit2 : lit1;
    always @(posedge clk) begin
        u_d <= time_u;
        if ((IGNTN && !ig_d) || GMCKLD) e <= 7'd0;
        else if (IGNTN && time_u != u_d && e != 7'd120) e <= e + 7'd1;
    end
    always @(posedge clk) begin
        ig_d  <= IGNTN;
        gm_d1 <= GMCKLD;
        gm_d2 <= gm_d1;
        if (IGNTN && !ig_d) begin
            leds <= 5'd1;                       // the top LED at the start
            run2 <= 1'b0;
        end else if (IGNTN) begin
            if (GMCKLD && !gm_d1) begin
                leds <= run2 ? 5'd16 : 5'd12;   // the end of a run
                run2 <= 1'b1;
            end else if (!GMCKLD && !gm_d1 && !gm_d2 && lit > leds)
                leds <= lit;                    // the time has settled
        end
    end

    // ---- the picture ----------------------------------------------------------
    // the score box's own frame: its corner (x 20, y 39) is (0, 0), so the
    // digits and lamps below keep the numbers of the first layout
    localparam [8:0] SX = 9'd20, SY = 9'd39;
    // the ring's centre
    localparam signed [9:0] RX = 10'sd212, RY = 10'sd57;
    wire [8:0] x  = 9'd261 - v;
    wire [8:0] y  = h - 9'd80;
    wire [8:0] xs = x - SX;     // wraps to large values left of and above the box
    wire [8:0] ys = y - SY;

    // seven segments {a,b,c,d,e,f,g} of a BCD digit
    function [6:0] seg7(input [3:0] d);
        case (d)
            4'd0: seg7 = 7'b1111110;
            4'd1: seg7 = 7'b0110000;
            4'd2: seg7 = 7'b1101101;
            4'd3: seg7 = 7'b1111001;
            4'd4: seg7 = 7'b0110011;
            4'd5: seg7 = 7'b1011011;
            4'd6: seg7 = 7'b1011111;
            4'd7: seg7 = 7'b1110000;
            4'd8: seg7 = 7'b1111111;
            4'd9: seg7 = 7'b1111011;
            default: seg7 = 7'b0000000;
        endcase
    endfunction
    // a digit cell is 5 wide (x) by 9 high (y), strokes 1 thick
    function lit_seg(input [6:0] s, input [2:0] dx, input [3:0] dy);
        lit_seg = (s[6] && dy == 4'd0)                       // a
               || (s[5] && dx == 3'd4 && dy <= 4'd4)         // b
               || (s[4] && dx == 3'd4 && dy >= 4'd4)         // c
               || (s[3] && dy == 4'd8)                       // d
               || (s[2] && dx == 3'd0 && dy >= 4'd4)         // e
               || (s[1] && dx == 3'd0 && dy <= 4'd4)         // f
               || (s[0] && dy == 4'd4);                      // g
    endfunction

    // one row of three digits (cells at x 11, 17, 23, y from y0), blank
    // leading zeros; nothing when show is low
    /* verilator lint_off UNUSEDSIGNAL */
    function digits(input [8:0] px, input [8:0] py, input [8:0] y0, input show,
                    input [3:0] dh, input [3:0] dt, input [3:0] du);
        reg [8:0] yy, xh, xt, xu;
        reg       bh, bt;
        begin
            yy = py - y0;
            xh = px - 9'd11; xt = px - 9'd17; xu = px - 9'd23;
            bh = (dh == 4'd0);
            bt = bh && (dt == 4'd0);
            digits = show && (py >= y0) && (yy <= 9'd8) && (
                     ((px >= 9'd11) && (px <= 9'd15) && !bh && lit_seg(seg7(dh), xh[2:0], yy[3:0])) ||
                     ((px >= 9'd17) && (px <= 9'd21) && !bt && lit_seg(seg7(dt), xt[2:0], yy[3:0])) ||
                     ((px >= 9'd23) && (px <= 9'd27) && lit_seg(seg7(du), xu[2:0], yy[3:0])));
        end
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
    // a 3 x 3 lamp centred on (cx, cy)
    function lamp_at(input [8:0] px, input [8:0] py, input [8:0] cx, input [8:0] cy);
        lamp_at = (px + 9'd1 >= cx) && (px <= cx + 9'd1) && (py + 9'd1 >= cy) && (py <= cy + 9'd1);
    endfunction
    // 3 x 5 letters: each row of a glyph is 3 pixels, left pixel in bit 2.
    // Codes: 0 G, 1 A, 2 M, 3 E, 4 O, 5 V, 6 R, 7 C, 8 H, 9 P, 10 "2",
    // 11 X, 12 T, 13 L, 14 Y
    function [2:0] glyph(input [3:0] c, input [2:0] r);
        reg [14:0] g;
        begin
            case (c)
                4'd0:  g = 15'b111_100_101_101_111;   // G
                4'd1:  g = 15'b010_101_111_101_101;   // A
                4'd2:  g = 15'b101_111_111_101_101;   // M
                4'd3:  g = 15'b111_100_110_100_111;   // E
                4'd4:  g = 15'b111_101_101_101_111;   // O
                4'd5:  g = 15'b101_101_101_101_010;   // V
                4'd6:  g = 15'b110_101_110_101_101;   // R
                4'd7:  g = 15'b111_100_100_100_111;   // C
                4'd8:  g = 15'b101_101_111_101_101;   // H
                4'd9:  g = 15'b110_101_110_100_100;   // P
                4'd10: g = 15'b110_001_010_100_111;   // 2
                4'd11: g = 15'b101_101_010_101_101;   // X
                4'd12: g = 15'b111_010_010_010_010;   // T
                4'd13: g = 15'b100_100_100_100_111;   // L
                4'd14: g = 15'b101_101_010_010_010;   // Y
                default: g = 15'd0;
            endcase
            glyph = (r > 3'd4) ? 3'b000 : g[14 - 3*r -: 3];
        end
    endfunction
    // a word of up to 5 letters (codes in 4-bit fields, the first in the
    // high field, n letters), its first letter's top left at (x0, y0):
    // letter cells 3 x 5, 4 pixels apart
    /* verilator lint_off UNUSEDSIGNAL */
    function word(input [8:0] px, input [8:0] py, input [8:0] x0, input [8:0] y0,
                  input [2:0] n, input [19:0] codes);
        reg [8:0] dx, dy;
        reg [2:0] li;
        reg [3:0] c;
        reg [2:0] row;
        begin
            dx = px - x0; dy = py - y0;
            li = dx[4:2];
            c  = codes[19 - 4*li -: 4];
            row = glyph(c, dy[2:0]);
            word = (px >= x0) && (py >= y0) && (dy <= 9'd4) && (dx <= 9'd19)
                && (li < n) && (dx[1:0] != 2'd3) && row[2'd2 - dx[1:0]];
        end
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
    // under the ring: "GAME" over "OVER" between games; "EXT" over "PLAY"
    // during a game once extended play is earned
    wire go_box  = lamp_go && (x >= 9'd204) && (x <= 9'd220) && (y >= 9'd68) && (y <= 9'd80);
    wire xp_on   = IGNTN && xply;
    wire xp_box  = xp_on && (x >= 9'd204) && (x <= 9'd220) && (y >= 9'd68) && (y <= 9'd80);
    wire game_over_lit = go_box && (word(x, y, 9'd205, 9'd69, 3'd4, {4'd0, 4'd1, 4'd2, 4'd3, 4'd0})
                                 || word(x, y, 9'd205, 9'd75, 3'd4, {4'd4, 4'd5, 4'd3, 4'd6, 4'd0}));
    wire ext_lit = xp_box && (word(x, y, 9'd205, 9'd69, 3'd3, {4'd3, 4'd11, 4'd12, 8'd0})
                           || word(x, y, 9'd205, 9'd75, 3'd4, {4'd9, 4'd13, 4'd1, 4'd14, 4'd0}));
    // the tick inside the ring, in line with LED 13 (9 o'clock)
    wire tick = (y == 9'd57) && (x >= 9'd206) && (x <= 9'd208);
    // under the score box: "2P" and "CHAMP"
    wire p2_on    = IGNTN && p2;
    wire p2_box   = p2_on && (x >= 9'd24) && (x <= 9'd32) && (y >= 9'd74) && (y <= 9'd80);
    wire ch_box   = champ && (x >= 9'd24) && (x <= 9'd44) && (y >= 9'd80) && (y <= 9'd86);
    wire p2_lit   = p2_box && word(x, y, 9'd25, 9'd75, 3'd2, {4'd10, 4'd9, 12'd0});
    wire ch_lit   = ch_box && word(x, y, 9'd25, 9'd81, 3'd5, {4'd7, 4'd8, 4'd1, 4'd2, 4'd9});

    wire score_box = (xs >= 9'd4) && (xs <= 9'd30) && (ys >= 9'd2) && (ys <= 9'd33);
    wire dig1  = digits(xs, ys, 9'd4,  1'b1,     p1_h, p1_t, p1_u);
    wire dig2  = digits(xs, ys, 9'd16, p2_shown, score_h, score_t, score_u);
    wire lamp_lit = score_box && (
                    (lamp_at(xs, ys, 9'd7, 9'd8)   && lamp1)     // 1st PLAYER, beside row 1
                 || (lamp_at(xs, ys, 9'd7, 9'd20)  && lamp2));   // NEXT PLAY, beside row 2

    // the ring: 16 single pixels on a circle centred on (RX, RY), 8 across
    // and 9 down (the pixel is about 1/1.14 of a line), LED 1 at the top,
    // then clockwise; no box, so the picture shows between them
    function signed [9:0] ring_dx(input [3:0] n);
        case (n)
            4'd0: ring_dx = 0;    4'd1: ring_dx = 3;    4'd2: ring_dx = 6;    4'd3: ring_dx = 7;
            4'd4: ring_dx = 8;    4'd5: ring_dx = 7;    4'd6: ring_dx = 6;    4'd7: ring_dx = 3;
            4'd8: ring_dx = 0;    4'd9: ring_dx = -3;   4'd10: ring_dx = -6;  4'd11: ring_dx = -7;
            4'd12: ring_dx = -8;  4'd13: ring_dx = -7;  4'd14: ring_dx = -6;  default: ring_dx = -3;
        endcase
    endfunction
    function signed [9:0] ring_dy(input [3:0] n);
        case (n)
            4'd0: ring_dy = -9;   4'd1: ring_dy = -8;   4'd2: ring_dy = -6;   4'd3: ring_dy = -3;
            4'd4: ring_dy = 0;    4'd5: ring_dy = 3;    4'd6: ring_dy = 6;    4'd7: ring_dy = 8;
            4'd8: ring_dy = 9;    4'd9: ring_dy = 8;    4'd10: ring_dy = 6;   4'd11: ring_dy = 3;
            4'd12: ring_dy = 0;   4'd13: ring_dy = -3;  4'd14: ring_dy = -6;  default: ring_dy = -8;
        endcase
    endfunction
    wire signed [9:0] rx = $signed({1'b0, x}) - RX;
    wire signed [9:0] ry = $signed({1'b0, y}) - RY;
    reg       led_here, led_lit;
    integer   n;
    always @* begin
        led_here = 1'b0;
        led_lit  = 1'b0;
        for (n = 0; n < 16; n = n + 1)
            if (rx == ring_dx(n[3:0]) && ry == ring_dy(n[3:0])) begin
                led_here = 1'b1;
                led_lit  = (n < leds);
            end
    end

    // black and white only: lit is 15, everything else in the panel 0
    assign on  = score_box || led_here || go_box || xp_box || tick || p2_box || ch_box;
    assign lvl = (dig1 || dig2 || (led_here && led_lit) || lamp_lit || game_over_lit
                  || ext_lit || tick || p2_lit || ch_lit) ? 4'd15 : 4'd0;
endmodule
