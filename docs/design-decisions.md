# Respawn — Design Decisions & Visual Direction Proposals

## Status

- **Selected Art Direction**: **Pending User Selection** (do not commit final art assets until chosen)
- **Current Build Visuals**: Clean, clearly marked graybox / procedural placeholder geometry
- **PlanVisual Integration**: **Connected** — Live board ready for your pick and feedback: https://planitvisually.com/b/respawn

---

## PlanVisual Board

- **Board URL**: https://planitvisually.com/b/respawn
- **Board ID**: `respawn`
- **Decision Key**: `art_direction`
- **Options Posted With Concept Mockups**:
  - `opt_scifi_lab` + `img_scifi_lab` — Option A: Bright Sci-Fi Calibration Facility *(recommended)*
  - `opt_chronos_vault` + `img_chronos_vault` — Option B: Ruined Chronos Simulation Vault
  - `opt_neon_wireframe` + `img_neon_wireframe` — Option C: Minimalist High-Contrast Neon Wireframe

No option has been picked on your behalf. Once you select an option or leave notes/drawings on the board, the chosen direction and rationale will be recorded here while keeping rejected alternatives preserved on the PlanVisual board.

---

## Three Proposed Visual Directions (Awaiting User Choice)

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
