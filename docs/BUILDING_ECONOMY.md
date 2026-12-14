# Building economy: money buildings that pay back

Owner complaint: buildings that should make money (market, tax office, workshop, port, trading center, bank ...) lost gold on a normal province
and could not be built profitably. This document records the measurement, the cause, the fix and the before / after numbers.
Measure it yourself: `godot --headless --path . res://tools/building_roi.tscn -- <scenario|all> [level=1] [buildings=a,b] [samples=24]` (source: `tools/building_roi.gd`).

## Cause (measured on v2-dev)

* Gold effects were multiplicative (`tax_mult` +5..15 %) on a tiny base: the median owned province of medieval_europe pays 0.6 gold/turn tax, of world_conquest 4.0, while the
  building upkeep was flat (0.5-0.7 per building). Net per turn was negative for every economic building on the median province.
* Province populations span ~150x within one scenario and ~30x between eras (median owned province: 39 third_crusade, 66 medieval_europe, 361 world_conquest, 3417 modern_world), but
  gold costs and upkeep were the same everywhere.
* `trade_power` produces **no gold** by itself. It only makes a province a trade hub (power >= 1) and shortens routes (`TradeSystem.compute`); a province's `commerce` is paid out at 100 %
  of the route value when a hub is reachable and 40 % otherwise. A trading center / port next to an existing hub therefore added nothing and cost upkeep.
* mine / farm / sawmill: their yield is real but is **not gold**: food (it replaces food imports, `IMPORT_GOLD_PER_FOOD` = 0.01 gold per unit) and materials (iron, stone, wood ...). Materials turn into gold
  only when the stock exceeds `reserve_target` and the country has market access (sold at 60 % of the market price, `export_value`); otherwise they feed construction and units. At the base prices a mine
  is worth about +0.7..2.4 gold/turn of material, a farm +0.3..0.9 of food, against 0.8 / 0.2 upkeep. These are supply buildings, so they are deliberately left outside this change (the probe prints
  the value as `materials value/turn`).

## Fix

New local effect `flat_gold` (EN "Gold per turn", TR "Tur başına altın"), implemented in `scripts/systems/building_economy.gd`, hooked into `EconomySystem._province_calc` and `ConstructionSystem.can_build`:

* A building with `flat_gold` is a *money building*. Its gold cost, its upkeep and its flat yield are all multiplied by one **size factor** `clamp(sqrt(pop / 500), 0.2, 3.0)` of the province
  (so payback is nearly independent of province size and of era, instead of a hopeless ratio on small provinces and a runaway on huge ones). Material costs are unchanged.
* The yield is `flat_gold * level * size factor`, scaled by stability and devastation like tax, added to the province's `tax` (so the owner's faction tax factor applies) and exempt from the
  overextension tax penalty (otherwise overextended states, the common AI case, never recoup it). The multiplicative effects (`tax_mult`, `prod_mult`, trade routing) are unchanged and come on top.
* `flat_gold` per level is generated as `upkeep + gold_cost / target_payback` (`tools/gen_data.py` `flat_gold()`, `tools/gen_modern_buildings.py` `_PAYBACK`): basic 25-32 turns
  (market 25, workshop 28, port 28, tax office 32), advanced 40 (trading center, bank, stock exchange, power plant 36, oil refinery, container port, financial district, tech park 40, industrial park 36, nuclear plant 45, solar and wind park 50).
  The remaining effects (tax_mult etc.) make the measured payback shorter than the target on rich provinces.
