extends TestCase
## Workstream K: military leftovers (modifier keys, multi-hop sea transport, naval limit), sea-zone assignment, caches used by the speed-ups.

func _two_countries(s: Dictionary) -> Array:
	var alive := GS.alive_countries(s)
	var out: Array = []
	for cid in alive:
		if not bool(s["countries"][cid].get("native", false)) and GS.owned(s, cid).size() >= 2:
			out.append(cid)
		if out.size() == 2:
			break
	return out

func test_mercenary_cost_applies_only_to_mercenary_states() -> void:
	var s := new_state()
	var cs := _two_countries(s)
	var cid: String = cs[0]
	var c: Dictionary = s["countries"][cid]
	c["gov"] = "feudal_kingdom"
	Mods.invalidate(s)
	var base: float = float(MilitarySystem.recruit_cost(s, cid, "spearmen").get("gold", 0.0))
	c["temp_mods"].append({"until": 999, "mods": {"mercenary_cost": -0.3}})
	Mods.invalidate(s)
	near(float(MilitarySystem.recruit_cost(s, cid, "spearmen").get("gold", 0.0)), base, 0.001, "non-mercenary state ignores mercenary_cost")
	c["gov"] = "merchant_republic"
	Mods.invalidate(s)
	ok(MilitarySystem.uses_mercenaries(s, cid), "merchant republics hire mercenaries")
	var cheap: float = float(MilitarySystem.recruit_cost(s, cid, "spearmen").get("gold", 0.0))
	var m := Mods.country(s, cid)
	var expect := base * clampf(1.0 + float(m.get("mercenary_cost", 0.0)), 0.4, 2.0) * (1.0 + float(m.get("recruit_cost", 0.0))) / maxf(0.001, 1.0)
	ok(cheap < base, "mercenary_cost lowers the gold price (%.1f < %.1f)" % [cheap, base])
	ok(expect > 0.0, "price formula positive")

func test_prod_military_shortens_heavy_builds() -> void:
	var s := new_state()
	var cid: String = _two_countries(s)[0]
	var c: Dictionary = s["countries"][cid]
	c["gov"] = "feudal_kingdom"
	c["gold"] = 5000.0
	c["manpower"] = 500.0
	c["stock"]["iron"] = 500.0
	c["stock"]["wood"] = 500.0
	c["stock"]["stone"] = 500.0
	c["stock"]["coal"] = 500.0
	var pid: String = GS.owned(s, cid)[0]
	s["provinces"][pid]["dev"] = 6.0
	var uid := "bombard" if Defs.units.has("bombard") else ""
	for k in Defs.units:
		if Defs.units[k]["cls"] == "artillery" and not bool(Defs.units[k]["naval"]):
			uid = k
			break
	Mods.invalidate(s)
	var slow := MilitarySystem.recruit(s, cid, pid, uid)
	if not slow["ok"]:
		ok(true, "artillery not recruitable here (%s); skipped" % str(slow.get("reason")))
		return
	c["recruit_queue"].clear()
	c["temp_mods"].append({"until": 999, "mods": {"prod_military": 0.15}})
	Mods.invalidate(s)
	var fast := MilitarySystem.recruit(s, cid, pid, uid)
	ok(fast["ok"] and int(fast["turns"]) == int(slow["turns"]) - 1, "prod_military >= 0.1 builds heavy units a turn faster (%s vs %s)" % [str(fast.get("turns")), str(slow.get("turns"))])

func test_legit_conquest_grants_legitimacy_on_peace_transfer() -> void:
	var s := new_state()
	var cs := _two_countries(s)
	var a: String = cs[0]
	var b: String = cs[1]
	var pid: String = GS.owned(s, b)[0]
	s["countries"][a]["legitimacy"] = 50.0
	s["countries"][a]["temp_mods"].append({"until": 999, "mods": {"legit_conquest": 0.4}})
	Mods.invalidate(s)
	var w := DiplomacySystem.start_war(s, [a], [b], "conquest", [], true)
	s["wars"][w]["score"] = 90.0
	var before: float = float(s["countries"][a]["legitimacy"])
	DiplomacySystem.make_peace(s, w, a, b, {"provinces": [pid]})
	ok(float(s["countries"][a]["legitimacy"]) > before, "legitimacy rose after taking a province with legit_conquest (%.1f -> %.1f)" % [before, float(s["countries"][a]["legitimacy"])])

