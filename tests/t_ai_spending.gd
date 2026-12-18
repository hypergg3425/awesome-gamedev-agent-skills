extends TestCase
## AI budget planner (AIBudget): reserve rules, crisis handling and 100-turn behaviour on three scenarios
## (treasury relative to income, no sustained debt, build slots are used). See docs/AI_ECONOMY.md.

const SCENARIOS := ["medieval_europe", "early_modern", "modern_world"]
var _cache: Dictionary = {}

func _run(scn: String) -> Dictionary:
	if _cache.has(scn):
		return _cache[scn]
	var s := new_state(scn, "", "normal", 4)
	s["players"] = []
	var errs := run_turns(s, 100)
	_cache[scn] = {"s": s, "errs": errs}
	return _cache[scn]

func _pick_ai(s: Dictionary) -> String:
	var best := ""
	var bi := 0.0
	for cid in GS.alive_countries(s):
		var c: Dictionary = s["countries"][cid]
		if not c.get("native", false) and float(c.get("budget", {}).get("income", 0.0)) > bi:
			bi = float(c["budget"]["income"])
			best = cid
	return best

func test_reserve_rules() -> void:
	var s := new_state("early_modern", "", "normal", 5)
	s["players"] = []
	run_turns(s, 3)
	var cid := _pick_ai(s)
	var c: Dictionary = s["countries"][cid]
	var P := AISystem.params(s)
	var peace := AIBudget.reserve(s, cid, P, false)
	var war := AIBudget.reserve(s, cid, P, true)
	ok(peace >= AIBudget.MIN_RESERVE + AIBudget.expenses(c) * AIBudget.MONTHS_PEACE * 0.99, "reserve covers %d turns of expenses" % int(AIBudget.MONTHS_PEACE))
	ok(war > peace, "war reserve (%.0f) is larger than peace reserve (%.0f)" % [war, peace])
	c["debt"] = 500.0
	ok(AIBudget.reserve(s, cid, P, false) > peace, "a debt raises the reserve")
	c["debt"] = 0.0
	var easy := AIBudget.reserve(s, cid, AISystem.DIFF["easy"], false)
	var expert := AIBudget.reserve(s, cid, AISystem.DIFF["expert"], false)
	ok(easy > peace and expert < peace, "difficulty only changes planner quality (easy %.0f > normal %.0f > expert %.0f)" % [easy, peace, expert])
	eq(AIBudget.build_rounds(0.0, 50.0), 1, "one build round without surplus")
	ok(AIBudget.build_rounds(5000.0, 50.0) <= 5, "build rounds capped")
	ok(AIBudget.build_rounds(5000.0, 50.0) > AIBudget.build_rounds(100.0, 50.0), "a bigger surplus starts more constructions")

func test_crisis_and_retrenchment_never_create_gold() -> void:
	var s := new_state("early_modern", "", "normal", 6)
	s["players"] = []
	run_turns(s, 5)
	var cid := _pick_ai(s)
	var c: Dictionary = s["countries"][cid]
	var b: Dictionary = c["budget"]
	c["gold"] = 10.0
	b["net"] = -30.0
	b["expenses"] = float(b["income"]) + 30.0
	ok(AIBudget.in_crisis(c), "empty treasury with a negative net is a crisis")
	ok(not AIBudget.war_chest_ok(c), "no war chest in a crisis")
	var gold_before := float(c["gold"])
	var n_before := GS.armies_of(s, cid).size()
	AIBudget.retrench(s, cid, false)
	ok(float(c["army_funding"]) <= 0.7, "funding reduced")
	ok(GS.armies_of(s, cid).size() <= n_before, "retrenchment only removes armies")
	ok(float(c["gold"]) <= gold_before + 0.001, "retrenchment does not create gold")
	c["gold"] = AIBudget.expenses(c) * 3.0
	c["debt"] = 0.0
	b["net"] = 20.0
	ok(not AIBudget.in_crisis(c), "rich and positive is no crisis")
	ok(AIBudget.war_chest_ok(c), "war chest present")

func test_hundred_turns_treasury_debt_and_slots() -> void:
	for scn in SCENARIOS:
		var r := _run(scn)
		var s: Dictionary = r["s"]
		ok((r["errs"] as Array).is_empty(), "%s: 100 turns complete" % scn)
		var ratios: Array = []
		var n := 0
		var broke := 0
		var heavy_debt := 0
		var built := 0.0
		var rich := 0
		var rich_q := 0
		for cid in GS.alive_countries(s):
			var c: Dictionary = s["countries"][cid]
			if c.get("native", false):
				continue
			var inc := float(c.get("budget", {}).get("income", 0.0))
			if inc < 5.0:
				continue
			n += 1
			ratios.append(float(c["gold"]) / inc)
			broke += 1 if int(c.get("bankrupt_turns", 0)) > 0 else 0
			heavy_debt += 1 if float(c["debt"]) > inc * 12.0 + 500.0 else 0
			built += float(c["stats"].get("buildings_built", 0.0))
			if inc >= 30.0 and float(c["gold"]) > inc * 4.0:
				rich += 1
				var q := 0
				for pid in GS.owned(s, cid):
					q += (s["provinces"][pid]["queue"] as Array).size()
				rich_q += 1 if q > 0 else 0
		ratios.sort()
		var med := float(ratios[ratios.size() / 2])
		var p90 := float(ratios[ratios.size() * 9 / 10])
		print("  t_ai_spending %s: n=%d median gold/income %.1f p90 %.1f bankrupt %d heavy debt %d built/country %.1f rich %d with queue %d" % [scn, n, med, p90, broke, heavy_debt, built / maxf(n, 1.0), rich, rich_q])
		ok(med <= 6.0, "%s: median treasury %.1fx income (<= 6)" % [scn, med])
		ok(p90 <= 8, "%s: p90 treasury %.1fx income (<= 8)" % [scn, p90])
		ok(float(broke) <= maxf(3.0, float(n) * 0.12), "%s: few bankruptcies (%d of %d)" % [scn, broke, n])
		ok(float(heavy_debt) <= maxf(2.0, float(n) * 0.06), "%s: no sustained heavy debt (%d)" % [scn, heavy_debt])
		ok(built / maxf(n, 1.0) >= 1.5, "%s: construction slots are used (%.1f builds per country)" % [scn, built / maxf(n, 1.0)])
		ok(rich == 0 or float(rich_q) / float(rich) >= 0.4, "%s: rich states keep building (%d of %d have a queue)" % [scn, rich_q, rich])
		ok(Saves.validate_state(s).is_empty(), "%s: state valid" % scn)
