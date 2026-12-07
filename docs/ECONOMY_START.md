# Opening economy calibration (workstream U)

Probe: `godot --headless --path . res://tests/probe_econ.tscn -- [scenario ...] [worst=N]` prints, per scenario, the share of countries (turn-1
`EconomySystem.budget`, after `TradeSystem.compute`, i.e. what a player sees) in food deficit, with a food-import bill above 10% / 30% of income and with a
negative net income. `tests/t_econ_start.gd` asserts the thresholds on all 12 scenarios.

## Findings (before)
* Food was priced at the market price of a *gold* resource (1.2 gold per unit, x1.5 foreign premium) while a head of population pays about 0.004 gold of tax
  per turn but eats 0.97 units of food: any deficit made the import bill many times the whole income (e.g. 70x). The import also had a floor of 200 units.
* `process_turn` treated the whole shortage as imported whenever any import cost existed (the cap only limited the *cost*), so there was never hunger.
* Provinces' population is scaled by fertility (`0.55 + 0.9 fert`) but production was `pop * peasants * fert * 1.9`: low-fertility provinces could never feed
  their own people (45% of countries started in deficit in medieval/third-crusade scenarios).
* Expenses (administration 0.8 * n^1.15 regardless of how small the provinces were, starting buildings placed purely by development, starting armies) exceeded
  the tax base of most small and medium states; 26-74% of countries started with negative net income.

## Changes (all in `scripts/systems/economy_system.gd`, `start_economy.gd`, `scenario_loader.gd`)
| area | change |
|---|---|
| food production | `pop * (peasants*fert*1.9 + SUBSISTENCE_FOOD 0.38)`: herding, fishing, foraging and gardens feed people everywhere; farming on top feeds cities |
| import model | `food_import_qty = min(shortage, 35% of consumption)`, cost = qty x `IMPORT_GOLD_PER_FOOD 0.010` x relative market price (bounded 0.5..3) x 1.5. The 200-unit floor is gone |
| hunger | the part of a shortage that is not imported (cap reached, imports switched off, no market access) reduces `food_ratio` (famine note, stability, population) |
| taxes | `TAX_PER_KPOP` 0.016 -> 0.026 |
| administration | `0.45 * sum(province weight) * n^0.15`, a province weighs `clamp(pop/150, 0.25, 1.5)` (a thinly settled province needs little bureaucracy) |
| domain income | every polity gets `0.6 + 0.12 per province` gold of crown/communal lands and fees (equal for AI and player; counted inside `tax`) |
| start affordability | `StartEconomy.afford` (after armies exist): costliest non-productive starting buildings are not yet built while net < 0 or building upkeep > 45% of income; then army funding eased to 0.8 and the tax rate raised in 0.02 steps up to 0.32 |
| HUD | food chip / economy panel show the **balance** per turn; only a deficit adds how many months the stockpile lasts (1 turn = 1 season = 3 months). A surplus no longer shows a meaningless stock next to a huge number |

No gold or food is granted to anybody: the AI and the player use the same formulas. The AI keeps its rule "stop importing when the bill is far above income".

## Result at the scenario start (seed 1, extended map; share of countries)
| scenario | countries | in food deficit | import bill >10% of income | import bill >30% | net income < 0 |
|---|---:|---:|---:|---:|---:|
| age_of_revolutions | 91 | 11% | 5% | 2% | 5% |
| austerlitz | 108 | 14% | 6% | 3% | 11% |
| early_modern | 125 | 6% | 3% | 2% | 4% |
| fall_of_constantinople | 136 | 9% | 5% | 1% | 5% |
| hundred_years_war | 127 | 9% | 5% | 2% | 5% |
| industrial_era | 88 | 10% | 3% | 1% | 2% |
| july_crisis_1914 | 71 | 8% | 6% | 0% | 0% |
| medieval_europe | 136 | 15% | 6% | 2% | 7% |
| modern_world | 177 | 8% | 2% | 0% | 3% |
| third_crusade | 186 | 11% | 3% | 2% | 10% |
| westphalia | 135 | 10% | 4% | 3% | 9% |
| world_conquest | 53 | 8% | 2% | 0% | 0% |

Thresholds in `t_econ_start`: costly food deficit (deficit and import >10% of income) <= 15%, import bill >30% of income <= 6%, negative net income <= 20%.
Targets were: >= 85% of countries with non-negative food balance or an import bill below 10% of income (met everywhere: worst scenario austerlitz/medieval_europe/july_crisis_1914, 6% costly deficit = 94% fine) and
>= 80% with non-negative net income (met everywhere: worst scenario austerlitz, 11% negative = 89% non-negative).

## Countries that still open in the red (documented "troubled" starts)
The remaining 0-11% are mostly very large, thinly settled polities whose administration cost (e.g. `ABO` with 46 provinces, net about -7 to -14) or whose
standing army (e.g. `ANT` in third_crusade, army 11 against income 9) outweighs a small tax base, plus a few micro-states with a one-turn rounding deficit.
These are left as they are on purpose: they are the scenario's historical underdogs and the player can see the red net income in the HUD. Before the change
26-74% of countries per scenario opened with negative net income and about 45% of medieval/third-crusade countries in food deficit (see Findings).

## AI stability (60-turn AI-only runs, seed 3, `tests/sim.tscn`)
`medieval_europe`, 60 turns, seed 3, all AI. After: 147/149 alive, 46 wars (peak 27 simultaneous), 85 battles; starving (food_ratio<1) 8, ever bankrupt 6, net<0 34 of 147.
Before (baseline tree, no starvation line in the old probe): 197/201 alive, 87 wars (peak 68), 98 battles. Fewer wars and fewer civil-war spawns follow from the sounder
economy; no country snowballs (largest: FAT 47, AMZ 43, HRE 40 provinces). modern_world 60 turns: largest USA 54 provinces, 33 provinces changed hands;
third_crusade: 55 changed hands, largest 31; early_modern: 84 changed hands, largest SPA 52. No crashes or game_over.
