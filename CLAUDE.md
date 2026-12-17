# CLAUDE.md — working notes for AI/human contributors

IMPERIUM: Age of Crowns — original turn-based grand strategy game, Godot **4.7.2** (GDScript), GL Compatibility, Android-first (landscape), EN + TR.

## Commands
```bash
godot --headless --path . --import                                  # required after adding a class_name script
godot --headless --path . res://tests/test_runner.tscn              # all suites (~7 min); append `-- save loc` to filter
godot --headless --path . res://tests/sim.tscn -- <scenario> <turns> <seed> [difficulty]   # AI-vs-AI soak run
xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 res://tests/ui_shots.tscn -- /tmp/ui <en|tr>
# UI tests (need a display): layout assertions, real-input interaction tests, screenshot regression
xvfb-run -a -s "-screen 0 2560x1440x24" godot --path . --rendering-driver opengl3 res://tests/ui_layout_check.tscn -- sizes=800x360,1280x720 [touch=1 notch=1 lang=tr scale=1.3]
xvfb-run -a -s "-screen 0 2560x1440x24" godot --path . --rendering-driver opengl3 --resolution 854x393 res://tests/ui_interaction.tscn
xvfb-run -a -s "-screen 0 2560x1440x24" godot --path . --rendering-driver opengl3 res://tests/ui_regress.tscn [-- update=1]   # refs: tests/ui_refs/
godot --headless --path . res://tests/perf.tscn -- world_conquest 12     # per-phase turn timing (IMPERIUM_MAP_SET=extended for the big map); perf_ai / perf_detail / perf_phone (phone-speed ESTIMATE)
godot --headless --path . res://tests/au_soak.tscn -- early_modern 300 3 on2 extended 25 strict   # soak: deep state validation (tests/au_validate.gd), save size + memory every 100 turns (AU_KEYS=1 prints per-key sizes)
godot --headless --path . res://tests/au_fuzz.tscn -- medieval_europe 100 22 classic strict regional on   # player-command fuzzer: random cmd_*, save/load continue-compare, SimLod / fog / scope toggles
godot --headless --path . res://tests/golden.tscn -- world_conquest 30   # state hash after N AI turns: must not change when only optimising
python3 tools/validate_map.py                                       # map set validation
python3 tools/validate_content.py                                   # scenario/event schema validation
python3 tools/scan_keys.py && python3 tools/strings/build_strings.py # localisation key scan / regenerate strings.json
```
Autoloads do not resolve inside `-s` scripts: tests run from a *scene* (`tests/test_runner.tscn`).

## Architecture rules (see docs/TECHNICAL_ARCHITECTURE.md)
1. **Game state is one JSON-serialisable Dictionary** (`GS` helpers). No Node/Object/Callable inside it. Derived caches live in `state["_c"]` and are rebuilt by `GS.rebuild_caches`.
2. Simulation systems (`scripts/systems/*`, `scripts/ai/*`) are **static classes with no node dependencies**; they take the state and mutate it. UI never mutates state directly — it calls `Game.cmd_*`.
3. Determinism: all randomness through the seeded `GameRng` stored in the state; floats are `GS.quantize()`d after every turn and after load so save→load→continue is bit-identical (tested).
4. AI never cheats economically. Difficulty only changes decision quality (see `AI DIFF` table). `expert` additionally reads enemy army sizes (documented).
5. Every user-visible string goes through `Loc` (`data/localization/strings.json`, EN+TR); `t_loc` fails on a missing key or a placeholder mismatch.
6. Ads: **interstitial only, every 5th turn, no banner** (owner decision), only through `scripts/ads/` (autoload `Ads`); ids only in `scripts/ads/ad_config.gd`. Debug/editor builds and all tests use Google's test ids; production ids only in release template exports. Never add banner/rewarded/app-open/native code (`t_ads` fails if it appears). Never commit keystores or passwords.
7. Content is data: `data/*.json`, `data/scenarios`, `data/events`. Historical events must carry `kind: historical` + `source`; random ones `kind: random`.

## Style
Typed GDScript, tabs, `:=` only when the type is certain (not for `Dictionary.get()`/Variant). New `class_name` ⇒ re-import. Keep turn time < ~0.6 s on desktop for the largest scenario.

## Claude Code Game Studios (installed framework)
The studio framework (`donchitos/claude-code-game-studios` v1.3.0, MIT) is installed: `.claude/` (agents, skills, hooks, rules), `project.yaml` (engine = Godot 4.7 GDScript, `code_root: scripts`, `test_root: tests`, rigor minimal), `studio-tests/`. The IMPERIUM rules above stay authoritative; where the framework's generic coding standards differ, the architecture rules above win.
- Start Claude Code in the repository root (hooks and deny rules load only there). Entry points: `/start`, `/next-step`, `/help`, `/project-settings`.
- Collaboration protocol: ask before writing design/production artifacts; no commits without being asked.
- Engine reference: @docs/engine-reference/godot/VERSION.md
- Session checkpoint: `production/session-state/active.md` (gitignored).
- Framework hooks only check; they never touch game code. Update notice (network) can be switched off with `/project-settings --local updates.check=false`.
