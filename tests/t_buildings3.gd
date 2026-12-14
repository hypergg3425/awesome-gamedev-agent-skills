extends TestCase
## Workstream M: eighteen industrial / modern buildings (data/buildings_modern.json): data, gating, effects, AI and scenario placement.

const MODERN := ["power_plant", "oil_refinery", "highway", "airport", "container_port", "telecom_hub", "internet_exchange", "financial_district", "research_lab",
	"tech_park", "mechanised_base", "air_base", "missile_defense", "nuclear_plant", "modern_hospital", "university_campus", "industrial_park", "renewable_park"]

func _country(s: Dictionary) -> String:
	for cid in GS.alive_countries(s):
		if not str(cid).begins_with("NAT_") and GS.owned(s, cid).size() >= 3:
			return cid
	return ""

func test_data_and_strings() -> void:
	ok(MODERN.size() >= 14, "at least 14 modern buildings")
	for bid in MODERN:
		ok(Defs.buildings.has(bid), "%s loads" % bid)
		var b: Dictionary = Defs.buildings[bid]
		ok(str(b["name"]["en"]) != "" and str(b["name"]["tr"]) != "", "%s names" % bid)
		ok(Loc.has_key("BDESC_" + bid.to_upper()), "%s description key" % bid)
		ok(b["requires"].has("year") and int(b["requires"]["year"]) >= 1880, "%s has a year gate >= 1880" % bid)
		ok(b["requires"].has("tech") or b["requires"].has("building"), "%s has a tech or building prerequisite" % bid)
		ok(float(b["upkeep"]) >= 1.5, "%s has real upkeep" % bid)
		ok(bool(b.get("approximate", false)), "%s marked approximate" % bid)
		ok(UI.icon("b_" + bid) != null, "%s icon" % bid)
		if b["requires"].has("building"):
			ok(Defs.buildings.has(b["requires"]["building"][0]), "%s prerequisite exists" % bid)
		if b["requires"].has("tech"):
			ok(Defs.tech_lines.has(b["requires"]["tech"][0]) and Defs.techs.has("%s_%d" % [b["requires"]["tech"][0], int(b["requires"]["tech"][1])]), "%s tech exists" % bid)
		for k in b["effects"]:
			ok(Loc.has_key("MOD_" + str(k).to_upper()), "%s effect text %s" % [bid, k])

func _modern_ready(s: Dictionary, cid: String, bid: String) -> String:
	var c: Dictionary = s["countries"][cid]
	var pid: String = GS.owned(s, cid)[0]
	var p: Dictionary = s["provinces"][pid]
	p["dev"] = 9.0
	p["queue"] = []
	var rq: Dictionary = Defs.buildings[bid]["requires"]
	for k in c["tech_level"].keys():
		c["tech_level"][k] = 5
	p["buildings"] = {}
	if rq.has("building"):
		p["buildings"][rq["building"][0]] = int(rq["building"][1])
	c["gold"] = 9000.0
	for k in ["iron", "wood", "stone", "coal", "lux"]:
		c["stock"][k] = 200.0
	Defs.provinces[pid]["coastal"] = true if rq.get("coastal", false) else Defs.provinces[pid]["coastal"]
	return pid

func test_era_gating() -> void:
	var old := new_state("early_modern")
	var cid := _country(old)
	for bid in MODERN:
		var pid := _modern_ready(old, cid, bid)
		var r := ConstructionSystem.can_build(old, cid, pid, bid)
		ok(not r["ok"] and r["reason"] == "BUILD_ERR_ERA", "%s is impossible in 1519 even with every technology (%s)" % [bid, r.get("reason", "")])
	var med := new_state("medieval_europe")
	var cm := _country(med)
	for bid in MODERN:
		var pid2 := _modern_ready(med, cm, bid)
		ok(not ConstructionSystem.can_build(med, cm, pid2, bid)["ok"], "%s impossible in the medieval scenario" % bid)

func test_tech_and_year_allow_building() -> void:
	var s := new_state("modern_world")
	var cid := _country(s)
	var built := 0
	for bid in MODERN:
		var pid := _modern_ready(s, cid, bid)
		var r := ConstructionSystem.can_build(s, cid, pid, bid)
		if r["ok"]:
			built += 1
		else:
			ok(r["reason"] in ["BUILD_ERR_COASTAL", "BUILD_ERR_TERRAIN"], "%s buildable in 2026 with tech (%s)" % [bid, r.get("reason", "")])
	ok(built >= 14, "most modern buildings are buildable in 2026 (%d)" % built)
	var pid3 := _modern_ready(s, cid, "financial_district")
	s["countries"][cid]["tech_level"]["banking"] = 4
	eq(ConstructionSystem.can_build(s, cid, pid3, "financial_district")["reason"], "BUILD_ERR_TECH", "financial district needs Digital Finance (banking 5)")

