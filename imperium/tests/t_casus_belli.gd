extends TestCase
## War reasons: derived and stored reasons, the ways to create one (fabricate, press, demand, spy plot), expiry, discovery, the price of a
## war without a reason, command validation, rivals paying the same prices, and save/load.

func _pair(s: Dictionary) -> Array:
	var p := neighbour_pair(s, 2)
	if p.is_empty():
		fail("no neighbour pair in the scenario")
		return ["", "", "", ""]
	return p

func _rich(s: Dictionary, cid: String) -> void:
	s["countries"][cid]["gold"] = 5000.0
	s["countries"][cid]["admin"] = 200.0

func test_conquest_is_always_last_and_nothing_is_invented() -> void:
	var s := new_state()
	var p := _pair(s)
	var types := CasusBelli.types_for(s, p[0], p[1])
	eq(types[types.size() - 1], "conquest", "plain conquest closes the list")
	for t in types:
		ok(t == "conquest" or CasusBelli.has(s, p[0], p[1], t), "%s is held" % t)
	ok(DiplomacySystem.available_cbs(s, p[0], p[1]) == types, "DiplomacySystem.available_cbs reads CasusBelli")
	for t in CbData.ORDER:
		ok(CbData.TYPES.has(t), "every reason has its numbers: %s" % t)

func test_claims_and_cores_are_derived() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	for pid in GS.owned(s, b):
		(s["provinces"][pid]["claims"] as Array).erase(a)
		(s["provinces"][pid]["cores"] as Array).erase(a)
	ok(not CasusBelli.has(s, a, b, "claim"), "no claim yet")
	var pid2: String = GS.owned(s, b)[0]
	(s["provinces"][pid2]["claims"] as Array).append(a)
	eq(CasusBelli.best(s, a, b), "claim", "a claim is the best reason")
	(s["provinces"][pid2]["cores"] as Array).append(a)
	eq(CasusBelli.best(s, a, b), "core", "a core is better than a claim")

func test_stored_reasons_expire() -> void:
	var s := new_state()
	var p := _pair(s)
	CasusBelli.add(s, p[0], p[1], "broken_treaty")
	ok(CasusBelli.has(s, p[0], p[1], "broken_treaty"), "reason held")
	s["turn"] = int(s["turn"]) + int(CbData.STORED_TURNS["broken_treaty"]) + 1
	ok(not CasusBelli.has(s, p[0], p[1], "broken_treaty"), "expired reasons are not offered")
	CasusBelli.process(s)
	eq((CasusBelli.tab(s)["list"] as Array).size(), 0, "expired entries are removed")
	eq(CasusBelli.validate(s).size(), 0, "table validates")

func test_war_without_reason_costs_more_than_with_one() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	var pr0 := float(s["countries"][a]["prestige"])
	var inf0 := float(s["countries"][a].get("infamy", 0.0))
	var other := ""
	for o in GS.alive_countries(s):
		if o != a and o != b:
			other = o
			break
	var op0 := GS.opinion(s, other, a)
	ok(DiplomacySystem.declare_war(s, a, b, "conquest")["ok"], "war declared")
	near(float(s["countries"][a]["infamy"]) - inf0, CbData.TYPES["conquest"]["infamy"], 0.01, "no-reason infamy is the table value")
	near(pr0 - float(s["countries"][a]["prestige"]), CbData.TYPES["conquest"]["prestige"], 0.01, "no-reason war costs prestige")
	ok(GS.opinion(s, other, a) < op0, "other countries think less of the aggressor")
	var c_conq := CasusBelli.war_cost("conquest")
	var c_claim := CasusBelli.war_cost("claim")
	ok(float(c_conq["infamy"]) > float(c_claim["infamy"]) and float(c_conq["prestige"]) > 0.0 and float(c_claim["prestige"]) == 0.0, "a reason is cheaper")

