class_name MapView
extends Control
## Interactive 2D world map: pan, pinch/wheel zoom, province hit-testing, colour layers.
## Rendering: one static ArrayMesh for all provinces; colours are fed through a data texture.

signal province_tapped(pid: String)
signal province_long_pressed(pid: String)
signal empty_tapped()
signal view_changed()

const LONG_PRESS_MS := 550
const GRID := 40.0
const COAST_CHUNK := 600.0
const PROVINCE_CELL := 450.0
const COAST_LO_STEP := 3       ## world-view coast: every n-th vertex
const COAST_LO_STEP_LOW := 6   ## the Low tier keeps fewer (the shoreline was ~45% of all triangles at the world view)

var geometry: MapGeometry
var world: Node2D
var overlay: Control
var province_mesh: Node2D   ## parent of the culled fill chunks (material = the province fill shader)
var fill_cache: FillCache
var land_mesh: MeshInstance2D
var lake_mesh: MeshInstance2D
var border_layer: Node2D
var border_lines: BorderLines
var water_layer: Node2D
var feature_layer: Node2D
var relief_layer: Node2D
var ocean_mat: ShaderMaterial
var water_line_mat: ShaderMaterial   # coast bands (LineMesh)
var coast_line_mat: ShaderMaterial    # shoreline (LineMesh)
var relief: PackedFloat32Array = PackedFloat32Array()
var color_img: Image
var color_tex: ImageTexture
var n_prov := 0
var bounds := Rect2(0, 0, 3600, 1400)
var zoom := 1.0
var center := Vector2(1800, 600)
var min_zoom := 0.3
var max_zoom := 14.0
var grid: Dictionary = {}         # Vector2i -> Array[int]
var prov_bbox: Array = []          # Rect2 per province
var prov_center: Array = []        # Vector2 per province (label point)
var prov_polys: Array = []
var interaction_enabled := true
## Regional map scope: the camera is limited to this rectangle (zero = the whole map) and outer-world provinces are flagged here.
var cam_bounds := Rect2()
var outer_mask := PackedByteArray()

# colour layers
var base_colors: PackedColorArray
var hi_colors: PackedColorArray
var _pushed_base := PackedColorArray()   ## the colours last uploaded (see _push_colors)
var _pushed_hi := PackedColorArray()

# touch state
var touches: Dictionary = {}
var press_start := Vector2.ZERO
var press_time := 0
var press_moved := false
var pinch_dist := 0.0
var pinch_mid := Vector2.ZERO
var velocity := Vector2.ZERO
## True while the camera is being dragged, pinched or coasting: the overlay then redraws at a bounded rate and skips its densest pass.
var moving := false
var _overlay_last_msec := 0
var _overlay_pending := false
const OVERLAY_MOVING_MSEC := 33
var _lp_fired := false
var focus_tween: Tween

var border_colors := {"province": Color(0.12, 0.1, 0.08, 0.35), "country": Color(0.08, 0.06, 0.05, 0.95),
	"coast": Color(0.05, 0.1, 0.16, 0.9), "front": Color(0.85, 0.15, 0.1, 0.95)}
var _last_border_zoom_tier := -99
var _shader_zoom := -1.0
var _logged_zoom := -1.0   ## last zoom written to the `?perf` console log

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE

