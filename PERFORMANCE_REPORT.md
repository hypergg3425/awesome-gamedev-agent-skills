# Performance report

**Mobile performance was not measured** (no device/emulator). Numbers below are desktop (4-core Linux container, headless).

## Turn resolution (tests/sim.tscn, all countries AI, single process)
| Scenario | ms/turn (40-turn run) |
|---|---:|
| world_conquest | 327 |
| early_modern | 306 |
Earlier single-process runs of the largest scenarios: 0.14–0.55 s/turn. Seven simultaneous runs on 4 cores inflate this to 0.42–0.64 s/turn (not representative). A mid-range phone is typically several times slower than this container's CPU; whether the "<2 s worst case" goal holds on a phone is **unknown**.

## Workstream U: turn time, economy start, border rendering
Same-session A/B on the shared 4-core container (`tests/perf.tscn`, 10 AI turns from the start, ms/turn mean; noise about +-10%). Baseline = tree before workstream U.
| scenario / map | before | after | after: ai / military / economy / population / end |
|---|---:|---:|---|
| modern_world, extended | 1498 | 886 | 236 / 81 / 233 / 124 / 136 |
| medieval_europe, extended | 771 | 672 | 190 / 69 / 185 / 93 / 78 |
| world_conquest, extended | 837 | 557 | 139 / 55 / 186 / 97 / 41 |
| medieval_europe, classic | 406 | 346 | 110 / 34 / 83 / 45 / 34 |
| world_conquest, classic | 366 | 268 | 96 / 20 / 76 / 34 / 21 |
**The target "modern_world/extended under 0.6 s" is NOT met** (about 0.89 s here; about -40% vs the baseline measured in the same session). Levers used: targeted
`Mods.invalidate_countries` after events/tech (instead of wiping every country), opinion drift every `DRIFT_PERIOD` 4 turns with the same decay, an indexed `vassals_of`,
AI skipping calm countries and caching neighbour threat for 3 turns (stored in state), population processed on alternating halves (`STEP` 2) with migration on even turns.
Remaining cost is spread over AI, economy and the per-province calculation; further wins need a deeper rewrite of `_province_calc`.
**Golden hashes changed on purpose** (20 turns, extended map, seed 1): modern_world 3654990534 -> 679431652 (new economy) -> 3832445740 (turn-time changes); medieval_europe
2513346017 -> 3408485563 -> 1963079997; world_conquest 3456050405 -> 2198539244. Reasons: economy rebalance, drift/AI/population staggering, and the targeted
invalidation (the old full invalidation acted as an accidental refresh). Save -> load -> continue stays identical (t_save, t_save2 pass).

Rendering (xvfb 2000x900, software GL, `tests/render_probe.tscn perf=balanced set=extended`, world view / mid zoom): borders are now chunked LineMesh with AA, zoom-scaled
width and a class lookup texture (ownership changes rewrite a tiny R8 texture), map labels use pooled TextLine.
| metric | before | after |
|---|---:|---:|
| RenderingServer objects | 164988 / 167529 | 4077 / 6557 |
| VRAM MB | 122 | 66 |
| overlay CPU ms | 13.8 / 23.4 | 7.8 / 13.3 |
| draw calls | 1329 / 2322 | 1335 / 2298 (unchanged: not reduced) |
| frame ms (llvmpipe, relative only) | 202 / 167 | 214 / 136 |
Phone performance was not measured.

## Memory leaks
Shutdown leak (AudioStreamPlaybackOggVorbis / OggPacketSequence, 2 resources in use) found and fixed (AudioManager releases streams). After the fix, boot, test runner and the UI screenshot tool exit without ObjectDB or resource warnings. In-game memory growth over long sessions was **not** measured.

## Size
| Artifact | Size |
|---|---:|
| Debug APK (arm64) | 114.8 MB (libgodot_android.so 76 MB uncompressed) |
| Release AAB | 59.5 MB |
| assets/audio / illustrations / backgrounds / fonts / data | 3.4 / 11 / 5.2 / 3.7 / 5.0 MB (source) |
Possible reductions (not done): exclude the AdMob plugin's sample/unused ad-format scripts from the export (sample scenes are now excluded via the preset filter), recompress illustrations.

## Not measured
Frame rate, touch latency, map redraw cost on a phone, label overlay cost, save duration on phone storage, battery/thermal.


## v2 integration numbers (desktop, shared 4-core machine, from agent measurements and the final run)
* Mean turn time, `docs/PERFORMANCE_NOTES.md`: world_conquest classic 0.49 s, extended 0.77 s; medieval_europe (136 countries) classic 0.55 s, extended 0.78 s. **Target <0.6 s is met only on the classic map.** The default is now the extended map (feature requirement); phone speed is unknown.
* Map: mesh vertices 173,844 (extended) vs 142,738 (classic); colour refresh ≈26 ms and overlay draw 4.5–13 ms on extended (software GL, desktop); relief build ≈170 ms.
* APK 119.6 MB (debug) / AAB 64.1 MB (release).


## Workstream K update
Turn time on the extended map, same-session A/B (loaded machine): world_conquest 1031 -> 741 ms, medieval_europe (136 countries) 1015 -> 707 ms (about -30%, state hash unchanged); 587 / 578 ms were measured when the machine was less loaded (baseline then 777-806 ms). Details, phone-speed proxy (estimate only) and overlay throttling: docs/PERFORMANCE_NOTES.md.


## Workstream S: mobile performance + render quality (measured on the dev container; NO phone was available)
**Caveat:** the frame times below come from software GL (llvmpipe under Xvfb, 2000x900) and are only a RELATIVE proxy; they are not phone numbers. Draw calls, primitives, node counts and turn times are exact counts or desktop CPU timings. Machine was shared with other agents (+-15% noise). Tool: `tests/render_probe.tscn` (see its header), `tests/perf.tscn`.

