extends TestCase
## Custom map import: a tiny synthetic GeoJSON (2 x 3 grid of squares + a sea) is validated, simplified, written to user://maps,
## registered, selected as the map set, used to build a scenario in the editor model and simulated for 10 turns.

const SET_ID := "t_grid6"

static func _square(x0: float, y0: float, x1: float, y1: float) -> Array:
	return [[[x0, y0], [x1, y0], [x1, y1], [x0, y1], [x0, y0]]]

static func _feature(id: String, ring: Array, extra: Dictionary = {}) -> Dictionary:
	var props := {"id": id, "name_en": id.capitalize(), "name_tr": id.capitalize() + " Eyaleti", "terrain": "plains", "adm0": "TST"}
	props.merge(extra, true)
	return {"type": "Feature", "properties": props, "geometry": {"type": "Polygon", "coordinates": ring}}

static func grid_geojson() -> Dictionary:
	var feats: Array = []
	var terr := ["plains", "hills", "forest", "plains", "mountains", "desert"]
	for r in 2:
		for c in 3:
			var i := r * 3 + c
			# a vertex in the middle of every shared edge to prove shared borders survive simplification
			var x0 := 10.0 + c * 2.0
			var y0 := 45.0 + r * 2.0
			var ring := [[[x0, y0], [x0 + 1.0, y0], [x0 + 2.0, y0], [x0 + 2.0, y0 + 1.0], [x0 + 2.0, y0 + 2.0], [x0 + 1.0, y0 + 2.0], [x0, y0 + 2.0], [x0, y0 + 1.0], [x0, y0]]]
			feats.append(_feature("p%d" % i, ring, {"terrain": terr[i], "pop_m": 1.0 + i}))
	return {"type": "FeatureCollection", "features": feats}

func _cleanup() -> void:
	MapImportLoader.delete_set(SET_ID)
	Defs.use_map_set(Defs.default_map_set)

func test_validation_reports_errors_and_warnings() -> void:
	var r := MapImportLoader.import_text("not json", "bad1")
	ok(not r["ok"] and str(r["errors"][0]).begins_with("IMP_ERR_JSON"), "invalid JSON is reported")
	r = MapImportLoader.import_text(JSON.stringify({"type": "Feature"}), "bad2")
	ok(not r["ok"] and r["errors"][0] == "IMP_ERR_NOT_COLLECTION", "non-collection rejected")
	var g := grid_geojson()
	(g["features"][1]["properties"] as Dictionary)["id"] = "p0"
	r = MapImportLoader.import_text(JSON.stringify(g), "bad3")
	ok(not r["ok"] and str(r["errors"]).contains("IMP_ERR_DUP_ID"), "duplicate id rejected")
	g = grid_geojson()
	(g["features"][2]["properties"] as Dictionary).erase("id")
	r = MapImportLoader.import_text(JSON.stringify(g), "bad4")
	ok(not r["ok"] and str(r["errors"]).contains("IMP_ERR_NO_ID"), "missing id rejected")
	g = grid_geojson()
	g["features"][0]["geometry"]["type"] = "Point"
	r = MapImportLoader.import_text(JSON.stringify(g), "bad5")
	ok(not r["ok"] and str(r["errors"]).contains("IMP_ERR_GEOMETRY_TYPE"), "non-polygon geometry rejected")
	g = grid_geojson()
	g["features"][0]["geometry"]["coordinates"][0][1] = [400.0, 0.0]
	r = MapImportLoader.import_text(JSON.stringify(g), "bad6")
	ok(not r["ok"], "out-of-range coordinate rejected")
	r = MapImportLoader.import_text(JSON.stringify({"type": "FeatureCollection", "features": [grid_geojson()["features"][0]]}), "bad7")
	ok(not r["ok"] and str(r["errors"]).contains("IMP_ERR_TOO_FEW"), "single province rejected")
	r = MapImportLoader.import_text(JSON.stringify(grid_geojson()), "classic")
	ok(not r["ok"] and str(r["errors"]).contains("IMP_ERR_BAD_SET_ID"), "built-in set ids are protected")
	g = grid_geojson()
	(g["features"][0]["properties"] as Dictionary)["terrain"] = "lava"
	r = MapImportLoader.import_text(JSON.stringify(g), SET_ID)
	ok(r["ok"] and str(r["warnings"]).contains("IMP_WARN_TERRAIN"), "unknown terrain is a warning, not an error")
	_cleanup()

