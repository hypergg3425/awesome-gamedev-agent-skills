extends TestCase
## Army overview sheet (rows, filters, sort, tap-to-focus), merge / split validation and state round trips, the notification log
## filters, and the legends of all 15 map modes.

var land_uid := ""
var land_uid2 := ""
var ship_uid := ""

func _uids() -> void:
	for uid in Defs.units:
		var naval := bool(Defs.units[uid]["naval"])
		if naval and ship_uid == "":
			ship_uid = str(uid)
		elif not naval and land_uid == "":
			land_uid = str(uid)
		elif not naval and land_uid2 == "" and str(uid) != land_uid:
			land_uid2 = str(uid)

func _land_of(s: Dictionary, cid: String, skip: Array = []) -> String:
	for pid in GS.owned(s, cid):
		if pid not in skip and not RegionScope.is_outer_province(s, str(pid)):
			return str(pid)
	return ""

func _gen(s: Dictionary, cid: String, nm: String, tac: int) -> Dictionary:
	var g := Commanders.make(s, cid, 3, false)
	g["name"] = nm
	g["tac"] = tac
	return g

## --- overview rows -------------------------------------------------------------------------------------------------------
func test_rows_filters_and_sort() -> void:
	_uids()
	var s := new_state()
	var me: String = s["player"]
	var p1 := _land_of(s, me)
	var a1 := MilitarySystem.create_army(s, me, p1, {land_uid: 2.0}, null)
	var a2 := MilitarySystem.create_army(s, me, p1, {land_uid: 9.0}, _gen(s, me, "Test Marshal", 5))
	var a3 := MilitarySystem.create_army(s, me, p1, {ship_uid: 3.0}, null)
	s["armies"][a1]["path"] = [p1]
	var rows := ArmyOverview.all_rows(s, me)
	eq(rows.size(), GS.armies_of(s, me).size(), "one row per own force")
	var f := ArmyOverview.default_filter()
	var q := ArmyOverview.query(s, me, f)
	for i in range(1, q.size()):
		ok(float(q[i - 1]["strength"]) >= float(q[i]["strength"]), "sorted strongest first")
	f["desc"] = false
	q = ArmyOverview.query(s, me, f)
	for i in range(1, q.size()):
		ok(float(q[i - 1]["strength"]) <= float(q[i]["strength"]), "sorted weakest first")
	f = ArmyOverview.default_filter()
	f["kind"] = "naval"
	q = ArmyOverview.query(s, me, f)
	ok(q.size() >= 1 and q.all(func(r: Dictionary) -> bool: return bool(r["naval"])), "naval filter lists only fleets")
	ok(q.any(func(r: Dictionary) -> bool: return r["id"] == a3), "own fleet listed")
	f["kind"] = "land"
	q = ArmyOverview.query(s, me, f)
	ok(q.all(func(r: Dictionary) -> bool: return not bool(r["naval"])), "land filter lists only armies")
	f = ArmyOverview.default_filter()
	f["status"] = "moving"
	q = ArmyOverview.query(s, me, f)
	eq(q.size(), 1, "exactly one marching force")
	eq(str(q[0]["id"]), a1, "the marching force")
	f = ArmyOverview.default_filter()
	f["cmd"] = "with"
	q = ArmyOverview.query(s, me, f)
	ok(q.any(func(r: Dictionary) -> bool: return r["id"] == a2) and q.all(func(r: Dictionary) -> bool: return bool(r["has_cmd"])), "commander filter (with)")
	f["cmd"] = "none"
	q = ArmyOverview.query(s, me, f)
	ok(q.any(func(r: Dictionary) -> bool: return r["id"] == a1) and not q.any(func(r: Dictionary) -> bool: return r["id"] == a2), "commander filter (none)")
	f = ArmyOverview.default_filter()
	f["q"] = "marshal"
	q = ArmyOverview.query(s, me, f)
	ok(q.any(func(r: Dictionary) -> bool: return r["id"] == a2), "text filter finds the commander")
	f["q"] = Defs.province_name(p1).to_upper()
	q = ArmyOverview.query(s, me, f)
	ok(q.size() >= 3, "text filter finds by province name (case-insensitive)")
	f["q"] = "zzzz-nothing"
	eq(ArmyOverview.query(s, me, f).size(), 0, "no match yields an empty list")
	eq(ArmyOverview.status_of(s, s["armies"][a2]), "idle", "idle land force")
	eq(ArmyOverview.status_of(s, s["armies"][a3]), "at_sea", "idle fleet reads as at sea")
	s["armies"][a2]["transit"] = {"to": p1, "left": 2}
	eq(ArmyOverview.status_of(s, s["armies"][a2]), "transit", "transit status")

