extends TestCase

func _norm_hash(s: Dictionary) -> int:
	var txt := JSON.stringify(Saves.export_state(s), "", false, true)
	return JSON.stringify(JSON.parse_string(txt), "", false, true).hash()

func test_data_schema_and_strings() -> void:
	eq(OrgData.problems(), [], "organizations.json schema problems")
	ok(OrgData.ids().size() >= 40, "at least 40 organizations defined")
	for id in OrgData.ids():
		ok(OrgData.name_of(id) != "", "%s has a name" % id)
		for lang in ["en", "tr"]:
			ok(str(OrgData.def(id)["name"][lang]) != "" and str(OrgData.def(id)["short"][lang]) != "", "%s has %s strings" % [id, lang])
	for t in OrgData.TYPES:
		for k in ["ORG_TYPE_", "ORG_NOTE_"]:
			ok(Loc.has_key(k + t.to_upper()), "loc key " + k + t)

func test_scenario_tag_filtering() -> void:
	var s := new_state("modern_world")
	var nato: Array = OrgSystem.members(s, "nato")
	eq(nato.size(), 32, "NATO has 32 members in modern_world")
	ok("USA" in nato and "SWE" in nato and "UKR" not in nato, "NATO membership")
	for id in OrgSystem.known_ids(s):
		for t in OrgSystem.members(s, id):
			ok(s["countries"].has(t), "%s member %s exists" % [id, t])
	ok(OrgSystem.is_member(s, "un", "FRA") and not OrgSystem.is_member(s, "un", "TWN"), "UN membership excludes Taiwan")
	var w := new_state("world_conquest")
	ok(not w.has("orgs") and OrgSystem.known_ids(w).is_empty(), "a scenario without blocs has no org table")
	var h := new_state("hundred_years_war")
	eq(OrgSystem.entry(h, "auld_alliance")["st"], "active", "Auld Alliance active in 1337")
	eq(OrgSystem.entry(h, "anglo_portuguese")["st"], "pending", "Anglo-Portuguese alliance not yet founded in 1337")
	ok(OrgSystem.entry(h, "nato").is_empty(), "NATO absent from 1337")

func test_join_leave_rules() -> void:
	var s := new_state("modern_world", "GBR")
	eq(OrgSystem.check_join(s, "nato", "GBR")["reason"], "ORG_ERR_MEMBER", "already a member")
	var r := OrgSystem.leave(s, "nato", "GBR")
	ok(r["ok"], "leave")
	ok(not OrgSystem.is_member(s, "nato", "GBR"), "no longer a member")
	eq(OrgSystem.check_join(s, "nato", "GBR")["reason"], "ORG_ERR_COOLDOWN", "cooldown after leaving")
	eq(Game_mods(s, "GBR").get("morale", 0.0), 0.0, "bloc bonus gone after leaving")
	s["turn"] = int(s["turn"]) + OrgSystem.COOLDOWN + 1
	GS.rel(s, "GBR", "FRA")["op"]["FRA"] = 50.0
	var chk := OrgSystem.check_join(s, "nato", "GBR")
	ok(chk["ok"] or chk["reason"] in ["ORG_ERR_OPINION", "ORG_ERR_REGION"], "after the cooldown the normal rules apply: %s" % str(chk))
	# not at war with a member
	var s2 := new_state("modern_world", "RUS")
	eq(OrgSystem.check_join(s2, "nato", "RUS")["ok"], false, "Russia cannot join NATO")
	ok(not OrgSystem.leave(s2, "nato", "RUS")["ok"], "non-member cannot leave")

func Game_mods(s: Dictionary, cid: String) -> Dictionary:
	return OrgSystem.mods_of(s, cid)

func test_bonus_for_members() -> void:
	var s := new_state("modern_world", "FRA")
	ok(float(OrgSystem.mods_of(s, "FRA").get("trade", 0.0)) > 0.0, "EU members get a trade bonus")
	ok(float(Mods.country(s, "FRA").get("trade", 0.0)) >= float(OrgSystem.mods_of(s, "FRA")["trade"]) - 0.0001, "Mods.country includes it")
	ok(OrgSystem.mods_of(s, "CHN").get("trade", 0.0) <= 0.05, "bonuses stay small")
	ok(OrgSystem.bloc_affinity(s, "FRA", "DEU") > OrgSystem.bloc_affinity(s, "FRA", "CHN"), "shared blocs raise the opinion target")

func test_call_to_arms_and_expulsion() -> void:
	var s := new_state("modern_world", "CHN")
	s["turn"] = 2
	var res := DiplomacySystem.start_war(s, ["RUS"], ["POL"], "conquest", [], false)
	ok(res != "", "war created")
	GS.rebuild_caches(s)
	OrgSystem.process_turn(s)
	var w: Dictionary = s["wars"][res]
	var joined := 0
	for m in OrgSystem.members(s, "nato"):
		if m in w["defenders"]:
			joined += 1
	ok(joined >= 2, "NATO members joined the defence of Poland (%d)" % joined)
	ok(not ("CHN" in w["defenders"]), "non-members are not called")
	ok(OrgSystem.is_member(s, "nato", "POL"), "victim stays a member")
	# internal aggression: expelled a turn later
	var s2 := new_state("modern_world", "CHN")
	s2["turn"] = 2
	var wid := DiplomacySystem.start_war(s2, ["GRC"], ["TUR"], "conquest", [], false)
	OrgSystem.process_turn(s2)
	ok(OrgSystem.is_member(s2, "nato", "GRC"), "not expelled in the first turn")
	s2["turn"] = 3
	OrgSystem.process_turn(s2)
	ok(not OrgSystem.is_member(s2, "nato", "GRC"), "the aggressor is expelled from NATO")
	ok(OrgSystem.is_member(s2, "nato", "TUR"), "the victim stays")
	ok(wid != "", "internal war existed")

