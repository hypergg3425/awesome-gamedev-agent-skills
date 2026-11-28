extends Node
func _ready() -> void:
	var def: Dictionary = Defs.all_scenarios()["world_conquest"]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	s["players"] = []
	for i in 8:
		TurnManager.end_turn(s)
	GS.rebuild_caches(s)
	Mods.invalidate(s)
	TradeSystem.compute(s)
	var ids: Array = []
	for pid in Defs.province_ids:
		if s["provinces"][pid]["owner"] != "":
			ids.append(pid)
	var bases := {}
	for pid in ids:
		var o: String = s["provinces"][pid]["owner"]
		if not bases.has(o):
			bases[o] = PopulationSystem.unrest_base(s, o)
	var t := Time.get_ticks_usec()
	for pid in ids:
		PopulationSystem.unrest_target(s, pid, bases[s["provinces"][pid]["owner"]])
	print("Q full %d (n=%d)" % [Time.get_ticks_usec() - t, ids.size()])
	t = Time.get_ticks_usec()
	for pid in ids:
		Mods.province(s, pid)
	print("Q mods.province hit %d" % (Time.get_ticks_usec() - t))
	t = Time.get_ticks_usec()
	for pid in ids:
		EconomySystem.province_calc(s, pid).get("emp", 1.0)
	print("Q pcalc hit %d" % (Time.get_ticks_usec() - t))
	t = Time.get_ticks_usec()
	for pid in ids:
		GS.armies_at(s, pid)
	print("Q armies_at %d" % (Time.get_ticks_usec() - t))
	t = Time.get_ticks_usec()
	for pid in ids:
		var parts := {}
		parts["A"] = 1.0
		parts["B"] = 1.0
		parts["C"] = 1.0
		parts["D"] = 1.0
		parts["E"] = 1.0
		parts["F"] = 1.0
		parts["G"] = 1.0
		parts["H"] = 1.0
		var tot := 0.0
		for k in parts:
			tot += float(parts[k])
	print("Q 8-part dict %d" % (Time.get_ticks_usec() - t))
	t = Time.get_ticks_usec()
	for pid in ids:
		var p: Dictionary = s["provinces"][pid]
		var cs := 0.0
		var wsum := 0.0
		var pcl: Dictionary = p["classes"]
		var sat: Dictionary = bases[p["owner"]]["sat"]
		for cls in Const.CLASSES:
			var pw := float(pcl.get(cls, 0.0)) * float(PopulationSystem.CLASS_WEIGHT.get(cls, 1.0))
			cs += pw * float(sat[cls])
			wsum += pw
	print("Q class loop %d" % (Time.get_ticks_usec() - t))
	get_tree().quit()