### Map rendering (extended map, 1452 provinces, modern_world, FRA, 2000x900)
| | before | after (High) | after (Low) |
|---|---:|---:|---:|
| draw calls, world view | 20,958 | 2,071 | 2,046 |
| draw calls, mid zoom | 10,635 | 2,366 | 2,361 |
| draw calls, high zoom | 13,240 | 4,030 | 2,496 |
| primitives, world view | 773,876 | 650,716 | 438,910 |
| idle: engine redraws every frame | yes (11/11 frames) | only with animated sea (High + animations on) | no, the loop sleeps |
| software-GL frame, world (relative) | ~338 ms | ~237 ms | n/m |
| software-GL pan at mid zoom (relative) | ~337 ms | ~206-300 ms (noisy) | ~178 ms |
Causes found: (1) every coast polyline was its own `draw_polyline` (6289 lines x 3 passes = ~18.8k draw calls; the bands are also faint, alpha 0.045/0.06); (2) the ocean shader read `TIME`, so the engine redrew the whole 188k-vertex map every frame forever, even idle; (3) per-river polylines (~1.8k calls at mid zoom); (4) 9-tap province hillshade + 3-tap ocean at full screen. A first attempt with `draw_multiline` cut calls but ballooned VRAM to 583 MB, so it was discarded.
Changes: `LineMesh` + `line.gdshader` (one mesh per coast chunk, widths via uniform so they are exact at every zoom, 1px edge feather = anti-aliasing for the shoreline); rivers as per-width meshes; shader variants (province hillshade FULL/LITE with derivatives/FLAT; ocean ANIM/still/flat); one shared mip-mapped grain texture (was two runtime NoiseTextures, no mipmaps); relief glyph density per tier; `OS.low_processor_usage_mode` whenever the sea is not animated; physics ticks 60->30 (no physics is used).
### Settings
Performance profile Auto/High/Balanced/Low (`PerfProfile`), Map detail Auto/Classic/Extended (new games only, default via `Defs.default_map_set`), Frame rate Auto/30/60. Auto = High on desktop, Balanced on a phone with >=6 cores, Low below (thresholds are an estimate). Low = flat provinces, no coast bands/relief glyphs, still flat sea, 30 fps, classic map. Balanced = lite shading, one band, 55% glyphs, extended map. Not changed (other workstreams): fog/army markers (O), UI scale (Q); `PerfProfile.fx_scale()` / `border_aa()` are available for them.
### Quality
Default canvas texture filter = linear mipmap; mipmaps on backgrounds/illustrations/UI textures; icons imported at SVG scale 2.0 (were 1.0, upscaled ~1.25x at 2000x900); softer province grain/detail octave; shoreline anti-aliased. Province/country border lines are still `draw_multiline` (not anti-aliased): next step is moving them onto `LineMesh` with a class texture. Label font oversampling was not changed.
### Turn time (headless desktop, modern_world, 177 countries)
Baseline 1664 ms/turn (extended), now ~1180-1430 ms/turn depending on machine load (same-session user-CPU A/B: 13.7 s -> 12.1 s for 6 turns incl. startup); classic map 681 ms. `tests/golden.tscn` hashes (20 turns, seed 1) are IDENTICAL before/after: modern_world 3654990534, world_conquest 3456050405, medieval_europe 2513346017. Change: per-province national-building contributions and the government/tech/reform modifier sum are cached (validated, not invalidated), which removes ~1200 recomputes of `Mods.country` per turn. The <0.6 s target is NOT met on modern_world/extended (still ~1.2 s); remaining hot spots: opinion drift (8k pairs, ~0.15 s), economy `province_calc` recomputed ~2.8x per province because events invalidate the mods cache ~53x per turn, `GS.vassals_of` linear scans (~0.1 s), AI military planning (~0.15 s). Reducing these safely needs targeted invalidation or staggering AI planning (behaviour change, golden hashes would move); not done.
### Not measured / estimates
Real phone frame rate, battery, GPU memory, APK size effect of the import changes (icons at scale 2 roughly double their texture size). Phone turn time is an estimate only (3-6x desktop => 3.5-7 s for modern_world extended).
### Tests
`tests/t_perf_guard.gd` (30 checks: tier policy, classic default path builds + saves, MapView item budget < 160, still-sea shader, idle-sleep rule, generous turn budget). Existing suites smoke/save/save2/scripts/loc/maprender/map600/naval pass.


## Workstream Z: turn time, frame slicing, autosave (desktop, headless, shared 4-core machine, noise about +-10%)
### Profile before changing anything (modern_world, extended, turn ~10, `tests/perf_detail`, `perf_ai`, `perf_fine`)
ms/turn: AI run 240 (of which AI economy 34 incl. building search ~50 on build turns, research 21, military 62, espionage 18, naval AI 17), trade.compute 164
(of which cold per-province calc `_province_calc` about 66, Dijkstra+payouts about 66), diplomacy 106 (opinion drift of a quarter of ~9k relation records, first-contact
scan every 4th turn), military 80, GS.quantize 79 (relations 35, countries 22, provinces 13), politics 68 (class_targets 21, factions 18), economy budgets 52, population 50,
events 32, victory 26, rebuild_caches 9 (called 5 times per turn). Per turn the cost is spread over ~15 subsystems at 3-10% each: no single dominant hot spot is left
after workstream U. Save/load (modern_world, 5 MB JSON): save 285 ms, load 300 ms, and **an autosave wrote the state twice (auto slot + `last`) = 984 ms on the main thread every turn**.

### Changes
* `TurnRun` (scripts/systems/turn_run.gd): the turn is a list of ~22 steps (AI, recruit, movement, battles, supply, naval, per-province economy warm-up, trade, economy,
  population, politics, market, diplomacy, events, victory, caches, quantize in 3 slices). Per-country phases yield after 12 ms. `TurnManager.end_turn` runs them all
  (same order, same result: 60-turn state hashes below), `Game.end_turn_sliced` runs about 40 ms of steps per rendered frame and the end-turn overlay shows a percentage.
  Longest single slice (steady state): 65-105 ms desktop (first turn up to 130 ms because lazy tables are built) instead of one 550-1100 ms block.
* Autosave: serialised once for both slots (984 -> 267 ms), and `Saves.autosave_async` (used by the end-turn flow): the main thread only deep-copies the pure-data
  state (35-90 ms), a WorkerThreadPool job stringifies and writes it; any other save/load/list calls `Saves.flush()` first. File content is identical (test in t_perf_guard).
