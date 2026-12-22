# quick-game

**Bologna Survivors**: a small 2D survivors-like web game, a birthday present for Daniel's friend
Leo, ready to send on **29 December 2026**. Design, cast and status: `DESIGN.md`. The site and the
repo are public: nicknames and harmless jokes only, never photos. Live build: https://dandiaz-ddt.github.io/quick-game/

## Fixed decisions
- **Godot 4.8**, GDScript only, **static typing everywhere** (untyped declarations are errors in
  `project.godot`). The version is pinned once in `.github/workflows/deploy.yml`
  (`GODOT_VERSION`) and must match the local editor.
- **Compatibility renderer** (the only one that runs on the web).
- **Web export single-threaded** (thread support off, no COOP/COEP headers). `Thread` never runs
  on this build and `WorkerThreadPool` runs on the main thread: don't rely on either.
- **GitHub Pages**, built and deployed by GitHub Actions on every push to `main`. Build output
  is never committed. DNS is on Cloudflare; the custom subdomain lives in exactly one place, the
  repo variable `CUSTOM_DOMAIN` (empty = github.io URL; see `docs/CUSTOM_DOMAIN.md`).
- Single player, no accounts. The only online part is the leaderboard (`server/leaderboard/`, Cloudflare
  Pages + D1); the game must work without it. Its address must never contain a private name. Saves go to `user://` (browser storage) through the
  `SaveSystem` autoload.

## Working with Daniel
- **Do it yourself.** Install, configure, download and fix things yourself. Only ask Daniel
  for browser logins, approving permission prompts and restarts; check for a CLI or API first.
  When a manual step is unavoidable: one short numbered list of what to click/type, grouped so
  he is interrupted as few times as possible, then wait.
- **Ask design questions before building anything visual.** When a choice is easier to judge
  by looking, show 2–3 options (screenshots, mockups) and let him pick.
- **Plan each feature with checkpoints** and wait for his approval before building.
- **Small commits on a branch** (`feature/<name>`); merge to `main` only when he approves,
  because `main` deploys.
- **After each feature**, summarize: what you did, files changed, how he can test it, known
  issues, open questions.
- When his message is long, dictated or rambly, use the **`translate`** skill first.
- Never commit secrets (`.env`, tokens). API keys only as environment variables.

## Commands
| | |
|---|---|
| Run the game | `godot --path .` (or F5 in the editor; open it with `godot -e --path .`) |
| Headless check | `python tools/dev.py check` (import + load every script/scene + model asset rules) |
| Tests (GUT) | `python tools/dev.py test` |
| Model report / fix import | `python tools/dev.py assets` / `python tools/dev.py assets --fix` |
| Web export | `python tools/dev.py export` (to `build/web/`, prints sizes) |
| Serve the web build | `python tools/dev.py serve` → http://localhost:8060 (`.claude/launch.json` "web-build") |
| Redraw art / font / sounds | `python tools/art/make_sprites.py` / `make_font.py` / `make_audio.py` (never edit the PNGs and WAVs by hand) |
| Bot plays whole runs | `godot_console --headless --fixed-fps 60 --path . res://scenes/dev/autopilot.tscn -- runs=1 seed=3` (also `start=` seconds, `level=`, `god=1`, `endless=1` to play on after Daniel, `endless=2` to start there) |
| Pictures of every screen | `godot_console --path . --resolution 648x1092 res://scenes/dev/screenshots.tscn -- folder=<folder> name=phone` (add `only=intros` for the introductions, `only=scores` for leaderboard and endless) |
| Deploy | merge/push to `main`; watch with `gh run watch` |

On Windows use `godot_console` for terminal output (`godot` is the GUI exe); `tools/dev.py`
picks it automatically. Godot MCP and Blender MCP are configured for this project.

**Before every commit:** `python tools/dev.py check` and `python tools/dev.py test` must pass.
CI runs both and does not deploy if either fails.

## Code rules
- **One scene per feature:** `scenes/<area>/<feature>/<feature>.tscn` with its script next to
  it. Scripts that aren't tied to a scene (Resources, helpers) go in `scripts/`; autoloads in
  `autoload/`, and keep them few (`SaveSystem`, `GameState`).
- **Signals up, calls down:** a child emits signals, its parent connects them and calls methods
  on its children. No `get_parent()` chains or reaching across the tree.
- **No god scripts:** a script doing two jobs, or growing past ~300 lines, gets split into child
  scenes or components.