## Build meshes from geometry. Call once.
func setup(geom: MapGeometry, meta: Dictionary) -> void:
	geometry = geom
	n_prov = geom.polys.size()
	var b: Array = meta.get("bounds", [0, 0, 3600, 1400])
	bounds = Rect2(b[0], b[1], b[2] - b[0], b[3] - b[1])
	world = Node2D.new()
	add_child(world)
	_build_ocean()
	water_layer = Node2D.new()
	water_layer.set_script(preload("res://scripts/map/water_layer.gd"))
	water_layer.view = self
	world.add_child(water_layer)
	land_mesh = _mesh_from_polys(geom.land, Color(0.30, 0.28, 0.24), -1)
	world.add_child(land_mesh)
	_build_province_mesh()
	lake_mesh = _mesh_from_polys(geom.lakes, Color(0.10, 0.22, 0.33), -1)
	world.add_child(lake_mesh)
	relief_layer = Node2D.new()
	relief_layer.set_script(preload("res://scripts/map/relief_layer.gd"))
	relief_layer.view = self
	relief_layer.visible = false
	world.add_child(relief_layer)
	border_lines = BorderLines.new()
	world.add_child(border_lines)
	border_layer = Node2D.new()
	border_layer.set_script(preload("res://scripts/map/border_layer.gd"))
	border_layer.view = self
	world.add_child(border_layer)
	_make_line_materials()
	border_lines.setup(self, geom)
	_build_coasts(geom)
	feature_layer = Node2D.new()
	feature_layer.set_script(preload("res://scripts/map/feature_layer.gd"))
	feature_layer.view = self
	world.add_child(feature_layer)
	border_lines.attach_frontier_pass(world)   # above the rivers
	overlay = Control.new()
	overlay.set_script(preload("res://scripts/map/map_overlay.gd"))
	overlay.view = self
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	_build_grid()
	feature_layer.build(geom)
	_compute_relief()
	Settings.changed.connect(_on_setting_changed)
	_apply_animation_setting()
	base_colors.resize(n_prov)
	hi_colors.resize(n_prov)
	for i in n_prov:
		base_colors[i] = Color(0.5, 0.5, 0.5)
		hi_colors[i] = Color(0, 0, 0, 0)
	_push_colors()
	_apply_debug_hide()
	fit_world()

## `?perf&hide=borders,coast,overlay,fill,land,ocean` switches single layers off (debug aid for measuring what each costs).
func _apply_debug_hide() -> void:
	for l in WebPerf.hidden_layers():
		match l:
			"borders":
				border_lines.visible = false
				if border_lines.frontier_pass() != null:
					border_lines.frontier_pass().visible = false
			"coast":
				water_layer.visible = false
				border_layer.visible = false
			"overlay":
				overlay.visible = false
			"fill":
				province_mesh.visible = false
				if fill_cache != null:
					fill_cache.visible = false
			"land":
				land_mesh.visible = false
				lake_mesh.visible = false
			"ocean":
				world.get_child(0).visible = false

static var _grain_shared: ImageTexture

## One shared, mip-mapped 256x256 seamless noise (R8): the old per-material NoiseTexture2D was generated twice on every start
## and had no mipmaps (shimmering grain when zoomed out).
static func _grain_texture() -> ImageTexture:
	if _grain_shared == null:
		var noise := FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.frequency = 0.04
		noise.fractal_octaves = 3
		var img := noise.get_seamless_image(256, 256)
		img.convert(Image.FORMAT_R8)
		img.generate_mipmaps()
		_grain_shared = ImageTexture.create_from_image(img)
	return _grain_shared

## Shader of `path` with the quality `#define` for the active performance tier prepended.
static func _variant(path: String, define: String) -> Shader:
	var base: Shader = load(path)
	if define == "":
		return base
	var sh := Shader.new()
	sh.code = "#define %s\n%s" % [define, base.code]
	return sh

func _build_ocean() -> void:
	var rect := Polygon2D.new()
	var pad := 600.0
	rect.polygon = PackedVector2Array([bounds.position - Vector2(pad, pad), Vector2(bounds.end.x + pad, bounds.position.y - pad),
		bounds.end + Vector2(pad, pad), Vector2(bounds.position.x - pad, bounds.end.y + pad)])
	var mat := ShaderMaterial.new()
	mat.shader = _variant("res://assets/shaders/ocean.gdshader", _ocean_define())
	mat.set_shader_parameter("grain", _grain_texture())
	rect.material = mat
	ocean_mat = mat
	world.add_child(rect)

func _on_setting_changed(key: String) -> void:
	if key == "animations":
		_apply_animation_setting()
	if key == "performance" or key == "animations":
		apply_quality()

func _apply_animation_setting() -> void:
	if ocean_mat:
		ocean_mat.set_shader_parameter("animate", 1.0 if bool(Settings.get_value("animations")) else 0.0)

