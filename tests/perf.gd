extends Node
## Turn-phase timing profile. godot --headless --path . res://tests/perf.tscn -- <scenario> <turns> [seed]
## Select the map set with IMPERIUM_MAP_SET=extended. Prints mean ms per phase, worst turn and save/load cost.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc := a[0] if a.size() > 0 else "world_conquest"
	var turns := int(a[1]) if a.size() > 1 else 10
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", int(a[2]) if a.size() > 2 else 1)
	if a.has("regional"):
		RegionScope.apply(s, RegionScope.MODE_REGIONAL)
	var keep_player := a.has("player")   # keep the scenario's human player (AI skips it) so the near/far tiers are realistic
	if not keep_player:
		s["players"] = []
	for x in a:
		if x.begins_with("lod="):
			s["sim_lod"] = x.substr(4)
		if x.begins_with("lvl="):
			s["sim_lod_lvl"] = int(x.substr(4))
	var cpu0 := _cpu_ms()
	var sums := {}
	var worst := 0
	var total := 0
	var worst_slice := 0.0   # steady state (turn 2 onwards); the first turn also builds lazy tables
	var first_slice := 0.0
	var step_max := {}
	var step_sum := {}
	for i in turns:
		var t0 := Time.get_ticks_msec()
		var run := TurnManager.begin_turn(s)
		while not run.done:
			var ts := Time.get_ticks_usec()
			run.advance(0.0)
			var sl := float(Time.get_ticks_usec() - ts) / 1000.0
			if i == 0:
				first_slice = maxf(first_slice, sl)
			else:
				worst_slice = maxf(worst_slice, sl)
		var r := run.summary
		if i > 0:
			for k in run.step_total_ms:
				step_sum[k] = float(step_sum.get(k, 0.0)) + float(run.step_total_ms[k])
		for k in (run.slice_ms if i > 0 else {}):
			step_max[k] = maxf(float(step_max.get(k, 0.0)), float(run.slice_ms[k]))
		var dt := Time.get_ticks_msec() - t0
		total += dt
		worst = maxi(worst, dt)
		for k in r["timing"]:
			sums[k] = int(sums.get(k, 0)) + int(r["timing"][k])
	var cpu_ms := _cpu_ms() - cpu0
	var t1 := Time.get_ticks_msec()
	Saves.save_slot("perf_tmp", s)
	var save_ms := Time.get_ticks_msec() - t1
	t1 = Time.get_ticks_msec()
	Saves.load_slot("perf_tmp")
	var load_ms := Time.get_ticks_msec() - t1
	Saves.delete_slot("perf_tmp")
	var parts: Array = []
	for k in sums:
		parts.append("%s %.0f" % [k, float(sums[k]) / turns])
	print("PERF %s scope=%s map=%s countries=%d turns=%d mean=%.0f ms worst=%d | %s | save %d ms load %d ms | worst slice %.0f ms (first turn %.0f)" % [sc, RegionScope.mode_of(s), Defs.map_set, GS.alive_countries(s).size(), turns, float(total) / turns, worst, " ".join(parts), save_ms, load_ms, worst_slice, first_slice])
	var sm: Array = []
	for k in step_max:
		if float(step_max[k]) > 20.0:
			sm.append("%s %.0f" % [k, step_max[k]])
	print("PERF-CPU %.0f ms of process CPU (user+system, all threads) per turn; wall mean %.0f ms" % [float(cpu_ms) / turns, float(total) / turns])
	print("PERF-LOD tiers [t0,t1,t2] = ", SimLod.counts(s))
	print("PERF-SLICES >20ms: ", ", ".join(sm))
	var ss: Array = []
	for k in step_sum:
		ss.append("%s %.1f" % [k, float(step_sum[k]) / maxi(turns - 1, 1)])
	print("PERF-STEPS mean ms (turns 2..N): ", ", ".join(ss))
	get_tree().quit()

## User + system CPU time of this process in ms (all threads, /proc/self/stat, 10 ms resolution); a steadier measure than wall time on a shared machine.
func _cpu_ms() -> int:
	var f := FileAccess.open("/proc/self/stat", FileAccess.READ)
	if f == null:
		return 0
	var txt := f.get_line()
	var parts := txt.substr(txt.rfind(")") + 2).split(" ")
	return (int(parts[11]) + int(parts[12])) * 10
