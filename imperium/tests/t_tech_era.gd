extends TestCase
## Era-aware research: contemporary tiers VI-VII and specialisations, obsolete specialisations from 1900, the tier floor for
## scenarios from 1950, save migration, archived (folded) technologies and archaic doctrines.

func _human(s: Dictionary) -> String:
	for cid in GS.alive_countries(s):
		if not str(cid).begins_with("NAT_") and not bool(s["countries"][cid].get("native", false)):
			return cid
	return ""

func test_contemporary_data_is_complete() -> void:
	var tiers := {6: 0, 7: 0}
	var modern := 0
	var old := 0
	for tid in Defs.techs:
		var t: Dictionary = Defs.techs[tid]
		if not bool(t.get("approximate", false)) or int(t["era_year"]) < 1895 or (int(t["level"]) <= 5 and not bool(t.get("spec", false))):
			continue
		if bool(t.get("spec", false)):
			if int(t["level"]) == 5:
				modern += 1
			else:
				old += 1
		else:
			tiers[int(t["level"])] = int(tiers[int(t["level"])]) + 1
	eq(tiers[6], 23, "tier VI exists for every line")
	eq(tiers[7], 23, "tier VII exists for every line")
	eq(modern, 23, "23 modern specialisations")
	eq(old, 18, "18 industrial / world-war specialisations")
	eq(Defs.techs.size(), 138 + 23 + 87, "original 138, tier V (23) and contemporary (87) technologies are merged")
	for lid in Defs.tech_lines:
		ok(Defs.techs.has(lid + "_6") and Defs.techs.has(lid + "_7"), "%s has tiers VI and VII" % lid)
		ok(Defs.techs[lid + "_6"]["prereq"].has(lid + "_5") and Defs.techs[lid + "_7"]["prereq"].has(lid + "_6"), "%s tiers chain" % lid)

func test_no_nuclear_weapons_are_claimed() -> void:
	for tid in Defs.techs:
		var d := str(Defs.techs[tid]["desc"]["en"]).to_lower()
		ok(not ("warhead" in d or "nuclear weapon" in d) or "no nuclear" in d, "%s does not pretend to model nuclear weapons" % tid)
	ok("no nuclear" in str(Defs.techs["naval_warfare_c"]["desc"]["en"]).to_lower() or not ("nuclear" in str(Defs.techs["naval_warfare_c"]["desc"]["en"]).to_lower()), "deterrence fleets are an abstraction")

func test_obsolescence_rules() -> void:
	ok(not TechEra.is_obsolete(1899, "infantry_tactics_a"), "nothing is obsolete before 1900")
	ok(TechEra.is_obsolete(1900, "infantry_tactics_a"), "a militia levy spec is obsolete in 1900")
	ok(not TechEra.is_obsolete(2026, "infantry_tactics_c"), "a 1990s specialisation is current in 2026")
	ok(TechEra.is_obsolete(2026, "infantry_tactics_x"), "a 1940 specialisation is obsolete in 2026")
	ok(not TechEra.is_obsolete(1914, "infantry_tactics_x") and not TechEra.is_obsolete(1914, "infantry_tactics_w"), "industrial and world-war specs are current in 1914")
	ok(not TechEra.is_obsolete(2026, "infantry_tactics_1"), "main tiers are never obsolete (they are archived once done)")

func test_modern_world_hides_the_old_tree() -> void:
	var s := new_state("modern_world")
	var cid := _human(s)
	var year := TechEra.year_of(s)
	ok(year >= 2025, "modern world is the present day")
	var avail := TechSystem.available(s, cid)
	ok(avail.size() > 10, "something can be researched")
	for tid in avail:
		ok(not TechEra.is_obsolete(year, tid), "%s is not obsolete" % tid)
	var c: Dictionary = s["countries"][cid]
	var r := TechSystem.can_research(s, cid, "cavalry_doctrine_a")
	ok(not r["ok"], "dragoon-era specialisation cannot be started")
	ok(str(r.get("reason", "")) in ["TECH_ERR_OBSOLETE", "TECH_ERR_DONE"], "reason: obsolete")
	for line in Defs.tech_lines:
		for lv in range(1, 5):
			ok(c["researched"].has("%s_%d" % [line, lv]), "%s tier %d is mastered" % [line, lv])
	ok(avail.has("infantry_tactics_5") or c["researched"].has("infantry_tactics_5"), "tier V is on offer")

func test_archived_folds_finished_old_tiers_and_obsolete_specs() -> void:
	var s := new_state("modern_world")
	var cid := _human(s)
	var c: Dictionary = s["countries"][cid]
	var year := TechEra.year_of(s)
	ok(TechEra.is_archived(year, c, "infantry_tactics_1"), "a finished 1000 tier is folded")
	ok(TechEra.is_archived(year, c, "cavalry_doctrine_a"), "an obsolete spec is hidden")
	ok(not TechEra.is_archived(year, c, "infantry_tactics_5"), "the current tier stays visible")
	ok(not TechEra.is_archived(year, c, "infantry_tactics_c"), "a current specialisation stays visible")
	var m := new_state("medieval_europe")
	var mc: Dictionary = m["countries"][_human(m)]
	for tid in Defs.techs:
		ok(not TechEra.is_archived(TechEra.year_of(m), mc, tid), "nothing is archived in the Middle Ages (%s)" % tid)

