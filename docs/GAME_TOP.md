# The game top: the eleven sheets joined

`rtl/wheels_game.v` joins the sheet modules. This note lists every wire that crosses from one sheet
to another, the joins the drawing does not settle (each one a parameter of
`wheels_game`), the cabinet, and what the joined board draws. The test is
`tests/tb_game.v`.

A wire keeps the name of its driving sheet (`docs/NET_NAMES.md`). Each
join below was checked at both ends: the driver's port in its module, the
load's port in its module, and the label on both traces
(`docs/trace/SHEET_NN_TRACE.md`). `docs/NETS.md`, generated from the
first index of November 2026, is older than the traces: many of its "no
driver found" rows are now settled by the traces and are listed here.

## Drawn joins

| Wire (drawn label) | Driver | Loads |
|---|---|---|
| CLK, the H and V counts, H RST, /V RST, V RST, /H SYNC, /V BLNK, V BLNK, H BLNK, /COMP SYNC | sheet 1 | sheets 2-8 as each module lists them |
| CASTOP `C3_pin2_CASTOP` | sheet 2 | 6, 9, 10 |
| CAMTN `B4_pin3_CAMTN` | sheet 2 | 8, 9 |
| CRSBR `J4_pin6_CRSBR`, CRSBL `J4_pin8_CRSBL` | sheet 2 | 3 |
| ?DG-STY `H2_pin8_DGSTY` | sheet 2 | 7 |
| TH `E4_pin4_TH` | sheet 2 | 4 (as TR, see below) |
| CRY 1-3 `A5/A6/A7_pin15` | sheet 3 | 4 by the drawn text; not joined by default (below) |
| D2 `C4_pin12` (C4 QA), D3 `B4_pin8_D3` | sheet 4 | 3 |
| D4 `C4_pin8` (C4 QC) | sheet 4 | 6 |
| C, WHEEL MODULATION `D4_pin8_C` | sheet 4 | 8 |
| R CAR `F6_pin10_RCAR` | sheet 4 | 2, 6 |
| CRY 4, CRY 5, CRY 6, R3, R5, R8, R9, R12 | sheet 4 | 5 |
| RCR 3, RCR 812, RCR 59 | sheet 5 | 3 |
| ODD `M12_pin12` (M12 QA) | sheet 5 | 11 |
| GTSCR `F3_pin10_GTSCR` | sheet 6 | 7 |
| CRASH `D1_pin3_CRASH` | sheet 6 | 2 |
| /SCRVID `J10_pin11_SCRVID_n` | sheet 7 | 2 |
| OT `E10_pin3_OT`, GMCKLD `F11_pin6_GMCKLD` | sheet 7 | 9 |
| V, W (D11 QA, QB) | sheet 7 | 3 |
| Z (C11 QD) | sheet 7 | 3 |
| SA-SD (A11 QA-QD) | sheet 7 | 11 |
| C CAR `H2_pin6_CCAR` | sheet 8 | 2, 6 |
| COIN `A3_pin3_COIN` | sheet 9 | 2 |
| /IGNTN `E10_pin6_IGNTN_n` | sheet 9 | 2 |
| IGNTN, GTCNT, TILT, TLT STR | sheet 9 | 7 |
| ACTIVE `JP7_ACTIVE` | sheet 9 | 8 |
| DSPED1, DSPED2 | sheet 10 | 2 |
| RPM, BD SHFT, CRSH EN | sheet 10 | 6 |
| /ADCAR1 `C12_pin2_ADCR1`, /ADCAR2 `E12_pin4_ADCR2` | sheet 11 | 5 |
| /START (edge pin 4) | cabinet | 7, 9, 11 |
| HI SHFT (15), LO SHFT (16) | cabinet | 2 (LO), 6 (HI), 10 |

## Joins the drawing does not settle

Decided on 19 November 2026. The netlists stay as
drawn; each choice is a parameter of `wheels_game`, and the other value
keeps the alternative.

