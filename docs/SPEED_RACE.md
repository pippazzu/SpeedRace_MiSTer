# Taito Speed Race: findings

Midway's Wheels is the American version of Taito's Speed Race
(1974). This note records what is known about Speed Race and how it differs from Wheels.

Speed Race is the second MRA of this core's RBF. What it does is in "The
Speed Race MRA" at the end of this note.

Sources (none are in the repository):
- the Taito "SPEED RACE" service instructions,
  `Tato-Speed-Race-Manual-SP070029.pdf` (13 scanned pages; page numbers
  below are the PDF's);
- the cabinet wiring diagram AAR 00080 (the manual's last page);
- a gameplay video, "Speed Race (1974) - First vertical scrolling game"
  (480p, 30 fps; gameplay from 1:51);
- a direct video capture of a running board in the DVD "TV Game Museum
  History of Video Games Vol. 1 - Taito 1 & 2" (mkv, 744 × 482, 29.97 fps,
  FLAC sound; Speed Race from 1:59 to 3:05, a fixed full-screen shot until
  2:54, close-ups after);
- photos of a Speed Race cabinet and screen.

The manual describes the cabinet and the game, not the board's circuits.
Nothing here is a reading of Speed Race circuitry.

## The game (manual p. 4)

- One or two players: one coin for one game, two coins for two games.
- A coin lights the 1st PLAYER lamp and the player's car appears; the game
  begins after the coin (credit circuit, item 2). No start button for the
  first game.
- Passing the other cars scores, shown under 1st PLAYER on the title panel.
- A crash: the player's car disappears with a crash sound; after a little
  while the game resumes.
- **Time:** a ring of 16 LEDs beside the screen. The top LED lights at the
  start, the others one by one clockwise.
- **Extended play:** below 400 points the game ends when the 12th LED
  lights; at 400 points or more it runs on to the 16th.
- A GAME-OVER lamp above the ring lights at game over.
- An "advanced player's race" is chosen with a button (the CHAMPION switch
  and CHAMPION RACE lamp on the wiring diagram). The manual does not say
  what changes.
- With two coins, a red lamp by the coin slot lights after the first game.
  The button above it (NEXT PLAY) starts the second game, scored under
  2nd PLAYER.
- The credit circuit also drives the play counter meter.

## Controls and adjustments

- **Steering (p. 10):** a pot on the steering shaft moves the player's car,
  "which is larger than the other cars", across the course. A clutch and a
  stopper protect the pot.
- **Accelerator (p. 11):** a micro switch in the pedal, on about 10° above
  full press. On: the car starts and keeps accelerating. Off: the car
  slows down. No pot and **no gear shift** (the wiring diagram agrees).
- **Adjustments (p. 9):** a pot on the module sets the playing time;
  another sets the player's car image position (with the wheel full left,
  the car should reach the course's edge).
- Video and photos: the player's car stays at one height on the
  screen and only moves sideways, as on Wheels.

## The cabinet (p. 13, AAR 00080)

A main P.C. board (22-pin connector A), a credit board (B, 10 pins), a
score board (D, 14 pins) and a timer board (G, 10 pins). The Wheels board
is one PCB with a 24-pin edge connector and its credit logic on board
(sheet 9), so Speed Race's main board is not the Wheels PCB.

## The screen (photos, video)

- The road runs to the top of the screen: there is no dark strip for the
  score and time, which Wheels has (H counts 80-159, left of sheet 2's
  course window).
- The sides of the road are lit (cyan through the overlay) and the road is
  dark, as on Wheels. **Colour**: Speed Race's
  monitor is black and white with two green cellophane overlays at the
  sides; Wheels' monitor is in shades of green all over (photo of a real
  cabinet, `docs/GAME_TOP.md`, "The picture"). No hay bales were seen; at 480p that is not proof.
- The score panel (video, 1:51-1:53) shows 1st PLAYER and 2nd PLAYER,
  three red digits each, with leading zeros blank.
- The player's car is wider than the other cars: 24 lines against 16, as
  on Wheels. The DVD close-ups give both shapes line by line (next
  section).

## The cars (from the DVD close-ups)

Measured on 22 November 2026 from the DVD capture's close-ups,
2:54-3:04 (clip frames 1655-1955; frame n is at 1:59 + (n - 1)/29.97 s).
The camera is close enough to show each scanline. The road runs top to
bottom, so the scanlines are near-vertical stripes, and a car's **width
is a count of lines**. Its **length along the road is in pixels**.

**Method.**
- **Scanline pitch and tilt:** 6.6-7.0 capture pixels. The tilt varies
  across the picture, from -1.9° on the shoulder to -4.5° at the player's
  car and -4.2° to -5.9° at the R cars (lens and tube curvature). It was
  measured from a 2D FFT of each car's own crop. Each crop was then
  rotated so its lines stand straight.
- **Counting lines:** a comb at the measured pitch picks the lines. On
  each line, the lit run's length is taken at half its peak.
- **Pixel scale:** the road-edge dashes in the same frames repeat every
  137-141 capture rows. That gives 4.4 rows per pixel if the repeat is 32
  pixels, as on Wheels (same assumption as for the top speed). A fit of
  sheet 8's picture to the close-ups found 4.4 on its own.

**The player's car is Wheels' sheet 8 picture.** The car is **24 lines
wide**, and each line's lit length matches sheet 8's diode matrix (frames
1790 and 1880, crops `(370,140,560,295)` and `(400,140,575,295)`):

| Lines | Measured | Sheet 8 row | Sheet 8 length |
|---|---|---|---|
| 1-4 | 21.6-21.8 px, dim (81-102 against ~195) | A, wheels E3-E5 and E11-E13 | E3-E13, 22 px |
| 5-8 | 18.0-18.2 px | B, E4, E8-E10, E12 | E4-E12, 18 px |
| 9-16 | 26.1-26.4 px | C, E1-E8, E10-E13 | E1-E13, 26 px |
| 17-20 | 18.0-18.2 px | B | 18 px |
| 21-24 | 21.6-22.0 px, dim | A | 22 px |

- **Fit to sheet 8:** normalised correlation 0.77-0.78. The same picture
  flipped along the road scores 0.53-0.54.
- **Cell by cell** (24 lines × 16 columns, read at the fitted cell
  centres):
  - Every lit cell of sheet 8 is lit.
  - The two narrow gaps read 2-4 against 8-9 for their neighbours: E9
    across the body, and E11 in row B. They are dark, but blur half-fills
    them at this scale.
  - All other unlit cells read 0-1.
- **Orientation:** E1 (the front of the matrix) is at the top of the
  screen, the way the car drives.
- **Dim wheels:** the wheel lines are at about half brightness and broken
  along their length. That fits sheet 8's row A, which is switched by C
  (WHEEL MODULATION, every other pixel) while the car moves.
- The wide shot gives the same length: 29.6 capture rows at half
  brightness, which is 26.0 pixels.

**The R cars** (frames 1820, 1851, 1852 and 1917; crops
`(560,330,700,481)`, `(415,305,550,465)`, `(412,330,548,481)`,
`(578,310,712,470)`). They are **16 lines wide** and sharp, with dotted
wheels. Frames 1851 and 1852 read cleanly:

| Lines | Measured | Wheels sheet 4 (U12 reading: rows 1 1 2 2 3 3 4 4 4 4 3 3 2 2 1 1) |
|---|---|---|
| 1-4 | 26.4-27.7 px, dim | rows 1, 2: wheels E2-E4, E11-E14 (E2-E14, 26 px); drawn on every other pixel |
| 5-6 | 11.6-12.0 px | row 3: E3, E7-E10, E12 (the E7-E10 block is 8 px; E3 and E12 are single columns) |
| 7-10 | 27.5-29.3 px | row 4: E0-E7, E10-E13 (E0-E13, 28 px) |
| 11-12 | 12.0-23.2 px | row 3 |
| 13-16 | 26.6-28.2 px, dim | rows 2, 1 |