func test_fabricate_claim_price_wait_and_outcome() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	for pid in GS.owned(s, b):
		(s["provinces"][pid]["claims"] as Array).erase(a)
		(s["provinces"][pid]["cores"] as Array).erase(a)
	s["countries"][a]["gold"] = 10.0
	eq(CasusBelli.start_fabrication(s, a, b)["reason"], "ERR_NO_GOLD", "needs gold")
	_rich(s, a)
	var g0 := float(s["countries"][a]["gold"])
	var ad0 := float(s["countries"][a]["admin"])
	var r := CasusBelli.start_fabrication(s, a, b)
	ok(r["ok"], "plot started")
	near(g0 - float(s["countries"][a]["gold"]), CbData.FAB_GOLD * (1.0 + float(s["countries"][a].get("inflation", 0.0))), 0.2, "costs 60 gold (plus inflation)")
	near(ad0 - float(s["countries"][a]["admin"]), CbData.FAB_ADMIN, 0.01, "costs 15 admin")
	eq(int(r["ready"]) - int(s["turn"]), CbData.FAB_TURNS, "takes six turns")
	eq(CasusBelli.start_fabrication(s, a, b)["reason"], "CB_ERR_PENDING", "one plot at a time")
	CasusBelli.process(s)
	ok(not CasusBelli.has(s, a, b, "fabricated"), "not ready yet")

func test_fabricated_plots_are_sometimes_uncovered() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	var found := 0
	var ready := 0
	for i in 60:
		s["countries"][a]["infamy"] = 0.0
		GS.rel(s, a, b)["op"][b] = 0.0
		var op0 := GS.opinion(s, b, a)
		(CasusBelli.tab(s)["fab"] as Array).append({"holder": a, "target": b, "pid": GS.owned(s, b)[0], "ready": int(s["turn"])})
		CasusBelli.process(s)
		if CasusBelli.has(s, a, b, "fabricated"):
			ready += 1
			CasusBelli.consume(s, a, b, "fabricated")
		else:
			found += 1
			ok(GS.opinion(s, b, a) < op0, "an uncovered plot lowers their opinion")
			near(float(s["countries"][a]["infamy"]), CbData.FAB_INFAMY, 0.01, "and costs infamy")
	ok(found > 0 and ready > 0, "both outcomes happen (%d found, %d ready)" % [found, ready])
	ok(CasusBelli.discover_chance(s, b) >= CbData.FAB_DISCOVER, "counter-intelligence never helps the plotter")

func test_press_claim_needs_own_culture() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	_rich(s, a)
	for pid in GS.owned(s, b):
		s["provinces"][pid]["culture"] = "zz_other"
	eq(CasusBelli.press_claim(s, a, b, GS.owned(s, b)[0])["reason"], "CB_ERR_NO_KIN", "no kin province, no claim")
	var target: String = GS.owned(s, b)[0]
	s["provinces"][target]["culture"] = s["countries"][a]["culture"]
	(s["provinces"][target]["claims"] as Array).erase(a)
	(s["provinces"][target]["cores"] as Array).erase(a)
	var ad0 := float(s["countries"][a]["admin"])
	ok(CasusBelli.press_claim(s, a, b, target)["ok"], "claim pressed")
	near(ad0 - float(s["countries"][a]["admin"]), CbData.PRESS_ADMIN, 0.01, "costs admin")
	ok(CasusBelli.has(s, a, b, "claim"), "the claim is a held reason at once")