func _make_line_materials() -> void:
	var sh: Shader = load("res://assets/shaders/line.gdshader")
	water_line_mat = ShaderMaterial.new()
	water_line_mat.shader = sh
	water_line_mat.set_shader_parameter("half_px", 11.0)
	water_line_mat.set_shader_parameter("feather", 0.0)
	coast_line_mat = ShaderMaterial.new()
	coast_line_mat.shader = sh
	coast_line_mat.set_shader_parameter("half_px", 0.65)
	coast_line_mat.set_shader_parameter("col", border_colors["coast"])
	apply_quality()

## Applies the performance tier to the map layers (called on setup and when Settings "performance" changes).
static func _relief_define() -> String:
	match PerfProfile.relief_level():
		PerfProfile.RELIEF_FULL:
			return ""
		PerfProfile.RELIEF_LITE:
			return "RELIEF_LITE"
	return "RELIEF_FLAT"

static func _ocean_define() -> String:
	if PerfProfile.ocean_animated():
		return "OCEAN_ANIM"
	return "" if PerfProfile.tier() != PerfProfile.LOW else "OCEAN_FLAT"

func apply_quality() -> void:
	if ocean_mat and province_mesh:
		ocean_mat.shader = _variant("res://assets/shaders/ocean.gdshader", _ocean_define())
		(province_mesh.material as ShaderMaterial).shader = _variant("res://assets/shaders/province_fill.gdshader", _relief_define())
	var bands := PerfProfile.coast_bands()
	water_line_mat.set_shader_parameter("inner_px", 5.5 if bands >= 2 else 0.0)
	water_line_mat.set_shader_parameter("inner_alpha", 0.1033)
	water_line_mat.set_shader_parameter("col", Color(0.38, 0.62, 0.72, 0.045))
	coast_line_mat.set_shader_parameter("feather", 1.0 if PerfProfile.border_aa() else 0.0)
	if border_lines:
		border_lines.apply_quality()
		border_lines.update_zoom(zoom)
	if water_layer:
		water_layer.redraw_chunks()
	if feature_layer:
		feature_layer.refresh_zoom()

## Coast polylines of every province grouped in chunks (culling): full detail for zoom >= 1, a decimated and smoothed
## (Chaikin) copy for the world view. Water bands go under the land, the shoreline over the provinces.
func _build_coasts(geom: MapGeometry) -> void:
	var lo_step := COAST_LO_STEP_LOW if PerfProfile.tier() == PerfProfile.LOW else COAST_LO_STEP
	var chunks := {}
	for lines in geom.coasts:
		for l in lines:
			var v: PackedVector2Array = l
			if v.size() < 2:
				continue
			var key := Vector2i(int(floor(v[0].x / COAST_CHUNK)), int(floor(v[0].y / COAST_CHUNK)))
			if not chunks.has(key):
				chunks[key] = {"hi": [], "lo": []}
			(chunks[key]["hi"] as Array).append(v)
			(chunks[key]["lo"] as Array).append(MapLines.chaikin(MapLines.decimate(v, lo_step)))
	water_layer.add_chunks(chunks)
	border_layer.add_coast_outline(chunks)

## Relief amplitude per province for the hillshade (0 flat .. 1 alpine), from terrain and mountain cover.
func _compute_relief() -> void:
	relief.resize(n_prov)
	var by_terrain := {"mountains": 0.9, "hills": 0.55, "arctic": 0.3, "forest": 0.2, "jungle": 0.2, "desert": 0.18, "marsh": 0.06}
	for i in n_prov:
		var pd: Dictionary = Defs.provinces[Defs.province_ids[i]]
		relief[i] = clampf(float(by_terrain.get(pd["terrain"], 0.1)) + 0.5 * float(pd.get("mountain_cover", 0.0)), 0.05, 1.0)

func _mesh_from_polys(polys: Array, col: Color, uv_index: int) -> MeshInstance2D:
	var verts := PackedVector2Array()
	var idx := PackedInt32Array()
	for p in polys:
		var base := verts.size()
		verts.append_array(p["v"])
		for t in (p["i"] as PackedInt32Array):
			idx.append(base + t)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_INDEX] = idx
	var cols := PackedColorArray()
	cols.resize(verts.size())
	cols.fill(col)
	arr[Mesh.ARRAY_COLOR] = cols
	var mesh := ArrayMesh.new()
	if verts.size() > 0:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance2D.new()
	mi.mesh = mesh
	return mi