* Small CPU wins, all behaviour-neutral (identical state hash): AI research skips the tech-availability scan when it cannot afford any tech, `TechSystem.available` cached
  by (researched count, year, lead) -> research 21 -> 3 ms; AI building search tests country-level requirements once per country (`ConstructionSystem.country_buildable`);
  `can_build(..., want_params=false)` avoids localised text for refusals the AI never reads; first-contact scan deduplicates neighbours.
* Tools: `tests/perf.tscn` now reports worst slice and the slowest steps, `tests/perf_fine.tscn` and `tests/perf_save.tscn` are new finer profilers; `t_perf_guard` has per-scenario turn limits and a slice limit; `t_turn_slices` proves sliced == monolithic.

### Honest result
The micro-optimisations are within measurement noise on total turn time (same-session A/B, 12 turns modern_world extended: base 848/765 ms, now 896/836 ms; the slicing adds a little
bookkeeping). **The requested "<600 ms for every scenario" is NOT met on modern_world (about 800-900 ms) and the stretch goal (<400 ms) is not met.** What is met: no
single frame-blocking step longer than about 100 ms desktop (about 0.4-0.5 s on a phone 4-5x slower, an estimate, not a measurement), and the per-turn autosave no longer freezes the UI
(about 4 s phone-equivalent before, about 0.15-0.4 s after). Further total-time cuts need a deeper change (staggering whole systems every 2nd turn changes balance, or an incremental
province-calc / trade-graph cache with a proper dirty protocol); not attempted here.

### Equivalence check (60 turns, extended map, seed 1, `tests/golden.tscn`, all countries AI): state hash before == after, so wars, economy and every other field are bit-identical
medieval_europe 3553890886, modern_world 25854419, third_crusade 488285084, early_modern 95685448 (identical on the pre-Z tree and on this branch). No golden hash had to change; no gameplay behaviour changed.
Suites run and passing: smoke save save2 scripts loc economy economy2 population ai diplomacy events scenarios_modern naval perf_guard map600 vision objectives tech tech2 turn_slices.
### Final numbers (this branch, perf.tscn 10 turns, extended; before = pre-Z measured in the same session)
| scenario | before ms/turn | after ms/turn | worst slice | phone estimate (x4.5) worst slice |
|---|---:|---:|---:|---:|
| modern_world | 854 | 785-850 | 104 | about 0.47 s |
| medieval_europe | 659 | 540-610 | 65-166 | about 0.3-0.5 s |
| early_modern | 662 | 540-590 | 88-150 | about 0.4-0.7 s |
| world_conquest | 586 | 480-540 | 70-143 | about 0.3-0.6 s |
| third_crusade | 741 | 560-650 | 65-143 | about 0.3-0.6 s |
(the larger "worst slice" values are first-turn lazy-table builds; range = different runs on a noisy machine.)


## Workstream Z, round 2: deeper cuts (all EXACT: state hashes unchanged)
### Why no stale-value caches / staggering of economy state
A cache that is allowed to be one turn stale (pcalc or the trade graph recomputed every second turn, politics/economy every second turn with doubled deltas) cannot be
reproduced after save -> load: the loaded state has no cache and recomputes from the CURRENT state, the original continues with the stale value, so `t_save` (save -> continue ==
uninterrupted) would fail unless the cache itself were saved in the state. Therefore only caches validated by an exact signature were added. A deterministic stagger is
possible (as done earlier for opinion drift, AI planning, population halves) but each remaining per-turn system has many counters (war exhaustion, faction `low` counts, bankruptcy,
cooldowns, ruler ageing) that would all need compensation; I tried a stagger of the AI victory-hold assessment (every second turn, hold += 2): it changed the trajectory
(176 -> 177 countries after 10 turns, state hash changed) for about 1% of turn time, so it was dropped. Population STEP 2 -> 3 was judged not worth the balance risk for about 2%.
### Measured hot spots (step level, modern_world, extended; per-call Prof timers were discarded because their own cost (about 1-3 us per lap) swamped calls under 20 us)
Before: `_ai` 190-230, `_trade` 97 (Dijkstra+payouts), `_pcalc` 66, `_economy` 87, `_politics` 63-73, `_diplomacy` 98, `_population` 64, quantize 80 (relations 20-35), `_supply` 32, `_events` 31,
`_naval` 29, `_victory` 27, `_caches` (5 x rebuild_caches) about 35 in total.
### Changes
* Diplomacy index (`dipl_idx`: who borders whom / claims) was rebuilt after every `rebuild_caches` (2.2 times per turn, 12.6 ms each). `rebuild_caches` now computes an ownership+claims+cores digest
  while it walks the provinces and carries `dipl_idx` and `near` (AI two-step vision sets) over when the digest is unchanged. `_diplomacy` 98 -> 59 ms.
* Relation quantisation visits only records written this turn (`GS.rel_touch` in `add_opinion`, drift loop); absent set = full pass. `t_turn_slices` checks that a full pass afterwards changes nothing.
* `UnitUtil.best_of` memoised per country under (turn, tech levels, special units, culture): AI recruitment 40 -> 23 ms (timer-inflated numbers).
* Event loop: events whose `min_turn` is in the future and events restricted to named countries are skipped before `eligible`; `eligible` no longer computes the date unless needed. `_events` 31 -> 22 ms.
* AI build search: `province_refuses` pre-check, cached build costs for the AI path, country-level requirement list (round 1).
* `EconomyDepth`: constant lookup table and an allocation-free `specialisation` (about -4 ms).
* Province economy calc (`_province_calc`, 66 ms): computed by a WorkerThreadPool group task in 8 fixed chunks after the lazily filled caches it reads were warmed on the main thread; results are stored by the main thread
  (`TurnRun._pcalc`). Pure read of state; `t_turn_slices` compares every province against a fresh sequential computation. On 4 cores this removes most of those 66 ms from the wall clock when the cores are free.
