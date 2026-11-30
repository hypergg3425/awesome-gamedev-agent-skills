extends Node
## Mid-range-phone proxy (an ESTIMATE, not a measurement). Runs the AI-only simulation on this machine and multiplies the measured
## wall time by a CPU slowdown factor. A mid-range phone core is assumed 3x (upper mid-range) to 6x (budget) slower than one desktop
## core for GDScript; the factors are rules of thumb, not device data. godot --headless --path . res://tests/perf_phone.tscn -- <scenario> <turns> [factor,factor...]
## Use IMPERIUM_MAP_SET=extended for the default map.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc := a[0] if a.size() > 0 else "world_conquest"
	var turns := int(a[1]) if a.size() > 1 else 8
	var factors: PackedStringArray = (a[2] if a.size() > 2 else "3,4.5,6").split(",")
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	s["players"] = []
	var total := 0
	var worst := 0
	for i in turns:
		var t0 := Time.get_ticks_msec()
		TurnManager.end_turn(s)
		var dt := Time.get_ticks_msec() - t0
		total += dt
		worst = maxi(worst, dt)
	var mean := float(total) / turns
	print("PHONE-PROXY %s map=%s measured mean=%.0f ms worst=%d ms (this machine)" % [sc, Defs.map_set, mean, worst])
	for f in factors:
		var k := float(f)
		print("PHONE-PROXY   x%.1f estimate: mean %.2f s, worst %.2f s  (goal: worst turn < 2 s on a phone -> %s)" % [k, mean * k / 1000.0, worst * k / 1000.0, "within" if worst * k < 2000.0 else "EXCEEDED"])
	get_tree().quit()
