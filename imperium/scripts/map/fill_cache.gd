class_name FillCache
extends Node2D
## Far-zoom cache of the province fill (Low tier only, where the fill is one flat colour per province): the province meshes are rendered
## into a few SubViewport tiles once and the map then draws those textures (a handful of triangles) instead of ~100k fill triangles
## per frame. Tiles re-render once (UPDATE_ONCE) when the province colours change; at close zoom the live chunks are used again.

const SCALE := 1.0
const ZOOM_BELOW := 1.15   ## the cache serves zooms below this
const TILE_W := 1800.0
const TILE_H := 1400.0
const MARGIN := 6.0

var _tiles: Array[SubViewport] = []
var _active := false

func setup(meshes: Array[ArrayMesh], mat: ShaderMaterial, world_bounds: Rect2) -> void:
	var nx := maxi(1, int(ceil(world_bounds.size.x / TILE_W)))
	var ny := maxi(1, int(ceil(world_bounds.size.y / TILE_H)))
	for ix in nx:
		for iy in ny:
			var origin := world_bounds.position + Vector2(ix * TILE_W, iy * TILE_H) - Vector2(MARGIN, MARGIN)
			var span := Vector2(TILE_W, TILE_H) + Vector2(MARGIN, MARGIN) * 2.0
			var vp := SubViewport.new()
			vp.size = Vector2i(int(ceil(span.x * SCALE)), int(ceil(span.y * SCALE)))
			vp.transparent_bg = true
			vp.disable_3d = true
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
			var holder := Node2D.new()
			holder.material = mat
			holder.scale = Vector2(SCALE, SCALE)
			holder.position = -origin * SCALE
			for m in meshes:
				var chunk := Node2D.new()
				chunk.set_script(preload("res://scripts/map/mesh_chunk.gd"))
				chunk.mesh = m
				chunk.use_parent_material = true
				holder.add_child(chunk)
			vp.add_child(holder)
			add_child(vp)
			var sp := Sprite2D.new()
			sp.texture = vp.get_texture()
			sp.centered = false
			sp.position = origin
			sp.scale = Vector2(1.0 / SCALE, 1.0 / SCALE)
			add_child(sp)
			_tiles.append(vp)
	visible = false

func is_active() -> bool:
	return _active

## Switches the cache on / off; returns true when the state changed.
func set_active(on: bool) -> bool:
	if on == _active:
		return false
	_active = on
	visible = on
	if on:
		invalidate()
	return true

## Re-renders every tile once (province colours changed).
func invalidate() -> void:
	if not _active:
		return
	for vp in _tiles:
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