func test_rows_only_own_forces() -> void:
	_uids()
	var s := new_state()
	var me: String = s["player"]
	var other := ""
	for cid in s["countries"]:
		if cid != me and cid != "REB" and not GS.owned(s, cid).is_empty():
			other = str(cid)
			break
	var p := _land_of(s, other)
	var foe := MilitarySystem.create_army(s, other, p, {land_uid: 5.0}, null)
	ok(not ArmyOverview.all_rows(s, me).any(func(r: Dictionary) -> bool: return r["id"] == foe), "foreign forces are never listed")

## --- merge ---------------------------------------------------------------------------------------------------------------
func test_merge_validation_and_result() -> void:
	_uids()
	var s := new_state()
	var me: String = s["player"]
	var p1 := _land_of(s, me)
	var p2 := _land_of(s, me, [p1])
	var a := MilitarySystem.create_army(s, me, p1, {land_uid: 4.0}, _gen(s, me, "Weak", 3))
	var b := MilitarySystem.create_army(s, me, p1, {land_uid: 2.0, land_uid2: 6.0}, _gen(s, me, "Strong", 8))
	var c := MilitarySystem.create_army(s, me, p2, {land_uid: 1.0}, null)
	var n := MilitarySystem.create_army(s, me, p1, {ship_uid: 2.0}, null)
	var other := ""
	for cid in s["countries"]:
		if cid != me and cid != "REB" and not GS.owned(s, cid).is_empty():
			other = str(cid)
	var f := MilitarySystem.create_army(s, other, p1, {land_uid: 1.0}, null)
	eq(MilitarySystem.can_merge(s, me, a, a)["reason"], "ERR_INVALID", "cannot merge with itself")
	eq(MilitarySystem.can_merge(s, me, a, "A99999")["reason"], "ERR_INVALID", "unknown force")
	eq(MilitarySystem.can_merge(s, me, a, f)["reason"], "ERR_NOT_YOURS", "foreign force")
	eq(MilitarySystem.can_merge(s, other, a, b)["reason"], "ERR_NOT_YOURS", "actor does not own the forces")
	eq(MilitarySystem.can_merge(s, me, a, c)["reason"], "ERR_MERGE_PLACE", "different provinces")
	eq(MilitarySystem.can_merge(s, me, a, n)["reason"], "ERR_MERGE_KIND", "army with fleet")
	ok(not MilitarySystem.merge_armies(s, a, c, me), "merge refuses different provinces")
	eq(float(s["armies"][a]["units"][land_uid]), 4.0, "refused merge leaves both forces untouched")
	ok(s["armies"].has(c), "refused merge keeps the other force")
	s["armies"][a]["supply"] = 1.0
	s["armies"][b]["supply"] = 0.4
	s["armies"][a]["morale"] = 90.0
	s["armies"][b]["morale"] = 50.0
	var total_before := UnitUtil.army_size(s["armies"][a]) + UnitUtil.army_size(s["armies"][b])
	ok(MilitarySystem.merge_armies(s, a, b, me), "valid merge")
	var m: Dictionary = s["armies"][a]
	ok(not s["armies"].has(b), "merged-away force is gone")
	near(UnitUtil.army_size(m), total_before, 0.001, "no regiment is lost or created")
	eq(float(m["units"][land_uid]), 6.0, "unit counts add up")
	eq(float(m["units"][land_uid2]), 6.0, "unit types are kept")
	eq(float(m["target"][land_uid]), 6.0, "target strength adds up")
	eq(str(m["general"]["name"]), "Strong", "the better commander stays")
	near(float(m["supply"]), (1.0 * 4.0 + 0.4 * 8.0) / 12.0, 0.001, "supply is strength-weighted")
	near(float(m["morale"]), (90.0 * 4.0 + 50.0 * 8.0) / 12.0, 0.001, "morale is strength-weighted")
	ok(not GS.armies_at(s, p1).has(b), "location index no longer lists the merged-away force")

func test_merge_fleets() -> void:
	_uids()
	var s := new_state()
	var me: String = s["player"]
	var p := _land_of(s, me)
	var x := MilitarySystem.create_army(s, me, p, {ship_uid: 2.0}, null)
	var y := MilitarySystem.create_army(s, me, p, {ship_uid: 3.0}, null)
	ok(MilitarySystem.merge_armies(s, x, y, me), "fleets in the same place merge")
	eq(float(s["armies"][x]["units"][ship_uid]), 5.0, "ships add up")
	ok(bool(s["armies"][x]["naval"]), "still a fleet")

