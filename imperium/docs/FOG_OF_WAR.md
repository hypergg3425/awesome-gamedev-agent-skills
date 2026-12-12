# Fog of war and army tokens (workstream O)

Information-only feature: the simulation and the AI never read it. The map itself (ownership, borders, cities) stays
known; only *foreign armies and fleets* outside the viewer's sight are hidden.

## Rules (`scripts/systems/vision_system.gd`)
Viewer shares sight with itself, allies, vassals and its overlord. Visible provinces are:
* every owned or controlled province plus its neighbours (1 hop); forts of level >= 3 see 2 hops;
* every army's province plus neighbours; a land general with tactics >= 7 sees 2 hops;
* the country modifier `vision_range` (extra hops; tech / building effects may grant it);
* espionage: network level >= 2 reveals the target's capital region, level >= 4 the whole target;
* fleets watch their sea zone: foreign fleets in ports of that zone are visible (separate "naval" set).

Truce partners and non-allied neighbours are seen only through border adjacency. API: `compute`, `visible_set`,
`is_visible`, `army_visible`, `armies_seen_at`, `approx_range`, `fog_active`. Cache in `state["_c"]["vision"]` (never saved),
keyed by viewer and a signature (turn, army locations, ownership counts, spy levels, modifier). Cold recompute on the
1452-province extended map is 2-4 ms (tests/t_vision.gd prints it; asserts < 5 ms average).

Fog is on only for a live human player (`fog_active`): observers, editor and AI-vs-AI runs see everything. The Settings
toggle `fog_of_war` (Gameplay section, default ON) switches it off for everyone.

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
* Not covered by automated tests: panel widgets themselves (they only call these providers) and the tutorial text (mentions own armies only). Settings shows the rules (`SET_FOG_INFO`); there is no Off/Standard/Strict choice (only the existing on/off toggle).