func test_tribal_confederations_cannot() -> void:
	var s := new_state("modern_world")
	var cid := _country(s)
	var pid := _modern_ready(s, cid, "power_plant")
	s["countries"][cid]["gov"] = "tribal_confederation"
	eq(ConstructionSystem.can_build(s, cid, pid, "power_plant")["reason"], "BUILD_ERR_GOV", "tribal confederations cannot build modern buildings")

func _calc(s: Dictionary, pid: String) -> Dictionary:
	EconomySystem.invalidate_calc(s)
	Mods.invalidate(s)
	return EconomySystem.province_calc(s, pid)

func test_economic_effects() -> void:
	var s := new_state("modern_world")
	var cid := _country(s)
	var pid: String = GS.owned(s, cid)[0]
	var p: Dictionary = s["provinces"][pid]
	p["buildings"] = {"workshop": 2, "factory": 2}
	var base := _calc(s, pid)
	p["buildings"] = {"workshop": 2, "factory": 2, "power_plant": 1}
	var pp := _calc(s, pid)
	ok(float(pp["production"]) > float(base["production"]), "power plant raises production")
	ok(float(pp["coal_need"]) > float(base["coal_need"]) + 1.0, "power plant burns coal")
	near(float(pp["upkeep"]) - float(base["upkeep"]), BuildingEconomy.upkeep_of("power_plant", 1, float(p["pop"])), 0.001, "power plant has upkeep (scaled to the province)")
	ok(float(pp["upkeep"]) > float(base["upkeep"]) + 1.0, "power plant upkeep is real")
	p["buildings"] = {"workshop": 2, "factory": 2, "power_plant": 1, "renewable_park": 1}
	var rp := _calc(s, pid)
	ok(float(rp["coal_need"]) < float(pp["coal_need"]), "renewables displace coal")
	p["buildings"] = {"workshop": 2, "oil_refinery": 1}
	var rf := _calc(s, pid)
	p["buildings"] = {"workshop": 2}
	var nb := _calc(s, pid)
	ok(float(rf["mats"]["coal"]) > float(nb["mats"]["coal"]), "refinery yields fuel (coal stock)")
	p["buildings"] = {"port": 2, "container_port": 1}
	var cp := _calc(s, pid)
	p["buildings"] = {"port": 2}
	var pt := _calc(s, pid)
	ok(float(cp["trade_power"]) > float(pt["trade_power"]) + 3.0, "container port raises trade power")
	ok(float(cp["tax"]) > float(pt["tax"]), "container port raises taxes")
	p["buildings"] = {"industrial_park": 1, "factory": 2}
	var ip := _calc(s, pid)
	p["buildings"] = {"factory": 2}
	var fo := _calc(s, pid)
	ok(float(ip["production"]) > float(fo["production"]), "industrial park raises production")
	p["buildings"] = {"nuclear_plant": 1, "power_plant": 1, "factory": 1}
	var np_ := _calc(s, pid)
	p["buildings"] = {"power_plant": 1, "factory": 1}
	var cl := _calc(s, pid)
	ok(float(np_["coal_need"]) < float(cl["coal_need"]), "nuclear plant lowers coal use")
	var pm := Mods.province(s, pid)
	p["buildings"] = {"nuclear_plant": 1}
	Mods.invalidate(s)
	ok(float(Mods.province(s, pid)["stability_local"]) < 0.0, "nuclear plant lowers local order")
	ok(pm != null, "province mods available")

