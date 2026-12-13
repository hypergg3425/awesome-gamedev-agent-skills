# Map scope (Regional / Whole world)

Large scenarios can be played on a **theatre** instead of the whole map. Implementation: `scripts/systems/region_scope.gd`.

## Selection (`RegionScope.select`)
1. Seeds: the human players (hot-seat: all of them).
2. Every polity whose capital lies in the same UN sub-region as a player (`provinces.json` `subregion`), closed over overlord/vassal links.
3. While the theatre holds fewer than 12 % of all provinces it grows by neighbour rings (land borders and straits).
4. One more neighbour ring is added, polities with the longest shared border first, while the theatre stays under 30 % of the map.
Typical result on the 1452-province map: 435-450 provinces, 23-50 polities (USA 23, FRA 32, CHN 31 polities on modern_world).

## State
`state["scope"] = {mode, in, anchors, prov_in}`; outer countries carry `outer: true`, outer provinces `outer: true`. A missing record is Whole world (old saves load unchanged; `RegionScope.migrate` only drops stray flags). `validate_state` calls `RegionScope.validate`.

## Outer world = frozen frontier
The theatre edge (playable land next to the backdrop) is drawn with its own amber border class (`BorderLines.CLS_FRONTIER`); the backdrop is dimmed more strongly.
* `GS.alive_countries` excludes outer countries, so AI, economy, politics, events, tech, diplomacy upkeep and victory never touch them.
* Province loops (population, migration, province calc, demand, sieges, diplomacy index) use `RegionScope.active_pids`; trade is clipped (outer provinces are unowned for routing and payouts); quantisation skips outer entries.
* Armies/fleets of outer polities are deleted at start, inner armies on outer land go home, wars lose outer participants (a war that loses a side is removed), occupation across the border is undone. Alliances with outer polities stay on paper but cannot be called.
* Outer land cannot be entered (`MilitarySystem.can_enter`, naval paths, `MOVE_ERR_OUT_OF_THEATRE`), war/diplomacy with outer polities is refused (`WAR_ERR_OUT_OF_THEATRE`), events never target them. The frontier is permanent; **the scope does not expand during play** (not attempted: it would need unfreezing a polity mid-game).
* Objectives needing outer provinces/targets are not offered (`ObjectivesSystem.out_of_scope`); territory victory counts the theatre only (`VictorySystem.total_provinces`), which makes the percentage easier than on the whole map.
* Test: `tests/t_region.gd` shows the outer provinces/countries byte-identical after 25-30 turns on four scenarios.

## Rendering
Outer provinces are one dimmed flat colour per polity in every map mode, with no labels, cities, tokens or internal borders (border class `CLS_HIDDEN`); the camera is limited to the theatre bounds (+4 %). Taps on outer land only show a toast. Provinces are still one shared mesh (no merged sprite), so GPU saving comes from camera limits and fewer overlay items, not fewer vertices. Overseas provinces of a theatre polity stretch the camera bounds.

## UI and settings
Country-select screen: "Map scope" with Regional / Whole world buttons, speed hint and counts, with the outer world dimmed live in the preview. Settings > Performance "Map scope (new games)": Auto / Regional / Whole world. Auto (`RegionScope.resolve`): High tier goes Regional from 130 authored polities (modern_world, medieval_europe, fall_of_constantinople); Balanced/Low phones from 40. `Game.new_game(..., scope)` defaults to "world" so tests are unchanged.

## Measured (desktop, 4 shared cores, `tests/perf.gd`, extended map, mean ms/turn over 8 turns)
See PERFORMANCE_REPORT.md.
