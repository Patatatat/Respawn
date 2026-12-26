# Respawn — Design Decisions & Visual Direction Proposals

## Status

- **Base Art Direction**: **Option A — Bright Sci-Fi Calibration Facility** *(selected by user)*
- **Rendering Style Pass (`scifi_style_pass`)**: **Option A1 — Crisp Cel-Shaded Vector Lab** *(picked by user on PlanVisual board; plan kept open for final confirmation after viewing the newly attached A1 & A2 style sheets before generating production Godot assets)*
- **Current Build Visuals**: Clean, clearly marked graybox / procedural placeholder geometry
- **PlanVisual Integration**: **Connected** — Live board ready for your sub-option pick and feedback: https://planitvisually.com/b/respawn

---

## PlanVisual Board

- **Board URL**: https://planitvisually.com/b/respawn
- **Board ID**: `respawn`
- **Top-Level Decision Key**: `art_direction` — **Option A (`opt_scifi_lab`) selected by user**
  - `opt_scifi_lab` + `img_scifi_lab` — Option A: Bright Sci-Fi Calibration Facility *(selected base direction)*
  - `opt_chronos_vault` + `img_chronos_vault` — Option B: Ruined Chronos Simulation Vault *(preserved alternative)*
  - `opt_neon_wireframe` + `img_neon_wireframe` — Option C: Minimalist High-Contrast Neon Wireframe *(preserved alternative)*
- **Active Sub-Decision Key (`scifi_style_pass`, under `opt_scifi_lab`)** — **Option A1 (`opt_a1_cel_vector`) picked by user — plan kept open awaiting final confirmation**:
  - `opt_a1_cel_vector` + `img_a1_cel_vector` — Option A1: Crisp Cel-Shaded Vector Lab *(picked by user; recommended)*
  - `opt_a2_pixel_art` + `img_a2_pixel_art` — Option A2: High-Craft 32px Sci-Fi Pixel Art *(preserved alternative)*
  - `opt_a3_painted_lit` + `img_a3_painted_lit` — Option A3: Soft-Shaded Frosted Glass & Bloom Lab *(preserved alternative)*

You picked Option A1 on the PlanVisual board (which arrived right before the A1 and A2 style-sheet images finished attaching). The PlanVisual plan remains open so you can review all three attached variant sheets (`img_a1_cel_vector`, `img_a2_pixel_art`, `img_a3_painted_lit`) and confirm before we close the plan and generate production Godot assets.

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

## Asset & Placeholder Policy

- Current MVP uses 100% original procedural graybox geometry drawn via GDScript `_draw()` and procedural 16-bit PCM audio generated at runtime in `scripts/audio/sfx_manager.gd`.
- No copyrighted, ripped, or unlicensed third-party assets are included anywhere in the repository.
- Once an art direction is selected and PlanVisual is connected, generated assets will be placed in organized `assets/` subdirectories with origin and license notes recorded in `README.md`.
