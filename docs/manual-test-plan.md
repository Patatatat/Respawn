# Respawn — Manual Test Plan (Physics, Visuals & Accessibility)

Run the project in **Godot 4.8.stable** (`project.godot` → **Run Project** or `F5`).

## 1. Movement & Physics Feel
- [ ] Left/Right movement works smoothly with both `A`/`D` and `Left`/`Right` arrow keys.
- [ ] Jump works with `Space`, `W`, and `Up` arrow keys; releasing jump early produces a shorter hop.
- [ ] Coyote time allows jumping briefly after walking off `StepPlatform` or `MidPlatform`.
- [ ] Player can cleanly walk underneath both `StepPlatform` and `MidPlatform` without snagging.

## 2. Core Echo Loop (Level 01 Playthrough)
- [ ] **Attempt 1**: Stand on `Plate A` (verify `Gate A` opens and teal wire lights up), hold ~5s, then press `K` or walk into the left spikes. Verify `Echo E1` spawns on respawn and death sound plays.
- [ ] **Attempt 2**: Confirm `E1` visually looks translucent with dashed border, `E1` label, and shrinking progress bar. Confirm `E1` passes through the live player and spikes safely while holding `Plate A` open. Jump over left spikes, pass `Gate A`, stand on `Plate B` (verify `Gate B` opens), hold ~4s, then press `K` or touch right spikes. Verify `E2` spawns alongside `E1`.
- [ ] **Attempt 3**: Confirm `E1` and `E2` both replay simultaneously without blocking each other or the player. Jump onto `MidPlatform`, press `E`/`F`/`Enter` near the Relay console (verify 10s countdown and green exit wire lights up), jump over right spikes, cross `Gate B`, and enter the green `Exit Portal`. Verify `CHAMBER 01 COMPLETE` modal displays stats.

## 3. Edge Cases & Reset Hygiene
- [ ] Press `R` mid-attempt: verify player returns to Spawn, `Gate A`/`Gate B`/`Relay` reset cleanly, and existing echoes restart from tick 0 with no ghost inputs.
- [ ] Press `C` mid-attempt: verify all echoes disappear, attempt counter resets to `1`, and plates/gates reset closed.
- [ ] Record 4 attempts (`K` four times): verify oldest echo is evicted cleanly with a toast notice and echo count never exceeds `3`.
- [ ] Toggle `F3`: verify debug telemetry overlay shows live `room_tick`, player pos/vel, plate states, and per-echo drift (`px`).

## 4. Accessibility & Menus
- [ ] Press `H`: tutorial panel toggles cleanly.
- [ ] Press `Esc`: pause menu opens, simulation freezes, `Resume` receives visible focus highlight.
- [ ] Navigate entire Pause Menu using `Tab` / `Up` / `Down` and activate items with `Enter`.
- [ ] Toggle **Reduced Motion: ON**: verify pulsing glows and echo fade animation stop/snap immediately.
- [ ] Toggle **Audio: MUTED**: verify procedural SFX stop cleanly.
- [ ] Verify all HUD text, control hints, and focused buttons maintain high contrast at 1280×720.