- **No magic numbers:** `@export` vars for anything tunable, `const` for true constants,
  Resources (`.tres`) for shared data (see `scripts/game_settings.gd`).
- Input only through Input Map actions (`move_left/right/up/down`, `jump`, `interact`, `pause`),
  never raw keycodes. Keyboard and gamepad both mapped.
- Web: branch on `OS.has_feature("web")` (no Quit button, fullscreen only from a click).
  Browsers block audio until the first click or key press.
- Tests: GUT, `tests/unit/test_*.gd` and `tests/integration/test_*.gd`. New logic gets tests.

## How a run is built
- `scenes/game/run/run.tscn` owns everything in a run; `RunContext` is handed down to the parts that
  need Leo, the crowd, stats or effects. No global lookups.
- **The crowd is one manager** (`crowd/crowd.gd`) moving up to 200 enemies in one loop with a
  `SpatialGrid`. Enemies are pooled sprites, not physics bodies. Shots and pickups are pooled too.
- **Numbers live in `data/*.tres`** (enemies, friends, cards, waves, bosses), not in scripts.
- Friend and boss attacks are **child nodes** of the friend or boss; a new attack is a new node.
- **Introductions** (`scenes/game/ui/intro/`): `IntroScreen` queues them and pauses the game; every friend and
  boss has a small `IntroAct` scene in `acts/`, picked in their `.tres`. New character = new act.
- **Power-ups** change `RunContext.tempo` or call the guitar (`run/power_ups/`); drop chances are in `pickups.gd`.
- **Minimap** (`ui/minimap/`): paints one small `Image`; a building shows up through `map_icon` in its scene.
- **After Daniel** `summary.won` stays true whatever happens next, and `GameRoot` always shows the party.
- **Leaderboard**: `ScoreProfile` (this phone's best run, in the save file), `LeaderboardClient` (requests), screens in
  `scenes/ui/`. Tests set `service_url = ""` and their own `save_path`; they never go online.
- Pixel art: base size 216x312, `PixelScale` makes the picture fill any window with square pixels.
  Never scale or rotate sprites to odd sizes.

## GodotPrompter
Before building a **new** Godot system (movement, camera, state machine, inventory, dialogue,
save format, UI flow, shader…), load the matching `godot-prompter:*` skill and follow it. This
applies to subagents too, which don't get the plugin's session notes. `godot-prompter:using-godot-prompter`
has the index. Not needed for changes inside a system the project already has, bug fixes,
docs or tooling. Say which pattern you picked and which alternative you rejected before
building; open design questions go to Daniel first (`godot-prompter:godot-grill`).

## Assets and web budgets
Full pipeline and reasoning: `docs/ASSETS.md`.
- 3D models: raw downloads in `art_src/incoming/` (not in git), cleaned with
  `tools/blender/prepare_model.py` (1 unit = 1 m, origin at the feet, front facing −Y in
  Blender / +Z in Godot), `.blend` source in `art_src/<name>/`, `.glb` in `assets/models/<name>/`.
  After adding a model run `python tools/dev.py assets --fix`.
- Per model: one material; triangles 10k–20k hero, 5k–10k NPC, 1k–5k prop, 300–1.5k small
  prop; textures 1024 by default, **2048 hard limit**.
- Whole game: `.pck` ≤ 10 MB gzipped (25 MB hard limit), ≤ 100k triangles on screen
  (shadows count again), ≤ 100 draw calls, one shadow-casting `DirectionalLight3D`, other lights
  unshadowed or baked. Textures dominate the download: share them.
- Check sizes with `python tools/dev.py export`; triangles/draw calls with
  `scenes/dev/model_preview.tscn` or `Performance` monitors.
- `scenes/dev/` and the sample `assets/models/garden_gnome/` are excluded from the web build
  (`exclude_filter` in `export_presets.cfg`).

## Layout
`autoload/` save + state singletons · `scenes/main/` screen switcher (menu ↔ settings ↔ game) ·
`scenes/ui/` menus · `scenes/game/` the game root, `run/` the run, `ui/` HUD and cards, `party/` the
ending · `data/` all game numbers · `scenes/dev/` dev-only
tools · `scripts/` shared scripts and Resources · `assets/` imported game assets ·
`server/` the online leaderboard (Godot ignores it) · `art_src/` editable sources (Godot ignores it) · `tests/` · `tools/` dev scripts, `tools/art/` generators (Godot ignores
it) · `docs/` · `build/` export output (not in git).