## The province fill is split into culled chunks (one MeshChunk per PROVINCE_CELL square, the shared material is inherited): only the chunks
## in view are drawn, so zoomed in the GPU sees a fraction of the ~100k fill triangles. On the flat (Low) tier the FillCache replaces the
## chunks at far zoom.
func _build_province_mesh() -> void:
	var cells := {}
	var chunk_meshes: Array[ArrayMesh] = []
	for pi in n_prov:
		var u := Vector2((pi + 0.5) / float(n_prov), 0.5)
		for p in geometry.polys[pi]:
			var v: PackedVector2Array = p["v"]
			if v.is_empty():
				continue
			var lo := v[0]
			var hi := v[0]
			for q in v:
				lo = lo.min(q)
				hi = hi.max(q)
			var mid := (lo + hi) * 0.5
			var key := Vector2i(int(floor(mid.x / PROVINCE_CELL)), int(floor(mid.y / PROVINCE_CELL)))
			if not cells.has(key):
				cells[key] = {"v": PackedVector2Array(), "uv": PackedVector2Array(), "i": PackedInt32Array()}
			var c: Dictionary = cells[key]
			var verts: PackedVector2Array = c["v"]
			var uvs: PackedVector2Array = c["uv"]
			var idx: PackedInt32Array = c["i"]
			var base := verts.size()
			verts.append_array(v)
			var uv_run := PackedVector2Array()
			uv_run.resize(v.size())
			uv_run.fill(u)
			uvs.append_array(uv_run)
			for t in (p["i"] as PackedInt32Array):
				idx.append(base + t)
			c["v"] = verts
			c["uv"] = uvs
			c["i"] = idx
	province_mesh = Node2D.new()
	for key in cells:
		var c: Dictionary = cells[key]
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = c["v"]
		arr[Mesh.ARRAY_TEX_UV] = c["uv"]
		arr[Mesh.ARRAY_INDEX] = c["i"]
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		chunk_meshes.append(mesh)
		var chunk := Node2D.new()
		chunk.set_script(preload("res://scripts/map/mesh_chunk.gd"))
		chunk.mesh = mesh
		chunk.use_parent_material = true
		province_mesh.add_child(chunk)
	color_img = Image.create(n_prov, 3, false, Image.FORMAT_RGBA8)
	color_tex = ImageTexture.create_from_image(color_img)
	var mat := ShaderMaterial.new()
	mat.shader = _variant("res://assets/shaders/province_fill.gdshader", _relief_define())
	mat.set_shader_parameter("colors", color_tex)
	mat.set_shader_parameter("grain", _grain_texture())
	province_mesh.material = mat
	world.add_child(province_mesh)
	if PerfProfile.relief_level() == PerfProfile.RELIEF_FLAT:
		fill_cache = FillCache.new()
		fill_cache.setup(chunk_meshes, mat, bounds)
		world.add_child(fill_cache)

func _build_grid() -> void:
	prov_bbox.resize(n_prov)
	prov_center.resize(n_prov)
	prov_polys.resize(n_prov)
	for pi in n_prov:
		var r := Rect2()
		var first := true
		var plist: Array = []
		for p in geometry.polys[pi]:
			var v: PackedVector2Array = p["v"]
			var pr := Rect2(v[0], Vector2.ZERO)
			for q in v:
				pr = pr.expand(q)
			r = pr if first else r.merge(pr)
			first = false
			plist.append({"v": v, "r": pr})
		prov_bbox[pi] = r
		prov_polys[pi] = plist
		prov_center[pi] = r.get_center()
		for pp in plist:
			var rr: Rect2 = pp["r"]
			var x0 := int(floor(rr.position.x / GRID))
			var x1 := int(floor(rr.end.x / GRID))
			var y0 := int(floor(rr.position.y / GRID))
			var y1 := int(floor(rr.end.y / GRID))
			for gx in range(x0, x1 + 1):
				for gy in range(y0, y1 + 1):
					var key := Vector2i(gx, gy)
					if not grid.has(key):
						grid[key] = []
					if not (grid[key] as Array).has(pi):
						(grid[key] as Array).append(pi)

func set_label_points(points: Array) -> void:
	for i in mini(points.size(), n_prov):
		prov_center[i] = points[i]

