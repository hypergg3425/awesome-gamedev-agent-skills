extends Node
## Mid-range-phone proxy (an ESTIMATE, not a measurement). Runs the AI-only simulation on this machine and multiplies the measured
## wall time by a CPU slowdown factor. A mid-range phone core is assumed 3x (upper mid-range) to 6x (budget) slower than one desktop
## core for GDScript; the factors are rules of thumb, not device data. godot --headless --path . res://tests/perf_phone.tscn -- <scenario> <turns> [factor,factor...]
## Use IMPERIUM_MAP_SET=extended for the default map. Optional words after the factors: `regional` (the phone default scope for scenarios with 40+ polities), `lod=<off|on|auto>`,
## `lvl=2` (the phone LOD level, as Game sets it whenever the performance tier is not High), `player` (keep the scenario's human player).

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc := a[0] if a.size() > 0 else "world_conquest"
	var turns := int(a[1]) if a.size() > 1 else 8
	var factors: PackedStringArray = (a[2] if a.size() > 2 and a[2][0].is_valid_int() else "3,4.5,6").split(",")
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	if a.has("regional"):
		RegionScope.apply(s, RegionScope.MODE_REGIONAL)
	if not a.has("player"):
		s["players"] = []
	for x in a:
		if x.begins_with("lod="):
			s["sim_lod"] = x.substr(4)
		if x.begins_with("lvl="):
			s["sim_lod_lvl"] = int(x.substr(4))
	var total := 0
	var worst := 0
	for i in turns:
		var t0 := Time.get_ticks_msec()
		TurnManager.end_turn(s)
		var dt := Time.get_ticks_msec() - t0
		total += dt
		worst = maxi(worst, dt)
	var mean := float(total) / turns
	print("PHONE-PROXY %s scope=%s lod=%s lvl=%d map=%s measured mean=%.0f ms worst=%d ms (this machine)" % [sc, RegionScope.mode_of(s), str(s.get("sim_lod", "off")), int(s.get("sim_lod_lvl", 1)), Defs.map_set, mean, worst])
	for f in factors:
		var k := float(f)
		print("PHONE-PROXY   x%.1f estimate: mean %.2f s, worst %.2f s  (goal: worst turn < 2 s on a phone -> %s)" % [k, mean * k / 1000.0, worst * k / 1000.0, "within" if worst * k < 2000.0 else "EXCEEDED"])
	get_tree().quit()
