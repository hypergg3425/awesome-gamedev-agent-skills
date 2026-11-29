class_name UnitArt
extends RefCounted
## Gilt roundel illustration for a unit id (12 groups, data/unit_art.json, assets/illustrations/units/).

static var _group_of: Dictionary = {}

static func group_of(unit_id: String) -> String:
	if _group_of.is_empty():
		var f := FileAccess.open("res://data/unit_art.json", FileAccess.READ)
		if f != null:
			var d: Variant = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				for g in (d as Dictionary).get("groups", {}):
					for u in d["groups"][g]:
						_group_of[str(u)] = str(g)
	return str(_group_of.get(unit_id, ""))

static func texture(unit_id: String) -> Texture2D:
	var g := group_of(unit_id)
	if g == "":
		return null
	return load("res://assets/illustrations/units/unit_%s.png" % g) as Texture2D

static func rect(unit_id: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = texture(unit_id)
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
