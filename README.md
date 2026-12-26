# Respawn

A compact 2D action-puzzle platformer built with **Godot 4.8** and **GDScript**, where every death records your previous attempt and spawns a translucent **echo** that replays it—letting you cooperate with your past selves to solve switches, timed relays, and traversal hazards.

> **Status**: Playable Chamber 01 prototype styled in **Option A1: Crisp Cel-Shaded Vector Lab** (selected on the [**PlanVisual board**](https://planitvisually.com/b/respawn) — see [`docs/design-decisions.md`](docs/design-decisions.md)), with verified automated unit tests and a full headless physics E2E smoke test.

## Public Links

- **Landing Page (GitHub Pages)**: https://patatatat.github.io/Respawn/
- **PlanVisual Design Board**: https://planitvisually.com/b/respawn
- **Source Repository**: https://github.com/Patatatat/Respawn
- **Project Brief**: [`Respawn.md`](Respawn.md)

## Features

- **Fixed-Tick Deterministic Recording & Playback** — Captures quantized player inputs and semantic events at `60 Hz` with integer coyote-time and jump-buffer counters (`scripts/player/character_motor.gd`, `scripts/recording/`).
- **Cooperative Multi-Echo System** — Supports up to 3 overlapping echoes (`E1`, `E2`, `E3`) passing cleanly through the live player and each other. Echoes never recursively record new echoes.
- **Interactive Mechanisms** — `PressurePlate`, timed `RelaySwitch` (reacts to live player **and** echo `interact` inputs), powered `Gate`, live-player-only `Hazard`, and power-gated `ExitPortal`.
- **Drift Detection & Safe Divergence** — Measures per-tick positional drift (`> 24px` triggers `DESYNC` visual warning and signal). Completed echoes leave the `switch_activator` group so rooms cannot soft-lock.
- **Accessible UI & Original Procedural Audio** — Dismissible tutorial (`H`), debug telemetry overlay (`F3`), keyboard-navigable pause/completion menus with visible focus highlights, Reduced Motion toggle, and runtime-generated 16-bit PCM SFX (`scripts/audio/sfx_manager.gd`) with mute support.
- **Zero Telemetry & Zero Paid Dependencies** — Runs completely offline with only open-source Godot 4.

## Controls

| Action | Keys |
| --- | --- |
| Move Left / Right | `A` / `D` or `←` / `→` |
| Jump | `Space`, `W`, or `↑` |
| Interact (Relay Switch) | `E`, `F`, or `Enter` |
| Sacrifice (Die & Record Echo) | `K` or `Backspace` |
| Restart Attempt (Keep Echoes) | `R` |
| Clear All Echoes (Fresh Room) | `C` |
| Toggle Tutorial Panel | `H` |
| Toggle Debug Telemetry | `F3` |
| Pause Menu | `Esc` |

## Requirements & Running Locally

- **Engine**: Godot **4.8.stable** (`GL Compatibility` renderer) — free and open source (MIT).
- No external packages, plugins, API keys, or paid services required.

### Open and Play

1. Install [Godot 4.8](https://godotengine.org/download/).
2. Clone this repository and open `project.godot` in Godot 4.8.
3. Press **F5** (or run from the CLI):
   ```bash
   godot --path .
   ```

### Run Automated Tests

```bash
# Import resources and register global script classes
godot --headless --path . --import --quit

# Pure unit tests (InputFrame, RunRecording validation, EchoPlayback, CharacterMotor determinism)
godot --headless --path . --script res://tests/run_unit_tests.gd

# Full real-physics headless E2E playthrough (3 cooperative attempts solving Level 01)
godot --headless --path . --fixed-fps 60 res://tests/e2e_smoke_test.tscn
```

Latest verified results (Godot `4.8.stable.official.6b1d9928d`):
- Unit tests: **122 passed, 0 failed**
- Headless E2E smoke test: **30 passed, 0 failed**

## Project Structure

```text
Respawn/
├── project.godot
├── LICENSE
├── Respawn.md
├── assets/
│   ├── sprites/         # Option A1 runner & holographic echo SVGs (idle/run/jump)
│   ├── tilesets/        # Ceramic wall tile, caution beam, plates, relays, spikes, portal SVGs
│   └── ui/              # Split-R logo and flat industrial HUD icon SVGs
├── scenes/
│   ├── main/            # App shell wiring level, audio, HUD, and menus
│   ├── player/          # Live player scene
│   ├── echoes/          # Holographic echo actor scene
│   ├── levels/          # Chamber 01 graybox puzzle level
│   ├── interactables/   # PressurePlate, RelaySwitch, Gate, Hazard, ExitPortal
│   └── ui/              # HUD, PauseMenu, LevelCompleteOverlay
├── scripts/
│   ├── player/          # CharacterMotor + Player
│   ├── recording/       # InputFrame, RunRecording, ActionRecorder
│   ├── echoes/          # EchoPlayback + Echo
│   ├── interactables/   # Switch/gate/hazard/exit logic
│   ├── levels/          # LevelController + graybox backdrop renderer
│   ├── audio/           # Procedural SfxManager
│   ├── ui/              # HUD, PauseMenu, LevelCompleteOverlay scripts
│   └── main/            # Main scene controller
├── tests/               # Unit tests & real-physics E2E smoke test
├── docs/                # Design proposals, architecture notes, manual test plan
└── site/                # Static GitHub Pages landing page
```

## Milestone Status

- [x] **M1**: Repository initialized, Godot 4.8 project skeleton, MIT license, design proposals documented.
- [x] **M2**: Shared deterministic `CharacterMotor` and live `Player` scene.
- [x] **M3**: Fixed-tick `ActionRecorder`, validated `RunRecording` / `InputFrame` model, and `EchoPlayback` / `Echo`.
- [x] **M4**: Interactive mechanisms and solvable cooperative graybox Chamber 01.
- [x] **M5**: Multi-echo flow, procedural SFX, accessible HUD, tutorial, pause menu, and completion modal.
- [x] **M6**: Automated unit tests (122/122), real-physics headless E2E test (30/30), and documentation.
- [x] **M6B**: Finalized **Option A1 (Crisp Cel-Shaded Vector Lab)** on PlanVisual, created 23 original MIT-licensed SVG assets, integrated visuals across Chamber 01 and HUD without altering deterministic physics, and refreshed the GitHub Pages landing page with the approved concept sheet.
- [x] **M7**: Static GitHub Pages landing page and GitHub Actions deployment workflow.
- [ ] **Next Recommended Milestone**: Chamber 02+ puzzle progression building on the verified Option A1 asset kit, and evaluating verified Windows/Linux desktop exports (plus optional Godot web export testing).

## Known Limitations & Honest Notes

- **Art Direction / PlanVisual**: **Option A1 — Crisp Cel-Shaded Vector Lab** is finalized on the [PlanVisual board](https://planitvisually.com/b/respawn) (`done_a1_cel_vector`), with all explored alternatives preserved on the board and documented in [`docs/design-decisions.md`](docs/design-decisions.md).
- **No Binary Releases Yet**: Downloadable Windows/Linux builds and GitHub Releases are intentionally deferred until exported and verified on their target platforms.
- **Web Export Not Yet Verified**: The project uses the `GL Compatibility` renderer to stay web-export friendly, but a Godot HTML5/WASM export has not yet been tested on GitHub Pages.
- **Single MVP Chamber**: Only Chamber 01 is implemented to validate the core echo mechanic first.
- **Cross-Platform Determinism**: Exact replay holds under the same fixed-tick Godot simulation, but physics drift is possible if world state changes or across different engine builds/CPUs.

## Dependencies & License Summary

| Component | License | Notes |
| --- | --- | --- |
| Respawn source code & procedural audio | MIT | Original work (`LICENSE`) |
| Option A1 vector SVGs (`assets/`) & concept sheet | MIT | Original cel-shaded vector assets matching approved PlanVisual style sheet |
| Godot Engine 4.8 | MIT | Runtime/editor dependency (not vendored) |
| GitHub Pages landing page (`site/`) | MIT | Vanilla HTML/CSS/JS, zero external dependencies |

No ripped/unlicensed third-party sprites, fonts, audio clips, analytics, or paid APIs are bundled.

## Contributing

Contributions and playtest feedback are welcome via GitHub issues and pull requests. Please run both automated test commands above before submitting changes, and avoid committing `.godot/`, exports, or personal environment files.
