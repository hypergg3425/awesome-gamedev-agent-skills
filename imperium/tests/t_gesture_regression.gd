extends TestCase
## Touch gesture regression through the real GestureLayer + TapGuard + TapRecognizer: tap, drag, long press, pinch (also with a
## finger lifting / landing), cancel, touches that start on UI, and the Android back button with modals. Events are synthetic
## InputEventScreenTouch / ScreenDrag; fingers are registered with TapGuard exactly as the engine's _input pass does.

var tree: SceneTree
var cs: CampaignScreen
var g: GestureLayer
var taps: Array = []
var empties: Array = [0]
var longs: Array = []
var _wired := false

func _boot() -> void:
	if cs == null:
		tree = Engine.get_main_loop() as SceneTree
		await tree.process_frame
		tree.root.size = Vector2i(1280, 720)
		TapGuard.install(tree)
		Defs.load_geometry()
		Game.new_game("early_modern", "FRA", "normal", 5)
		cs = load("res://scenes/campaign/campaign.tscn").instantiate()
		tree.root.add_child(cs)
		tree.current_scene = cs   # the back button acts on the current scene
		for i in 6:
			await tree.process_frame
		g = cs.gestures
		g.province_tapped.connect(func(p: String) -> void: taps.append(p))
		g.empty_tapped.connect(func() -> void: empties[0] += 1)
		g.long_pressed.connect(func(k: String, p: String, _at: Vector2) -> void: longs.append([k, p]))
	g.touches.clear()
	g._foreign.clear()
	TapGuard._fingers.clear()
	g.pinching = false
	g._tap.cancel()
	taps.clear()
	empties[0] = 0
	longs.clear()
	cs.mapview.focus_on(cs.mapview.bounds.get_center(), 2.0, false)
	await tree.process_frame

## A map point that is on land and clear of all chrome (tapping it selects a province).
func _land_point() -> Vector2:
	var best := Vector2(-1, -1)
	for pid in Defs.province_index:
		var p: Vector2 = cs.mapview.world_to_screen(cs.mapview.prov_center[Defs.province_index[pid]])
		var gp := p + cs.mapview.global_position - g.global_position
		if Rect2(Vector2(300, 150), Vector2(600, 350)).has_point(gp) and cs.mapview.province_id_at_screen(p) != "":
			return gp
	return best

