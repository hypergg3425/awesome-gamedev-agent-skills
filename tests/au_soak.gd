extends Node
## Audit soak: AI-vs-AI (or one AI-driven "player") run with deep validation, memory and save-size tracking.
## godot --headless --path . res://tests/au_soak.tscn -- <scenario> <turns> <seed> <lod: off|on|on2|auto> [mapset=classic|extended] [every=10] [fog=off|standard|strict]
const V := preload("res://tests/au_validate.gd")

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc := a[0] if a.size() > 0 else "early_modern"
	var turns := int(a[1]) if a.size() > 1 else 100
	var seed_v := int(a[2]) if a.size() > 2 else 1
	var lod := a[3] if a.size() > 3 else "off"
	var ms := a[4] if a.size() > 4 else "extended"
	var every := int(a[5]) if a.size() > 5 else 10
	if a.size() > 6:
		VisionSystem.mode = a[6]
	if Defs.has_map_set(ms):
		Defs.use_map_set(ms)
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", seed_v)
	s["players"] = []
	if lod != "off":
		s["sim_lod"] = "on" if lod == "on2" else lod
		if lod == "on2":
			s["sim_lod_lvl"] = 2
	var bad := 0
	if OS.get_environment("AU_KEYS") != "":
		_sizes(s)
	var mem0 := OS.get_static_memory_usage()
	var t0 := Time.get_ticks_msec()
	var stuck_max := 0
	for i in turns:
		var r := TurnManager.end_turn(s)
		if not r.get("ok", false):
			print("  STOP turn %d: %s over=%s %s" % [i + 1, str(r).left(100), str(s["game_over"]), str(s.get("victory_type", ""))])
			break
		if (i + 1) % every == 0 or i == 0:
			var errs := V.check(s)
			stuck_max = maxi(stuck_max, V.stuck_wars(s))
			if not errs.is_empty():
				bad += 1
				print("  INVALID t%d (%d): %s" % [i + 1, errs.size(), "; ".join(errs.slice(0, 6))])
				if bad > 3:
					break
		if i + 1 in [1, 100, 300] or (i + 1) % 100 == 0:
			var doc := Saves.build_doc(Saves.export_state(s), Saves.meta_of(s))
			if OS.get_environment("AU_KEYS") != "" and i > 0:
				_sizes(s)
			print("  t%d save %d KB  mem %.1f MB  hist %d notes %d log %d" % [i + 1, doc.length() / 1024, float(OS.get_static_memory_usage() - mem0) / 1048576.0, s["history"].size(), s["notes"].size(), s["battle_log"].size()])
	if OS.get_environment("AU_KEYS") != "":
		_sizes(s)
	print("AUDSOAK %s seed=%d lod=%s map=%s turns=%d invalid_checks=%d stuck_max=%d %.0f ms/turn" % [sc, seed_v, lod, ms, int(s["turn"]), bad, stuck_max, float(Time.get_ticks_msec() - t0) / maxf(1.0, float(s["turn"]))])
	get_tree().quit(1 if bad > 0 else 0)

## Size of every top-level key and of every per-country / per-province sub-key (bytes of JSON), biggest first: finds unbounded growth.
func _sizes(s: Dictionary) -> void:
	var rows: Array = []
	var ex: Dictionary = Saves.export_state(s)
	for k in ex:
		rows.append([JSON.stringify(ex[k]).length(), k])
		if k in ["countries", "provinces", "armies"]:
			var sub := {}
			for id in ex[k]:
				for k2 in ex[k][id]:
					sub[k2] = int(sub.get(k2, 0)) + JSON.stringify(ex[k][id][k2]).length()
			for k2 in sub:
				rows.append([sub[k2], "%s.*.%s" % [k, k2]])
	rows.sort_custom(func(x, y): return x[0] > y[0])
	print("  SIZES turn %d: %s" % [int(s["turn"]), str(rows.slice(0, 14))])
