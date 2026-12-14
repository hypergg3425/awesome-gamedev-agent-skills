extends TestCase
## Simulation level of detail (workstream AN): tiers, cadence, off = old behaviour, save -> load -> continue, compensation maths.

func _big(mode: String = "on", seed_v: int = 11) -> Dictionary:
	var s := new_state("medieval_europe", "", "normal", seed_v)
	s["sim_lod"] = mode
	return s

func test_rate_compensation() -> void:
	near(SimLod.rate(0.2, 1), 0.2, 0.0, "k=1 returns the rate unchanged")
	near(SimLod.rate(0.2, 4), 1.0 - pow(0.8, 4.0), 1e-12, "k=4 compounds")
	# four single lerp steps equal one compensated step
	var x := 0.0
	for i in 4:
		x = lerpf(x, 100.0, 0.2)
	near(lerpf(0.0, 100.0, SimLod.rate(0.2, 4)), x, 1e-9, "one compensated lerp == four plain lerps")

func test_hazard_matches_k_single_rolls() -> void:
	var n := 40000
	var hits1 := 0
	var hits4 := 0
	var r := GameRng.new(5)
	for i in n:
		for j in 4:
			if r.hazard(0.02):
				hits1 += 1
				break
	r.haz_k = 4
	for i in n:
		if r.hazard(0.02):
			hits4 += 1
	near(float(hits4) / n, float(hits1) / n, 0.006, "one compensated roll fires as often as four single rolls")
	r.haz_k = 1
	var a := GameRng.new(9)
	var b := GameRng.new(9)
	for i in 50:
		eq(a.hazard(0.3), b.chance(0.3), "haz_k 1 is exactly chance()")

func test_off_and_auto() -> void:
	var s := new_state("early_modern")
	run_turns(s, 3)
	ok(not s.has("lod"), "no sim_lod key -> no LOD state (old behaviour)")
	var small := new_state("third_crusade", "", "normal", 3)
	small["countries"] = {"A": small["countries"][small["countries"].keys()[0]]}
	small["sim_lod"] = "auto"
	ok(not SimLod.active(small), "auto is off below 40 polities")
	var big := _big("auto")
	ok(SimLod.active(big), "auto is on for medieval_europe (>= 40 polities)")
	big["sim_lod"] = "off"
	ok(not SimLod.active(big), "explicit off")
	ok(SimLod.mode_of({"sim_lod": "garbage"}) == "off", "unknown mode falls back to off")

func test_tiers_and_cadence() -> void:
	var s := _big()
	run_turns(s, 8)
	ok(s.has("lod"), "lod state exists")
	var n: Array = SimLod.counts(s)
	ok(n[0] > 0 and n[1] > 0 and n[2] > 0, "all three tiers are used %s" % str(n))
	for pl in s["players"]:
		eq(SimLod.tier(s, pl), 0, "player is tier 0")
	for wid in s["wars"]:
		var w: Dictionary = s["wars"][wid]
		if not bool(w.get("ended", false)):
			for cid in w["attackers"] + w["defenders"]:
				if s["countries"][cid]["alive"]:
					ok(SimLod.tier(s, cid) <= 1, "war participant %s is never far (tier %d)" % [cid, SimLod.tier(s, cid)])
	# cadence: a country that stays tier 2 is fully updated every CAD[2] turns with k = elapsed turns
	var dues := {}
	var ks := {}
	var seen2 := {}   # countries that were tier 2 on every turn so far
	for i in 14:
		SimLod.update(s)
		for cid in s["lod"]["tier"]:
			if int(s["lod"]["tier"][cid]) != 2:
				dues.erase(cid)   # a gap is only meaningful while the country stays far
				ks.erase(cid)
			elif SimLod.due(s, cid):
				if not dues.has(cid):
					dues[cid] = []
					ks[cid] = []
				dues[cid].append(int(s["turn"]))
				ks[cid].append(SimLod.elapsed(s, cid))
		run_turns(s, 1)
	var gaps := 0
	var good := 0
	for cid in dues:
		for i in range(1, dues[cid].size()):
			gaps += 1
			var g: int = dues[cid][i] - dues[cid][i - 1]
			ok(g <= SimLod.cad(s, 2), "no gap longer than the cadence (%s: %d)" % [cid, g])
			if g == SimLod.cad(s, 2) and ks[cid][i] == g:
				good += 1
	ok(gaps > 20 and good * 10 >= gaps * 8, "most gaps equal the cadence with k = gap (%d of %d)" % [good, gaps])

