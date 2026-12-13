# AI balance report

All numbers come from `tests/sim.tscn` (every country AI-driven, difficulty normal) and the `ai`, `ai_personalities`, `victory` test suites. **No human play-testing was done**; "balance" here means stability and absence of degenerate outcomes in simulation, not fun or fairness.

## Personalities (9)
aggressive, defensive, expansionist, diplomatic, economic, opportunistic, isolationist, **naval_trade**, **coalition_builder**. Default assignment when a scenario does not name one comes from the government type (merchant republics now map to `naval_trade`; natives are always `isolationist`).
Measured differences (t_ai_personalities, forced on every AI country, early_modern, 2 seeds × 40 turns): naval_trade ends with more ports + trade centres than aggressive and at least as many ships; coalition_builder ends with more alliances than isolationist. Each of the nine runs 24 turns with a valid state.

## Soak runs after this iteration (seed 8, 150 turns, 7 runs in parallel on 4 cores)
| Scenario | Alive at end | Wars started | Battles | Countries with gold < 0 | Countries in debt > 2000 | NaN/inf | State validation |
|---|---|---:|---:|---:|---:|---:|---|
| medieval_europe | 58/59 | 24 | 41 | 1 | 1 | 0 | no problems |
| hundred_years_war | 55/58 | 27 | 16 | 0 | 2 | 0 | no problems |
| fall_of_constantinople | 57/58 | 28 | 13 | 0 | 4 | 0 | no problems |
| early_modern | 65/73 | 39 | 62 | 0 | 1 | 0 | no problems |
| age_of_revolutions | 50/59 | 31 | 46 | 0 | 1 | 0 | no problems |
| industrial_era | 64/70 | 30 | 23 | 3 | 1 | 0 | no problems |
| world_conquest | 51/53 | 26 | 9 | 0 | 1 | 0 | no problems |
No run ended in an early victory (earlier iteration: AI technological/economic wins around turn 25; fixed by the minimum victory turn, hold counter and tech lead rule).

## Known weaknesses
* 1–4 countries per run still end in debt above 2000 gold: the AI avoids persistent bankruptcy only partly.
* Medieval scenarios see few battles (13–41 in 150 turns) and few border changes (6–16): the AI is cautious there; with two thirds of the map being passive generic native states there is little to conquer.
* Naval AI only builds/uses fleets in a simple way because naval combat itself is simplified.
* Difficulty knobs (`DIFF`): skip chance, army-size appetite ("force" 0.7–1.25), planning, war prudence, coalition use, construction appetite; `expert` reads enemy army sizes. No income/manpower/combat bonuses exist (checked by `test_difficulty_changes_decision_quality_not_resources`).
* AI decision explanations for the player are limited to diplomatic acceptance reasons; there is no general "why did the AI do this" log (not implemented).

