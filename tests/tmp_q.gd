extends Node
func _ready() -> void:
	var def: Dictionary = Defs.all_scenarios()["world_conquest"]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	s["players"] = []
	for i in 8:
		TurnManager.end_turn(s)
	GS.rebuild_caches(s)
	Mods.invalidate(s)
	var P := AISystem.params(s)
	var acc := {}
	var nn := 0
	for cid in GS.alive_countries(s):
		if s["countries"][cid].get("native", false):
			continue
		var W: Dictionary = AISystem.PERS_W.get(str(s["ai"][cid]["personality"]), AISystem.PERS_W["opportunistic"])
		var t := Time.get_ticks_usec()
		AISystem.near_set(s, cid)
		_add(acc, "near", t)
		t = Time.get_ticks_usec()
		var seen := {}
		for pid in GS.owned(s, cid):
			for nb in Defs.neighbors(pid):
				var o: String = s["provinces"][nb]["owner"]
				if o != cid and o != "" and not seen.has(o) and not s["countries"][o].get("native", false):
					seen[o] = true
		_add(acc, "neigh scan", t)
		t = Time.get_ticks_usec()
		var near := AISystem.near_set(s, cid)
		for o in seen:
			AISystem.visible_strength(s, cid, o, near)
		_add(acc, "visible x%d" % 1, t)
		nn += seen.size()
		t = Time.get_ticks_usec()
		for o in seen:
			GS.allied(s, cid, o)
			GS.opinion(s, cid, o)
		_add(acc, "allied+opinion", t)
		t = Time.get_ticks_usec()
		for o in seen:
			EspionageSystem.refine_strength(s, cid, o, 1.0)
		_add(acc, "refine", t)
		t = Time.get_ticks_usec()
		for o in seen:
			DiplomacySystem.total_pop(s, o)
		_add(acc, "total_pop", t)
		t = Time.get_ticks_usec()
		AISystem.desired_regiments(s, cid, W, P, false)
		_add(acc, "desired(all)", t)
	print("Q neighbors total ", nn)
	for k in acc:
		print("Q %s %d us" % [k, acc[k]])
	get_tree().quit()
func _add(acc: Dictionary, k: String, t: int) -> void:
	acc[k] = int(acc.get(k, 0)) + Time.get_ticks_usec() - t