func test_trigger_promotes_instantly() -> void:
	var s := _big()
	run_turns(s, 6)
	var far := ""
	for cid in s["lod"]["tier"]:
		if int(s["lod"]["tier"][cid]) == 2 and not str(cid).begins_with("NAT_"):
			far = cid
			break
	ok(far != "", "found a far country")
	var other := ""
	for cid in GS.alive_countries(s):
		if cid != far and int(s["lod"]["tier"][cid]) == 2 and not str(cid).begins_with("NAT_") and cid not in s["players"]:
			other = cid
			break
	DiplomacySystem.start_war(s, [other], [far], "conquest", [], true)
	SimLod.update(s)
	ok(SimLod.tier(s, far) <= 1, "country attacked this turn leaves the far tier at the next update")
	ok(SimLod.tier(s, other) <= 1, "and so does the attacker")
	ok(SimLod.ai_runs(s, far) and not SimLod.ai_far(s, far), "its AI runs every turn from then on")
	run_turns(s, 8)
	ok(SimLod.tier(s, far) <= 1 or not s["countries"][far]["alive"], "after the war it is held at tier <= 1 for a while, no flapping")

func test_light_ticks_are_smooth_and_unbiased() -> void:
	# gold of far countries moves every single turn (no frozen / jumping values) and the mean income matches full detail
	var on := _big("on", 21)
	var off := _big("off", 21)
	run_turns(on, 12)
	run_turns(off, 12)
	var far: Array = []
	for cid in on["lod"]["tier"]:
		if int(on["lod"]["tier"][cid]) == 2 and not str(cid).begins_with("NAT_") and on["countries"][cid]["alive"]:
			far.append(cid)
	ok(far.size() > 10, "enough far countries (%d)" % far.size())
	var frozen := 0
	var prev := {}
	for cid in far:
		prev[cid] = float(on["countries"][cid]["gold"]) - float(on["countries"][cid]["debt"])
	run_turns(on, 1)
	for cid in far:
		if on["countries"][cid]["alive"] and absf(float(on["countries"][cid]["gold"]) - float(on["countries"][cid]["debt"]) - float(prev[cid])) < 1e-9:
			frozen += 1
	ok(frozen <= far.size() / 10, "treasuries of far countries move every turn (%d of %d frozen)" % [frozen, far.size()])
	var si := 0.0
	var so := 0.0
	var n := 0
	for cid in far:
		if on["countries"][cid]["alive"] and off["countries"].get(cid, {}).get("alive", false):
			si += float(on["countries"][cid].get("budget", {}).get("income", 0.0))
			so += float(off["countries"][cid].get("budget", {}).get("income", 0.0))
			n += 1
	ok(n > 10 and absf(si - so) / maxf(so, 1.0) < 0.15, "aggregate income of far countries within 15%% of full detail (%.0f vs %.0f)" % [si, so])

func test_no_cheating_light_budget_is_a_real_budget() -> void:
	var s := _big()
	run_turns(s, 10)
	for cid in s["lod"]["tier"]:
		var c: Dictionary = s["countries"][cid]
		if int(s["lod"]["tier"][cid]) == 2 and c["alive"] and c.has("budget") and not c["budget"].is_empty():
			var b: Dictionary = c["budget"]
			near(float(b["net"]), float(b["income"]) - float(b["expenses"]), 1e-3, "cached budget %s is internally consistent" % cid)
			ok(float(c["gold"]) >= 0.0, "treasury never negative for %s" % cid)

func test_save_load_continue_with_lod() -> void:
	var a := _big("on", 31)
	run_turns(a, 14)
	var b := _big("on", 31)
	run_turns(b, 7)
	Saves.save_slot("t_lod_cont", b)
	var l: Dictionary = Saves.load_slot("t_lod_cont")
	ok(l["ok"], "load")
	var b2: Dictionary = l["state"]
	ok(b2.has("lod"), "lod state survives the save")
	run_turns(b2, 7)
	var ha := JSON.stringify(JSON.parse_string(JSON.stringify(Saves.export_state(a), "", false, true)), "", false, true).hash()
	var hb := JSON.stringify(JSON.parse_string(JSON.stringify(Saves.export_state(b2), "", false, true)), "", false, true).hash()
	eq(hb, ha, "save -> load -> continue is identical with LOD on (saved mid-cadence)")
	ok(Saves.validate_state(b2).is_empty(), "state validates")
	Saves.delete_slot("t_lod_cont")

func test_lod_state_is_json_safe() -> void:
	var s := _big()
	run_turns(s, 5)
	var txt := JSON.stringify(s["lod"])
	ok(JSON.parse_string(txt) is Dictionary, "lod state round-trips through JSON")