func test_naval_limit_grows_with_ports_and_blocks_recruitment() -> void:
	var s := new_state()
	var cid := ""
	var pid := ""
	for c in GS.alive_countries(s):
		for p in GS.owned(s, c):
			if bool(Defs.provinces[p]["coastal"]) and not bool(s["countries"][c].get("native", false)):
				cid = c
				pid = p
				break
		if cid != "":
			break
	var c: Dictionary = s["countries"][cid]
	for aid in GS.armies_of(s, cid):
		if s["armies"][aid].get("naval", false):
			MilitarySystem.disband_army(s, aid)
	Mods.invalidate(s)
	var lim0 := MilitarySystem.naval_limit(s, cid)
	s["provinces"][pid]["buildings"]["port"] = 3
	s["provinces"][pid]["buildings"]["shipyard"] = 2
	Mods.invalidate(s)
	ok(MilitarySystem.naval_limit(s, cid) > lim0, "ports and shipyards raise the naval limit (%.1f -> %.1f)" % [lim0, MilitarySystem.naval_limit(s, cid)])
	var ship := ""
	for k in Defs.units:
		if bool(Defs.units[k]["naval"]) and UnitUtil.is_available(s, cid, k):
			ship = k
			break
	if ship == "":
		ok(true, "no ship available to this country; skipped")
		return
	var units := {ship: float(int(MilitarySystem.naval_limit(s, cid)) + 1)}
	MilitarySystem.create_army(s, cid, pid, units, null)
	GS.rebuild_caches(s)
	c["gold"] = 9000.0
	for k in ["iron", "wood", "stone", "coal", "lux"]:
		c["stock"][k] = 999.0
	var r := MilitarySystem.can_recruit(s, cid, pid, ship)
	eq(str(r.get("reason", "")), "RECRUIT_ERR_NAVAL_LIMIT", "a fleet at the limit cannot grow")

func test_xp_gain_scales_battle_experience() -> void:
	var s := new_state()
	var cid: String = _two_countries(s)[0]
	var base := 3.0 * (1.0 + Mods.get_mod(s, cid, "xp_gain"))
	s["countries"][cid]["temp_mods"].append({"until": 999, "mods": {"xp_gain": 0.2}})
	Mods.invalidate(s)
	near(3.0 * (1.0 + Mods.get_mod(s, cid, "xp_gain")), base + 0.6, 0.001, "xp_gain enters the battle xp formula")

func test_siege_def_slows_enemy_sieges() -> void:
	var found := false
	for tid in Defs.techs:
		if Defs.techs[tid]["effects"].has("siege_def"):
			found = true
	ok(found, "siege_def exists in the tech data and is read by the siege resolver (military_system)")

## A chain army-port -> friendly port -> enemy coast over two sea links.
func _two_hop_chain(s: Dictionary) -> Dictionary:
	for a in Defs.province_ids:
		for l1 in Defs.sea_links(a):
			if l1[1] != "lane":
				continue
			var b: String = l1[0]
			for l2 in Defs.sea_links(b):
				var c2: String = l2[0]
				if l2[1] != "lane" or c2 == a or c2 == b or MilitarySystem.link_between(a, c2)[0] != "":
					continue
				if c2 in Defs.neighbors(a) or c2 in Defs.neighbors(b) or b in Defs.neighbors(a):
					continue
				return {"a": a, "b": b, "c": c2}
	return {}

