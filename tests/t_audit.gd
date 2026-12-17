extends TestCase
## Audit regression suite (agent AU): interactions of the newest features and invariants the older suites do not look at.
## tests/au_validate.gd is the deep state validator shared with the soak / fuzz scenes (tests/au_soak.tscn, tests/au_fuzz.tscn).

const V := preload("res://tests/au_validate.gd")

var _old := {}

func _settings(on: bool) -> void:
	if on:
		for k in ["tutorial_done", "advisor_on", "hints_on", "hints_seen", "fog_mode"]:
			_old[k] = Settings.get_value(k)
		Settings.set_value("tutorial_done", true, false)
		Settings.set_value("advisor_on", true, false)
		Advisor.reset_snooze()
	else:
		for k in _old:
			Settings.set_value(k, _old[k], false)
		Advisor.reset_snooze()
		VisionSystem.mode = VisionSystem.STANDARD

func test_deep_validator_stays_clean_with_and_without_lod() -> void:
	for sc in ["early_modern", "medieval_europe"]:
		for mode in ["off", "on"]:
			var s := new_state(sc, "", "normal", 5)
			s["sim_lod"] = mode
			s["players"] = []
			run_turns(s, 10)
			var errs := V.check(s)
			ok(errs.is_empty(), "%s lod=%s: %s" % [sc, mode, "; ".join(errs.slice(0, 3))])

func test_validator_catches_damage() -> void:
	var s := new_state("early_modern")
	var pid: String = GS.owned(s, s["player"])[0]
	s["provinces"][pid]["queue"].append({"bid": "no_such_building", "left": 1, "level": 1, "total": 2})
	ok(not V.check(s).is_empty(), "unknown building in a queue is reported")
	s["provinces"][pid]["queue"].clear()
	s["countries"][s["player"]]["gold"] = NAN
	ok(not V.check(s).is_empty(), "NaN gold is reported")

## SimLod evaluates the standard victory conditions every second turn (a hold counts two): the win must come the same turn or one earlier, never later
## and never be skipped. Driven directly (no turn processing) so it is cheap.
func test_victory_every_second_turn_neither_skips_nor_double_counts() -> void:
	var results := {}
	for mode in ["off", "on"]:
		var s := new_state("early_modern", "", "normal", 5)
		s["sim_lod"] = mode
		s["victory_cfg"] = {"territory_pct": 0.0}
		var me: String = s["player"]
		var won := -1
		for t in range(80, 110):
			s["turn"] = t
			VictorySystem.process_turn(s)
			if bool(s["game_over"]):
				won = t
				break
		results[mode] = won
		ok(won > 0, "%s: a permanently satisfied condition ends the game" % mode)
		if won > 0:
			ok(str(s["victory_type"]) in ["territory", "economic", "diplomatic", "technological", "scenario"], "%s: victory type %s" % [mode, str(s["victory_type"])])
		var hold := int(s["countries"][me].get("victory_hold", {}).get("territory", 0))
		ok(hold <= VictorySystem.HOLD_TURNS + 2, "%s: hold %d never overshoots" % [mode, hold])
	if results["off"] > 0 and results["on"] > 0:
		ok(int(results["off"]) - int(results["on"]) in [0, 1], "LOD win turn %d is the exact turn %d or one earlier" % [results["on"], results["off"]])
	# a condition that stops being satisfied resets its hold (also on an odd, skipped turn)
	var s2 := new_state("early_modern", "", "normal", 5)
	s2["sim_lod"] = "on"
	s2["victory_cfg"] = {"territory_pct": 0.0}
	var me2: String = s2["player"]
	for t in range(80, 86):
		s2["turn"] = t
		VictorySystem.process_turn(s2)
	ok(int(s2["countries"][me2]["victory_hold"]["territory"]) > 0, "hold accumulates")
	s2["victory_cfg"] = {"territory_pct": 5.0}
	for t in range(86, 89):
		s2["turn"] = t
		VictorySystem.process_turn(s2)
	eq(int(s2["countries"][me2]["victory_hold"]["territory"]), 0, "hold resets when the condition lapses")

