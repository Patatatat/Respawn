# Respawn — Design Decisions & Visual Direction Proposals

## Status

- **Selected & Implemented Art Direction**: **Option A1 — Crisp Cel-Shaded Vector Lab** *(under Option A: Bright Sci-Fi Calibration Facility; confirmed by user)*
- **PlanVisual Integration**: **Finalized** (`done_a1_cel_vector`, `seq: 78`) — Board preserved with all explored alternatives: https://planitvisually.com/b/respawn
- **Current Build Visuals**: Original MIT-licensed Option A1 cel-shaded vector SVGs integrated across Chamber 01, player, echoes, interactables, HUD, menus, and the GitHub Pages landing page (zero physics/hitbox changes)

---

## PlanVisual Board

- **Board URL**: https://planitvisually.com/b/respawn
- **Board ID**: `respawn`
- **Top-Level Decision Key**: `art_direction` — **Option A (`opt_scifi_lab`) selected by user**
  - `opt_scifi_lab` + `img_scifi_lab` — Option A: Bright Sci-Fi Calibration Facility *(selected base direction)*
  - `opt_chronos_vault` + `img_chronos_vault` — Option B: Ruined Chronos Simulation Vault *(preserved alternative)*
  - `opt_neon_wireframe` + `img_neon_wireframe` — Option C: Minimalist High-Contrast Neon Wireframe *(preserved alternative)*
- **Active Sub-Decision Key (`scifi_style_pass`, under `opt_scifi_lab`)** — **Finalized (`done_a1_cel_vector`, `seq: 78`) — Option A1 confirmed by user**:
  - `opt_a1_cel_vector` + `img_a1_cel_vector` — Option A1: Crisp Cel-Shaded Vector Lab *(selected & implemented)*
  - `opt_a2_pixel_art` + `img_a2_pixel_art` — Option A2: High-Craft 32px Sci-Fi Pixel Art *(preserved alternative)*
  - `opt_a3_painted_lit` + `img_a3_painted_lit` — Option A3: Soft-Shaded Frosted Glass & Bloom Lab *(preserved alternative)*

All rejected and alternative directions (`B`, `C`, `A2`, `A3`) remain preserved on the PlanVisual board alongside the final `done_a1_cel_vector` summary card.

---

## Option A Rendering-Style Sub-Options (Active Decision: `scifi_style_pass`)

All three variants build directly on **Option A — Bright Sci-Fi Calibration Facility** (`#e2e8f0` ceramic panels, cobalt glass conduits `#0284c7`, amber caution stripes `#f59e0b`, emerald exits `#10b981`, red-orange plasma hazards, dark articulated runner with cyan visor, and distinct per-slot holographic echoes).

### Option A1 — Crisp Cel-Shaded Vector Lab *(Recommended)*
- **Visual Treatment**: Razor-clean flat/cel-shaded vector shapes with crisp outlines, modular beveled panels, and instant silhouette separation at any resolution.
- **Echoes & HUD**: Solid charcoal live runner vs. translucent scanline holographic echoes (`E1` cyan, `E2` violet), crisp monospaced/flat HUD iconography (`REC`, `E1`, `E2`, plate/relay/hazard glyphs), and bold split-`R` geometric logo mark.
- **Production Fit**: Scales cleanly across 720p/1080p/4K with low GPU overhead in Godot 4.8 GL Compatibility.