| Input | Default | Parameter, alternative | Why |
|---|---|---|---|
| Sheet 4 CRY 1, CRY 2, CRY 3, input printed CRY 4 | sheet 3's cut-off outputs D3.8, D5.12, D5.6, D5.8 | `CRY_FROM_BANDS` = 1: sheet 3's bands CRY 1-3, CRY 4 in low | Settled by function. Checked here: QB, QC, QD give rows 1 1 2 2 3 3 4 4 4 4 3 3 2 2 1 1 down each car, and no row outside a window. |
| Sheet 4 TR (U4) | sheet 2's TH | `TR_IS_TH` = 0: TR high, NOT ORIGINAL CIRCUITRY | The review's reading; no sheet drives a TR. |
| Sheet 9 F12 pin 9 (U1) | sheet 11's /ST XPLY | `START_IS_STXPLY` = 0: /START as printed | /ST XPLY has no other reader, and only it fits TP140. |
| Sheet 3 D (U4, U8) | settled 24 November 2026: sheet 4's D1, E4.6 | none (`RCARV_D` removed; D4 was the join until then) | The label is one glyph with no digit to read (crop (960,820,1160,920) of `wheels-sch-p03.png`). Settled on the wiring: sheet 4 draws four frame lines; D2 and D3 are read on sheet 3 and D4 on sheet 6, but D1 is drawn going out with no reader on any sheet, and sheet 3's D comes in with no driver (`docs/NETS.md`). Behaviour agrees: D is C8's 2C1, car 2's sideways step while W V are 0 1; the Speed Race DVD's R cars step 1 frame in 4, which only D1 gives, and never 4 on and 4 off, which D4 gave (a visible jerk; `docs/SPEED_RACE.md`, "The R cars' sideways steps"). |
| Sheet 8 D (U7) | high, NOT ORIGINAL CIRCUITRY | `CCAR_D` = 1: the same wire as sheet 3's D | As a frame-counter line it would blank the player's car on half (D4) or three quarters (D1) of the frames. |
| Sheet 8 K6 pins 9, 13, 10, 12 (U4, cut off) | 32(H), /64(H), 128(H), /256(H): H counts 320-351, NOT ORIGINAL CIRCUITRY (`CCAR_H_STANDIN` = 2, since 23 November 2026) | `CCAR_H_STANDIN` = 1: 32(H), 64(H), 128(H), /256(H), H counts 256-287, the earlier stand-in | No reading exists. Two photos of a real Wheels screen put the car's front at H 317-321, and the Speed Race DVD capture at about H 314 (`docs/SPEED_RACE.md`); this window puts it at H 322. /64(H) is sheet 1's K4.4. |
| Sheet 2 K7 output into the hay-bale gate (U14) | K7.8 (/Q): marks on lines 8-9 of every 16 (`HAYBALE_K7_QN` = 1, since 23 November 2026) | `HAYBALE_K7_QN` = 0: K7.9 (Q) as the netlist draws it, lines 10-15 | The trace draws the wire to K7.9; the pin is uncertain. The photos show 2-line marks, as thin as the road-edge dashes. Evidence of behaviour, not a reading. |
| Sheet 3 `10` (U8) | low, NOT ORIGINAL CIRCUITRY | `NET10_SRC` = 1: sheet 5's "20" (J9.6) | Low leaves car 1 bouncing like the others. "20" is group 5's output (car 1's program) with no reader, but in a different hand. |
| Sheet 6 TRIPP (U2) | /IGNTN | `TRIPP_IS_IGNTN` = 0: low | The trace's suggestion: no score outside a game. |
| Sheet 7 L9 pin 10 (U9) | settled 22 November 2026: /H RST, in the netlist | none | Sheet 7's H/V re-lettering (`docs/SHEET_07_LOGIC.md`). No longer a join of the game top. |
| Sheet 2 K1 pin 2 (U6) | sheet 6's S6OUTL, F3.13 (`K1_PIN2` = 2, since 23 November 2026): the crash flash | `K1_PIN2` = 0: low (no flash), 1: high; both NOT ORIGINAL CIRCUITRY | Both labels are one round blot (sheet 2 (2170,1885,2195,1905), sheet 6 (2960,1800,3050,1860)), unreadable: not a reading. S6OUTL = NOR(/B2, D4), TP94 "Pulses HI and LO during crash", is the only unlabelled output that is low outside a crash, which K1 needs to pass the picture unchanged in play; S6OUTR (TP93) is high outside a crash. High, K1 inverts the car, boundary and column video: a negative screen for 4 frames while D4 (C4 QC, 8-frame period) is low during B2's 0.25 s, about twice per crash. On the cabinet a crash makes the screen flicker. |
| Sheet 9 L9 clock, pin 12 (U10) | sheet 2's CRMTN, B4.6 (`L9_CLK_CRMTN` = 1, since 24 November 2026) | `L9_CLK_CRMTN` = 0: CAMTN, B4.3, as the label was first read | The label is one blot, crop (3100,795,3210,840) of `wheels-sch-p09.png`; the trace already gave its second letter as A or R. L9 is a 74107 (falling edge) that lets GTCNT through. As CAMTN it is set when the car first stops: on the MiSTer the time stood at 120 until the first crash. As CRMTN (CAMTN's complement) it is set when the car first moves after the start, and CRMTN, which no sheet read (sheet 2 U8), gets a reader. Settled on behaviour, 24 November 2026; uncertain as a reading. |