## --- split ---------------------------------------------------------------------------------------------------------------
func test_split_validation_and_result() -> void:
	_uids()
	var s := new_state()
	var me: String = s["player"]
	var p := _land_of(s, me)
	var a := MilitarySystem.create_army(s, me, p, {land_uid: 6.0, land_uid2: 3.0}, _gen(s, me, "Chief", 6))
	var st: Dictionary = s["armies"][a]
	st["morale"] = 61.0
	st["xp"] = 12.0
	st["supply"] = 0.7
	st["discipline"] = 44.0
	eq(MilitarySystem.can_split(s, me, a, {})["reason"], "ERR_SPLIT_NONE", "empty allocation")
	eq(MilitarySystem.can_split(s, me, a, {land_uid: 0.4})["reason"], "ERR_SPLIT_NONE", "less than one regiment")
	eq(MilitarySystem.can_split(s, me, a, {land_uid: 6.0, land_uid2: 3.0})["reason"], "ERR_SPLIT_ALL", "cannot take everything")
	eq(MilitarySystem.can_split(s, "XXX", a, {land_uid: 1.0})["reason"], "ERR_NOT_YOURS", "not the owner")
	eq(MilitarySystem.can_split(s, me, "A99999", {land_uid: 1.0})["reason"], "ERR_INVALID", "unknown force")
	eq(MilitarySystem.split_army(s, a, {land_uid: 6.0, land_uid2: 3.0}, me), "", "refused split creates nothing")
	eq(float(st["units"][land_uid]), 6.0, "refused split changes nothing")
	var total_before := UnitUtil.army_size(st)
	var nid := MilitarySystem.split_army(s, a, {land_uid: 2.0, land_uid2: 1.5, "no_such_unit": 4.0}, me)
	ok(nid != "", "valid split")
	var n: Dictionary = s["armies"][nid]
	eq(float(n["units"][land_uid]), 2.0, "chosen count moved")
	eq(float(n["units"][land_uid2]), 1.0, "partial regiments round down")
	ok(not n["units"].has("no_such_unit"), "unknown unit ids are ignored")
	near(UnitUtil.army_size(st) + UnitUtil.army_size(n), total_before, 0.001, "no regiment is lost or created")
	eq(float(st["units"][land_uid]), 4.0, "original keeps the rest")
	eq(float(st["target"][land_uid]), 4.0, "original target reduced")
	eq(float(n["target"][land_uid]), 2.0, "new force target = its units")
	eq(str(st["general"]["name"]), "Chief", "commander stays with the original")
	eq(float(n["morale"]), 61.0, "morale inherited")
	eq(float(n["xp"]), 12.0, "xp inherited")
	eq(float(n["supply"]), 0.7, "supply inherited")
	eq(float(n["discipline"]), 44.0, "discipline inherited")
	eq(str(n["loc"]), p, "same province")
	eq(str(n["owner"]), me, "same owner")
	ok(GS.armies_at(s, p).has(nid), "location index lists the new force")
	ok(bool(MilitarySystem.can_merge(s, me, a, nid)["ok"]), "split-off force can merge back")
	MilitarySystem.merge_armies(s, a, nid, me)
	eq(float(s["armies"][a]["units"][land_uid]), 6.0, "split then merge restores the composition")

func test_split_fleet_keeps_kind() -> void:
	_uids()
	var s := new_state()
	var me: String = s["player"]
	var p := _land_of(s, me)
	var a := MilitarySystem.create_army(s, me, p, {ship_uid: 5.0}, null)
	var nid := MilitarySystem.split_army(s, a, {ship_uid: 2.0}, me)
	ok(nid != "" and bool(s["armies"][nid]["naval"]), "split-off ships form a fleet")

func test_half_of_default() -> void:
	var a := {"units": {"x": 5.0, "y": 1.0}}
	var h := SplitDialog.half_of(a)
	eq(h, {"x": 2.0}, "half rounds down and a single regiment stays")
	eq(SplitDialog.half_of({"units": {"x": 1.0}}), {}, "a one-regiment force offers nothing")

