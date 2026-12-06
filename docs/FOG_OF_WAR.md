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
