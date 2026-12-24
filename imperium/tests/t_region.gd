extends TestCase
## Regional map scope: theatre selection, frozen outer world, objectives filter, save / load equivalence, frontier rules.

func _regional(id: String, player: String = "", seed_value: int = 5) -> Dictionary:
	var s := new_state(id, player, "normal", seed_value)
	RegionScope.apply(s, RegionScope.MODE_REGIONAL)
	return s

func _outer_dump(s: Dictionary) -> Dictionary:
	var d := {}
	for pid in s["provinces"]:
		if bool(s["provinces"][pid].get("outer", false)):
			d[pid] = JSON.stringify(s["provinces"][pid], "", true)
	for cid in s["countries"]:
		if bool(s["countries"][cid].get("outer", false)):
			d[cid] = JSON.stringify(s["countries"][cid], "", true)
	return d

func _outer_snapshot(s: Dictionary) -> int:
	var d := {}
	for pid in s["provinces"]:
		if bool(s["provinces"][pid].get("outer", false)):
			d[pid] = s["provinces"][pid]
	for cid in s["countries"]:
		if bool(s["countries"][cid].get("outer", false)):
			d[cid] = s["countries"][cid]
	return JSON.stringify(d, "", true).hash()

func test_scope_selection_modern_world() -> void:
	for pl in ["USA", "FRA", "CHN"]:
		var s := _regional("modern_world", pl)
		var c := RegionScope.counts(s)
		print("scope modern_world/%s: polities in %d out %d, provinces %d/%d" % [pl, c[0], c[1], c[2], c[3]])
		ok(RegionScope.is_regional(s), "regional mode recorded")
		ok(not RegionScope.is_outer_country(s, pl), "the player is inside its theatre")
		ok(c[2] >= int(c[3] * float(RegionScope.SHARES[RegionScope.SIZE_MEDIUM][0])) - 5, "theatre not tiny")
		ok(c[2] <= int(c[3] * (float(RegionScope.SHARES[RegionScope.SIZE_MEDIUM][1]) + 0.15)), "theatre well under the whole map")
		ok(c[1] > 0, "an outer world exists")
		for cid in GS.alive_countries(s):
			ok(not RegionScope.is_outer_country(s, cid), "alive_countries lists theatre polities only")
		for pid in GS.owned(s, pl):
			ok(not RegionScope.is_outer_province(s, pid), "own provinces are in theatre")
		eq(RegionScope.validate(s).size(), 0, "scope record consistent")
		eq(Saves.validate_state(s).size(), 0, "validate_state passes on a regional state")

func test_whole_world_unchanged() -> void:
	var s := new_state("modern_world")
	RegionScope.apply(s, RegionScope.MODE_WORLD)
	eq(RegionScope.active_pids(s).size(), Defs.province_ids.size(), "all provinces active in Whole world")
	for cid in s["countries"]:
		ok(not s["countries"][cid].has("outer"), "no outer flags in Whole world")

func test_outer_world_frozen_over_30_turns() -> void:
	var s := _regional("modern_world", "FRA")
	var before := _outer_snapshot(s)
	var dump0 := _outer_dump(s)
	var errs := run_turns(s, 30)
	eq(errs.size(), 0, "30 regional turns run")
	if _outer_snapshot(s) != before:
		var dump1 := _outer_dump(s)
		var shown := 0
		for k in dump0:
			if dump0[k] != dump1[k] and shown < 3:
				shown += 1
				var a: Dictionary = JSON.parse_string(dump0[k])
				var b: Dictionary = JSON.parse_string(dump1[k])
				for f in a:
					if JSON.stringify(a[f], "", true) != JSON.stringify(b.get(f), "", true):
						print("DIFF ", k, ".", f, ": ", JSON.stringify(a[f]).left(120), " -> ", JSON.stringify(b.get(f)).left(120))
	eq(_outer_snapshot(s), before, "outer provinces and countries are identical after 30 turns")
	for aid in s["armies"]:
		var a: Dictionary = s["armies"][aid]
		ok(not RegionScope.is_outer_country(s, str(a["owner"])), "no outer armies appear")
		ok(str(a["loc"]) == "" or not RegionScope.is_outer_province(s, str(a["loc"])), "no army enters the outer world")
	for wid in s["wars"]:
		var w: Dictionary = s["wars"][wid]
		for cid in (w["attackers"] as Array) + (w["defenders"] as Array):
			ok(not RegionScope.is_outer_country(s, str(cid)), "no outer war participants")
	eq(Saves.validate_state(s).size(), 0, "state valid after 30 turns")

func test_frontier_blocks_movement_and_war() -> void:
	var s := _regional("modern_world", "FRA")
	var me := "FRA"
	var edge := ""
	var out_pid := ""
	for pid in GS.owned(s, me):
		for nb in Defs.neighbors(pid):
			if RegionScope.is_outer_province(s, nb):
				edge = pid
				out_pid = nb
				break
		if edge != "":
			break
	var outer_cid := ""
	for cid in s["countries"]:
		if RegionScope.is_outer_country(s, cid):
			outer_cid = cid
			break
	ok(outer_cid != "", "an outer polity exists")
	var chk := DiplomacySystem.can_declare(s, me, outer_cid, "conquest")
	ok(not chk["ok"] and chk["reason"] == "WAR_ERR_OUT_OF_THEATRE", "war on an outer polity is refused")
	var aid := MilitarySystem.create_army(s, me, GS.owned(s, me)[0], {"infantry": 2.0} if Defs.units.has("infantry") else {Defs.units.keys()[0]: 2.0})
	GS.rebuild_caches(s)
	var any_outer := ""
	for pid in Defs.province_ids:
		if RegionScope.is_outer_province(s, pid):
			any_outer = pid
			break
	var r := MilitarySystem.order_move(s, aid, any_outer)
	ok(not r.get("ok", false), "an army cannot be ordered into the outer world")
	if edge == "":
		print("note: FRA has no direct border with the outer world in this theatre")

