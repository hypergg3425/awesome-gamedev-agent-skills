class_name GestureLayer
extends Control
## Touch/mouse input for the world map: one-finger pan with inertia, two-finger pinch + drag, tap to select, long-press
## for a contextual popup, mouse wheel / trackpad zoom. It sits directly above the MapView (below all UI chrome) so
## controls consume their own touches first and the map never reacts to a press that started on a button or panel.
## MapView's own handler is switched off (`interaction_enabled = false`); this layer drives the camera through its public
## API and publishes its own signals.

signal province_tapped(pid: String)
signal empty_tapped()
signal long_pressed(kind: String, pid: String, screen_pos: Vector2)
signal gesture_started()

const LONG_PRESS_SEC := 0.5
const FEEDBACK_DELAY := 0.14
const PINCH_MIN_DIST := 12.0   # finger distances below this are noise (fingers touching): the zoom ratio would explode
const PINCH_STEP_MAX := 2.0    # one drag event never zooms by more than this factor (either way)

var mapview: MapView
var enabled := true
var touches: Dictionary = {}        # finger index -> screen position
var press_pos := Vector2.ZERO
var press_t := 0.0
var moved := false
var _tap := TapRecognizer.new()
var _foreign: Dictionary = {}      # finger index -> true: landed while another finger was held on UI, never a map gesture
var long_fired := false
## The army / fleet token under the last tap ({} when the tap hit a province): valid while `province_tapped` is emitted.
var tapped_token: Dictionary = {}
## All tokens within reach of the last tap, nearest first ([{t, d}]); `tapped_token` is the nearest. Valid while `province_tapped` is emitted.
var tapped_hits: Array = []
var pinching := false
var pinch_dist := 0.0
var pinch_mid := Vector2.ZERO
var _vel := Vector2.ZERO
var _ring_alpha := 0.0

static func attach(view: MapView, parent: Control) -> GestureLayer:
	var g := GestureLayer.new()
	g.mapview = view
	view.interaction_enabled = false
	parent.add_child(g)
	return g

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE

func _gui_input(event: InputEvent) -> void:
	if not enabled or mapview == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			mapview.zoom_at(_to_map(mb.position), 1.18)
			accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			mapview.zoom_at(_to_map(mb.position), 1.0 / 1.18)
			accept_event()
	elif event is InputEventMagnifyGesture:
		mapview.zoom_at(_to_map((event as InputEventMagnifyGesture).position), (event as InputEventMagnifyGesture).factor)
		accept_event()
	elif event is InputEventPanGesture:
		mapview.center += (event as InputEventPanGesture).delta * 8.0 / mapview.zoom
		mapview._apply_camera()
		accept_event()
	elif event is InputEventScreenTouch:
		_touch(event as InputEventScreenTouch)
		accept_event()
	elif event is InputEventScreenDrag:
		_drag(event as InputEventScreenDrag)
		accept_event()

## Position inside the MapView (identical to this layer's local space unless the view is offset).
func _to_map(p: Vector2) -> Vector2:
	return p - (mapview.global_position - global_position)

func _touch(st: InputEventScreenTouch) -> void:
	if st.pressed:
		# TapGuard has already counted this finger: any further finger down that this layer does not own is held on UI
		if TapGuard.fingers_down() > touches.size() + _foreign.size() + 1 and touches.is_empty():
			_foreign[st.index] = true
			return
		touches[st.index] = st.position
		if touches.size() == 1:
			_tap.begin(st.position)
			press_pos = st.position
			press_t = Time.get_ticks_msec() / 1000.0
			moved = false
			long_fired = false
			pinching = false
			_vel = Vector2.ZERO
			mapview.velocity = Vector2.ZERO
			if mapview.focus_tween:
				mapview.focus_tween.kill()
			gesture_started.emit()
		elif touches.size() == 2:
			pinching = true
			moved = true
			_tap.cancel()
			_vel = Vector2.ZERO
			_pinch_rebase()
		set_process(true)
	else:
		if _foreign.erase(st.index) or not touches.has(st.index):
			return
		var was_single := touches.size() == 1 and not pinching
		touches.erase(st.index)
		if st.canceled:
			_vel = Vector2.ZERO
			_tap.cancel()
			was_single = false
		if was_single and _tap.finish(st.position, LONG_PRESS_SEC) and not moved and not long_fired:
			tapped_hits = _hits_at(_to_map(st.position))   # a finger reliably hits a small (ghost) token ...
			tapped_token = {} if tapped_hits.is_empty() else tapped_hits[0]["t"]
			var pid := str(tapped_token.get("pid", ""))
			if pid == "":
				pid = mapview.province_id_at_screen(_to_map(st.position))   # ... otherwise the province under it
			if pid == "":
				empty_tapped.emit()
			else:
				province_tapped.emit(pid)
		elif was_single and moved:
			mapview.velocity = _vel
		if touches.size() == 1:
			press_pos = touches.values()[0]
			pinching = false
			_vel = Vector2.ZERO
		elif touches.size() >= 2:
			_pinch_rebase()   # the remaining pair (or a new pair after a finger left) restarts from its current spread
		if touches.is_empty():
			pinching = false
			_ring_alpha = 0.0
			queue_redraw()