func test_save_roundtrip_after_merge_split() -> void:
	_uids()
	var s := new_state()
	var me: String = s["player"]
	var p := _land_of(s, me)
	var a := MilitarySystem.create_army(s, me, p, {land_uid: 6.0, land_uid2: 3.0}, _gen(s, me, "Chief", 6))
	var b := MilitarySystem.create_army(s, me, p, {land_uid: 2.0}, null)
	var nid := MilitarySystem.split_army(s, a, {land_uid: 3.0}, me)
	MilitarySystem.merge_armies(s, nid, b, me)
	ok(Saves.save_slot("t_ovw_rt", s)["ok"], "saved")
	var h0 := JSON.stringify(JSON.parse_string(JSON.stringify(Saves.export_state(s), "", false, true)), "", false, true).hash()
	var l: Dictionary = Saves.load_slot("t_ovw_rt")
	ok(l["ok"], "loaded")
	if l["ok"]:
		var s2: Dictionary = l["state"]
		var h1 := JSON.stringify(JSON.parse_string(JSON.stringify(Saves.export_state(s2), "", false, true)), "", false, true).hash()
		eq(h1, h0, "state identical after save/load")
		ok(s2["armies"].has(nid) and not s2["armies"].has(b), "merged / split forces survive")
		eq(float(s2["armies"][nid]["units"][land_uid]), 5.0, "composition survives")
		eq(str(s2["armies"][a]["general"]["name"]), "Chief", "commander survives")
		ok(ArmyOverview.all_rows(s2, me).any(func(r: Dictionary) -> bool: return r["id"] == nid), "loaded forces appear in the overview")
		ok(bool(MilitarySystem.can_merge(s2, me, a, nid)["ok"]), "loaded forces can be merged")
	Saves.delete_slot("t_ovw_rt")

## --- notification log ----------------------------------------------------------------------------------------------------
func test_log_groups_and_search() -> void:
	var s := new_state()
	var me: String = s["player"]
	s["notes"].clear()
	GS.note(s, me, "battle", "NOTE_TEST_BATTLE")
	GS.note(s, me, "diplomacy", "NOTE_TEST_DIP")
	GS.note(s, me, "uprising", "NOTE_TEST_REVOLT")
	GS.note(s, "ZZZ", "battle", "NOTE_TEST_OTHER")
	eq(LogFilter.query(s, me, "all", "").size(), 3, "only the player's notes")
	eq(LogFilter.query(s, me, "war", "").size(), 1, "war group holds battles")
	eq(LogFilter.query(s, me, "diplomacy", "").size(), 1, "diplomacy group")
	eq(LogFilter.query(s, me, "crisis", "").size(), 1, "crisis group holds uprisings")
	eq(LogFilter.query(s, me, "economy", "").size(), 0, "economy group empty")
	eq(str(LogFilter.query(s, me, "all", "")[0]["key"]), "NOTE_TEST_REVOLT", "newest first")
	for cat in ["economy", "construction", "tech", "battle", "military", "diplomacy", "war", "politics", "uprising", "disaster", "event", "objective", "world", "game"]:
		ok(LogFilter.GROUPS.has(LogFilter.group_of(cat)) and LogFilter.group_of(cat) != "all", "category %s belongs to a filter group" % cat)
	s["notes"].clear()
	var d := ""
	for pid in GS.owned(s, me):
		d = str(pid)
		break
	GS.note(s, me, "war", "N_SIEGE_TEST", {"province": d}, d)
	GS.note(s, me, "war", "N_OTHER_TEST")
	Loc.set_language("en")
	var pn := Defs.province_name_in(s, d)
	# raw key text is shown for unknown keys, so search by the key itself and by the (unresolved) text
	eq(LogFilter.query(s, me, "all", "other_test").size(), 1, "text search narrows the list")
	ok(pn != "", "province has a name")

func test_notes_stay_capped() -> void:
	var s := new_state()
	for i in 520:
		GS.note(s, s["player"], "war", "K_%d" % i)
	ok(s["notes"].size() <= 400, "notes are capped (%d)" % s["notes"].size())
	ok(LogFilter.query(s, s["player"], "all", "").size() <= LogFilter.SHOW_MAX, "log view is capped")

## --- map legends ---------------------------------------------------------------------------------------------------------
func test_all_15_map_modes_have_a_legend() -> void:
	var s := new_state()
	var me: String = s["player"]
	eq(MapModes.MODES.size(), 15, "15 map modes")
	for lang in ["en", "tr"]:
		Loc.set_language(lang)
		for mode in MapModes.MODES:
			var leg := MapModes.legend(mode, s, me)
			ok(str(leg["title"]) != "" and not str(leg["title"]).begins_with("MODE_"), "%s/%s legend title" % [lang, mode])
			if leg["kind"] == "ramp":
				ok((leg["stops"] as Array).size() >= 3 and str(leg["lo"]) != "" and str(leg["hi"]) != "", "%s/%s ramp has stops and end labels" % [lang, mode])
			else:
				ok((leg["items"] as Array).size() >= 2, "%s/%s list has swatches" % [lang, mode])
			ok(str(leg["note"]) != "" or mode in ["terrain", "diplomatic", "religion", "culture"], "%s/%s has an explanatory note" % [lang, mode])
	Loc.set_language("en")