func test_national_effects() -> void:
	var s := new_state("modern_world")
	var cid := _country(s)
	var pid: String = GS.owned(s, cid)[0]
	var p: Dictionary = s["provinces"][pid]
	for pair in [["mechanised_base", "cav_atk"], ["mechanised_base", "move"], ["air_base", "art_atk"], ["air_base", "naval_atk"], ["missile_defense", "fort_def"],
			["missile_defense", "siege_def"], ["financial_district", "credit"], ["financial_district", "interest"], ["internet_exchange", "counter_intel"], ["airport", "prestige"], ["university_campus", "prestige"]]:
		p["buildings"].erase(pair[0])
		Mods.invalidate(s)
		var v0 := Mods.get_mod(s, cid, pair[1])
		p["buildings"][pair[0]] = 1
		Mods.invalidate(s)
		var v1 := Mods.get_mod(s, cid, pair[1])
		ok(v1 != v0, "%s changes national %s (%.3f -> %.3f)" % [pair[0], pair[1], v0, v1])
		p["buildings"].erase(pair[0])
	# soft cap
	for q in GS.owned(s, cid):
		s["provinces"][q]["buildings"]["air_base"] = 3
	Mods.invalidate(s)
	var capd := Mods.get_mod(s, cid, "art_atk")
	for q in GS.owned(s, cid):
		s["provinces"][q]["buildings"].erase("air_base")
	Mods.invalidate(s)
	var none := Mods.get_mod(s, cid, "art_atk")
	ok(capd - none <= float(Mods.NATIONAL["art_atk"]) + 0.001, "air bases are capped")
	# fort defence feeds fortification level
	var fl0 := Mods.fort_level(s, pid)
	p["buildings"]["missile_defense"] = 2
	Mods.invalidate(s)
	ok(Mods.fort_level(s, pid) > fl0, "missile defence raises fort level")

func test_research_and_health() -> void:
	var s := new_state("modern_world")
	var cid := _country(s)
	var pid: String = GS.owned(s, cid)[0]
	var p: Dictionary = s["provinces"][pid]
	p["buildings"] = {"university": 1}
	Mods.invalidate(s)
	var r0 := float(Mods.province(s, pid)["research_pts"])
	p["buildings"] = {"university": 1, "research_lab": 2}
	Mods.invalidate(s)
	ok(float(Mods.province(s, pid)["research_pts"]) > r0 + 3.0, "research labs add research points")
	p["buildings"] = {"hospital": 2, "modern_hospital": 1}
	Mods.invalidate(s)
	ok(float(Mods.province(s, pid)["disease_resist"]) > 0.45, "modern hospital adds disease resistance")

func test_ai_scores_all() -> void:
	var s := new_state("modern_world")
	var cid := _country(s)
	var pid: String = GS.owned(s, cid)[0]
	var W := {"econ": 1.0, "army": 1.0, "trade": 1.0}
	for bid in MODERN:
		ok(AiModernBuildings.score(s, cid, pid, bid, W, false, []) > 0.0, "AI scores %s" % bid)

func test_scenario_placement() -> void:
	for sc in ["modern_world", "july_crisis_1914", "world_conquest"]:
		var s := new_state(sc)
		var n := 0
		var kinds := {}
		for pid in s["provinces"]:
			for bid in s["provinces"][pid]["buildings"]:
				if bid in MODERN:
					n += 1
					kinds[bid] = true
		ok(n > 50, "%s starts with modern buildings (%d, %d kinds)" % [sc, n, kinds.size()])
		if sc == "modern_world":
			ok(kinds.size() >= 10, "modern_world has varied modern buildings (%d)" % kinds.size())
	var ind := new_state("industrial_era")
	var m := 0
	for pid in ind["provinces"]:
		for bid in ind["provinces"][pid]["buildings"]:
			if bid in MODERN:
				m += 1
	eq(m, 0, "1871 starts without modern buildings (year gates)")
	var med := new_state("medieval_europe")
	for pid in med["provinces"]:
		for bid in med["provinces"][pid]["buildings"]:
			ok(bid not in MODERN, "medieval start has no %s" % bid)
	var sv := new_state("modern_world")
	ok(Saves.validate_state(sv).is_empty(), "modern_world validates")

func test_ai_builds_modern_in_60_turns() -> void:
	var s := new_state("modern_world")
	s["players"] = []
	var before := 0
	for pid in s["provinces"]:
		for bid in s["provinces"][pid]["buildings"]:
			if bid in MODERN:
				before += int(s["provinces"][pid]["buildings"][bid])
	eq(run_turns(s, 60), [], "60 turns run")
	var after := 0
	for pid in s["provinces"]:
		for bid in s["provinces"][pid]["buildings"]:
			if bid in MODERN:
				after += int(s["provinces"][pid]["buildings"][bid])
	ok(after > before + 20, "AI builds modern buildings (%d -> %d levels)" % [before, after])