func test_objectives_filtered() -> void:
	var s_all := new_state("modern_world", "FRA")
	ObjectivesSystem.adopt(s_all, MapUpgrade.prepare(scenario("modern_world")), "FRA")
	var s := _regional("modern_world", "FRA")
	ObjectivesSystem.adopt(s, MapUpgrade.prepare(scenario("modern_world")), "FRA")
	ok((s["objectives"] as Array).size() <= (s_all["objectives"] as Array).size(), "scope never adds objectives")
	for ob in s["objectives"]:
		ok(not ObjectivesSystem.out_of_scope(s, ob), "adopted objective %s reachable inside the theatre" % ob.get("id", "?"))
	# a synthetic objective on an outer province / country is filtered
	var outer_pid := ""
	for pid in Defs.province_ids:
		if RegionScope.is_outer_province(s, pid):
			outer_pid = pid
			break
	ok(ObjectivesSystem.out_of_scope(s, {"type": "capital_of", "province": outer_pid}), "capital_of an outer province is out of scope")
	ok(ObjectivesSystem.out_of_scope(s, {"type": "own_provinces", "provinces": [outer_pid], "count": 1}), "own_provinces needing outer land is out of scope")
	ok(not ObjectivesSystem.out_of_scope(new_state("early_modern"), {"type": "capital_of", "province": outer_pid}), "no filtering in Whole world")

func test_save_load_equivalence() -> void:
	var a := _regional("modern_world", "FRA", 321)
	run_turns(a, 8)
	var b := _regional("modern_world", "FRA", 321)
	run_turns(b, 4)
	Saves.save_slot("t_region_cont", b)
	var l: Dictionary = Saves.load_slot("t_region_cont")
	ok(l["ok"], "regional save loads: %s" % str(l.get("reason", "")))
	if l["ok"]:
		var b2: Dictionary = l["state"]
		ok(RegionScope.is_regional(b2), "scope persisted")
		eq(RegionScope.counts(b2), RegionScope.counts(b), "same theatre after load")
		run_turns(b2, 4)
		eq(JSON.stringify(JSON.parse_string(JSON.stringify(Saves.export_state(b2), "", false, true)), "", false, true).hash(),
			JSON.stringify(JSON.parse_string(JSON.stringify(Saves.export_state(a), "", false, true)), "", false, true).hash(), "save, load and continue equals an uninterrupted run")
	Saves.delete_slot("t_region_cont")

func test_old_save_without_scope_is_whole_world() -> void:
	var s := new_state("early_modern")
	s.erase("scope")
	RegionScope.migrate(s)
	eq(RegionScope.mode_of(s), RegionScope.MODE_WORLD, "missing record means Whole world")
	ok(not s.has("scope"), "migration adds nothing (loads stay identical)")
	s["countries"]["FRA"]["outer"] = true
	RegionScope.migrate(s)
	ok(not s["countries"]["FRA"].has("outer"), "stray outer flags are dropped")

func test_resolve_defaults() -> void:
	eq(RegionScope.resolve("auto", 177, PerfProfile.HIGH), RegionScope.MODE_REGIONAL, "modern_world regional on desktop")
	eq(RegionScope.resolve("auto", 53, PerfProfile.HIGH), RegionScope.MODE_WORLD, "world_conquest whole on desktop")
	eq(RegionScope.resolve("auto", 53, PerfProfile.LOW), RegionScope.MODE_REGIONAL, "world_conquest regional on a Low phone")
	eq(RegionScope.resolve("auto", 53, PerfProfile.BALANCED), RegionScope.MODE_REGIONAL, "regional on a Balanced phone")
	eq(RegionScope.resolve("auto", 30, PerfProfile.LOW), RegionScope.MODE_WORLD, "small scenarios stay whole")
	eq(RegionScope.resolve("world", 177, PerfProfile.LOW), RegionScope.MODE_WORLD, "explicit Whole world wins")

func test_other_heavy_scenarios_run_regional() -> void:
	for id in ["medieval_europe", "world_conquest", "third_crusade"]:
		var s := _regional(id)
		var c := RegionScope.counts(s)
		print("scope %s: polities in %d out %d, provinces %d/%d" % [id, c[0], c[1], c[2], c[3]])
		eq(run_turns(s, 5).size(), 0, "%s regional runs 5 turns" % id)
		eq(Saves.validate_state(s).size(), 0, "%s state valid" % id)

func test_outer_world_frozen_other_scenarios() -> void:
	for id in ["medieval_europe", "world_conquest", "third_crusade"]:
		var s := _regional(id, "", 11)
		var before := _outer_snapshot(s)
		var dump0 := _outer_dump(s)
		eq(run_turns(s, 25).size(), 0, "%s: 25 regional turns" % id)
		if _outer_snapshot(s) != before:
			var dump1 := _outer_dump(s)
			for k in dump0:
				if dump0[k] != dump1[k]:
					print("DIFF ", id, " ", k)
					break
		eq(_outer_snapshot(s), before, "%s: outer world identical after 25 turns" % id)
