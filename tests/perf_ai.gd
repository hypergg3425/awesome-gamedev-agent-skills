extends Node
## Per-phase timing of the AI pass. godot --headless --path . res://tests/perf_ai.tscn -- <scenario> <warmup turns>

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var def: Dictionary = Defs.all_scenarios()[a[0]]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	s["players"] = []
	for i in int(a[1]):
		TurnManager.end_turn(s)
	var acc := {}
	var n := 6
	for i in n:
		SimExt.ensure(s)
		GS.rebuild_caches(s)
		Mods.invalidate(s)
		for cid in GS.alive_countries(s):
			var c: Dictionary = s["countries"][cid]
			if bool(c.get("native", false)):
				continue
			var ai: Dictionary = s["ai"][cid]
			var P := AISystem.params(s)
			var rng := GS.rng_of(s)
			var W: Dictionary = AISystem.PERS_W.get(str(ai["personality"]), AISystem.PERS_W["opportunistic"])
			var t := Time.get_ticks_usec()
			AISystem._economy(s, cid, ai, P, W, rng)
			_add(acc, "economy", t)
			t = Time.get_ticks_usec()
			AISystem._research(s, cid, ai, W, rng)
			_add(acc, "research", t)
			t = Time.get_ticks_usec()
			AISystem.desired_regiments(s, cid, W, P, false)
			_add(acc, "  mil.desired", t)
			t = Time.get_ticks_usec()
			AISystem._suppress_rebels(s, cid)
			_add(acc, "  mil.rebels", t)
			t = Time.get_ticks_usec()
			AINaval.run(s, cid, ai, P, W, rng)
			_add(acc, "  mil.ainaval", t)
			t = Time.get_ticks_usec()
			if GS.wars_of(s, cid).is_empty():
				AISystem._peace_posture(s, cid, ai, P, rng)
			else:
				AISystem._war_orders(s, cid, ai, P, rng)
			_add(acc, "  mil.orders", t)
			t = Time.get_ticks_usec()
			AISystem._military(s, cid, ai, P, W, rng)
			_add(acc, "military(all)", t)
			t = Time.get_ticks_usec()
			AISystem._diplomacy(s, cid, ai, P, W, rng)
			_add(acc, "diplomacy", t)
			t = Time.get_ticks_usec()
			EconomyDepth.ai_turn(s, cid)
			_add(acc, "  simext.econdepth", t)
			t = Time.get_ticks_usec()
			FactionsSystem.ai_turn(s, cid, rng)
			_add(acc, "  simext.factions", t)
			t = Time.get_ticks_usec()
			EspionageSystem.ai_turn(s, cid, str(ai["personality"]), rng)
			_add(acc, "  simext.espionage", t)
	for k in acc:
		print("AIPHASE %-12s %.1f ms/turn" % [k, float(acc[k]) / 1000.0 / n])
	get_tree().quit()

func _add(acc: Dictionary, k: String, t: int) -> void:
	acc[k] = int(acc.get(k, 0)) + Time.get_ticks_usec() - t
