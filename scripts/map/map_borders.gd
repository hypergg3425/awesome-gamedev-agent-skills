class_name MapBorders
extends RefCounted
## Classifies the shared-border entries by ownership (the lines themselves are drawn by BorderLines).

var geometry: MapGeometry

func _init(geom: MapGeometry) -> void:
	geometry = geom

## Class of every border entry (BorderLines.CLS_*): 0 inside one owner, 1 between owners, 2 between owners at war.
## owners: Array of owner ids per province index ("" = none). front_fn(i,j)->bool marks war fronts.
## `hidden`: per-province flag (outer world of a regional map scope); borders inside one hidden province group get CLS_HIDDEN, the theatre edge (one side hidden) CLS_FRONTIER.
func classify(owners: Array, front_fn: Callable = Callable(), hidden: PackedByteArray = PackedByteArray()) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(geometry.borders.size())
	for k in geometry.borders.size():
		var b: Dictionary = geometry.borders[k]
		var a := int(b["a"])
		var c := int(b["b"])
		if owners[a] == owners[c]:
			out[k] = BorderLines.CLS_HIDDEN if hidden.size() > a and hidden[a] != 0 and hidden[c] != 0 else BorderLines.CLS_PROVINCE
		elif front_fn.is_valid() and front_fn.call(a, c):
			out[k] = BorderLines.CLS_FRONT
		elif hidden.size() > a and (hidden[a] != 0) != (hidden[c] != 0):
			out[k] = BorderLines.CLS_FRONTIER
		else:
			out[k] = BorderLines.CLS_COUNTRY
	return out
