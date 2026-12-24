extends TestCase
## Research screen data: every technology is described in EN and TR, unlocks and states are consistent, recommendation works.

func test_every_tech_is_complete() -> void:
	for tid in Defs.techs:
		var t: Dictionary = Defs.techs[tid]
		for f in ["name", "desc", "line_name"]:
			ok(t.get(f) is Dictionary and str(t[f].get("en", "")) != "" and str(t[f].get("tr", "")) != "", "%s has EN and TR %s" % [tid, f])
		ok(not (t["effects"] as Dictionary).is_empty(), "%s has effects" % tid)
		for k in t["effects"]:
			ok(Loc.has_key("MOD_" + str(k).to_upper()), "%s: effect %s has a label" % [tid, k])
		ok(int(t["cost_rp"]) > 0 and int(t["cost_gold"]) > 0, "%s has a cost" % tid)

func test_descriptions_are_short_and_distinct() -> void:
	var seen := {}
	for tid in Defs.techs:
		var d: String = str(Defs.techs[tid]["desc"]["en"])
		ok(d.length() <= 100, "%s description is brief (%d chars)" % [tid, d.length()])
		ok(not seen.has(d), "%s description is unique" % tid)
		seen[d] = true

func test_unlocks_match_unit_requirements() -> void:
	var u := TechInfo.unlocks("artillery_2")
	ok("cannons" in u["units"], "artillery II unlocks cannons")
	ok(TechInfo.unlocks("artillery_a")["units"].is_empty(), "specialisations unlock nothing")
	var total := 0
	for uid in Defs.units:
		var t: Variant = Defs.units[uid].get("tech")
		if t is Array:
			var found := false
			for tid in ["%s_%d" % [t[0], int(t[1])]]:
				found = uid in TechInfo.unlocks(tid)["units"]
			ok(found, "%s is listed under its technology" % uid)
			total += 1
	ok(total > 40, "unit unlocks checked (%d)" % total)

func test_state_eta_next_and_recommend() -> void:
	var s := new_state("early_modern")
	var cid := str(s["human_players"][0]) if s.has("human_players") and not (s["human_players"] as Array).is_empty() else ""
	if cid == "":
		for c in GS.alive_countries(s):
			if not str(c).begins_with("NAT_"):
				cid = c
				break
	var c: Dictionary = s["countries"][cid]
	c["gold"] = 5000.0
	var rec := TechInfo.recommend(s, cid)
	ok(not rec.is_empty(), "something is recommended")
	var tid: String = rec["tid"]
	eq(TechInfo.state(s, cid, tid), "available", "the recommendation can be started")
	ok(TechSystem.start_research(s, cid, tid)["ok"], "and it starts")
	eq(TechInfo.state(s, cid, tid), "active", "now it is active")
	ok(TechInfo.eta_turns(s, cid, tid) > 0, "an ETA is shown")
	var br: String = Defs.techs[tid]["branch"]
	ok(TechInfo.recommend(s, cid, br).is_empty(), "no recommendation for a busy branch")
	var done := ""
	for t2 in c["researched"]:
		done = t2
		break
	eq(TechInfo.state(s, cid, done), "done", "researched techs are done")
	eq(TechInfo.next_in_line("infantry_tactics_2"), "infantry_tactics_3", "next on the line")
	eq(TechInfo.next_in_line("infantry_tactics_5"), "infantry_tactics_6", "tier V is followed by VI")
	eq(TechInfo.next_in_line("infantry_tactics_7"), "", "end of the line (tier VII)")
	ok(TechInfo.state(s, cid, "infantry_tactics_5") in ["locked_prereq", "locked_era"], "a far tech is locked")
	for era in range(1, 6):
		var yrs := TechInfo.era_years(era)
		ok(yrs[0] <= yrs[1] and yrs[0] > 0, "era %d has a year range" % era)
	ok(not TechInfo.positive_is_good("build_cost") and TechInfo.positive_is_good("research"), "effect polarity")
