class_name TouchScroll
extends ScrollContainer
## ScrollContainer that scrolls by finger drag even when the drag starts on a Button or a panel inside it.
## Godot only forwards touch drags to the scroll container when every control under the finger has mouse_filter PASS;
## the default STOP of buttons and panels swallows them. This subclass switches STOP -> PASS for its whole content (also
## for nodes added later). A tap still presses the button: the engine cancels the press once the drag exceeds
## `scroll_deadzone` (see `deadzone()`). Sliders and text inputs keep STOP because they need the drag themselves.

## Drag distance (virtual px) before a finger drag becomes a scroll: the tap slop, i.e. a physical 10 dp, so a scroll and a tap agree on the density of every screen.
static func deadzone() -> int:
	return roundi(TapRecognizer.slop_px())

func _init() -> void:
	scroll_deadzone = TouchScroll.deadzone()
	child_entered_tree.connect(_adopt)

func _ready() -> void:
	for ch in get_children():
		_adopt(ch)

func _adopt(n: Node) -> void:
	if n is Control:
		var c := n as Control
		if c.mouse_filter == Control.MOUSE_FILTER_STOP and not _needs_drag(c):
			c.mouse_filter = Control.MOUSE_FILTER_PASS
	if not n.child_entered_tree.is_connected(_adopt):
		n.child_entered_tree.connect(_adopt)
	for ch in n.get_children():
		_adopt(ch)

static func _needs_drag(c: Control) -> bool:
	return c is Slider or c is LineEdit or c is TextEdit or c is ItemList or c is Tree or c is SpinBox or c is ScrollBar
