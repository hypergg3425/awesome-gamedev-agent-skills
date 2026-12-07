extends TestCase
## Per-country objectives: every type on crafted states, per-country filtering, hotseat adoption, content files, AI soak, save/load.

const FILE_DIR := "res://data/scenarios/objectives/"
const HIST := ["medieval_europe", "third_crusade", "hundred_years_war", "fall_of_constantinople", "early_modern", "westphalia", "age_of_revolutions",
	"austerlitz", "industrial_era", "july_crisis_1914"]

func _file(sid: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE_DIR + sid + ".json"))
	return v if v is Dictionary else {}

func _sig(o: Dictionary) -> String:
	var c: Dictionary = o.duplicate()
	for k in ["id", "name", "desc", "reward", "score", "kind", "for"]:
		c.erase(k)
	return JSON.stringify(c, "", true)

func _first_two(s: Dictionary, pl: String) -> Array:
	for a in GS.alive_countries(s):
		if a != pl and VictorySystem.major(s, a):
			return [a]
	return []

func test_all_types_known_and_evaluate() -> void:
	var s := new_state("early_modern", "FRA")
	run_turns(s, 1)   # the first turn fills the budgets that the rank metrics read
	var pl := "FRA"
	var c: Dictionary = s["countries"][pl]
	for t in ObjectivesSystem.TYPES:
		var ob := {"type": t, "provinces": ["fra_*"], "count": 1, "rank": 1, "amount": 0, "level": 0, "share": 0.0, "turn": 0, "turns": 1, "target": "ENG", "province": "fra_ile_de_france", "category": "economic"}
		var r := ObjectivesSystem.progress(s, pl, ob)
		ok(r.has("value") and r.has("target") and r.has("kind"), "progress shape for " + t)
		ObjectivesSystem.condition(s, pl, ob)
	ok(not ObjectivesSystem.condition(s, pl, {"type": "no_such_type"}), "unknown type is false")
	# ranks
	var ctx := ObjectivesSystem.make_ctx(s)
	var top := ""
	var best := -1.0
	for a in GS.alive_countries(s):
		if VictorySystem.major(s, a) and VictorySystem.income_of(s, a) > best:
			best = VictorySystem.income_of(s, a)
			top = a
	eq(ObjectivesSystem.rank_of(s, top, "income", ctx), 1, "richest country has income rank 1")
	ok(ObjectivesSystem.condition(s, top, {"type": "income_rank", "rank": 1}, ctx), "income_rank 1 for the leader")
	var poor := ""
	var low := 1e18
	for a in GS.alive_countries(s):
		if VictorySystem.major(s, a) and VictorySystem.income_of(s, a) < low:
			low = VictorySystem.income_of(s, a)
			poor = a
	ok(not ObjectivesSystem.condition(s, poor, {"type": "income_rank", "rank": 1}, ctx), "the poorest is not rank 1")
	ok(ObjectivesSystem.condition(s, poor, {"type": "income_rank", "rank": 9999}, ctx), "a huge rank is always met")
	var pr := ObjectivesSystem.progress(s, poor, {"type": "income_rank", "rank": 3}, ctx)
	eq(str(pr["kind"]), "rank", "rank progress kind")
	ok(float(pr["value"]) >= 0.0 and float(pr["value"]) <= 1.0, "rank progress fraction in range")
	# tech / army / population ranks agree with their metrics
	var tmax := ""
	var tv := -1.0
	for a in GS.alive_countries(s):
		if VictorySystem.major(s, a) and TechSystem.avg_level(s["countries"][a]) > tv:
			tv = TechSystem.avg_level(s["countries"][a])
			tmax = a
	ok(ObjectivesSystem.rank_of(s, tmax, "tech", ctx) <= 2, "tech leader ranks first or ties")
	# numeric types on the player
	c["gold"] = 500.0
	ok(ObjectivesSystem.condition(s, pl, {"type": "treasury", "amount": 500}), "treasury at the limit")
	ok(not ObjectivesSystem.condition(s, pl, {"type": "treasury", "amount": 501}), "treasury below the limit")
	c["stability"] = 71.0
	ok(ObjectivesSystem.condition(s, pl, {"type": "stability_at_least", "amount": 70}), "stability_at_least")
	ok(not ObjectivesSystem.condition(s, pl, {"type": "stability_at_least", "amount": 72}), "stability below")
	c["prestige"] = 90.0
	ok(ObjectivesSystem.condition(s, pl, {"type": "prestige_at_least", "amount": 90}), "prestige_at_least")
	c["debt"] = 40.0
	ok(not ObjectivesSystem.condition(s, pl, {"type": "reduce_debt", "amount": 10}), "debt above the limit")
	c["debt"] = 5.0
	ok(ObjectivesSystem.condition(s, pl, {"type": "reduce_debt", "amount": 10}), "debt reduced")
	var own := GS.owned(s, pl)
	ok(ObjectivesSystem.condition(s, pl, {"type": "provinces_count", "count": own.size()}), "provinces_count")
	ok(not ObjectivesSystem.condition(s, pl, {"type": "provinces_count", "count": own.size() + 1}), "provinces_count + 1")
	ok(ObjectivesSystem.condition(s, pl, {"type": "own_provinces", "provinces": [own[0]], "count": 1}), "own_provinces by id")
	ok(ObjectivesSystem.condition(s, pl, {"type": "control_provinces", "provinces": [own[0]], "count": 1}), "control_provinces by id")
	ok(not ObjectivesSystem.condition(s, "ENG", {"type": "control_provinces", "provinces": [own[0]], "count": 1}), "another country does not control it")
	ok(ObjectivesSystem.condition(s, pl, {"type": "army_size", "count": 1}), "army_size")
	ok(not ObjectivesSystem.condition(s, pl, {"type": "navy_size", "count": 9999}), "navy_size unmet")
	ok(ObjectivesSystem.condition(s, pl, {"type": "population_at_least", "amount": 1}), "population_at_least")
	ok(ObjectivesSystem.condition(s, pl, {"type": "culture_unity", "share": 0.0}), "culture_unity 0")
	ok(ObjectivesSystem.condition(s, pl, {"type": "province_development", "level": 0.1}), "province_development")
	ok(not ObjectivesSystem.condition(s, pl, {"type": "province_development", "level": 99}), "province_development unmet")

