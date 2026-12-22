// SPDX-License-Identifier: GPL-3.0-or-later
// Midway Wheels for MiSTer: the MiSTer inputs as the cabinet (steering, mouse and sensitivity reworked on 22
// November 2026 after the Monaco GP core). NOT ORIGINAL
// CIRCUITRY: this module stands for the controls of sheet 11's edge
// connector (coin and start switches, the accelerator and steering pots,
// the shifter) and for the operator's settings on the board (the extended
// play switch B12, the jumpers of sheet 9). The mapping is in the README,
// "Controls".
//
// Inputs from hps_io (sys/hps_io.sv):
//   joy      joystick_0[7:0]: 0 right, 1 left, 2 down, 3 up, then the
//            buttons of CONF_STR's J1 line: 4 Gas, 5 Gear, 6 Coin, 7 Start
//   ana_x    joystick_l_analog_0[7:0], the left stick X, -127..+127
//   ana_ry   joystick_r_analog_0[15:8], the right stick Y, -127 (up)..+127
//   trig     joystick_rt_analog_0, the right trigger, 0..255
//   paddle   paddle_0, 0..255
//   spinner  spinner_0: [7:0] a signed step, [8] toggles with each update
//   mouse    ps2_mouse: [0] left button, [1] right button, [4] X sign,
//            [15:8] X, [24] toggles with each packet
// and the OSD settings (status bits, see Wheels.sv's CONF_STR).
//
// Steering. The pot is 0-255 across its 25K; higher puts the player's car
// lower on the screen (sheet 8). As in the Monaco GP core, the default
// ("Wheel") turns the wheel by relative inputs, all at once: the d-pad
// (right or up turns it one way, left or down the other, by a number of
// steps a frame), the mouse's X and a spinner. The wheel stays where it is left
// and stops at both ends of the pot. The OSD's Sensitivity scales all
// three: d-pad 4, 6, 8 or 2 steps a frame (Normal, High, Max, Low; 4 is a
// full turn in about a second), mouse 1/4, 3/8, 1/2 or 1/8 of a step per
// count, spinner twice the mouse. "Paddle" and "Analog stick" set the pot
// directly (absolute), through two OSD items of their own: "Analog dead
// zone" (Off, 4, 8 or 16 of 127 round the
// centre give nothing; the rest is stretched so the stick's edge still
// gives the same lock) and "Analog gain" (100 %, 125, 150, 200, 250, 300,
// 75 or 50 %: the distance from the centre multiplied, stopping at the
// pot's ends; above 100 % full lock comes before the stick's edge, below
// it the stick's edge does not reach full lock).
//
// Which way is right. A higher pot
// position puts the car on higher lines V, and in the cabinet's upright
// view x = 261 - V, so higher is further LEFT. The wheel's position in here
// counts to the right, and the pot gets STEER_MAX minus it. How the real
// cabinet's pot was wired is not on the drawings. The d-pad's up and down
// keep the sense they had on a raster that is not turned: up, car up. The
// OSD's "Steering direction" reverses everything.
//
// The live range. Sheet 8
// resets M2 on line 178, so the car stops moving at pot position 206: the
// last 49 of the 256 positions did nothing. The wheel used to wind on into
// them, and had to unwind (12 frames of d-pad, 100 spinner counts at
// Normal) before the car turned back; the stick and the paddle lost the
// last 40 % of one side, and their centre put the car 14 lines off the
// middle of the road. Now every control stops at 206 (STEER_MAX), the wheel
// starts at 103, and the stick's and paddle's full travel is 0-206 with the
// centre at 103: the car turns back at once. The cabinet's own pot has a
// clutch and a stopper (Speed Race manual p. 10).
//
// Accelerator pot: the Gas button or the mouse's left button floors it;
// otherwise the higher of the right trigger and the right stick pushed up
// (Monaco GP's pedal), which pass every position on the way.
// Shifter: the Gear button or the mouse's right button.
module wheels_controls (
    input            clk,
    input            vsync,          // one d-pad step per frame
    input      [7:0] joy,
    input      [7:0] ana_x,
    input      [7:0] ana_ry,
    input      [7:0] trig,
    input      [7:0] paddle,
    input      [8:0] spinner,
    /* verilator lint_off UNUSEDSIGNAL */
    input     [24:0] mouse,          // only X, its sign, the two buttons and the toggle are used
    /* verilator lint_on UNUSEDSIGNAL */
    input      [1:0] steer_src,      // 0 wheel (d-pad, mouse, spinner), 1 paddle, 2 analog stick
    input      [1:0] sens,           // 0 normal, 1 high, 2 max, 3 low
    input      [2:0] ana_gain,       // paddle and stick: 100, 125, 150, 200, 250, 300, 75, 50 %
    input      [1:0] ana_dz,         // paddle and stick dead zone: 0, 4, 8, 16 of 127
    input            steer_rev,      // 1: reversed
    input            gear_hold,      // 0: Gear toggles, 1: high while held
    input      [2:0] xplay,          // 400, 200, 300, 500, 600, 700, 800, off
    output           coin,
    output           start,
    output     [7:0] gas,
    output     [7:0] steer,
    output           gear_high,
    output reg [8:1] dip
);
    assign coin  = joy[6];
    assign start = joy[7];

    // ---- accelerator pot --------------------------------------------------------
    // right stick up: Y from -1 to -127 gives 2 to 254, -128 gives 255
    wire [7:0] stick_up = ana_ry[7] ? ((ana_ry == 8'h80) ? 8'd255 : {~ana_ry[6:0] + 7'd1, 1'b0}) : 8'd0;
    wire [7:0] analog_gas = (trig > stick_up) ? trig : stick_up;
    assign gas = (joy[4] | mouse[0]) ? 8'd255 : analog_gas;

    // ---- steering ------------------------------------------------------------------
    // The wheel's position in 1/256 of a pot step, 0 (full left) to
    // STEER_MAX (full right); the pot runs the other way.
    localparam [7:0] STEER_MAX = 8'd206, STEER_MID = 8'd103;
    reg  [15:0] pos = {STEER_MID, 8'd0};
    reg         vs_d = 1'b0, mouse_t = 1'b0, spin_t = 1'b0;
    wire        turn_dn = joy[1] | joy[2];     // left, or down
    wire        turn_up = joy[0] | joy[3];     // right, or up
    // d-pad step a frame, in 1/256 steps
    wire [11:0] dstep = (sens == 2'd1) ? 12'd6 : (sens == 2'd2) ? 12'd8 : (sens == 2'd3) ? 12'd2 : 12'd4;
    // mouse and spinner: 1/256 steps per count
    wire  [7:0] mk = (sens == 2'd1) ? 8'd96 : (sens == 2'd2) ? 8'd128 : (sens == 2'd3) ? 8'd32 : 8'd64;
    wire signed [8:0]  mdx = {mouse[4], mouse[15:8]};
    wire signed [8:0]  sdx = {spinner[7], spinner[7:0]};
    wire signed [20:0] mdelta = $signed({{12{mdx[8]}}, mdx}) * $signed({13'd0, mk});      // -256 x 128 .. 255 x 128
    wire signed [20:0] sdelta = ($signed({{12{sdx[8]}}, sdx}) * $signed({13'd0, mk})) <<< 1;
    wire signed [20:0] dstep_q = $signed({1'b0, dstep, 8'd0});
    wire signed [20:0] ddelta = (turn_up && !turn_dn) ? dstep_q
                              : (turn_dn && !turn_up) ? -dstep_q : 21'sd0;
    wire        frame_edge = vsync && !vs_d;
    wire        mouse_new = mouse[24] != mouse_t;
    wire        spin_new = spinner[8] != spin_t;
    wire signed [20:0] sum = $signed({5'd0, pos})
                           + (frame_edge ? ddelta : 21'sd0)
                           + (mouse_new ? mdelta : 21'sd0)
                           + (spin_new ? sdelta : 21'sd0);
    always @(posedge clk) begin
        vs_d    <= vsync;
        mouse_t <= mouse[24];
        spin_t  <= spinner[8];
        pos <= sum[20] ? 16'd0 : (sum > $signed({5'd0, STEER_MAX, 8'd0})) ? {STEER_MAX, 8'd0} : sum[15:0];
    end
    // paddle and stick as they come, 0..255 with 128 the centre
    wire [7:0] abs_raw = (steer_src == 2'd1) ? paddle : {~ana_x[7], ana_x[6:0]};   // stick -128..127 to 0..255
    wire       a_neg   = !abs_raw[7];                                             // left of the centre
    wire [7:0] a_mag   = a_neg ? 8'd128 - abs_raw : {1'b0, abs_raw[6:0]};          // 0..128 from the centre
    wire [7:0] dz      = (ana_dz == 2'd1) ? 8'd4 : (ana_dz == 2'd2) ? 8'd8 : (ana_dz == 2'd3) ? 8'd16 : 8'd0;
    // the stretch after the dead zone, 127 / (127 - dz) in 1/256
    wire [8:0] dzk     = (ana_dz == 2'd1) ? 9'd264 : (ana_dz == 2'd2) ? 9'd273 : (ana_dz == 2'd3) ? 9'd293 : 9'd256;
    // the gain in eighths
    wire [4:0] gk      = (ana_gain == 3'd1) ? 5'd10 : (ana_gain == 3'd2) ? 5'd12 : (ana_gain == 3'd3) ? 5'd16
                       : (ana_gain == 3'd4) ? 5'd20 : (ana_gain == 3'd5) ? 5'd24 : (ana_gain == 3'd6) ? 5'd6
                       : (ana_gain == 3'd7) ? 5'd4 : 5'd8;
    wire [7:0] a_live  = (a_mag > dz) ? a_mag - dz : 8'd0;
    // Four clocks from the stick to the steering value (17 ns each, far
    // below a frame): the dead zone, the multiply, the clamp and the scale
    // to the live range, then the sum with the centre.
    // In one clock the analog gain's path missed clk_sys by 4 ns (build of
    // c20e1a0), with only the output registered by 0.9 ns (build of
    // 076b736), 17 December 2026.
    reg  [7:0] p1_live = 8'd0;
    reg  [8:0] p1_dzk  = 9'd256;
    reg  [4:0] p1_gk   = 5'd8;
    reg        p1_neg  = 1'b0, p2_neg = 1'b0;
    reg [10:0] a_q     = 11'd0;                                                   // 0..
    /* verilator lint_off UNUSEDSIGNAL */
    wire [21:0] p1_out = {14'd0, p1_live} * {13'd0, p1_dzk} * {17'd0, p1_gk} + 22'd1024;   // x 2^11, rounded
    /* verilator lint_on UNUSEDSIGNAL */
    always @(posedge clk) begin
        p1_live <= a_live; p1_dzk <= dzk; p1_gk <= gk; p1_neg <= a_neg;
        a_q     <= p1_out[21:11];
        p2_neg  <= p1_neg;
    end
    // the distance from the centre, 0-128 (127 counts as full lock both
    // ways), x 103/128: 0-103
    wire [7:0]  a_lim = (a_q >= 11'd127) ? 8'd128 : a_q[7:0];
    /* verilator lint_off UNUSEDSIGNAL */
    wire [14:0] a_scl = {7'd0, a_lim} * {7'd0, STEER_MID} + 15'd64;
    /* verilator lint_on UNUSEDSIGNAL */
    reg  [7:0]  a_off = 8'd0;
    reg         p3_neg = 1'b0;
    always @(posedge clk) begin
        a_off  <= a_scl[14:7];
        p3_neg <= p2_neg;
    end
    wire [7:0] abs_steer = p3_neg ? STEER_MID - a_off : STEER_MID + a_off;
    wire [7:0] steer_any = (steer_src == 2'd1 || steer_src == 2'd2) ? abs_steer : pos[15:8];
    reg  [7:0] steer_q = STEER_MID;
    always @(posedge clk) steer_q <= steer_rev ? steer_any : STEER_MAX - steer_any;
    assign steer = steer_q;

    // ---- shifter -----------------------------------------------------------------------
    wire gear_btn = joy[5] | mouse[1];
    reg  gear_tog = 1'b0, gear_d = 1'b0;
    always @(posedge clk) begin
        gear_d <= gear_btn;
        if (gear_btn && !gear_d) gear_tog <= ~gear_tog;
    end
    assign gear_high = gear_hold ? gear_btn : gear_tog;

    // ---- extended play switch B12 ------------------------------------------------------
    // One position ON, or none. Position 8 is the operations manual's 800,
    // not wired on the drawing (sheet 11 U5, wheels_extplay MANUAL_SW8).
    always @* case (xplay)
        3'd0: dip = 8'b0000_1000;   // 400, the ops manual's recommendation
        3'd1: dip = 8'b0000_0010;   // 200
        3'd2: dip = 8'b0000_0100;   // 300
        3'd3: dip = 8'b0001_0000;   // 500
        3'd4: dip = 8'b0010_0000;   // 600
        3'd5: dip = 8'b0100_0000;   // 700
        3'd6: dip = 8'b1000_0000;   // 800
        default: dip = 8'b0000_0000;   // off
    endcase
endmodule
