class_name DebugOverlay
extends CanvasLayer
## On-screen performance read-out (Settings > Developer). Ignores input, sits above everything, never shown unless the setting is on.

var _label: Label

func _init() -> void:
	layer = 120
	name = "DebugOverlay"

func _ready() -> void:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.5)
	sb.set_content_margin_all(3)
	sb.set_corner_radius_all(3)
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2(4, 4)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override("font_size", 11)
	_label.add_theme_color_override("font_color", Color(0.75, 1.0, 0.75))
	panel.add_child(_label)
	add_child(panel)
	set_text(Diag.overlay_lines())

func set_text(lines: PackedStringArray) -> void:
	if _label != null:
		_label.text = "\n".join(lines)
