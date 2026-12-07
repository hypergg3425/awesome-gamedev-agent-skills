# Performance notes (workstream G)

Measured headless on a shared 4-core Linux VM (other agents running), desktop CPU, GDScript, `tests/perf.tscn` (mean over 12 AI-vs-AI turns from the
scenario start, no player; `IMPERIUM_MAP_SET=extended` selects the 600-province map). Phase names are those of `TurnManager` (ms per turn).
Numbers are noisy by +-10%. Mobile was not measured.

| scenario / map | countries | before (mean, worst) | after (mean, worst) | after: ai / military / economy / population / end | save / load |
|---|---:|---|---|---|---|
| world_conquest / classic | 53 | 590 / 840 | 491 / 584 | 192 / 36 / 127 / 81 / 32 | 64 / 94 ms |
| medieval_europe / classic | 136 | 543 / 646 | 551 / 709 | 190 / 33 / 150 / 73 / 62 | 138 / 211 ms |
| world_conquest / extended | 53 | 806 / 919 | 771 / 847 | 235 / 51 / 234 / 171 / 47 | 76 / 96 ms |
| medieval_europe / extended | 136 | 932 / 1124 | 780 / 873 | 219 / 46 / 200 / 109 / 138 | 204 / 366 ms |

**Target (<0.6 s) is met on the classic map for world_conquest (0.49 s) and just on medieval_europe (0.55 s, worst turn 0.71 s). It is NOT met on the
600-province extended map (0.77-0.78 s).** The extended map has about 1.5x the provinces, and every per-province phase scales with it.

## Per-subsystem profile (`tests/perf_detail.tscn`, medieval_europe, extended map, ms per turn, before the changes)
ai.run 211 · trade.compute 124 · diplomacy 87 · GS.quantize 77 · population 70 · economy (process_turn) 55 · politics 48 · victory 43 · military 42 ·
SimExt.economy_phase 32 · events 17 · tech 9. The AI (one decision pass per country) is the largest single block; trade routing and diplomacy follow.

## Changes made (results unchanged; `t_save`, `t_save2` (150-turn identical hash), `sim_ext`, `economy`, `economy2`, `events` all pass)
* `GS.quantize`: iterates dictionaries without copying the key list and writes a value back only when snapping changed it (was ~77 -> ~70 ms).
* `TradeSystem`: the static neighbour/sea-link edge lists used by the route search are cached per map set instead of rebuilt for every heap pop, and
  `edge_ok` short-circuits provinces of one country (no war/embargo/blockade can apply inside a country). Gain is within measurement noise on the
  profile above (~5 ms); the real cost of `trade.compute` is the payout loop (province_calc, path walk).

## Remaining hot spots (not done)
* `GS.at_war` scans every war dictionary on each call and is used inside the AI, trade and diplomacy loops; a per-turn cache keyed on the war list
  would help but needs invalidation at every war start/end/join, so it was left alone.
* AI evaluation per country (`AISystem.run`) re-derives neighbour sets and threat estimates; sharing them per turn in `state["_c"]` is the best next step.
* `DiplomacySystem.process_turn` (87 ms) and `VictorySystem.snapshot` (43 ms) could run on alternating halves of the countries; not done because
  that changes behaviour and needs new balance runs.
* Save size: ~1.5 MB JSON for 136 countries on the classic map; load 0.2-0.37 s.

# Workstream K: second optimisation pass (results unchanged)

Method: `tests/golden.tscn` hashes the whole state after 30 AI-only turns; the hash was identical to the pre-change commit (2c1e930) for world_conquest and
medieval_europe on the extended map after every optimisation step (3545923949 / 2631074387), so only speed changed. `tests/perf_ai.tscn` times the AI phases.

| change | where |
|---|---|
| `GS.at_war` / `wars_of` read a per-turn war index in `_c` (invalidated by `GS.wars_dirty` at every war start/join/leave/end) instead of scanning all wars (15k calls/turn) | gs.gd, diplomacy_system.gd |
| per-owner army index (`GS.armies_by_owner`, `armies_dirty` on create/disband/re-own) for `armies_of`, `country_regiments`, army upkeep | gs.gd, unit_util.gd, economy_system.gd |
| trade Dijkstra on integer indices, packed-array heap, same-country edges skip `edge_ok` | trade_system.gd |
| `Mods.province` cache validated on every call against the building set and development (never stale, no invalidation needed) | mods.gd |
| victory progress aggregates (world income, top-2 incomes/tech) computed once per turn instead of per country (O(N^2) -> O(N)) | victory_system.gd |
| relation quantisation fast path; sorted relation keys and split pairs cached; opinion drift without per-pair allocations | gs.gd, diplomacy_system.gd |
| per-owner unrest inputs, constant class weights; AI `near_set` cached and shared by threat scans; tech availability without per-tech dictionaries; espionage candidates from the border index | population_system.gd, ai_system.gd, tech_system.gd, espionage_system.gd |
| overlay: redraw coalesced to 30 Hz and province labels skipped while the camera moves; cheap rejection before dictionary lookups in the label pass | map_view.gd, map_overlay.gd |

## Measurements (extended map, mean of 12 AI-only turns, headless desktop, shared 4-core VM)
Same-session A/B on a *slow* moment of the machine (other agents running): baseline commit 2c1e930 vs now, ms/turn:

| scenario | baseline | now | change |
|---|---:|---:|---:|
| world_conquest (53) | 1031 | 741 | -28% |
| medieval_europe (136) | 1015 | 707 | -30% |

On the earlier, faster moment of the same machine (baseline 777/806 ms measured with the same tool) the optimised build measured **587 / 578 ms** (world_conquest / medieval),
i.e. below the 0.6 s target, but with the machine in its slow state it is 0.71-0.74 s. **So the <0.6 s goal is met only when the machine is not loaded; the relative gain
(about 30%) is the reliable number.** The remaining per-phase costs (medieval, ms): AI ~140, economy+trade ~210, population ~120, diplomacy/events/victory ~120.

## Mobile
* Startup (desktop headless): engine + autoloads ready at ~0.8 s (an empty project: 0.04 s) — dominated by GDScript class registration; JSON data loads are 1-3 ms and map set loading 25-40 ms. Loading `campaign.tscn` costs 0.5-0.65 s the first time. Not measured on a device.
* Map overlay: a redraw walks all labels/markers; during pan/pinch/inertia it is now limited to ~30 redraws per second and the province-label pass (the densest) is skipped until the camera stops. `tests/map_shots.tscn` still prints the overlay draw cost.
* **Phone proxy (an estimate, not a measurement):** `tests/perf_phone.tscn` multiplies the measured turn time by 3 / 4.5 / 6. With a 0.7 s desktop turn that gives worst turns of 2.6 / 3.9 / 5.2 s, i.e. the "<2 s worst case on a phone" goal is **not** shown to hold on the 1062-province map; on the 410-province classic map (about 0.5 s) a 3x phone would be borderline. Real devices were never available.

## Workstream U update
Turn-time levers (targeted mod invalidation, drift period, vassal index, AI calm skip, population staggering), numbers and changed golden hashes: see PERFORMANCE_REPORT.md, section Workstream U. Economy start calibration: docs/ECONOMY_START.md.
