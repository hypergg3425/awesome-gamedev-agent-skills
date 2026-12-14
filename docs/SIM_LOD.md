# Simulation level of detail (workstream AN)

A deliberate, documented change of simulation results for speed. `Settings > Developer > Simulation detail` = Auto / On / Off (`sim_lod`, EN + TR strings `SET_SIMLOD*`).
* **Off** (or a state without the `sim_lod` key, i.e. every old save and every test that does not ask for it) = exactly the old behaviour. Golden hashes with Off equal v2-dev: modern_world 20 turns 3860791788, medieval_europe 30 turns 686889335 (`tests/golden.tscn -- <scenario> <turns> <seed> off`).
* **Auto** (default) = On for scenarios with 40 or more polities, Off for small ones. **On** = always. The mode is copied from Settings into `state["sim_lod"]` when a turn starts (`Game.end_turn*`), so the state alone decides how it continues (determinism, save/load).

## Tiers (`scripts/systems/sim_lod.gd`, stored in `state["lod"]`, no RNG, no new streams)
Recomputed at the start of every turn (`TurnRun._begin`), from the state only.
| tier | who | detail |
|---|---|---|
| 0 | players; any country in a war (until it ends); countries bordering, allied with or vassal-linked to a player; the 14 largest countries; countries with unrest > 55 or occupied provinces | everything, every turn (the old code path) |
| 1 | neighbours of a tier-0 war participant / player / restless country; countries with more than 14 provinces | full AI; economy and politics updated in full every 2nd turn, light tick in between |
| 2 | everything else (small, peaceful, away from the action) | full update every 4th turn (staggered by tag), light tick in between, AI planning only on due turns, population every 4th turn, relation drift with other far countries 4x rarer |
A country that was tier 0/1 stays out of tier 2 for 5 turns (`hold`, no flapping). A historical event (`SimLod.touch`) does the same. Triggers promote instantly: a war declared on or by a far country makes it tier 0 at the next update (and a not-due country already at war is simulated in full the same turn); `AISystem` runs for any country that is at war.

## Compensation: cached rates for the quiet turns, k-turn steps for the due turn
* **Light tick** (`SimLodTick`, every non-due turn): *economy* integrates the budget cached in the country at the last full update (`EconomySystem.process_turn(..., light=true)`: gold, stockpiles, food, admin, manpower, inflation decay, loans/bankruptcy all use the normal code with the cached budget; AI therefore cannot cheat: it receives exactly the income its last real budget computed); *research* banks `last_points` (the due turn spends the bank exactly as the sum of the skipped turns would have); *politics* moves stability, legitimacy, prestige and war exhaustion with the same formulas towards the targets cached by the last full update (`lod_stab_tgt`, `lod_leg_tgt`). Gold, stability, manpower and research therefore change every turn: nothing is frozen and nothing jumps.
* **Due turn** (k = turns since the last full update, at most 5): the full code runs once. Lerp rates become `1-(1-r)^k` (`SimLod.rate`: class satisfaction, faction influence/loyalty, corruption), faction `low` counters and prestige income move k, construction timers count down k, ruler/family ageing and health recovery use k, and every per-turn hazard (`GameRng.hazard`: ruler/royal death, birth, revolt, uprising, civil war, coup, spy detection) rolls once with `1-(1-p)^k`. With k = 1 all of these are bit-identical to the old arithmetic (`hazard` == `chance`, `rate(r,1)` == r).
* **Population**: provinces of far countries step every 4th turn with 4 turns' worth of growth/decay (`STEP_FAR`), migration every 4th turn with 4x amounts.
* **AI**: a far country plans (economy, research, forces, diplomacy together) on its due turns only; the old micro-state/peace staggering is replaced by the cadence.

## Round 2 (workstream AP): the global steps
* **Tiers** are now player-centred: a war only makes a country tier 0 when it involves a player (or the country is player-linked); other war participants and restless countries are tier 1 (their AI still runs every turn). `TOP_N` 14 -> 8.
* **Trade** is recomputed every second turn (even turns); the odd turn reuses the result kept in `state["trade_lod"]` (saved with the game, `power` keys restored after load), and `_pcalc` skips the provinces of far countries that are not due on those turns (their values are computed on demand).
* **Victory**: the standard victory conditions are evaluated every second turn, a hold counts two. Player defeat, turn limit and objectives still run every turn.
* **Diplomacy**: relation records with one far country drift 2x, with two far countries 4x as rarely (moving as far further).
* **AI**: far countries plan economy/research/diplomacy on due turns, recruitment/fleet/posture on every second due turn; neighbour threat is re-estimated 4x (far) / 2x (tier 1) less often at peace. Far populations step every 8th turn (`STEP_FAR`).
* **Level 2** (`state["sim_lod_lvl"]` = 2, set by `Game` whenever the performance tier is not High, i.e. phones): `TOP_N` 5, BIG 20, cadences 1/3/6, far planning every second due turn. It is measurably less faithful (see PERFORMANCE_REPORT.md, workstream AP: wars started -30 %).
* **Still untouched**: quantisation (cannot skip entries without breaking save -> load equality), province economy of tier 0/1, military movement/battles, supply, naval, events.

## Tests
`tests/t_sim_lod.gd` (tiers, instant promotion, cadence, light ticks smooth and unbiased, hazard/lerp compensation maths, Off = no LOD state, Auto thresholds, save -> load -> continue bit-identical with LOD on, JSON-safe state). Statistics: `tests/lod_equiv.tscn` + `tools/lod_equiv_compare.py`; balance: `tests/sim_balance.tscn -- <scenario> 200 <seed> normal <on|off>`. Results: `PERFORMANCE_REPORT.md` (workstream AN), `AI_BALANCE_REPORT.md`.
