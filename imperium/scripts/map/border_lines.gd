class_name BorderLines
extends Node2D
## Province / country / front borders as static anti-aliased LineMeshes (a few culled chunks, one draw call each) drawn with border_line.gdshader (the
## widths are shader uniforms in screen pixels, so a zoom change touches uniforms only). The mesh is built once from the shared
## border polylines; ownership changes only rewrite the per-border class texture (province / country / front).

const TEX_W := 128
const CELL := 600.0
const CLS_PROVINCE := 0
const CLS_COUNTRY := 1
const CLS_FRONT := 2
const CLS_HIDDEN := 3   ## inside one outer-world polity (regional map scope): not drawn
const CLS_FRONTIER := 4   ## theatre edge of a regional map scope: playable land next to the frozen, impassable backdrop

var view: MapView
var _mat: ShaderMaterial
var _img: Image
var _tex: ImageTexture
var n_entries := 0
var _has_front := false
var _has_country := false
var _has_frontier := false
var vertex_count := 0
var _chunk_lines: Array = []   ## per chunk: the polylines / the border entry of each (for the filtered passes)
var _chunk_ids: Array = []
var _full_chunks: Array[Node2D] = []
var _reduced: Node2D          ## country + front lines only: replaces the full chunks at far zoom on the Low tier (province lines are hidden there anyway)
var _reduced_dirty := true
var _use_reduced := false
var _classes := PackedByteArray()
var _top_sig := PackedInt32Array()
var _red_sig := PackedInt32Array()
var _top: Node2D          ## second pass above the rivers: only CLS_FRONTIER lines (see attach_frontier_pass)
var _top_mat: ShaderMaterial

func setup(v: MapView, geom: MapGeometry) -> void:
	view = v
	n_entries = geom.borders.size()
	# chunks of at most CELL x CELL world units (culling; one mesh stays far below the 65k-vertex index limit of small canvas meshes)
	var cells := {}
	var cell_ids := {}   # Vector2i -> PackedInt32Array (packed arrays are value types: they must be written back, never appended through a cast)
	for k in n_entries:
		for l in geom.borders[k]["lines"]:
			var pts: PackedVector2Array = l
			if pts.size() < 2:
				continue
			var key := Vector2i(int(floor(pts[0].x / CELL)), int(floor(pts[0].y / CELL)))
			if not cells.has(key):
				cells[key] = []
				cell_ids[key] = PackedInt32Array()
			(cells[key] as Array).append(pts)
			var ids: PackedInt32Array = cell_ids[key]
			ids.append(k)
			cell_ids[key] = ids
	for key in cells:
		var mesh := LineMesh.build(cells[key], cell_ids[key])
		vertex_count += mesh.surface_get_array_len(0)
		var chunk := Node2D.new()
		chunk.set_script(preload("res://scripts/map/mesh_chunk.gd"))
		chunk.mesh = mesh
		chunk.use_parent_material = true
		add_child(chunk)
		_full_chunks.append(chunk)
		_chunk_lines.append(cells[key])
		_chunk_ids.append(cell_ids[key])
	_reduced = Node2D.new()
	_reduced.use_parent_material = true
	_reduced.visible = false
	for i in _chunk_lines.size():
		var rc := Node2D.new()
		rc.set_script(preload("res://scripts/map/mesh_chunk.gd"))
		rc.mesh = ArrayMesh.new()
		rc.use_parent_material = true
		_reduced.add_child(rc)
	add_child(_reduced)
	var rows := maxi(1, int(ceil(float(n_entries) / TEX_W)))
	_img = Image.create(TEX_W, rows, false, Image.FORMAT_R8)
	_tex = ImageTexture.create_from_image(_img)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://assets/shaders/border_line.gdshader")
	_sp("cls_tex", _tex)
	material = _mat   # shared by the chunk children (canvas items inherit the parent's material)
	apply_colors()
	apply_quality()
	update_zoom(view.zoom)

## The theatre-edge (frontier) line is drawn again on top of `parent`'s children added so far (the map adds this after the rivers): rivers follow
## province borders, so with the river layer above the borders a blue river line hid the amber frontier line wherever the two coincide.
## The base pass then skips frontier entries and this pass draws nothing else (its meshes hold the frontier entries only, see set_classes).
func attach_frontier_pass(parent: Node2D) -> void:
	_top_mat = _mat.duplicate() as ShaderMaterial
	_top_mat.set_shader_parameter("frontier_mode", 2.0)
	_mat.set_shader_parameter("frontier_mode", 1.0)
	_top = Node2D.new()
	_top.material = _top_mat
	for i in _chunk_lines.size():
		var chunk := Node2D.new()
		chunk.set_script(preload("res://scripts/map/mesh_chunk.gd"))
		chunk.mesh = ArrayMesh.new()
		chunk.use_parent_material = true
		_top.add_child(chunk)
	_top.visible = false
	parent.add_child(_top)

