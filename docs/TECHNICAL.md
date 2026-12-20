# Technical notes

All addresses are PSP addresses for `ULJM05957` (Valkyria Chronicles 3 EXTRA EDITION). In CWCheat lines an address is written relative to `0x08800000` (`_L 0x2AAAAAAA` = 32-bit write to `0x08800000 + AAAAAAA`). Every code patch is guarded by a `0xD` condition line that checks the original instruction, so the cheats do nothing if the code is not what they expect.

## Camera

The Action Mode camera lives in a structure (`s0` inside the camera function) with:

| Offset | Type | Meaning |
|---|---|---|
| `+0x594` | int | pitch, `±3640` (≈ ±20°), higher = camera higher |
| `+0x598` | int | yaw, `65536` = 360°, higher = turns left |

The camera update function (around `0x08891E00`) runs 30 times per second. It reads L/R and △/× as digital inputs and adds a fixed step to yaw/pitch, which is why the original camera has only one speed.

### Button camera (disabled by every right-stick camera cheat)
The four stores that apply the button steps are replaced with `nop`:
`0x08891F14`, `0x08892078` (`sw a0, 0x598(s0)`, yaw) and `0x08891FA0`, `0x08892104` (`sw a0, 0x594(s0)`, pitch).
The L+R "recenter" code is not touched.

### Right-stick camera
PPSSPP passes a mapped right stick to the game in otherwise unused bytes of the `SceCtrlData` buffer. In VC3 this buffer is at `0x08D42F28`:

| Address | Meaning |
|---|---|
| `0x08D42F2C` | buttons |
| `0x08D42F30` / `0x08D42F31` | left stick X / Y (`0x80` = center) |
| `0x08D42F32` / `0x08D42F33` | **right stick X / Y** |

Hook: the camera function calls a stick-normalisation routine at `0x08837DD4` from `0x08891F20` and `0x08892084`. Both `jal` instructions are redirected to a code cave at `0x08800100` (unused RAM below the game's load address). The cave:

1. calls the original routine (so the game behaves exactly as before),
2. reads the right stick, converts it to −1..1 (Y inverted so "up" is positive),
3. applies a radial dead zone (0.15) and outer zone (0.05) and a quadratic response curve,
4. scales by the max speed per update and smooths with an exponential filter (`v += (target − v) · α`),
5. accumulates fractional steps, subtracts from yaw, adds to pitch and clamps pitch to `±3640`,
6. restores `v0`, `v1`, `f0` and returns.

Only the first hook (`0x08891F20`) is called in normal Action Mode; the second covers the other camera mode.

Data block at `0x08800400`:

| Offset | Content |
|---|---|
| `+0x00` | max yaw per update (float, game units) |
| `+0x04` | max pitch per update (float) |
| `+0x08` | dead zone |
| `+0x0C` | 1 / (1 − dead zone − outer zone) |
| `+0x10` | smoothing factor α per update |
| `+0x14` / `+0x18` | current velocity X / Y (state) |
| `+0x1C` / `+0x20` | fractional accumulators (state) |
| `+0x28` | 1/127 |
| `+0x2C` | 1.0 |
| `+0x30` / `+0x34` | call counters for hook A / B (diagnostics) |

Speed at 100 %: `200 °/s ÷ 30 updates/s × 65536/360 ≈ 1214` units per update (yaw), `80 °/s → ≈ 485` (pitch).

## Movement

| Patch | Address | Original → new | Effect |
|---|---|---|---|
| Per-axis stick dead zone | `0x08BB2A88` | load of 64 → `li t0, 8` | stick values below half deflection were set to 0, snapping the direction to the axes |
| Axis cut-off | `0x08837E7C`, `0x08837F8C`, `0x08837FB4` | `0.25` → `0.01` (float upper half) | second snap of small axis values |
| Turn-on-the-spot threshold | `0x08930C60`, `0x08930C6C` | `slti 0x2AAB` (60°) → `slti 0x6000` (135°) | character no longer stops on every larger direction change |
| Turning speed | `0x0892C9B8` | float constant of the turn rate (`lui a0, …`, ≈ 1/5 of the remaining angle per frame) → `0x3C34` (x2) / `0x3C87` (x3) | character faces the new direction faster |

## Aim mode (not changed, for reference)

Aim yaw/pitch are ints at `unit + 0xF4` / `unit + 0xF0` (copies at `+0x23C` / `+0x238`). Stick aim speed is a float at `0x08CA5498` (yaw, 0.5°/frame) and `0x08CA54BC` (pitch); D-pad speeds at `0x08CA549C` / `0x08CA54C0`.