func _ev_touch(idx: int, pos: Vector2, pressed: bool, canceled: bool = false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = pos
	e.pressed = pressed
	e.canceled = canceled
	TapGuard._inst._input(e)
	g._touch(e)

func _ev_drag(idx: int, to: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = idx
	e.relative = to - (g.touches.get(idx, to) as Vector2)
	e.position = to
	g._drag(e)

func _move(idx: int, to: Vector2, steps: int = 5) -> void:
	var from: Vector2 = g.touches[idx]
	for i in steps:
		_ev_drag(idx, from.lerp(to, float(i + 1) / float(steps)))

func test_01_single_tap_selects_exactly_once() -> void:
	await _boot()
	var p := _land_point()
	ok(p.x > 0.0, "found a land point")
	_ev_touch(0, p, true)
	_ev_touch(0, p, false)
	eq(taps.size(), 1, "one tap emits one province_tapped")
	eq(longs.size(), 0, "no long press")
	eq(TapGuard.fingers_down(), 0, "TapGuard has no phantom finger")

func test_02_double_tap_is_two_independent_taps() -> void:
	await _boot()
	var p := _land_point()
	for i in 2:
		_ev_touch(0, p, true)
		_ev_touch(0, p, false)
	eq(taps.size(), 2, "no double-tap gesture exists: two quick taps are two taps, nothing is swallowed or zoomed")
	near(cs.mapview.zoom, 2.0, 0.001, "double tap does not change the zoom")

func test_03_drag_pans_and_selects_nothing_on_release() -> void:
	await _boot()
	var p := _land_point()
	var c0 := cs.mapview.center
	_ev_touch(0, p, true)
	_move(0, p + Vector2(120, 30))
	_ev_touch(0, p + Vector2(120, 30), false)
	eq(taps.size(), 0, "release after a drag is not a tap")
	eq(empties[0], 0, "release after a drag is not an empty tap")
	ok(cs.mapview.center.distance_to(c0) > 5.0, "the map panned")

func test_04_jitter_inside_slop_is_still_a_tap() -> void:
	await _boot()
	var p := _land_point()
	_ev_touch(0, p, true)
	_ev_drag(0, p + Vector2(2, 1))
	_ev_touch(0, p + Vector2(2, 1), false)
	eq(taps.size(), 1, "finger jitter within the slop does not turn a tap into a drag")

func test_05_slop_is_density_aware() -> void:
	await _boot()
	var old_m := Layout.override_mobile
	var old_dpi := Layout.override_dpi
	Layout.override_mobile = true
	Layout.override_dpi = 160.0
	var lo := TapRecognizer.slop_px()
	Layout.override_dpi = 560.0
	var hi := TapRecognizer.slop_px()
	Layout.override_mobile = old_m
	Layout.override_dpi = old_dpi
	ok(hi > lo, "slop grows with the screen density (%.1f -> %.1f px)" % [lo, hi])
	ok(lo >= TapRecognizer.SLOP_MIN_PX and hi <= TapRecognizer.SLOP_MAX_PX, "slop stays inside its clamp")

func test_06_long_press_gives_feedback_then_no_tap() -> void:
	await _boot()
	var p := _land_point()
	var anim_was: Variant = Settings.get_value("animations")
	Settings.set_value("animations", true, false)
	_ev_touch(0, p, true)
	await tree.create_timer(GestureLayer.FEEDBACK_DELAY + 0.1).timeout
	ok(g._ring_alpha > 0.0, "the progress ring is shown while the press is held")
	await tree.create_timer(GestureLayer.LONG_PRESS_SEC).timeout
	Settings.set_value("animations", anim_was, false)
	ok(g.long_fired, "long press fired")
	eq(longs.size() + empties[0], 1, "exactly one long-press outcome (popup or empty)")
	eq(g._ring_alpha, 0.0, "ring cleared after firing")
	_ev_touch(0, p, false)
	eq(taps.size(), 0, "releasing after a long press is not a tap")

func test_07_long_press_then_drag_does_not_move_map_selection() -> void:
	await _boot()
	var p := _land_point()
	_ev_touch(0, p, true)
	await tree.create_timer(GestureLayer.LONG_PRESS_SEC + 0.15).timeout
	_ev_touch(0, p, false)
	eq(taps.size(), 0, "no tap after the long press")

func test_08_pinch_out_zooms_in_and_pinch_in_zooms_out() -> void:
	await _boot()
	var m := _land_point()
	var z0 := cs.mapview.zoom
	_ev_touch(0, m + Vector2(-40, 0), true)
	_ev_touch(1, m + Vector2(40, 0), true)
	for i in 6:
		_ev_drag(0, m + Vector2(-40 - 20 * (i + 1), 0))
		_ev_drag(1, m + Vector2(40 + 20 * (i + 1), 0))
	var z1 := cs.mapview.zoom
	ok(z1 > z0 * 1.5, "spreading the fingers zooms in (%.2f -> %.2f)" % [z0, z1])
	for i in 6:
		_ev_drag(0, m + Vector2(-160 + 20 * (i + 1), 0))
		_ev_drag(1, m + Vector2(160 - 20 * (i + 1), 0))
	ok(cs.mapview.zoom < z1 / 1.5, "pinching in zooms out (%.2f -> %.2f)" % [z1, cs.mapview.zoom])
	_ev_touch(0, m, false)
	_ev_touch(1, m, false)
	eq(taps.size(), 0, "a pinch never taps")
	eq(empties[0], 0, "a pinch never empty-taps")

func test_09_pinch_with_one_finger_lifting_does_not_jump_or_tap() -> void:
	await _boot()
	var m := _land_point()
	_ev_touch(0, m + Vector2(-40, 0), true)
	_ev_touch(1, m + Vector2(40, 0), true)
	_ev_drag(0, m + Vector2(-60, 0))
	_ev_drag(1, m + Vector2(60, 0))
	var c := cs.mapview.center
	var z := cs.mapview.zoom
	_ev_touch(1, m + Vector2(60, 0), false)
	eq(cs.mapview.center, c, "lifting one finger does not move the map")
	near(cs.mapview.zoom, z, 0.0001, "lifting one finger does not zoom")
	# the remaining finger continues as a pan, from where it is, without a jump
	_move(0, m + Vector2(-60, 40), 3)
	ok(cs.mapview.center.distance_to(c) < 200.0 / cs.mapview.zoom, "continuing with one finger pans smoothly")
	_ev_touch(0, m + Vector2(-60, 40), false)
	eq(taps.size(), 0, "no tap after a pinch where one finger lifted first")

func test_10_second_finger_landing_then_lifting_neither_jumps_nor_selects() -> void:
	await _boot()
	var p := _land_point()
	var c := cs.mapview.center
	var z := cs.mapview.zoom
	_ev_touch(0, p, true)
	_ev_touch(1, p + Vector2(70, 10), true)
	_ev_touch(1, p + Vector2(70, 10), false)
	near(cs.mapview.zoom, z, 0.0001, "no zoom jump")
	eq(cs.mapview.center, c, "no pan jump")
	_ev_touch(0, p, false)
	eq(taps.size(), 0, "the first finger lifting after a two-finger touch is not a tap")
	eq(empties[0], 0, "and not an empty tap")

func test_11_tiny_pinch_distance_cannot_explode_zoom() -> void:
	await _boot()
	var p := _land_point()
	var z := cs.mapview.zoom
	_ev_touch(0, p, true)
	_ev_touch(1, p + Vector2(3, 0), true)
	_ev_drag(1, p + Vector2(300, 0))
	ok(cs.mapview.zoom <= z * GestureLayer.PINCH_STEP_MAX + 0.001, "one event zooms by at most PINCH_STEP_MAX")
	_ev_touch(0, p, false)
	_ev_touch(1, p, false)

func test_12_cancel_aborts_without_tap_or_phantom_finger() -> void:
	await _boot()
	var p := _land_point()
	_ev_touch(0, p, true)
	_ev_touch(0, p, false, true)
	eq(taps.size(), 0, "a cancelled touch is not a tap")
	eq(g.touches.size(), 0, "layer holds no finger")
	eq(TapGuard.fingers_down(), 0, "TapGuard holds no finger")
	# and the layer is immediately usable again
	_ev_touch(0, p, true)
	_ev_touch(0, p, false)
	eq(taps.size(), 1, "next tap works after a cancel")

func test_13_cancel_during_pinch_leaves_a_clean_state() -> void:
	await _boot()
	var m := _land_point()
	_ev_touch(0, m + Vector2(-40, 0), true)
	_ev_touch(1, m + Vector2(40, 0), true)
	_ev_touch(1, m + Vector2(40, 0), false, true)
	_ev_touch(0, m + Vector2(-40, 0), false, true)
	ok(g.touches.is_empty() and not g.pinching, "no touches and not pinching")
	_ev_touch(0, m, true)
	_ev_touch(0, m, false)
	eq(taps.size(), 1, "tap works afterwards")

func test_14_finger_held_on_ui_makes_a_map_finger_foreign() -> void:
	await _boot()
	var p := _land_point()
	# finger 5 lands on UI (TapGuard sees it, the layer does not)
	var e := InputEventScreenTouch.new()
	e.index = 5
	e.pressed = true
	e.position = Vector2(10, 10)
	TapGuard._inst._input(e)
	_ev_touch(0, p, true)
	_ev_touch(0, p, false)
	eq(taps.size(), 0, "a map touch while another finger is held on UI is not a map tap")
	eq(g.touches.size(), 0, "and the layer does not track it")

func test_15_touch_starting_on_ui_does_not_reach_the_map() -> void:
	await _boot()
	cs.close_sheets()
	await tree.process_frame
	var c0 := cs.mapview.center
	var b: Control = cs.end_btn
	var r := b.get_global_rect()
	var pos := r.get_center()
	var k := Vector2(tree.root.size) / tree.root.get_visible_rect().size
	var down := InputEventScreenTouch.new()
	down.index = 0
	down.pressed = true
	down.position = pos * k
	Input.parse_input_event(down)
	await tree.process_frame
	for i in 5:
		var d := InputEventScreenDrag.new()
		d.index = 0
		d.position = (pos + Vector2(40 * (i + 1), -10 * (i + 1))) * k
		d.relative = Vector2(40, -10) * k
		Input.parse_input_event(d)
		await tree.process_frame
	var up := InputEventScreenTouch.new()
	up.index = 0
	up.pressed = false
	up.position = (pos + Vector2(200, -50)) * k
	Input.parse_input_event(up)
	await tree.process_frame
	await tree.process_frame
	eq(cs.mapview.center, c0, "a drag that starts on the end-turn button does not pan the map")
	eq(taps.size(), 0, "nor does it tap a province")
	TapGuard._fingers.clear()

func test_16_buttons_ignore_a_swipe_across_them() -> void:
	await _boot()
	var presses := [0]
	var host := Control.new()
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cs.overlay_layer.add_child(host)
	var btn := UI.button("Swipe", func() -> void: presses[0] += 1)
	btn.position = Vector2(500, 300)
	btn.size = Vector2(200, 60)
	host.add_child(btn)
	await tree.process_frame
	var rec := btn.get_meta(TapGuard.META_REC) as TapRecognizer
	ok(rec != null, "TapGuard hooked the button")
	var press := InputEventScreenTouch.new()
	press.pressed = true
	press.position = Vector2(20, 30)
	btn.gui_input.emit(press)
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(150, 30)
	btn.gui_input.emit(drag)
	ok(rec.moved, "a drag beyond the slop marks the press as moved")
	ok(not rec.active, "and ends the recognition")
	host.queue_free()

func test_17_scroll_list_drags_even_from_a_button() -> void:
	await _boot()
	var box := VBoxContainer.new()
	var btns: Array = []
	for i in 30:
		var b := Button.new()
		b.text = "Row %d" % i
		b.custom_minimum_size = Vector2(0, 52)
		box.add_child(b)
		btns.append(b)
	var sc := TouchScroll.new()
	sc.custom_minimum_size = Vector2(300, 240)
	sc.add_child(box)
	cs.overlay_layer.add_child(sc)
	await tree.process_frame
	await tree.process_frame
	for b: Button in btns:
		ok(b.mouse_filter != Control.MOUSE_FILTER_STOP, "button inside a TouchScroll passes drags on")
		break
	var late := Button.new()
	late.text = "late"
	box.add_child(late)
	await tree.process_frame
	ok(late.mouse_filter != Control.MOUSE_FILTER_STOP, "buttons added later are adopted too")
	eq(sc.scroll_deadzone, TouchScroll.deadzone(), "scroll deadzone follows the density-aware tap slop")
	ok(sc.scroll_deadzone >= 8, "scroll deadzone is not hair-trigger")
	var slider := HSlider.new()
	box.add_child(slider)
	await tree.process_frame
	eq(slider.mouse_filter, Control.MOUSE_FILTER_STOP, "sliders keep their drag")
	sc.queue_free()

func test_18_back_button_closes_the_topmost_modal_first() -> void:
	await _boot()
	cs.close_sheets()
	cs.province_panel.dismiss()
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	await tree.process_frame
	cs.open_sheet("military")
	await tree.process_frame
	Game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tree.process_frame
	eq(cs.open_sheet_name, "", "back closes the open sheet")
	Game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tree.process_frame
	await tree.process_frame
	eq(cs.overlay_layer.get_child_count(), 1, "back with nothing open shows the pause menu")
	Game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tree.process_frame
	await tree.process_frame
	eq(cs.overlay_layer.get_child_count(), 0, "back dismisses the pause menu")
	var req := {"id": "g_test", "from": "ENG", "to": Game.active_player, "action": "alliance", "params": {}, "shown": true}
	DiplomacyPrompts.show_request(cs.overlay_layer, req)
	await tree.process_frame
	Game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tree.process_frame
	eq(cs.overlay_layer.get_child_count(), 1, "back does not dismiss a proposal that needs an answer")
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	await tree.process_frame

func test_19_new_second_finger_far_away_does_not_zoom_jump() -> void:
	await _boot()
	var m := _land_point()
	_ev_touch(0, m + Vector2(-40, 0), true)
	_ev_touch(1, m + Vector2(40, 0), true)
	_ev_touch(1, m + Vector2(40, 0), false)
	var z := cs.mapview.zoom
	var c := cs.mapview.center
	_ev_touch(1, m + Vector2(440, 0), true)
	_ev_drag(1, m + Vector2(441, 0))
	near(cs.mapview.zoom, z, 0.02, "a re-landed finger restarts the pinch baseline instead of zooming by the old spread ratio")
	ok(cs.mapview.center.distance_to(c) < 10.0, "and does not pan the map")
	_ev_touch(1, m + Vector2(441, 0), false)
	_ev_touch(0, m + Vector2(-40, 0), false)

func test_20_back_unwinds_stack_selector_preview_and_selection() -> void:
	await _boot()
	cs.close_sheets()
	cs.province_panel.dismiss()
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	var me := Game.active_player
	var home := ""
	var next := ""
	for pid in Game.state["provinces"]:
		if Game.state["provinces"][pid]["owner"] != me or not GS.armies_at(Game.state, str(pid)).is_empty():
			continue
		for nb in Defs.neighbors(str(pid)):
			if Game.state["provinces"][nb]["owner"] == me:
				home = str(pid)
				next = str(nb)
				break
		if home != "":
			break
	var uid := ""
	for u in Defs.units:
		if not bool(Defs.units[u]["naval"]):
			uid = str(u)
			break
	var aid := MilitarySystem.create_army(Game.state, me, home, {uid: 3})
	GS.armies_dirty(Game.state)
	cs._refresh_all()
	cs.select_army(aid)
	await tree.process_frame
	cs._preview_move(aid, next)
	StackSelector.show_for(cs, TapResolver.armies_of_tokens(Game.state, me, [{"pid": home, "owner": me, "naval": false}], false))
	await tree.process_frame
	Game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tree.process_frame
	ok(not cs.ui_root.get_children().any(func(c: Node) -> bool: return c is StackSelector), "back closes the stack selector first")
	ok(cs.move_bar.visible, "the move preview is still there")
	Game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tree.process_frame
	ok(not cs.move_bar.visible, "back cancels the move preview")
	eq(Game.selected_army, aid, "the army stays selected after cancelling the preview")
	Game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tree.process_frame
	await tree.process_frame
	eq(Game.selected_army, "", "back drops the army selection")
	ok(not cs.army_panel.visible, "and the selection panel")
	eq(cs.overlay_layer.get_child_count(), 0, "without opening the pause menu")
	MilitarySystem.disband_army(Game.state, aid)
	GS.armies_dirty(Game.state)
	cs._refresh_all()