## --- sheet in the real campaign screen -----------------------------------------------------------------------------------
func test_sheet_row_tap_selects_and_focuses() -> void:
	_uids()
	var tree := Engine.get_main_loop() as SceneTree
	await tree.process_frame
	tree.root.size = Vector2i(854, 393)
	Defs.load_geometry()
	Game.new_game("early_modern", "FRA", "normal", 5)
	var me: String = Game.active_player
	var cs: CampaignScreen = load("res://scenes/campaign/campaign.tscn").instantiate()
	tree.root.add_child(cs)
	for i in 6:
		await tree.process_frame
	var s: Dictionary = Game.state
	var p1 := _land_of(s, me)
	for aid in GS.armies_of(s, me):
		MilitarySystem.disband_army(s, aid)
	var a1 := MilitarySystem.create_army(s, me, p1, {land_uid: 3.0}, null)
	var a2 := MilitarySystem.create_army(s, me, p1, {land_uid: 8.0}, null)
	var a3 := MilitarySystem.create_army(s, me, p1, {ship_uid: 2.0}, null)
	GS.armies_dirty(s)
	cs._refresh_all()
	PanelsArmyOverview.filt = ArmyOverview.default_filter()
	cs.open_sheet("military")
	var sh: Sheet = cs.sheets["military"]
	sh.select_tab("overview")
	await tree.process_frame
	var rows: Array = sh.body.find_children("Row_*", "Button", true, false)
	eq(rows.size(), 3, "three rows listed")
	eq(str(rows[0].name), "Row_" + a2, "strongest row first")
	var fl := sh.body.find_child("Filter_kind", true, false) as Button
	ok(fl != null and fl.size.y >= 36.0, "kind filter button present and finger sized")
	fl.pressed.emit()
	await tree.process_frame
	eq(PanelsArmyOverview.filt["kind"], "land", "filter cycles to land")
	rows = cs.sheets["military"].body.find_children("Row_*", "Button", true, false)
	eq(rows.size(), 2, "land filter hides the fleet")
	(rows[0] as Button).pressed.emit()
	await tree.process_frame
	eq(Game.selected_army, a2, "tapping a row selects that army")
	ok(not cs.sheets["military"].visible, "sheet closes so the map is visible")
	eq(Game.selected_province, p1, "province selected")
	var sc := cs.mapview.world_to_screen(cs.mapview.prov_center[Defs.province_index[p1]])
	ok(Rect2(Vector2.ZERO, cs.mapview.size).has_point(sc), "map is focused on the force")
	PanelsArmyOverview.filt = ArmyOverview.default_filter()
	var foe_cid := ""
	for cid in s["countries"]:
		if cid != me and cid != "REB" and not GS.owned(s, cid).is_empty():
			foe_cid = str(cid)
			break
	var foe := MilitarySystem.create_army(s, foe_cid, p1, {land_uid: 2.0}, null)
	var r1: Dictionary = Game.cmd_merge(a1, foe)
	ok(not bool(r1["ok"]) and s["armies"].has(foe), "cmd_merge refuses a foreign force")
	var r2: Dictionary = Game.cmd_split(foe, {land_uid: 1.0})
	ok(not bool(r2["ok"]) and float(s["armies"][foe]["units"][land_uid]) == 2.0, "cmd_split refuses a foreign force")
	var r3: Dictionary = Game.cmd_merge(a1, a3)
	eq(str(r3["reason"]), "ERR_MERGE_KIND", "cmd_merge reports army + fleet")
	var r4: Dictionary = Game.cmd_split(a2, {land_uid: 3.0})
	ok(bool(r4["ok"]) and s["armies"].has(str(r4["army"])), "cmd_split creates the new force")
	var r5: Dictionary = Game.cmd_merge(a2, str(r4["army"]))
	ok(bool(r5["ok"]) and float(s["armies"][a2]["units"][land_uid]) == 8.0, "cmd_merge restores it")
	cs.queue_free()
	await tree.process_frame
	ok(a1 != "" and a3 != "", "fixture forces created")
