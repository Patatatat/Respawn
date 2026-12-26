# Respawn — Determinism & Architecture Notes

## System Separation

Respawn avoids a monolithic player controller by splitting responsibilities across dedicated scenes and scripts:

| Subsystem | Path | Responsibility |
| --- | --- | --- |
| Kinematic Motor | `scripts/player/character_motor.gd` | Shared fixed-tick movement math, integer coyote/jump-buffer counters, axis quantization |
| Live Player | `scripts/player/player.gd` + `scenes/player/player.tscn` | Input polling (plus test injection), semantic signals, solid live-player visual |
| Recording Model | `scripts/recording/input_frame.gd`, `scripts/recording/run_recording.gd` | Immutable-friendly tick snapshots, strict dictionary validation/sanitization |
| Recorder | `scripts/recording/action_recorder.gd` | Live-player-only fixed-tick capture and semantic event logging |
| Echo Playback | `scripts/echoes/echo_playback.gd` | Pure playback state machine, positional drift calculation, desync detection |
| Echo Actor | `scripts/echoes/echo.gd` + `scenes/echoes/echo.tscn` | World-only collision playback actor, holographic slot visuals, no recursive recording |
| Interactables | `scripts/interactables/*.gd` | `PressurePlate`, `RelaySwitch`, `Gate`, `Hazard`, `ExitPortal` |
| Level Controller | `scripts/levels/level_controller.gd` | Deterministic tick ordering, echo lifecycle, power-network sync, restart/clear hygiene |
| Audio | `scripts/audio/sfx_manager.gd` | Runtime procedural 16-bit PCM `AudioStreamWAV` clips (headless-safe) |
| UI Shell | `scripts/ui/*.gd`, `scripts/main/main.gd` | Accessible HUD, tutorial, debug telemetry, keyboard-navigable pause/complete overlays |

## Fixed-Tick Execution Order

Inside `LevelController.step_simulation_tick()` (run at Godot's fixed `60 Hz` physics rate):

1. Step every active `Echo` via `echo.step_tick()`.
2. Capture live `Player` input for the current `room_tick` into `ActionRecorder` alongside pre-step reference position and velocity.
3. Step live `Player` physics via `player.step_with_input(input_data)`.
4. Step `RelaySwitch` countdown timer (integer ticks) and refresh `PressurePlate` occupant checks.
5. Synchronize `GateA`, `GateB`, `ExitPortal`, and live conduit wire visuals.
6. Finalize pending death/respawn cleanly if triggered during the tick, then increment `room_tick`.

## Collision Layer Isolation

| Layer | Name | Collides With | Purpose |
| --- | --- | --- | --- |
| 1 | `World` | — | Walls, floor, platforms, closed gates |
| 2 | `Player` | `World` | Live player only (triggers hazards and exit portal) |
| 3 | `Echo` | `World` | Passes through live player and other echoes; immune to hazards |
| 4 | `Interactables` | `Player`, `Echo` | Pressure plates, relay switch, exit portal |
| 5 | `Hazards` | `Player` | Lethal only to the live player |

## What IS Deterministic

- Fixed simulation timestep (`physics/common/physics_ticks_per_second = 60`).
- Quantized horizontal movement axis (`-1.0`, `0.0`, `+1.0`).
- Integer tick counters for coyote time (`6` ticks), jump buffering (`6` ticks), and relay countdown (`600` ticks = 10s).
- Explicit execution ordering inside `LevelController` (no arbitrary scene-tree node ordering).
- Shared `CharacterMotor` used identically by `Player` and `Echo`.

## What Is NOT Guaranteed Deterministic

- If world geometry or gates change state differently from the original recording (e.g., an earlier echo dies or finishes sooner, closing a gate in front of a later echo), the echo's trajectory **can diverge**.
- Floating-point rounding differences across CPUs or future Godot engine versions may cause minor positional drift over long recordings.
- **Safe divergence behavior**: `EchoPlayback` measures Euclidean drift from the recorded reference position every tick. Drift `> 24px` marks the echo as `DESYNC`, raises `echo_desynced`, highlights the echo in amber (`E1!`), and surfaces exact pixel drift in the `F3` telemetry panel. Echoes never soft-lock the room; completed echoes automatically leave the `switch_activator` group so they cannot hold plates forever.

## Echo Rules

- Only the **live player** is connected to `ActionRecorder`. Echoes cannot recursively spawn new echoes.
- Echo capacity defaults to `max_echoes = 3`. Recording a fourth echo evicts the oldest (`E1`), preserving the two newest echoes plus the new run.
- `R` (Restart Attempt) resets the current attempt, mechanisms, and echo playback cursors while **preserving** recorded echoes.
- `C` (Clear All Echoes) removes all recordings, resets attempt count to `1`, and restores a clean room state.