## --- colours ---------------------------------------------------------------------------------
func set_base_color(i: int, c: Color) -> void:
	base_colors[i] = c

func set_hi_color(i: int, c: Color) -> void:
	hi_colors[i] = c

func clear_highlights() -> void:
	hi_colors.fill(Color(0, 0, 0, 0))

func _push_colors() -> void:
	if base_colors == _pushed_base and hi_colors == _pushed_hi:
		return   # a refresh that changed no colour: no texture upload, no fill-cache re-render, no redraw
	_pushed_base = base_colors.duplicate()
	_pushed_hi = hi_colors.duplicate()
	for i in n_prov:
		var b := base_colors[i]
		color_img.set_pixel(i, 0, Color(b.r, b.g, b.b, 1.0))
		color_img.set_pixel(i, 1, hi_colors[i])
		color_img.set_pixel(i, 2, Color(relief[i], 0.0, 0.0, 1.0))
	color_tex.update(color_img)
	if fill_cache != null:
		fill_cache.invalidate()

func push_colors() -> void:
	_push_colors()

## --- borders ---------------------------------------------------------------------------------
## classes: BorderLines.CLS_* per border entry (see MapBorders.classify).
## Far-zoom fill cache on / off for the current zoom (flat relief only); the live chunks are hidden while the cache serves.
func _update_fill_cache() -> void:
	WebPerf.map_zoom = zoom
	if WebPerf.is_web() and not is_equal_approx(_logged_zoom, zoom):
		_logged_zoom = zoom
		WebPerf.log_mark("zoom_%.2f cache=%s" % [zoom, str(fill_cache != null and zoom < FillCache.ZOOM_BELOW)])
	if fill_cache != null and fill_cache.set_active(zoom < FillCache.ZOOM_BELOW and PerfProfile.relief_level() == PerfProfile.RELIEF_FLAT):
		province_mesh.visible = not fill_cache.is_active()

func set_border_classes(classes: PackedByteArray) -> void:
	border_lines.set_classes(classes)

## --- camera ----------------------------------------------------------------------------------
## Limits pan / zoom-out to the theatre of a regional map scope (plus a margin of backdrop); an empty rect restores the whole map.
func set_scope(theatre: Rect2, outer: PackedByteArray) -> void:
	cam_bounds = theatre.grow(maxf(theatre.size.x, theatre.size.y) * 0.02) if theatre.size.x > 0.0 else Rect2()
	outer_mask = outer

func is_outer(i: int) -> bool:
	return i >= 0 and i < outer_mask.size() and outer_mask[i] != 0

func _cam() -> Rect2:
	return cam_bounds if cam_bounds.size.x > 0.0 else bounds

func fit_world() -> void:
	var s := size
	if s.x < 10:
		s = Layout.DESKTOP_REF
	var cb := _cam()
	min_zoom = maxf(s.x / (cb.size.x * 1.05), s.y / (cb.size.y * 1.05)) * 0.9
	zoom = min_zoom * 1.0
	center = cb.get_center()
	_apply_camera()

func _apply_camera() -> void:
	zoom = clampf(zoom, min_zoom, max_zoom)
	var half := size / (2.0 * zoom)
	var cb := _cam()
	var lo := cb.position + half * 0.6
	var hi := cb.end - half * 0.6
	if lo.x > hi.x:
		center.x = cb.get_center().x
	else:
		center.x = clampf(center.x, lo.x, hi.x)
	if lo.y > hi.y:
		center.y = cb.get_center().y
	else:
		center.y = clampf(center.y, lo.y, hi.y)
	if world:
		world.scale = Vector2(zoom, zoom)
		world.position = size * 0.5 - center * zoom
	_request_overlay_redraw()
	_update_fill_cache()
	var tier := int(floor(log(zoom) / log(1.35)))
	if tier != _last_border_zoom_tier:
		_last_border_zoom_tier = tier
		_update_zoom_layers()
	if province_mesh and not is_equal_approx(_shader_zoom, zoom):
		_shader_zoom = zoom
		(province_mesh.material as ShaderMaterial).set_shader_parameter("zoom", zoom)
		ocean_mat.set_shader_parameter("zoom", zoom)
		if feature_layer:
			feature_layer.refresh_zoom()
		water_line_mat.set_shader_parameter("px_to_world", 1.0 / zoom)
		coast_line_mat.set_shader_parameter("px_to_world", 1.0 / zoom)
		border_lines.update_zoom(zoom)
	view_changed.emit()