### Result (honest)
CPU time (user+sys, `time`, modern_world extended, 14 turns minus 2 turns): before 1.09 s/turn, after 0.94 s/turn (-13%). Wall-clock A/B on the shared machine is within noise (+-10%, other agents were running tests): before 850-1040 ms,
after 800-980 ms for modern_world. **The <600 ms target is still NOT met for modern_world (about 800-900 ms) and the 400 ms stretch is far away; medieval_europe, early_modern, world_conquest are around 540-680 ms on a loaded machine and
at or just under 600 ms when it is quiet.** The remaining time is about 1452 provinces x ~15 per-province passes plus 176 countries x ~20 per-country passes in interpreted GDScript (about 1-3 us per dictionary-heavy step), with
no single piece above 10% left. Getting under 600 ms on modern_world needs either approximate (stale) simulation, which conflicts with exact save/load continuation, or moving the per-province passes to native code (GDExtension).
Golden state hashes (60 turns, extended, seed 1) are unchanged: medieval_europe 3553890886, modern_world 25854419, third_crusade 488285084, early_modern 95685448 (same as the pre-Z tree), so wars, annexations, gold, food and famines are identical by construction and no side-by-side balance table is needed.

## Map scope: Regional vs Whole world (workstream AC)
`tests/perf.tscn -- <scenario> 8 1 [regional]`, extended map (1452 provinces), headless desktop, 4 shared cores, mean ms per turn (8 turns, includes first-turn warm-up). Regional theatres: player = scenario default.

| scenario | Whole world | Regional | polities (all / theatre) | save+load Regional |
|---|---|---|---|---|
| modern_world (USA) | 712 ms | 196 ms | 177 / 23 | 113 / 152 ms (was 303 / 468) |
| medieval_europe | 517 ms | 203 ms | 136 / 48 | 99 / 150 |
| world_conquest | 452 ms | 167 ms | 53 / 7 | 60 / 118 |
| third_crusade | 613 ms | 242 ms | 185 / 50 | 112 / 156 |

modern_world Regional is under the 300 ms target (worst single turn 390 ms, first turn). Remaining cost is the in-theatre AI/economy plus fixed per-turn passes over all 1452 provinces (cache rebuild, trade array setup). Phone figures are not measured (no device); expect roughly the same ratio. Render cost was not measured on a GPU: the shared province mesh is unchanged, the saving is camera limits (the view fits the ~30 % theatre, so far fewer labels/cities/borders are in view), no outer labels/cities/tokens and hidden outer-internal borders.

## Workstream AE: turn-time attempt, device diagnostics, auto quality, save robustness
### Turn time (modern_world, extended map, Whole world scope, 176 polities)
Method: `tests/perf.tscn -- modern_world 10 1` (10 AI-only turns from the start, seed 1, headless desktop, 4 shared cores). `TurnRun` now records the time of every step
(`step_total_ms`, printed as `PERF-STEPS`, mean of turns 2..10) and puts it in the turn summary (`summary["step_ms"]`, used by the in-game overlay and the log).
A/B: the pre-AE tree (git archive of de7ae07 plus only the two timing lines) and this tree were run interleaved on the same machine, 5 pairs.
| | before | after |
|---|---:|---:|
| mean ms/turn (5 runs, range) | 878 (860-915) | 857 (835-876) |
| quantize steps (3 steps -> 1 parallel step), ms | 42 + 10 + 12 = 64 | 39-48 |
| _ai / _trade / _economy / _politics / _diplomacy / _population / _pcalc, ms | 185 / 87 / 73 / 65 / 80 / 50 / 67-72 | unchanged within noise (184 / 88 / 72-74 / 66 / 81 / 52 / 63-74) |
**The <600 ms target is NOT met (about 860 ms, -2.4% only).** What changed (all exact, golden hashes identical before/after: modern_world 20 turns 564781310, medieval_europe 2046731488):
* `GS.quantize` of `countries` and `provinces` (6 id chunks each) plus relations and the remaining top-level tables run as one worker-thread group task (disjoint subtrees), -20 ms on a quiet machine.
* `DoctrineSystem`: sorted id lists cached, composition shares computed once per review instead of once per candidate doctrine (about -3 ms/turn in a real run; a probe that
  ran the review on every country every turn overstated it at 16 ms, because the review only runs every 4th turn per country).
Profile of where the rest goes (temporary timers, not kept): AI 185 ms = build search 57, military 90 (threat estimate 31: 171 `visible_strength` calls/turn at ~150 us each, almost all inside `EspionageSystem.refine_strength`
-> `Mods.country` of the target being rebuilt lazily after each cache wipe; naval 15; orders 13), AI economy 61, diplomacy 21. Per-province passes (pcalc, trade payouts, population, quantize) are about 300 ms together.
Not done, and why: the price-dependent per-province calc and the per-turn country-mod cache cannot be reused across turns without changing results (mods depend on stability, which politics changes every turn);
staggering politics/economy halves of the polities changes trajectories and needs rate compensation for every counter (see round 2 above). Dormant micro-states are already cheap (65 polities with 1-2 provinces cost 7 + 16 + 17 ms for
economy, politics, AI together), so skipping them would not reach 600 ms. Reaching 600 ms needs native code or a deliberate balance change, not more micro-optimisation.

### Device diagnostics (Settings > Developer; off by default)
* `Diag` autoload: rotating log `user://logs/imperium.log` (192 KB x 4 files) with a session header (model, OS, CPU, RAM, renderer, GPU, screen, build), engine/GDScript errors and warnings (`DiagLogger`, an `OS.add_logger` Logger, queue drained on the main thread), one line per turn (total ms, slowest step), pause/resume lines.
* Overlay (`DebugOverlay`, Settings "debug_overlay"): frame ms / fps / worst of the last 120 frames, quality tier, last turn ms and slowest step, static memory, texture memory, object count. Ignores input. Viewed at 854x393 touch layout (screenshots from `tests/ui_diag_shot.tscn`).
* "Export diagnostics" writes `user://logs/diagnostics_<time>.txt` (device, quality, frame stats, memory, last 30 turns, last 200 log lines; the newest 5 files are kept) and copies the first 6000 characters to the clipboard. There is no Android share sheet (that needs a plugin); the dialog shows the file path.
* Not measured: anything on a real phone. Desktop xvfb frame times are software GL and meaningless.
### Auto quality
`PerfProfile.auto_tier_for`: phones with less than 3.5 GB RAM (`OS.get_memory_info`) or fewer than 6 cores are Low. Low now also skips rivers and UI tweens (on top of: flat relief/ocean, no coast bands, no AA lines, no particles, 30 fps, classic map).
While the player pans/zooms on a phone in auto mode, `AutoQuality` judges 40-frame windows; three consecutive windows above 38 ms average drop one tier (at most two), re-applied to the map live and logged. An explicit tier choice is never overridden. Thresholds are estimates.
### Save robustness
`t_crash_robust`: kill at every stage of the atomic write (half temp file, complete unmoved temp file, half backup), kill between the two autosave slots, app pause/resume while `autosave_async` runs, overlapping async autosaves, 14 structurally damaged but checksum-valid save bodies, random byte damage, failed `Game.load_game` leaves the running campaign untouched, `load_best` falls back to an autosave.
The structural cases found a real bug: a checksum-valid save with a wrong top-level type (e.g. `countries` a string or `{}`) raised script errors inside `RegionScope.migrate` / `validate_state`; `Saves.shape_errors` now rejects them as SAVE_ERR_INVALID before anything touches them. Continue now falls back to the newest valid autosave when `last` is unreadable (with a notice).