func test_floor_applies_from_1950_only() -> void:
	var s := new_state("modern_world")
	var cid := _human(s)
	var year := TechEra.year_of(s)
	for line in Defs.tech_lines:
		for lv in range(1, 5):
			var tid := "%s_%d" % [line, lv]
			if int(Defs.techs[tid]["era_year"]) < year - TechEra.FLOOR_LAG:
				for oid in GS.alive_countries(s):
					if not bool(s["countries"][oid].get("native", false)):
						ok(s["countries"][oid]["researched"].has(tid), "%s has %s" % [oid, tid])
						break
	var e := new_state("early_modern")
	eq(TechEra.apply_floor(e, _human(e)), 0, "scenarios before 1950 get no floor")

func test_migrate_restores_floor_and_keeps_research_in_progress() -> void:
	var s := new_state("modern_world")
	var cid := _human(s)
	var c: Dictionary = s["countries"][cid]
	c["researched"].erase("infantry_tactics_1")
	c["researched"].erase("agriculture_2")
	c["research"]["progress"]["infantry_tactics_5"] = 321.0
	c["research"]["current"]["military"] = "infantry_tactics_5"
	TechEra.migrate(s)
	ok(c["researched"].has("infantry_tactics_1") and c["researched"].has("agriculture_2"), "missing old tiers are granted")
	eq(c["research"]["progress"]["infantry_tactics_5"], 321.0, "progress is kept")
	eq(c["research"]["current"]["military"], "infantry_tactics_5", "the active research is kept")
	var bare := {"countries": {"X": {"researched": {}, "tech_level": {}}}, "start_year": 2026, "start_month": 1, "turn": 0}
	TechEra.migrate(bare)
	ok(not bare.has("_c"), "migration leaves no cache behind")
	ok((bare["countries"]["X"]["researched"] as Dictionary).has("infantry_tactics_1"), "a bare modern state is migrated too")

func test_research_in_progress_on_an_obsolete_spec_can_finish() -> void:
	var s := new_state("modern_world")
	var cid := _human(s)
	var c: Dictionary = s["countries"][cid]
	c["researched"].erase("cavalry_doctrine_a")
	ok(not TechSystem.can_research(s, cid, "cavalry_doctrine_a")["ok"], "cannot start")
	c["research"]["progress"]["cavalry_doctrine_a"] = 50.0
	c["research"]["current"]["military"] = ""
	ok(TechSystem.can_research(s, cid, "cavalry_doctrine_a")["ok"], "research already under way is not cancelled")

func test_1914_offers_industrial_and_world_war_specs() -> void:
	var s := new_state("july_crisis_1914")
	var cid := _human(s)
	var year := TechEra.year_of(s)
	var avail := TechSystem.available(s, cid)
	for tid in avail:
		ok(not TechEra.is_obsolete(year, tid), "%s is current in 1914" % tid)
	var seen := 0
	for tid in Defs.techs:
		var t: Dictionary = Defs.techs[tid]
		if bool(t.get("spec", false)) and int(t["era_year"]) >= 1895 and int(t["era_year"]) <= 1916:
			seen += 1
			ok(not TechEra.is_obsolete(year, tid), "%s is not hidden in 1914" % tid)
	eq(seen, 9 + 0, "nine industrial specialisations of 1895-1916")

func test_early_scenarios_keep_the_original_tree() -> void:
	var s := new_state("medieval_europe")
	var cid := _human(s)
	for tid in TechSystem.available(s, cid):
		ok(int(Defs.techs[tid]["era_year"]) <= TechEra.year_of(s) + 150, "%s is not a modern technology" % tid)
	for tid in ["infantry_tactics_6", "infantry_tactics_7", "science_c", "science_x"]:
		ok(not TechSystem.available(s, cid).has(tid), "%s is not offered in the Middle Ages" % tid)

func test_archaic_doctrines() -> void:
	var s := new_state("modern_world")
	var cid := _human(s)
	ok(DoctrineSystem.is_obsolete(s, "feudal_levy") and DoctrineSystem.is_obsolete(s, "linear_firepower"), "archaic doctrines are obsolete in 2026")
	ok(not DoctrineSystem.is_obsolete(s, "fortress_defence"), "timeless doctrines are not")
	for slot in DoctrineSystem.SLOTS:
		for did in DoctrineSystem.available(s, cid, slot):
			ok(not DoctrineSystem.is_obsolete(s, did), "%s is not offered" % did)
	var c: Dictionary = s["countries"][cid]
	DoctrineSystem.ensure(s, cid)
	c["doctrine"]["land"] = "linear_firepower"
	DoctrineSystem.ensure(s, cid)
	eq(c["doctrine"]["land"], "linear_firepower", "a holder keeps the archaic doctrine")
	c["doctrine"]["land"] = "fortress_defence"
	c["doctrine"]["since"]["land"] = -99
	c["gold"] = 1.0e6
	eq(DoctrineSystem.can_switch(s, cid, "linear_firepower").get("reason", ""), "DOC_ERR_LOCKED", "an archaic doctrine cannot be re-adopted")
	var modern := ["combined_arms", "network_centric", "precision_strike", "layered_defence", "expeditionary", "carrier_strike", "missile_fleet", "sea_denial"]
	for did in modern:
		ok(DoctrineSystem.get_def(did).has("slot"), "%s exists" % did)
		ok(not DoctrineSystem.is_obsolete(s, did), "%s is current in 2026" % did)
	var early := new_state("medieval_europe")
	for did in DoctrineSystem.ids_for_slot("land"):
		ok(not DoctrineSystem.is_obsolete(early, did), "%s is not archaic in the Middle Ages" % did)

func test_audit_research_is_clean_in_every_scenario() -> void:
	for id in Util.sorted_keys(Defs.all_scenarios()):
		var s := new_state(id)
		var bad := UnitEraAudit.audit_research(s)
		ok(bad.is_empty(), "%s: %d research anomalies, e.g. %s" % [id, bad.size(), str(bad.slice(0, 3))])
