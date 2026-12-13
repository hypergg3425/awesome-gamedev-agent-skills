# Fog of war and army tokens (workstream O)

Information-only feature: the simulation and the AI never read it. The map itself (ownership, borders, cities) stays
known; only *foreign armies and fleets* outside the viewer's sight are hidden.

## Modes (workstream AD) and rules (`scripts/systems/vision_system.gd`)
Setting `fog_mode` (Settings > Gameplay): `off` / `standard` (default) / `strict`. The old boolean `fog_of_war` is migrated on load
(on -> standard, off -> off). `VisionSystem.mode` mirrors it (set by `Settings.apply_runtime`); the signature of the vision cache
includes the mode. Owner's requirement: "I see my neighbours' units 1-2 land provinces from me; of my allies I see their land and
units, not their neighbours."

| Source | Standard | Strict |
|---|---|---|
| own owned / controlled province | itself + 2 hops (+1 with a fort level >= 3) | itself + 1 hop |
| own army | its province + 2 hops (+1 for a land general with tactics >= 7) | its province + 1 hop |
| ally, vassal, overlord: owned / controlled provinces and the provinces their armies stand in | exactly those provinces (0 hops) | same |
| modifier `vision_range` | +N hops on the viewer's own reach and on spy seeds | same |
| espionage | level >= 2 the target's capital + 1 hop, level >= 4 the whole target | same |
| own fleets | foreign fleets in ports of the sea zones where the viewer's own fleets sit (separate naval set) | same |
| ally / vassal / overlord fleets | only the port they stand in (like allied armies); never the rest of their sea zone | same |

A hop is a land neighbour or the far shore of a strait. Allies therefore reveal their whole territory and every unit inside it, but
never the ring around it: an enemy army standing next to an ally's border is not visible through the ally. Truce partners and
non-allied neighbours are seen only through your own reach. API: `compute`, `visible_set`, `is_visible`, `army_visible`,
`armies_seen_at`, `approx_range`, `fog_active`, `setting_on`, `mode_from_legacy`. Cache in `state["_c"]["vision"]` (never saved),
keyed by viewer and a signature (turn, mode, army locations, ownership counts, spy levels, modifier).

Fog is on only for a live human player (`fog_active`): observers, editor and AI-vs-AI runs see everything. Fog never influences the
simulation or the AI (`tests/t_fog_modes.gd` hashes five turns under all three modes). FogIntel (exact strength for allies / vassals /
overlord, "seen" for armies in sight, "last" and ghost markers from the memory, "unknown"), the military and naval map modes, battle
flashes, province army lists, the Regional map scope (outer-world armies do not exist, so nothing leaks from them) all read these sets.

## What is hidden
Map tokens (`MapMarkers.army_tokens` never creates hidden ones), province panel / long-press army lists, march and battle
animations, battle flashes and sieges on the map, the military map mode and naval sea tint, and the exact regiment count
of foreign countries in the diplomacy panel (shown as "about lo-hi" unless own / allied / vassal / overlord).
Battle reports and notifications were already limited to the player's own battles; distant battles are no longer flashed.

## Tokens (`scripts/map/army_token_painter.gd`)
Heater-shield banner in the owner colour, crossed swords (land) or ship (fleet), count badge. Rim: gold own, green ally,
red hostile, dark other; selected token glows. Stacked tokens in a province fan out (own first). Zoom < 0.6: small dots; badge
from zoom 0.9; size follows `MapZoom.marker_scale`. Long-press / tap hit radius stays 26 px (52 px target) in `gesture_layer.gd`.

## Audit (workstream AC)
`scripts/systems/fog_intel.gd` is the single provider of foreign-strength information:
* `strength(viewer, target)` -> exact (self / ally / vassal / overlord), seen (armies currently in sight, "about lo-hi"), last (last sighting with its turn) or unknown ("Bilinmiyor"). The diplomacy panel no longer uses `AISystem.visible_strength` (pop-based rumour, 2-hop radius).
* `safe_power` orders country lists (diplomacy, dynasty, espionage) without the military term for strangers.
* Memory in `state["intel"][viewer]` (saved, never read by the simulation): last sighting per country and ghost markers (faded token with "?") at the last known position; a ghost is dropped when the spot is seen empty or after 24 turns.
* Leaks closed: naval map mode and legend (sea control was computed from hidden fleets of partly visible zones), military map mode (fort shading of unseen land), siege sparks at unseen sieges, country-list ordering by true military power, the diplomacy strength figure. Vision now also crosses straits (far shore next to own land).
* `tests/t_fog_leaks.gd` (modern_world, medieval_europe, world_conquest): triples/relocates/adds every unseen foreign army in a copy of the state and requires every UI provider (tokens, province lists, strengths, ordering, ghosts, military and naval modes, legends, sea tint, battle flashes) to be byte-identical; radius check against an independent BFS; ghost and battle-visibility rules.
* Not covered by automated tests: panel widgets themselves (they only call these providers) and the tutorial text (mentions own armies only). Settings shows a three-way choice with a one-line hint (`SET_FOG_HINT`).