## Overlay redraws are coalesced to ~30 Hz while the camera moves (a redraw walks every label and marker); otherwise immediate.
func _request_overlay_redraw() -> void:
	if overlay == null:
		return
	var now := Time.get_ticks_msec()
	if not moving or now - _overlay_last_msec >= OVERLAY_MOVING_MSEC:
		_overlay_last_msec = now
		_overlay_pending = false
		overlay.queue_redraw()
	else:
		_overlay_pending = true

## Layers whose line widths / visibility depend on the zoom tier (redrawn rarely, never per frame).
func _update_zoom_layers() -> void:
	if border_layer == null:
		return
	border_layer.queue_redraw_all()
	border_lines.update_zoom(zoom)
	water_layer.redraw_chunks()
	feature_layer.queue_redraw()
	feature_layer.refresh_zoom()
	var show_relief := MapZoom.show_relief(zoom) and PerfProfile.relief_marks_percent() > 0
	if show_relief:
		relief_layer.ensure_built()
	relief_layer.visible = show_relief

func world_to_screen(p: Vector2) -> Vector2:
	return (p - center) * zoom + size * 0.5

func screen_to_world(p: Vector2) -> Vector2:
	return (p - size * 0.5) / zoom + center

func zoom_at(screen_pos: Vector2, factor: float) -> void:
	var before := screen_to_world(screen_pos)
	zoom = clampf(zoom * factor, min_zoom, max_zoom)
	center += before - screen_to_world(screen_pos)
	_apply_camera()

## One pinch step: zooms by `factor` (capped to 2x either way) and pans so the world point that was under `prev_mid` ends under `new_mid`.
func pinch_step(prev_mid: Vector2, new_mid: Vector2, factor: float) -> void:
	var before := screen_to_world(prev_mid)
	zoom = clampf(zoom * clampf(factor, 0.5, 2.0), min_zoom, max_zoom)
	center = before - (new_mid - size * 0.5) / zoom
	_apply_camera()

func focus_on(world_pos: Vector2, target_zoom: float = -1.0, animate: bool = true) -> void:
	if focus_tween:
		focus_tween.kill()
	var tz := zoom if target_zoom < 0.0 else clampf(target_zoom, min_zoom, max_zoom)
	if not animate or not bool(Settings.get_value("animations")):
		center = world_pos
		zoom = tz
		_apply_camera()
		return
	focus_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	focus_tween.tween_method(func(v: Vector2) -> void:
		center = v
		_apply_camera(), center, world_pos, 0.45)
	focus_tween.tween_method(func(z: float) -> void:
		zoom = z
		_apply_camera(), zoom, tz, 0.45)

func focus_province(pid: String, target_zoom: float = -1.0) -> void:
	var i: int = Defs.province_index.get(pid, -1)
	if i < 0:
		return
	var r: Rect2 = prov_bbox[i]
	var tz := target_zoom
	if tz < 0.0:
		tz = clampf(minf(size.x / maxf(r.size.x * 4.0, 1.0), size.y / maxf(r.size.y * 4.0, 1.0)), min_zoom * 1.5, 5.0)
	focus_on(prov_center[i], tz)

## --- hit testing -----------------------------------------------------------------------------
func province_at_world(p: Vector2) -> int:
	var key := Vector2i(int(floor(p.x / GRID)), int(floor(p.y / GRID)))
	var cands: Array = grid.get(key, [])
	for pi in cands:
		for pp in prov_polys[pi]:
			if (pp["r"] as Rect2).has_point(p) and Geometry2D.is_point_in_polygon(p, pp["v"]):
				return pi
	# tolerance: nearest province within ~8 screen px (covers simplification gaps, tiny islands)
	var tol := 8.0 / zoom
	var best := -1
	var bd := tol
	for gx in range(key.x - 1, key.x + 2):
		for gy in range(key.y - 1, key.y + 2):
			for pi in grid.get(Vector2i(gx, gy), []):
				for pp in prov_polys[pi]:
					var r: Rect2 = (pp["r"] as Rect2).grow(tol)
					if not r.has_point(p):
						continue
					var d := _dist_to_poly(p, pp["v"], bd)
					if d < bd:
						bd = d
						best = pi
	return best