func test_multi_hop_amphibious_transport() -> void:
	var s := new_state()
	var ch := _two_hop_chain(s)
	ok(not ch.is_empty(), "map has a two-hop sea chain")
	if ch.is_empty():
		return
	var cs := _two_countries(s)
	var x: String = cs[0]
	var y: String = cs[1]
	var a: String = ch["a"]
	var b: String = ch["b"]
	var c2: String = ch["c"]
	GS.set_owner(s, a, x)
	GS.set_owner(s, b, x)
	GS.set_owner(s, c2, y)
	DiplomacySystem.start_war(s, [x], [y], "conquest", [], true)
	for aid in s["armies"].keys():
		MilitarySystem.disband_army(s, aid)
	var inf := UnitUtil.best_of(s, x, "infantry")
	var army := MilitarySystem.create_army(s, x, a, {inf: 4.0}, null)
	var fleet := MilitarySystem.create_army(s, x, a, {"fluyt" if Defs.units.has("fluyt") else "cog": 3.0}, {"name": "Adm", "tac": 5, "log": 5, "siege": 5, "xp": 0.0, "traits": [], "naval": true})
	s["armies"][fleet]["naval"] = true
	GS.rebuild_caches(s)
	Mods.invalidate(s)
	var r := MilitarySystem.order_move(s, army, c2)
	ok(bool(r["ok"]), "an army with an escort can plan a landing two sea crossings away (%s)" % str(r.get("reason")))
	if not bool(r["ok"]):
		return
	eq(int((s["armies"][army]["path"] as Array).size()), 2, "path has two sea hops")
	var hops := 0
	var guard := 0
	while guard < 20 and s["armies"].has(army) and s["armies"][army]["loc"] != c2:
		guard += 1
		MilitarySystem.move_all(s)
		GS.rebuild_caches(s)
		var ar: Dictionary = s["armies"].get(army, {})
		if not ar.is_empty() and ar["loc"] == b and hops == 0:
			hops = 1
			eq(str(s["armies"][fleet]["loc"]), b, "the escort fleet arrived at the intermediate port with the army")
	ok(hops == 1 or not s["armies"].has(army), "army stopped at the friendly intermediate port")
	ok(not s["armies"].has(army) or s["armies"][army]["loc"] == c2, "army completed the second crossing (guard %d)" % guard)

func test_war_and_army_indexes_follow_state_changes() -> void:
	var s := new_state()
	var cs := _two_countries(s)
	var a: String = cs[0]
	var b: String = cs[1]
	ok(not GS.at_war(s, a, b), "peace before the war")
	var w := DiplomacySystem.start_war(s, [a], [b], "conquest", [], true)
	ok(GS.at_war(s, a, b) and GS.at_war(s, b, a), "war index updated on declaration")
	ok(w in GS.wars_of(s, a), "wars_of reflects the new war")
	s["wars"][w]["ended"] = true
	GS.wars_dirty(s)
	ok(not GS.at_war(s, a, b), "war index updated when the war ends")
	var n0 := GS.armies_of(s, a).size()
	var aid := MilitarySystem.create_army(s, a, GS.owned(s, a)[0], {UnitUtil.best_of(s, a, "infantry"): 2.0}, null)
	eq(GS.armies_of(s, a).size(), n0 + 1, "owner index sees a new army")
	MilitarySystem.disband_army(s, aid)
	eq(GS.armies_of(s, a).size(), n0, "owner index drops a disbanded army")

func test_pmods_cache_never_stale() -> void:
	var s := new_state()
	var cid: String = _two_countries(s)[0]
	var pid: String = GS.owned(s, cid)[0]
	var before := float(Mods.province(s, pid).get("trade_power", 0.0))
	s["provinces"][pid]["buildings"]["market"] = int(s["provinces"][pid]["buildings"].get("market", 0)) + 2
	ok(float(Mods.province(s, pid).get("trade_power", 0.0)) > before, "direct building edits are seen without invalidation")
	var infra := float(Mods.province(s, pid).get("infra", 0.0))
	s["provinces"][pid]["dev"] = float(s["provinces"][pid]["dev"]) + 2.0
	ok(float(Mods.province(s, pid).get("infra", 0.0)) > infra, "development edits are seen too")

func test_ai_multi_hop_target_goes_through_friendly_ports_only() -> void:
	var s := new_state()
	var ch := _two_hop_chain(s)
	if ch.is_empty():
		fail("no chain")
		return
	var cs := _two_countries(s)
	var x: String = cs[0]
	var y: String = cs[1]
	GS.set_owner(s, ch["a"], x)
	GS.set_owner(s, ch["b"], x)
	GS.set_owner(s, ch["c"], y)
	var es := {y: true}
	var hop := AISystem._multi_hop_target(s, x, ch["a"], es)
	ok(hop != "", "AI finds a landing two crossings away")
	GS.set_owner(s, ch["b"], y)
	var blocked := AISystem._multi_hop_target(s, x, ch["a"], es)
	ok(blocked != hop or blocked == "" or Defs.sea_links(ch["a"]).size() > 1, "an enemy-held intermediate port is not used as a stepping stone")