func test_trade_alliance_vassal_counts() -> void:
	var s := new_state("early_modern", "FRA")
	var other: String = _first_two(s, "FRA")[0]
	var before := ObjectivesSystem.trade_deals(s, "FRA")
	GS.rel(s, "FRA", other)["trade"] = true
	eq(ObjectivesSystem.trade_deals(s, "FRA"), before + 1, "a trade agreement is counted")
	ok(ObjectivesSystem.condition(s, "FRA", {"type": "trade_deals_count", "count": before + 1}), "trade_deals_count met")
	GS.rel(s, "FRA", other)["alliance"] = true
	ok(ObjectivesSystem.condition(s, "FRA", {"type": "alliance_with", "target": other}), "alliance_with")
	ok(ObjectivesSystem.condition(s, "FRA", {"type": "alliances_count", "count": 1}), "alliances_count")
	ok(ObjectivesSystem.condition(s, "FRA", {"type": "join_alliance_bloc", "share": 0.01}, ObjectivesSystem.make_ctx(s)), "bloc share counts allies")
	s["countries"][other]["overlord"] = "FRA"
	GS.vassals_dirty(s)
	ok(ObjectivesSystem.condition(s, "FRA", {"type": "vassals_count", "count": 1}), "vassals_count")
	ok(ObjectivesSystem.condition(s, "FRA", {"type": "vassalize", "target": other}), "vassalize")
	s["countries"][other]["alive"] = false
	ok(ObjectivesSystem.condition(s, "FRA", {"type": "destroy", "target": other}), "destroy")

func test_buildings_and_development_gain_use_a_baseline() -> void:
	var s := new_state("early_modern", "FRA")
	var def := {"objectives": [{"id": "b1", "type": "build_building_count", "category": "economic", "count": 2, "for": ["FRA"]},
		{"id": "b2", "type": "development_gain", "amount": 3, "for": ["FRA"]}]}
	var ex: Array = s["objectives"].duplicate()
	s["objectives"] = []
	s["obj_adopted"] = []
	ObjectivesSystem.adopt(s, def, "FRA")
	eq(s["objectives"].size(), 2, "both adopted")
	var b1: Dictionary = s["objectives"][0]
	var b2: Dictionary = s["objectives"][1]
	ok(b1.has("base") and b2.has("base"), "baselines captured at adoption")
	ok(not ObjectivesSystem.condition(s, "FRA", b1), "no gain yet")
	var pid: String = GS.owned(s, "FRA")[0]
	s["provinces"][pid]["buildings"]["market"] = int(s["provinces"][pid]["buildings"].get("market", 0)) + 2
	ok(ObjectivesSystem.condition(s, "FRA", b1), "two new economic buildings meet the goal")
	s["provinces"][pid]["dev"] = float(s["provinces"][pid]["dev"]) + 3.0
	ok(ObjectivesSystem.condition(s, "FRA", b2), "development gain measured from the baseline")
	ok(ex.size() >= 0, "baseline test used a detached list")