## v2.7 long-game probe (workstream AH, `tests/sim_balance.tscn`, 200 turns, difficulty normal, every country AI-driven)
Samples every 50 turns: largest empire's share of all provinces, countries in bankruptcy, debt above 2000, wars older than 40 turns, rebel armies, economic/tech leaders. Runs on the 1452-province map; seeds 1-3.
| Scenario (seeds) | Largest empire share, peak | Bankrupt at t=200 (before / after fix) | Debt > 2000 | Wars > 40 turns (peak) | Rebel armies at t=200 |
|---|---:|---|---:|---:|---:|
| modern_world (1,2) | 8% (RUS) | 13 / 169 alive (before fix) | 0 | 1 | 8 |
| medieval_europe (1,2) | 5-6% | 27-35 / ~150 (before fix) | 0 | 3 | 26-30 |
| hundred_years_war (1,2) | 5% | 26 / 140 (before) ; 4 at t=100 vs 10 (after) | 0 | 2 | 15 (before), 5 at t=100 after |
| age_of_revolutions (1,2,3) | 10-12% | 6 | 0 | 2 | 8 |
| early_modern (1,3) | 12-13% | 9 | 0 | 2 | 8 |
| industrial_era (3) | 16% (GBR) | n/a | 0 | n/a | n/a |
Findings:
* **No snowballing**: nobody exceeds 16% of the provinces by turn 200 (never 60% at turn 100). Roughly half the map is held by passive native/minor states.
* **Mass bankruptcy**: no large state defaults and nobody has debt above 2000, but the number of countries in default grew steadily (up to ~20% of alive polities in medieval scenarios). They are all 1-3 province remnants whose income is about 1 gold while upkeep is 3-17. Cause: the AI recruited against a 10-gold income floor, and its "disband when broke" rule required gold < 0, which never holds after the loan/default step, and ignored wars. Fixed in `ai_system.gd` (`_military`): upkeep share uses real income; broke = debt, default or negative gold; a state in default may disband even at war. After the fix: hundred_years_war t=100 bankrupt 10 -> 4, rebel armies 10 -> 5.
* **Premature AI victory (real defect)**: Qing started age_of_revolutions with 45% of world income (4.7x the runner-up) and industrial_era with 2.4x, and rapidly out-researched a stagnant world (others stay at level 3.0 for 60+ turns), so the default thresholds (economic 40%/3x, technological 3.8) were met at the first allowed turn and the game ended at turn 76-77 in every seed. Thresholds are now era-appropriate data: age_of_revolutions `econ_share` 0.65, `tech_avg` 5.5; industrial_era `econ_share` 0.5, `tech_avg` 7.5. After the change both scenarios run the full length (industrial_era ends at turn 194 by score). Guarded by `t_victory_start`.
* **Crash fixed** (naval_system `_process_raids`): an escort hunt disbands a raider fleet that is still listed in the zone index, so the next country read a missing army (seen in modern_world seed 2, turn ~100-150).
* Stuck wars: at most 1-3 wars older than 40 turns at any sample; none persisted across samples.
* Rebel armies stay below ~30 at turn 200 and never hold provinces (rebel_provs 0 in every sample).
* Golden hash: `tests/golden.tscn` stores no reference value (it is a before/after comparison tool); the AI change alters AI behaviour from the moment a state is in debt, so hashes taken before this branch are not comparable. Not regenerated.
* Open: the rest of the world's research is slow (average level flat for 60 turns); not tuned here.

## Workstream AN: simulation LOD balance probe (`tests/sim_balance.tscn`, 200 turns, difficulty normal, all AI, seeds 1-3, extended map; off = full detail, on = SimLod)
| Scenario | alive off / on | largest empire share (peak) off / on | bankrupt at t=200 off / on | debt > 2000 | wars > 40 turns off / on | rebel armies off / on |
|---|---|---|---|---:|---|---|
| modern_world | 165.0 / 164.7 | 8% / 8% | 9.0 / 8.7 | 0 / 0 | 0.3 / 0.0 | 2.0 / 1.7 |
| medieval_europe | 161.7 / 166.0 | 5% / 6% | 25.7 / 28.3 | 0 / 0 | 1.3 / 1.3 | 26.0 / 33.0 |
| hundred_years_war | 137.0 / 138.3 | 5% / 5% | 19.3 / 17.7 | 0 / 0 | 1.7 / 1.0 | 18.3 / 16.3 |
| age_of_revolutions | 81.3 / 81.7 | 13% / 13% | 4.0 / 4.0 | 0 / 0 | 0.7 / 1.7 | 3.0 / 6.0 |
| early_modern | 123.0 / 120.0 | 12% / 11% | 11.7 / 8.7 | 0 / 0 | 0.0 / 0.3 | 13.7 / 12.7 |
| industrial_era | game ends before t=200 in both modes; peak share 16/17/16% (GBR) off vs 16/16/14% on | | | | | |
No snowballing, no new bankruptcy trend, no stuck wars; the largest difference is rebel armies in medieval_europe (26 -> 33) and age_of_revolutions (3 -> 6), small absolute numbers from far micro-states whose uprising checks run on due turns. Statistical equivalence over 100 turns (6 seeds, 3 scenarios): PERFORMANCE_REPORT.md, workstream AN.
