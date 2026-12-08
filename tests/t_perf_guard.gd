extends TestCase
## Mobile performance guards (workstream S): tier policy, classic default map path, node / draw-primitive budgets, per-turn time
## budget (generous: this runs on a shared CI machine) and the idle-redraw rule (an unanimated map must let the engine sleep).

var _saved := {}

func _setting(k: String, v: Variant) -> void:
	if not _saved.has(k):
		_saved[k] = Settings.get_value(k)
	Settings.set_value(k, v, false)

func _restore_settings() -> void:
	for k in _saved:
		Settings.set_value(k, _saved[k], false)
	_saved.clear()

func test_tier_policy() -> void:
	_setting("performance", "high")
	eq(PerfProfile.relief_level(), PerfProfile.RELIEF_FULL, "high: full hillshade")
	eq(PerfProfile.coast_bands(), 2, "high: two coast bands")
	_setting("performance", "balanced")
	eq(PerfProfile.relief_level(), PerfProfile.RELIEF_LITE, "balanced: lite hillshade")
	eq(PerfProfile.coast_bands(), 1, "balanced: one coast band")
	eq(PerfProfile.map_set_default(), "extended", "balanced keeps the extended map")
	_setting("performance", "low")
	_setting("fps_cap", 0)
	_setting("map_detail", "auto")
	eq(PerfProfile.relief_level(), PerfProfile.RELIEF_FLAT, "low: flat provinces")
	eq(PerfProfile.coast_bands(), 0, "low: no coast bands")
	eq(PerfProfile.relief_marks_percent(), 0, "low: no relief glyphs")
	eq(PerfProfile.fps_cap(), 30, "low: 30 fps")
	eq(PerfProfile.map_set_default(), "classic", "auto map detail on low is classic")
	_setting("map_detail", "extended")
	eq(PerfProfile.map_set_default(), "extended", "explicit map detail wins")
	_setting("fps_cap", 60)
	eq(PerfProfile.fps_cap(), 60, "explicit fps wins")
	_setting("performance", "auto")
	ok(PerfProfile.tier() in ["high", "balanced", "low"], "auto resolves to a concrete tier")
	_restore_settings()

func test_idle_redraw_rule() -> void:
	_setting("performance", "high")
	_setting("animations", true)
	ok(PerfProfile.ocean_animated() and not PerfProfile.idle_sleep_allowed(), "animated sea keeps redrawing")
	_setting("animations", false)
	ok(not PerfProfile.ocean_animated() and PerfProfile.idle_sleep_allowed(), "no animation: engine may sleep when idle")
	eq(OS.low_processor_usage_mode, true, "Settings applied low-processor mode")
	_setting("performance", "balanced")
	_setting("animations", true)
	ok(PerfProfile.idle_sleep_allowed(), "balanced never animates the sea")
	_restore_settings()

func test_map_view_budgets() -> void:
	_setting("performance", "balanced")
	_setting("animations", false)
	for set_id in ["classic", "extended"]:
		Defs.use_map_set(set_id)
		var mv := MapView.new()
		mv.size = Vector2(1280, 720)
		mv.setup(Defs.load_geometry(), Defs.map_meta)
		var items := _count_items(mv)
		ok(items < 160, "%s: map canvas items %d < 160 (coast lines are chunk meshes, not one item each)" % [set_id, items])
		ok(not mv.ocean_mat.shader.code.begins_with("#define OCEAN_ANIM"), "%s: still sea shader has no TIME animation" % set_id)
		ok(mv.water_line_mat != null and mv.coast_line_mat != null, "line materials exist")
		var verts := 0
		for pl in Defs.load_geometry().polys:
			for p in pl:
				verts += (p["v"] as PackedVector2Array).size()
		ok(verts < 230000, "%s: province mesh vertices %d < 230000" % [set_id, verts])
		mv.free()
	Defs.use_map_set(Defs.default_map_set)
	_restore_settings()

