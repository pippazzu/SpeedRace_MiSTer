# Speed Race (Taito, 1974) and Wheels (Midway, 1975) for MiSTer

MiSTer FPGA core for Taito's Speed Race (1974) and Midway's Wheels (1975), based on the TTL schematics.

## Differences
Wheels is a heavily modified licensed version of Speed Race. Midway added analog acceleration, shifter, on-screen score and timer, and a higher difficulty. Unlike Speed Race, Wheels' green overlay covers the entire screen.

## Implementation
- **Wheels** is the board as drawn, all eleven sheets. Where the scans are cut off or unreadable, the join is a parameter, listed in [docs/GAME_TOP.md](docs/GAME_TOP.md).
- **Speed Race** is the basis of the Wheels board. No Speed Race schematic was available, so the differences are stand-ins, not original circuitry, measured from recordings, photos and the service manual: [docs/SPEED_RACE.md](docs/SPEED_RACE.md).

The games have no CPU, no ROM and no PROM: the whole board is TTL logic plus analog speed and sound circuits, and the cars are diode matrices drawn on the schematics.

## Speed Race overlay

The score, timer, 2 player and CHAMPION (harder) mode selectors are lamps in the original cabinet. They can be turned off in the menu.

## Sound

The motor tone and the crash noise are analog on the board. Each is modelled from the schematic, checked against a SPICE simulation, and runs live on the FPGA in fixed-point arithmetic, bit for bit the same as its Python model.

## Controls

| Cabinet | MiSTer |
|---|---|
| Steering wheel | D-pad, mouse or spinner; paddle; or left analog stick (OSD "Steering") |
| Accelerator | A, right trigger, right stick up, or left mouse button |
| Shifter (Wheels) / CHAMPION (Speed Race) | B or right mouse button |
| Coin | Select |
| Start / NEXT PLAY | Start |

## Settings

- **Steering, Sensitivity, Analog gain, Analog dead zone, Steering direction:** how the inputs turn the wheel.
- **Gear button** (Wheels): toggle, or high only while held. **Gear display** shows HI or LO on the screen, a display aid.
- **Picture:** Green (default) follows a photo of a real Wheels cabinet; in Speed Race only the sides are green, as the cabinet's overlays. Grey is the board's own black and white.
- **Levels and Brightness:** Lifted (default) keeps the dim greys visible; Linear passes the board's levels as they are. Brightness lowers the whole picture for CRTs.
- **Orientation:** CW (default) is the cabinet's. CCW turns the picture 180 degrees, one frame late.
- **HDMI rotation and scaling:** upright by default; Integer scaling gives every pixel the same size.
- **Speed adjust, Game time, Extended play, Coins per play, Plays per coin:** the operator's pots, switch and jumpers on the board. Game time defaults to 70 seconds.



## Documentation

- [docs/GAME_TOP.md](docs/GAME_TOP.md): how the sheets are joined, and every join the drawing does not settle.
- [docs/SPEED_RACE.md](docs/SPEED_RACE.md): what is known about Speed Race and how it was measured.
- `docs/SHEET_NN_LOGIC.md`: what each sheet does.
- `docs/trace/`: the pin-level traces and netlists of every sheet. The schematics themselves are not included.
- [docs/NET_NAMES.md](docs/NET_NAMES.md), [docs/TIMING.md](docs/TIMING.md), [docs/TESTING.md](docs/TESTING.md): wire names, clocking, tests.

## Building

Template_MiSTer, Quartus 17.0: `bash scripts/build_mister_windows.sh` in Git Bash. It compiles and checks timing. Tests: `python scripts/run_tests.py` and `python scripts/lint.py`.

Uses Template_MiSTer by Sorgelig. This core is licensed under GPLv3.

Vibecoded.
