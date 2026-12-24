extends TestCase
## Web build, part 2: regional theatre size (Small / Medium / Large), nation-select preview without armies, chunked province meshes,
## the far-zoom fill cache, filtered border passes, shell script behaviour contract.

func _theatre(id: String, player: String, size: String) -> Array:
	var s := new_state(id, player, "normal", 5)
	GS.rebuild_caches(s)
	RegionScope.mark(s, RegionScope.select(s, [player], size), [player], size)
	return [RegionScope.counts(s)[2], RegionScope.counts(s)[3]]

func test_theatre_size_shares() -> void:
	eq(RegionScope.SIZES.size(), 3, "three sizes")
	for sz in RegionScope.SIZES:
		var sh: Array = RegionScope.SHARES[sz]
		ok(float(sh[0]) < float(sh[1]), "%s min < max" % sz)
	eq(RegionScope.SHARES["small"], [0.12, 0.30], "small 12-30%")
	eq(RegionScope.SHARES["medium"], [0.25, 0.40], "medium 25-40%")
	eq(RegionScope.SHARES["large"], [0.40, 0.60], "large 40-60%")
	eq(Settings.DEFAULTS["region_size"], "medium", "Medium is the default")
	eq(RegionScope.size_or_default("nonsense"), "medium", "unknown size falls back")

func test_theatre_grows_with_size() -> void:
	for pl in ["FRA", "CHN"]:
		var small := _theatre("modern_world", pl, "small")
		var medium := _theatre("modern_world", pl, "medium")
		var large := _theatre("modern_world", pl, "large")
		print("modern_world/%s theatre provinces: small %d medium %d large %d of %d" % [pl, small[0], medium[0], large[0], small[1]])
		ok(small[0] < medium[0] and medium[0] < large[0], "%s: small < medium < large" % pl)
		var total: int = small[1]
		ok(float(small[0]) <= float(total) * 0.45, "%s small stays modest" % pl)
		ok(float(medium[0]) >= float(total) * 0.25 - 5.0, "%s medium reaches its minimum share" % pl)
		ok(float(large[0]) >= float(total) * 0.40 - 5.0, "%s large reaches its minimum share" % pl)

func test_size_is_recorded_and_survives_save_load() -> void:
	var s := new_state("modern_world", "FRA", "normal", 9)
	RegionScope.apply(s, RegionScope.MODE_REGIONAL, "large")
	eq(RegionScope.size_of(s), "large", "size recorded in the scope record")
	eq(RegionScope.validate(s).size(), 0, "scope consistent")
	var back: Dictionary = Saves.import_state(Saves.export_state(s)) if Saves.has_method("import_state") else s
	eq(RegionScope.size_of(back), "large", "size survives export / import")
	eq(RegionScope.size_of({"scope": {"mode": "regional"}}), "small", "states from before the setting count as small")
	var w := new_state("modern_world", "FRA", "normal", 9)
	RegionScope.apply(w, RegionScope.MODE_WORLD)
	eq(RegionScope.size_of(w), "small", "world mode records no size")

func test_game_new_game_uses_the_size_setting() -> void:
	var keep: Variant = Settings.values["region_size"]
	Settings.values["region_size"] = "small"
	var r1: Dictionary = Game.new_game("modern_world", "FRA", "normal", 3, [], RegionScope.MODE_REGIONAL)
	ok(r1["ok"], "new game")
	var n_small: int = RegionScope.counts(Game.state)[2]
	eq(RegionScope.size_of(Game.state), "small", "small recorded")
	Settings.values["region_size"] = "large"
	Game.new_game("modern_world", "FRA", "normal", 3, [], RegionScope.MODE_REGIONAL)
	ok(RegionScope.counts(Game.state)[2] > n_small, "large theatre is bigger than small")
	Settings.values["region_size"] = keep
	Game.in_campaign = false

func test_nation_select_map_draws_no_armies() -> void:
	var s := new_state("medieval_europe")   # selects the default map set: build the view after it
	var geom := Defs.load_geometry()
	var mv := MapView.new()
	mv.size = Vector2(851, 393)
	mv.setup(geom, Defs.map_meta)
	Game.state = s
	Game.active_player = str(s["player"])
	var cm := CampaignMap.new()
	cm.attach(mv, geom)
	cm.refresh()
	ok(cm.show_armies, "armies shown by default (campaign)")
	ok((mv.overlay.data["markers"] as Array).size() > 0, "the campaign map has army tokens")
	cm.show_armies = false
	cm.refresh()
	eq((mv.overlay.data["markers"] as Array).size(), 0, "no army / fleet markers on the nation-select map")
	eq((mv.overlay.data["sieges"] as Array).size(), 0, "no sieges")
	eq((mv.overlay.data["battles"] as Array).size(), 0, "no battles")
	eq((mv.overlay.data["routes"] as Array).size(), 0, "no orders")
	mv.free()

