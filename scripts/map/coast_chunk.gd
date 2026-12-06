extends Node2D
## A culled chunk of coast polylines. `outline` = false draws the shallow-water bands (placed under the land),
## true draws the shoreline itself (placed over the provinces). Zoom below 1 uses the decimated + smoothed lines.
## The lines of a chunk are one LineMesh (built on first draw) drawn with the layer's line.gdshader material: ~6000 polyline draw
## calls on the 1452-province map became one per chunk, and the width follows the zoom through a shader uniform.

var view: MapView
var outline := false
var hi: Array = []
var lo: Array = []
var _mesh_hi: ArrayMesh
var _mesh_lo: ArrayMesh

func _draw() -> void:
	if view == null:
		return
	if _mesh_hi == null:
		_mesh_hi = LineMesh.build(hi)
		_mesh_lo = LineMesh.build(lo)
	if not outline and PerfProfile.coast_bands() == 0:
		return
	draw_mesh(_mesh_hi if view.zoom >= 1.0 else _mesh_lo, null)
