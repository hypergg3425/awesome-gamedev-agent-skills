extends TestCase
## Era-correct units: for every scenario and every living country the recruitable list is enumerated and checked.

func _scenario_ids() -> Array:
	var ids: Array = Defs.all_scenarios().keys()
	ids.sort()
	return ids

func test_no_era_anomalies_in_any_scenario() -> void:
	for id in _scenario_ids():
		var s := new_state(id)
		var bad: Array = []
		for a in UnitEraAudit.audit_state(s):
			if a["kind"] != "hidden_obsolete":
				bad.append("%s %s %s (%s)" % [a["kind"], a["cid"], a["uid"], a["detail"]])
		ok(bad.is_empty(), "%s: %d anomalies, e.g. %s" % [id, bad.size(), str(bad.slice(0, 3))])

func test_recruit_list_hides_obsolete_units() -> void:
	var s := new_state("modern_world")
	var cid := ""
	for c in GS.alive_countries(s):
		if not str(c).begins_with("NAT_") and TechSystem.level(s["countries"][c], "infantry_tactics") >= 4:
			cid = c
			break
	ok(cid != "", "a modern country exists")
	var list := UnitUtil.recruit_list(s, cid)
	for old in ["spearmen", "pikemen", "archers", "galley", "cog", "knights", "men_at_arms", "bombards", "musketeers"]:
		ok(not (old in list), "%s is not offered next to its upgrade in 2026" % old)
	ok("riflemen" in list or "mechanized_infantry" in list, "a modern infantry unit is offered")
	ok(UnitUtil.available_units(s, cid).size() > list.size(), "obsolete units stay available (for upgrades) but are not listed")

func test_medieval_start_has_no_gunpowder() -> void:
	for id in ["medieval_europe", "third_crusade", "hundred_years_war"]:
		var s := new_state(id)
		for cid in GS.alive_countries(s):
			for uid in UnitUtil.available_units(s, cid):
				ok(UnitUtil.tech_era_year(uid) <= int(GS.date_of(s)["year"]) + UnitUtil.EARLY_SLACK, "%s: %s offered to %s before its era" % [id, uid, cid])

func test_year_gating_tracks_the_calendar() -> void:
	var s := new_state("hundred_years_war")
	var cid := "ENG"
	TechSystem.grant_line_to(s, cid, "infantry_tactics", 2)
	ok(not UnitUtil.is_available(s, cid, "musketeers"), "musketeers need the year, not only the level (1337)")
	s["start_year"] = 1420
	ok(UnitUtil.is_available(s, cid, "musketeers"), "musketeers arrive once the era is near (1420)")

func test_event_grant_is_era_correct() -> void:
	var s := new_state("hundred_years_war")
	var cid := "ENG"
	var before := GS.armies_of(s, cid).size()
	EventSystem.apply_effect(s, {"pid": "", "uid": "x", "cid": cid, "other": ""}, {"type": "add_regiments", "unit": "line_infantry", "n": 2})
	var found := false
	for aid in GS.armies_of(s, cid):
		if s["armies"][aid]["units"].has("line_infantry"):
			found = true
	ok(not found, "an event cannot hand line infantry to a 1337 country")
	ok(GS.armies_of(s, cid).size() >= before, "the grant is replaced, not lost")

func test_upgrade_chain_data() -> void:
	for uid in Defs.units:
		var nxt: String = str(Defs.units[uid].get("upgrades_to", ""))
		if nxt == "":
			continue
		ok(Defs.units.has(nxt), "%s upgrades to an existing unit" % uid)
		ok(Defs.units[nxt]["naval"] == Defs.units[uid]["naval"], "%s keeps land/sea when upgraded" % uid)
		ok(UnitUtil.intro_year(nxt) >= UnitUtil.intro_year(uid), "%s -> %s: the upgrade is not older" % [uid, nxt])
	for uid in Defs.units:
		var art: Variant = Defs.units[uid]
		ok(art.get("name") is Dictionary and str(art["name"].get("tr", "")) != "", "%s has EN and TR names" % uid)

## No scenario offers a specialisation, an old main tier or a doctrine that is obsolete for its date (UnitEraAudit.audit_research),
## and nothing offered is more than OBSOLETE_YEARS old.
func test_no_obsolete_research_in_any_scenario() -> void:
	for id in _scenario_ids():
		var s := new_state(id)
		var bad := UnitEraAudit.audit_research(s)
		ok(bad.is_empty(), "%s: %d obsolete research entries, e.g. %s" % [id, bad.size(), str(bad.slice(0, 3))])
		var year := int(GS.date_of(s)["year"])
		if year < TechEra.OBSOLETE_FROM_YEAR:
			continue
		for cid in s["countries"]:
			var c: Dictionary = s["countries"][cid]
			if not c.get("alive", false) or bool(c.get("native", false)) or cid == "REB":
				continue
			for tid in TechSystem.available(s, cid):
				if bool(Defs.techs[tid].get("spec", false)):
					ok(year - int(Defs.techs[tid]["era_year"]) <= TechEra.SPEC_OBSOLETE_YEARS, "%s/%s: %s is %d years old" % [id, cid, tid, year - int(Defs.techs[tid]["era_year"])])