## The cabinet

The game top's control ports stand for sheet 11's edge connector: `coin`
and `start` (inverted to /COIN, /START), `tilt` (the /TILT rail),
`gas` (the accelerator pot, 0 released to 255 floored), `steer` (0-255
across the 25K steering pot) and `gear_high` (HI SHFT high, LO SHFT low,
sheet 10 U11). The steering pot is M2's time on sheet 8:
ln 3 x (R + 540 ohm) x 0.33 MF, in pixels of 139.68 ns,
1 402 + 254.5 x steer (3 to 146 lines). Mapping the MiSTer inputs to
these ports is `rtl/wheels_controls.v` (README "Controls").
The extended play switch B12 (`dip`) and the three jumpers of sheet 9
(`jp7_to_8`, `jp1_to_2`, `jp4_to_5`) are inputs too, set from the OSD;
the OSD defaults are position 4 (400 points) and "1 Coin per Play".

The operator's two pots are inputs too since 23 November 2026:
`speed_pot` (sheet 10's 50K C CAR SPEED ADJ, `wheels_speed` input
`VR_A2_SEL`: 0 is the default, 25K for Wheels and 34.4K for Speed Race;
1-7 are 10K, 15K, 20K, 25K, 30K, 40K, 50K) and `time_pot` (sheet 9's 500K
GAME TIME, `wheels_credit` input `GT_POT_SEL`: 0 is the game top's
`GT_DEFAULT_OHMS`, 140K (70 s of game time, 23 November 2026: 250K,
the module's own default, gave 117.9 s, too long), 1-7 are 50K,
100K, 150K, 200K, 300K, 400K, 500K, scaling M10's high times by
(pot + 15.6K) / 265.6K). Both are settings of drawn parts, not new
circuitry; the values offered are a choice.

## The gear display (`gear_osd`)

`rtl/wheels_gearosd.v` (NOT ORIGINAL CIRCUITRY, a
display aid like the Monaco GP core's): "HI" or "LO", 5 x 7 letters one
pixel a dot, upright in the cabinet's view, in the bottom left corner as
Monaco GP's gear: letters on H 405-411, V 232-236 and
226-230, on a black box over H 404-412, V 225-237 (cabinet view x 24-36,
y 324-332). Green with Picture = Green, white with Grey. It was between the score and
the time, twice as tall (H 128-143, V 128-143), and before that at H
84-111, lines 238-255, in the CRT's overscan. It follows the shifter as
the board sees it. Off in Speed Race and with `gear_osd` = 0 (OSD "Gear
display", status bit 25, hidden in Speed Race).

## The flip screen (`flip`)

`rtl/wheels_flip.v` (NOT
ORIGINAL CIRCUITRY): the picture turned 180 degrees for a CRT mounted
CCW, the cabinet's being CW (H runs down the screen, docs/SHEET_07_LOGIC.md).
Stage 1's picture is stored as 5 bits (the level, of an overlay or the
board, and whether it is shown green), so the colours of stage 2 are made
after the turn, the same as unturned. One frame of block RAM (374 x 246 x
5 = 460 kbit): pixel p uses address p in one frame and F-1-p in the next,
read then overwritten, so there is no tearing and no second buffer. The
picture is one frame late; sync and blanking come from the same module,
one pixel late, so all stay aligned. With `flip` = 0 the old path is used
unchanged (every other testbench runs that way). The test pattern is not
turned. OSD "Orientation", status bit 29. Tests: `tb_flip` (the module,
a small raster and the board's) and `tb_game_flip` (two boards in step,
flip off and on: each flipped frame is the other's previous frame turned,
on every pixel, and sync one pixel late).

## Speed Race (`speedrace`)

`speedrace = 1` (from the MRA's byte, `Wheels.sv`) turns on the Speed
Race stand-ins, all NOT ORIGINAL CIRCUITRY: L6's two inputs on sheet 2
held high (the course window fills the line), /SCRVID into sheet 2 held
high (no digits), the panel `rtl/wheels_srpanel.v` over the picture in
black and white (two players, four lamps, the ring as 16 single pixels),
white road and cars with green shoulders (V 0-63 and 208-261) when
Picture is Green, start pressed by a new credit while no
game is on, the pedal as a switch at 128, the shifter held low, sheet 2's
DSPED2 made in the game top (half speed for `SR_HALF_FRAMES`, then the
top), the R cars' own slower ramp after moving off (sheet 4's TR from a
second bar following the DVD's ramp, `SR_RCAR_RAMP`, `SR_RAMP_RATE`), the score per 64 pixels of course (`SR_SCORE_DIST`), the shoulder
marks on a dash (`SR_MARKS`), grey wheels
(`SR_WHEEL_GREY`), the motor's RPM x 201/1024, and CHAMPION (input
`champion`, the Gear button in `Wheels.sv`): a press with no game on
forces sheet 11's /ADCAR1 and /ADCAR2 low into sheet 5 for the next game. Details and reasons:
`docs/SPEED_RACE.md`, "The Speed Race MRA". With `speedrace = 0` the
board is exactly as before (`tests/tb_game.v`).

## The picture

Sheet 2's VIDEO_LEVEL (the resistor mix) is shown as grey from 164 (the
sync resistor alone, black) to 255. That scale is a display choice, not
board circuitry. **Lifted since 24 November 2026**: the
level above black, x of 91, shows as round(15 x (x / 91)^0.45), so the
2.2K shoulders are 8 of 15 instead of 3 (on a CRT the dim shoulders faded
towards the sides; a real screen shows them about half way from the
road to white). OSD "Levels" = Linear (`linear_levels`) gives the linear
scale. **Brightness since 25 November 2026** (to drive a CRT less hard, at
the cost of a darker picture): every level, overlays and test pattern
included, is scaled
to round(x k / 16), k = 12 (75 %) by default; OSD "Brightness"
(`brightness`, status bits 27-28) gives 75 %, 60 %, 90 % or 100 %. At
75 % white is 11, the lifted cars 9, the lifted shoulders 6. The OSD switch "Test
pattern" shows the placeholder pattern instead.

**The real cabinet's picture is green, not grey** (from a photo of a real Wheels cabinet on its own CRT): the whole
picture is in shades of green, the score, time and cars included. The
photo does not show whether that comes from a green-phosphor tube or a
green filter over the whole screen; the schematics do not cover the
monitor. Speed Race is different: a black-and-white picture with two
green cellophane overlays at the sides.

**The core now shows shades of green by default** (23 November 2026): green
carries the level, blue is 7/16 of it
and red is zero, the ratio of the shoulders' colour in that photo, about
RGB (5, 110, 48). **Softer since the same day** (the first green gave a
moire on the green sides of the road on a CRT, more in Speed Race): red 5/16
and blue 10/16 of green (`GREEN_R16`, `GREEN_B16`; 0 and
7 give the first shade), the photo's colour mixed about 30 % towards
white. With red off only the CRT's green phosphor dots light, which makes
the shadow mask beat with the scanlines; that is the likely cause, not
checked on a CRT. The shade is a stand-in, NOT ORIGINAL CIRCUITRY: a phone
photo does not give the tube's true colour. The OSD item "Picture"
(status bit 18, `wheels_game` input `grey_picture`) brings back the grey
picture. `tests/tb_game.v` checks the grey mapping in frames 0-2 and the
green one from frame 3.

What the joined board draws in simulation (Icarus, 19 November 2026, the
defaults above, a coin, start, pedal floored): the course window from H
count 160, the boundary lines on lines 64-65 and 206-207, hay bales and
the 2.2K course level, the player's car in the middle moving with the
wheel, an R car moving across the line and down the screen. Findings for
later issues (not changed here):

- ~~The digits have no horizontal window.~~ **Settled 22 November 2026**:
  sheet 7's bottom-row labels re-lettered (rows and L9 are H counts,
  columns V counts; `docs/SHEET_07_LOGIC.md`). The digits are now drawn on
  H 128-143 only, upright on the rotated monitor: the time at V 16-63,
  the score at V 208-255. This was the garbled pattern on the sides of the
  road in the first MiSTer build.
- **The 2.2K course level is outside the boundaries**: confirmed by a
  photo of a real Wheels screen: the sides of the
  road are light and the road dark. ?DG-STY's polarity is right; through
  BI it also blanks the digit copies that fall on the road.
- At power-up the R cars' counters start at 0, so a car can start outside
  the course; it walks in a line a frame.

These need the scans, not changes in the game top.

## Not established

- Every default marked NOT ORIGINAL CIRCUITRY above.
- The lamps of sheet 9 are not brought out.