## Workstream AI: performance round 2 (modern_world / extended / Whole world)
**Result: the <600 ms target is NOT reached and no code change was kept.** Measured on this (shared, noisy: other agents ran on the same 4 cores) machine, `tests/perf.tscn -- modern_world 10 1`:
about 930-1010 ms/turn wall mean (turns 1-10, includes the lazy first turn; steady turns 2..10: _ai 223-228, _trade 96-102, _diplomacy 87-102, _economy 83-92, _politics 75-81, _pcalc 66-71, _population 56-61, _supply 37-40, _quantize 35-42, _events 26-32, _victory 28).
Before = after for every scenario (nothing merged). ms/turn (mean of the run, same machine): Regional scope (modern_world, 23 polities) 283; world_conquest (53) 534; medieval_europe (136) 564; industrial_era (88) 562.
Run-to-run noise here is +-50 ms, larger than any single effect below, so none could be shown to be a real gain.
1. **Stagger tiny dormant polities.** Temporary per-country timers (not kept), ms/turn: 1-3 province peaceful polities (78 of 176): AI 42.5 + economy 18.5 + politics 23.2 = 84 ms; 4-10 provinces (60): 79 + 26 + 22; 11+ (35): 103 + 41 + 28.
   The AI is already staggered for micro states (every 3rd turn, `AISystem.run`) and peaceful countries (every 2nd turn), so only economy and politics remain: at most 27 ms (3%) if run every 3rd turn. Politics holds per-turn chance rolls (ruler death, factions, civil war, revolts, elections) and
   economy holds construction, tech and stock flows; scaling every one of them by elapsed turns changes trajectories and RNG streams for a 3% gain, so it was not done.
2. **Skip hidden work.** Everything an AI-only turn computes feeds state that later turns read (opinions, stability, mods, gold), so nothing is provably unobservable; no exact skip exists. Not done.
3. **Profiler pass.** (a) Diplomacy 87-102 ms is not the relation drift loop itself: only 902 relation records exist (about 225 per turn); the cost is lazy `Mods.country` rebuilds. `GS.rebuild_caches` empties the country-mod cache,
   and the mods are rebuilt in full about 5 times per turn (in _ai, _supply, _pcalc, _politics, _diplomacy; about 170 countries x 0.1-0.2 ms, 100-125 ms in total). Keeping the cache across the three military-phase rebuilds (owner and controller digests unchanged) removed those rebuilds,
   but changed the medieval_europe 30-turn state hash (887767449 vs 2537513118) because entries computed during the AI phase go stale (stability, temp mods, battles); modern_world 20 turns stayed identical (1003765728). A change of that kind is a balance change, and the CPU-time A/B
   (3 pairs, user+sys 14.6-15.8 s for 10 turns) could not separate it from noise, so it was reverted. (b) A longer opinion-drift period for pairs that do not border, ally, trade or fight changed nothing: relation records are created only between neighbours, so there are almost no such pairs.
   (c) `_CALC_CHUNKS` 8 vs 24: _pcalc 63-69 vs 57-67 ms, within noise. Not changed.
Reaching 600 ms would need the mod cache made exact per country (a validity signature over stability, temp mods, ruler, doctrine and building digests) and a native or multi-threaded country phase; that is a larger piece of work than this round.
`tests/sim_balance.tscn` was not run: with no behaviour change there is nothing to compare.

## Workstream AL: performance round 3 (structural attempt, modern_world / extended / Whole world)
**Result: the <600 ms target is NOT reached.** Quiet-machine figure (interleaved A/B, 5 pairs, `tests/perf.tscn -- modern_world 10 1`, other agents ran one UI test on the box, load 1.6): before 725 ms (714-744), after 715 ms (702-740). The shared-box figure of 930 ms quoted in the task was not reproduced: the baseline here was 705-745 ms. Gap to target: about 115 ms. Golden hashes are unchanged: modern_world 20 turns 3860791788, medieval_europe 30 turns 686889335 (recorded on v2-dev first, identical after).
### 1. Exact per-country mod cache: built, proven exact, and REVERTED because it is slower
Audit of `Mods.country`: it reads the government id, researched count, reforms, `c.mods`, doctrine ids and their retraining strength (turn), the `temp_mods` still active this turn, the effective ruler's adm/dip/mil, stability, inflation, and for every province the country controls its building entry (`Mods._entry`). I added a second-level cache behind the existing per-turn one (kept, because it is deliberately allowed to be stale inside a turn: a test comparing it with a cold computation after every `TurnRun` step differs for 1500-2300 country-points per scenario, which is why keeping it across `rebuild_caches` changed a golden hash in round 2). Level 2 stored a signature of all of the above and returned the cached dictionary only when it was equal (entries compared by object identity). A test over modern_world, medieval_europe, early_modern recomputed every level-2 hit from scratch and compared every country after every step: 17 checks, 0 differences, golden hashes identical. **But it is slower**: per turn about 800 level-1 misses (about 0.1 ms each, 76-89 ms) of which only about 380 are level-2 hits (stability, temp mods, buildings and ruler really change); building the signature costs about 60% of the computation (it needs the same province loop), so 800 signatures + 420 computations cost more than 800 computations. A/B: 706/704/708 ms before vs 734/756/724 after. The cache and its test were removed. Only a signature far cheaper than the computation would pay, and the province-building part cannot be made cheaper without version counters on every write path.
### 2. Trade (kept, exact): `_trade` 73.6 -> about 58 ms
The Dijkstra over the trade graph had `edge_ok` (war, embargo, sanction lookups with string concatenation) on 46% of its edges. Now: edges flattened to packed arrays per province, per-hop step factor read once per province in the setup loop, countries numbered as integers, and the war/embargo/sanction answer memoised per (controller, controller, owner, owner) with the first query running the original code (so `GS.rel` creates records in the same order). `tests/t_trade_exact.gd` keeps the previous implementation and compares full trade results (incomes, by_province, flows, power) and the order of created relation records on three scenarios for 6-8 turns each, with occupations, embargoes, sanctions and wars injected on purpose (a deliberately wrong memo key fails it: 10 failures). 40 checks pass.
### 3. Multi-threading of per-country phases: not done, with reasons (each checked in the source)
* AI (165 ms), population (46), politics (60): all draw from the one shared RNG stream whose consumption depends on earlier draws, and write notes/history, so any split changes results. `_economy`: a country's budget reads its vassals' `budget.subsidy`, which is last turn's or this turn's value depending on id order, and `GS.note`/construction/tech write shared state.
* Trade Dijkstra on a worker thread overlapping `_pcalc`: the blockade test calls `Mods.country` (lazy level-1 fill: a race, and filling it earlier changes which state the entry reflects) and `GS.allied`/`GS.rel` (creates relation records in encounter order). Not provable without changing behaviour.
* Diplomacy opinion drift (56-72 ms of `_diplomacy`): 13-21 ms are lazy `Mods.country` misses of the target country, 11 ms the first half of `_target_opinion_r`; nothing is independent per country.
### Where the time is (steady turns, ms): _ai 167, _diplomacy 73, _trade 58, _economy 66, _politics 61, _population 46, _pcalc 45, _supply 28, _quantize 27, _events 23, _victory 21, rest about 60.
Reaching 600 ms still needs either native code for the per-province/per-country passes or a deliberate, re-balanced stagger of whole systems; neither is exact.

