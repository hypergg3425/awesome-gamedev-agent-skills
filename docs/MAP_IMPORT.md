# Custom map import

`MapImportLoader` (scripts/data/map_import_loader.gd, helpers in map_import_geom.gd) converts a GeoJSON `FeatureCollection` into a **map set** under
`user://maps/<id>/` in exactly the format of `data/map`: `provinces.json`, `geometry.bin`, `seas.json`, `map_meta.json` (plus an empty `features.json`).
`Defs` registers every directory found under `user://maps` at startup (`Defs.scan_user_map_sets`) and after an import
(`Defs.register_user_map_set`), so `Defs.use_map_set(id)`, scenarios (`"map_set": "<id>"`), saves and the editor all work with user sets exactly as with
`classic` / `extended`.

## Input
* Features of type `Polygon` or `MultiPolygon`, WGS84 longitude/latitude. Holes are ignored (warning).
* `properties`: `id` (required, cleaned to `[a-z0-9_]+`, unique), `name_en` or `name`, `name_tr`, `terrain` (plains, hills, mountains, forest, desert, jungle, marsh,
  steppe, arctic; unknown -> plains with a warning), optional `adm0`, `culture`, `coastal` (bool override), `pop_m`, `fert`, `iron`, `stone`, `coal`, `wood`, `lux`.
* A feature with `properties.sea = true` is a named sea instead of a province; without one a single surrounding sea is created.

## Pipeline
validate (errors abort, warnings continue) -> Miller projection (same scale as the built-in maps) -> adjacency from **shared polygon edges** (exact coordinate match
at 1e-5 degrees, so neighbouring features must share vertices) -> Douglas-Peucker simplification (0.15 degree tolerance) that never touches borders shared with a
neighbour -> ear-clipping triangulation -> borders / coasts as merged polylines -> sea links (up to 3 nearest non-touching coastal provinces within 1800 km) -> files.
Limit: 1500 provinces. Messages are `KEY[:detail]` strings (`IMP_ERR_*`, `IMP_WARN_*`, localised EN/TR).

## Editor
Scenario editor -> Info tab -> *Map set* card: choose a built-in or imported set (starts a new scenario on it) or *Import map (GeoJSON)*, which opens a `FileDialog`
(rooted in `user://imports` on touch devices, the file system on desktop), reports errors/warnings and offers to start a scenario on the new map.

## Tests
`t_mapimport`: validation errors and warnings, import of a synthetic 2x3 grid (adjacency, terrain, coast flags, sea links, `geometry.bin` readable by `MapGeometry`,
shared vertices preserved), registry rescan and switching, editor model + `ScenarioLoader.build` + 10 turns + save/load with a user map set.

## Not done
Rivers/passes are not imported (empty `features.json`); the scenario `provinces` patterns of built-in scenarios do not apply to user sets (author with the editor);
the importer does not repair non-matching shared borders (provinces whose borders do not share vertices are simply not adjacent: a warning-free silent result, check
the adjacency in the editor).
