extends TestCase
## AIBuildScan.scan (hoisted checks, own cost table) must return exactly the candidate list of the straightforward scan kept below
## (province_refuses + can_build(.., false) per pair), with and without a tight treasury, on several scenarios while the game runs.

static func _ref_scan(s: Dictionary, cid: String, owned: Array, P: Dictionary, gold: float, reserve: float, food_bal: float, at_war: bool, W: Dictionary, frontier: Array) -> Array:
	var considered := 0
	var cands: Array = []
	var buildable := ConstructionSystem.country_buildable(s, cid)
	for pid in owned:
		var p: Dictionary = s["provinces"][pid]
		if p["controller"] != cid or (p["queue"] as Array).size() >= ConstructionSystem.max_queue(s, cid):
			continue
		considered += 1
		if considered > int(7.0 * float(P["construct"])):
			break
		var slots_full := Mods.used_slots(p) >= Mods.building_slots(p)
		for bid in buildable:
			var have := ConstructionSystem.level_of(p, bid)
			if (have == 0 and slots_full) or have >= int(Defs.buildings[bid]["max_level"]):
				continue
			if ConstructionSystem.province_refuses(p, pid, bid):
				continue
			var chk := ConstructionSystem.can_build(s, cid, pid, bid, false)
			if not chk["ok"]:
				continue
			var cost := float(chk["cost"].get("gold", 30.0))
			if gold - cost < reserve:
				continue
			var lv := int(chk["level"])
			var sc := AISystem._building_score(s, cid, pid, bid, lv, food_bal, at_war, W, frontier)
			sc = sc / maxf(cost, 20.0) * 100.0 / float(lv)
			cands.append([sc, pid, bid, cost])
	return cands

func _check(sc: String, turns: int, seed_: int) -> void:
	var s := new_state(sc, "", "normal", seed_)
	s["players"] = []
	var P := AISystem.params(s)
	var n_cands := 0
	var diffs := 0
	for t in turns:
		TurnManager.end_turn(s)
		for cid in GS.alive_countries(s):
			var c: Dictionary = s["countries"][cid]
			var ai: Dictionary = s["ai"].get(cid, {})
			if ai.is_empty() or bool(c.get("native", false)):
				continue
			var W: Dictionary = AISystem.PERS_W.get(str(ai["personality"]), AISystem.PERS_W["opportunistic"])
			var at_war := not GS.wars_of(s, cid).is_empty()
			var owned: Array = GS.owned(s, cid).duplicate()
			owned.sort_custom(func(a, b): return float(s["provinces"][a]["pop"]) > float(s["provinces"][b]["pop"]))
			var frontier := ScenarioLoader._frontier_provinces(s, cid)
			var food_bal := float(c.get("budget", {}).get("food_balance", 0.0))
			var real_gold := float(c["gold"])
			# the treasury is varied (rich, as is, poor) so the affordability filters are exercised
			for g in [real_gold, maxf(real_gold, 3000.0), 90.0]:
				c["gold"] = g
				var reserve := AIBudget.reserve(s, cid, P, at_war)
				var a := _ref_scan(s, cid, owned, P, g, reserve, food_bal, at_war, W, frontier)
				AIBuildScan.scan(s, cid, owned, ConstructionSystem.country_buildable(s, cid), int(7.0 * float(P["construct"])), g, reserve, food_bal, at_war, W, frontier)   # warms the per-province cache
				var b := AIBuildScan.scan(s, cid, owned, ConstructionSystem.country_buildable(s, cid), int(7.0 * float(P["construct"])), g, reserve, food_bal, at_war, W, frontier)
				n_cands += a.size()
				if JSON.stringify(a) != JSON.stringify(b):
					diffs += 1
			c["gold"] = real_gold
			# the per-province cache must notice changes made between two scans: development, queue, buildings
			if not owned.is_empty():
				var p: Dictionary = s["provinces"][owned[0]]
				var reserve2 := AIBudget.reserve(s, cid, P, at_war)
				for variant in 3:
					if variant == 0:
						p["dev"] = float(p["dev"]) + 1.0
					elif variant == 1:
						(p["queue"] as Array).append({"bid": "market", "level": 1, "left": 3})
					else:
						p["buildings"]["road"] = int(p["buildings"].get("road", 0)) + 1
					var a2 := _ref_scan(s, cid, owned, P, real_gold, reserve2, food_bal, at_war, W, frontier)
					var b2 := AIBuildScan.scan(s, cid, owned, ConstructionSystem.country_buildable(s, cid), int(7.0 * float(P["construct"])), real_gold, reserve2, food_bal, at_war, W, frontier)
					if JSON.stringify(a2) != JSON.stringify(b2):
						diffs += 1
					n_cands += a2.size()
				p["dev"] = float(p["dev"]) - 1.0
				(p["queue"] as Array).pop_back()
				p["buildings"]["road"] = int(p["buildings"]["road"]) - 1
				if int(p["buildings"]["road"]) <= 0:
					p["buildings"].erase("road")
	eq(diffs, 0, "%s: scan identical for every country and treasury" % sc)
	ok(n_cands > 200, "%s: the comparison covered %d candidates" % [sc, n_cands])

func test_modern_world() -> void:
	_check("modern_world", 8, 51)

func test_medieval_europe() -> void:
	_check("medieval_europe", 8, 52)

func test_industrial_era() -> void:
	_check("industrial_era", 6, 53)
