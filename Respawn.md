# Respawn — Antigravity Project Brief

## Product concept (working interpretation)

Build **Respawn**, a small 2D action-puzzle platformer where every death creates an “echo” of the player's previous attempt. Each echo repeats the recorded actions of that run, allowing the player to cooperate with their past selves to solve traversal and combat challenges.

This is a working interpretation based on the title. Keep the defining mechanic—past runs become controllable-by-design echoes—at the center. Do not turn this into a generic platformer or a large roguelike before the echo mechanic is fun and reliable.

## Engine and platform requirements

- Use **Godot 4.x** and **GDScript**. Godot is open source and is the selected engine for this project.
- Target desktop PC first (Windows and Linux at minimum). Keep input mapping platform-neutral.
- Structure the project so a web export can be evaluated later. Do not promise a playable GitHub Pages web build until the Godot web export is tested in the actual deployment environment.
- The GitHub Pages site is required as the public landing page. GitHub Releases can be used for downloadable builds when they exist and have been verified.

## Core gameplay loop

1. The player enters a compact level with a clear objective (reach an exit, activate a set of switches, or defeat a small encounter).
2. The player moves, jumps, interacts, and may fail or die.
3. On death, the game records the previous attempt's player actions as a time-stamped input/action sequence.
4. The player respawns at a safe start point. A ghost/echo replays the previous attempt, including movement and interactions where supported.
5. The player uses the echo as a temporary partner: for example, hold a switch with the echo while the current player crosses a door, distract an enemy, or activate a timed mechanism.
6. Each new death adds another echo up to a controlled limit. Provide a way to restart the room and clear all echoes.
7. Complete the level using a combination of current-player actions and echo recordings.

## MVP scope

Build one polished-feeling graybox level with only enough content to validate the mechanic:

- Responsive 2D character movement, jump, gravity, collision, and restart.
- One small level with platforms, a checkpoint/start point, an exit, and at least two interactive mechanisms.
- Record deterministic player inputs or high-level actions at a fixed simulation tick. Avoid recording raw frame timing that causes echoes to drift unpredictably.
- Replay echo actions deterministically. Make it visually obvious which character is the live player and which are echoes.
- Support at least two overlapping echoes in addition to the live player.
- Make echoes interact with selected puzzle objects in a predictable and documented way.
- Add clear visual feedback when an echo is recorded, replaying, desynchronized, or removed.
- Add a simple pause menu, room restart, and reset-all-echoes action.
- Add a short tutorial prompt explaining the mechanic.
- Keep combat optional and simple in the MVP; prioritize puzzle interactions and replay reliability.

## Technical design requirements

- Use Godot scenes and reusable scripts rather than a monolithic controller.
- Separate player movement, action recording, echo playback, interactables, level state, and UI responsibilities.
- Use a fixed-tick or otherwise deterministic recording/playback approach. Document what is and is not deterministic; do not guarantee perfect replay if physics or collisions can diverge.
- Prefer recording semantic actions and interaction events alongside movement inputs. For example: move left/right, jump pressed, interact pressed, switch activated.
- Echoes should not recursively create new echoes. Only the live player's current run is recorded.
- Define safe behavior when an echo collides differently than the original run: tolerate small positional deviations, expose debugging information, and avoid soft-locking the room.
- Use Godot signals for events such as player death, echo created, echo completed, switch activated, and level completed where appropriate.
- Add automated tests for the recording/playback data model where possible, plus manual test scenarios for physics-driven behavior.

## Visual assets and art direction

Use PlanVisual for three possible art directions and for the main visual assets. The options should meaningfully differ (for example, colorful sci-fi test facility, mysterious abandoned simulation, and minimalist neon puzzle world). Use it to plan the player silhouette, echo/ghost treatment, environment tiles, hazards, UI icons, and a simple logo.

Wait for the user's design selection before committing to a final art direction. Start with graybox geometry and placeholder shapes while the mechanic is being tested. Do not use assets ripped from other games, copyrighted characters, or unlicensed music/sounds. Prefer original generated assets or clearly licensed open-source assets, and document their origin and license.

## Repository and project structure

Create a Godot project with a clean structure, for example:

```text
Respawn/
├── project.godot
├── README.md
├── LICENSE
├── .gitignore
├── assets/
│   ├── sprites/
│   ├── tilesets/
│   ├── audio/
│   ├── fonts/
│   └── ui/
├── scenes/
│   ├── main/
│   ├── player/
│   ├── echoes/
│   ├── levels/
│   └── interactables/
├── scripts/
│   ├── player/
│   ├── echoes/
│   ├── recording/
│   ├── levels/
│   └── ui/
├── tests/
└── docs/
```

Adapt this structure to the real needs of the prototype. Do not create empty folders just to match the diagram.

## Acceptance criteria

- The Godot project opens and runs in the documented Godot 4.x version.
- The player can move, jump, die, and respawn without restarting the application.
- A previous attempt is recorded and replays as an echo.
- At least two echoes can coexist and interact with level mechanisms.
- A complete level can be solved using the echo mechanic.
- Restarting the room clears the intended state and does not leave ghost input/events behind.
- There are no known blocking runtime errors; test results are reported honestly.
- A GitHub repository contains the source project and a verified GitHub Pages landing page.
- A downloadable release is provided only after the build has been exported and tested on its target platform.

## Suggested milestone order