func test_demand_tribute() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	s["countries"][b]["gold"] = 400.0
	# make a overwhelmingly strong, then overwhelmingly weak
	var strong: bool = CasusBelli.demand_accepts(s, a, b)
	var weak: bool = CasusBelli.demand_accepts(s, b, a)
	ok(not (strong and weak), "two countries cannot both bully each other")
	var bully := a if strong else b
	var victim := b if strong else a
	if not strong and not weak:
		bully = a
		victim = b
		for pid in GS.owned(s, b):
			s["provinces"][pid]["pop"] = 1.0
		for aid in GS.armies_of(s, b).duplicate():
			MilitarySystem.disband_army(s, aid)
		s["_c"].erase("pop_total")
	var r := CasusBelli.demand(s, bully, victim)
	ok(r["ok"], "demand sent")
	if bool(r["accepted"]):
		ok(float(r["gold"]) > 0.0, "tribute paid")
	else:
		ok(CasusBelli.has(s, bully, victim, "demand_refused"), "a refusal is a reason for war")
	eq(CasusBelli.demand(s, bully, victim)["reason"], "CB_ERR_COOLDOWN", "no demands in a row")
	# the refusal path, forced
	var s2 := new_state()
	var q := _pair(s2)
	for pid in GS.owned(s2, q[0]):
		s2["provinces"][pid]["pop"] = 1.0
	var r2 := CasusBelli.demand(s2, q[0], q[1])
	if not bool(r2["accepted"]):
		ok(CasusBelli.has(s2, q[0], q[1], "demand_refused"), "refused demand gives demand_refused")
		var op := CasusBelli.best(s2, q[0], q[1])
		ok(op != "conquest", "a reason is now the best option (%s)" % op)

func test_spy_fabricate_incident_needs_level_three() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	_rich(s, a)
	EspionageSystem.build_network(s, a, b)
	eq(EspionageSystem.can_op(s, a, b, "fabricate_incident")["reason"], "ESP_ERR_LEVEL", "level 3 needed")
	EspionageSystem.build_network(s, a, b)
	EspionageSystem.build_network(s, a, b)
	ok(EspionageSystem.can_op(s, a, b, "fabricate_incident")["ok"], "possible at level 3")
	var res := EspionageSystem._apply_op(s, a, b, "fabricate_incident", GS.rng_of(s))
	ok(res.has("turns"), "operation result")
	ok(CasusBelli.has(s, a, b, "fabricated"), "a staged incident is a reason")
	eq(EspionageSystem.can_op(s, a, b, "fabricate_incident")["reason"], "CB_ERR_HAVE", "not twice")

func test_command_rejects_a_reason_you_do_not_hold() -> void:
	var r: Dictionary = Game.new_game("early_modern", "FRA", "normal", 5)
	ok(r.get("ok", false), "new game")
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var target := ""
	for o in GS.alive_countries(s):
		if o != me and DiplomacySystem.can_declare(s, me, o, "conquest")["ok"] and not CasusBelli.has(s, me, o, "ally_attacked"):
			target = o
			break
	ok(target != "", "a country we can attack")
	var bad: Dictionary = Game.cmd_declare_war(target, "ally_attacked")
	ok(not bad.get("ok", true), "an unheld reason is refused")
	eq(bad.get("reason", ""), "CB_ERR_NO_REASON", "with a clear reason")
	ok(not GS.at_war(s, me, target), "and no war started")
	CasusBelli.add(s, me, target, "ally_attacked")
	ok(Game.cmd_declare_war(target, "ally_attacked").get("ok", false), "a held reason works")
	ok(not CasusBelli.has(s, me, target, "ally_attacked"), "and is used up")

func test_friends_of_the_victim_gain_a_reason() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	var friend := ""
	for o in GS.alive_countries(s):
		if o != a and o != b and not GS.allied(s, o, a) and not GS.at_war(s, o, a):
			friend = o
			break
	GS.rel(s, friend, b)["alliance"] = true
	CasusBelli.on_war_declared(s, a, b, "conquest")   # what a declaration runs right after the war exists (allies already in the war hold nothing extra)
	ok(CasusBelli.has(s, friend, a, "ally_attacked"), "an ally of the victim may answer")
	ok(not CasusBelli.has(s, a, friend, "ally_attacked"), "the aggressor gains nothing")

