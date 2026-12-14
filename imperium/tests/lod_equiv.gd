extends Node
## Level-of-detail equivalence probe: one AI-only run, prints one JSON line of end-state distributions.
## godot --headless --path . res://tests/lod_equiv.tscn -- <scenario> <turns> <seed> <on|off>   (IMPERIUM_MAP_SET=extended)
## tools/lod_equiv_compare.py aggregates several runs and compares the on/off distributions.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc := a[0]
	var turns := int(a[1])
	var seed_v := int(a[2])
	var mode := a[3]
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", seed_v)
	s["players"] = []
	if mode != "off":
		s["sim_lod"] = "on"
		if mode == "on2":
			s["sim_lod_lvl"] = 2   # the aggressive phone level
	var t0 := Time.get_ticks_msec()
	var series: Array = []
	for i in turns:
		var r := TurnManager.end_turn(s)
		if not r.get("ok", false):
			break
		if (i + 1) % 25 == 0:
			series.append(_sample(s))
	var out := _sample(s)
	out["series"] = series
	out["sc"] = sc
	out["seed"] = seed_v
	out["mode"] = mode
	out["turns"] = int(s["turn"])
	out["ms_per_turn"] = float(Time.get_ticks_msec() - t0) / maxf(1.0, float(turns))
	out["tiers"] = SimLod.counts(s)
	print("LODEQ ", JSON.stringify(out))
	get_tree().quit(0)

func _sample(s: Dictionary) -> Dictionary:
	var sizes: Array = []
	var gold: Array = []
	var techs: Array = []
	var stab: Array = []
	var income: Array = []
	var bankrupt := 0
	var far_sizes: Array = []
	for cid in GS.alive_countries(s):
		var c: Dictionary = s["countries"][cid]
		var n := GS.owned(s, cid).size()
		sizes.append(n)
		gold.append(snappedf(float(c["gold"]) - float(c["debt"]), 1.0))
		techs.append((c["researched"] as Dictionary).size())
		stab.append(snappedf(float(c["stability"]), 0.1))
		income.append(snappedf(float(c.get("budget", {}).get("income", 0.0)), 0.1))
		if int(c.get("bankrupt_turns", 0)) > 0:
			bankrupt += 1
	var wars_active := 0
	var wars_old := 0
	for wid in s["wars"]:
		var w: Dictionary = s["wars"][wid]
		if not bool(w.get("ended", false)):
			wars_active += 1
			if int(s["turn"]) - int(w["start_turn"]) > 40:
				wars_old += 1
	var pop := 0.0
	for pid in s["provinces"]:
		pop += float(s["provinces"][pid]["pop"])
	var top := 0
	for n in sizes:
		top = maxi(top, int(n))
	return {"alive": sizes.size(), "sizes": sizes, "gold": gold, "techs": techs, "stab": stab, "income": income, "bankrupt": bankrupt,
		"wars_started": int(s["next_war_id"]), "wars_active": wars_active, "wars_old": wars_old, "pop": snappedf(pop, 1.0), "top": top}