* Levels: a higher level costs 1 + 0.8 (L-1) times more but adds the same yield, so upgrades pay back more slowly (about 28-35 turns for the basic buildings at level 2, 40-50 at level 3, world_conquest). That is intended: diminishing returns.
* UI: the build list of a province shows `Expected: +2.1 gold/turn, pays back in ~15 turns` (or `... does not pay back here`) under the cost of every money building, computed for that province
  (`Fmt.building_roi_line` -> `BuildingEconomy.estimate`: province tax, production, flat gold and upkeep, scaled by the owner's tax factor and overextension; trade routing is not included).
* AI: unchanged logic and rules. It reads costs through `can_build` and divides its score by the (now size-scaled) gold cost, so it builds money buildings on small provinces more readily. No cheats.

## Before / after (level 1, net gold per turn of the owner's whole budget, payback = gold cost / net)

Before (v2-dev, the owner's probe: the 12 largest provinces of the player's country): medieval_europe (ENG) market -0.45, tax office -0.53, workshop -0.65, port -0.78 gold/turn (never pay back), trading center and bank not buildable;
world_conquest (GBR): market 38 turns, tax office 13, workshop 24, port ~0 (2769), trading center -1.4 (never), bank 98, mine -0.78, farm -0.18.

After (tool, 24 provinces spread over the population range of every country, payback p10 / median / p90 in turns):

| building | medieval_europe | early_modern | world_conquest | modern_world |
|---|---|---|---|---|
| market | 21 / 23 / 25 | 17 / 19 / 22 | 14 / 15 / 19 | 11 / 15 / 18 |
| tax office | 26 / 28 / 31 | 21 / 24 / 27 | 16 / 19 / 23 | 12 / 17 / 22 |
| workshop | 23 / 25 / 27 | 18 / 21 / 24 | 14 / 16 / 21 | 10 / 15 / 19 |
| port | 25 / 27 / 28 | 19 / 24 / 26 | 17 / 19 / 26 | 14 / 15 / 19 |
| trading center | 40 / 40 / 40 | 28 / 36 / 36 | 28 / 28 / 32 | 23 / 28 / 32 |
| bank | 35 / 39 / 40 | 27 / 33 / 36 | 25 / 27 / 31 | 20 / 26 / 30 |
| stock exchange | 40 / 40 / 40 | 28 / 36 / 36 | 28 / 28 / 32 | 23 / 28 / 32 |
| power plant | | 25 / 30 / 32 | | 16 / 23 / 27 |
| container port | | 28 / 35 / 38 | | 22 / 22 / 27 |
| financial district | | 28 / 35 / 36 | | 22 / 27 / 31 |
| tech park | | 28 / 34 / 36 | | 20 / 26 / 31 |
| industrial park | | 25 / 29 / 32 | | 16 / 22 / 27 |
| nuclear plant | | 31 / 38 / 41 | | 22 / 29 / 35 |
| solar and wind park | | 35 / 43 / 45 | | 26 / 34 / 39 |

Net gold per turn, median province, level 1: medieval_europe market +0.9, bank +1.5; world_conquest market +2.1, bank +3.2, stock exchange +5.4; modern_world market +2.2, financial district +15.7.
Fastest anywhere in the probes: 10 turns (modern_world workshop p10); `tests/t_building_roi.gd` enforces >= 8 turns everywhere, a positive net on every sampled province, and a median payback <= 40 (basic) / 55 (advanced) in medieval_europe, early_modern, world_conquest and modern_world.
The slow tail is a province whose owner is overextended or has a low tax factor / unrest (up to ~50-80 turns); it never goes negative.

## 200-turn AI-vs-AI balance (tests/sim_balance.tscn, normal, seeds 1 and 2, before = v2-dev, after = this branch)

| scenario / seed | bankrupt countries at t=200 (before -> after) | median AI treasury (before -> after) | top land share | econ share of leader (before -> after) |
|---|---|---|---|---|
| medieval_europe 1 | 27 -> 24 | 59 -> 175 | 0.05 -> 0.05 | 0.18 -> 0.13 |
| medieval_europe 2 | 18 -> 29 | 77 -> 183 | 0.05 -> 0.05 | 0.18 -> 0.09 |
| early_modern 1 | 6 -> 7 | 662 -> 2122 | 0.11 -> 0.11 | 0.24 -> 0.19 |
| early_modern 2 | 18 -> 8 | 297 -> 2071 | 0.12 -> 0.14 | 0.27 -> 0.18 |
| modern_world 1 | 9 -> 9 | 1760 -> 2859 | 0.08 -> 0.08 | 0.16 -> 0.15 |
| modern_world 2 | 10 -> 11 | 1413 -> 3025 | 0.07 -> 0.07 | 0.17 -> 0.15 |
| industrial_era 1, 2 (score victory at turn 194 both before and after; sample t=100) | 2, 3 -> 2, 3 | 1053, 1312 -> 2615, 2641 | 0.16, 0.14 -> 0.14, 0.13 | 0.28, 0.31 -> 0.27, 0.26 |

No scenario snowballs: land share of the leader and its share of world income are equal or lower, the leader / runner-up income ratio is lower (early_modern 4.4 / 3.9 -> 3.0 / 2.7).
Bankruptcy is unchanged overall (sum of the six t=200 runs 88 -> 88; medieval_europe seed 2 is worse, 18 -> 29, early_modern seed 2 better, 18 -> 8).
AI treasuries are higher (median 1.3x-7x, the richest state +0-30 %): AI countries build more money buildings (money-building levels +55 % in medieval_europe, +22 % in early_modern, +10 % in modern_world, at 100 turns) and do not spend all of the extra; the idle-treasury leak
(`EconomySystem.process_turn`) still caps hoards at ten times income. Not changed here; if hoarding is judged too high the AI's spending (research / army) is the lever, not the building numbers.

## Golden hashes (tests/golden.tscn; they change on purpose)

| run | v2-dev (da9da99) | this branch |
|---|---|---|
| modern_world 20 turns | 3860791788 | 977085825 |
| medieval_europe 30 turns | 2048407955 | 3753413584 |

(The medieval_europe value quoted in older reports, 686889335, no longer reproduces on v2-dev da9da99 itself.)