## A war on a far, dormant country puts it into full detail at once: AI planning and the economy never take the light path while it is at war.
func test_war_declaration_promotes_a_far_country_at_once() -> void:
	var s := new_state("medieval_europe", "", "normal", 11)
	s["sim_lod"] = "on"
	run_turns(s, 8)
	var me: String = s["player"]
	var far := ""
	for cid in s["countries"]:
		if SimLod.tier(s, cid) == 2 and bool(s["countries"][cid]["alive"]) and cid != "REB" and not bool(s["countries"][cid].get("native", false)):
			var chk := DiplomacySystem.can_declare(s, me, cid, "conquest")
			if chk["ok"]:
				far = cid
				break
	if far == "":
		ok(true, "no far country can be attacked in this seed (nothing to check)")
		return
	var r := DiplomacySystem.declare_war(s, me, far, "conquest")
	ok(r.get("ok", false), "war declared on the far country " + far)
	ok(SimLod.ai_runs(s, far), "its AI plans every turn from now on")
	var lt := TurnManager.end_turn(s)
	ok(lt.get("ok", false), "turn ran")
	ok(SimLod.tier(s, far) <= 1, "it is promoted out of tier 2 on the same turn (tier %d)" % SimLod.tier(s, far))
	ok(SimLod.due(s, far), "and updates in full that turn")
	ok(V.check(s).is_empty(), "state valid")

## Trade results reused on odd turns must never carry negative or non-finite payouts, stock or flows.
func test_trade_reuse_never_goes_negative() -> void:
	var s := new_state("medieval_europe", "", "normal", 7)
	s["sim_lod"] = "on"
	s["players"] = []
	for i in 14:
		TurnManager.end_turn(s)
		var t := TradeSystem.ensure(s)
		for cid in t["income"]:
			var v := float(t["income"][cid])
			ok(v >= -0.0001 and is_finite(v), "t%d income of %s is %f" % [i, cid, v])
		for f in t["flows"]:
			ok(float(f[2]) >= 0.0 and is_finite(float(f[2])), "t%d flow value" % i)
		ok(float(t["paid"]) <= float(t["commerce"]) + 0.01, "t%d trade only redistributes (paid %.1f <= commerce %.1f)" % [i, float(t["paid"]), float(t["commerce"])])
		for cid in GS.alive_countries(s):
			for g in s["countries"][cid]["stock"]:
				if float(s["countries"][cid]["stock"][g]) < -0.001:
					fail("t%d %s stock %s negative" % [i, cid, g])
	ok(true, "14 LOD turns")

## The AI budget planner stays finite and sane on hostile inputs (empty budget, huge debt, extreme threat, every difficulty).
func test_ai_budget_finite_on_hostile_inputs() -> void:
	var s := new_state("early_modern")
	var cid := ""
	for c in GS.alive_countries(s):
		if c != s["player"] and c != "REB" and not str(c).begins_with("NAT_"):
			cid = c
			break
	for diff in AISystem.DIFF:
		var P: Dictionary = AISystem.DIFF[diff]
		for case in [{}, {"debt": 1.0e9}, {"debt": 0.0, "gold": -5000.0}, {"budget": {}}, {"budget": {"expenses": 0.0, "net": -1.0e6, "income": 0.0}}]:
			var s2: Dictionary = s.duplicate(true)
			var c: Dictionary = s2["countries"][cid]
			for k in case:
				c[k] = case[k]
			s2["ai"][cid]["threat"] = 1.0e9
			for war in [false, true]:
				var r := AIBudget.reserve(s2, cid, P, war)
				ok(is_finite(r) and r >= AIBudget.MIN_RESERVE, "%s %s reserve %f" % [diff, str(case), r])
				ok(is_finite(AIBudget.surplus(s2, cid, P, war)), "surplus finite")
			ok(AIBudget.build_rounds(AIBudget.surplus(s2, cid, P, false), 0.0) in range(1, 6), "build rounds bounded")
			AIBudget.in_crisis(c)
			AIBudget.war_chest_ok(c)
	ok(true, "planner survived")