- The body has a dark band across it, where row 4 has its E8-E9 gap.
- Lines 11-12 do not read the same in every frame. The R cars drift
  across the lines between frames, so a capture frame that holds two game
  frames smears them.
- The other two frames (1820, 1917) count 17 lines. Their first and last
  lines are faint (38-51) and are left over from the tilt.
- *Not evidence for Wheels:* the R cars fit sheet 4's matrix with the
  line order that `docs/SHEET_04_LOGIC.md` (U12) takes from sheet 3's
  cut-off outputs. This is Speed Race, not the Wheels scans, so it does
  not settle U12.
- Neither car is sheared. Once each crop is straightened, the wheel lines
  on both sides centre on the same rows.

**Conclusion:** within what the video resolves, Speed Race draws both
cars with the Wheels pictures. The player's car is 24 lines × 26 pixels;
the R cars are 16 lines × 28 pixels (26 at the wheels).

## Top speed (from the DVD capture's picture)

Measured on 22 November 2026 from the DVD capture, 1:59-2:54
(1 640 frames of a fixed, full-screen shot). The YouTube video's picture
could not do this: there the dashed road edge, tracked against a dark spot
on the tube, was too faint at 480p, and the camera's
zoom changed the dash spacing by up to 1.6×.

**Method.** In the capture the road runs top to bottom and the picture
fills `(176,29,556,452)` (capture pixels). Two patterns move with the
course: the short marks on both shoulders (columns x 190-256 and 494-550,
rows 36-446, three marks across, repeating every **145.96** capture
pixels) and the dashed road edge (x 261-268, repeating every 36.6-37.1).
For each pair of frames the shoulder profile's shift was found by
normalised cross-correlation (±75 pixels, sub-pixel fit). The long
repeat keeps 27-pixel steps unambiguous.

**The capture's frames are not even.** At top speed every step is
1, 2 or 3 times **9.08** capture pixels (319, 951 and 314 frames;
spread 0.17). That is the DVD's 60-to-30 conversion holding one, two or
three game frames per video frame. So the game moves the course the same
amount every frame: **9.08 capture pixels a frame**, flat from 128.0 s to
173.5 s and before the crash at 125.7 s. Averaging all moving frames over
time gives 9.06.

**In Wheels pixels.** The shoulder marks repeat every 145.96 capture
pixels. Wheels' hay bales repeat every 128 pixels, and its edge columns
every 32 (sheet 2, the course counter). With 128 pixels to 145.96,
one pixel is 1.140 capture pixels. Then the edge dashes come to 32.1-32.5
pixels, and the picture's 423-pixel height comes to 371 (Wheels shows
374.5). So Speed Race's top speed is **8 pixels a frame (7.8-8.0)**, about
480 pixels a second: 0.78 s to cross the screen.
*Uncertain:* this assumes Speed Race's board uses Wheels' pixel and line
(455 pixels, 60.05 Hz). The repeats fit that, but no Speed Race circuitry
has been read. If its pixel differs, read the result as "1.3 screen
lengths a second".

**Against Wheels** (sheets 2 and 10): the course moves one pixel a frame
per line of the speed bar. In high gear at full pedal the bar is all of
DSPED1, 0.511 lines per kΩ of the 50K "C CAR SPEED ADJ" pot:

