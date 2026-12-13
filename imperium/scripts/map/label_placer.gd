class_name LabelPlacer
extends RefCounted
## Screen-space collision avoidance for map text. Obstacles (army tokens, city glyphs) are registered first, then labels are offered in
## priority order (capitals, then bigger provinces); a label that would overlap anything already placed is moved to its alternative
## anchor or hidden, so a lower priority label never covers a higher one. Rects live in a coarse hash grid, so a test costs O(neighbours).

const CELL := 64.0
const PAD := 2.0

var _grid: Dictionary = {}   # Vector2i -> Array[Rect2]
var count := 0

## Registers a rect that labels must avoid, without testing it.
func block(r: Rect2) -> void:
	count += 1
	for cell in _cells(r):
		var list: Array = _grid.get(cell, [])
		list.append(r)
		_grid[cell] = list

func is_free(r: Rect2) -> bool:
	var g := r.grow(-PAD)   # touching edges and the glyph halo are fine
	for cell in _cells(r):
		for o in _grid.get(cell, []):
			if (o as Rect2).intersects(g):
				return false
	return true

## Blocks and returns true when `r` is free; false (nothing registered) otherwise.
func try_place(r: Rect2) -> bool:
	if not is_free(r):
		return false
	block(r)
	return true

## First free candidate of `rects` is placed; returns its index or -1.
func place_first(rects: Array) -> int:
	for i in rects.size():
		if try_place(rects[i]):
			return i
	return -1

func _cells(r: Rect2) -> Array:
	var out: Array = []
	var x0 := int(floor(r.position.x / CELL))
	var x1 := int(floor(r.end.x / CELL))
	var y0 := int(floor(r.position.y / CELL))
	var y1 := int(floor(r.end.y / CELL))
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			out.append(Vector2i(x, y))
	return out

## Bounding box of a string whose baseline-left is at `pos` (MapText.draw anchor) at font size `fs`.
static func text_rect(font: Font, pos: Vector2, txt: String, fs: int, outline: int = 0) -> Rect2:
	var sz := Vector2(MapText.width(font, txt, fs), font.get_height(fs))
	return Rect2(pos + Vector2(-outline, -font.get_ascent(fs) - outline), sz + Vector2(outline, outline) * 2.0)