## Workstream AN: simulation level of detail (`SimLod`, see docs/SIM_LOD.md)
**Result: the target (<= 450 ms modern_world whole world, nothing above 500) is NOT met.** modern_world / extended / Whole world went from about 820 to about 720 ms/turn (-12 %), measured on the 4-core dev machine (shared with other agents, noise about +-5 %).
Design: deliberate, documented change of simulation results; per-country tiers (0 full, 1 near, 2 far dormant) derived from the state each turn, light ticks between full updates on cached rates, k-turn compensation on the due turn, one compensated roll per hazard, far AI plans only when due, far populations step every 4th turn, far relation records drift 4x rarer. Off = old behaviour, golden hashes with Off equal v2-dev (modern_world 20 turns 3860791788, medieval_europe 30 turns 686889335).
### ms/turn (`tests/perf.tscn -- <scenario> 10 1 [regional|player] lod=<off|on>`, extended map, 2 interleaved pairs, mean of 10 turns incl. the lazy first turn; all countries AI unless `player`)
| scenario (polities) | Off | On | change |
|---|---:|---:|---:|
| modern_world, Whole world (177) | 838 / 805 | 727 / 717 | -12 % |
| modern_world, Whole world, human player USA kept (177) | 799 / 768 | 736 / 701 | -8 % |
| modern_world, Regional (23 in play) | 240 / 228 | 244 / 236 | +2 % (nothing to save; Auto keeps LOD on because the scenario has >= 40 polities) |
| world_conquest (53) | 468 / 459 | 452 / 448 | -3 % |
| medieval_europe (136) | 529 / 509 | 497 / 476 | -6 % |
| industrial_era (88) | 532 / 512 | 492 / 499 | -5 % |
| third_crusade (185) | 604 / 618 | 534 / 546 | -12 % |
Step level, modern_world (quiet-ish runs): `_economy` 80 -> 50 ms, `_politics` 75 -> 33, `_ai` 197 -> 113-130, `_population` 56 -> 45; every other step is unchanged (`_diplomacy` 85, `_trade` 65, `_pcalc` 58, `_supply` 32, `_quantize` 35, `_events` 25, `_victory` 24 ...). Tiers at turn 12: 22 / 38 / 117 (tier 0 / 1 / 2). Phone speed: not measured (no device; `tests/perf_phone.tscn` is only an estimate and was not re-run); at the usual 3-6x factor modern_world would still be about 2-4 s per turn.
### Why not more
The savings are limited to what is per-country and cacheable. About 55 % of a modern_world turn is per-province / per-relation work that every country, near or far, still causes: province economy cache + trade routing (about 125 ms), diplomacy index and opinion drift (85), supply/military/naval (about 90), quantisation (35), events, victory. About 40 of the 70 tier 0/1 countries are at war or among the 14 largest, so even a perfect far tier leaves their AI (about 100 ms) untouched. Going further means LOD for provinces (trade graph and pcalc of far provinces on stored, not recomputed, values), which needs a saved per-province cache, or native code.
### Statistical equivalence (`tests/lod_equiv.tscn`, `tools/lod_equiv_compare.py`; N = 6 seeds x 100 turns, all-AI, extended map, On vs Off)
Tolerance: per-run scalars PASS when |difference of means| <= max(2 pooled standard errors, 10 % of the Off mean, 1); pooled per-country distributions (size, net treasury, techs, stability, income) PASS when the two-sample Kolmogorov-Smirnov D <= 0.12. Full tables: `/tmp` outputs summarised below.
| | medieval_europe | modern_world | world_conquest |
|---|---|---|---|
| polities alive (off / on) | 145.3 / 145.7 | 171.5 / 171.2 | 50.8 / 50.5 |
| wars started | 51.2 / 52.8 | 41.5 / 42.5 | 22.2 / 21.0 |
| active wars at t=100 | 11.5 / 12.7 | 8.5 / 7.2 | 3.3 / 3.7 |
| countries bankrupt | 5.3 / 6.0 | 5.0 / 3.7 | 1.5 / 0.8 |
| largest country (provinces) | 75.8 / 76.0 | 112.3 / 112.0 | 295 / 265 |
| KS D size / treasury / techs / stability / income | .02 / .02 / .04 / .05 / .03 | .02 / .04 / .02 / .04 / .02 | .03 / .04 / .03 / .06 / .04 |
All 33 checks pass except `top` (largest country) in world_conquest (295 vs 265, tolerance 29.5: marginal, 2 sigma of a single-maximum statistic whose seed sd is 21-28; a single run of the same comparison with an earlier AI cadence (far AI every 8 turns) gave 281 vs 295 and PASS, so this is noise-level, not a trend) . An earlier cadence (far AI planning every 8th turn) was rejected because it lowered wars started by 8-16 %; planning on every due turn (every 4th) restored it.
Known drift, stated honestly: far countries plan 2-4x less often than before, so they react more slowly to their own finances; mean income of all countries is 3-6 % lower in medieval_europe/modern_world and the median net treasury in modern_world is higher (624 -> 834) because far countries spend less often. Nothing goes outside the tolerances above.
### Long-game balance (`tests/sim_balance.tscn -- <scenario> 200 <seed 1-3> normal <on|off>`, all AI, t = 200, means of 3 seeds, see AI_BALANCE_REPORT.md)
No snowballing (peak share of the largest empire equal to within 1 point), no new mass bankruptcy, no debt above 2000, no more stuck wars than before; all 36 final states validate.