func _dist_to_poly(p: Vector2, v: PackedVector2Array, limit: float) -> float:
	var best := limit
	var n := v.size()
	for k in n:
		var a := v[k]
		var b := v[(k + 1) % n]
		var cp := Geometry2D.get_closest_point_to_segment(p, a, b)
		var d := p.distance_to(cp)
		if d < best:
			best = d
	return best

func province_id_at_screen(sp: Vector2) -> String:
	var i := province_at_world(screen_to_world(sp))
	return "" if i < 0 else String(Defs.province_ids[i])

## --- input -----------------------------------------------------------------------------------
func _gui_input(event: InputEvent) -> void:
	if not interaction_enabled:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			zoom_at(mb.position, 1.18)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			zoom_at(mb.position, 1.0 / 1.18)
			accept_event()
		return
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if touches.size() >= 2:
				return   # only the first two fingers drive the camera
			touches[st.index] = st.position
			if touches.size() == 1:
				press_start = st.position
				press_time = Time.get_ticks_msec()
				press_moved = false
				_lp_fired = false
				velocity = Vector2.ZERO
				if focus_tween:
					focus_tween.kill()
			elif touches.size() == 2:
				press_moved = true
				velocity = Vector2.ZERO
				var ks := touches.keys()
				var pa: Vector2 = touches[ks[0]]
				var pb: Vector2 = touches[ks[1]]
				pinch_dist = pa.distance_to(pb)
				pinch_mid = (pa + pb) * 0.5
		else:
			if not touches.has(st.index):
				accept_event()
				return
			var was_single := touches.size() == 1
			touches.erase(st.index)
			if not was_single or st.canceled:
				velocity = Vector2.ZERO
			if st.canceled:
				press_moved = true
			elif was_single and not press_moved and not _lp_fired:
				var pid := province_id_at_screen(st.position)
				if pid == "":
					empty_tapped.emit()
				else:
					province_tapped.emit(pid)
			if touches.size() == 1:
				# continue panning with remaining finger
				var k: int = touches.keys()[0]
				press_start = touches[k]
		accept_event()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if not touches.has(sd.index):
			accept_event()
			return
		touches[sd.index] = sd.position
		if touches.size() == 1:
			if not press_moved and sd.position.distance_to(press_start) > TapRecognizer.slop_px():
				press_moved = true
			if press_moved:
				center -= sd.relative / zoom
				velocity = sd.relative / zoom
				_apply_camera()
		elif touches.size() >= 2:
			var ks := touches.keys()
			var a: Vector2 = touches[ks[0]]
			var b: Vector2 = touches[ks[1]]
			var d := a.distance_to(b)
			var mid := (a + b) * 0.5
			var factor := 1.0
			if d >= 12.0 and pinch_dist >= 12.0:
				factor = d / pinch_dist
			if d >= 12.0:
				pinch_dist = d
			pinch_step(pinch_mid, mid, factor)
			pinch_mid = mid
		accept_event()

func _process(delta: float) -> void:
	var was_moving := moving
	moving = (touches.size() > 0 and press_moved) or velocity.length() > 0.05 / maxf(zoom, 0.01)
	if _overlay_pending and (not moving or Time.get_ticks_msec() - _overlay_last_msec >= OVERLAY_MOVING_MSEC):
		_request_overlay_redraw()
	elif was_moving and not moving and overlay:
		overlay.queue_redraw()   # settle: draw the full detail once movement stops
	if touches.size() == 1 and not press_moved and not _lp_fired:
		if Time.get_ticks_msec() - press_time > LONG_PRESS_MS:
			_lp_fired = true
			var pid := province_id_at_screen(press_start)
			if pid != "":
				province_long_pressed.emit(pid)
	elif touches.is_empty() and velocity.length() > 0.05 / maxf(zoom, 0.01):
		center -= velocity * 1.0
		velocity *= pow(0.0008, delta)
		_apply_camera()
	else:
		velocity = Vector2.ZERO

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and world:
		_apply_camera()