| | Pixels a frame | Screen (374 px) crossed in | Against Speed Race |
|---|---|---|---|
| Speed Race, measured | 8 | 0.78 s | 1 |
| Wheels, pot at 15.6K | 8 | 0.78 s | 1 |
| Wheels low gear, full pedal, pot 25K | 7.5 | 0.83 s | 0.94 |
| Wheels high gear, pot 25K (the core's stand-in) | 12.6 | 0.49 s | **1.6** |
| Wheels high gear, pot 50K (full) | 26 | 0.24 s | **3.3** |

So Wheels is faster at any pot setting above about 16K,
1.6 times faster with the pot mid-way. Speed Race's top speed is about
Wheels' low gear at that setting. The ops manual's factory setting for
the pot is not known, so the 25K row is a stand-in.

**Moving off after the crash** (the clip's only one, at 125.7 s). The
course stands still from 125.8 to 127.5 s. At 127.31 s, while stopped, it
jumps once by -64.8 capture pixels (about 57 pixels, correlation 0.987;
unexplained). From 127.54 s it moves at about **half speed** (steps of
about 4.5 capture pixels; 119 pixels in 14 frames, 3.7 pixels a frame on
average). From 128.0 s it is at full speed, 0.45 s after moving off.
*Unresolved:* whether this is one half-speed step, as Wheels' low gear,
or a fast ramp. The video's uneven frames cannot tell them apart.

**So the engine pitch is not the scroll speed.** In this capture's sound
the motor pitch is flat at 106 Hz at top speed (from 119.6 to 125 s and
from 130.7 s to the end; the YouTube video's 92-93 Hz is another board,
or another tape speed). After the crash it climbs from 56 Hz at 128.8 s to
106 Hz at 130.7 s (about 27 Hz/s). That is 0.8 s after the picture moved
off and 0.8-2.7 s after it reached full speed. The 2.6 s linear climb below
describes the motor sound, not the car. The conclusion drawn from it
before (constant acceleration to a hard top speed) is withdrawn. The
picture shows a car that reaches top speed within half a second.

## The engine sound (from the YouTube video)

The motor tone is a clean harmonic series. Its
fundamental, found with a harmonic sum over 10 harmonics (4096-sample
windows, 23 ms steps), shows four accelerations after crashes:

| Top pitch reached | Climb rate | Started from |
|---|---|---|
| 116.7 s | 22.0 Hz/s | 36 Hz at 114.1 s |
| 139.8 s | 22.5 Hz/s | 32 Hz at 137.1 s |
| 147.2 s | 23.0 Hz/s | 36 Hz at 144.6 s |
| 165.2 s | 22.8 Hz/s | 35 Hz at 162.6 s |

- The pitch climbs **in a straight line**, about 22.5 Hz/s, from about
  35 Hz to a **ceiling of 92-93 Hz**, then stays flat with a sharp knee.
  Rest to top speed: **about 2.6 s**.
- A crash cuts the pitch from 93 Hz to near idle within about 0.1-0.3 s;
  the next climb starts 2.6-3.0 s after the top stretch ends.
- The clip has no pedal release at speed, so the slow-down rate is not
  measured.

This was first read as the car's speed, on the guess that the motor pitch
follows speed as on Wheels (sheet 6's motor tone follows sheet 10's RPM).
The DVD capture above shows that it does not on Speed Race. For
comparison, Wheels' speed voltage follows the pedal through an RC (about
0.85 s in low gear), with a 3 s lag after shifting up, and falls about four
times faster than it rises (sheet 10).

## The PROMs

`speedrac.zip` does not contain the Wheels car pictures, and its contents
(other car drawings, crash frames, curve shapes, blobs) belong to a later
board, Speed Race CL-5. The DVD close-ups
support this: the Speed Race board in them draws the Wheels car pictures
(above), and those are not in the set.

## A real Wheels screen against the core and Speed Race

Measured on 22 November 2026. The sources are two photos of a
running Wheels board, with no overscan (not in the repository). In the
photos the road runs left to right and the score strip
is on the left. Three differences showed: the car's height, the motor
pitch, and thick shoulder marks ("hay bales") in the core where the
recording has thin ones. The photos settle the first and third for Wheels
itself.

### The player's car sits lower on the real board

The core's place for the player's car along the road is a stand-in. Sheet
8's K6 inputs are cut off at the scan edge (U4), so
`CCAR_H_STANDIN` opens a 32-pixel window at H 256-287. The car's front
(E1) is then at H 258, 98 pixels into the course.

- **Real Wheels** (photo 1, 1003 × 685): the
  raster's corners are at about (176,135), (905,18), (927,493) and
  (218,648). A projective map of that quadrilateral is used. Then a
  linear scale is fitted on two rulers in the photo: the road-edge dashes
  repeat every 35.25 mapped units (32 pixels, autocorrelation along the
  upper edge), and the car is 29.4 units long (26 pixels). Both give 0.88-0.91
  pixels per unit. The course starts at 133.5 units, which is H 160. The
  car (bounding box (652,245,708,302) in the photo, 75 % threshold) has
  its front at **H 317-321** and its rear at H 343-347.
- **Speed Race** (DVD capture, 1:59-2:54, 782 frames with exactly one
  car 22-28 capture pixels wide and 28-33 tall): the player's car never moves along the
  road. Its top is on capture row 293 (632 frames) or 294 (138), its
  bottom on 322-324. The picture ends on row 452. With 1.140 capture
  pixels per pixel, and the picture ending at H 454 as on Wheels
  (uncertain: no Speed Race circuitry is read), the front is at about
  **H 314** and the rear at H 341.
- So both boards draw the car about **60 pixels lower than the core**, and
  they agree with each other within the measurement (about ±5 pixels).
  Photo 1's right edge maps to H 452, which fits the blanking at H 454.
  Its left edge maps to about H 111, so the tube or bezel hides some of
  the start of the line. That does not affect the measurement, which is
  referred to the course start.
- *Candidate for sheet 8's U4, not a reading:* a window at H 320-351
  would put E1 at H 322. K6 is a NOR, so that window would need K6's
  inputs to be 32(H), /64(H), 128(H) and /256(H). Whether /64(H) exists on
  the board is not checked. The 32-pixel window at H 288-319 would put the
  front at H 290, which is too high for both photos.

### The shoulder marks are two lines wide

In the core the marks on the shoulders are 6 lines across and 16 pixels
long (sheet 2: lit where 8(V) is high and K7's Q, which sampled 8(V) on
the last rise of 2(V), is also high: lines 10-15 of every 16).

- **Real Wheels** (photo 2, by eye): the
  marks are as thin as the road-edge dashes and about as long as one dash
  (16 of the dashes' 32 pixels). There are three across each shoulder,
  and the groups repeat along the road about every 128 pixels. Photo 1
  shows the same.
- **Speed Race** (DVD, every eighth frame, 288 marks): half-height width
  across the road 3.4 capture pixels, against 2.8 for the road-edge line.
  The scale across is about 1.55 capture pixels per line (380 pixels for
  246 lines), so the marks are about 2 lines wide. A 6-line mark would be
  about 9 capture pixels (motion does not widen a mark across the road).
- **Length along the road: 16 pixels, as on Wheels.** Measured while the
  course stands still after the crash (126.1-127.2 s, 9 frames, frame
  change 1.0-1.6 grey levels): marks on capture rows 47-62, 193-208 and
  419-435 (16-17 rows at half height, 14-15 pixels with blur), and the
  edge dashes beside them 16-17 rows lit in a 36.6-row period. So a mark
  is as long as a dash. An earlier figure here, 8 pixels from the moving
  frames, was wrong: it measured the CRT's trail. While the course moves, a
  capture frame holds
  game frames about 9 capture pixels apart, and only the overlap was
  measured at full brightness.
- **Their place on Wheels is right in the core** ("their position is nonetheless correct in the wheels core"). So only
  their width across the road is wrong in the core.
- **Where they stand along the road**:
  - Wheels: between the road-edge dashes, in a gap, with three gaps
    between one mark and the next.
  - Speed Race: in line with a dash, with three dashes between one mark
    and the next.
  Both repeat every 4 dash periods (128 pixels), as the shoulder pattern's
  145.96-capture-pixel repeat in the DVD capture also shows. The still
  frames above confirm Speed Race: each mark lines up with a dash (mark
  rows 47-62 against dash rows 48-65, 193-208 against 194-211). So Speed
  Race's marks are moved half a dash period (16 pixels) along the road
  from Wheels'. On Wheels the marks are lit where J6's three bits are
  zero (sheet 2), so Speed Race would need another decode of the course
  counter. *Not a reading:* no Speed Race circuitry is known.
- **This fits sheet 2's U14 alternative.** If K3.2 takes K7.8 (/Q) instead
  of K7.9 (Q), the gate is low where 8(V) is high and K7 still holds the
  0 sampled before 8(V) rose: lines 8 and 9 of every 16. That gives
  **2-line marks**, as wide as the 2-line course boundaries.
  `docs/SHEET_02_LOGIC.md` said that /Q would put the bales "on the other
  lines of the 16"; that was wrong, and it is corrected there. The trace
  draws the wire to K7.9 as certain and only the pin as uncertain. This
  photo is evidence of behaviour, not a reading of the scan.

### The motor pitch differs

From the DVD capture's FLAC sound (mono, 48 kHz; harmonic sum over 10
harmonics, 0.5 s windows):

| | Start of the climb | Top | Climb |
|---|---|---|---|
| Speed Race, DVD | 55-61 Hz (128.5-128.8 s) | **106 Hz** flat (130.7-174 s) | about linear, 27 Hz/s, 1.9 s |
| Speed Race, YouTube video | 32-36 Hz | 92-93 Hz | linear, 22.5 Hz/s, 2.6 s |
| Wheels core (`build/sound/motor_runup.wav`) | 56-61 Hz (RPM 0 V) | **313 Hz** (RPM at the 3.5 V ceiling) | follows sheet 10's RC |

- The low end of the DVD board matches Wheels' VCO at RPM 0 V (56 Hz).
  The top does not: 106 Hz is what Wheels' VCO gives at about 0.66 V of
  RPM. Speed Race's range is 1.9 times its idle; Wheels' is 5.6 times.
- At full pedal Wheels' RPM reaches 3.5 V in either gear (sheet 10:
  C1.5 = N1 in low gear, and back to N1 after the high-gear lag), so in
  the core the pitch at top speed is always about 313 Hz.
- The two Speed Race recordings disagree with each other in a way that a
  tape speed error cannot explain (the top differs by 1.15 times, the
  start by 1.6 times). The boards or their adjustments differ.
- The Wheels core has no real-board recording to check against.
  *Unresolved:* whether a real Wheels sounds like the core here.

### What this means

- The car's height and the 2-line shoulder marks are the same on Speed
  Race and on the real Wheels board. They are corrections for the Wheels
  core, not differences of Speed Race: put the C car window near H 320
  and take K7's /Q for the hay bales. Both would still be marked as
  evidence from photos, since neither is read from the scans. **Applied on
  23 November 2026**: `wheels_game`
  parameters `CCAR_H_STANDIN` = 2 (K6's inputs 32(H), /64(H), 128(H),
  /256(H), H 320-351) and `HAYBALE_K7_QN` = 1 (`docs/GAME_TOP.md`).
- The marks' place (in line with a dash, not in a gap) and the motor's
  range are real differences of Speed Race. The marks' length is the
  same.

### A white line where the course starts (Wheels)

On the photos a white line separates the blank score strip from the course.
Photo 2 (crop (140,60,330,640)) shows it as a thin white line at the course
start (H 160). It runs **only across the two shoulders**, not across the
road. Photo 1 shows the same, and also a white edge where the shoulders
meet the right edge of the raster (the end of the line).

**The core does not draw it, and nothing in the reading does.** The 820
ohm (white) carries only the cars, the boundary dashes and the score
(sheet 2 F4.6). The shoulders are the 2.2K (F4.11 = NAND(NAND(?DG-STY,
window), /COMP SYNC)), and the window opens at H 160. *Closed on
23 November 2026: not on the board, see the cabinet photo below.*
The alternatives that were open:
- a wire of sheets 2 or 7 read wrongly, so that something reaches the 820
  ohm for a pixel or two at the window's start on shoulder lines;