## What the build list promises (BuildingEconomy.estimate) is what the budget really gains once the building is finished in a live game.
func test_roi_estimate_matches_the_real_income_change() -> void:
	var s0 := new_state("early_modern", "", "normal", 31)
	var me: String = s0["player"]
	for i in 3:
		TurnManager.end_turn(s0)
	var checked := 0
	for bid in ["market", "tax_office", "workshop", "port"]:
		var best := ""
		for pid in GS.owned(s0, me):
			var chk := ConstructionSystem.can_build(s0, me, pid, bid)
			if chk["ok"] and (chk["shortage"] as Dictionary).is_empty() and int(s0["provinces"][pid]["buildings"].get(bid, 0)) == 0:
				if best == "" or float(s0["provinces"][pid]["pop"]) > float(s0["provinces"][best]["pop"]):
					best = pid
		if best == "":
			continue
		var est := BuildingEconomy.estimate(s0, me, best, bid, 100.0)
		var b: Dictionary = s0.duplicate(true)
		ok(ConstructionSystem.start_build(b, me, best, bid, false)["ok"], "%s started" % bid)
		var turns := 0
		while int(b["provinces"][best]["buildings"].get(bid, 0)) == 0 and turns < 40:
			TurnManager.end_turn(b)
			turns += 1
		ok(turns < 40, "%s finished after %d turns" % [bid, turns])
		var without: Dictionary = b.duplicate(true)
		without["provinces"][best]["buildings"].erase(bid)
		EconomySystem.invalidate_calc(without)
		EconomySystem.invalidate_calc(b)
		var real := float(EconomySystem.budget(b, me)["net"]) - float(EconomySystem.budget(without, me)["net"])
		ok(real > 0.0, "%s really adds income (%.2f)" % [bid, real])
		near(float(est["net"]), real, maxf(0.2, 0.12 * real), "%s estimate %.2f vs real %.2f gold/turn" % [bid, float(est["net"]), real])
		checked += 1
	ok(checked >= 3, "at least three money buildings measured (%d)" % checked)

## The advisor never mutates the state and only names legal actions, in every fog mode.
func test_advisor_is_pure_and_legal_in_every_fog_mode() -> void:
	_settings(true)
	for sc in ["early_modern", "medieval_europe"]:
		for mode in [VisionSystem.OFF, VisionSystem.STANDARD, VisionSystem.STRICT]:
			VisionSystem.mode = mode
			var s := new_state(sc, "", "normal", 9)
			var me: String = s["player"]
			for turn in 4:
				var before := _core_hash(s)
				var sug := Advisor.suggest(s, me)
				eq(_core_hash(s), before, "%s/%s turn %d: asking for advice changes nothing" % [sc, mode, turn])
				if sug["id"] == "build":
					var p: Dictionary = sug["params"]
					var chk := ConstructionSystem.can_build(s, me, str(p["pid"]), str(p["bid"]))
					ok(chk["ok"] and (chk["shortage"] as Dictionary).is_empty(), "%s/%s: suggested building is legal" % [sc, mode])
				elif sug["id"] == "threat_recruit":
					ok(MilitarySystem.can_recruit(s, me, str(sug["action"]["pid"]), str(sug["action"]["uid"]))["ok"], "%s/%s: suggested recruit is legal" % [sc, mode])
				TurnManager.end_turn(s)
	_settings(false)

func _core_hash(s: Dictionary) -> int:
	var d: Dictionary = Saves.export_state(s).duplicate()
	d.erase("relations")
	return JSON.stringify(d, "", true).hash()

## Long-running state never grows without bound: the logs the state carries are capped.
func test_state_logs_are_capped() -> void:
	var s := new_state("early_modern")
	for i in 6000:
		GS.note(s, s["player"], "test", "NOTE_X", {})
		GS.history(s, s["player"], "test", "HIST_X", {})
	ok((s["notes"] as Array).size() <= 5000 and (s["history"] as Array).size() <= 5000, "notes %d history %d" % [(s["notes"] as Array).size(), (s["history"] as Array).size()])

func _norm(s: Dictionary) -> int:
	return JSON.stringify(JSON.parse_string(JSON.stringify(Saves.export_state(s), "", false, true)), "", false, true).hash()

## Commands between the turn end and a save leave unquantised floats in the live state; the save must snap them so the saved game and the
## running game are the same game (found by the command fuzzer: after a save/load the campaign drifted, e.g. another heir was crowned).
func test_save_after_commands_equals_the_running_game() -> void:
	var s := new_state("early_modern", "", "normal", 77)
	run_turns(s, 3)
	var me: String = s["player"]
	s["countries"][me]["gold"] = float(s["countries"][me]["gold"]) + 0.12345678912345
	s["countries"][me]["prestige"] = float(s["countries"][me]["prestige"]) * 1.0000001234
	var pid: String = GS.owned(s, me)[0]
	ConstructionSystem.start_build(s, me, pid, "market", true)
	Saves.save_slot("t_au_q", s)
	var l: Dictionary = Saves.load_slot("t_au_q")
	ok(l["ok"], "loaded")
	eq(_norm(l["state"]), _norm(s), "the loaded game equals the game that was saved (live state included)")
	run_turns(s, 3)
	run_turns(l["state"], 3)
	eq(_norm(l["state"]), _norm(s), "and both continue identically")
	Saves.delete_slot("t_au_q")

