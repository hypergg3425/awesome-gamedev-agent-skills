extends TestCase
## Army selection / touch interaction through the real CampaignScreen + MapView + GestureLayer (events are fed to the
## GestureLayer's touch handlers, so tap recognition, token hit areas, the tap resolver, the selection model, the stack
## selector, the selection panel and the move preview all run for real). Plus the pure rules (SelectionState, TapResolver).

const SLOT := "v3sel_test"
var tree: SceneTree
var cs: CampaignScreen
var me := ""
var land := ""
var ship := ""
var made: Array = []

## --- fixture ------------------------------------------------------------------------------------------------------------
func _boot() -> void:
	if cs != null:
		_reset()
		return
	tree = Engine.get_main_loop() as SceneTree
	await tree.process_frame
	tree.root.size = Vector2i(1280, 720)
	Defs.load_geometry()
	Game.new_game("early_modern", "FRA", "normal", 5)
	me = Game.active_player
	cs = load("res://scenes/campaign/campaign.tscn").instantiate()
	tree.root.add_child(cs)
	for i in 6:
		await tree.process_frame
	for uid in Defs.units:
		if land == "" and not bool(Defs.units[uid]["naval"]):
			land = str(uid)
		if ship == "" and bool(Defs.units[uid]["naval"]):
			ship = str(uid)
	_reset()

func _reset() -> void:
	for aid in made:
		MilitarySystem.disband_army(Game.state, aid)
	made = []
	GS.armies_dirty(Game.state)
	cs.reset_tap_state()
	Game.active_player = me
	cs.gestures.tapped_token = {}
	cs.gestures.tapped_hits = []
	cs.gestures.touches.clear()
	cs.gestures._foreign.clear()
	ContextPopup.close_all(cs)
	_refresh()

func _refresh() -> void:
	GS.armies_dirty(Game.state)
	cs._refresh_all()

func _army(pid: String, units: Dictionary, owner: String = "") -> String:
	var aid := MilitarySystem.create_army(Game.state, owner if owner != "" else me, pid, units)
	made.append(aid)
	_refresh()
	return aid

## Two own provinces without armies that touch each other, plus a third own-or-neutral neighbour of the first.
func _lands() -> Array:
	var s: Dictionary = Game.state
	var out: Array = []
	for pid in s["provinces"]:
		if s["provinces"][pid]["owner"] != me or not GS.armies_at(s, pid).is_empty() or RegionScope.is_outer_province(s, str(pid)):
			continue
		for nb in Defs.neighbors(str(pid)):
			if s["provinces"][nb]["owner"] == me and GS.armies_at(s, str(nb)).is_empty() and not RegionScope.is_outer_province(s, str(nb)):
				for nb2 in Defs.neighbors(str(nb)):
					if nb2 != pid and s["provinces"][nb2]["owner"] == me and GS.armies_at(s, str(nb2)).is_empty() and not RegionScope.is_outer_province(s, str(nb2)):
						return [str(pid), str(nb), str(nb2)]
	return out

func _center_on(pids: Array, zoom: float = 2.2) -> void:
	var sum := Vector2.ZERO
	for p in pids:
		sum += cs.mapview.prov_center[Defs.province_index[p]]
	cs.mapview.focus_on(sum / float(pids.size()), zoom, false)
	cs.cmap.refresh()

func _lpos(p: Vector2) -> Vector2:
	return p + cs.mapview.global_position - cs.gestures.global_position

func _prov_pos(pid: String) -> Vector2:
	return _lpos(cs.mapview.world_to_screen(cs.mapview.prov_center[Defs.province_index[pid]]))

func _tok_pos(pid: String, naval: bool, own: bool = true) -> Vector2:
	for t: Dictionary in cs.mapview.overlay.data.get("markers", []):
		if t["pid"] == pid and bool(t["naval"]) == naval and bool(t["own"]) == own:
			return _lpos(ArmyTokenPainter._screen_pos(cs.mapview, t, MapZoom.marker_scale(cs.mapview.zoom), cs.mapview.zoom))
	return Vector2(-1, -1)

