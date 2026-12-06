extends TestCase
## Workstream M: upgrade chains from the base units into the modern units (data/units_modern.json), gating and the upgrade command.

const CHAINS := {"riflemen": "mechanized_infantry", "cuirassiers": "main_battle_tank", "mounted_rifles": "attack_helicopter", "rifled_artillery": "missile_battery",
	"horse_artillery": "fighter_squadron", "rocket_corps": "fighter_squadron", "ironclad": "destroyer", "steam_cruiser": "aircraft_carrier"}
const MODERN := ["mechanized_infantry", "main_battle_tank", "fighter_squadron", "destroyer", "attack_helicopter", "missile_battery", "submarine", "aircraft_carrier"]

func _country(s: Dictionary) -> String:
	for cid in GS.alive_countries(s):
		if not str(cid).begins_with("NAT_") and GS.owned(s, cid).size() >= 3:
			return cid
	return ""

func test_data() -> void:
	ok(Defs.units.size() >= 69, "61 base + 8 modern units (%d)" % Defs.units.size())
	for src in CHAINS:
		eq(str(Defs.units[src].get("upgrades_to", "")), CHAINS[src], "%s upgrades to %s" % [src, CHAINS[src]])
		ok(Defs.units.has(CHAINS[src]), "%s exists" % CHAINS[src])
	for uid in Defs.units:
		var nx := str(Defs.units[uid].get("upgrades_to", ""))
		ok(nx == "" or Defs.units.has(nx), "%s upgrade target exists" % uid)
		if nx != "":
			eq(bool(Defs.units[nx]["naval"]), bool(Defs.units[uid]["naval"]), "%s -> %s keeps land/sea" % [uid, nx])
	for uid in MODERN:
		var u: Dictionary = Defs.units[uid]
		ok(bool(u.get("approximate", false)) and int(u.get("year_min", 0)) >= 1905, "%s approximate and era gated" % uid)
		ok(str(u["name"]["en"]) != "" and str(u["name"]["tr"]) != "", "%s names" % uid)
		ok(UnitArt.texture(uid) != null, "%s roundel" % uid)
	eq(str(Defs.units["submarine"]["role"]), "raider", "submarines are raiders")
	ok(float(Defs.units["aircraft_carrier"]["transport"]) > 0.0, "carriers carry troops (air wing abstraction)")
	eq(Defs.units.size() - 8 >= 61, true, "base 61 kept")

func test_era_gating() -> void:
	var med := new_state("medieval_europe")
	var cm := _country(med)
	for k in med["countries"][cm]["tech_level"].keys():
		med["countries"][cm]["tech_level"][k] = 5
	for uid in MODERN:
		ok(not UnitUtil.is_available(med, cm, uid), "%s unavailable in the medieval scenario" % uid)
	var s := new_state("modern_world")
	var cid := _country(s)
	for uid in MODERN:
		for k in s["countries"][cid]["tech_level"].keys():
			s["countries"][cid]["tech_level"][k] = 4
		ok(UnitUtil.is_available(s, cid, uid), "%s available in 2026 with level-4 technology" % uid)
	for k in s["countries"][cid]["tech_level"].keys():
		s["countries"][cid]["tech_level"][k] = 2
	ok(not UnitUtil.is_available(s, cid, "main_battle_tank"), "tanks need technology")
	var ind := new_state("industrial_era")
	var ci := _country(ind)
	for k in ind["countries"][ci]["tech_level"].keys():
		ind["countries"][ci]["tech_level"][k] = 4
	ok(not UnitUtil.is_available(ind, ci, "mechanized_infantry"), "no mechanised infantry in 1871")
	ok(not UnitUtil.is_available(ind, ci, "destroyer"), "no destroyers in 1871")

func _army_with(s: Dictionary, cid: String, uid: String, naval: bool) -> String:
	var prov: String = GS.owned(s, cid)[0]
	s["provinces"][prov]["buildings"]["port"] = 1
	var a := MilitarySystem.create_army(s, cid, prov, {uid: 4.0})
	s["armies"][a]["naval"] = naval
	return a

func test_upgrade_command_for_every_chain() -> void:
	var s := new_state("modern_world")
	var cid := _country(s)
	var c: Dictionary = s["countries"][cid]
	for k in c["tech_level"].keys():
		c["tech_level"][k] = 4
	c["gold"] = 99999.0
	for k in ["iron", "wood", "stone", "coal", "lux"]:
		c["stock"][k] = 500.0
	for src in CHAINS:
		var naval: bool = bool(Defs.units[src]["naval"])
		var aid := _army_with(s, cid, src, naval)
		var cost := MilitarySystem.upgrade_cost(s, cid, src)
		ok(cost > 0.0, "%s upgrade has a price (%.1f)" % [src, cost])
		var r := MilitarySystem.upgrade_units(s, aid, src)
		ok(bool(r.get("ok", false)), "%s -> %s upgrades (%s)" % [src, CHAINS[src], str(r.get("reason", ""))])
		ok(s["armies"][aid]["units"].has(CHAINS[src]) and not s["armies"][aid]["units"].has(src), "%s regiments converted" % src)
	# not offered before the year / tech gate
	var s2 := new_state("industrial_era")
	var c2 := _country(s2)
	for k in s2["countries"][c2]["tech_level"].keys():
		s2["countries"][c2]["tech_level"][k] = 4
	eq(UnitUtil.upgrade_of(s2, c2, "riflemen"), "", "no upgrade to mechanised infantry in 1871")
	eq(UnitUtil.upgrade_of(s2, c2, "ironclad"), "", "no upgrade to destroyer in 1871")

func test_modern_units_fight_better() -> void:
	ok(UnitUtil.power("main_battle_tank") > UnitUtil.power("cuirassiers") * 1.5, "tanks outclass cuirassiers")
	ok(UnitUtil.power("mechanized_infantry") > UnitUtil.power("riflemen"), "mechanised infantry outclass riflemen")
	ok(UnitUtil.power("destroyer") > UnitUtil.power("ironclad") * 0.9, "destroyers at least match ironclads")
	ok(float(Defs.units["submarine"]["raid"]) > float(Defs.units["destroyer"]["raid"]), "submarines raid best")
	ok(float(Defs.units["missile_battery"]["fire"]) > float(Defs.units["rifled_artillery"]["fire"]), "missiles out-fire rifled guns")

func test_ai_modern_fleet_runs() -> void:
	var s := new_state("modern_world")
	s["players"] = []
	eq(run_turns(s, 15), [], "15 modern turns run with the new units")
	var n := 0
	for aid in s["armies"]:
		for uid in s["armies"][aid]["units"]:
			if uid in MODERN:
				n += 1
	ok(n > 0, "modern units are fielded (%d stacks)" % n)
