extends TestCase
## Structural and soak checks for the modern-day scenario (2026) and the July Crisis 1914 scenario (workstream I).

const IDS: Array[String] = ["modern_world", "july_crisis_1914"]
const MIN_COUNTRIES := {"modern_world": 150, "july_crisis_1914": 60}
const MIN_NAMES := {"modern_world": 400, "july_crisis_1914": 120}
const MIN_HIST := {"modern_world": 0, "july_crisis_1914": 8}
const EFFECTS := ["gold", "manpower", "stability", "legitimacy", "prestige", "admin", "inflation", "debt", "stock", "set_flag", "clear_flag", "temp_mod", "class_sat", "pop_pct", "province_unrest", "province_pop_pct", "province_devastation", "province_dev", "add_building", "destroy_building", "ruler_skill", "kill_ruler", "spawn_rebels", "relation", "research_points", "add_claim", "trigger_event", "disband_pct", "add_regiments", "change_religion_province", "war_exhaustion", "reform_cost_free", "eco_phase", "ci_level"]

func _events_of(id: String) -> Array:
	var out: Array = []
	for eid in Util.sorted_keys(Defs.events):
		if id in Defs.events[eid].get("trigger", {}).get("scenarios", []):
			out.append(Defs.events[eid])
	return out

func test_load_validate_and_metadata() -> void:
	for id in IDS:
		var def: Dictionary = scenario(id)
		ok(not def.is_empty(), "%s is registered" % id)
		eq(ScenarioLoader.validate(def), [], "%s passes ScenarioLoader.validate" % id)
		ok(bool(def.get("approximate", false)), "%s flagged approximate" % id)
		ok(str(def["note"]["en"]).length() > 300 and str(def["note"]["tr"]).length() > 300, "%s has an EN+TR honesty note" % id)
		ok("GAMEPLAY" in str(def["note"]["en"]).to_upper() or id == "july_crisis_1914", "%s note says gameplay simulation" % id)
		ok((def["countries"] as Dictionary).size() >= int(MIN_COUNTRIES[id]), "%s polities (%d)" % [id, (def["countries"] as Dictionary).size()])
		ok((def.get("objectives", []) as Array).size() >= 8, "%s objectives" % id)
		ok((def["province_names"] as Dictionary).size() >= int(MIN_NAMES[id]), "%s province names (%d)" % [id, (def["province_names"] as Dictionary).size()])
	eq(int(scenario("modern_world")["era"]), 5, "modern world is era 5")

func test_capitals_ownership_rulers_claims() -> void:
	for id in IDS:
		var def: Dictionary = scenario(id)
		var s := new_state(id)
		var unowned := 0
		for pid in s["provinces"]:
			if str(s["provinces"][pid]["owner"]) == "" or str(s["provinces"][pid]["owner"]).begins_with("NAT_"):
				unowned += 1
		eq(unowned, 0, "%s: every province has a named owner" % id)
		var heirs := 0
		for cid in def["countries"]:
			var c: Dictionary = s["countries"][cid]
			ok(c["alive"], "%s/%s alive" % [id, cid])
			ok(s["provinces"][c["capital"]]["owner"] == cid, "%s/%s owns its capital" % [id, cid])
			var r: Dictionary = def["countries"][cid]["ruler"]
			ok(str(r.get("name", "")) != "" and int(r.get("age", 0)) > 0, "%s/%s ruler with age" % [id, cid])
			if c["heir"] != null:
				heirs += 1
		ok(heirs >= 8, "%s: monarchies have heirs (%d)" % [id, heirs])
		for cid in def.get("claims", {}):
			ok(s["countries"].has(cid), "%s claimant %s exists" % [id, cid])
			for pat in def["claims"][cid]:
				var hit := false
				for pid in Defs.province_ids:
					if Util.glob_match(str(pat), pid):
						hit = true
						ok(s["provinces"][pid]["owner"] != cid, "%s: %s claims a foreign province (%s)" % [id, cid, pid])
				ok(hit, "%s claim %s resolves" % [id, str(pat)])
		ok(Saves.validate_state(s).is_empty(), "%s start state validates" % id)

func test_province_names_valid() -> void:
	for id in IDS:
		var pn: Dictionary = scenario(id).get("province_names", {})
		for pid in pn:
			ok(Defs.provinces.has(pid), "%s name key %s exists" % [id, pid])
			ok(str(pn[pid].get("en", "")) != "" and str(pn[pid].get("tr", "")) != "", "%s %s bilingual" % [id, pid])

