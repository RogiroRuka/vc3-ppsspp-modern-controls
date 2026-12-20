# Modern Controls for Valkyria Chronicles 3 Extra Edition (PPSSPP)

CWCheat patches that give **Valkyria Chronicles 3 EXTRA EDITION** (PSP, `ULJM05957`) modern third-person controls in the [PPSSPP](https://www.ppsspp.org/) emulator:

- **Analog right-stick camera** – smooth, speed depends on how far you push the stick (the original camera only turns at one fixed speed with L/R and △/×).
- **True 360° analog movement** – the original snaps the left stick to almost 8 directions and stops the character on every larger direction change.
- **Faster, more responsive character turning** while running.
- **Button camera disabled** – the camera cheat also stops L/R and △/× from moving the camera, so the right stick is the only camera control.

Everything runs inside the emulator: no external tools, no background programs. It works on every platform PPSSPP runs on (Windows, Linux, macOS, Android, Steam Deck …).

## Disclaimer
This Repo was 100% made by Claude I only know the superficial details of how it works. The code is free to be used and distributed however you wish i do not claim any IP over it. There might be issues when you apply it yourself since I am unsure how specific this is to my machine. Enjoy your enhanced playthrough of VC3!

This project contains only cheat codes and tools written for it. It does **not** contain any game data, ISO images or BIOS files. You need your own legally obtained copy of the game.

## Requirements

- PPSSPP (tested with **v1.19.3**)
- Valkyria Chronicles 3 **EXTRA EDITION**, game ID `ULJM05957` (Japanese release; English fan translations keep the same ID)
- A controller with a right analog stick (or map the mouse to the right stick, see below)

The original non-Extra release (`ULJM05781`) is **not** supported – its code is at different addresses.

## Installation

1. Download **`ULJM05957.ini`** from the [latest release](https://github.com/RogiroRuka/vc3-ppsspp-modern-controls/releases/latest) (or take [`cheats/ULJM05957.ini`](cheats/ULJM05957.ini) from the repository) and copy it into your PPSSPP memory stick folder:
   `memstick/PSP/Cheats/ULJM05957.ini`
   (If the file already exists, see [Adding to an existing cheat file](#adding-to-an-existing-cheat-file).)
2. In PPSSPP: **Settings → System → Enable cheats** = on.
3. Map the **right analog stick**: **Settings → Controls → Control mapping**, section *Extended PSP controls* (right analog up/down/left/right), and move your controller's right stick for each direction.
4. Start the game, open **Pause (Esc) → Cheats** and pick the cheats you want. If the game was already running when you copied the file, open the Cheats menu once so PPSSPP reloads it.

### Where is the memstick folder?

| Platform | Default location |
|---|---|
| Windows (portable / zip) | `memstick\` next to `PPSSPPWindows64.exe` |
| Windows (installer) | `Documents\PPSSPP\` |
| Linux | `~/.config/ppsspp/` |
| macOS | `~/Library/Application Support/PPSSPP/` (or `~/.config/ppsspp/`) |
| Android | `PSP/` on your storage (or the folder chosen under *Settings → System → Memory stick folder*) |

If you are unsure: in PPSSPP open **Settings → System**, the memory stick folder is shown there. Create the `Cheats` folder inside `PSP/` if it does not exist yet.

### Adding to an existing cheat file

The file is plain text. Each cheat starts with a `_C` line (`_C1` = enabled, `_C0` = disabled, followed by the name shown in the menu) and is followed by its `_L` code lines:

```
_S ULJM-05957                          <- game ID (only once, at the top)
_G Senjou no Valkyria 3 EXTRA EDITION  <- game name (only once)
_C1 Analog movement (...)              <- cheat 1
_L 0xD03B2A8A 0x00008488               <- its code lines
_L 0x203B2A88 0x24080008
_C0 Faster character turning (x2) ...  <- cheat 2
_L ...
```

If you already have a `ULJM05957.ini` with your own cheats:

1. Open both files in a text editor.
2. From the downloaded file, copy every `_C` line you want **together with all `_L` lines below it**, up to the next `_C` line. Skip the `_S` and `_G` lines.
3. Paste them at the end of your existing file and save.

You can also copy only the cheats you need, e.g. just the 100 % camera level.

### Optional: mouse camera
In the control mapping, assign mouse movement to the right-stick directions. PPSSPP then feeds the mouse into the right stick and the camera cheat uses it like a real stick.

## Cheats

| Cheat | Default | What it does |
|---|---|---|
| Analog movement (360 degrees, no stop when changing direction) | on | Removes the 50 % per-axis dead zone that snapped the stick to the axes, and raises the "stop and turn on the spot" threshold from 60° to 135°. |
| Faster character turning (x2) | off | Character turns toward the stick direction twice as fast. |
| Much faster character turning (x3) | on | Three times as fast. Enable only one of the two turning options. |
| Right-stick camera 50 % … 200 % | 100 % on | Analog camera on the right stick. 100 % = 200°/s turn, 80°/s tilt at full deflection. Also disables the button camera: L/R no longer rotate, △/× no longer tilt in Action Mode; L+R together still recenters the camera behind the unit. **Enable only one level.** |

### Notes
- PPSSPP does not restore patched game code when you untick a cheat. To fully revert a cheat, untick it and restart the game (or load a save state made without it).
- Switching between sensitivity levels works at any time: enable the new one, disable the old one.
- The right-stick camera has a 15 % dead zone, a quadratic response curve (fine control near the center) and 50 ms of smoothing, similar to modern third-person games.
- Aiming mode is unchanged.

## Building / auditing the cheats

The camera cheat is a small MIPS routine. [`tools/build_cheats.ps1`](tools/build_cheats.ps1) contains the assembly source and a tiny assembler and regenerates `cheats/ULJM05957.ini`. You can change the sensitivity levels, base speeds and smoothing there:

```powershell
./tools/build_cheats.ps1 -Sensitivities 50,100,150 -BaseYawDegPerSec 180 -SmoothingSeconds 0.08
```

How everything works (addresses, hooks, memory layout) is documented in [`docs/TECHNICAL.md`](docs/TECHNICAL.md).


## License

Created by **Hafen**. Released into the **public domain** ([The Unlicense](LICENSE)) – no copyright, do whatever you want with it.
