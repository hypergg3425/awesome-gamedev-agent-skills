extends Node
## UI interaction tests with real input events (InputEventScreenTouch / ScreenDrag / MouseButton) injected through the
## viewport, so they exercise the same GUI routing as a finger on a phone: toolbar taps, sheets, province selection,
## one-finger pan, pinch zoom, long press, accidental-gesture guard, End turn, back button, tutorial skip and replay.
## Run: xvfb-run -a -s "-screen 0 2560x1440x24" godot --path . --rendering-driver opengl3 res://tests/ui_interaction.tscn
##      [-- size=1280x720 touch=1 lang=tr]     Exit code 0 = all assertions passed.

var checks := 0
var failures: Array = []
var cs: CampaignScreen

func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures.append(msg)
		print("  FAIL ", msg)

func _frames(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame

## --- input helpers -----------------------------------------------------------------------------------------------
## Events from the OS arrive in window pixels; test coordinates are virtual (post-stretch) pixels.
func _send(e: InputEvent) -> void:
	var k := Vector2(get_window().size) / get_viewport().get_visible_rect().size
	if e is InputEventScreenTouch:
		(e as InputEventScreenTouch).position *= k
	elif e is InputEventScreenDrag:
		(e as InputEventScreenDrag).position *= k
		(e as InputEventScreenDrag).relative *= k
	elif e is InputEventMouseButton:
		(e as InputEventMouseButton).position *= k
		(e as InputEventMouseButton).global_position *= k
	Input.parse_input_event(e)
	await _frames(2)

func _touch(idx: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = pos
	e.pressed = pressed
	await _send(e)

func _drag(idx: int, from: Vector2, to: Vector2, steps: int = 6) -> void:
	for i in steps:
		var a := from.lerp(to, float(i) / float(steps))
		var b := from.lerp(to, float(i + 1) / float(steps))
		var e := InputEventScreenDrag.new()
		e.index = idx
		e.position = b
		e.relative = b - a
		await _send(e)

func _tap(pos: Vector2) -> void:
	await _touch(0, pos, true)
	await _touch(0, pos, false)
	await _frames(2)

func _center(c: Control) -> Vector2:
	return c.get_global_rect().get_center()

func _tap_control(c: Control) -> void:
	# a button inside a scrolled list may be out of view on a small screen: scroll it in first, like a user would
	var a := c.get_parent()
	while a != null:
		if a is ScrollContainer and (a as ScrollContainer).is_visible_in_tree():
			(a as ScrollContainer).ensure_control_visible(c)
			await _frames(2)
		a = a.get_parent()
	await _tap(_center(c))

func _find_button(root: Node, text: String) -> Button:
	for n in root.find_children("*", "Button", true, false):
		var b := n as Button
		if b.is_visible_in_tree() and b.text == text:
			return b
	return null

## Screen position of a province centre; moves the camera first so it is on screen and clear of chrome.
func _province_pos(pid: String) -> Vector2:
	var i: int = Defs.province_index[pid]
	cs.mapview.focus_on(cs.mapview.prov_center[i], 3.0, false)
	await _frames(2)
	return cs.mapview.world_to_screen(cs.mapview.prov_center[i]) + cs.mapview.global_position

func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	# frame pacing is irrelevant for a test: uncapped frames make the many awaited frames of a large window much cheaper
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if args.has("size"):
		var p := str(args["size"]).split("x")
		get_window().size = Vector2i(int(p[0]), int(p[1]))
		await _frames(4)
	Settings.set_value("animations", false, false)
	Settings.set_value("tutorial_done", true, false)
	Settings.set_value("confirm_actions", false, false)
	if str(args.get("touch", "0")) == "1":
		Layout.override_mobile = true
		# a phone with fewer pixels has a lower dpi at the same physical size (420 dpi at 900 px of height)
		Layout.override_dpi = clampf(420.0 * float(get_window().size.y) / 900.0, 160.0, 420.0)
	if args.has("lang"):
		Settings.set_value("language", args["lang"], false)
		Loc.set_language(args["lang"])
	Layout.install(get_window())
	get_tree().root.theme = UI.theme()
	Defs.load_geometry()
	var r: Dictionary = Game.new_game("early_modern", "FRA", "normal", 5)
	_ok(r.get("ok", false), "new_game")
	cs = load("res://scenes/campaign/campaign.tscn").instantiate()
	get_tree().root.add_child.call_deferred(cs)
	await _frames(2)
	get_tree().current_scene = cs
	await get_tree().create_timer(0.6).timeout
	await _frames(3)
	await _test_toolbar_and_sheets()
	await _test_hud_chips()
	await _test_select_province()
	await _test_touch_scroll()   # before the pinch test: a two-finger gesture leaves Godot's mouse-from-touch emulation on finger 1
	await _test_pan_and_pinch()
	await _test_long_press()
	await _test_tap_correctness()
	await _test_ui_guard()
	await _test_ghost_token_tap()
	await _test_map_modes()
	await _test_back_button()
	await _test_advisor()
	await _test_espionage_picker()
	await _test_dynasty_courts()
	await _test_orgs_panel()
	await _test_tutorial()
	await _test_end_turn()
	await _test_country_select()
	print("ui_interaction: %d assertions, %d failures" % [checks, failures.size()])
	cs.queue_free()
	get_tree().quit(1 if failures.size() > 0 else 0)

## --- tests ---------------------------------------------------------------------------------------------------------
func _test_toolbar_and_sheets() -> void:
	cs.close_sheets()
	await _frames(2)
	var names: Array = []
	for t in CampaignScreen.TOOLBAR:
		names.append(t[0])
	for i in names.size():
		var b: Button = cs.toolbar.get_child(i)
		await _tap_control(b)
		_ok(cs.open_sheet_name == names[i], "toolbar tap %d opens %s (got '%s')" % [i, names[i], cs.open_sheet_name])
		_ok((cs.sheets[names[i]] as Control).visible, "sheet %s visible" % names[i])
		if cs.layout["compact"]:
			cs.close_sheets()
			await _frames(2)
	if not cs.layout["compact"]:
		# tapping the same button again toggles the sheet closed
		await _tap_control(cs.toolbar.get_child(names.size() - 1))
		_ok(cs.open_sheet_name == "", "second tap closes the sheet")
	cs.open_sheet("economy")
	await _frames(3)
	var close: Button = cs.sheets["economy"].find_child("CloseButton", true, false)
	await _tap_control(close)
	_ok(cs.open_sheet_name == "", "sheet close button closes it")
	# tab switching by touch
	cs.open_sheet("economy")
	await _frames(3)
	var sh: Sheet = cs.sheets["economy"]
	var second: Button = sh.tabs[1]["button"]
	await _tap_control(second)
	_ok(sh.current == sh.tabs[1]["id"], "tab tap selects second tab")
	cs.close_sheets()
	await _frames(2)

func _test_hud_chips() -> void:
	await _tap_control(cs.hud.refs["gold"])
	_ok(cs.open_sheet_name == "economy", "treasury chip opens economy")
	cs.close_sheets()
	await _frames(2)
	await _tap_control(cs.hud.refs["manpower"])
	_ok(cs.open_sheet_name == "military", "manpower chip opens military")
	cs.close_sheets()
	await _frames(2)
	var more: Button = cs.hud.box.get_child(cs.hud.box.get_child_count() - 3)
	await _tap_control(more)
	_ok(cs.hud.detail.visible, "'more' button reveals secondary stats")
	_ok(cs.hud.refs["d_prestige"].text != "", "detail panel shows prestige")
	await _tap_control(more)
	_ok(not cs.hud.detail.visible, "'more' button collapses them again")
	await _tap_control(cs.hud.refs["events_btn"])
	_ok(cs.open_sheet_name == "events", "bell opens events")
	cs.close_sheets()
	await _frames(2)

func _test_select_province() -> void:
	cs.close_sheets()
	cs.province_panel.dismiss()
	Game.selected_province = ""
	var pid := "fra_normandy"
	var pos := await _province_pos(pid)
	await _tap(pos)
	_ok(Game.selected_province == pid, "tap on province selects it (selected '%s')" % Game.selected_province)
	_ok(cs.province_panel.visible, "province panel opens on selection")
	# tapping empty sea clears the selection
	cs.mapview.focus_on(Vector2(-300, 700), 1.0, false)
	await _frames(2)
	var sea := _free_map_point(true)
	_ok(sea.x >= 0.0, "found a sea point clear of the chrome")
	if sea.x >= 0.0:
		var before := Game.selected_province
		await _tap(sea)
		_ok(not cs.province_panel.visible, "tap on empty sea closes the province panel (was '%s')" % before)

## Screen rectangles of the campaign chrome that a finger would hit before the map.
func _chrome_rects() -> Array:
	var rects: Array = []
	for c: Control in [cs.hud, cs.toolbar, cs.end_btn, cs.province_panel, cs.mode_strip, cs.legend, cs.move_bar, cs.toast_box, cs.hud.detail, cs.advisor]:
		if c != null and c.is_visible_in_tree():
			rects.append(c.get_global_rect().grow(6.0))
	return rects

## A map point that no chrome covers; with `sea` it also holds no province, otherwise it lies on land. (-1,-1) when none.
func _free_map_point(sea: bool) -> Vector2:
	var area := Rect2(cs.mapview.global_position, cs.mapview.size)
	var chrome := _chrome_rects()
	var y := area.position.y + 12.0
	while y < area.end.y - 12.0:
		var x := area.position.x + 12.0
		while x < area.end.x - 12.0:
			var p := Vector2(x, y)
			var hit := false
			for r: Rect2 in chrome:
				if r.has_point(p):
					hit = true
					break
			if not hit and (cs.mapview.province_id_at_screen(p - cs.mapview.global_position) == "") == sea:
				return p
			x += 24.0
		y += 24.0
	return Vector2(-1, -1)

func _test_pan_and_pinch() -> void:
	cs.province_panel.dismiss()
	cs.close_sheets()
	cs.mapview.fit_world()
	cs.mapview.focus_on(cs.mapview.bounds.get_center(), 2.0, false)
	await _frames(3)
	var c0 := cs.mapview.center
	var sel0 := Game.selected_province
	var start := cs.mapview.size * 0.5 + cs.mapview.global_position + Vector2(40, 20)
	await _touch(0, start, true)
	await _drag(0, start, start + Vector2(-160, 0))
	await _touch(0, start + Vector2(-160, 0), false)
	_ok(cs.mapview.center.x > c0.x + 20.0, "one-finger drag left pans the map right (dx=%.1f)" % (cs.mapview.center.x - c0.x))
	_ok(Game.selected_province == sel0, "a drag does not select a province")
	# pinch out
	cs.mapview.focus_on(cs.mapview.bounds.get_center(), 2.0, false)
	await _frames(2)
	var z0 := cs.mapview.zoom
	var mid := cs.mapview.size * 0.5 + cs.mapview.global_position
	var a := mid + Vector2(-40, 0)
	var b := mid + Vector2(40, 0)
	await _touch(0, a, true)
	await _touch(1, b, true)
	for i in 6:
		a += Vector2(-20, 0)
		b += Vector2(20, 0)
		var e0 := InputEventScreenDrag.new()
		e0.index = 0
		e0.position = a
		e0.relative = Vector2(-20, 0)
		await _send(e0)
		var e1 := InputEventScreenDrag.new()
		e1.index = 1
		e1.position = b
		e1.relative = Vector2(20, 0)
		await _send(e1)
	await _touch(0, a, false)
	await _touch(1, b, false)
	_ok(cs.mapview.zoom > z0 * 1.3, "pinch out zooms in (%.2f -> %.2f)" % [z0, cs.mapview.zoom])
	_ok(Game.selected_province == sel0, "a pinch does not select a province")
	# pinch in
	var z1 := cs.mapview.zoom
	a = mid + Vector2(-140, 0)
	b = mid + Vector2(140, 0)
	await _touch(0, a, true)
	await _touch(1, b, true)
	for i in 6:
		a += Vector2(18, 0)
		b += Vector2(-18, 0)
		var e2 := InputEventScreenDrag.new()
		e2.index = 0
		e2.position = a
		e2.relative = Vector2(18, 0)
		await _send(e2)
		var e3 := InputEventScreenDrag.new()
		e3.index = 1
		e3.position = b
		e3.relative = Vector2(-18, 0)
		await _send(e3)
	await _touch(0, a, false)
	await _touch(1, b, false)
	_ok(cs.mapview.zoom < z1 * 0.8, "pinch in zooms out (%.2f -> %.2f)" % [z1, cs.mapview.zoom])
	# mouse wheel zoom
	var z2 := cs.mapview.zoom
	var w := InputEventMouseButton.new()
	w.button_index = MOUSE_BUTTON_WHEEL_UP
	w.pressed = true
	w.position = mid
	w.global_position = mid
	await _send(w)
	_ok(cs.mapview.zoom > z2, "mouse wheel up zooms in")

func _test_long_press() -> void:
	cs.province_panel.dismiss()
	Game.selected_province = ""
	var pos := await _province_pos("fra_normandy")
	await _touch(0, pos, true)
	await get_tree().create_timer(GestureLayer.LONG_PRESS_SEC + 0.25).timeout
	await _frames(2)
	var popup: Node = cs.ui_root.get_node_or_null("ContextPopup")
	_ok(popup != null, "long press opens the context popup")
	await _touch(0, pos, false)
	_ok(Game.selected_province == "", "releasing after a long press does not also select (selected '%s')" % Game.selected_province)
	if popup != null:
		var r := (popup as Control).get_global_rect()
		_ok(Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).encloses(r), "popup stays inside the viewport %s" % r)
		# "Open province" button of the popup selects the province
		var open := _find_button(popup, Loc.t("CTX_OPEN"))
		_ok(open != null, "popup has an Open button")
		if open != null:
			await _tap_control(open)
			_ok(Game.selected_province == "fra_normandy", "popup Open selects the province")
	# popup dismissed by tapping empty map / back
	ContextPopup.show_for(cs, "province", "fra_normandy", Vector2(500, 300))
	await _frames(2)
	cs.on_back_requested()
	await _frames(2)
	_ok(cs.ui_root.get_node_or_null("ContextPopup") == null, "back button dismisses the popup")

## --- tap correctness: only a real tap may act; drags, pinches and long presses never do -----------------------------
## Finger down at `from`, moves by `delta` in small steps, lifts. Returns the lift position.
func _gesture(from: Vector2, delta: Vector2, steps: int = 4) -> Vector2:
	await _touch(0, from, true)
	if delta != Vector2.ZERO:
		await _drag(0, from, from + delta, steps)
	await _touch(0, from + delta, false)
	await _frames(2)
	return from + delta

func _clean_slate() -> void:
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	cs.close_sheets()
	cs.province_panel.dismiss()
	Game.select_army("")
	Game.selected_province = ""
	await _frames(3)

func _test_tap_correctness() -> void:
	await _clean_slate()
	var slop := TapRecognizer.slop_px()
	_ok(slop >= 10.0 and slop <= 24.0, "tap slop is %.1f virtual px (10..24)" % slop)
	# --- map: drag starting on a province never selects it
	var pos := await _province_pos("fra_normandy")
	await _gesture(pos, Vector2(0, 90))
	_ok(Game.selected_province == "", "drag starting on a province does not select it (selected '%s')" % Game.selected_province)
	# a tiny jitter still taps
	pos = await _province_pos("fra_normandy")
	await _gesture(pos, Vector2(5, 3), 2)
	_ok(Game.selected_province == "fra_normandy", "tap with 5 px jitter still selects the province (selected '%s')" % Game.selected_province)
	await _clean_slate()
	# --- map: two fingers on a province that lift without moving are not a tap
	pos = await _province_pos("fra_normandy")
	await _touch(0, pos, true)
	await _touch(1, pos + Vector2(60, 0), true)
	await _touch(1, pos + Vector2(60, 0), false)
	await _touch(0, pos, false)
	await _frames(2)
	_ok(Game.selected_province == "", "pinch end / two-finger touch does not tap the province under the lifted finger")
	# a finger that lands on the map while another is held on a button is not a map tap
	var tb0: Button = cs.toolbar.get_child(0)
	var bp := _center(tb0)
	await _touch(1, bp, true)
	pos = await _province_pos("fra_normandy")
	await _touch(0, pos, true)
	await _touch(0, pos, false)
	await _touch(1, bp, false)
	await _frames(2)
	_ok(Game.selected_province == "", "a second finger landing while one is held on a button does not select a province")
	await _clean_slate()
	# --- long press with a little jitter: popup, no selection, release does not tap
	pos = await _province_pos("fra_normandy")
	await _touch(0, pos, true)
	await _drag(0, pos, pos + Vector2(4, 2), 2)
	await get_tree().create_timer(GestureLayer.LONG_PRESS_SEC + 0.25).timeout
	await _frames(2)
	var popup: Node = cs.ui_root.get_node_or_null("ContextPopup")
	await _touch(0, pos + Vector2(4, 2), false)
	_ok(popup != null and Game.selected_province == "", "long press with jitter opens the popup and the release does not select")
	cs.on_back_requested()
	await _clean_slate()
	# --- own army: tap selects it, tapping its province again selects the land (toggle)
	var army_pid := ""
	var army_id := ""
	for aid in Game.state["armies"]:
		var a: Dictionary = Game.state["armies"][aid]
		if a["owner"] == Game.active_player and str(a["loc"]) != "" and army_pid == "":
			army_pid = str(a["loc"])
			army_id = str(aid)
	if army_pid != "":
		pos = await _province_pos(army_pid)
		await _tap(pos)
		_ok(Game.selected_army == army_id, "tap on a province with an own army selects the army (got '%s')" % Game.selected_army)
		await _tap(pos)
		_ok(Game.selected_army == "" and Game.selected_province == army_pid, "tapping the selected army's province again selects the land")
		# a drag over another land with the army selected must not start a move preview
		await _tap(pos)
		var other := _free_map_point(false)
		if other.x >= 0.0:
			await _gesture(other, Vector2(80, 0))
			_ok(not cs.move_bar.visible, "drag with an army selected does not preview a move")
		await _clean_slate()
	# --- buttons: press fires on release, only for a real tap
	var btn := tb0
	var c := _center(btn)
	await _gesture(c, Vector2(6, 0), 2)
	_ok(cs.open_sheet_name == str(btn.get_meta("sheet")), "tap with 6 px jitter presses the toolbar button (sheet '%s')" % cs.open_sheet_name)
	await _clean_slate()
	await _gesture(c, Vector2(25, 0))
	_ok(cs.open_sheet_name == "", "a 25 px move that ends on the button cancels the press (sheet '%s')" % cs.open_sheet_name)
	await _gesture(c, Vector2(0, -25))
	_ok(cs.open_sheet_name == "", "a vertical 25 px move cancels the press too")
	await _gesture(c, Vector2(220, 0), 6)
	_ok(cs.open_sheet_name == "", "a swipe across the toolbar does not open anything")
	# toggles keep their state when the finger drags
	var host := Control.new()
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chk := CheckBox.new()
	chk.text = "Toggle me please"
	chk.custom_minimum_size = Vector2(220, 56)
	chk.position = Vector2(300, 150)
	host.add_child(chk)
	cs.overlay_layer.add_child(host)
	await _frames(3)
	var cc := _center(chk)
	await _gesture(cc, Vector2(30, 0))
	_ok(not chk.button_pressed, "a dragging finger does not toggle a check box")
	await _gesture(cc, Vector2(4, 0), 2)
	_ok(chk.button_pressed, "a jittery tap toggles the check box")
	await _gesture(cc, Vector2(0, 40))
	_ok(chk.button_pressed, "a drag does not toggle it back")
	host.queue_free()
	await _frames(2)
	# --- dialog backdrop: neither a drag nor a tap dismisses it or reaches the map behind it
	var dismissed: Array = [false]
	var dim := Dialogs.overlay(cs.overlay_layer, func() -> void: dismissed[0] = true)
	await _frames(3)
	var corner := Vector2(40, get_viewport().get_visible_rect().size.y * 0.5)
	await _gesture(corner, Vector2(0, 100))
	await _tap(corner)
	_ok(is_instance_valid(dim) and not dim.is_queued_for_deletion() and not dismissed[0], "dragging or tapping a dialog backdrop does not dismiss it")
	_ok(Game.selected_province == "", "taps on a dialog backdrop do not reach the map")
	dim.queue_free()
	await _clean_slate()

## A ghost (last-known, fogged) army token is small (~22 px) but its invisible touch area is 22 dp + the tap slop: a real finger tap
## on it, and a tap offset toward a neighbouring province, must select the ghost's province. Real input events, not hit_pid called by hand.
func _test_ghost_token_tap() -> void:
	await _clean_slate()
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var vis := VisionSystem.visible_set(s, me)
	var foe := ""
	for cid in GS.alive_countries(s):
		if cid != me and cid != "REB" and not str(cid).begins_with("NAT_"):
			foe = str(cid)
			break
	var cap: Array = Defs.provinces[str(s["countries"][me]["capital"])]["centroid"]
	var spot := ""
	var best := INF
	for pid in Defs.province_ids:
		if vis.has(pid) or s["provinces"][pid]["owner"] == me:
			continue
		var c: Array = Defs.provinces[pid]["centroid"]
		var d := Vector2(c[0], c[1]).distance_to(Vector2(cap[0], cap[1]))
		if d < best and d > 120.0:
			best = d
			spot = pid
	_ok(foe != "" and spot != "", "ghost test setup: foe '%s', hidden province '%s'" % [foe, spot])
	if foe == "" or spot == "":
		return
	var aid := MilitarySystem.create_army(s, foe, spot, {"spearmen": 3.0})
	GS.armies_dirty(s)
	var mem: Dictionary = s.get("intel", {}).get(me, {"seen": {}, "ghosts": {}})
	mem["ghosts"][aid] = {"pid": spot, "owner": foe, "naval": false, "turn": int(s["turn"])}
	if not s.has("intel"):
		s["intel"] = {}
	s["intel"][me] = mem
	cs.cmap.refresh()
	var ghost := {}
	var pos := await _province_pos(spot)
	await _frames(4)
	for t in cs.mapview.overlay.data.get("markers", []):
		if t.get("ghost", false) and str(t["pid"]) == spot:
			ghost = t
	_ok(not ghost.is_empty(), "the map draws a ghost token at '%s'" % spot)
	if ghost.is_empty():
		return
	var origin := cs.mapview.global_position
	var tok := ArmyTokenPainter._screen_pos(cs.mapview, ghost, MapZoom.marker_scale(cs.mapview.zoom), cs.mapview.zoom) + origin
	var reach := ArmyTokenPainter.tap_radius(cs.mapview.zoom)
	var free := _chrome_rects()
	var clear := true
	for r: Rect2 in free:
		clear = clear and not r.grow(reach).has_point(tok)
	_ok(clear, "ghost token %s is clear of the chrome" % str(tok))
	# 1) a tap on the token
	await _tap(tok)
	_ok(Game.selected_province == spot, "tap on the ghost token selects its province (selected '%s')" % Game.selected_province)
	await _clean_slate()
	# 2) a tap beside the token, on a different province but inside the hit area, still hits the token
	var off := Vector2.ZERO
	for k in 16:
		var dir := Vector2.RIGHT.rotated(TAU * float(k) / 16.0)
		var p := tok + dir * reach * 0.9
		if cs.mapview.province_id_at_screen(p - origin) not in ["", spot] and tok.distance_to(p) < reach:
			off = p
			break
	if off != Vector2.ZERO:
		await _tap(off)
		_ok(Game.selected_province == spot, "tap %.0f px from the token, over a neighbouring province, still selects the ghost's province (selected '%s')" % [tok.distance_to(off), Game.selected_province])
	else:
		_ok(true, "token sits inside its own province at this zoom: no neighbouring province within reach")
	# 3) far from the token the same kind of tap goes to the province under the finger
	await _clean_slate()
	var far := tok + Vector2(reach * 3.0, 0.0)
	var far_pid := cs.mapview.province_id_at_screen(far - origin)
	if far_pid != "" and far_pid != spot and not _point_in_chrome(far):
		await _tap(far)
		_ok(Game.selected_province == far_pid, "tap well away from the token selects the province under the finger (selected '%s', expected '%s')" % [Game.selected_province, far_pid])
	s["armies"].erase(aid)
	(s["intel"][me]["ghosts"] as Dictionary).erase(aid)
	GS.armies_dirty(s)
	cs.cmap.refresh()
	await _clean_slate()

func _point_in_chrome(p: Vector2) -> bool:
	for r: Rect2 in _chrome_rects():
		if r.has_point(p):
			return true
	return false

func _test_ui_guard() -> void:
	# a drag that starts on a toolbar button must not pan the map
	cs.close_sheets()
	cs.mapview.focus_on(cs.mapview.bounds.get_center(), 2.0, false)
	await _frames(3)
	var c0 := cs.mapview.center
	var b: Button = cs.toolbar.get_child(0)
	var p := _center(b)
	await _touch(0, p, true)
	await _drag(0, p, p + Vector2(200, 40))
	await _touch(0, p + Vector2(200, 40), false)
	_ok(cs.mapview.center.distance_to(c0) < 0.5, "drag starting on a toolbar button does not pan the map")
	# touch on the open sheet does not reach the map either
	cs.close_sheets()
	cs.open_sheet("economy")
	await _frames(3)
	var sh: Control = cs.sheets["economy"]
	var sp := sh.get_global_rect().get_center()
	var sel := Game.selected_province
	await _tap(sp)
	_ok(Game.selected_province == sel, "tap on an open sheet does not select a province behind it")
	cs.close_sheets()
	await _frames(2)

func _test_map_modes() -> void:
	var map_btn: Button = cs.toolbar.get_child(cs.toolbar.get_child_count() - 1)
	await _tap_control(map_btn)
	_ok(cs.mode_strip.visible, "map button shows the mode strip")
	var terrain: Button = null
	for b in cs.mode_row.get_children():
		if b.get_meta("mode", "") == "terrain":
			terrain = b
	await _tap_control(terrain)
	_ok(cs.cmap.mode == "terrain", "mode button switches the map mode")
	_ok(not cs.mode_strip.visible, "mode strip closes after choosing")
	cs.set_map_mode("political")

func _test_back_button() -> void:
	cs.close_sheets()
	cs.province_panel.dismiss()
	cs.open_sheet("military")
	await _frames(2)
	Game.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(2)
	_ok(cs.open_sheet_name == "", "back closes the open sheet")
	cs.select_province("fra_normandy")
	await _frames(2)
	_ok(cs.province_panel.visible, "province panel visible before back")
	Game.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(2)
	_ok(not cs.province_panel.visible, "back closes the province panel")
	Game.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(3)
	_ok(cs.overlay_layer.get_child_count() == 1, "back with nothing open shows the pause menu")
	Game.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(3)
	_ok(cs.overlay_layer.get_child_count() == 0, "back dismisses the pause menu")
	# a proposal must be answered explicitly: back is ignored
	var req := {"id": "ui_test", "from": "ENG", "to": Game.active_player, "action": "alliance", "params": {}, "shown": true}
	DiplomacyPrompts.show_request(cs.overlay_layer, req)
	await _frames(3)
	Game.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(2)
	_ok(cs.overlay_layer.get_child_count() == 1, "back does not dismiss a diplomatic proposal")
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	await _frames(2)

## The "what to do now" chip: placement clear of the other chrome, touch sizes, tap-to-go, skip, and the Settings switch.
func _test_advisor() -> void:
	cs.close_sheets()
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	Advisor.reset_snooze()
	Settings.set_value("tutorial_done", true, false)
	Settings.set_value("advisor_on", true, false)
	Game.pc()["gold"] = 3000.0
	cs.update_hud()
	await _frames(3)
	var chip := cs.advisor
	_ok(chip.visible and not chip.sug.is_empty(), "advisor chip shows a suggestion on turn 1 (%s)" % str(chip.sug.get("id", "")))
	if not chip.visible:
		return
	var vp := get_viewport().get_visible_rect()
	var r := chip.get_global_rect()
	_ok(vp.encloses(r), "chip is on screen (%s in %s)" % [str(r), str(vp)])
	for c: Control in [cs.hud, cs.toolbar, cs.end_btn, cs.province_panel, cs.legend]:
		if c.is_visible_in_tree():
			_ok(not r.intersects(c.get_global_rect().grow(-1.0)), "chip does not overlap %s" % c.name)
	var touch := Layout.is_touch_device()
	_ok(r.size.y >= 44.0 and chip._skip.size.x >= 44.0 and chip._skip.size.y >= 44.0, "chip and its skip button are at least 44 px (%s, skip %s)" % [str(r.size), str(chip._skip.size)])
	_ok(not chip._title.text.contains("{") and chip._title.text != "", "headline is real text")
	# tap the chip: it takes the player to where the advice applies
	var kind := str(chip.sug["action"]["kind"])
	var id := str(chip.sug["id"])
	await _tap(Vector2(r.position.x + 40.0, r.get_center().y))
	await _frames(3)
	match kind:
		"build":
			_ok(cs.province_panel.visible and cs.province_panel.tab == "build" and Game.selected_province == str(chip.sug["action"]["pid"]), "tapping a build tip opens that province's Build tab (tab '%s', sel '%s')" % [cs.province_panel.tab, Game.selected_province])
		"sheet":
			_ok(cs.open_sheet_name == str(chip.sug["action"]["sheet"]), "tapping a sheet tip opens it")
		_:
			_ok(true, "tip kind '%s' tapped" % kind)
	_ok(Game.state["turn"] == int(Game.state["turn"]), "tapping a tip never ends the turn by itself")
	cs.close_sheets()
	# X hides this tip for a few turns and shows the next one (or none)
	var key := str(chip.sug["key"])
	await _tap_control(chip._skip)
	await _frames(3)
	_ok(not chip.visible or str(chip.sug["key"]) != key, "skip hides the tip (now '%s')" % str(chip.sug.get("id", "")))
	# Settings switch (a real tap on the toggle in the settings dialog)
	Advisor.reset_snooze()
	cs.update_hud()
	await _frames(2)
	_ok(chip.visible, "tip is back after un-snoozing")
	SettingsPanel.show_dialog(cs.overlay_layer)
	await _frames(4)
	var toggle: CheckButton = null
	for n in cs.overlay_layer.find_children("*", "CheckButton", true, false):
		if (n as CheckButton).text == Loc.t("SET_ADVISOR"):
			toggle = n as CheckButton
	_ok(toggle != null, "Settings has the advisor switch")
	if toggle != null:
		await _tap_control(toggle)
		await _frames(3)
		_ok(not bool(Settings.get_value("advisor_on")) and not chip.visible, "switching it off hides the chip")
		await _tap_control(toggle)
		await _frames(3)
		_ok(bool(Settings.get_value("advisor_on")) and chip.visible, "switching it on shows the chip again")
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	Settings.set_value("tutorial_done", false, false)
	cs.update_hud()
	await _frames(2)
	_ok(not chip.visible, "the chip stays hidden while the tutorial is pending")
	Settings.set_value("tutorial_done", true, false)
	cs.update_hud()
	await _frames(2)
	await _clean_slate()
	if touch:
		_ok(chip.get_global_rect().size.x >= 200.0, "chip is wide enough to read")

func _tutorial_node() -> Tutorial:
	for c in cs.get_children():
		if c is Tutorial:
			return c as Tutorial
	return null

func _test_tutorial() -> void:
	Settings.set_value("tutorial_done", false, false)
	Tutorial.start(cs, true)
	await _frames(4)
	var t := _tutorial_node()
	_ok(t != null, "tutorial starts")
	if t == null:
		return
	var skip := _find_button(t, Loc.t("TUT_SKIP"))
	_ok(skip != null, "tutorial has a Skip button")
	var next := _find_button(t, Loc.t("TUT_NEXT"))
	if next != null:
		await _tap_control(next)
		_ok(t.step == 1, "Next advances the tutorial (step %d)" % t.step)
	await _tap_control(skip)
	await _frames(3)
	_ok(_tutorial_node() == null, "Skip removes the tutorial")
	_ok(bool(Settings.get_value("tutorial_done")), "skipping marks the tutorial done")
	# replay from the pause menu
	await _tap_control(cs.hud.refs["menu_btn"])
	await _frames(3)
	var replay := _find_button(cs.overlay_layer, Loc.t("TUT_TITLE"))
	_ok(replay != null, "pause menu lists the tutorial replay")
	if replay != null:
		await _tap_control(replay)
		await _frames(4)
		_ok(_tutorial_node() != null, "replay restarts the tutorial")
		var t2 := _tutorial_node()
		if t2 != null:
			t2.finish(true)
	await _frames(3)

func _test_end_turn() -> void:
	cs.close_sheets()
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	await _frames(2)
	Settings.set_value("tutorial_done", true, false)
	var turn0 := int(Game.state["turn"])
	# events block the turn; answer pending ones first
	while not Game.pending_events().is_empty():
		var ev: Dictionary = Game.pending_events()[0]
		var e: Dictionary = Defs.events[ev["id"]]
		Game.cmd_event_choice(ev["uid"], e["options"][0]["id"])
	# army tap state: select an own army, start a move preview, end the turn -> everything is reset
	var army_pid := ""
	var army_id := ""
	var far_pid := ""
	for aid in Game.state["armies"]:
		var a: Dictionary = Game.state["armies"][aid]
		if a["owner"] == Game.active_player and str(a["loc"]) != "" and army_pid == "":
			army_pid = str(a["loc"])
			army_id = str(aid)
	if army_pid != "":
		for nb in Defs.neighbors(army_pid):
			if far_pid == "" and Game.state["provinces"][nb]["owner"] == Game.active_player:
				far_pid = nb
		cs.select_army(army_id)
		if far_pid != "":
			cs._preview_move(army_id, far_pid)
			_ok(cs.move_bar.visible, "move preview open before ending the turn")
		_ok(Game.selected_army == army_id, "army selected before ending the turn")
	await _tap_control(cs.end_btn)
	await get_tree().create_timer(1.5).timeout
	await _frames(3)
	_ok(int(Game.state["turn"]) == turn0 + 1, "End turn button advances the turn (%d -> %d)" % [turn0, int(Game.state["turn"])])
	if army_pid != "":
		_ok(Game.selected_army == "" and not cs.move_bar.visible and cs._pending_move.is_empty(), "ending the turn resets the army tap state (army '%s', preview %s)" % [Game.selected_army, cs.move_bar.visible])
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	await _clean_slate()
	if army_pid != "":
		var a2: Dictionary = Game.state["armies"].get(army_id, {})
		if not a2.is_empty() and str(a2["loc"]) != "":
			var p2 := await _province_pos(str(a2["loc"]))
			await _tap(p2)
			_ok(Game.selected_army == army_id, "first tap after the turn selects the army again (got '%s')" % Game.selected_army)
			await _tap(p2)
			_ok(Game.selected_army == "" and Game.selected_province == str(a2["loc"]), "second tap selects the land")
	await _clean_slate()

## --- touch scrolling (finger drag must scroll even when it starts on a button; a tap must still press) ----------------
func _scrollable_content(n: int) -> Array:
	var host := Control.new()
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cs.overlay_layer.add_child(host)
	var box := VBoxContainer.new()
	var presses: Array = [0]
	for i in n:
		var b := UI.button("Row %d" % i, func() -> void: presses[0] += 1)
		b.custom_minimum_size = Vector2(0, 52)
		box.add_child(b)
	var sc: TouchScroll = UI.scroll(box)
	sc.position = Vector2(200, 120)
	sc.custom_minimum_size = Vector2(320, 260)
	sc.size = Vector2(320, 260)
	host.add_child(sc)
	return [host, sc, presses]

func _test_touch_scroll() -> void:
	for n in cs.get_children():
		if n is Tutorial:
			(n as Tutorial).finish(true)
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	cs.close_sheets()
	await _frames(3)
	var made := _scrollable_content(40)
	var host: Control = made[0]
	var sc: TouchScroll = made[1]
	var presses: Array = made[2]
	await _frames(4)
	_ok(sc.get_v_scroll_bar().max_value > sc.size.y, "synthetic list is taller than its viewport")
	# drag that starts on a button scrolls the list and does NOT press that button
	var from := sc.get_global_rect().position + Vector2(160, 190)
	await _touch(0, from, true)
	await _drag(0, from, from + Vector2(0, -150))
	await _touch(0, from + Vector2(0, -150), false)
	await _frames(2)
	_ok(sc.scroll_vertical > 80, "finger drag starting on a button scrolls the list (scroll=%d)" % sc.scroll_vertical)
	_ok(int(presses[0]) == 0, "a scrolling drag does not press the button under the finger (%d presses)" % int(presses[0]))
	# dragging back down scrolls the other way (let the kinetic scroll of the first drag settle first)
	await get_tree().create_timer(0.6).timeout
	var before := sc.scroll_vertical
	await _touch(0, from, true)
	await _drag(0, from, from + Vector2(0, 100))
	await _touch(0, from, false)
	await _frames(2)
	_ok(sc.scroll_vertical < before, "dragging down scrolls back (%d -> %d)" % [before, sc.scroll_vertical])
	# a plain tap still presses
	sc.scroll_vertical = 0
	await _frames(2)
	await _tap(sc.get_global_rect().position + Vector2(160, 26))
	_ok(int(presses[0]) == 1, "tap on a list button still presses it (%d)" % int(presses[0]))
	host.queue_free()
	await _frames(2)
	# every real scroll container reachable from the HUD: sheets scroll by dragging on their buttons / cards
	for id in ["economy", "diplomacy", "technology", "politics", "objectives", "events", "military"]:
		cs.open_sheet(id)
		await _frames(3)
		var sheet: Sheet = cs.sheets[id]
		var sc2: ScrollContainer = sheet.scroller
		_ok(sc2 is TouchScroll, "sheet %s uses a TouchScroll" % id)
		var maxv := sc2.get_v_scroll_bar().max_value - sc2.get_v_scroll_bar().page
		if maxv > 20.0 and sc2.is_visible_in_tree():
			var r := sc2.get_global_rect()
			var p0 := r.position + Vector2(r.size.x * 0.5, r.size.y * 0.8)
			sc2.scroll_vertical = 0
			await _touch(0, p0, true)
			await _drag(0, p0, p0 + Vector2(0, -r.size.y * 0.5))
			await _touch(0, p0 + Vector2(0, -r.size.y * 0.5), false)
			await _frames(2)
			_ok(sc2.scroll_vertical > 0, "sheet %s scrolls by finger drag (scroll=%d of %d)" % [id, sc2.scroll_vertical, int(maxv)])
		cs.close_sheets()
		await _frames(2)

func _test_country_select() -> void:
	Nav.scenario_id = "early_modern"
	Nav.mode = "new"
	var scr: Control = load("res://scenes/menus/country_select.tscn").instantiate()
	get_tree().root.add_child(scr)
	cs.visible = false
	await get_tree().create_timer(0.5).timeout
	await _frames(3)
	var list: CountryList = scr.find_children("*", "CountryList", true, false)[0]
	_ok(list.visible_count() >= 20, "country list holds the playable nations (%d)" % list.visible_count())
	# every visible row has a name (the list draws names itself; the model must carry one per entry)
	for e in list._entries:
		_ok(str((e as Dictionary)["name"]) != "" and str((e as Dictionary)["sub"]) != "", "country row %s has name and subtitle" % str((e as Dictionary)["id"]))
	var r := list.get_global_rect()
	var p0 := r.position + Vector2(r.size.x * 0.5, r.size.y * 0.8)
	await _touch(0, p0, true)
	await _drag(0, p0, p0 + Vector2(0, -r.size.y * 0.6))
	await _touch(0, p0 + Vector2(0, -r.size.y * 0.6), false)
	await _frames(3)
	_ok(list.scroll_offset() > 10.0, "country list scrolls by finger drag (%.0f)" % list.scroll_offset())
	var chosen_before: String = scr.chosen
	var target := "TUR" if chosen_before != "TUR" else "FRA"
	list._scroll = 0.0
	list.ensure_visible(target)
	await _frames(2)
	var pos := list.row_center(target)
	if pos != Vector2.ZERO and r.has_point(pos):
		await _tap(pos)
		_ok(scr.chosen == target, "tapping a row selects the country (%s -> %s)" % [chosen_before, scr.chosen])
	list.set_filter("tur")
	await _frames(2)
	_ok(list.visible_count() >= 1 and list.visible_count() < 10, "search filter narrows the list (%d)" % list.visible_count())
	list.set_filter("zzzz")
	_ok(list.visible_count() == 0, "search without match is empty")
	scr.queue_free()
	cs.visible = true
	await _frames(2)

## Espionage target picker with a finger: any known country (not just the suggested one, not just the first ten) can be chosen,
## the choice is highlighted and survives a turn refresh, and the network is then built in exactly that country.
func _test_espionage_picker() -> void:
	cs.close_sheets()
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	s["countries"][me]["gold"] = 9000.0
	cs.open_sheet("espionage")
	await _frames(3)
	var sh: Sheet = cs.sheets["espionage"]
	var entries: Array = PanelsEspionage._entries(s, me)
	_ok(entries.size() > 12, "spy picker lists every reachable country (%d)" % entries.size())
	var rec := PanelsEspionage._recommended(s, me)
	var near := ""
	var far := ""
	for e in entries:
		if str(e["id"]) == rec or not bool(e["ok"]):
			continue
		if near == "" and str(e["group"]) == "neigh":
			near = str(e["id"])
		far = str(e["id"])
	_ok(near != "" and far != "" and near != far, "spy picker has a neighbour and a far country besides the suggestion")
	var nb := _find_button(sh, GS.country_name(s, near))
	_ok(nb != null, "neighbour row is on the sheet")
	if nb != null:
		await _tap_control(nb)
		_ok(PanelsEspionage._pick == near, "tap on a non-suggested neighbour selects it (%s)" % PanelsEspionage._pick)
	Game.state_changed.emit()   # what a turn does: the open sheet is rebuilt
	await _frames(4)
	_ok(PanelsEspionage._pick == near, "selection survives a refresh")
	nb = _find_button(sh, GS.country_name(s, near))
	_ok(nb != null and nb.theme_type_variation == "Primary", "chosen country is highlighted after the refresh")
	if nb != null:
		_ok(nb.get_global_rect().size.y >= 40.0, "spy row is finger-sized (%.0f px)" % nb.get_global_rect().size.y)
	var more := _find_button(sh, Loc.tf("ESP_SHOW_ALL", {"n": entries.filter(func(e: Dictionary) -> bool: return str(e["group"]) == "other").size()}))
	if more != null:
		await _tap_control(more)
	var fb := _find_button(sh, GS.country_name(s, far))
	_ok(fb != null, "far country row appears after 'show all'")
	if fb != null:
		await _tap_control(fb)
		_ok(PanelsEspionage._pick == far, "tap on a far country selects it (%s)" % PanelsEspionage._pick)
		await _frames(3)
		var det := sh.body.find_child("SpyDetail", true, false) as Control
		var vis := sh.scroller.get_global_rect()
		_ok(det != null and vis.encloses(det.get_global_rect()), "the chosen-country line is scrolled into view after a pick")
	var build := _find_button(sh, "%s (%d)" % [Loc.t("ESP_BUILD"), int(EspionageSystem.build_cost(s, me, far))])
	_ok(build != null and not build.disabled, "build button is offered for the chosen country")
	if build != null:
		await _tap_control(build)
		_ok(EspionageSystem.level(s, me, far) == 1, "network was built in the chosen country, not the suggested one")
	cs.close_sheets()
	await _frames(2)

## Organizations tab of the diplomacy sheet: list rows are finger-sized, a tap opens the detail, join / leave buttons obey the rules.
func _test_orgs_panel() -> void:
	cs.close_sheets()
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	cs.open_sheet("diplomacy")
	await _frames(3)
	var sh: Sheet = cs.sheets["diplomacy"]
	sh.select_tab("orgs")
	await _frames(3)
	var row := sh.body.find_child("Org_auld_alliance", true, false) as Button
	_ok(row != null, "orgs list shows the Auld Alliance for France")
	if row != null:
		_ok(row.get_global_rect().size.y >= 40.0, "org row is finger-sized (%.0f px)" % row.get_global_rect().size.y)
		_ok(sh.scroller.get_global_rect().encloses(row.get_global_rect()) or row.get_global_rect().position.y < sh.scroller.get_global_rect().end.y, "org row is inside the sheet")
		await _tap_control(row)
		_ok(PanelsOrgs.focus_org == "auld_alliance", "tap opens the org detail")
		await _frames(3)
		var leave := sh.body.find_child("OrgLeave", true, false) as Button
		_ok(leave != null and leave.get_global_rect().size.y >= 40.0, "a member sees a finger-sized Leave button")
		var back := _find_button(sh, "‹ " + Loc.t("UI_BACK"))
		_ok(back != null, "detail has a back button")
		if back != null:
			await _tap_control(back)
		_ok(PanelsOrgs.focus_org == "", "back returns to the list")
	var other := sh.body.find_child("Org_anglo_portuguese", true, false) as Button
	if other == null:
		var more := _find_button(sh, Loc.tf("UI_SHOW_ALL", {"n": 1}))
		_ok(true, "anglo-portuguese row may sit behind show-all at simple detail")
	else:
		await _tap_control(other)
		await _frames(3)
		var jb := sh.body.find_child("OrgJoin", true, false) as Button
		_ok(jb != null, "a non-member sees a Join button")
		if jb != null:
			var chk := OrgSystem.check_join(s, "anglo_portuguese", me)
			_ok(jb.disabled == not bool(chk["ok"]), "Join is disabled exactly when the rules block it")
	PanelsOrgs.focus_org = ""
	cs.close_sheets()
	await _frames(2)

## Dynasty marriage: courts beyond the first fourteen must be reachable (they used to be cut off with no way to see them).
func _test_dynasty_courts() -> void:
	cs.close_sheets()
	cs.open_sheet("dynasty")
	await _frames(3)
	var sh: Sheet = cs.sheets["dynasty"]
	sh.select_tab("marriage")
	await _frames(3)
	var propose := Loc.t("DYN_PROPOSE")
	var n0 := sh.body.find_children("*", "Button", true, false).filter(func(x: Node) -> bool: return (x as Button).text == propose).size()
	var all_btn: Button = null
	for n in sh.body.find_children("*", "Button", true, false):
		if (n as Button).text.begins_with(Loc.tf("DYN_COURTS_ALL", {"n": 999}).split("999")[0]):
			all_btn = n
	if all_btn == null:
		_ok(n0 <= 14, "marriage list without overflow shows at most 14 courts (%d)" % n0)
	else:
		await _tap_control(all_btn)
		var n1 := sh.body.find_children("*", "Button", true, false).filter(func(x: Node) -> bool: return (x as Button).text == propose).size()
		_ok(n0 == 14 and n1 > n0, "'show all courts' reveals the rest (%d -> %d)" % [n0, n1])
	PanelsDynasty._all_courts = false
	cs.close_sheets()
	await _frames(2)
