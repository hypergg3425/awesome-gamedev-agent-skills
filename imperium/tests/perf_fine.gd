extends Node
## Finer profile of the heaviest turn subsystems. godot --headless --path . res://tests/perf_fine.tscn -- <scenario> <warmup turns>

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var def: Dictionary = Defs.all_scenarios()[a[0]]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	s["players"] = []
	for i in int(a[1]):
		TurnManager.end_turn(s)
	for i in 6:
		TurnManager.end_turn(s)
	GS.rebuild_caches(s)
	var t := Time.get_ticks_usec()
	for k in s:
		if k == "_c":
			continue
		var t0 := Time.get_ticks_usec()
		GS.quantize(s[k])
		var dt := Time.get_ticks_usec() - t0
		if dt > 1000:
			print("QUANT %-20s %6.1f ms" % [k, dt / 1000.0])
	for k in (s["countries"] as Dictionary).values()[0]:
		pass
	EconomySystem.invalidate_calc(s)
	Mods.invalidate(s)
	t = Time.get_ticks_usec()
	for pid in Defs.province_ids:
		EconomySystem.province_calc(s, pid)
	print("PCALC all provinces (cold) %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	TradeSystem.compute(s)
	print("TRADE compute (pcalc warm) %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	DiplomacySystem.process_turn(s)
	print("DIPLOMACY process_turn %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	DiplomacySystem.check_destroyed(s)
	print("DIPLOMACY check_destroyed %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	for cid in GS.alive_countries(s):
		PoliticsSystem.process_turn(s, cid)
	print("POLITICS %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	GS.rebuild_caches(s)
	print("REBUILD %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	var acc := {}
	var rng := GS.rng_of(s)
	for cid in GS.alive_countries(s):
		var tt := Time.get_ticks_usec()
		PoliticsSystem.class_targets(s, cid)
		acc["class_targets"] = acc.get("class_targets", 0) + Time.get_ticks_usec() - tt
		tt = Time.get_ticks_usec()
		PoliticsSystem.class_power(s, cid)
		acc["class_power"] = acc.get("class_power", 0) + Time.get_ticks_usec() - tt
		tt = Time.get_ticks_usec()
		FactionsSystem.process_turn(s, cid, rng)
		acc["factions"] = acc.get("factions", 0) + Time.get_ticks_usec() - tt
		tt = Time.get_ticks_usec()
		CivilWar.process_turn(s, cid, rng)
		acc["civil"] = acc.get("civil", 0) + Time.get_ticks_usec() - tt
		tt = Time.get_ticks_usec()
		DynastySystem.process_turn(s, cid, rng)
		acc["dynasty"] = acc.get("dynasty", 0) + Time.get_ticks_usec() - tt
		tt = Time.get_ticks_usec()
		EconomySystem.admin_capacity(s, cid)
		acc["admin_cap"] = acc.get("admin_cap", 0) + Time.get_ticks_usec() - tt
	for k in acc:
		print("POL %s %.1f" % [k, acc[k] / 1000.0])
	t = Time.get_ticks_usec()
	var ctl := NavalSystem.compute_control(s, true)
	print("NAVAL control %.1f" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	NavalSystem._process_raids(s, ctl)
	print("NAVAL raids %.1f" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	NavalSystem._process_interception(s)
	print("NAVAL intercept %.1f" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	NavalSystem.process_turn(s)
	print("NAVAL total %.1f" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	MilitarySystem.process_supply(s)
	print("SUPPLY %.1f" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	PopulationSystem.process_turn(s)
	print("POP %.1f" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	VictorySystem.process_turn(s)
	print("VICT process %.1f" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	VictorySystem.snapshot(s)
	print("VICT snapshot %.1f" % [(Time.get_ticks_usec() - t) / 1000.0])
	var pids: Array = []
	for pid in Defs.province_ids:
		if s["provinces"][pid]["owner"] != "" and s["provinces"][pid]["owner"] != "REB":
			pids.append(pid)
	var sink := 0.0
	t = Time.get_ticks_usec()
	for pid in pids:
		sink += float(Mods.country(s, s["provinces"][pid]["owner"]).size())
	print("MICRO Mods.country x%d %.1f ms" % [pids.size(), (Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	for pid in pids:
		sink += float(Mods.province(s, pid).size())
	print("MICRO Mods.province %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	for pid in pids:
		sink += FactionsSystem.tax_cap(s["countries"][s["provinces"][pid]["owner"]])
	print("MICRO tax_cap %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	for pid in pids:
		var p: Dictionary = s["provinces"][pid]
		var ow: String = p["owner"]
		sink += float(EconomyDepth.province_stats(p, Defs.provinces[pid], Mods.province(s, pid), Mods.country(s, ow)).size())
	print("MICRO province_stats %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	for pid in pids:
		sink += float(EconomyDepth.specialisation(s["provinces"][pid], Defs.provinces[pid], {}).size())
	print("MICRO specialisation %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	for pid in pids:
		sink += float(EconomySystem._province_calc(s, pid).size())
	print("MICRO _province_calc total %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	for pid in pids:
		sink += float(s["provinces"][pid]["pop"])
	print("MICRO empty loop %.1f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	get_tree().quit()
