// The Speed Race panel (rtl/wheels_srpanel.v, NOT ORIGINAL CIRCUITRY):
// the 16-LED time ring's state over a game with and without extended play,
// and what it draws. First version 23 November 2026; 2P, CHAMP and EXT PLAY
// words and the extended-play tick, 11 December 2026.
// sources: rtl/wheels_srpanel.v
// top: tb_srpanel
//
// The ring, from sheet 7's time counter driven by the testbench:
//   - IGNTN rising lights LED 1;
//   - in the first run, after each count, 1 + #{k in 1..10 : 11 e >= 120 k}
//     LEDs, e = 120 - time (never fewer than before), also across the
//     board's 000-with-OT-high step at 100 -> 099;
//   - while the counter sits at 000 with GMCKLD high, the ring does not
//     jump; at the first GMCKLD 12 LEDs;
//   - in the second run (extended play) 12 + floor(e / 30), at most 15;
//     at the second GMCKLD 16;
//   - with IGNTN low the ring holds; a new game starts from 1.
// The players and the picture, over the whole visible raster (H 80-453,
// V 16-261), in the cabinet's view (x = 261 - V, y = H - 80):
//   - the panel only inside the score box (x 24-50, y 41-72), on the
//     ring's 16 pixels and, between games only, in the GAME OVER box under
//     the ring (x 204-220, y 68-80) (a circle round (212, 57), 8 across, 9 down, typed
//     here again; moved in from the edges, 23 November 2026); black and white only (levels 0 and 15, 23
//     November 2026, with the smaller panel and the 1-pixel ring);
//   - digit areas (cells 5 x 9, strokes 1; an 8 is 27 pixels, a 0 24,
//     a 5 21, a 1 9), blank leading zeros;
//   - a coin game is the 1st player's: its score on row 1 (y 43-51), row 2
//     (y 55-63) blank, the 1st PLAYER lamp lit;
//   - between games with a credit: the NEXT PLAY lamp lit and GAME OVER
//     written, "GAME" over "OVER" in 3 x 5 letters (typed here again,
//     pixel by pixel: 84 lit, 24 November 2026, it was a lamp
//     at (27, 69)), none of it in a game;
//   - a game started after NEXT PLAY is the 2nd player's: row 2 follows
//     the score, row 1 keeps the 1st player's, the NEXT PLAY lamp lit;
//   - the next coin game blanks row 2;
//   - "CHAMP" follows champ, under the score box: its box x 24-44,
//     y 80-86, the letters from (25, 81) (typed here again: 50 lit); the
//     CHAMPION RACE lamp at (33, 69) is gone (no lit pixel there);
//   - "2P" in the 2nd player's game only, under the score box: its box
//     x 24-32, y 74-80, the letters from (25, 75) (16 lit);
//   - "EXT" over "PLAY" in a game with xply high only, in the GAME OVER
//     box, from (205, 69) and (205, 75) (58 lit), never between games;
//   - the extended-play tick, x 207-209 on y 60 (inside the ring, on LED
//     12's row), always lit;
//   - inside each shown word's box every pixel is the panel's, lit exactly
//     on the letters; with a word not shown its box is not drawn;
//   - lamps 3 x 3 (lit: 9 pixels at 15, dark: none): 1st PLAYER at (27, 47),
//     NEXT PLAY (27, 59);
//   - LEDs: with n lit, the first n ring pixels clockwise from the top at
//     level 15, the others 0.
`timescale 1ns/1ps

module tb_srpanel;
    reg clk = 0;
    always #5 clk = ~clk;

    reg  [8:0] h = 0, v = 0;
    reg  [3:0] su = 0, st = 0, sh = 0, tu = 0, tt = 2;
    reg        ot = 0, igntn = 0, gmckld = 0, active = 0, np = 0, champ = 0, xply = 0;
    reg        p2_exp = 0;    // the testbench's own: the 2nd player's game is on
    wire       on;
    wire [3:0] lvl;
    wire [4:0] leds;
    wheels_srpanel dut(
        .clk(clk),.h(h),.v(v),.score_u(su),.score_t(st),.score_h(sh),
        .time_u(tu),.IGNTN(igntn),.GMCKLD(gmckld),.ACTIVE(active),.next_play(np),.champ(champ),.xply(xply),
        .on(on),.lvl(lvl),.leds(leds));

    integer errors = 0;
    task check(input integer got, input integer want, input [8*48-1:0] what);
        if (got !== want) begin
            errors = errors + 1;
            if (errors < 20) $display("FAIL %0s: %0d, want %0d", what, got, want);
        end
    endtask

    // the time counter shows t (0-120). At 100 -> 099 it first shows 000
    // with OT high, as the board does for GTCNT's low time (E10a toggles on
    // the borrow, the units and tens roll on GTCNT's rise): the ring must
    // not read that as the end of the run (seen on the MiSTer, 24 November
    // 2026: the ring jumped to 11 LEDs there and stayed)
    task show_time(input integer t);
        begin
            if (t == 99 && tu == 0 && tt == 0 && !ot) begin
                ot = 1;
                repeat (4) @(posedge clk);
            end
            ot = (t < 100);
            tt = (t % 100) / 10;
            tu = t % 10;
            repeat (4) @(posedge clk);
        end
    endtask
    function integer want1(input integer e);
        integer k;
        begin
            want1 = 1;
            for (k = 1; k <= 10; k = k + 1) if (11 * e >= 120 * k) want1 = want1 + 1;
        end
    endfunction
    function integer want2(input integer e);
        want2 = 12 + ((e / 30 > 3) ? 3 : e / 30);
    endfunction
    // the end of a run: the counter passes 000, GMCKLD rises, the time
    // reloads to 120 and GMCKLD falls
    task run_end;
        begin
            show_time(0);
            gmckld = 1;
            repeat (6) @(posedge clk);
            show_time(120);
            gmckld = 0;
            repeat (4) @(posedge clk);
        end
    endtask

    // ---- the picture: count over the visible raster -------------------------
    // the ring's pixels, LED 1 (top) first, clockwise
    integer rdx [0:15], rdy [0:15];
    initial begin
        rdx[0] = 0;  rdx[1] = 3;  rdx[2] = 6;  rdx[3] = 7;  rdx[4] = 8;  rdx[5] = 7;  rdx[6] = 6;  rdx[7] = 3;
        rdx[8] = 0;  rdx[9] = -3; rdx[10] = -6; rdx[11] = -7; rdx[12] = -8; rdx[13] = -7; rdx[14] = -6; rdx[15] = -3;
        rdy[0] = -9; rdy[1] = -8; rdy[2] = -6; rdy[3] = -3; rdy[4] = 0;  rdy[5] = 3;  rdy[6] = 6;  rdy[7] = 8;
        rdy[8] = 9;  rdy[9] = 8;  rdy[10] = 6; rdy[11] = 3; rdy[12] = 0; rdy[13] = -3; rdy[14] = -6; rdy[15] = -8;
    end
    function integer led_at(input integer px, input integer py);   // 1-16, 0: none
        integer m;
        begin
            led_at = 0;
            for (m = 0; m < 16; m = m + 1)
                if (px == 212 + rdx[m] && py == 57 + rdy[m]) led_at = m + 1;
        end
    endfunction
    integer n_out, row1, row2, l1, l2, ch, go, go_bad, ring15, ring_lit_ok, other, badlvl;
    integer xp, p2t, tick, words_bad;
    // the other words, '1' lit: rows 0-4 EXT, 5-9 PLAY, 10-14 2P, 15-19 CHAMP
    reg [8*19-1:0] tx [0:19];
    initial begin
        tx[0]  = "11101010111"; tx[1]  = "10001010010"; tx[2]  = "11000100010";
        tx[3]  = "10001010010"; tx[4]  = "11101010010";
        tx[5]  = "110010000100101"; tx[6] = "101010001010101"; tx[7] = "110010001110010";
        tx[8]  = "100010001010010"; tx[9] = "100011101010010";
        tx[10] = "1100110"; tx[11] = "0010101"; tx[12] = "0100110"; tx[13] = "1000100"; tx[14] = "1110100";
        tx[15] = "1110101001001010110"; tx[16] = "1000101010101110101";
        tx[17] = "1000111011101110110"; tx[18] = "1000101010101010100";
        tx[19] = "1110101010101010100";
    end
    function tx_want(input integer px, input integer py, input integer x0, input integer y0,
                     input integer base, input integer w);
        integer r, c;
        reg [8*19-1:0] row;
        begin
            tx_want = 0;
            r = py - y0; c = px - x0;
            if (r >= 0 && r <= 4 && c >= 0 && c < w) begin
                row = tx[base + r];
                tx_want = (row[(w - 1 - c) * 8 +: 8] == "1");
            end
        end
    endfunction
    function in_xp(input integer px, input integer py);
        in_xp = igntn && xply && px >= 204 && px <= 220 && py >= 68 && py <= 80;
    endfunction
    function in_p2(input integer px, input integer py);
        in_p2 = igntn && p2_exp && px >= 24 && px <= 32 && py >= 74 && py <= 80;
    endfunction
    function in_ch(input integer px, input integer py);
        in_ch = champ && px >= 24 && px <= 44 && py >= 80 && py <= 86;
    endfunction
    function in_tick(input integer px, input integer py);
        in_tick = py == 57 && px >= 206 && px <= 208;
    endfunction
    function words_want(input integer px, input integer py);
        words_want = (in_xp(px, py) && (tx_want(px, py, 205, 69, 0, 11) || tx_want(px, py, 205, 75, 5, 15)))
                  || (in_p2(px, py) && tx_want(px, py, 25, 75, 10, 7))
                  || (in_ch(px, py) && tx_want(px, py, 25, 81, 15, 19));
    endfunction
    // GAME OVER as it should be: 5 rows of each line, 15 columns, '1' lit
    reg [8*15-1:0] go_text [0:9];
    initial begin
        go_text[0] = "111001001010111"; go_text[1] = "100010101110100";
        go_text[2] = "101011101110110"; go_text[3] = "101010101010100";
        go_text[4] = "111010101010111";
        go_text[5] = "111010101110110"; go_text[6] = "101010101000101";
        go_text[7] = "101010101100110"; go_text[8] = "101010101000101";
        go_text[9] = "111001001110101";
    end
    function go_want(input integer px, input integer py);   // lit in the GAME OVER text
        integer r, c;
        reg [8*15-1:0] row;
        begin
            go_want = 0;
            r = (py >= 69 && py <= 73) ? py - 69 : (py >= 75 && py <= 79) ? py - 75 + 5 : -1;
            c = px - 205;
            if (r >= 0 && c >= 0 && c < 15) begin
                row = go_text[r];
                go_want = (row[(14 - c) * 8 +: 8] == "1");
            end
        end
    endfunction
    integer x, y, led;
    task scan;
        begin
            n_out = 0; row1 = 0; row2 = 0; l1 = 0; l2 = 0; ch = 0; go = 0; go_bad = 0;
            ring15 = 0; ring_lit_ok = 1; other = 0; badlvl = 0;
            xp = 0; p2t = 0; tick = 0; words_bad = 0;
            for (v = 16; v <= 261; v = v + 1)
                for (h = 80; h <= 453; h = h + 1) begin
                    #1;
                    x = 261 - v;
                    y = h - 80;
                    led = led_at(x, y);
                    if (on && !((x >= 24 && x <= 50 && y >= 41 && y <= 72) || led != 0
                                || (!igntn && x >= 204 && x <= 220 && y >= 68 && y <= 80)
                                || in_xp(x, y) || in_p2(x, y) || in_ch(x, y) || in_tick(x, y))) n_out = n_out + 1;
                    // each shown word's box is the panel's, lit only on its letters
                    if ((in_xp(x, y) || in_p2(x, y) || in_ch(x, y))
                        && (!on || ((lvl == 15) != words_want(x, y)))) words_bad = words_bad + 1;
                    if (in_tick(x, y) && !(on && lvl == 15)) words_bad = words_bad + 1;
                    // between games the GAME OVER box is all the panel's, lit only on the text
                    if (!igntn && x >= 204 && x <= 220 && y >= 68 && y <= 80
                        && (!on || ((lvl == 15) != go_want(x, y)))) go_bad = go_bad + 1;
                    if (led != 0 && !on) n_out = n_out + 1;
                    if (on && lvl != 0 && lvl != 15) badlvl = badlvl + 1;
                    if (led != 0 && on && ((lvl == 15) != (led <= leds))) ring_lit_ok = 0;
                    if (on && lvl != 0) begin
                        if (led != 0) ring15 = ring15 + 1;
                        else if (in_tick(x, y)) tick = tick + 1;
                        else if (in_xp(x, y)) xp = xp + 1;
                        else if (in_p2(x, y)) p2t = p2t + 1;
                        else if (in_ch(x, y)) ch = ch + 1;
                        else if (x >= 31 && x <= 47 && y >= 43 && y <= 51) row1 = row1 + 1;
                        else if (x >= 31 && x <= 47 && y >= 55 && y <= 63) row2 = row2 + 1;
                        else if (x >= 26 && x <= 28 && y >= 46 && y <= 48) l1 = l1 + lvl;
                        else if (x >= 26 && x <= 28 && y >= 58 && y <= 60) l2 = l2 + lvl;
                        else if (x >= 204 && x <= 220 && y >= 68 && y <= 80) go = go + lvl;
                        else other = other + 1;
                    end
                end
            h = 0; v = 0;
            check(n_out, 0, "panel outside its box and ring pixels");
            check(go_bad, 0, "GAME OVER box pixels not as the text");
            check(words_bad, 0, "word boxes or tick not as drawn");
            check(tick, 3, "extended-play tick");
            check(other, 0, "lit pixels outside digits, lamps and LEDs");
            check(badlvl, 0, "levels other than black and white");
            check(ring_lit_ok, 1, "ring pixels lit in LED order");
        end
    endtask
    // a lamp's 9 pixels summed: 135 lit, 0 dark
    localparam LIT = 9 * 15, DARK = 0;
    localparam CHAMP_PX = 50, P2_PX = 16, XP_PX = 58;

    integer t, i;
    initial begin
        repeat (4) @(posedge clk);
        check(leds, 0, "ring at power-up");

        // a game without extended play
        show_time(120);
        igntn = 1;
        repeat (4) @(posedge clk);
        check(leds, 1, "LED 1 at the start");
        for (t = 119; t >= 1; t = t - 1) begin
            show_time(t);
            check(leds, want1(120 - t), "first run");
        end
        show_time(0);
        gmckld = 1;
        repeat (6) @(posedge clk);
        check(leds, 12, "first GMCKLD");
        show_time(120);
        gmckld = 0;
        igntn = 0;                      // no extended play: the game ends
        repeat (4) @(posedge clk);
        show_time(110);
        check(leds, 12, "ring held after the game");

        // a game with extended play
        show_time(120);
        igntn = 1;
        repeat (4) @(posedge clk);
        check(leds, 1, "LED 1 at the next start");
        for (t = 119; t >= 1; t = t - 1) show_time(t);
        check(leds, 11, "end of the first run");
        xply = 1;                       // sheet 9: extended play earned
        repeat (4) @(posedge clk);
        scan;
        check(xp, XP_PX, "EXT PLAY written once earned");
        run_end;
        check(leds, 12, "second run starts");
        for (t = 119; t >= 1; t = t - 1) begin
            show_time(t);
            check(leds, want2(120 - t), "second run");
        end
        show_time(0);
        gmckld = 1;
        repeat (6) @(posedge clk);
        check(leds, 16, "second GMCKLD");
        gmckld = 0;
        igntn = 0;
        show_time(120);
        check(leds, 16, "ring held at 16");
        scan;
        check(xp, 0, "no EXT PLAY between games");
        check(go, 84 * 15, "GAME OVER written between games, X PLY still high");
        xply = 0;

        // a coin game (the 1st player's) scoring 888
        show_time(120);
        igntn = 1;
        repeat (4) @(posedge clk);
        sh = 8; st = 8; su = 8;
        repeat (4) @(posedge clk);
        scan;
        check(row1, 3 * 27, "1st player 888");
        check(row2, 0, "row 2 blank in the 1st player's game");
        check(l1, LIT, "1st PLAYER lamp lit");
        check(l2, DARK, "NEXT PLAY lamp dark");
        check(go, DARK, "GAME OVER dark");
        check(ch, 0, "no CHAMP");
        check(p2t, 0, "no 2P in the 1st player's game");
        check(xp, 0, "no EXT PLAY without X PLY");
        check(ring15, 1, "one LED lit at the start");
        for (t = 119; t >= 76; t = t - 1) show_time(t);
        scan;
        check(ring15, want1(44), "lit LEDs drawn after 44 counts");
        // the game ends with a credit left
        igntn = 0; active = 1;
        repeat (4) @(posedge clk);
        scan;
        check(l1, DARK, "1st PLAYER lamp dark after the game");
        check(l2, LIT, "NEXT PLAY lamp lit with a credit waiting");
        check(go, 84 * 15, "GAME OVER written (84 pixels)");
        check(row1, 3 * 27, "1st player's score kept");
        // NEXT PLAY: the start button clears the score and starts the game
        np = 1; sh = 0; st = 0; su = 0;
        repeat (4) @(posedge clk);
        show_time(120);
        igntn = 1; p2_exp = 1;
        repeat (4) @(posedge clk);
        np = 0; active = 0;
        sh = 1; st = 0; su = 5;
        repeat (4) @(posedge clk);
        scan;
        check(row1, 3 * 27, "1st player's 888 kept in the 2nd's game");
        check(row2, 9 + 24 + 21, "2nd player 105");
        check(l1, DARK, "1st PLAYER lamp dark in the 2nd's game");
        check(l2, LIT, "NEXT PLAY lamp lit in the 2nd's game");
        check(go, DARK, "GAME OVER dark in a game");
        check(p2t, P2_PX, "2P written in the 2nd player's game");
        sh = 0; st = 0; su = 5;
        repeat (4) @(posedge clk);
        scan;
        check(row2, 21, "005: the units 5 only");
        sh = 0; st = 0; su = 0;
        repeat (4) @(posedge clk);
        scan;
        check(row2, 24, "000: one 0");
        // the next coin game: row 2 blank, row 1 follows the new score
        igntn = 0; p2_exp = 0;
        repeat (4) @(posedge clk);
        igntn = 1;
        repeat (4) @(posedge clk);
        scan;
        check(p2t, 0, "no 2P in the next 1st player's game");
        check(row2, 0, "row 2 blank in the next 1st player's game");
        check(row1, 24, "row 1 follows the new game");
        check(l1, LIT, "1st PLAYER lamp lit again");
        champ = 1;
        repeat (4) @(posedge clk);
        scan;
        check(ch, CHAMP_PX, "CHAMP written");

        if (errors == 0) $display("PASS srpanel: ring over two games, two players, lamps, words, tick, digits, blanking, LEDs");
        else $display("FAIL srpanel: %0d errors", errors);
        $finish;
    end
endmodule