func _count_items(n: Node) -> int:
	var c := 1 if n is CanvasItem else 0
	for ch in n.get_children():
		c += _count_items(ch)
	return c

func test_classic_default_path() -> void:
	var prev := Defs.default_map_set
	Defs.default_map_set = "classic"
	var s := new_state("modern_world", "", "normal", 5)
	eq(Defs.map_set, "classic", "scenario built on the classic map")
	eq(str(s["map_set"]), "classic", "state records classic")
	eq((s["provinces"] as Dictionary).size(), Defs.province_ids.size(), "state covers every classic province")
	for i in 2:
		TurnManager.end_turn(s)
	var exported := Saves.export_state(s)
	eq(str(exported.get("map_set", "")), "classic", "save keeps map set")
	Defs.default_map_set = prev
	Defs.use_map_set(prev)

## Mean ms per turn on the default map set, limits are about 2.5x the numbers measured on the dev container (docs/PERFORMANCE_REPORT.md) so a
## loaded CI machine passes but a real regression (an accidental O(n^2), a per-turn full rebuild) fails. Phone factor is NOT applied here.
const TURN_LIMIT_MS := {"modern_world": 2200, "medieval_europe": 1700, "early_modern": 1700, "world_conquest": 1500, "third_crusade": 2000}
const SLICE_LIMIT_MS := 400.0   ## longest single TurnRun slice (about 1.6 s on a 4x slower phone is the hard ceiling)

func test_turn_time_budget() -> void:
	Defs.use_map_set(Defs.default_map_set)
	for sc in TURN_LIMIT_MS:
		var s := new_state(sc, "", "normal", 5)
		s["players"] = []
		TurnManager.end_turn(s)   # warm caches
		var worst := 0.0
		var t0 := Time.get_ticks_msec()
		for i in 3:
			var run := TurnManager.begin_turn(s)
			while not run.done:
				var ts := Time.get_ticks_usec()
				run.advance(0.0)
				worst = maxf(worst, float(Time.get_ticks_usec() - ts) / 1000.0)
		var per := (Time.get_ticks_msec() - t0) / 3
		print("  [perf_guard] %s %s: %d ms/turn, worst slice %.0f ms" % [sc, Defs.map_set, per, worst])
		ok(per < int(TURN_LIMIT_MS[sc]), "%s turn under %d ms (%d ms)" % [sc, int(TURN_LIMIT_MS[sc]), per])
		ok(worst < SLICE_LIMIT_MS, "%s: longest turn slice %.0f ms under %.0f" % [sc, worst, SLICE_LIMIT_MS])

func test_autosave_does_not_block() -> void:
	var s := new_state("early_modern", "", "normal", 6)
	var t0 := Time.get_ticks_usec()
	Saves.autosave_async(s)
	var main_ms := float(Time.get_ticks_usec() - t0) / 1000.0
	Saves.flush()
	var doc := Saves.build_doc(Saves.export_state(s), {})
	ok(doc.length() > 1000, "state serialises")
	ok(Saves.has_save("last"), "async autosave wrote the last slot")
	var res := Saves.load_slot("last")
	ok(bool(res.get("ok", false)), "async autosave loads back")
	ok(bool(Saves.save_slot("perf_sync", s)["ok"]), "sync save works")
	var sync_res := Saves.load_slot("perf_sync")
	eq(JSON.stringify(Saves.export_state(res["state"]), "", false, true).hash(), JSON.stringify(Saves.export_state(sync_res["state"]), "", false, true).hash(), "async autosave holds the same state as a synchronous save")
	Saves.delete_slot("perf_sync")
	print("  [perf_guard] autosave_async main-thread cost %.0f ms" % main_ms)
	ok(main_ms < 600.0, "async autosave costs the main thread under 600 ms (%.0f)" % main_ms)
	for slot in ["last", "auto_1", "auto_2", "auto_3"]:
		Saves.delete_slot(slot)