func _touch(idx: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = pos
	e.pressed = pressed
	cs.gestures._touch(e)

func _tap(pos: Vector2) -> void:
	_touch(0, pos, true)
	_touch(0, pos, false)
	_refresh()

func _selector_open() -> bool:
	for c in cs.ui_root.get_children():
		if c is StackSelector:
			return true
	return false

func _plain_province_tap(pid: String) -> void:
	cs.gestures.tapped_token = {}
	cs.gestures.tapped_hits = []
	cs._on_province_tapped(pid)
	_refresh()

## --- the root bug and the priority order --------------------------------------------------------------------------------------
func test_01_no_selection_tap_friendly_selects_it() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	eq(Game.selected_army, a, "token tap selects the army")
	eq(cs.sel.kind, SelectionState.Kind.FRIENDLY_ARMY_SELECTED, "selection kind is friendly army")
	ok(cs.army_panel.visible and cs.army_panel.shown_army == a, "selection panel shows the army")

func test_02_selected_a_tap_friendly_b_elsewhere_selects_b() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	var b := _army(l[1], {land: 2})
	_tap(_tok_pos(l[0], false))
	eq(Game.selected_army, a, "A selected")
	_tap(_tok_pos(l[1], false))
	eq(Game.selected_army, b, "tapping friendly B's token selects B (the reported bug)")
	ok(not cs.move_bar.visible and (Game.state["armies"][a]["path"] as Array).is_empty(), "no move preview or order was created for A")

func test_03_selected_a_tap_empty_province_previews_move() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	_tap(_prov_pos(l[2]) if _tok_pos(l[2], false).x < 0.0 else _prov_pos(l[1]))
	ok(cs.move_bar.visible, "move bar visible")
	eq(str(cs._pending_move.get("aid", "")), a, "preview is for A")
	eq(cs.sel.kind, SelectionState.Kind.MOVEMENT_PREVIEW, "kind is movement preview")
	ok((Game.state["armies"][a]["path"] as Array).is_empty(), "movement not consumed before confirm")
	cs._cancel_move_preview()
	eq(Game.selected_army, a, "cancel keeps the army selected")
	eq(cs.sel.kind, SelectionState.Kind.FRIENDLY_ARMY_SELECTED, "kind back to friendly army")
	ok(cs._pending_move.is_empty(), "no stale pending move")

func test_04_tapping_own_current_province_moves_nothing() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	_plain_province_tap(l[0])
	ok(not cs.move_bar.visible, "no preview")
	ok((Game.state["armies"][a]["path"] as Array).is_empty() and Game.state["armies"][a]["loc"] == l[0], "army did not move")

func test_05_stack_cycles_deterministically() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	Game.state["next_army_id"] = 998   # A998, A999, A1000: plain string order would put A1000 first
	var a1 := _army(l[0], {land: 3})
	var a2 := _army(l[0], {land: 2})
	var order: Array = []
	for round in 2:
		for i in 3:
			_tap(_tok_pos(l[0], false))
			order.append(Game.selected_army)
	eq(order, [a1, a2, "", a1, a2, ""], "stack order is natural id order and repeats exactly")

func test_06_close_tokens_open_stack_selector_and_pick_second() -> void:
	await _boot()
	var l := _lands()
	_center_on([l[0]], 3.0)
	var a := _army(l[0], {land: 3})
	var f := _army(l[0], {ship: 2})
	var lt := _tok_pos(l[0], false)
	var st := _tok_pos(l[0], true)
	var mid := (lt + st) * 0.5
	var seen: Array = []
	for i in 3:
		_tap(mid)
		ok(_selector_open(), "selector opens on an ambiguous tap")
		eq(Game.selected_army, "", "nothing is selected until a row is picked")
		eq(cs.sel.kind, SelectionState.Kind.ARMY_STACK_SELECTION, "stack selection state")
		seen.append(str(cs.sel.candidates))
		StackSelector.close_all(cs)
	eq(seen[0], seen[1], "same candidates every time")
	eq(seen[1], seen[2], "same candidates every time (3)")
	_tap(mid)
	var row := cs.ui_root.find_child("Row_" + f, true, false) as Button
	ok(row != null, "fleet has a row (icon, name, strength, commander, morale, supply in its text)")
	if row != null:
		ok(row.text.contains("%") and row.text.count("\n") >= 2, "row shows details: " + row.text.replace("\n", " / "))
		row.pressed.emit()
	eq(Game.selected_army, f, "picked row selects the fleet (second entry)")
	ok(not _selector_open(), "selector closed after pick")
	eq(cs.sel.kind, SelectionState.Kind.FRIENDLY_FLEET_SELECTED, "fleet kind")
	eq(a != "", true, "land army exists")

func test_07_fleet_and_land_are_independent() -> void:
	await _boot()
	var l := _lands()
	_center_on([l[0]], 3.0)
	var a := _army(l[0], {land: 3})
	var f := _army(l[0], {ship: 2})
	_tap(_tok_pos(l[0], false))
	eq(Game.selected_army, a, "land token selects the army")
	_tap(_tok_pos(l[0], true))
	eq(Game.selected_army, f, "fleet token selects the fleet even with the army selected")
	_tap(_tok_pos(l[0], false))
	eq(Game.selected_army, a, "and back to the army")

func test_08_removed_army_clears_selection() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	MilitarySystem.disband_army(Game.state, a)
	made.erase(a)
	_refresh()
	eq(Game.selected_army, "", "selection cleared")
	eq(cs.sel.kind, SelectionState.Kind.NONE, "state NONE")
	ok(not cs.army_panel.visible, "panel hidden")

func test_09_save_load_never_restores_invalid_selection() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	_army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	ok(Game.save_game(SLOT).get("ok", false), "saved")
	var r: Dictionary = Game.load_game(SLOT)
	ok(r.get("ok", false), "loaded")
	eq(Game.selected_army, "", "load starts with no selected army")
	Game.selected_army = "A424242"
	cs._refresh_all()
	eq(Game.selected_army, "", "a stale id after load is dropped")
	Saves.delete_slot(SLOT)
	made = []   # the loaded state replaced the old armies
	me = Game.active_player

func test_10_invalid_ids_clear() -> void:
	await _boot()
	Game.select_army("A_missing")
	eq(Game.selected_army, "", "unknown id")
	ok(not SelectionState.new().select_army(Game.state, me, "A_missing"), "model rejects unknown id")
	var foreign := ""
	for aid in Game.state["armies"]:
		if Game.state["armies"][aid]["owner"] != me:
			foreign = str(aid)
			break
	if foreign != "":
		Game.select_army(foreign)
		eq(Game.selected_army, "", "a foreign army can never be the selected army")
	var a := _army(_lands()[0], {land: 1})
	Game.state["armies"][a]["loc"] = ""   # in transit / at sea
	ok(not SelectionState.selectable(Game.state, me, a), "an army without a land position is not selectable")
	Game.state["armies"][a]["loc"] = _lands()[0]

func test_11_hidden_foreign_unit_is_unselectable() -> void:
	await _boot()
	var s: Dictionary = Game.state
	var seen := VisionSystem.visible_set(s, me, false)
	var hidden := ""
	for aid in s["armies"]:
		var a: Dictionary = s["armies"][aid]
		if a["owner"] != me and not bool(a.get("naval", false)) and str(a["loc"]) != "" and not seen.has(str(a["loc"])):
			hidden = str(aid)
			break
	ok(hidden != "", "a foreign army outside the viewer's sight exists")
	if hidden == "":
		return
	var h: Dictionary = s["armies"][hidden]
	var tokens := MapMarkers.army_tokens(s, me, "", cs.mapview.prov_center, true)
	for t: Dictionary in tokens:
		ok(not (str(t["pid"]) == h["loc"] and str(t["owner"]) == h["owner"] and not bool(t.get("ghost", false))), "no live token for the hidden army")
	var fake := {"pid": h["loc"], "owner": h["owner"], "naval": false, "own": false, "shared": false, "hostile": true}
	var secs := TapResolver.armies_of_tokens(s, me, [fake], true)
	eq((secs["enemy"] as Array).size() + (secs["allied"] as Array).size(), 0, "stack selector never lists hidden units")
	Game.select_army(hidden)
	eq(Game.selected_army, "", "not selectable")

func test_12_visible_enemy_is_inspectable_and_never_selected() -> void:
	await _boot()
	var foe := _foe_province()
	ok(foe != "", "found a foreign province next to own land")
	if foe == "":
		return
	_center_on([foe], 3.0)
	var fa := _army(foe, {land: 4}, str(Game.state["provinces"][foe]["owner"]))
	var tp := _tok_pos(foe, false, false)
	ok(tp.x >= 0.0, "token of the visible foreign army exists")
	_tap(tp)
	eq(Game.selected_army, "", "foreign army is not selected")
	eq(cs.sel.kind, SelectionState.Kind.ENEMY_ARMY_INSPECTION, "inspection state")
	eq(Game.selected_province, foe, "its land is opened for inspection")
	ok(Game.state["armies"].has(fa), "unchanged")

func _foe_province() -> String:
	var s: Dictionary = Game.state
	for pid in s["provinces"]:
		if s["provinces"][pid]["owner"] == me or RegionScope.is_outer_province(s, str(pid)) or not GS.armies_at(s, str(pid)).is_empty():
			continue
		var o: String = str(s["provinces"][pid]["owner"])
		if o == "" or not s["countries"].has(o):
			continue
		for nb in Defs.neighbors(str(pid)):
			if s["provinces"][nb]["owner"] == me and GS.armies_at(s, str(nb)).is_empty():
				return str(pid)
	return ""

func test_13_selection_correct_after_zoom_pan_pinch() -> void:
	await _boot()
	var l := _lands()
	_center_on(l, 2.0)
	var a := _army(l[0], {land: 3})
	var b := _army(l[1], {land: 2})
	var checks := [[1.2, Vector2.ZERO], [3.0, Vector2.ZERO], [2.2, Vector2(15, -10)]]
	for c in checks:
		_center_on(l, float(c[0]))
		cs.mapview.center += (c[1] as Vector2)
		cs.mapview._apply_camera()
		cs.cmap.refresh()
		var pa := _tok_pos(l[0], false)
		var pb := _tok_pos(l[1], false)
		var vr := Rect2(Vector2.ZERO, cs.mapview.size)
		if not vr.has_point(pa - cs.mapview.global_position) or not vr.has_point(pb - cs.mapview.global_position):
			continue
		_tap(pa)
		eq(Game.selected_army, a, "A after camera %s" % str(c))
		_tap(pb)
		eq(Game.selected_army, b, "B after camera %s" % str(c))
	# real two-finger pinch through the gesture layer, then a tap
	_center_on(l, 2.0)
	var mid := cs.mapview.size * 0.5
	_touch(0, mid - Vector2(40, 0), true)
	_touch(1, mid + Vector2(40, 0), true)
	for i in 4:
		var d := InputEventScreenDrag.new()
		d.index = 1
		d.position = mid + Vector2(40 + 15 * (i + 1), 0)
		d.relative = Vector2(15, 0)
		cs.gestures._drag(d)
	_touch(1, mid + Vector2(100, 0), false)
	_touch(0, mid - Vector2(40, 0), false)
	cs.cmap.refresh()
	eq(Game.selected_army, b, "pinching (and lifting both fingers) selects nothing new")
	var pa2 := _tok_pos(l[0], false)
	if Rect2(Vector2.ZERO, cs.mapview.size).has_point(pa2 - cs.mapview.global_position):
		_tap(pa2)
		eq(Game.selected_army, a, "tap after the pinch hits the right marker")

func test_14_drag_and_second_finger_never_select() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	var p := _tok_pos(l[0], false)
	_touch(0, p, true)
	var d := InputEventScreenDrag.new()
	d.index = 0
	d.position = p + Vector2(60, 0)
	d.relative = Vector2(60, 0)
	cs.gestures._drag(d)
	_touch(0, p + Vector2(60, 0), false)
	eq(Game.selected_army, "", "a drag that ends on a token does not select")
	_touch(0, p, true)
	_touch(1, p + Vector2(30, 30), true)
	_touch(1, p + Vector2(30, 30), false)
	_touch(0, p, false)
	eq(Game.selected_army, "", "adding and lifting a second finger never selects")
	_tap(p)
	eq(Game.selected_army, a, "a clean tap still selects")

func test_15_ui_started_touch_never_reaches_the_map() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	var btn: Control = cs.toolbar.get_child(0)
	var k := Vector2(tree.root.size) / tree.root.get_visible_rect().size
	var pos := btn.get_global_rect().get_center()
	for pressed in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 0
		e.position = pos * k
		e.pressed = pressed
		Input.parse_input_event(e)
		await tree.process_frame
		await tree.process_frame
	eq(cs.gestures.touches.size(), 0, "the map layer never saw the touch that began on a toolbar button")
	eq(Game.selected_army, a, "selection untouched by a UI tap")
	ok(not cs.move_bar.visible, "no preview from a UI tap")
	cs.close_sheets()

func test_16_long_press_neither_selects_nor_moves() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	var target := _prov_pos(l[1])
	_touch(0, target, true)
	cs.gestures.press_t -= 0.7
	cs.gestures._process(0.016)
	_touch(0, target, false)
	_refresh()
	ok(not cs.move_bar.visible, "long press starts no move preview")
	ok((Game.state["armies"][a]["path"] as Array).is_empty(), "long press gives no order")
	eq(Game.selected_army, a, "selection untouched")
	ContextPopup.close_all(cs)

func test_17_empty_tap_clears_and_cancel_leaves_nothing_stale() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	_army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	cs._on_empty_tapped()
	_refresh()
	eq(Game.selected_army, "", "empty tap clears")
	eq(cs.sel.kind, SelectionState.Kind.NONE, "NONE")
	ok(not cs.army_panel.visible, "panel hidden")

func test_18_turn_resolution_and_disband_clear_selection() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	Game.cmd_disband(a)
	made.erase(a)
	_refresh()
	eq(Game.selected_army, "", "disband clears the selection")
	var b := _army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	eq(Game.selected_army, b, "selected again")
	Game.end_turn()
	cs.reset_tap_state()
	_refresh()
	eq(Game.selected_army, "", "a new turn starts without a selection")
	eq(cs.sel.kind, SelectionState.Kind.NONE, "state NONE after the turn")
	made.erase(b)
	made = []

func test_19_capture_changes_ownership_and_clears() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	var other := ""
	for cid in Game.state["countries"]:
		if cid != me:
			other = str(cid)
			break
	Game.state["armies"][a]["owner"] = other   # captured / transferred
	_refresh()
	eq(Game.selected_army, "", "no longer the viewer's: selection dropped")
	Game.state["armies"][a]["owner"] = me
	_refresh()

func test_20_group_select_and_incompatible_group_move() -> void:
	await _boot()
	var l := _lands()
	_center_on(l, 3.0)
	var a := _army(l[0], {land: 3})
	var a2 := _army(l[0], {land: 2})
	var f := _army(l[0], {ship: 1})
	eq(SelectionState.can_group_move(Game.state, me, [a, f])["reason"], "SEL_ERR_MIXED", "land + fleet is rejected")
	ok(SelectionState.can_group_move(Game.state, me, [a, a2])["ok"], "two land armies are allowed")
	cs.select_army(a)
	cs.select_group([a, f])
	eq(Game.selected_army, a, "rejected group leaves the selection as it was")
	ok(cs.sel.group.is_empty(), "no group stored")
	cs.select_group([a, a2])
	_refresh()
	eq(cs.sel.group, [a2], "group of two selected")
	ok(cs.army_panel.visible, "panel visible for the group")
	cs._preview_move(a, l[1])
	if cs.move_bar.visible:
		cs._confirm_move()
		ok(not (Game.state["armies"][a]["path"] as Array).is_empty() or Game.state["armies"][a]["transit"] != null, "primary army got its order")
		ok(not (Game.state["armies"][a2]["path"] as Array).is_empty() or Game.state["armies"][a2]["transit"] != null, "group member got the same order")
	else:
		fail("group preview did not open")

func test_21_enemy_target_contextual_action() -> void:
	await _boot()
	var foe := _foe_province()
	if foe == "":
		fail("no foreign province found")
		return
	var base := ""
	for nb in Defs.neighbors(foe):
		if Game.state["provinces"][nb]["owner"] == me and GS.armies_at(Game.state, str(nb)).is_empty():
			base = str(nb)
			break
	_center_on([foe, base], 2.2)
	var a := _army(base, {land: 5})
	_army(foe, {land: 4}, str(Game.state["provinces"][foe]["owner"]))
	_tap(_tok_pos(base, false))
	eq(Game.selected_army, a, "own army selected")
	var tp := _tok_pos(foe, false, false)
	var tok := {}
	for t: Dictionary in cs.mapview.overlay.data["markers"]:
		if t["pid"] == foe:
			tok = t
	var act := TapResolver.resolve(Game.state, me, a, foe, tok, [{"t": tok, "d": 0.0}])
	eq(act["kind"], "inspect", "enemy token resolves to inspection")
	ok(bool(act["move"]), "with an army selected the enemy land is also the move target")
	_tap(tp)
	eq(Game.selected_army, a, "own army stays selected")
	ok(cs.move_bar.visible or cs.sel.kind == SelectionState.Kind.ENEMY_ARMY_INSPECTION, "preview or inspection is shown")

func test_22_repeated_taps_are_never_random() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	_army(l[0], {land: 3})
	_army(l[0], {land: 2})
	var runs: Array = []
	for r in 3:
		cs.reset_tap_state()
		var seq: Array = []
		for i in 6:
			_tap(_tok_pos(l[0], false))
			seq.append(Game.selected_army)
		runs.append(seq)
	eq(runs[0], runs[1], "same tap sequence, same result (1/2)")
	eq(runs[1], runs[2], "same tap sequence, same result (2/3)")

## --- pure rules ---------------------------------------------------------------------------------------------------------------
func test_23_hit_tokens_independent_of_array_order() -> void:
	await _boot()
	var l := _lands()
	_center_on([l[0]], 3.0)
	_army(l[0], {land: 3})
	_army(l[0], {ship: 2})
	var toks: Array = cs.mapview.overlay.data["markers"].duplicate()
	var mp := _tok_pos(l[0], false) - cs.mapview.global_position
	var r1 := ArmyTokenPainter.hit_tokens(cs.mapview, toks, mp, 60.0)
	toks.reverse()
	var r2 := ArmyTokenPainter.hit_tokens(cs.mapview, toks, mp, 60.0)
	eq(r1.size(), r2.size(), "same number of hits")
	for i in r1.size():
		eq(str(r1[i]["t"]["pid"]) + str(r1[i]["t"]["naval"]), str(r2[i]["t"]["pid"]) + str(r2[i]["t"]["naval"]), "same order of hits %d" % i)
	ok(r1.size() >= 2 and float(r1[0]["d"]) <= float(r1[1]["d"]), "nearest first")

func test_24_tap_radius_is_dp_aware_and_finger_sized() -> void:
	await _boot()
	ok(ArmyTokenPainter.tap_radius(1.0) >= 26.0, "touch area at least 26 px")
	ok(ArmyTokenPainter.tap_radius(0.3) < ArmyTokenPainter.tap_radius(1.0), "far zoom dots get a smaller area")

func test_25_illegal_transitions_are_refused() -> void:
	var m := SelectionState.new()
	ok(not m.start_preview(), "no preview without a selected army")
	eq(m.kind, SelectionState.Kind.NONE, "unchanged")
	ok(not SelectionState.can_transition(SelectionState.Kind.NONE, SelectionState.Kind.MOVEMENT_PREVIEW), "NONE -> preview is illegal")
	ok(SelectionState.can_transition(SelectionState.Kind.MOVEMENT_PREVIEW, SelectionState.Kind.NONE), "anything may clear")
	ok(not m.go(SelectionState.Kind.MOVEMENT_PREVIEW) and m.rejected >= 1, "rejection counted")

func test_26_resolver_priority_order() -> void:
	await _boot()
	var l := _lands()
	var s: Dictionary = Game.state
	var a := _army(l[0], {land: 3})
	var b := _army(l[1], {land: 2})
	var own_tok := {"pid": l[1], "owner": me, "naval": false, "own": true, "shared": true, "hostile": false}
	eq(TapResolver.resolve(s, me, a, l[1], own_tok, [{"t": own_tok, "d": 1.0}])["kind"], "select_group", "own token beats move preview")
	eq(TapResolver.resolve(s, me, a, l[2], {}, [])["kind"], "preview_move", "no token + selected + other land = preview")
	eq(TapResolver.resolve(s, me, "", l[2], {}, [])["kind"], "select_province", "no selection = province")
	eq(TapResolver.resolve(s, me, "", l[1], {}, [])["kind"], "select_group", "own units on the land are selected by a plain tap")
	var ghost := {"pid": l[2], "owner": "XXX", "naval": false, "own": false, "ghost": true}
	eq(TapResolver.resolve(s, me, "", l[2], ghost, [{"t": ghost, "d": 1.0}])["kind"], "select_province", "a last-known (ghost) token is never a unit")
	ok(b != "", "setup")

func test_27_panel_offers_only_valid_actions() -> void:
	await _boot()
	var l := _lands()
	var a := _army(l[0], {land: 1})
	var acts := ArmyPanel.valid_actions(Game.state, me, a)
	ok("disband" in acts and "inspect" in acts, "inspect and disband always")
	ok(not ("split" in acts) and not ("merge" in acts) and not ("stop" in acts), "single regiment, alone, idle: no split / merge / stop")
	var a2 := _army(l[0], {land: 4})
	acts = ArmyPanel.valid_actions(Game.state, me, a2)
	ok("split" in acts and "merge" in acts, "bigger army with a neighbour in the land can split and merge")
	eq(ArmyPanel.valid_actions(Game.state, "NOPE", a2), [], "not the viewer's army: no actions")
	cs.select_army(a2)
	_refresh()
	ok(cs.army_panel.find_child("Act_split", true, false) != null and cs.army_panel.find_child("Act_disband", true, false) != null, "panel renders those buttons")

func test_28_selected_token_is_drawn_last() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	var a := _army(l[0], {land: 3})
	_army(l[1], {land: 3})
	cs.select_army(a)
	_refresh()
	var sel_count := 0
	for t: Dictionary in cs.mapview.overlay.data["markers"]:
		if bool(t.get("sel", false)):
			sel_count += 1
			eq(str(t["pid"]), l[0], "the selected flag is on the selected army's token")
	eq(sel_count, 1, "exactly one selected token")

func test_29_hot_seat_handover_drops_selection() -> void:
	await _boot()
	var l := _lands()
	_center_on(l)
	_army(l[0], {land: 3})
	_tap(_tok_pos(l[0], false))
	Game.active_player = "ENG" if me != "ENG" else "SPA"
	cs._refresh_all()
	eq(Game.selected_army, "", "other player does not inherit the selection")
	Game.active_player = me
	cs._refresh_all()

func test_30_outer_scope_and_cleanup() -> void:
	await _boot()
	_reset()
	eq(Game.selected_army, "", "clean state")
	cs.queue_free()
	cs = null
	await tree.process_frame