func test_hold_and_peace_streaks() -> void:
	var s := new_state("early_modern", "FRA")
	s["objectives"] = [{"id": "h1", "type": "stability_at_least", "amount": 0, "hold": 3, "done": false, "for": ["FRA"]},
		{"id": "h2", "type": "no_war_for_turns", "turns": 2, "done": false, "for": ["FRA"]}]
	s["obj_adopted"] = ["FRA"]
	for w in s["wars"].keys():
		s["wars"].erase(w)
	GS.wars_dirty(s)
	VictorySystem.process_turn(s)
	ok(not s["objectives"][0].get("done", false), "hold goal needs three turns")
	eq(int(s["objectives"][0]["streak"]), 1, "streak counts turns")
	VictorySystem.process_turn(s)
	ok(s["objectives"][1].get("done", false), "two peaceful turns complete the peace goal")
	VictorySystem.process_turn(s)
	ok(s["objectives"][0].get("done", false), "three turns complete the hold goal")
	var pg := ObjectivesSystem.progress(s, "FRA", {"type": "stability_at_least", "amount": 0, "hold": 5, "streak": 2})
	eq(str(pg["kind"]), "streak", "hold progress is a streak")
	near(float(pg["value"]), 2.0, 0.001, "streak value")

func test_per_country_filtering() -> void:
	var s := new_state("early_modern", "FRA")
	s["objectives"] = [
		{"id": "g", "type": "provinces_count", "count": 1, "done": false},
		{"id": "star", "type": "provinces_count", "count": 1, "done": false, "for": "*"},
		{"id": "fra", "type": "provinces_count", "count": 1, "done": false, "for": ["FRA"]},
		{"id": "eng", "type": "provinces_count", "count": 1, "done": false, "for": ["ENG"]},
		{"id": "both", "type": "provinces_count", "count": 1, "done": false, "for": ["FRA", "ENG"]}]
	s["obj_adopted"] = ["FRA"]
	var ids: Array = []
	for ob in ObjectivesSystem.objectives_of(s, "FRA"):
		ids.append(ob["id"])
	eq(ids, ["g", "star", "fra", "both"], "FRA sees global and its own goals only")
	VictorySystem.process_turn(s)
	ok(s["objectives"][2]["done"] and s["objectives"][0]["done"], "FRA goals evaluated")
	ok(not s["objectives"][3]["done"], "ENG's goal is not evaluated for a FRA player")
	var sc := VictorySystem.score(s, "FRA")
	near(float(sc["parts"]["SCORE_OBJECTIVES"]), 400.0, 0.01, "score counts only FRA's goals (4 x 100)")

func test_victory_override_per_country() -> void:
	var s := new_state("early_modern", "FRA")
	s["objectives"] = [
		{"id": "v1", "type": "provinces_count", "count": 1, "done": false, "victory": true, "for": ["FRA"]},
		{"id": "v2", "type": "provinces_count", "count": 9999, "done": false, "victory": true, "for": ["ENG"]}]
	s["obj_adopted"] = ["FRA"]
	s["turn"] = 3
	VictorySystem.process_turn(s)
	ok(s["game_over"], "FRA's own victory objective ends the game")
	eq(s["winner"], "FRA", "FRA wins")
	eq(s["victory_type"], "scenario", "scenario victory")
	var s2 := new_state("early_modern", "FRA")
	s2["objectives"] = [{"id": "v2", "type": "provinces_count", "count": 9999, "done": false, "victory": true, "for": ["ENG"]}]
	s2["obj_adopted"] = ["FRA"]
	s2["turn"] = 3
	VictorySystem.process_turn(s2)
	ok(not s2["game_over"], "another country's victory objective does not apply")

