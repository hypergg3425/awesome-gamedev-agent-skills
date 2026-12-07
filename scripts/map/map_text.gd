class_name MapText
extends RefCounted
## Pooled, pre-shaped map text. `CanvasItem.draw_string` shapes the string and allocates a TextLine on every call; the overlay
## draws hundreds of labels per redraw, up to 30 times a second while panning. Here one TextLine per (text, size) is shaped once
## and re-drawn (fill and outline) with no per-frame allocation. The pool is bounded and flushed when the font changes.

const MAX_LINES := 1500

static var _lines: Dictionary = {}
static var _font_id := 0
static var shaped_total := 0     # strings shaped since start (for tests: stays flat while the same labels are redrawn)

static func line(font: Font, txt: String, fs: int) -> TextLine:
	var fid := font.get_instance_id()
	if fid != _font_id or _lines.size() > MAX_LINES:
		_lines.clear()
		_font_id = fid
	var key := "%d|%s" % [fs, txt]
	var tl: TextLine = _lines.get(key)
	if tl == null:
		tl = TextLine.new()
		tl.add_string(txt, font, fs)
		_lines[key] = tl
		shaped_total += 1
	return tl

static func flush() -> void:
	_lines.clear()

## Width of the string in pixels.
static func width(font: Font, txt: String, fs: int) -> float:
	return line(font, txt, fs).get_size().x

## Draws `txt` with its baseline-left at `pos` (same anchor as draw_string), optionally with an outline underneath.
## `center_w` > 0 centres it in that width like HORIZONTAL_ALIGNMENT_CENTER.
static func draw(ci: CanvasItem, font: Font, pos: Vector2, txt: String, fs: int, color: Color, outline: int = 0, outline_color: Color = Color(0, 0, 0, 0.55), center_w: float = 0.0) -> void:
	var tl := line(font, txt, fs)
	var p := pos
	if center_w > 0.0:
		p.x += (center_w - tl.get_size().x) * 0.5
	p.y -= tl.get_line_ascent()
	var rid := ci.get_canvas_item()
	if outline > 0:
		tl.draw_outline(rid, p, outline, outline_color)
	tl.draw(rid, p, color)