- a race on the board at the window's start (L5 is set by a level that
  sheet 1 changes in the same pixel), which the "settled layers" model
  cannot show;
- the monitor: a bright edge at the step from black to the shoulders'
  grey, which the road (black on both sides) would not show.
At the end of the line the 2.2K stays on into blanking until sync (the
window closes only at H RST), so the shoulders' grey runs on past H 454
there. That may explain the right-hand edge; it is not checked.
Sheet 1's TP5 ("narrow white vertical line at extreme right edge of
course", on H RST) describes what the probe shows on the screen, not the
normal picture, so it is not evidence for either line. Whether Speed
Race has the line is not checked.

**Brightness profiles**, grey levels along
photo rows, averaged over 6 rows. In photo 2 one pixel is about 2.1
photo pixels.

| Where | Photo, row, x | Before | Peak | After |
|---|---|---|---|---|
| Line, upper shoulder | 2, 110-115, 160-240 | strip 120, dip 98 | 250 at x 193-194 | 173, then shoulder 190 |
| Line, lower shoulder | 2, 540-545, 200-290 | strip 124, dip 110 | 255 at x 228 | 197, then shoulder 206 |
| Line, upper shoulder | 1, 150-155, 260-320 | strip 113, dip 96 | 240 at x 292 | 169, then shoulder 174 |
| Line, lower shoulder | 1, 560-565, 295-355 | strip 126, dip 109 | 253 at x 325 | 200, then shoulder 204 |
| Right end, upper shoulder | 1, 50-55, 880-930 | shoulder 174 | 200 at x 904 | black 64 |
| Right end, lower shoulder | 1, 470-475, 880-940 | shoulder 188, rising from x 914 | 241 at x 923 | black 59 |
| Right end, road (control) | 1, 250-255, 880-940 | road 123 | none | black 59 |
| Digit strokes | 2, 105-146, 95-175 | dark halos 15-30 below the strip | clipped at 255 | dark halos |

- The display chain sharpens edges: the digits have dark halos, and the
  dip before the line is one too.