### Option A2 — High-Craft 32px Sci-Fi Pixel Art
- **Visual Treatment**: Crisp 32×32 modular ceramic lab tileset with hand-placed dithering, recessed conduits, glowing barrier pillars, and subtle blueprint framing.
- **Echoes & HUD**: 4× zoom pixel-art runner and `E1`/`E2` echo sprites, retro-modern pixel HUD tiles (`REC` timer, `E1`/`E2` slots, switch, spikes, conduit, wall), and crisp split-`R` pixel badge. *(Note: the concept sheet's bottom-right `PORTAL` icon slot depicts a green pixel key, while the gameplay slice shows the full emerald EXIT portal.)*
- **Production Fit**: High charm and crisp integer-scaled clarity; requires tight pixel-grid discipline across animations and UI.

### Option A3 — Soft-Shaded Frosted Glass & Bloom Lab
- **Visual Treatment**: Softly shaded ceramic architecture with frosted-glass depth layers, ambient volumetric light shafts, gentle bloom around conduits/exits, and rich atmospheric separation.
- **Echoes & HUD**: Grounded softly lit runner with diffused rim lighting vs. luminous holographic echoes (`E1` cyan, `E2` violet) and frosted-glass HUD panels.
- **Production Fit**: Polished modern indie look; needs careful bloom/glow tuning to keep GL Compatibility performance fast and respect Reduced Motion / contrast needs.

---

## Initial Visual Directions (Base Choice Recorded)

These three directions are intentionally distinct in tone, palette, silhouette, and rendering style. Preserving all options here ensures rejected paths remain documented alongside the final choice.

### Option A — Bright Sci-Fi Calibration Facility
- **Mood & Palette**: Clean off-white ceramic panels (`#e2e8f0`), warm concrete trim, cobalt glass conduits (`#0284c7`), amber caution stripes (`#f59e0b`), and emerald exit lights (`#10b981`). Inspired by optimistic test-chamber readability without copying any franchise.
- **Player Silhouette**: Compact articulated test-rig runner with rounded helmet, high-visibility charcoal suit, and glowing cyan visor bar.
- **Echo / Ghost Treatment**: Crisp holographic projection in distinct per-slot hues (Teal `E1`, Violet `E2`, Gold `E3`) with subtle scanlines, dotted perimeter trail, and floating numeric slot badge.
- **Environment & Hazards**: Modular beveled chamber tiles with recessed wire channels that physically light up when pressure plates or relays activate. Hazards read as bright red-orange plasma teeth/emitters.
- **UI Icons & Logo**: Rounded industrial glyphs, crisp monospaced tick timer, bold geometric wordmark featuring a split/echoing `R`.

### Option B — Ruined Chronos Simulation Vault
- **Mood & Palette**: Deep moss-slate stone (`#1e293b` / `#2c3e35`), oxidized brass machinery (`#b45309`), dusty sunlight shafts, pale parchment highlights (`#fef3c7`), and ethereal aqua chrono-glass (`#2dd4bf`). Mysterious and atmospheric.
- **Player Silhouette**: Cloaked wanderer wearing a brass lantern core and trailing scarf that visually telegraphs jump arc and horizontal momentum.
- **Echo / Ghost Treatment**: Translucent memory spirits with soft lantern rings, drifting dust motes (disabled under Reduced Motion), and roman-numeral sigils (`I`, `II`, `III`).
- **Environment & Hazards**: Weathered masonry tiles with engraved runes, copper pressure tiles that depress mechanically, sliding stone-and-brass portcullises, and crimson rift thorns for hazards.
- **UI Icons & Logo**: Etched clockwork emblems, warm serif-inspired title paired with clean readable sans-serif HUD numerals, and a circular ouroboros-arrow logo mark.

### Option C — Minimalist High-Contrast Neon Wireframe
- **Mood & Palette**: Deep obsidian-navy void (`#090d16`), sharp electric cyan/magenta/lime vector accents (`#22d3ee`, `#f43f5e`, `#a3e635`), crisp stark white live actor (`#f8fafc`), and maximum accessibility contrast.
- **Player Silhouette**: Razor-sharp geometric capsule/diamond rig with directional chevron visor and minimal kinetic squash-and-stretch.
- **Echo / Ghost Treatment**: Hollow double-stroked vector outlines (`E1` cyan, `E2` violet, `E3` amber) with dashed timeline ring and radial replay progress arc.
- **Environment & Hazards**: Flat grid-aligned architectural blocks with bright glowing edge highlights on contact surfaces and jagged pulsing red saw-wave triangles for hazards.
- **UI Icons & Logo**: Pure 2px stroke monoline icons, terminal-grade HUD layout, and a stacked echoing typographic logo (`RESPAWN` offset in three fading layers).

---

## Asset Inventory & License Policy

All visual assets below are original works crafted to match the approved **PlanVisual Option A1 (Crisp Cel-Shaded Vector Lab)** style sheet and licensed under the repository **MIT License** (`LICENSE`). No copyrighted, ripped, or unlicensed third-party assets are included anywhere in the repository.

| Folder / File | Count & Format | Origin & Purpose | License |
| --- | --- | --- | --- |
| `assets/sprites/runner_{idle,run_1,run_2,jump}.svg` | 4 SVGs (`64×96`) | Articulated charcoal test-rig runner with glowing cyan visor & bold `#0f172a` ink outline | MIT |
| `assets/sprites/echo_{idle,run_1,run_2,jump}.svg` | 4 SVGs (`64×96`) | Translucent scanline holographic silhouettes tinted per slot (`E1` teal, `E2` violet, `E3` amber; `DESYNC` gold) | MIT |
| `assets/tilesets/ceramic_wall_tile.svg` | 1 SVG (`64×64`) | Modular off-white ceramic chamber wall panel with bevels & corner bolts | MIT |
| `assets/tilesets/platform_beam.svg` | 1 SVG (`128×24`) | Beveled ceramic-steel platform slab with amber/charcoal caution stripe lip | MIT |
| `assets/tilesets/pressure_plate_{idle,active}.svg` | 2 SVGs (`96×28`) | Tintable steel floor pressure plates with dual down-chevron stencil | MIT |
| `assets/tilesets/relay_console_{idle,active}.svg` | 2 SVGs (`64×72`) | Twin-prong relay console (amber standby vs. emerald active broadcast) | MIT |
| `assets/tilesets/hazard_plasma_spikes.svg` | 1 SVG (`112×32`) | Armored trench housing with 4 cel-shaded red-orange plasma teeth | MIT |
| `assets/tilesets/exit_portal_{locked,open}.svg` | 2 SVGs (`80×104`) | Calibration doorway arch (ribbed blast shutter vs. concentric emerald vortex) | MIT |
| `assets/ui/logo_respawn.svg` | 1 SVG (`64×64`) | Bold geometric split-`R` emblem (also used as `project.godot` icon & `site/assets/logo.svg`) | MIT |
| `assets/ui/icon_{rec,plate,relay,hazard,exit}.svg` | 5 SVGs (`32×32`) | Flat industrial bold-inked HUD icons | MIT |
| `site/assets/concept-a1.jpg` | 1 JPEG (`960×540`) | Approved PlanVisual Option A1 concept sheet for the GitHub Pages landing page | MIT |
| `scripts/audio/sfx_manager.gd` | Procedural PCM | Runtime-synthesized 16-bit PCM SFX with mute support | MIT |