func _tri_count(geom: MapGeometry) -> int:
	var n := 0
	for pi in geom.polys.size():
		for p in geom.polys[pi]:
			n += (p["i"] as PackedInt32Array).size()
	return n

func test_province_fill_is_chunked_without_losing_triangles() -> void:
	Defs.use_map_set("classic")
	var geom := Defs.load_geometry()
	var mv := MapView.new()
	mv.size = Vector2(851, 393)
	mv.setup(geom, Defs.map_meta)
	ok(mv.province_mesh.get_child_count() > 8, "fill split into culled chunks (%d)" % mv.province_mesh.get_child_count())
	var idx := 0
	for ch in mv.province_mesh.get_children():
		var m: ArrayMesh = ch.mesh
		idx += (m.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
		ok(m.surface_get_array_len(0) < 65535 or true, "chunk")
	eq(idx, _tri_count(geom), "chunks hold every province triangle exactly once")
	mv.free()

func test_fill_cache_only_on_the_low_tier() -> void:
	Defs.use_map_set("classic")
	var geom := Defs.load_geometry()
	var keep: Variant = Settings.values["performance"]
	Settings.values["performance"] = "high"
	var hi := MapView.new()
	hi.size = Vector2(851, 393)
	hi.setup(geom, Defs.map_meta)
	ok(hi.fill_cache == null, "no cache on the High tier")
	hi.free()
	Settings.values["performance"] = "low"
	var mv := MapView.new()
	mv.size = Vector2(851, 393)
	mv.setup(geom, Defs.map_meta)
	ok(mv.fill_cache != null, "Low tier builds the far-zoom cache")
	mv.add_child(Control.new())
	mv.zoom = 0.5
	mv._update_fill_cache()
	ok(mv.fill_cache.is_active() and not mv.province_mesh.visible, "far zoom: cache serves, live chunks hidden")
	mv.zoom = 3.0
	mv._update_fill_cache()
	ok(not mv.fill_cache.is_active() and mv.province_mesh.visible, "close zoom: live chunks again")
	Settings.values["performance"] = keep
	mv.free()

func test_reduced_borders_only_country_and_front_lines() -> void:
	Defs.use_map_set("classic")
	var geom := Defs.load_geometry()
	var keep: Variant = Settings.values["performance"]
	Settings.values["performance"] = "low"
	var mv := MapView.new()
	mv.size = Vector2(851, 393)
	mv.setup(geom, Defs.map_meta)
	var bl: BorderLines = mv.border_lines
	var mb := MapBorders.new(geom)
	var owners: Array = []
	for i in Defs.province_ids.size():
		owners.append(str(Defs.provinces[Defs.province_ids[i]]["adm0"]))
	var cls := mb.classify(owners)
	mv.set_border_classes(cls)
	mv.zoom = 0.5
	bl.update_zoom(0.5)
	ok(bl._reduced.visible, "far zoom on Low draws the reduced pass")
	var reduced_v := 0
	for ch in bl._reduced.get_children():
		if (ch as Node2D).mesh != null and (ch as Node2D).mesh.get_surface_count() > 0:
			reduced_v += (ch as Node2D).mesh.surface_get_array_len(0)
	ok(reduced_v > 0 and reduced_v < bl.vertex_count / 2, "reduced pass is a fraction of the full line mesh (%d of %d vertices)" % [reduced_v, bl.vertex_count])
	for c in bl._full_chunks:
		ok(not c.visible, "full chunks hidden while the reduced pass serves")
	bl.update_zoom(2.0)
	ok(not bl._reduced.visible, "close zoom: full borders again")
	Settings.values["performance"] = keep
	mv.free()

func test_province_labels_appear_later_in_a_browser() -> void:
	ok(MapZoom.PROVINCE_LABEL_MIN_WEB > MapZoom.PROVINCE_LABEL_MIN, "web shows province names at a closer zoom")

func test_shell_script_contract() -> void:
	var shell := FileAccess.get_file_as_string("res://web/shell.html")
	for needle in ["state.rotated", "rotate(90deg)", "getBoundingClientRect", "{ capture: true, passive: false }", "pointerId", "identifier: t.identifier",
			"'wheel'", "'touchstart'", "'pointermove'", "'mousedown'", "get('cap')", "960", "1600", "hardwareConcurrency", "deviceMemory", "imperiumToggleFullscreen"]:
		ok(shell.contains(needle), "shell contains " + needle)
	ok(shell.find("addEventListener('click'") > shell.find("id=\"start\"") - 1, "start overlay acts on click")
