class_name PortraitView
extends Control
## Procedural ruler portrait (see PortraitPaint). Keyed by ruler name + dynasty + culture so it is stable across saves.

var _tex: Texture2D

static func make(ruler: Dictionary, country: Dictionary, size_v: Vector2 = Vector2(72, 90)) -> PortraitView:
	var p := PortraitView.new()
	p.custom_minimum_size = size_v
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var key := "%s|%s" % [str(ruler.get("name", "")), str(country.get("dynasty", ""))]
	p._tex = PortraitPaint.texture(key, str(country.get("culture", "")), str(country.get("gov", "")), int(float(ruler.get("age", 40))), bool(ruler.get("female", false)), 96, 120)
	return p

func _draw() -> void:
	if _tex != null:
		draw_texture_rect(_tex, Rect2(Vector2.ZERO, size), false)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#c9a24a"), false, 2.0)
