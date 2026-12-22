//============================================================================
//  Speed Race for MiSTer (the RBF is SpeedRace since 23 November 2026):
//  Midway Wheels (1975) and Taito Speed Race (1974) on one RBF, chosen by
//  the MRA (releases/Wheels.mra, releases/Speed Race.mra).
//  Midway Wheels (1975) for MiSTer: the glue between the MiSTer framework
//  (sys/, MiSTer-devel/Template_MiSTer, vendored unchanged) and the board
//  (rtl/wheels_game.v).
//
//  The structure follows the template's Template.sv and the MiSTer-devel
//  arcade cores (Arcade-Pong, Arcade-Breakout): CONF_STR, hps_io, a PLL,
//  arcade_video. Only structure was taken from them, no game circuitry.
//
//  This program is free software; you can redistribute it and/or modify it
//  under the terms of the GNU General Public License as published by the Free
//  Software Foundation; either version 3 of the License, or (at your option)
//  any later version.
//============================================================================

module emu
(
	`include "sys/emu_ports.vh"
);

///////// Default values for ports not used in this core /////////

assign ADC_BUS  = 'Z;
assign USER_OUT = '1;
assign {UART_RTS, UART_TXD, UART_DTR} = 0;
assign {SD_SCK, SD_MOSI, SD_CS} = 'Z;
assign {SDRAM_DQ, SDRAM_A, SDRAM_BA, SDRAM_CLK, SDRAM_CKE, SDRAM_DQML, SDRAM_DQMH, SDRAM_nWE, SDRAM_nCAS, SDRAM_nRAS, SDRAM_nCS} = 'Z;

assign VGA_F1 = 0;
assign VGA_SCALER  = 0;
assign VGA_DISABLE = 0;
assign HDMI_FREEZE = 0;
assign HDMI_BLACKOUT = 0;
assign HDMI_BOB_DEINT = 0;

// Sheet 6's sound (rtl/wheels_motor.v, wheels_crash.v, wheels_sndmix.v):
// the speaker's signal, signed, the same on both channels.
wire signed [15:0] audio;
assign AUDIO_S = 1;
assign AUDIO_L = audio;
assign AUDIO_R = audio;
assign AUDIO_MIX = 0;

assign LED_DISK = 0;
assign LED_POWER = 0;
assign LED_USER = 0;
assign BUTTONS = 0;

//////////////////////////////////////////////////////////////////

`include "build_id.v"
localparam CONF_STR = {
	"A.SPEEDRACE;;",
	"-;",
	"H0O[2:1],Aspect ratio,Original,Full Screen,[ARC1],[ARC2];",
	"H0O[35],HDMI rotation,On (upright),Off;",
	"H0O[36],HDMI scaling,Fill,Integer;",
	"O[5:3],Scandoubler Fx,None,HQ2x,CRT 25%,CRT 50%,CRT 75%;",
	// The cabinet's monitor is turned clockwise; CCW turns the picture 180
	// degrees for a CRT turned the other way, one frame late (rtl/wheels_flip.v)
	"O[29],Orientation,CW (cabinet),CCW;",
	"-;",
	"O[18],Picture,Green,Grey;",
	"O[26],Levels,Lifted,Linear;",
	"O[28:27],Brightness,75%,60%,90%,100%;",
	// H1: hidden in Speed Race (status_menumask bit 1 = speedrace), which has
	// no shifter: the Gear button is its CHAMPION button
	"H1O[25],Gear display,On,Off;",
	"O[6],Test pattern,Off,On;",
	"-;",
	"O[14:13],Steering,Wheel,Paddle,Analog stick;",
	"O[17:16],Sensitivity,Normal,High,Max,Low;",
	"O[32:30],Analog gain,100%,125%,150%,200%,250%,300%,75%,50%;",
	"O[34:33],Analog dead zone,Off,Small,Medium,Large;",
	"O[12],Steering direction,Normal,Reversed;",
	"H1O[15],Gear button,Toggle,Hold for high;",
	"-;",
	"O[21:19],Speed adjust,Default,10K,15K,20K,25K,30K,40K,50K;",
	// Game time in seconds for the first 120 counts (extended play adds a
	// second run): the GAME TIME pot at 140K (default), 50K, 100K, 150K,
	// 200K, 300K, 400K, 500K (rtl/wheels_credit.v, 23 November 2026)
	"O[24:22],Game time,70s,31s,53s,74s,96s,140s,183s,227s;",
	"O[9:7],Extended play,400,200,300,500,600,700,800,Off;",
	"O[10],Coins per play,1,2;",
	"O[11],Plays per coin,1,2;",
	"-;",
	"J1,Gas,Gear/Champion,Coin,Start;",
	"jn,A,B,Select,Start;",
	"-;",
	"-,Development core;",
	"-;",
	"V,v",`BUILD_DATE
};

wire        forced_scandoubler;
wire        direct_video;
wire        video_rotated;
wire  [1:0] buttons;
wire [31:0] joystick_0;
wire [15:0] joystick_l_analog_0;
wire  [7:0] joystick_rt_analog_0;
wire  [7:0] paddle_0;
wire [15:0] joystick_r_analog_0;
wire  [8:0] spinner_0;
wire [24:0] ps2_mouse;
wire [127:0] status;
wire [21:0] gamma_bus;
wire        ioctl_download, ioctl_wr;
wire [15:0] ioctl_index;
wire [26:0] ioctl_addr;
wire  [7:0] ioctl_dout;

// The game, from the MRA: the board has no ROM, so each MRA sends one byte
// as <rom index="1">: 0 Wheels, 1 Speed Race. Without an MRA the core
// starts as Speed Race, the RBF's name.
reg speedrace = 1'b1;
always @(posedge clk_sys)
	if (ioctl_download && ioctl_wr && ioctl_index == 16'd1 && ioctl_addr == 27'd0)
		speedrace <= ioctl_dout[0];

hps_io #(.CONF_STR(CONF_STR)) hps_io
(
	.clk_sys(clk_sys),
	.HPS_BUS(HPS_BUS),
	.EXT_BUS(),
	.gamma_bus(gamma_bus),

	.forced_scandoubler(forced_scandoubler),
	.direct_video(direct_video),
	.video_rotated(video_rotated),

	.buttons(buttons),
	.status(status),
	.joystick_0(joystick_0),
	.joystick_l_analog_0(joystick_l_analog_0),
	.joystick_rt_analog_0(joystick_rt_analog_0),
	.paddle_0(paddle_0),
	.joystick_r_analog_0(joystick_r_analog_0),
	.spinner_0(spinner_0),
	.ps2_mouse(ps2_mouse),
	.ioctl_download(ioctl_download),
	.ioctl_index(ioctl_index),
	.ioctl_wr(ioctl_wr),
	.ioctl_addr(ioctl_addr),
	.ioctl_dout(ioctl_dout),
	.status_menumask({14'd0, speedrace, direct_video})
);

///////////////////////   CLOCKS   ///////////////////////////////

// 50 MHz x 63 / 5 / 11 = 630/11 MHz = 57.272727 MHz, four times the
// board's 14.318 MHz crystal (docs/TIMING.md)
wire clk_sys;
pll pll
(
	.refclk(CLK_50M),
	.rst(0),
	.outclk_0(clk_sys),
	.locked()
);

///////////////////////   THE BOARD   ////////////////////////////

// The board has no reset: like the real oscillator and counters, the game
// runs from power-up (rtl/wheels_timing.v), so RESET and the OSD buttons
// are not used.
wire       pxl2_cen, pxl_cen;
wire       hsync, vsync, hblank, vblank;

///////////////////////   CONTROLS   /////////////////////////////
// The cabinet and the operator's settings from the MiSTer inputs
// (rtl/wheels_controls.v, README "Controls").
wire       coin, start, gear_high;
wire [7:0] gas, steer;
wire [8:1] dip;
wheels_controls wheels_controls
(
	.clk(clk_sys),
	.vsync(vsync),
	.joy(joystick_0[7:0]),
	.ana_x(joystick_l_analog_0[7:0]),
	.trig(joystick_rt_analog_0),
	.ana_ry(joystick_r_analog_0[15:8]),
	.paddle(paddle_0),
	.spinner(spinner_0),
	.mouse(ps2_mouse),
	.sens(status[17:16]),
	.ana_gain(status[32:30]),
	.ana_dz(status[34:33]),
	.steer_src(status[14:13]),
	.steer_rev(status[12]),
	.gear_hold(status[15]),
	.xplay(status[9:7]),
	.coin(coin),
	.start(start),
	.gas(gas),
	.steer(steer),
	.gear_high(gear_high),
	.dip(dip)
);

wire [3:0] r, g, b;

wheels_game wheels_game
(
	.clk(clk_sys),
	.coin(coin),
	.start(start),
	.tilt(1'b0),
	.gas(gas),
	.steer(steer),
	.gear_high(gear_high),
	.dip(dip),
	.jp7_to_8(status[10]),
	.jp1_to_2(1'b0),
	.jp4_to_5(status[11]),
	.test_pattern(status[6]),
	.grey_picture(status[18]),
	.linear_levels(status[26]),   // lifted by default
	.brightness(status[28:27]),   // 25 November 2026: 75 % by default
	.speedrace(speedrace),
	.speed_pot(status[21:19]),
	.time_pot(status[24:22]),
	.champion(joystick_0[5] | ps2_mouse[1]),   // Speed Race: the Gear button is CHAMPION
	.gear_osd(~status[25]),
	.flip(status[29]),
	.pxl2_cen(pxl2_cen),
	.pxl_cen(pxl_cen),
	.HSync(hsync),
	.VSync(vsync),
	.HBlank(hblank),
	.VBlank(vblank),
	.red(r),
	.green(g),
	.blue(b),
	.audio(audio)
);

///////////////////////   VIDEO   ////////////////////////////////

// The raster is a 4:3 one, and the cabinet's monitor lies on its side,
// turned clockwise (docs/SHEET_07_LOGIC.md). HDMI shows the picture as the
// player sees it: turned upright, 3:4, with black at the sides of a 16:9
// screen. sys/arcade_video.v's screen_rotate does it through
// the DDR3 framebuffer; the analog output keeps the raster as it is. Off,
// or with direct video, HDMI shows the raster too.
wire [1:0] ar = status[2:1];
wire       no_rotate = status[35] | direct_video;

// "Integer": every core pixel is the same n x n square on the screen, so
// the one-pixel dots and strokes all come out alike (374 x 246 does not
// divide into 1080 or 720 lines, and scaled to fill some pixels are one
// screen pixel wider than others). n is the largest that fits; on a screen
// too small for any the picture fills as usual.
reg  [2:0]  scale_n = 3'd0;
reg [12:0]  int_x = 13'd0, int_y = 13'd0;
wire [11:0] long_side  = no_rotate ? HDMI_WIDTH  : HDMI_HEIGHT;   // 374 pixels
wire [11:0] short_side = no_rotate ? HDMI_HEIGHT : HDMI_WIDTH;    // 246 pixels
function [2:0] fits(input [11:0] size, input [11:0] px);
	fits = ({3'd0, size} >= {3'd0, px} * 15'd5) ? 3'd5
	     : ({3'd0, size} >= {3'd0, px} * 15'd4) ? 3'd4
	     : ({3'd0, size} >= {3'd0, px} * 15'd3) ? 3'd3
	     : ({3'd0, size} >= {3'd0, px} * 15'd2) ? 3'd2
	     : (size >= px) ? 3'd1 : 3'd0;
endfunction
reg [2:0] n_long = 3'd0, n_short = 3'd0;
wire [11:0] size_long  = 12'd374 * {9'd0, scale_n};
wire [11:0] size_short = 12'd246 * {9'd0, scale_n};
always @(posedge clk_sys) begin
	n_long  <= fits(long_side, 12'd374);
	n_short <= fits(short_side, 12'd246);
	scale_n <= (n_long < n_short) ? n_long : n_short;
	// bit 12: a size in pixels, not a ratio (sys/emu_ports.vh)
	int_x   <= {1'b1, no_rotate ? size_long  : size_short};
	int_y   <= {1'b1, no_rotate ? size_short : size_long};
end
wire integer_scale = status[36] && (scale_n != 3'd0);

assign VIDEO_ARX = (ar != 2'd0) ? {11'd0, ar - 2'd1} : integer_scale ? int_x : no_rotate ? 13'd4 : 13'd3;
assign VIDEO_ARY = (ar != 2'd0) ? 13'd0              : integer_scale ? int_y : no_rotate ? 13'd3 : 13'd4;

// 374 unblanked pixels per line (docs/SHEET_01_LOGIC.md), 4 bits per colour
arcade_video #(.WIDTH(374), .DW(12)) arcade_video
(
	.clk_video(clk_sys),
	.ce_pix(pxl_cen),

	.RGB_in({r, g, b}),
	.HBlank(hblank),
	.VBlank(vblank),
	.HSync(hsync),
	.VSync(vsync),

	.CLK_VIDEO(CLK_VIDEO),
	.CE_PIXEL(CE_PIXEL),
	.VGA_R(VGA_R),
	.VGA_G(VGA_G),
	.VGA_B(VGA_B),
	.VGA_HS(VGA_HS),
	.VGA_VS(VGA_VS),
	.VGA_DE(VGA_DE),
	.VGA_SL(VGA_SL),

	.fx(status[5:3]),
	.forced_scandoubler(forced_scandoubler),
	.gamma_bus(gamma_bus)
);

// HDMI upright: a clockwise quarter turn (raster right becomes down, raster
// down becomes left), as the cabinet's monitor stands. With Orientation at
// CCW the raster itself is already turned by 180 degrees (wheels_flip), so
// the quarter turn goes the other way and HDMI stays upright.
assign FB_FORCE_BLANK = 1'b0;
screen_rotate screen_rotate
(
	.CLK_VIDEO(CLK_VIDEO),
	.CE_PIXEL(CE_PIXEL),
	.VGA_R(VGA_R),
	.VGA_G(VGA_G),
	.VGA_B(VGA_B),
	.VGA_HS(VGA_HS),
	.VGA_VS(VGA_VS),
	.VGA_DE(VGA_DE),

	.rotate_ccw(status[29]),
	.no_rotate(no_rotate),
	.flip(1'b0),
	.video_rotated(video_rotated),

	.FB_EN(FB_EN),
	.FB_FORMAT(FB_FORMAT),
	.FB_WIDTH(FB_WIDTH),
	.FB_HEIGHT(FB_HEIGHT),
	.FB_BASE(FB_BASE),
	.FB_STRIDE(FB_STRIDE),
	.FB_VBL(FB_VBL),
	.FB_LL(FB_LL),

	.DDRAM_CLK(DDRAM_CLK),
	.DDRAM_BUSY(DDRAM_BUSY),
	.DDRAM_BURSTCNT(DDRAM_BURSTCNT),
	.DDRAM_ADDR(DDRAM_ADDR),
	.DDRAM_DIN(DDRAM_DIN),
	.DDRAM_BE(DDRAM_BE),
	.DDRAM_WE(DDRAM_WE),
	.DDRAM_RD(DDRAM_RD)
);

// Not used yet: the other OSD options, the OSD buttons (no reset, see
// above) and the twice-pixel enable
/* verilator lint_off UNUSEDSIGNAL */
wire unused = &{1'b0, status[127:30], status[0], buttons, pxl2_cen,
                ioctl_dout[7:1],
                joystick_0[31:8], joystick_l_analog_0[15:8], joystick_r_analog_0[7:0],
                ps2_mouse[23:16], ps2_mouse[7:5], ps2_mouse[3:2]};
/* verilator lint_on UNUSEDSIGNAL */

endmodule