func test_modern_tech_and_units() -> void:
	var s := new_state("modern_world", "USA")
	var c: Dictionary = s["countries"]["USA"]
	var lv := TechSystem.level(c, "industry")
	eq(lv, 4, "advanced modern state starts at level 4")
	ok(TechSystem.avg_level(c) < 5.0, "research stays meaningful (not maxed)")
	ok(Defs.techs.has("industry_5") and TechSystem.can_research(s, "USA", "industry_5")["ok"], "an era-5 technology is researchable in 2026")
	ok(UnitUtil.is_available(s, "USA", "main_battle_tank") and UnitUtil.is_available(s, "USA", "mechanized_infantry"), "modern units available to the USA")
	var poor: Dictionary = s["countries"]["BDI"]
	# TechEra.apply_floor gives every country the tiers older than 140 years, so poorer states may now equal (never exceed) the leader
	ok(TechSystem.avg_level(poor) <= TechSystem.avg_level(c), "poorer states do not start higher")
	ok(TechSystem.level(poor, "industry") >= 3, "the floor lifts even the poorest state to the old tiers")
	var s14 := new_state("july_crisis_1914", "GBR")
	ok(not UnitUtil.is_available(s14, "GBR", "main_battle_tank"), "no tanks in 1914")

func test_events_well_formed() -> void:
	for id in IDS:
		var def: Dictionary = scenario(id)
		var hist := 0
		var rnd := 0
		for e in _events_of(id):
			var eid: String = e["id"]
			ok(e["options"].size() >= 2 and e["options"].size() <= 4, "%s choice count" % eid)
			ok(str(e["title"].get("tr", "")) != "" and str(e["text"].get("tr", "")) != "", "%s bilingual" % eid)
			for tag in e["trigger"].get("countries", []):
				ok(def["countries"].has(tag), "%s trigger country %s" % [eid, tag])
			var tips := {}
			for o in e["options"]:
				ok(str(o["name"].get("tr", "")) != "" and str(o["tip"].get("tr", "")) != "", "%s/%s EN+TR" % [eid, o["id"]])
				tips[JSON.stringify(o["effects"])] = true
				for fx in o["effects"]:
					ok(fx["type"] in EFFECTS, "%s effect %s known" % [eid, fx["type"]])
					if fx["type"] == "relation" and fx.get("target", "") not in ["random_neighbor", "enemy"]:
						ok(def["countries"].has(fx["target"]), "%s relation target %s" % [eid, fx["target"]])
			eq(tips.size(), e["options"].size(), "%s distinct consequences" % eid)
			if e.get("historical", false):
				hist += 1
				ok(str(e.get("source", "")).length() > 20, "%s cites a source" % eid)
			else:
				rnd += 1
				ok(str(e.get("source", "")) == "", "%s random event has no source" % eid)
		ok(hist >= int(MIN_HIST[id]), "%s historical events (%d)" % [id, hist])
		ok(rnd >= 3, "%s random events (%d)" % [id, rnd])
		for eid in def.get("events", []):
			ok(Defs.events.has(eid), "%s lists existing event %s" % [id, eid])

func test_event_options_apply() -> void:
	for id in IDS:
		var def: Dictionary = scenario(id)
		for e in _events_of(id):
			var tags: Array = e["trigger"].get("countries", ["USA", "GBR"])
			var cid: String = str(tags[0])
			if not def["countries"].has(cid):
				cid = str(def["countries"].keys()[0])
			for o in e["options"]:
				var s := new_state(id, cid)
				s["countries"][cid]["gold"] = 3000.0
				var pid := ""
				if e.get("scope", "country") == "province":
					pid = str(GS.owned(s, cid)[0])
				var entry := {"uid": "t", "id": e["id"], "cid": cid, "pid": pid, "other": "", "turn": 0}
				s["events"]["pending"].append(entry)
				ok(EventSystem.apply_option(s, entry, str(o["id"])), "%s/%s applies" % [e["id"], o["id"]])
				ok(Saves.validate_state(s).is_empty(), "%s/%s leaves a valid state" % [e["id"], o["id"]])

func test_sixty_turn_ai_simulation() -> void:
	for id in IDS:
		var s := new_state(id)
		s["players"] = []
		var t0 := Time.get_ticks_msec()
		var errs := run_turns(s, 60)
		var ms := Time.get_ticks_msec() - t0
		print("TURNTIME %s map=%s %.0f ms/turn" % [id, Defs.map_set, float(ms) / 60.0])
		ok(errs.is_empty(), "%s: 60 turns run (%s)" % [id, str(errs)])
		ok(Saves.validate_state(s).is_empty(), "%s: valid after 60 turns: %s" % [id, str(Saves.validate_state(s).slice(0, 3))])
		var bad := 0
		for cid in GS.alive_countries(s):
			for k in ["gold", "debt", "stability", "legitimacy", "prestige", "manpower"]:
				var v := float(s["countries"][cid][k])
				if is_nan(v) or is_inf(v):
					bad += 1
		eq(bad, 0, "%s: no NaN/inf" % id)
		ok(GS.alive_countries(s).size() >= 40, "%s: world populated (%d alive)" % [id, GS.alive_countries(s).size()])

func test_historical_events_fire_in_1914() -> void:
	var s := new_state("july_crisis_1914")
	var seen := false
	for i in 3:
		TurnManager.end_turn(s)
		for k in s["events"]["fired"]:
			if str(k).begins_with("jc_ultimatum|"):
				seen = true
	ok(seen, "jc_ultimatum fired in the first turns")
