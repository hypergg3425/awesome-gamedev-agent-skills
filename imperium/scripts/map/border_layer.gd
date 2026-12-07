extends Node2D
## Holds the shoreline (chunked CoastChunk children placed over the provinces). Province / country / front borders are
## drawn by BorderLines (one mesh), not here.

var view: MapView

func add_coast_outline(chunks: Dictionary) -> void:
	for k in chunks:
		var c := Node2D.new()
		c.set_script(preload("res://scripts/map/coast_chunk.gd"))
		c.view = view
		c.outline = true
		c.material = view.coast_line_mat
		c.hi = chunks[k]["hi"]
		c.lo = chunks[k]["lo"]
		add_child(c)

func queue_redraw_all() -> void:
	for c in get_children():
		c.queue_redraw()