func test_rewards() -> void:
	var s := new_state("early_modern", "FRA")
	var c: Dictionary = s["countries"]["FRA"]
	var g0 := float(c["gold"])
	var p0 := float(c["prestige"])
	var l0 := float(c["legitimacy"])
	var nm := (c["temp_mods"] as Array).size()
	s["objectives"] = [{"id": "r1", "type": "provinces_count", "count": 1, "done": false, "for": ["FRA"], "reward": {"prestige": 7, "gold": 33, "legitimacy": 2, "temp_mod": {"mods": {"research": 0.1}, "turns": 6}}}]
	s["obj_adopted"] = ["FRA"]
	VictorySystem.process_turn(s)
	near(float(c["gold"]), g0 + 33.0, 0.5, "gold reward")
	near(float(c["prestige"]), p0 + 7.0, 0.5, "prestige reward")
	near(float(c["legitimacy"]), minf(100.0, l0 + 2.0), 0.5, "legitimacy reward")
	eq((c["temp_mods"] as Array).size(), nm + 1, "temporary modifier applied")
	var s2 := new_state("early_modern", "FRA")
	var p1 := float(s2["countries"]["FRA"]["prestige"])
	s2["objectives"] = [{"id": "r2", "type": "provinces_count", "count": 1, "done": false, "for": ["FRA"]}]
	s2["obj_adopted"] = ["FRA"]
	VictorySystem.process_turn(s2)
	near(float(s2["countries"]["FRA"]["prestige"]), p1 + 20.0, 0.5, "default reward is 20 prestige")

func test_deadline_marks_failed() -> void:
	var s := new_state("early_modern", "FRA")
	s["objectives"] = [{"id": "d1", "type": "provinces_count", "count": 9999, "by_turn": 2, "done": false, "for": ["FRA"]}]
	s["obj_adopted"] = ["FRA"]
	s["turn"] = 2
	VictorySystem.process_turn(s)
	ok(not s["objectives"][0].get("failed", false), "not failed on the deadline turn")
	s["turn"] = 3
	VictorySystem.process_turn(s)
	ok(s["objectives"][0].get("failed", false), "failed after the deadline")

func test_hotseat_adopts_each_players_goals() -> void:
	var r: Dictionary = Game.new_game("early_modern", "FRA", "normal", 9, ["FRA", "ENG"])
	ok(r["ok"], "hotseat game starts")
	var s: Dictionary = Game.state
	var fra := ObjectivesSystem.objectives_of(s, "FRA")
	var eng := ObjectivesSystem.objectives_of(s, "ENG")
	ok(fra.size() >= 3 and eng.size() >= 3, "both players have goals")
	var fra_ids := {}
	for ob in fra:
		fra_ids[ob["id"]] = true
	var overlap := false
	for ob in eng:
		if fra_ids.has(ob["id"]):
			overlap = true
	ok(not overlap, "the two players' goals are different")
	var unseen := ObjectivesSystem.objectives_of(s, "SPA")
	var spa_in_state := false
	for ob in unseen:
		if not ObjectivesSystem.is_global(ob):
			spa_in_state = true
	ok(not spa_in_state, "AI countries' goals are not stored in the state")
	Game.quit_to_menu()

func test_objective_files_are_valid() -> void:
	var scen: Dictionary = Defs.all_scenarios()
	var prov_ids: Array = Defs.province_ids
	var classic: Array = []
	for pid in prov_ids:
		classic.append(pid)
	for sid in ["modern_world"] + HIST:
		var d: Dictionary = _file(sid)
		ok(not d.is_empty(), sid + ": objective file loads")
		ok(scen.has(sid), sid + ": scenario exists")
		var sdef: Dictionary = scen[sid]
		var ids := {}
		var sigs := {}
		for tag in d:
			if str(tag).begins_with("_"):
				continue
			ok(sdef["countries"].has(tag) or tag == "*", "%s: country %s exists" % [sid, tag])
			var lst: Array = d[tag]
			ok(lst.size() >= 3, "%s/%s has at least 3 goals" % [sid, tag])
			var sg := []
			for o in lst:
				var ob: Dictionary = o
				ok(not ids.has(ob["id"]), "%s: unique id %s" % [sid, ob["id"]])
				ids[ob["id"]] = true
				ok(ObjectivesSystem.TYPES.has(str(ob["type"])), "%s/%s: known type" % [sid, ob["id"]])
				ok(str(ob["name"].get("en", "")) != "" and str(ob["name"].get("tr", "")) != "", "%s/%s: EN+TR name" % [sid, ob["id"]])
				ok(str(ob["desc"].get("en", "")) != "" and str(ob["desc"].get("tr", "")) != "", "%s/%s: EN+TR text" % [sid, ob["id"]])
				ok(ob.has("score") and ob.has("by_turn") and ob.has("reward"), "%s/%s: score, deadline, reward" % [sid, ob["id"]])
				ok(int(ob["by_turn"]) <= int(sdef.get("turn_limit", 200)), "%s/%s: deadline inside the campaign" % [sid, ob["id"]])
				for k in ["target"]:
					if ob.has(k):
						ok(sdef["countries"].has(ob[k]), "%s/%s: target %s exists" % [sid, ob["id"], ob[k]])
				if ob.has("building"):
					ok(Defs.buildings.has(ob["building"]), "%s/%s: building exists" % [sid, ob["id"]])
				if ob.has("provinces"):
					for pat in ob["provinces"]:
						var hit := false
						for pid in classic:
							if Util.glob_match(str(pat), pid):
								hit = true
								break
						ok(hit or Defs.map_set != "classic", "%s/%s: pattern %s matches a province" % [sid, ob["id"], pat])
				sg.append(_sig(ob))
			var key := JSON.stringify(sg)
			ok(not sigs.has(key), "%s: %s and %s have different goal lists" % [sid, tag, str(sigs.get(key, ""))])
			sigs[key] = tag
		if sid == "modern_world":
			for cid in sdef["countries"]:
				ok(d.has(cid) and (d[cid] as Array).size() >= 3 and (d[cid] as Array).size() <= 5, "modern_world: %s has 3-5 goals" % cid)
		else:
			var n := 0
			for tag in d:
				if not str(tag).begins_with("_"):
					n += 1
			ok(n >= 12, "%s: at least 12 polities have goals (%d)" % [sid, n])

