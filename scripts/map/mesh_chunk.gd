extends Node2D
## One culled piece of a static mesh layer (see BorderLines). Draws its mesh with the material inherited from the parent.

var mesh: ArrayMesh

func _draw() -> void:
	draw_mesh(mesh, null)