## Workstream AP: LOD for the global steps (SimLod round 2; docs/SIM_LOD.md "Round 2")
**Result: the 450 ms target for modern_world / Whole world is NOT met.** On this 4-core box (other agents kept the load average at 1.5-2.5 during every measurement, so absolute numbers are +-10 % noisy; same-session ratios are the reliable part) modern_world went from about 700-770 ms (Off) to about 550-640 ms (On, level 1, desktop default) and about 465-555 ms (level 2, the phone profile). The best single run was 465 ms (level 2).
### ms/turn, `tests/perf.tscn -- <scenario> 10 1 [regional|player] lod=<off|on> [lvl=2]`, extended map, mean of 10 turns incl. the lazy first turn, two interleaved rounds (modern_world whole world: three rounds, second session)
| scenario (polities) | Off | On (level 1) | On level 2 |
|---|---:|---:|---:|
| modern_world, Whole world (177) | 697 / 754 / 767 | 550 / 639 / 607 | 492 / 465 / 554 |
| modern_world, Whole world, same code, first session (heavier background load) | 951 / 925 | 557 / 550 | 550 / 545 |
| modern_world, Whole world, player USA kept | 881 / 827 | 622 / 691 | 504 / 554 |
| modern_world, Regional (23 in play) | 264 / 287 | 254 / 218 | 205 / 263 |
| world_conquest (53) | 525 / 577 | 473 / 501 | 487 / 489 |
| medieval_europe (136) | 535 / 608 | 439 / 446 | 417 / 353 |
| industrial_era (88) | 497 / 517 | 485 / 426 | 543 / 389 |
| third_crusade (185) | 605 / 598 | 432 / 449 | 397 / 385 |
Round 1 (AN, before this work) for comparison: modern_world 727/717 On vs 838/805 Off. "Nothing above 500 ms" holds on every scenario except modern_world (and world_conquest at level 1 is just under 500); phone speed is not measured (no device; at the usual 3-6x the modern_world turn would still be 2-3 s).
### Step profile modern_world (quiet-ish run, ms; Off -> On): `_ai` 155 -> 110, `_economy` 62 -> 42, `_politics` 62 -> 27, `_diplomacy` 71 -> 47, `_trade` 54 -> 25, `_victory` 21 -> 11, `_population` 44 -> 40, `_pcalc` 50 -> 44-49, `_supply` 28 -> 27, `_quantize` 31 -> 34-45, `_events` 20 -> 22, `_begin` 7.5 -> 11 (the tier computation costs about 4 ms).
### What was done (all behind SimLod; Off is bit-identical: golden modern_world 20 turns 3860791788, medieval_europe 30 turns 686889335, re-run on this branch)
Trade every second turn with the result stored in the (saved) state; victory conditions every second turn; relation drift 2x/4x rarer around far countries; far military/fleet/posture planning on every second due turn and 4x/2x rarer threat estimates; far populations every 8th turn; player-centred tiers (only wars that involve a player make a country tier 0; TOP_N 14 -> 8); phone level 2 selected by `Game` whenever the performance tier is not High.
### Not done, and why
* **Quantisation (30-45 ms)**: skipping entries that were not touched is only safe if it can be proven they are already quantised; a skipped far country would keep unsnapped floats in memory while a loaded save snaps them, which breaks save -> load -> continue. A dirty-set protocol over every write path was not attempted.
* **Province economy of tier 0/1, supply, military, naval, events**: no per-country cadence applies (they act on the same provinces/armies every turn); AI building search was left alone (workstream AO changes building economics).
* **Threads**: no step was moved to worker threads (shared RNG, notes and id-ordered reads still make that unprovable).
### Equivalence, level 1 (6 seeds x 100 turns, Off vs On, same tolerances as workstream AN; `tools/lod_equiv_compare.py DIR on`)
All 33 checks PASS in medieval_europe, modern_world and world_conquest. Wars started: 51.2 -> 52.2, 41.5 -> 45.7, 22.2 -> 23.2; active wars 11.5 -> 11.2, 8.5 -> 8.8, 3.3 -> 3.7; bankrupt 5.3 -> 5.3, 5.0 -> 5.2, 1.5 -> 2.2; largest country 75.8 -> 76.7, 112.3 -> 111.3, 295 -> 307; KS D for size/treasury/techs/stability/income all <= 0.12 (largest: medieval_europe stability 0.117, just inside). Median net treasury is higher with LOD (modern_world 624 -> 1054; far countries spend less often), mean income of modern_world is 3 % lower.
### Equivalence, level 2 (phone profile): NOT equivalent
medieval_europe and modern_world, 6 seeds: wars started 51.2 -> 34.3 and 41.5 -> 28.8 (-30 %), active wars 11.5 -> 5.7 and 8.5 -> 6.2, medieval_europe KS D treasury 0.178 / techs 0.126 / stability 0.148, modern_world treasury D 0.142; sizes, alive polities, largest country and income stay within tolerance. Level 2 is therefore a deliberately calmer, cheaper world (fewer AI wars, richer treasuries) for phones; it is reported as a drift, not hidden.
### Long-game balance (200 turns, 3 seeds, all AI, level 1 unless noted; means at t = 200; `AI_BALANCE_REPORT.md`)
modern_world alive 165.0 -> 164.3, bankrupt 9.0 -> 9.3, rebels 2.0 -> 1.0; medieval_europe 161.7 -> 156.7, bankrupt 25.7 -> 22.0, rebels 26.0 -> 13.0; hundred_years_war 137.0 -> 132.0, bankrupt 19.3 -> 12.0; age_of_revolutions bankrupt 4.0 -> 6.5; early_modern 123.0 -> 118.7, bankrupt 11.7 -> 8.3; industrial_era peak share 16-17 % -> 16 %. Largest-empire share identical (5-13 %), debt > 2000 always 0, wars older than 40 turns 0-2, every final state validates. Level 2: modern_world bankrupt 6.0, rebels 3.3; medieval_europe bankrupt 14.3, rebels 19.3 (no snowballing either).
### Unverified
Phone timings (no device), level 2 on a real phone, the visual/UX effect of one-turn-stale trade flows on the trade map overlay, and any interaction with AO's building changes (not merged here).