func test_import_builds_a_valid_map_set() -> void:
	var r := MapImportLoader.import_text(JSON.stringify(grid_geojson()), SET_ID, "grid.geojson")
	ok(r["ok"], "import succeeds: %s" % str(r["errors"]))
	if not r["ok"]:
		return
	eq(int(r["provinces"]), 6, "six provinces")
	ok(SET_ID in MapImportLoader.list_sets(), "set listed on disk")
	for fn in ["provinces.json", "geometry.bin", "seas.json", "map_meta.json"]:
		ok(FileAccess.file_exists("%s/%s" % [r["dir"], fn]), fn + " written")
	Defs.use_map_set(SET_ID)
	eq(Defs.province_ids.size(), 6, "Defs switched to the user set")
	var p1: Dictionary = Defs.provinces["p1"]
	var nb: Array = p1["adj"]
	nb.sort()
	eq(nb, ["p0", "p2", "p4"], "middle top square touches left, right and the square below")
	ok(not ("p5" in p1["adj"]), "diagonal squares are not adjacent")
	eq(Defs.provinces["p4"]["terrain"], "mountains", "terrain kept")
	ok(bool(Defs.provinces["p0"]["coastal"]), "outer squares are coastal")
	ok(not Defs.provinces["p0"]["sea"].is_empty(), "coastal provinces get sea links")
	var geom := MapGeometry.new()
	ok(geom.load_file(Defs.map_dir() + "/geometry.bin", 6), "geometry.bin loads with the engine reader")
	eq(geom.polys.size(), 6, "six polygon lists")
	var tris := 0
	for pl in geom.polys:
		for poly in pl:
			tris += (poly["i"] as PackedInt32Array).size() / 3
	ok(tris >= 12, "triangulated (%d triangles)" % tris)
	ok(geom.borders.size() >= 7, "shared borders recorded (%d)" % geom.borders.size())
	# shared border vertices stay exact: the midpoint of the p0|p1 edge is still a vertex of both squares
	var mid := MapImportGeom.project(12.0, 46.0)
	var found_p0 := false
	var found_p1 := false
	for poly in geom.polys[0]:
		for v in poly["v"]:
			if v.distance_to(mid) < 0.05:
				found_p0 = true
	for poly in geom.polys[1]:
		for v in poly["v"]:
			if v.distance_to(mid) < 0.05:
				found_p1 = true
	ok(found_p0 and found_p1, "shared border vertices survive simplification")
	_cleanup()

func test_user_set_survives_registry_rescan_and_switching() -> void:
	var r := MapImportLoader.import_text(JSON.stringify(grid_geojson()), SET_ID)
	ok(r["ok"], "imported")
	Defs.user_map_dirs.erase(SET_ID)
	Defs.scan_user_map_sets()
	ok(Defs.has_map_set(SET_ID), "set re-registered from user://maps on startup")
	Defs.use_map_set(SET_ID)
	eq(Defs.map_set, SET_ID, "active set")
	Defs.use_map_set("classic")
	ok(Defs.province_ids.size() > 300, "built-in set intact after switching away")
	Defs.use_map_set(SET_ID)
	eq(Defs.province_ids.size(), 6, "and back")
	_cleanup()

func test_scenario_on_imported_map_runs_ten_turns() -> void:
	var r := MapImportLoader.import_text(JSON.stringify(grid_geojson()), SET_ID)
	ok(r["ok"], "imported")
	Defs.use_map_set(SET_ID)
	var m := ScenarioModel.blank()
	eq(m.def["countries"].size(), 2, "editor model has two countries on the 6-province map")
	var errs := m.validate()
	ok(errs.is_empty(), "model validates: %s" % str(errs))
	var def := m.export()
	eq(str(def["map_set"]), SET_ID, "export records the user map set")
	var s := ScenarioLoader.build(def, str(def["default_player"]), "normal", 5)
	eq(str(s["map_set"]), SET_ID, "state remembers the map set")
	eq(s["provinces"].size(), 6, "six provinces in the state")
	for i in 10:
		var res := TurnManager.end_turn(s)
		ok(bool(res.get("ok", false)), "turn %d resolved" % i)
	eq(int(s["turn"]), 10, "ten turns played")
	ok(Saves.validate_state(s).is_empty(), "state validates after 10 turns: %s" % str(Saves.validate_state(s).slice(0, 2)))
	# save -> load restores the user map set
	Saves.save_slot("t_mapimport", s)
	Defs.use_map_set("classic")
	var l := Saves.load_slot("t_mapimport")
	Saves.delete_slot("t_mapimport")
	ok(l.has("state"), "save with a user map set loads")
	if l.has("state"):
		eq(Defs.map_set, SET_ID, "loading a save switches back to the user map set")
	_cleanup()
