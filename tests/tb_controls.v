// The MiSTer inputs as the cabinet: wheels_controls. NOT ORIGINAL CIRCUITRY under test: the README's
// "Controls" mapping.
// sources: rtl/wheels_controls.v
// top: tb_controls
//
// Checks: coin and start from buttons 6 and 7; gas floored by the Gas
// button or the mouse's left button, else the higher of the trigger and the
// right stick pushed up; the wheel: right (or up) turns the pot down and
// left (or down) turns it up, as a higher pot puts the car further left in
// the upright picture; the d-pad steps 4 a frame
// at Normal sensitivity, 6, 8 and 2 at High, Max and Low, stops at 0 and 206 (the last position that moves the car)
// and turns back from there at once, holds when released or with both
// pressed; mouse X (a quarter step a count at Normal, both signs) and the
// spinner (twice that), each once per packet; paddle and analog stick
// (-127..127 to 206..0, the centre at 103), with the analog gain (200, 50 and 125 %, stopping
// at the ends) and dead zone (the large one gives the centre up to 16, the
// stick's edge still full lock at every size); the wheel
// untouched by both; reversal; the gear toggling on each press of the
// Gear button or the mouse's right button, and the hold mode; the eight
// extended play settings as one-hot switch positions.
`timescale 1ns/1ps

module tb_controls;
    reg clk = 0;
    always #5 clk = ~clk;

    reg        vsync = 0;
    reg  [7:0] joy = 0, ana_x = 0, ana_ry = 0, trig = 0, paddle = 0;
    reg  [8:0] spinner = 0;
    reg [24:0] mouse = 0;
    reg  [1:0] steer_src = 0, sens = 0, ana_dz = 0;
    reg  [2:0] ana_gain = 0;
    reg        steer_rev = 0, gear_hold = 0;
    reg  [2:0] xplay = 0;
    wire       coin, start, gear_high;
    wire [7:0] gas, steer;
    wire [8:1] dip;
    wheels_controls dut(
        .clk(clk),.vsync(vsync),.joy(joy),.ana_x(ana_x),.ana_ry(ana_ry),.trig(trig),.paddle(paddle),
        .spinner(spinner),.mouse(mouse),
        .steer_src(steer_src),.sens(sens),.ana_gain(ana_gain),.ana_dz(ana_dz),.steer_rev(steer_rev),.gear_hold(gear_hold),.xplay(xplay),
        .coin(coin),.start(start),.gas(gas),.steer(steer),.gear_high(gear_high),.dip(dip));

    integer errors = 0, i;
    task check(input ok, input [8*80-1:0] what);
        if (!ok) begin errors = errors + 1; $display("FAIL %0s (steer %0d, gas %0d)", what, steer, gas); end
    endtask
    task settle;  // the steering output is four clocks behind the stick, and a margin
        begin repeat (6) @(posedge clk); #1; end
    endtask
    task frame;   // one V sync
        begin
            // inputs change 1 ns after a clock edge, never on it
            repeat (3) @(posedge clk); #1;
            vsync = 1; repeat (3) @(posedge clk); #1;
            vsync = 0; repeat (3) @(posedge clk); #1;
        end
    endtask
    task press(input integer bit_n);   // a button down and up
        begin
            joy[bit_n] = 1; repeat (3) @(posedge clk);
            joy[bit_n] = 0; repeat (3) @(posedge clk);
        end
    endtask

    task mouse_move(input signed [8:0] dx);   // one packet
        begin
            @(posedge clk); #1;
            mouse[4] = dx[8]; mouse[15:8] = dx[7:0]; mouse[24] = ~mouse[24];
            repeat (3) @(posedge clk); #1;
        end
    endtask
    task spin(input signed [7:0] dx);
        begin
            @(posedge clk); #1;
            spinner = {~spinner[8], dx[7:0]};
            repeat (3) @(posedge clk); #1;
        end
    endtask

    reg [7:0] want_dip [0:7];
    initial begin
        want_dip[0] = 8'b0000_1000; want_dip[1] = 8'b0000_0010; want_dip[2] = 8'b0000_0100;
        want_dip[3] = 8'b0001_0000; want_dip[4] = 8'b0010_0000; want_dip[5] = 8'b0100_0000;
        want_dip[6] = 8'b1000_0000; want_dip[7] = 8'b0000_0000;

        // coin, start, gas
        #1;
        check(!coin && !start && gas == 0 && steer == 103 && !gear_high, "idle state");
        joy = 8'b0100_0000; #1 check(coin && !start, "coin is button 6");
        joy = 8'b1000_0000; #1 check(start && !coin, "start is button 7");
        joy = 0; trig = 8'd77; #1 check(gas == 77, "gas follows the trigger");
        joy[4] = 1; #1 check(gas == 255, "Gas button floors the pedal");
        joy = 0; trig = 0;
        mouse[0] = 1; #1 check(gas == 255, "mouse left button floors the pedal");
        mouse[0] = 0;
        ana_ry = 8'hC0; #1 check(gas == 128, "right stick half up: 128");
        ana_ry = 8'h81; #1 check(gas == 254, "right stick up: 254");
        ana_ry = 8'h80; #1 check(gas == 255, "right stick fully up: 255");
        ana_ry = 8'h40; #1 check(gas == 0, "right stick down: released");
        ana_ry = 8'hE0; trig = 8'd100; #1 check(gas == 100, "the higher of trigger and stick");
        ana_ry = 0; trig = 0;

        // digital wheel
        joy[0] = 1; frame; check(steer == 99, "right: pot down 4 a frame (car to the right)");
        joy = 0; joy[3] = 1; frame; check(steer == 95, "up: pot down 4 a frame");
        joy = 0; frame; check(steer == 95, "released: holds");
        joy[1] = 1; frame; check(steer == 99, "left: pot up 4 a frame (car to the left)");
        joy = 0; joy[2] = 1; frame; check(steer == 103, "down: pot up 4 a frame");
        joy[0] = 1; frame; check(steer == 103, "both ways: holds");
        joy = 0; joy[2] = 1; for (i = 0; i < 40; i = i + 1) frame;
        check(steer == 206, "full left: stops at 206, the last position that moves the car");
        joy = 0; joy[0] = 1; for (i = 0; i < 70; i = i + 1) frame;
        check(steer == 0, "full right: stops at 0");
        joy = 0;
        joy[1] = 1; frame; joy = 0; check(steer == 4, "turns back at once from the end stop");
        spin(8'sd127); spin(8'sd127); check(steer == 0, "spinner right stops at 0");
        spin(-8'sd2); check(steer == 1, "spinner turns back at once");
        spin(8'sd2); check(steer == 0, "and to the stop again");
        steer_rev = 1; settle; check(steer == 206, "reversed");
        steer_rev = 0;
        // down to 78, then sensitivity, mouse and spinner
        joy[1] = 1; for (i = 0; i < 32; i = i + 1) frame; joy = 0;   // 0 + 128 = 128
        check(steer == 128, "32 frames back from the stop");
        joy[2] = 1; frame; joy = 0;                                  // 132
        sens = 1; joy[0] = 1; frame; joy = 0; check(steer == 126, "High: right 6 a frame");
        sens = 2; joy[0] = 1; frame; joy = 0; check(steer == 118, "Max: right 8 a frame");
        sens = 3; joy[1] = 1; frame; joy = 0; check(steer == 120, "Low: left 2 a frame");
        sens = 0;
        mouse_move(9'sd20);  check(steer == 115, "mouse right 20 counts: 5 at Normal");
        mouse_move(-9'sd40); check(steer == 125, "mouse left 40 counts: 10");
        repeat (5) @(posedge clk); check(steer == 125, "mouse: once per packet");
        spin(8'sd10);  check(steer == 120, "spinner right 10: 5 at Normal");
        spin(-8'sd10); check(steer == 125, "spinner left 10: 5");
        sens = 2; mouse_move(9'sd8); check(steer == 121, "mouse right 8 at Max: 4");
        sens = 0;

        // paddle and analog stick
        steer_src = 1; paddle = 8'd200; settle; check(steer == 45, "paddle 200");
        steer_src = 2; ana_x = 8'h81; settle; check(steer == 206, "stick full left is 206");
        ana_x = 8'h00; settle; check(steer == 103, "stick 0 is 103, the middle of the road");
        ana_x = 8'h7f; settle; check(steer == 0, "stick full right is 0");
        // analog gain and dead zone: paddle and stick only
        ana_x = 8'd40;  ana_gain = 3; settle; check(steer == 39, "stick +40 at 200%: +80 x 103/128");
        ana_x = 8'hD8;  settle; check(steer == 167,  "stick -40 at 200%: -80 x 103/128");
        ana_x = 8'd100; settle; check(steer == 0, "stick +100 at 200%: stops at full right");
        ana_x = 8'h9C;  settle; check(steer == 206,   "stick -100 at 200%: stops at full left");
        ana_x = 8'd40;  ana_gain = 7; settle; check(steer == 87, "stick +40 at 50%: +20 x 103/128");
        ana_x = 8'h7f;  settle; check(steer == 51, "stick +127 at 50%: +64 x 103/128, short of full lock");
        ana_x = 8'd40;  ana_gain = 1; settle; check(steer == 63, "stick +40 at 125%: +50 x 103/128");
        ana_gain = 0; ana_dz = 3;
        ana_x = 8'd16;  settle; check(steer == 103, "stick +16 in the large dead zone: centre");
        ana_x = 8'hF0;  settle; check(steer == 103, "stick -16 in the large dead zone: centre");
        ana_x = 8'd17;  settle; check(steer == 102, "stick +17: just out of the dead zone");
        ana_x = 8'h7f;  settle; check(steer == 0, "stick +127 with the dead zone: still full lock");
        ana_x = 8'h81;  settle; check(steer == 206,   "stick -127 with the dead zone: still full lock");
        ana_dz = 1; ana_x = 8'h7f; settle; check(steer == 0, "small dead zone: full lock");
        ana_dz = 2; ana_x = 8'h7f; settle; check(steer == 0, "medium dead zone: full lock");
        steer_src = 1; paddle = 8'd100; ana_dz = 0; ana_gain = 3; settle; check(steer == 148, "paddle 100 at 200%: -56 x 103/128");
        ana_gain = 0;
        steer_src = 0; settle; check(steer == 121, "gain and dead zone leave the wheel alone");
        steer_src = 2; ana_x = 8'h7f;
        steer_rev = 1; settle; check(steer == 206, "stick reversed");
        steer_rev = 0; steer_src = 0;

        // gear
        press(5); check(gear_high, "Gear press: high");
        press(5); check(!gear_high, "Gear press again: low");
        mouse[1] = 1; repeat (3) @(posedge clk); mouse[1] = 0; repeat (3) @(posedge clk);
        check(gear_high, "mouse right button: high");
        mouse[1] = 1; repeat (3) @(posedge clk); mouse[1] = 0; repeat (3) @(posedge clk);
        check(!gear_high, "mouse right button again: low");
        gear_hold = 1; #1 check(!gear_high, "hold mode, released: low");
        joy[5] = 1; #1 check(gear_high, "hold mode, held: high");
        joy[5] = 0; gear_hold = 0;

        // extended play
        for (i = 0; i < 8; i = i + 1) begin
            xplay = i; #1 check(dip == want_dip[i], "extended play switch position");
        end

        if (errors == 0) $display("PASS controls: coin, start, gas, wheel, sensitivity, mouse, spinner, paddle, stick, gear, extended play");
        else $display("FAIL controls: %0d errors", errors);
        $finish;
    end
endmodule