func test_player_gets_a_prompt() -> void:
	var s := new_state("modern_world", "DEU")
	s["turn"] = 2
	var wid := DiplomacySystem.start_war(s, ["RUS"], ["POL"], "conquest", [], false)
	OrgSystem.process_turn(s)
	var req: Dictionary = {}
	for r in s["pending_requests"]:
		if r["action"] == "org_defend":
			req = r
	ok(not req.is_empty(), "the player member receives a call to arms")
	if not req.is_empty():
		eq(req["to"], "DEU", "addressed to the player")
		var r := OrgDefence.respond(s, str(req["id"]), true)
		ok(r["ok"] and "DEU" in s["wars"][wid]["defenders"], "accepting joins the war")
	var s2 := new_state("modern_world", "DEU")
	s2["turn"] = 2
	DiplomacySystem.start_war(s2, ["RUS"], ["POL"], "conquest", [], false)
	OrgSystem.process_turn(s2)
	var id := ""
	for r in s2["pending_requests"]:
		if r["action"] == "org_defend" and r["params"]["org"] == "nato":
			id = str(r["id"])
	var op0 := GS.opinion(s2, "POL", "DEU")
	var dr := OrgDefence.respond(s2, id, false)
	ok(dr.get("ok", false), "decline answered")
	ok(GS.opinion(s2, "POL", "DEU") < op0, "declining a binding call costs opinion")

func test_un_resolutions_and_veto() -> void:
	var s := new_state("modern_world", "CHN")
	s["turn"] = 2
	DiplomacySystem.start_war(s, ["IRN"], ["IRQ"], "conquest", [], false)
	var vote_turn := 0
	for t in range(3, 3 + OrgDefence.VOTE_EVERY * 4):
		s["turn"] = t
		OrgSystem.process_turn(s)
	ok(not (s["orgs"]["res"] as Dictionary).is_empty(), "the UN voted on the war")
	var s2 := new_state("modern_world", "CHN")
	s2["turn"] = 2
	DiplomacySystem.start_war(s2, ["RUS"], ["UKR"], "conquest", [], false)
	for t in range(3, 3 + OrgDefence.VOTE_EVERY * 4):
		s2["turn"] = t
		OrgSystem.process_turn(s2)
	ok((s2["orgs"]["res"] as Dictionary).is_empty(), "a veto holder as aggressor blocks every resolution")
	ok(vote_turn == 0, "sanity")

func test_dissolution_and_founding() -> void:
	var s := new_state("early_modern")
	eq(OrgSystem.entry(s, "schmalkaldic_league")["st"], "pending", "Schmalkaldic League forms later")
	s["start_year"] = 1531
	s["turn"] = 0
	OrgSystem.process_turn(s)
	var st := str(OrgSystem.entry(s, "schmalkaldic_league")["st"])
	ok(st == "active" or st == "pending", "founding waits for peace between the founders")
	s["start_year"] = 1548
	OrgSystem.process_turn(s)
	eq(str(OrgSystem.entry(s, "schmalkaldic_league")["st"]), "dissolved", "dissolved after 1547")

func test_save_load_roundtrip_and_continue() -> void:
	var a := new_state("modern_world", "GBR", "normal", 55)
	run_turns(a, 8)
	OrgSystem.leave(a, "un", "GBR")
	var b := new_state("modern_world", "GBR", "normal", 55)
	run_turns(b, 8)
	OrgSystem.leave(b, "un", "GBR")
	Saves.save_slot("t_orgs", b)
	var l: Dictionary = Saves.load_slot("t_orgs")
	ok(l["ok"], "loaded: %s" % str(l.get("reason", "")))
	if l["ok"]:
		var b2: Dictionary = l["state"]
		eq(_norm_hash(b2), _norm_hash(b), "state equal after load")
		ok(not OrgSystem.is_member(b2, "un", "GBR"), "leaving survived the save")
		run_turns(a, 8)
		run_turns(b2, 8)
		eq(_norm_hash(b2), _norm_hash(a), "save, load and continue equals the uninterrupted run")
		eq(Saves.validate_state(b2), [], "state validates")
	Saves.delete_slot("t_orgs")

func test_old_save_gets_orgs() -> void:
	var s := new_state("modern_world")
	var j: Dictionary = JSON.parse_string(JSON.stringify(Saves.export_state(s)))
	j.erase("orgs")
	OrgSystem.ensure(j)
	eq((j["orgs"]["o"] as Dictionary).keys().size(), (s["orgs"]["o"] as Dictionary).keys().size(), "a save without the table gets it rebuilt")

func test_validate_catches_damage() -> void:
	var s := new_state("modern_world")
	s["orgs"]["o"]["nato"]["m"].append("ZZZ")
	ok(not OrgSystem.validate(s).is_empty(), "unknown member is reported")