## Workstream AT: performance round 4 (exact micro-wins, quiet box)
**Result: the 450 ms target for modern_world / Whole world is NOT met, and the phone estimate <= 600 ms is NOT met.** Quiet-box numbers (load about 1, interleaved A/B, `tests/perf.tscn -- <scenario> 10 1 lod=<..>`, extended map, mean of 10 turns incl. the lazy first turn; "base" = v2-dev, "now" = this branch):
| scenario | base | now | change |
|---|---|---|---|
| modern_world, LOD On (level 1) | 701 / 753 / 709 | 663 / 671 / 730 | about -5 % |
| modern_world, LOD Off | 900 / 952 | 918 / 814 | about -5 % (noisy) |
| modern_world, LOD On level 2 | 609 / 593 | 577 / 556 | -5 % |
| world_conquest, On | 520 / 513 | 473 / 462 | -9 % |
| medieval_europe, On | 447 / 437 | 419 / 412 | -6 % |
| industrial_era, On | 535 / 561 | 480 / 486 | -10 % |
| third_crusade, On | 510 / 508 | 469 / 497 | -5 % |
Process CPU per turn (`PERF-CPU`, all threads, new in `perf.tscn`) fell by the same proportion (modern_world On 820-874 -> 788-855 ms). Measurements taken on the shared box under load 3-4 showed -15 % but were inflated by noise; the quiet figures above are the honest ones.
### What was kept (all EXACT: goldens identical on v2-dev and here, Off modern_world 20 turns 3085520309, medieval_europe 30 turns 508240620, On modern_world 20 turns 449130906)
* `AIBuildScan` (`scripts/ai/ai_build_scan.gd`): the AI building search hoists per-building static data, the province's queue/slot state and a per-country cost table, and caches the eligible-building list per province (validated by comparing buildings, queue, development, slots; survives `rebuild_caches`). Search 88 -> about 41 ms/turn in a timer profile. `tests/t_build_scan_exact.gd` compares it with the straightforward `province_refuses`+`can_build` scan (kept in the test) on 3 scenarios, 3 treasuries, plus mutated provinces: 6 checks.
* `BuildingEconomy.estimate`: keeps the province modifier entry instead of rebuilding it, memoises the before-figures per province for one search, hoists overextension and tax factor (payback 34 -> 29 ms).
* `Mods._add_national_buildings` inlined validity check; `EspionageSystem.refine_strength` computes accuracy once; `process_supply` asks for the attrition modifier only when needed.
* `perf.tscn` prints process CPU; `perf_phone.tscn` takes `regional`, `lod=`, `lvl=`, `player`.
### Profile now (modern_world On, ms): _ai about 170 (build search 80, military 62, diplomacy 24, research 14), _pcalc 45-64, _diplomacy 50-60, _economy 50-57, _population 46-51, _quantize 43-49, _supply 28-32, _trade 30, _politics 28-31, _events 25-27, rest about 70. About 700 `Mods.country` rebuilds per turn (about 100 us each, 10 %) come from 13 full `Mods.invalidate` calls (doctrine adoption, ruler death, reforms) plus 5 cache wipes.
### Evaluated and rejected, with numbers
* **Province economy dirty tracking (b)**: a probe (all provinces, consecutive turns, state quantised) found only 7-40 % of provinces with an identical `_province_calc` result (decreasing with the game: 100-450 of 1452), because pop, unrest, devastation and the owner's modifiers move every turn. Savings would be <= 15 ms for a risky protocol: not done.
* **Scoped `Mods.invalidate` under SimLod + keeping modifier entries across rebuilds**: misses 700 -> 300 per turn, about -5 %, but changes trajectories: modern_world 6 seeds x 100 turns wars started 44.2 -> 39.5 (tolerance 6.0, FAIL; the unmodified On had 44.2 vs Off 45.5, ALL PASS). Reverted. (Off cannot use it: stale vs refreshed entries change goldens.)
* **Non-blocking `_pcalc`/`_quantize` for frame slicing (e)**: needs workers and UI to share the state without locking (quantize writes, UI lazily fills `Mods` caches); not safe without UI review, not done. Worst steady slice stays 77-105 ms desktop (about 0.4-0.5 s on a phone, an estimate).
* Trade (c): already every 2nd turn with LOD; no exact incremental scheme found. Threads: shared RNG stream, unchanged.
### Phone estimate (`perf_phone.tscn -- <sc> 8 3,4.5,6 regional lod=auto lvl=2`, Regional scope as Auto picks on phones, LOD level 2)
modern_world: 235 ms mean desktop -> 0.70 / 1.06 / 1.41 s at x3 / x4.5 / x6; medieval_europe 199 -> 0.60 / 0.90 / 1.20 s; world_conquest 183 -> 0.55 / 0.82 / 1.10 s. The <= 600 ms goal holds only at the optimistic x3 factor for medieval_europe / world_conquest. Not measured on a device.
### What 450 ms would need
modern_world Whole world is about 1452 provinces x about 15 passes and 176 countries x about 20 passes of interpreted GDScript, each 3-10 % of the turn. Only a native (GDExtension) port of the per-province passes (pcalc, population, quantize, trade) or region-sharded simulation (Regional scope already does this: 196-260 ms) would get there; further exact micro-work is worth about 5 % per round.