## The frontier pass node (null before attach_frontier_pass).
func frontier_pass() -> Node2D:
	return _top

## Sets a shader parameter on the base pass and on the frontier pass.
func _sp(param: String, value: Variant) -> void:
	_mat.set_shader_parameter(param, value)
	if _top_mat != null:
		_top_mat.set_shader_parameter(param, value)

## classes: one byte per border entry (CLS_*). Rewrites only the lookup texture.
func set_classes(classes: PackedByteArray) -> void:
	if _img == null:
		return
	var data := PackedByteArray()
	data.resize(TEX_W * _img.get_height())
	for i in mini(classes.size(), data.size()):
		data[i] = classes[i]
	_img.set_data(TEX_W, _img.get_height(), false, Image.FORMAT_R8, data)
	_tex.update(_img)
	_has_front = classes.count(CLS_FRONT) > 0
	_has_country = classes.count(CLS_COUNTRY) > 0
	_has_frontier = classes.count(CLS_FRONTIER) > 0
	_classes = classes
	if _top != null:
		_top.visible = _has_frontier
		var sig := _entries_of([CLS_FRONTIER])
		if sig != _top_sig:
			_top_sig = sig
			_fill_chunks(_top, [CLS_FRONTIER])
	var rsig := _entries_of([CLS_COUNTRY, CLS_FRONT])
	if rsig != _red_sig:
		_red_sig = rsig
		_reduced_dirty = true
	update_zoom(view.zoom)

## Far zoom on the Low tier: draw only the country / front lines (a small fraction of the line triangles) instead of every border.
func _set_reduced(on: bool) -> void:
	if on and _reduced_dirty:
		_reduced_dirty = false
		_fill_chunks(_reduced, [CLS_COUNTRY, CLS_FRONT])
	if on != _use_reduced or _reduced.visible != on:
		_use_reduced = on
		_reduced.visible = on
		for c in _full_chunks:
			c.visible = not on

## Border entry ids whose class is in `wanted` (a change signature: the filtered meshes are rebuilt only when it changes).
func _entries_of(wanted: Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	for i in _classes.size():
		if int(_classes[i]) in wanted:
			out.append(i)
	return out

## Rebuilds the chunk meshes of `group` with only the border entries whose class is in `wanted`.
func _fill_chunks(group: Node2D, wanted: Array) -> void:
	for c in _chunk_lines.size():
		var src: Array = _chunk_lines[c]
		var sids: PackedInt32Array = _chunk_ids[c]
		var lines: Array = []
		var ids := PackedInt32Array()
		for i in src.size():
			var id := sids[i]
			if id < _classes.size() and int(_classes[id]) in wanted:
				lines.append(src[i])
				ids.append(id)
		var node: Node2D = group.get_child(c)
		node.mesh = LineMesh.build(lines, ids)
		node.visible = not lines.is_empty()
		node.queue_redraw()

func apply_colors() -> void:
	if _mat == null:
		return
	var bc: Dictionary = view.border_colors
	_sp("country_col", bc["country"])
	_sp("front_col", bc["front"])

func apply_quality() -> void:
	if _mat != null:
		_sp("feather", 1.0 if PerfProfile.border_aa() else 0.0)

## Zoom dependent look: the province line fades in with the zoom; the low tier hides it in the world view.
func update_zoom(z: float) -> void:
	if _mat == null:
		return
	z = maxf(z, 0.05)
	var pc: Color = view.border_colors["province"]
	var prov_alpha := clampf(0.18 + 0.12 * log(z / 0.45) / log(2.0), 0.18, 0.7)
	_sp("prov_col", Color(pc.r, pc.g, pc.b, prov_alpha))
	var hide_prov := PerfProfile.tier() == PerfProfile.LOW and z < 1.0
	_sp("prov_visible", 0.0 if hide_prov else 1.0)
	_set_reduced(hide_prov)
	_sp("px_to_world", 1.0 / z)
	var widest := 0.45
	if _has_country:
		widest = 2.3
	if _has_frontier:
		widest = 3.0
	if _has_front:
		widest = 3.5
	_sp("max_half", widest)