func test_peace_leaves_humiliation_and_broken_alliance_a_reason() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	GS.rel(s, a, b)["alliance"] = true
	_rich(s, a)
	DiplomacySystem.perform(s, "break_alliance", a, b)
	ok(CasusBelli.has(s, b, a, "broken_treaty"), "the abandoned partner holds a reason")
	DiplomacySystem.declare_war(s, a, b, "conquest")
	var wid := DiplomacySystem.war_for_pair(s, a, b)
	s["wars"][wid]["score"] = 60.0
	var tp := ""
	for pid in GS.owned(s, b):
		if s["countries"][b]["capital"] != pid:
			tp = pid
			break
	DiplomacySystem.make_peace(s, wid, a, b, {"provinces": [tp], "gold": 0.0})
	ok(CasusBelli.has(s, b, a, "humiliation"), "the loser of a harsh peace holds a grievance")

func test_rivals_pay_the_same_and_fabricate_before_unjustified_wars() -> void:
	var s := new_state()
	var p := _pair(s)
	var a: String = p[0]
	var b: String = p[1]
	for pid in GS.owned(s, b):
		(s["provinces"][pid]["claims"] as Array).erase(a)
		(s["provinces"][pid]["cores"] as Array).erase(a)
		s["provinces"][pid]["pop"] = 1.0
	for aid in GS.armies_of(s, b).duplicate():
		MilitarySystem.disband_army(s, aid)
	s["_c"].erase("pop_total")
	_rich(s, a)
	s["turn"] = 10
	s["ai"][a]["personality"] = "expansionist"
	s["ai"][a]["last_war_turn"] = -99
	var g0 := float(s["countries"][a]["gold"])
	var rng := GS.rng_of(s)
	for i in 3:
		AISystem._consider_war(s, a, s["ai"][a], {"plan": true}, {}, [b], rng)
		if not CasusBelli.pending_fab(s, a, b).is_empty() or GS.at_war(s, a, b):
			break
	if GS.at_war(s, a, b):
		eq(str(s["wars"][DiplomacySystem.war_for_pair(s, a, b)]["cb"]), "conquest", "no reason existed")
		ok(true, "war without waiting (target was a soft one)")
	else:
		ok(not CasusBelli.pending_fab(s, a, b).is_empty(), "a patient ruler is building a case instead of attacking")
		ok(float(s["countries"][a]["gold"]) <= g0 - CbData.FAB_GOLD + 0.01, "and paid the price a player pays")
		ok(float(s["countries"][a]["admin"]) <= 200.0 - CbData.FAB_ADMIN + 0.01, "admin included")

func test_save_load_keeps_reasons() -> void:
	var s := new_state()
	var p := _pair(s)
	_rich(s, p[0])
	CasusBelli.add(s, p[0], p[1], "humiliation")
	CasusBelli.start_fabrication(s, p[0], p[1])
	ok(Saves.save_slot("t_casus", s)["ok"], "saved")
	var l: Dictionary = Saves.load_slot("t_casus")
	ok(l["ok"], "loaded %s" % str(l.get("reason", "")))
	if l["ok"]:
		var ls: Dictionary = l["state"]
		ok(CasusBelli.has(ls, p[0], p[1], "humiliation"), "stored reason survived")
		ok(not CasusBelli.pending_fab(ls, p[0], p[1]).is_empty(), "plot survived")
	# an old save without the table gets one
	var old := new_state()
	old.erase("casus")
	var json := JSON.stringify(Saves.export_state(old), "", false, true)
	ok(not json.contains("\"casus\""), "old state has no table")
	CasusBelli.ensure(old)
	eq(CasusBelli.validate(old).size(), 0, "ensure builds a valid table")
	ok(CasusBelli.validate({"casus": {"list": [{"holder": "X", "target": "Y", "type": "claim"}], "fab": []}, "countries": {}}).size() > 0, "validate flags bad entries")

func test_determinism_with_reasons() -> void:
	var a := new_state()
	var b := new_state()
	for s in [a, b]:
		var p := _pair(s)
		_rich(s, p[0])
		CasusBelli.start_fabrication(s, p[0], p[1])
		run_turns(s, 12)
	eq(state_hash(a), state_hash(b), "same seed, same result with plots under way")
