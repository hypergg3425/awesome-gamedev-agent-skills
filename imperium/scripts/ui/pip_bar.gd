class_name PipBar
extends Control
## Level / rank pips drawn as diamonds (filled = reached, outline = open). The bundled fonts have no pip glyphs, so
## text such as "◆◇" shows as tofu on phones; this draws them instead.

var filled := 0
var total := 3
var pip := 18.0
var tint := Color("e6b85c")

static func make(filled_n: int, total_n: int, pip_px: float = 18.0, color: Color = Color("e6b85c")) -> PipBar:
	var p := PipBar.new()
	p.filled = filled_n
	p.total = total_n
	p.pip = pip_px
	p.tint = color
	p.custom_minimum_size = Vector2((pip_px + 4.0) * float(total_n), pip_px)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _draw() -> void:
	var y := size.y * 0.5
	for i in total:
		var cx := pip * 0.5 + float(i) * (pip + 4.0)
		var h := pip * 0.42
		var pts := PackedVector2Array([Vector2(cx, y - h), Vector2(cx + h, y), Vector2(cx, y + h), Vector2(cx - h, y)])
		if i < filled:
			draw_colored_polygon(pts, tint)
		else:
			pts.append(pts[0])
			draw_polyline(pts, Color(tint, 0.55), 1.6, true)
