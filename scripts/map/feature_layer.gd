extends Node2D
## Rivers and mountain passes (Defs.features) in world space. A river is drawn along the longest shared border of the two
## provinces it separates (the data only says which pair of provinces a named river runs between: approximate). Passes are
## small saddle markers at the middle of the border of their pair. Widths are screen-pixel based; visibility follows MapZoom.

var view: MapView
var rivers: Array = []     # [{pts: PackedVector2Array, width: int, name: String}]
var passes: Array = []     # [{pos: Vector2, name: String}]
const RIVER_COL := Color(0.30, 0.55, 0.82)
var _river_nodes: Array[Node] = []

func build(geom: MapGeometry) -> void:
	rivers.clear()
	passes.clear()
	var pair_line := {}
	for b in geom.borders:
		var key := Util.pair_key(str(Defs.province_ids[int(b["a"])]), str(Defs.province_ids[int(b["b"])]))
		pair_line[key] = MapLines.longest(b["lines"])
	for r in Defs.features.get("rivers", []):
		var arr: Array = r
		var key := Util.pair_key(str(arr[0]), str(arr[1]))
		if not pair_line.has(key) or (pair_line[key] as PackedVector2Array).size() < 2:
			continue
		var meta: Dictionary = arr[2] if arr.size() > 2 and arr[2] is Dictionary else {}
		rivers.append({"pts": MapLines.chaikin(MapLines.chaikin(pair_line[key])), "width": clampi(int(meta.get("width", 1)), 1, 3), "name": str(meta.get("name", ""))})
	for p in Defs.features.get("passes", []):
		var arr2: Array = p
		var key2 := Util.pair_key(str(arr2[0]), str(arr2[1]))
		if not pair_line.has(key2) or (pair_line[key2] as PackedVector2Array).size() < 2:
			continue
		var meta2: Dictionary = arr2[2] if arr2.size() > 2 and arr2[2] is Dictionary else {}
		passes.append({"pos": MapLines.midpoint(pair_line[key2]), "name": str(meta2.get("name", ""))})
	if view != null:
		_build_river_meshes()
	queue_redraw()

## Rivers of one width class form one LineMesh drawn twice (dark halo, river colour) instead of two polyline draws per river.
func _build_river_meshes() -> void:
	for n in _river_nodes:
		n.queue_free()
	_river_nodes.clear()
	var sh: Shader = load("res://assets/shaders/line.gdshader")
	for w in [1, 2, 3]:
		var lines: Array = []
		for r in rivers:
			if int(r["width"]) == w:
				lines.append(r["pts"])
		if lines.is_empty():
			continue
		var mesh := LineMesh.build(lines)
		var px := 0.9 + 0.8 * float(w)
		for pass_i in 2:
			var mi := MeshInstance2D.new()
			mi.mesh = mesh
			var mat := ShaderMaterial.new()
			mat.shader = sh
			mat.set_shader_parameter("half_px", (px + 1.6) * 0.5 if pass_i == 0 else px * 0.5)
			mat.set_shader_parameter("col", Color(0.04, 0.12, 0.22, 0.35) if pass_i == 0 else RIVER_COL)
			mat.set_shader_parameter("px_to_world", 1.0 / maxf(view.zoom, 0.05))
			mi.material = mat
			mi.set_meta("width", w)
			add_child(mi)
			_river_nodes.append(mi)
	refresh_zoom()

## Zoom-dependent visibility and line widths of the river meshes (uniform updates only, no redraw).
func refresh_zoom() -> void:
	var z := maxf(view.zoom, 0.05)
	for n in _river_nodes:
		var mi := n as MeshInstance2D
		mi.visible = PerfProfile.rivers_drawn() and MapZoom.show_rivers(z, int(mi.get_meta("width")))
		(mi.material as ShaderMaterial).set_shader_parameter("px_to_world", 1.0 / z)

func _draw() -> void:
	if view == null:
		return
	var z := maxf(view.zoom, 0.05)
	if MapZoom.show_passes(z):
		for p in passes:
			var c: Vector2 = p["pos"]
			var s := 6.0 / z
			var pts := PackedVector2Array([c + Vector2(-s, s * 0.6), c + Vector2(0, -s), c + Vector2(s, s * 0.6)])
			draw_colored_polygon(pts, Color(0.96, 0.9, 0.7, 0.95))
			pts.append(pts[0])
			draw_polyline(pts, Color(0.12, 0.08, 0.05, 0.95), 1.6 / z, true)
			draw_line(c + Vector2(-s * 0.6, s * 0.6), c + Vector2(s * 0.6, s * 0.6), Color(0.12, 0.08, 0.05, 0.95), 2.2 / z)