1. Create repository and Godot skeleton; connect PlanVisual and create the design board.
2. Implement player movement and a graybox test room.
3. Implement fixed-tick action recording and a basic echo playback prototype.
4. Add interactive mechanisms and a small solvable puzzle.
5. Add multiple echoes, reset/restart flow, tutorial, and basic polish.
6. Generate/import approved assets, add audio/UI, run tests, and document controls.
7. Create the GitHub Pages landing page, configure deployment, and verify the published site. Export builds only when stable.

## Non-negotiable project requirements

These requirements apply to the entire project, not just the first prototype.

### Open-source stack and cost constraints

- Prefer actively maintained, open-source tools and libraries. Use permissive or otherwise compatible open-source dependencies and record their licenses.
- Do not use paid APIs, paid AI APIs, paid databases, paid hosting, subscription-only services, or services that require a credit card to function.
- Do not add a dependency on a proprietary service merely because it has a free tier. The project must remain usable without a surprise bill or a private API key.
- Do not use Vercel, Netlify, or other paid/credit-card-dependent hosting. The public landing page must be deployed using **GitHub Pages**.
- Keep the implementation static-hosting-compatible wherever possible. If a feature genuinely requires a server, first design a useful local-first/static MVP; document the server-dependent feature as a later optional extension. Do not fake backend functionality.
- Pin or document important dependency versions. Avoid unnecessary dependencies.

### GitHub repository and public landing page

1. Create a Git repository for this project and a corresponding GitHub repository named exactly as the project (use the casing in the title of this brief).
2. The source repository should be public because this project is intended to be openly developed. Before the first push, scan the entire commit and working tree for secrets, credentials, personal information, private URLs, machine-specific paths, and accidentally included private files. Never publish them.
3. Add a suitable `.gitignore`, a useful `README.md`, setup/run instructions, feature list, current status, screenshots, contribution notes, and a dependency/license summary.
4. Add an open-source license such as MIT only after checking that all included dependencies/assets are compatible. If a licensing decision is unclear, stop and ask rather than inventing ownership or licensing rights.
5. Create a polished, responsive **GitHub Pages landing page** in the repository. It must explain the product, show its key features, include screenshots or approved PlanVisual-generated imagery, provide a clear link to the repository, and explain how to run/use the project.
6. Deploy the landing page with GitHub Actions and GitHub Pages. Use only free GitHub-hosted capabilities. Configure the correct base path for a project site (`/<repository-name>/`) so assets and routes do not break.
7. Verify the Actions workflow succeeds and the published Pages URL loads. Do not claim it is live until you have actually verified it. If authentication, repository permissions, or Pages settings prevent deployment, finish the local implementation and report the exact remaining manual steps.
8. Keep source code and website content in the repository. Do not place private user data, local database contents, secrets, or personal screenshots in commits.

### PlanVisual is the required visual-planning and asset-generation workflow

Use **PlanVisual** at https://planitvisually.com/ for the project's visual direction and generated visual assets. This is a required part of the workflow, not an optional inspiration link.

1. First check whether the PlanVisual MCP server is already connected in Antigravity.
2. If it is not connected, add it using Antigravity's documented command:

   ```bash
   agy mcp add --type http planvisual https://planitvisually.com/mcp
   ```

   Alternatively, use Antigravity's MCP Servers settings and add this server URL:
   `https://planitvisually.com/mcp`
3. Complete the browser sign-in/authorization flow only with the user's approval. Never ask the user to paste credentials, access tokens, or private authentication codes into project source files.
4. Create a dedicated PlanVisual board for this project. Ask PlanVisual to produce **three meaningfully different visual directions** for the product (and, where applicable, its logo, interface, mascot, environment, character, or sprite style).
5. Present the options to the user and **wait for the user's selection and feedback before committing to a final visual direction or generating a large asset set**. Do not choose on the user's behalf.
6. Record the chosen direction and important feedback in `docs/design-decisions.md` (or an equivalent project design document). Preserve alternatives and rejected paths in the PlanVisual board rather than silently deleting them.
7. Generate/export only the assets needed for the current milestone. Keep assets in organized project folders, check their format and quality, and document any licensing/usage terms supplied by the tool.
8. If Antigravity cannot connect to PlanVisual, do not pretend it did. Explain the exact connection step that is blocked and ask the user to connect it, then continue with clearly marked placeholders only where necessary.

### Security, privacy, quality, and agent behavior

- Inspect the existing workspace and Git state before creating, modifying, or overwriting anything. Preserve existing user work.
- Work in small milestones: plan, implement, test, review, commit, and report. Do not generate the entire product in one unreviewable pass.
- Do not claim that a feature, test, build, repository, push, release, or deployment succeeded unless you ran and verified it.
- No telemetry, analytics, tracking pixels, or data collection by default. Any optional telemetry must be omitted from the MVP unless explicitly approved.
- Do not collect or publish personal information. Use synthetic sample data only. Never commit `.env` files, tokens, cookies, credentials, private exports, or local user data.
- Validate and sanitize imported files and user input. Handle malformed data safely and explain errors clearly.
- Include accessible keyboard navigation, visible focus states, readable contrast, responsive layouts, and reduced-motion support.
- Include tests for important business logic and at least one end-to-end smoke check for the primary user journey.
- Keep documentation accurate. Record known limitations rather than hiding them.
- At the end of each milestone, report what changed, what was tested, test/build results, the commit hash, deployment status, and the next recommended milestone. Do not move into a major new milestone without user approval.