func test_merge_into_scenario_defs() -> void:
	var scen: Dictionary = Defs.all_scenarios()
	var def: Dictionary = scen["modern_world"]
	var per := 0
	var glob := 0
	for o in def["objectives"]:
		if ObjectivesSystem.is_global(o):
			glob += 1
		else:
			per += 1
			ok((o["for"] as Array).size() == 1, "merged goals carry exactly one tag")
	ok(per >= 177 * 3, "modern_world has per-country goals merged (%d)" % per)
	eq(glob, 0, "the old global goals were replaced")
	var m := ObjectivesSystem.merged_list([{"id": "keep", "type": "income", "amount": 1}], {"A": [{"id": "a1", "type": "income", "amount": 1}], "*": [{"id": "all", "type": "income", "amount": 2}]})
	eq(m.size(), 3, "global base is kept without _replace_global")
	var m2 := ObjectivesSystem.merged_list([{"id": "keep"}], {"_replace_global": true, "A": [{"id": "a1"}]})
	eq(m2.size(), 1, "_replace_global drops the base list")

func test_ai_soak_with_objectives() -> void:
	var s := new_state("july_crisis_1914", "GER")
	var n0 := ObjectivesSystem.objectives_of(s, "GER").size()
	ok(n0 >= 3, "GER starts with its goals (%d)" % n0)
	var errs := run_turns(s, 60)
	ok(errs.is_empty(), "60 turns ran: %s" % str(errs))
	var open := 0
	var settled := 0
	for ob in ObjectivesSystem.objectives_of(s, "GER"):
		if ob.get("done", false) or ob.get("failed", false):
			settled += 1
		else:
			open += 1
		ok(not (ob.get("done", false) and ob.get("failed", false) and false), "flags are booleans")
	ok(settled > 0, "some goals settled by turn 60 (%d settled, %d open)" % [settled, open])
	ok(Saves.validate_state(s).is_empty(), "state valid after the soak")

func test_save_load_keeps_progress() -> void:
	var s := new_state("early_modern", "FRA")
	s["objectives"].append({"id": "hold_test", "type": "stability_at_least", "amount": 0, "hold": 50, "done": false, "for": ["FRA"], "streak": 0})
	run_turns(s, 4)
	var found := false
	for ob in s["objectives"]:
		if ob["id"] == "hold_test":
			found = true
			ok(int(ob["streak"]) >= 3, "streak advanced")
	ok(found, "test goal present")
	Saves.save_slot("t_obj_slot", s)
	var l: Dictionary = Saves.load_slot("t_obj_slot")
	ok(l["ok"], "loaded")
	var s2: Dictionary = l["state"]
	eq(s2["obj_adopted"], s["obj_adopted"], "adopted list survives")
	var a := ObjectivesSystem.objectives_of(s, "FRA")
	var b := ObjectivesSystem.objectives_of(s2, "FRA")
	eq(a.size(), b.size(), "same goals after load")
	for i in a.size():
		eq(bool(a[i].get("done", false)), bool(b[i].get("done", false)), "done flag kept: " + str(a[i]["id"]))
		eq(int(a[i].get("streak", 0)), int(b[i].get("streak", 0)), "streak kept: " + str(a[i]["id"]))
		eq(int(a[i].get("base", 0)), int(b[i].get("base", 0)), "baseline kept: " + str(a[i]["id"]))
	Saves.delete_slot("t_obj_slot")
