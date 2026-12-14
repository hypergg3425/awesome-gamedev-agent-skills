extends Node
## Building payback probe. godot --headless --path . res://tests/probe_build_roi.tscn -- [scenario]
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc: String = a[0] if a.size() > 0 else "world_conquest"
	Defs.use_map_set(Defs.default_map_set)
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	var cid: String = def["default_player"]
	TradeSystem.compute(s)
	var owned := GS.owned(s, cid)
	print("ROI scenario=%s player=%s provinces=%d gold=%.0f" % [sc, cid, owned.size(), float(s["countries"][cid]["gold"])])
	for bid in ["market", "tax_office", "workshop", "port", "trading_center", "bank", "farm", "mine", "road", "government_office", "court"]:
		var tot_d := 0.0
		var n := 0
		var cost := 0.0
		var sorted_o: Array = owned.duplicate(); sorted_o.sort_custom(func(x, y): return float(s["provinces"][x]["pop"]) > float(s["provinces"][y]["pop"]))
		for pid in sorted_o:
			var p: Dictionary = s["provinces"][pid]
			var chk := ConstructionSystem.can_build(s, cid, pid, bid)
			if not chk["ok"] and chk["reason"] in ["ERR_NO_GOLD", "BUILD_ERR_QUEUE_FULL"]:
				pass
			elif not chk["ok"]:
				continue
			EconomySystem.invalidate_calc(s)
			var before: float = float(EconomySystem.budget(s, cid)["net"])
			var old: int = int(p["buildings"].get(bid, 0))
			p["buildings"][bid] = old + 1
			EconomySystem.invalidate_calc(s)
			var after: float = float(EconomySystem.budget(s, cid)["net"])
			if old == 0: p["buildings"].erase(bid)
			else: p["buildings"][bid] = old
			EconomySystem.invalidate_calc(s)
			tot_d += after - before; if n == 0: print("    top prov %s pop=%.0f tax=%.2f upkeep=%.2f dnet=%.3f" % [pid, float(p["pop"]), float(EconomySystem.province_calc(s,pid)["tax"]), float(EconomySystem.province_calc(s,pid)["upkeep"]), after-before])
			cost = float(ConstructionSystem.cost_of(s, cid, bid, old + 1).get("gold", 0.0))
			n += 1
			if n >= 12: break
		if n > 0:
			var d := tot_d / n
			print("  %-18s n=%2d cost=%6.1f  d_net/turn=%+7.3f  payback=%s" % [bid, n, cost, d, ("%.0f turns" % (cost / d)) if d > 0.0001 else "NEVER"])
		else:
			print("  %-18s not buildable" % bid)
	get_tree().quit()