## A country born during a regional game (independence, civil war, event vassal) belongs to its parent's side of the frontier.
func test_regional_scope_adopts_new_countries() -> void:
	var s := new_state("medieval_europe", "", "normal", 4)
	RegionScope.apply(s, RegionScope.MODE_REGIONAL)
	ok(RegionScope.is_regional(s), "regional")
	var parent := ""
	for cid in s["scope"]["in"]:
		if GS.owned(s, cid).size() >= 3 and not bool(s["countries"][cid].get("outer", false)):
			parent = cid
			break
	ok(parent != "", "an inner country with three provinces")
	if parent == "":
		return
	var pid: String = GS.owned(s, parent)[0]
	var tag := CivilWar.declare_independence(s, parent, pid, GS.rng_of(s))
	ok(tag != "" and s["countries"].has(tag), "country created: " + tag)
	ok(tag in s["scope"]["in"], "it is listed in the theatre")
	var errs := RegionScope.validate(s)
	ok(errs.is_empty(), "scope record and flags agree: " + str(errs))
	ok(V.check(s).is_empty(), "state valid: " + str(V.check(s).slice(0, 2)))
	run_turns(s, 2)
	ok(V.check(s).is_empty(), "and still valid after two turns")

## Switching to a regional scope while a fleet is at sea bound for what becomes the outer world: it turns back instead of landing there.
func test_scope_change_turns_back_fleets_in_transit() -> void:
	var s := new_state("world_conquest", "", "normal", 5)
	RegionScope.apply(s, RegionScope.MODE_REGIONAL)
	var outer_port := ""
	var inner_port := ""
	var owner := ""
	for pid in Defs.province_ids:
		if not bool(Defs.provinces[pid]["coastal"]):
			continue
		var o := str(s["provinces"][pid]["owner"])
		if bool(s["provinces"][pid].get("outer", false)):
			if outer_port == "":
				outer_port = pid
		elif inner_port == "" and o != "" and o != "REB" and not str(o).begins_with("NAT_") and bool(s["countries"][o]["alive"]):
			inner_port = pid
			owner = o
	ok(outer_port != "" and inner_port != "", "a coastal province on each side of the frontier")
	RegionScope.apply(s, RegionScope.MODE_WORLD)
	var ship := ""
	for uid in Defs.units:
		if bool(Defs.units[uid]["naval"]):
			ship = uid
			break
	var aid := MilitarySystem.create_army(s, owner, inner_port, {ship: 2.0})
	MilitarySystem._begin_transit(s, aid, outer_port, 3)
	RegionScope.apply(s, RegionScope.MODE_REGIONAL)
	ok(s["armies"].has(aid), "the fleet survives the scope change")
	if s["armies"].has(aid):
		eq(str(s["armies"][aid]["transit"]["to"]), inner_port, "and turns back to where it set out from")
	run_turns(s, 4)
	ok(RegionScope.validate(s).is_empty(), "no army ends up in the outer world: " + str(RegionScope.validate(s)))

## Switching the map scope mid-game must drop every cache that reads the outer flags (the diplomacy index survived and the running game then
## differed from the same game loaded from a save).
func test_scope_change_leaves_no_stale_caches() -> void:
	var s := new_state("medieval_europe", "", "normal", 6)
	run_turns(s, 3)
	RegionScope.apply(s, RegionScope.MODE_REGIONAL)
	ok(not (s["_c"] as Dictionary).has("dipl_idx") or DiplomacySystem.bordering(s, str(s["player"])).keys().all(func(c): return not bool(s["countries"][c].get("outer", false))), "no outer neighbour in the diplomacy index")
	Saves.save_slot("t_au_scope", s)
	var l: Dictionary = Saves.load_slot("t_au_scope")
	run_turns(s, 2)
	run_turns(l["state"], 2)
	eq(_norm(l["state"]), _norm(s), "the running game equals the loaded one after a scope change")
	RegionScope.apply(s, RegionScope.MODE_WORLD)
	Saves.save_slot("t_au_scope", s)
	var l2: Dictionary = Saves.load_slot("t_au_scope")
	run_turns(s, 2)
	run_turns(l2["state"], 2)
	eq(_norm(l2["state"]), _norm(s), "and back to the whole world")
	Saves.delete_slot("t_au_scope")
