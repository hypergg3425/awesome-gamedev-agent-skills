extends Node
## Long AI-vs-AI balance probe: samples land concentration, bankruptcy, stuck wars and rebel armies every 50 turns.
## godot --headless --path . res://tests/sim_balance.tscn -- <scenario> <turns> <seed> [difficulty]

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc := a[0] if a.size() > 0 else "early_modern"
	var turns := int(a[1]) if a.size() > 1 else 200
	var seed_v := int(a[2]) if a.size() > 2 else 1
	var diff := a[3] if a.size() > 3 else "normal"
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], diff, seed_v)
	s["players"] = []
	if a.size() > 4 and a[4] != "off":
		s["sim_lod"] = "on" if a[4] == "on2" else a[4]   # on | on2 (aggressive phone level) | auto (absent = off = full detail)
		if a[4] == "on2":
			s["sim_lod_lvl"] = 2
	var t0 := Time.get_ticks_msec()
	var peak_share := 0.0
	var peak_cid := ""
	for i in turns:
		var r := TurnManager.end_turn(s)
		if not r.get("ok", false):
			print("  STOP turn %d: %s game_over=%s %s %s" % [i + 1, str(r).left(120), str(s["game_over"]), str(s.get("victory_type", "")), str(s.get("winner", ""))])
			print("SAMPLE %s seed=%d t=%d %s" % [sc, seed_v, i, JSON.stringify(_sample(s))])
			break
		if (i + 1) % 50 == 0 or i + 1 == turns:
			var m := _sample(s)
			print("SAMPLE %s seed=%d t=%d %s" % [sc, seed_v, i + 1, JSON.stringify(m)])
			if float(m["top_share"]) > peak_share:
				peak_share = float(m["top_share"])
				peak_cid = str(m["top"])
	print("DONE lod=%s %s seed=%d turns=%d peak_share=%.2f (%s) %d ms valid=%s" % [str(s.get("sim_lod", "off")), sc, seed_v, turns, peak_share, peak_cid, Time.get_ticks_msec() - t0, str(Saves.validate_state(s).is_empty())])
	get_tree().quit(0)

func _sample(s: Dictionary) -> Dictionary:
	var alive := GS.alive_countries(s)
	var best := ""
	var best_n := 0
	var bankrupt := 0
	var debt := 0
	for cid in alive:
		var n := GS.owned(s, cid).size()
		if n > best_n:
			best_n = n
			best = cid
		var c: Dictionary = s["countries"][cid]
		if int(c.get("bankrupt_turns", 0)) > 0:
			bankrupt += 1
			if OS.get_environment("SIM_VERBOSE") != "":
				var b: Dictionary = c.get("budget", {})
				print("   BANKRUPT %s provs=%d native=%s gold=%.0f debt=%.0f income=%.1f net=%.1f exp=%s turns=%d gov=%s" % [cid, n, str(c.get("native", false)), float(c["gold"]), float(c["debt"]), float(b.get("income", 0.0)), float(b.get("net", 0.0)), str(b.get("expenses", b.get("expense", "?"))), int(c["bankrupt_turns"]), str(c.get("government", ""))])
		debt += 1 if float(c["debt"]) > 2000.0 else 0
	var owned_total := 0
	for pid in s["provinces"]:
		if str(s["provinces"][pid]["owner"]) != "":
			owned_total += 1
	var golds: Array = []
	var money_lv := 0
	for cid in alive:
		golds.append(float((s["countries"][cid] as Dictionary)["gold"]))
	golds.sort()
	for pid in s["provinces"]:
		for bid in s["provinces"][pid]["buildings"]:
			if BuildingEconomy.is_money(bid):
				money_lv += int(s["provinces"][pid]["buildings"][bid])
	var agg := VictorySystem.aggregate(s)
	var econ_share := snappedf(float(agg["inc1"]) / maxf(float(agg["world_inc"]), 1.0), 0.01)
	var econ_ratio := snappedf(float(agg["inc1"]) / maxf(float(agg["inc2"]), 1.0), 0.1)
	var wars_active := 0
	var wars_old := 0
	for wid in s["wars"]:
		var w: Dictionary = s["wars"][wid]
		if not bool(w.get("ended", false)):
			wars_active += 1
			if int(s["turn"]) - int(w["start_turn"]) > 40:
				wars_old += 1
	var rebels := 0
	var rebel_provs := 0
	for aid in s["armies"]:
		if str(s["armies"][aid]["owner"]) == "REB":
			rebels += 1
	for pid in s["provinces"]:
		if str(s["provinces"][pid]["owner"]) == "REB":
			rebel_provs += 1
	var idle: Array = []
	var inc_sum := 0.0
	var exp_sum := 0.0
	var regs := 0.0
	var built := 0.0
	var qn := 0
	var qslots := 0
	var rich_n := 0
	var rich_q := 0
	for cid in alive:
		var cc: Dictionary = s["countries"][cid]
		var bb: Dictionary = cc.get("budget", {})
		var inc := float(bb.get("income", 0.0))
		if inc >= 5.0:
			idle.append(float(cc["gold"]) / inc)
		inc_sum += inc
		exp_sum += float(bb.get("expenses", 0.0))
		regs += UnitUtil.country_regiments(s, cid)
		built += float(cc["stats"].get("buildings_built", 0.0))
		var cq := 0
		var cs := 0
		for pid in GS.owned(s, cid):
			cq += (s["provinces"][pid]["queue"] as Array).size()
			cs += ConstructionSystem.max_queue(s, cid)
		qn += cq
		qslots += cs
		if inc >= 5.0 and float(cc["gold"]) > inc * 4.0:
			rich_n += 1
			rich_q += 1 if cq > 0 else 0
	idle.sort()
	var idle_med: float = idle[idle.size() / 2] if not idle.is_empty() else 0.0
	var idle_p90: float = idle[idle.size() * 9 / 10] if not idle.is_empty() else 0.0
	return {"idle_med": snappedf(idle_med, 0.1), "idle_p90": snappedf(idle_p90, 0.1), "exp_inc": snappedf(exp_sum / maxf(inc_sum, 1.0), 0.01), "regs": snappedf(regs, 1.0), "regs_per_inc": snappedf(regs / maxf(inc_sum, 1.0) * 100.0, 0.01), "wars_started": int(s["next_war_id"]) - 1, "built_per_c": snappedf(built / maxf(alive.size(), 1.0), 0.1), "queue_fill": snappedf(float(qn) / maxf(qslots, 1), 0.001), "rich_building": snappedf(float(rich_q) / maxf(rich_n, 1), 0.01), "rich_n": rich_n, "alive": alive.size(), "top": best, "top_provs": best_n, "owned_provs": owned_total, "top_share": snappedf(float(best_n) / maxf(1.0, float(owned_total)), 0.01), "tech_leader": agg["tech1_cid"], "tech_avg": snappedf(float(agg["tech1"]), 0.01), "tech_2nd": snappedf(float(agg["tech2"]), 0.01), "econ_leader": agg["inc1_cid"], "econ_share": econ_share, "econ_ratio": econ_ratio, "bankrupt": bankrupt, "gold_med": snappedf(golds[golds.size() / 2], 1.0), "gold_p90": snappedf(golds[golds.size() * 9 / 10], 1.0), "gold_max": snappedf(golds[golds.size() - 1], 1.0), "money_lv": money_lv, "debt2k": debt, "wars": wars_active, "wars_gt40": wars_old, "rebel_armies": rebels, "rebel_provs": rebel_provs}