func _drag(sd: InputEventScreenDrag) -> void:
	if not touches.has(sd.index):
		return
	if touches.size() == 1 and _tap.move(sd.position) and not moved:
		moved = true
	touches[sd.index] = sd.position
	if touches.size() >= 2:
		var ks := touches.keys()
		if sd.index != ks[0] and sd.index != ks[1]:
			return   # only the first two fingers drive the camera
		var a: Vector2 = touches[ks[0]]
		var b: Vector2 = touches[ks[1]]
		var d := a.distance_to(b)
		var mid := _to_map((a + b) * 0.5)
		var f := 1.0
		if pinch_dist >= PINCH_MIN_DIST and d >= PINCH_MIN_DIST:
			f = clampf(d / pinch_dist, 1.0 / PINCH_STEP_MAX, PINCH_STEP_MAX)
		mapview.pinch_step(pinch_mid, mid, f)
		pinch_mid = mid
		if d >= PINCH_MIN_DIST:
			pinch_dist = d
		return
	if moved:
		if _ring_alpha != 0.0:
			_ring_alpha = 0.0
			queue_redraw()
		mapview.center -= sd.relative / mapview.zoom
		_vel = _vel.lerp(sd.relative / mapview.zoom, 0.5)
		mapview._apply_camera()

## Restart the pinch baseline (spread and midpoint, in map space) from the first two fingers: no jump when a finger lands or lifts.
func _pinch_rebase() -> void:
	var ks := touches.keys()
	var a: Vector2 = touches[ks[0]]
	var b: Vector2 = touches[ks[1]]
	pinch_dist = a.distance_to(b)
	pinch_mid = _to_map((a + b) * 0.5)

func _process(_delta: float) -> void:
	if touches.size() != 1 or moved or long_fired or pinching:
		if _ring_alpha != 0.0:
			_ring_alpha = 0.0
			queue_redraw()
		if touches.is_empty():
			set_process(false)
		return
	var held := Time.get_ticks_msec() / 1000.0 - press_t
	if held >= LONG_PRESS_SEC:
		long_fired = true
		_ring_alpha = 0.0
		queue_redraw()
		var mp := _to_map(press_pos)
		var kind := "province"
		var pid := _marker_province_at(mp)
		if pid != "":
			kind = "army"
		else:
			pid = mapview.province_id_at_screen(mp)
		if pid != "":
			long_pressed.emit(kind, pid, press_pos)
		else:
			empty_tapped.emit()
	elif held >= FEEDBACK_DELAY and Anim.enabled():
		_ring_alpha = 1.0
		queue_redraw()

## Province of the army / fleet token (drawn or last-known) whose invisible touch area, `ArmyTokenPainter.tap_radius` plus the tap slop,
## contains the map position; "" when none. The drawn shield stays small, the hit area does not.
func _token_pid_at(mp: Vector2) -> String:
	return str(_token_at(mp).get("pid", ""))

## The army / fleet token itself (see `ArmyTokenPainter.hit_token`); {} when none.
func _token_at(mp: Vector2) -> Dictionary:
	var hits := _hits_at(mp)
	return {} if hits.is_empty() else hits[0]["t"]

## Every token whose touch area contains the map position, nearest first (see `ArmyTokenPainter.hit_tokens`).
func _hits_at(mp: Vector2) -> Array:
	if mapview.overlay == null:
		return []
	return ArmyTokenPainter.hit_tokens(mapview, mapview.overlay.data.get("markers", []), mp, ArmyTokenPainter.tap_radius(mapview.zoom) + TapRecognizer.slop_px())

## Army marker (screen-space shield from the map overlay) under a map position -> its province id.
func _marker_province_at(mp: Vector2) -> String:
	return _token_pid_at(mp)

## Press-and-hold progress ring (feedback that a long press is being recognised).
func _draw() -> void:
	if _ring_alpha <= 0.0 or touches.size() != 1:
		return
	var held := Time.get_ticks_msec() / 1000.0 - press_t
	var t := clampf((held - FEEDBACK_DELAY) / (LONG_PRESS_SEC - FEEDBACK_DELAY), 0.0, 1.0)
	draw_arc(press_pos, 30.0, -PI * 0.5, -PI * 0.5 + TAU * t, 32, Color(UI.GOLD_LIGHT, 0.95), 4.0, true)
	draw_arc(press_pos, 30.0, 0.0, TAU, 32, Color(0, 0, 0, 0.25), 2.0, true)
