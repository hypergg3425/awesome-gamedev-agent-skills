class_name TapGuard
extends Node
## Global touch hygiene, installed once by `Layout.install`.
## * Every BaseButton (buttons, toggles, option buttons, tabs, check boxes) fires on release only if the finger stayed
##   within the tap slop: a drag that starts on a button and ends on it (toolbar swipe, tab strip swipe) no longer
##   presses it. Godot already ignores a release outside the button and ScrollContainers cancel the press after their
##   deadzone; this closes the remaining gap for buttons outside a scroll container.
## * Tracks which fingers are down, so the map gesture layer can ignore a finger that lands while another finger is
##   still held on a UI control (that is not a map tap).

const META_REC := "_tap_rec"

static var _inst: TapGuard
static var _fingers: Dictionary = {}

## Number of fingers currently touching the screen (real touches and the touch emulated from the mouse).
static func fingers_down() -> int:
	return _fingers.size()

static func install(tree: SceneTree) -> void:
	if _inst != null and is_instance_valid(_inst):
		return
	_inst = TapGuard.new()
	_inst.name = "TapGuard"
	_inst.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(_inst)
	tree.node_added.connect(_inst._on_node_added)
	for n in tree.root.find_children("*", "BaseButton", true, false):
		_inst._hook(n as BaseButton)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and not st.canceled:
			_fingers[st.index] = true
		else:
			_fingers.erase(st.index)

func _notification(what: int) -> void:
	# a release that never arrives (focus lost, app backgrounded) must not leave a phantom finger that blocks map taps
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_fingers.clear()

func _on_node_added(n: Node) -> void:
	if n is BaseButton:
		_hook(n as BaseButton)

func _hook(b: BaseButton) -> void:
	if b.has_meta(META_REC):
		return
	b.set_meta(META_REC, TapRecognizer.new())
	b.gui_input.connect(_on_button_input.bind(b))

func _on_button_input(event: InputEvent, b: BaseButton) -> void:
	var rec := b.get_meta(META_REC) as TapRecognizer
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and not st.canceled:
			rec.begin(st.position)
		else:
			rec.active = false
	elif event is InputEventScreenDrag:
		_track(rec, b, (event as InputEventScreenDrag).position)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				rec.begin(mb.position)
			else:
				rec.active = false
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_track(rec, b, mm.position)

## Positions are local to the button (it does not move while pressed; a scrolling parent cancels the press itself).
func _track(rec: TapRecognizer, b: BaseButton, pos: Vector2) -> void:
	if rec.active and rec.move(pos) and not b.disabled:
		# cancel the pending press: disabling clears the button's press state, the release then does nothing
		b.disabled = true
		b.disabled = false
		rec.active = false