- **The line at H 160 is a narrow spike at full white** (240-255, the
  dashes' level), 4-6 photo pixels wide above 200, about **2 pixels**,
  the same in both photos and on both shoulders. It overshoots the
  shoulder by 60-75 levels on a step of only 50-70 from strip to
  shoulder. A sharpened edge here would overshoot by roughly a quarter to
  a half of the step (as at the right end), so 15-35 levels.
- **The right-end rim is a different shape:** a ramp over about 10 photo
  pixels (5 pixels) up to the edge, 26-53 levels above the shoulder, and
  not white at the top. The road's right edge has no rim.
- **From these two photos alone** the left line looked like a real pulse
  from the board, and the right-end rim like the display. That reading
  was wrong for the left line; see the next point.
- **Settled, 23 November 2026: the board does not draw the line.** A photo
  of a real Wheels cabinet on its own CRT (green
  picture, 382 × 370) shows both shoulders starting with a plain edge under the
  score and the time, with no white line (crops (90,95,200,160) and
  (195,95,290,160) of that photo). So the line in
  photos 1 and 2 comes from the display or capture chain they were taken
  through, and the core is right not to draw it. Nothing changed in the
  core.
- **Checked again on the reading, nothing found:** the 820 ohm's inputs
  (sheet 2 E3, K1, D3, E4, F4.4-6 and sheet 7's /SCRVID) have nothing that
  depends only on the H count near 160 and on ?DG-STY. The digit window
  closes at H 144 (L9b). K1.2 (U6, one blot on an input arrow, crop
  (2140,1860,2220,1925)) is the only unknown input on that path, but
  K1 has no ?DG-STY gating, so it would light the road lines too. Sheet
  7's single-letter outputs V, W and Z are counter bits that change at
  most once a frame, not a 2-pixel pulse.
  This agrees with the cabinet photo.

### Grey wheels

On Speed Race the wheels of the player's car and
of the other cars are grey. The DVD capture agrees: in the wide shot the
player's car's wheel lines are 0.66-0.74 as bright as its body (135-150
s, 9 frames), and in the close-ups about half, broken along their length
(section "The cars").

On Wheels both cars' wheels are drawn on every other pixel: the R car's
wheel rows are gated by C, WHEEL MODULATION (sheet 4, C = D3 xor 1(H),
TP65, TP70, TP71), and the player's car's row A is switched by C while
the car moves (sheet 8). On a tube that looks grey at about half
brightness, but on the core Wheels' wheels look serrated and white (below).

**The DVD close-up shows dots.** The wheels are three horizontal grey lines,
separated by blank pixels, alternating between the blank pixels. In the
close-up the road runs top to bottom, so a horizontal
line crosses the scanlines: each one is a single pixel along the road.
That is what sheet 8 draws:
- Row A's wheel is E3-E5, 3 columns of 2 pixels: 6 pixels along the road.
- C lights every other pixel, so 3 of the 6 are lit, with blank pixels
  between them: three lines.
- C's phase flips (on Wheels one frame in four, where D3 is low), so the
  lit pixels move onto the blank ones.
How often the phase flips on Speed Race cannot be told from a still. The
R cars' wheels are 6 pixels (E2-E4) and 8 pixels (E11-E14) on sheet 4,
so they would show as 3 and 4 lines; that is not checked in the
capture.

**But they are grey only on Speed Race**: on Wheels they are serrated but
white. So both boards draw the wheels on every other pixel with C, and
Wheels
draws them at full brightness, as the core does (C CAR into sheet 2's
820 ohm, the same level as the body). Speed Race draws them at a lower
video level than the body. That is a real difference. A Speed Race
variant would need a second, dimmer level for the wheel rows. *Not a
reading:* how Speed Race mixes it is unknown. The DVD gives the wheel
lines at about 0.5 of the body in the close-ups and 0.66-0.74 in the
wide shot, but that brightness includes the blank pixels between dots,
so it does not give the level.

## Differences from Wheels

| Speed Race | Wheels board |
|---|---|
| score on a 3-digit LED panel, two players | score and time drawn in a dark strip (sheet 7), one player |
| time on a 16-LED ring: 12 steps, 16 at 400+ points | 120-count time; extended play (DIP, 400 by default) runs the time again about twice as fast (sheet 9) |
| road to the top of the screen | course window from H 160 |
| pedal: on/off switch | 5K pot |
| no gear shift | HI/LO shift (sheets 2, 6, 10); low gear needed to move off after a crash |
| game starts on the coin | coin, then start |
| advanced player's race button | none |
| top speed 8 pixels a frame (DVD capture); about half speed for 0.45 s after moving off | top speed = DSPED1, 12.6 pixels a frame at the 25K stand-in (0-26 with the pot); low gear 60 % of it |
| motor 55-61 Hz rising to 106 Hz (DVD) | motor 56 Hz rising to 313 Hz (core, sheets 6 and 10) |
| wheels of both cars grey, on every other pixel | wheels white, on every other pixel (serrated; sheets 4 and 8) |
| shoulder marks 16 pixels long, 2 lines wide, in line with a dash (three dashes between marks) | 16 pixels long (sheet 2), in a dash gap (three gaps between marks); 2 lines wide on a real board (photos), 6 in the core |
| player's car front at about H 314 | about H 317-321 on a real board (photos); H 258 in the core (stand-in) |

## The Speed Race MRA

The 1974 Speed Race on the Wheels board (the DVD close-ups show it draws Wheels' car
pictures), as a second MRA of one RBF, now called `SpeedRace`
(`SpeedRace.qpf`/`.qsf`; the glue is still `Wheels.sv`). Every item
below is NOT ORIGINAL CIRCUITRY: no Speed Race schematic has been read.

**Choosing the game.** Each MRA sends one byte as `<rom index="1">`:
00 in `releases/Wheels.mra`, 01 in `releases/Speed Race.mra`. `Wheels.sv`
latches it into `speedrace` (`wheels_game` input). Without an MRA the core
starts as Speed Race.

**What `speedrace = 1` changes** (`rtl/wheels_game.v`):

| Speed Race (this note) | How the core does it |
|---|---|
| Black-and-white monitor, green cellophane at the sides | with Picture = Green (the default), the road lines V 64-207 (boundary lines included) in white and the shoulder lines V 0-63 and 208-261 in the shades of green; Picture = Grey makes it all grey ("green sides, white road/cars"). Where the cellophane's edges are is not measured: the boundaries are a stand-in |
| Road to the top of the screen, no dark strip | sheet 2's L6 inputs (32(H), 128(H)) held high, so L5 keeps the course window open on the whole line  |
| No score or time on the screen | sheet 2's /SCRVID input held high: sheet 7's digits are not drawn |
| Score panel, 1st PLAYER and 2nd PLAYER, 3 digits each | drawn over the picture by `rtl/wheels_srpanel.v`, from sheet 7's score (C11, B11, A11); black and white since 23 November 2026 (it was red, as the video's score digits), digits 5 x 9 with 1-pixel strokes on a black box. A game started by a coin is the 1st player's, one started with NEXT PLAY the 2nd's; the board's one score counter is cleared by start, so the panel keeps the 1st player's score while the 2nd plays. In the cabinet's view the scores are top left (V 211-237, H 121-152), outside the boundary line, in from the screen's edges about as far as the Monaco GP core's score and time (they were at V 231-257, H 82-113, in the CRT's overscan) |
| Lamps: 1st PLAYER, the red NEXT PLAY lamp, GAME OVER | 3 x 3 squares in the score box, white when lit and black when not: 1st PLAYER beside row 1 (the 1st player's game is on), NEXT PLAY beside row 2 (a credit waits after a game, or the 2nd player's game is on), CHAMPION RACE below them until 11 December 2026 (now the word "CHAMP", next row). GAME OVER (no game on) is written under the time ring, "GAME" over "OVER" in 3 x 5 letters on a black box (x 204-220, y 68-80), since 24 November 2026; it was a 3 x 3 lamp in the score box, and in the middle of the ring until 23 November 2026 |
| 2P, CHAMP and EXT PLAY written | in GAME OVER's 3 x 5 letters, each on its own black box only while it shows: "2P" under the score box (x 25-31, y 75-79) while the 2nd player's game is on; "CHAMP" under it (x 25-43, y 81-85) while the CHAMPION race is chosen, in place of the CHAMPION RACE lamp; "EXT" over "PLAY" in GAME OVER's place under the ring (x 205-219, y 69-79) during a game once sheet 9's X PLY (L10 pin 8: XPLY A or B set, the score has reached the extension) is high. A 3-pixel tick inside the ring on LED 13's row, pointing at LED 13, the first LED of the extended run, at 9 o'clock, at x 206-208, y 57, always drawn (as on the cabinet; it was on LED 12's row from 11 December, and outside the ring before). Cabinet view: x = 261 - V, y = H - 80. Not on the real panel: display aids |
| 16-LED time ring | from sheet 7's time, counting the units digit's (D11) steps since 24 November 2026 (reading D11, E11 and OT jumped to 11 LEDs at 100 -> 099); top right, 16 single pixels on a circle round V 49, H 137 (moved in from V 31, H 93 with the scores) (8 pixels across, 9 lines down), white when lit, black when not, with no box (it was 5 x 5 red LEDs in a box). The real LEDs' colour is not known |
| The ring: top LED at the start, then clockwise; game over at the 12th, at the 16th with 400 points or more | LEDs 2-11 evenly over the first run of 120 counts, the 12th when it ends (GMCKLD); LEDs 13-15 every 30 counts of the extended play's second run, the 16th when it ends. The ring holds between games. How the real ring is clocked is not known |
| A coin starts the game; NEXT PLAY starts the 2nd player's game | a credit that arrives while no game is on presses start until IGNTN rises; a credit left after a game waits for the Start button (NEXT PLAY), and that game is scored as the 2nd player's (likely what NEXT PLAY is for) |
| Pedal: on/off micro switch | sheet 10's accelerator gets 255 when the pedal input is 128 or more, else 0 |
| No gear shift | the shifter is held in low gear (Wheels needs low gear to move off after a crash anyway) |
| Score: 7.5 points a second at top speed | sheet 7's score counter takes its pulses from the game top, one per 64 pixels of course (`SR_SCORE_DIST`, 11 December 2026), not from sheet 6's score oscillator: one point per 8 frames at the top, as a restored cabinet's video ("Speed Race's score", below). Wheels' oscillator in low gear gave 5 a second, and a 70 s game never reached the extension at 400 |
| Gear display and Gear button hidden | the OSD hides them in Speed Race (`status_menumask` bit 1, the `H1` prefix). The Gear button itself stays: it is CHAMPION |
| Top speed 8 pixels a frame; about half speed for 0.45 s after moving off | sheet 2's DSPED2 is made by the game top: a bar of 5 lines (half, 4 pixels a frame) for 27 frames after the pedal goes down, then 9 (8 pixels a frame: a bar of n lines moves the course n - 1, see "The R cars' speed against the player's"); 5 for 7 frames after letting go, then 0 (the slowing down is not measured: a stand-in, four times faster, as Wheels falls); 0 while CASTOP is high (below) |
| Shoulder marks in line with a dash | sheet 2's K6 takes J6's QA inverted (`wheels_course` input `SR_MARKS`): the marks move 16 pixels along the road, onto a road-edge dash |
| Grey wheels on both cars | a lit pixel of the C car's row A (sheet 8) or the R cars' rows 1 and 2 (sheet 4) shows at level 5 of 15 (`SR_WHEEL_GREY`, a stand-in: the DVD's wheel brightness includes the blank dots, so it does not give the level). It was 9, which did not look grey: the cars come out at 9 of 15 themselves, so 9 changed nothing; 5 is about 0.55 of the body, the close-ups' "about half" |
| Motor 55-61 Hz rising to 106 Hz | the motor (sheet 6) gets sheet 10's RPM x 201/1024: Wheels' VCO gives 106 Hz at 0.687 V (fixed point: 55.4 Hz at 0 V, 313 Hz at 3.5 V); RPM reaches 3.5 V, so 106 Hz, 1.6 s after moving off in low gear, against 1.9 s in the DVD |

**The speed knob.** The 50K C CAR SPEED ADJ pot of
sheet 10 is now an OSD item, "Speed adjust": Default, 10K, 15K, 20K, 25K,
30K, 40K, 50K. Default is 25K (the old stand-in) for Wheels and 34.4K
for Speed Race. The Speed Race manual (p. 9) lists only two operator pots,
the playing time and the player's car position; the speed knob is the
Wheels board's. The GAME TIME pot (sheet 9, 500K) is also on the OSD now,
"Game time": Default (140K, 70 s), 50K-500K. Both games share it.

Low gear at full pedal, from `scripts/speed_model.py` (the bit-exact
twin of `rtl/wheels_speed.v`), 3 s from rest, 23 November 2026:

| VR_A2 | DSPED1 (lines) | Low gear top (lines a frame = pixels a frame) | 50 % / 90 % of top |
|---|---|---|---|
| 10K | 4.74 | 2.01 | 0.62 s / 1.17 s |
| 20K | 9.97 | 4.45 | 0.57 s / 1.15 s |
| 25K | 12.62 | 5.68 | 0.55 s / 1.15 s |
| 34.4K | 17.65 | **8.00** | 0.55 s / 1.15 s |
| 35K | 17.97 | 8.15 | 0.55 s / 1.15 s |
| 40K | 20.68 | 9.39 | 0.53 s / 1.15 s |
| 50K | 26.16 | 11.89 | 0.53 s / 1.13 s |

So 8 pixels a frame needs 34.4K (8.00 in the model). But low gear's
rise (half at 0.55 s, 90 % at 1.15 s) is slower than the capture, which
shows about half speed for 0.45 s after moving off and full speed from
then. So since 23 November 2026 Speed Race does not
take its speed bar from sheet 10's RC: the game top makes sheet 2's
DSPED2 itself, 4 lines for 27 frames (0.45 s at 60.05 Hz) then 8, as in
the table above. The knob still sets the top: 8 at Default; 10K-50K give
2, 3, 5, 6, 7, 9, 12 lines (8 x R / 34.4K, rounded), half of it first.
*Corrected 23 November 2026:* those are pixels a frame; the bar
is one line longer (9 lines for 8, 5 for 4), because a bar of n lines
moves the course n - 1 pixels ("The R cars' speed against the
player's").
The pot's DSPED1 stays in sheet 2's bar and is longer than the top at
every setting (2.2 times). Sheet 10's model still runs, for the motor
and the crash enable (CRSH EN), at the pot's setting.

**A correction to the "Top speed" section above.** Its table gives
Wheels' low gear at full pedal and 25K as 7.5 pixels a frame (60 % of
DSPED1, from `docs/SHEET_10_LOGIC.md`). The model gives 5.65 (45 %).
The 60 % in the sheet 10 note was not re-derived here; which one the
board does is not settled. The 34.4K default follows the model, which
is what the core runs.

**CHAMPION** (checked on the Wheels schematics, 23 November 2026). Nothing on the Wheels board answers to it: all 24 edge
pins are used (sheet 11), and no jumper or switch picks a harder race.
The board's only way of making the race harder is sheet 11's added cars:
/ADCAR1 keeps sheet 5's R9 car on from 200 points, /ADCAR2 the R8 car
from 300 (with ODD) and for good from 400. *Supposition, not a reading:*
the CHAMPION switch would pull both low from the start, so the race opens
with the 400-point traffic.

**Built as a stand-in, 23 November 2026** (the player in the
YouTube video presses the button before starting, and the race has more
cars than the screen shows: after a crash more cars appear behind). In
Speed Race the Gear button (or the mouse's right button) is CHAMPION: a
press while no game is on chooses the CHAMPION race and lights the
CHAMPION RACE lamp (on the panel; since 11 December 2026 the word "CHAMP" under the score box); the next game
runs with sheet 11's /ADCAR1 and /ADCAR2 forced low into sheet 5, the
traffic Wheels has from 400 points (up to 5 cars allowed at once, 3.4 on
average over the program); the end of the game clears it. NOT ORIGINAL
CIRCUITRY: whether the real board forces exactly these two lines, and
whether a press during a game counts, is not known.

**A toggle since 24 November 2026.** On the MiSTer the CHAMPION race seemed
stuck on: one press
chose it and nothing could cancel it, only the end of a game, and on
that build a game with no crash never ended (the timer waited for a
crash, fixed in 439702f). Now each press while no game
is on toggles it, as the Gear button toggles the gear; the lamp shows
which; presses during a game still do nothing, and the end of the game
still clears it. A 31 s game simulated with the timer fix (Verilator,
1 950 frames, no crash needed) ends at frame 1 857: IGNTN falls, the
ring stops at its 12th LED and the GAME OVER lamp (a 3 x 3 dot in the
score box) lights. That dot is easy to miss, so GAME OVER is now
written, small, under the time ring (the panel row above). `tb_speedrace` presses CHAMPION three times before
the coin: on, off, on.

**Added cars on Speed Race** (from video): Speed
Race adds cars as the game goes on, as Wheels' sheet 11 does; whether from
200 or 400 points is not known. The video shows at most 3 cars on the
screen at once. Wheels' program (sheet 5) allows up to 3 below 200
points, 4 from 200 and 5 from 400 (in states 6 and 13 only, each about
0.1 s), and a car counts only inside the course window, so a maximum of
3 in a clip does not rule out either threshold. The core keeps Wheels'
thresholds (200, 300, 400) for Speed Race.

**The Speed Race wiring diagram** (AAR 00080, the manual's PDF pages 12 and
13; not in the repository). Read from the page images stored
in the PDF (2481 x 3507, page 12 is the left half with the connectors):
- **CHAMPION S.W** (crop (1880,1780,2200,2000) of page 12): one contact
  to the ground bus (the vertical at x about 1745 that comes from
  connector A pin 1, SH, which also takes the accelerator switch's
  return), the other along the line of **connector A pin 22 (BL-B)**
  (that wire runs straight across at y 1967-1980 and meets the switch's
  lower contact). So the switch grounds A22 on the main P.C. board.
- **CHAMPION RACE LAMP** (crop (2100,850,2480,1110)): one end to
  **connector A pin 7 (R-W)**, the other to the vertical at x about 1520,
  which comes down from the regulator's DC 12 V. So the main board lights
  the lamp by pulling A7 low.
- Connector A (P.C. BOARD) has 22 pins; the credit board is connector B
  (10 pins); C carries the COIN and NEXT PLAY switches and their lamps;
  D the score board (14), G the timer board (10).
- So CHAMPION is an input of Speed Race's main board, with a lamp output
  of its own. That board is not the Wheels PCB (24 pins, no such pins),
  and what the input changes inside it is still not known: the manual
  does not say, and no Speed Race board schematic has been read. The
  supposition above stays a supposition.
- The manual's adjustments page (PDF page 9, printed 8) confirms two
  pots on the module: playing time, and the player's car image position
  (with the wheel full left, the car should reach the course's edge).

**Not done yet:**
- the player's car position pot;
- the slowing down when the pedal is let go (not measured).

## The R cars' speed against the player's (DVD, 23 November 2026)

On the first version of the Speed Race MRA the enemy cars were much too fast
for the player's speed: the player's car was slower than in Speed Race and
never reached them. Measured from the DVD
capture (1:59-2:54, the 1 979 frames already decoded for "Top speed"),
and from a simulation of the core. Nothing changed in the RTL; not built.

**Method (DVD).** Each R car is a blob above 100 on the road, 9-19
capture pixels across and 28-34 tall (a whole car, not cut by the
picture's top or bottom edge); the player's car (22 or more across, top
on rows 285-300) is left out. Blobs are linked between frames by column
(within 6) and row (within 45): 3 744 links. Each link's row step is
compared with the course's step in the same pair of frames (the "Top
speed" track). The capture holds 1, 2 or 3 game frames per video frame,
so the steps are grouped by the course's 9.08, 18.2 or 27.2. Capture
pixels are turned into pixels with 1.140 per pixel, as in "Top speed".
Positive is down the screen (towards the player and past him).

**At top speed** (all links, frames 12-1645):

| Course step (game frames) | Links | R car step, median | Per game frame |
|---|---|---|---|
| 9.08 (1) | 694 | +3.5 | 3.5 |
| 18.2 (2) | 2 271 | +7.0 | 3.5 |
| 27.2 (3) | 684 | +10.0 | 3.33 |

- Per game frame, 3.0-3.5 capture pixels (3 415 of 3 649 moving links),
  **+2.9-3.0 pixels a frame down the screen**: 0.36-0.38 of the course's
  speed. Every R car moves the same; the 100-frame medians are 3.50 from
  start to end.
- **While the course stands still** after the crash (125.8-127.5 s): the
  R cars climb at **-4.7 to -5.0 pixels a frame** (steps of -5.5, -11 and
  -17 capture pixels for 1, 2 and 3 game frames).
- So the R cars have **their own road speed of 5.0 pixels a frame**
  (course minus R car: 4.94-4.97 standing, 5.00-5.05 at top speed), the
  same whatever the player does, and the player at 8 pixels a frame
  catches them at about **3 pixels a frame**: an R car seen at the top
  reaches the player in about 2.1 s (374 / 2.96 = 126 frames).

**Moving off after the crash** (in 10-frame windows, pixels a frame):

| t (s) | Course | R car on screen | Course - R car |
|---|---|---|---|
| 127.12 (stopped) | 0.00 | -4.95 | 4.95 |
| 127.63 | 2.84 | -4.42 | 7.26 |
| 127.79 | 3.79 | -3.77 | 7.55 |
| 127.96 | 5.30 | -3.37 | 8.67 |
| 128.13 | 7.68 | -2.92 | 10.61 |
| 128.29 | 7.95 | -2.12 | 10.08 |
| 128.46 | 7.96 | -0.60 | 8.56 |
| 128.63 | 7.97 | +1.00 | 6.97 |
| 128.79 | 7.94 | +2.25 | 5.68 |
| 128.96 | 7.90 | +2.77 | 5.13 |
| 129.13 | 7.94 | +2.98 | 4.97 |

- The course is at full speed from 128.1 s, but the R cars' motion on
  the screen rises smoothly, from -4.9 to +3.0, over about 1.4 s
  (127.5-128.9 s), and keeps climbing until about 128.5 s. *Unresolved:*
  Speed Race then does not move the R cars by the same bar as the course
  while it accelerates; the R cars follow a slower ramp (half way at
  about 1.0 s, 90 % at about 1.3 s after moving off; sheet 10's low gear
  model gives 0.55 s and 1.15 s). Which signal of Speed Race's board
  does this is not known. Two cars were tracked through it (columns 392
  and 452), and they agree to 0.5 capture pixels.
- **The core since 23 November 2026 (NOT ORIGINAL
  CIRCUITRY):** in Speed Race sheet 4's TR comes from its own bar,
  made like sheet 2's TH. While the pedal is held after moving off it is
  1 + (top - 1) x k / 8 lines (rounded), k the number of the frames 4,
  24, 41, 50, 56, 62, 69, 80 reached since moving off (`SR_RAMP_STEPS`).
  At the default top (9 lines) that moves the R cars -5, -4, ... +3
  pixels a frame, one step at each of those frames: the steps where the
  table above crosses each eighth of its -4.9 to +3.0 span (half way at
  frame 50-56, 0.9 s; +3 at frame 80, 1.33 s). Otherwise (standing,
  letting go, CASTOP) it is the course's bar, as before.
  `SR_RCAR_RAMP` = 0 gives the R cars the course's bar throughout.
  *Replaced 11 December 2026* (below): with whole-pixel steps the R cars
  stood still for 6 frames between the steps at frames 50 and 56 (on the
  MiSTer, enemy cars stopping).

### The R cars' ramp from the DVD

The DVD's move-off (1:59-2:11, frames 30 to 360 at 29.97 fps; the course's
first move at 127.558 s) was tracked again, the course and both R cars, and the R
cars' position fitted by least squares with a velocity curve of
piecewise-linear pieces, knots every 0.16 s (residual 1.74 capture pixels
rms). Read per game frame from the course's first move, as progress in
64ths from the standing speed (-4.88 pixels a frame) to the top (+2.93),
frames 0-82 (64 from frame 82 on):

```
1 1 1 1 1 1 1 2 2 3 3 4 4 5 5 6 7 8 8 9 10 11 12 13 13 14 14 15 15 15 16 16
17 17 17 18 18 18 19 19 19 20 20 20 21 22 23 23 24 25 26 27 27 28 30 32 34 36
38 40 42 44 46 47 49 50 51 52 53 54 55 56 58 58 59 59 60 61 61 62 63 63 64
```

The ramp has a shelf: from about frame 20 to 43 (0.35-0.7 s) the R cars'
speed barely changes, near -2 pixels a frame, then it climbs again. The
core (`sr_ramp_f` in `wheels_game.v`, NOT ORIGINAL CIRCUITRY) moves the
R cars -5 + (top - 1) x f / 64 pixels a frame, the fractions carried from
frame to frame, so its whole-pixel steps fall where the DVD's position
does. At the default top the R cars stand still at most 3 frames in a
row (the DVD's curve crosses 0 there), against 6 with the eight steps,
and they end the ramp 122 pixels further back than with the course's bar,
against the DVD's 118. `SR_RAMP_RATE` reads the table faster (1 in the
core, 40 in `tb_speedrace`). What on Speed Race's board makes this ramp
is still not known.

**The picture-in-picture frames** (1-11, 1:59.0-1:59.3): the game picture
is an inset that slides and grows across the title card (mean frame
difference inside it 3.5-6.1 levels), so no speed can be read from them.
No R car is on the road in frames 1-8; one enters at the top in frame 9
(column about 380). From frame 12 the picture is full screen, and that
car moves +6, +9, +4 capture pixels against the course's 16.9, 27.5,
9.05: 0.33-0.36 of it, as in the rest of the clip.

**The core** (simulation of `wheels_game` with `speedrace = 1`,
`speed_pot` Default, pedal down, `SR_HALF_FRAMES` = 3 to keep it short;
the frame-to-frame step of sheet 2's /LOAD (J9.12) and sheet 4's LOAD
(H11.12) on line 100):

| Bar (`sr_n`) | Course | R cars on screen | Course - R car |
|---|---|---|---|
| 0 (stopped) | 0 | -5 | 5 |
| 4 (half) | +3 | -2 | 5 |
| 8 (full) | **+7** | **+2** | 5 |

**The differences:**

| | DVD | Core | |
|---|---|---|---|
| R cars' own road speed | 5.0 | 5 | the same |
| Top speed (course) | 7.96 (7.8-8.0) | **7** | the core is one pixel a frame slow: the bar is 8 lines (`tb_speedrace` counts A4.12 low on 8 lines), but a bar of n lines moves the course n - 1 pixels a frame (4 lines: 3; 8 lines: 7) and the R cars n - 6. *Corrected the same day:* the first version of this note blamed a 7-line bar; the testbench's count shows 8. Why one bar line does not move the course is not traced |
| Closing on the R cars at top speed | **+2.9-3.0** | **+2** | the core is 1.5 times slower: an R car takes 3.1 s from the top to the player, against 2.1 s |
| Half speed after moving off | 2.8-5.3, rising (the course) | 3 for 27 frames | |
| R cars while moving off | climb, -4.9 rising to +3.0 over about 1.4 s | -2 for 27 frames, then +2 | the core's R cars pull away for 0.45 s, then close at 2 |
| Standing | -4.95 | -5 | the same |

So the core's R cars have the right speed; the player's car is too slow
by one pixel a frame at the top, which takes a third off the rate at
which the player reaches them.

**Fixed, 23 November 2026**: the bars are
one line longer than the speed in pixels. The top is 9 lines (8 pixels a
frame, R cars down at 3), the half 5 lines (4 pixels a frame; the DVD's
half speed averaged 3.7, "Top speed"). The knob's tops are 3, 4, 6, 7,
8, 10 and 13 lines for 2, 3, 5, 6, 7, 9 and 12 pixels a frame, with the
half (pixels / 2 rounded down, + 1 line) first. `tb_speedrace` now
checks the profile 5 / 9 / 5 / 0 and that at the top the course moves 8
pixels a frame (never more) and the R cars 3.

The slower R-car ramp while moving off is the second, smaller
difference; see "The R cars' ramp from the DVD".

## R cars that stop

On the MiSTer (build of 11 December 2026) the enemy cars of Speed Race stood
still for a couple of frames at steady speed; Wheels looked fine. The cause:

- **In simulation** (Verilator, 1 500 frames of a Speed Race game, the pedal floored): at
  steady top speed the R cars step +3 pixels a frame, but about every
  152 frames (2.5 s) every R car on the screen steps +2, +1, +1, +1 and
  then +3 again: 7 pixels lost in 4 frames.
- **On the DVD:** none. Every R car tracked through 44 s at steady speed
  (1:59-2:54, 1 325 video frames, 65 tracks) keeps 0.379 of the course's
  step (3/8); the largest drop over any 4 video frames is 3 capture
  pixels, against about 8 expected (per-frame noise 0.4).
- **Why:** sheet 4's R car counter loads once a line; the R cars sit
  where on the line it loads, and each load's period is 456 - 2 E5b - TR
  clocks (the trace). E5b (frame latch, set by /V RST, cleared by 1V and
  2V) is high on the first three lines of a frame and TR is low on the
  bar's lines, so in every frame the load point goes back 3 pixels (lines
  0-2) and then forward 6 (lines 3-8). It drifts along the line 3 pixels
  a frame; when its back-and-forth straddles a line boundary, one line
  is loaded twice and another not at all (lines 1 and 7 in the log), and
  the step drops by 2 for as long as it straddles. The same happens with
  Wheels' own TH in place of the stand-in bar, so the Wheels board as
  traced does it too, at its own speeds.
- **The scan:** E5b re-read on `wheels-sch-p04.png` crop
  (1000,1580,1600,1920) and its inputs (780,600,1300,1900): J (8) at +5,
  K (11) at ground, the clock (9) from the third of the verticals labelled
  1(V), 2(V) and V RST (*uncertain:* the overbar of /V RST is not legible
  at 300 dpi, (800,680,900,760)), CLR (10) from L3c, a 7400 on 1(V) and
  2(V); Q (5) to F5's B input and test point 68 ("LO and pulsing"). As
  traced. The DVD's speeds agree with it: 9 TR-low lines less 2 x 3 E5b
  lines is +3 at the top, 1 - 6 = -5 standing.
- **The core since 11 December 2026 (NOT ORIGINAL CIRCUITRY):** in Speed
  Race the game top drives sheet 4's TR and E5b (E5b through its clock
  and clear inputs) so that the R cars' step s = max(sr_nr, 1) - 6 is
  made of |s| lines from the V RST line, each +1 (TR low) or, for a
  negative s, -1 (TR low, E5b high). The load point then only moves one
  way, and a line-boundary crossing costs one pixel in one frame. The
  same 1 500-frame run: 547 steady steps of +3, 2 of +2, none of +1 or
  less. Wheels keeps the board's wiring.

## Speed Race's score (video, 11 December 2026)

A phone video of a restored cabinet (South Australia, April
2022; 1080 x 1920, 29.94 fps, 29 s) shows the panel. Read frame by frame:

- The 2nd PLAYER score, close-up from 16.6 s: 213 to 221 in 33 frames,
  one point exactly every 4 frames; from 19.0 s, 222 to 232, again every
  4 frames. 213 to 232 is 19 points in 2.53 s: **7.50 points a second**,
  one point per 8.0 game frames (60.05 Hz).
- The wide shots, 0-8 s, every 0.5 s: 84, 88, 92, 96, 99, 103, ...,
  114, 118, 122, 126: 4 points per 0.5 s, the same rate, steady for 5.5 s
  (no step that would come from passing a car).
- The 1st PLAYER score is 355 throughout (the earlier game).

The game is not in view, so the speed is not known; a steady climb for
seconds is most likely the top speed, 8 pixels a frame ("Top speed"), so
one point per 8 frames is one point per 64 pixels of course. The manual
(p. 4) says passing the other cars scores; the video shows a steady climb
instead. *Unresolved:* whether the real board scores by distance, by
time while moving, or by speed, and whether passing adds anything.

Wheels' score oscillator (sheet 6) follows RPM: at Speed Race's top in
low gear about 5 points a second, 13.3 with HI SHFT forced high (the
10 December 2026 stand-in `SR_SCORE_HI`, never committed, replaced by
this). **The core since 11 December 2026 (`SR_SCORE_DIST`, NOT ORIGINAL
CIRCUITRY):** in Speed Race sheet 7's score counter counts one point per
64 pixels the course moves (`SR_SCORE_PX`; sheet 2's bar lines less one,
each frame),
in a game only (TRIPP gates it, as it gates GTSCR). At the top that is
7.5 points a second; at the half speed after moving off, half that. A
70 s game at the top with no crash makes about 520 points, so the
extension at 400 can be reached. `tests/tb_srscore.v` checks it.

## The R cars' sideways steps (DVD, 24 November 2026)

On the MiSTer some R cars moved jerkily, which recordings of the real game
do not show. Measured from the DVD capture (1:59-2:54, 1 650 video frames)
and from 900-frame
simulations of the core (Speed Race and Wheels, coin, start and the
pedal floored; Verilator).

**What an R car does sideways** (sheet 3, `docs/SHEET_03_LOGIC.md`): one
line a frame, or a stand, frame by frame. Car 3 steps every frame. Cars
1 and 2 step in the frames where C8 passes a high frame-counter line,
chosen by the time bits W V: D2 (every other frame), D3 (3 frames in 4)
and, for car 2 with W V = 0 1, the input printed only "D".

**The DVD.** R cars were found and linked as in "The R cars' speed
against the player's"; across the road one line is 1.54 capture pixels
(380 pixels for 246 lines). The capture's frames hold 1, 2 or 3 game
frames (the course's step tells which). In the 472 windows of four
2-game-frame steps in a row, the R cars move:

| Lines a frame | Windows | Step pattern |
|---|---|---|
| 1 | 155 | 2 lines every 2 frames |
| 3/4 | 153 | 2, 1, 2, 1 (or 1.5 each, blurred) |
| 1/2 | 96 | 1, 1, 1, 1 in all 96 |
| 1/4 | 37 | 1, 0, 1, 0 or 0.5 each |
| 0 | 31 | standing |

So the real R cars always step evenly. Not one window shows 2, 2, 0, 0
(or 1, 2, 1, 0): no car steps 4 frames and stands 4. And a rate of 1/4
is common (several whole tracks at 0.23-0.27).

**The core, with D = D4 (as it was).** C4's QC has a period of 8
frames, so car 2 with W V = 0 1 stepped `+1 +1 +1 +1 +0 +0 +0 +0` (seen
in the Speed Race run from frame 245 and 493): the jerk. The other
modes were even (every frame, D2, D3), and no car ever stepped 1 frame
in 4.

**The fix.** Sheet 3's D is
joined to sheet 4's D1 (= not D3, high one frame in four). Car 2 then
steps 1 frame in 4, evenly, as the DVD's 1/4 cars, and the core's four
rates are the DVD's four: 1, 3/4, 1/2, 1/4. The label is one glyph
(crop (960,820,1160,920) of `wheels-sch-p03.png`), so this is settled
on behaviour, not read. It changes Wheels too: the circuit is the
board's.

**The wiring checked.** The
glyph shows no digit, even at 8x (crop (990,820,1110,880)). But sheet 4
draws four frame lines, D1-D4: D2 and D3 are read on sheet 3 and D4 on
sheet 6, while D1 (E4.6, label at (1490,635,1540,652) of
`wheels-sch-p04.png`) is drawn going out with no reader on any sheet,
and sheet 3's D comes in with no driver (`docs/NETS.md`). So D is D1:
the join is settled and the D4 alternative (`RCARV_D`) is removed.

**Checked in simulation** (windows of 8 frames in which a tracked car
steps at most one line a frame): before the fix, Speed Race, 620 frames,
1 115 windows, 15 of them 4 on and 4 off, none with 2 steps (1 in 4).
After it, 900 frames: Speed Race 1 826 windows and Wheels 2 071, none 4 on
and 4 off, and 107 and 229 with 2 steps.
