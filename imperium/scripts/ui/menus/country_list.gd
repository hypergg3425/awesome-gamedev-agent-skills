class_name CountryList
extends Control
## Virtualised, finger-scrollable list of nations for the country-select screen. Only the visible rows are drawn
## (flag + name + a short "government · rank" line), so 200+ countries cost nothing. Taps select, a drag scrolls (with
## inertia), the mouse wheel scrolls. Entries: {id, name, sub, flag, color, fold, recommended}. A section header
## ("Recommended" / "All nations") is inserted unless a search filter is active.

signal picked(id: String)

const FLAG_SIZE := Vector2(48.0, 32.0)
const NAME_MIN_PX := 14   ## smallest name font before the name wraps onto two lines
const SUB_MIN_PX := 11    ## smallest font of the "government · rank" line before it is shortened

var selected := ""
var row_h := 60.0
var _entries: Array = []
var _rows: Array = []          ## visible model: {kind: "head"/"row", text, entry}
var _scroll := 0.0
var _vel := 0.0
var _press_y := 0.0
var _press_scroll := 0.0
var _pressing := false
var _tap := TapRecognizer.new()
var _dragging := false
var _last_y := 0.0
var _filter := ""
var _flags_shown: Array[Texture2D] = []   ## textures referenced by the current draw commands (FlagLib may evict its cache meanwhile)

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(160, 120)

func setup(entries: Array) -> void:
	_entries = entries
	_rebuild()

func set_filter(text: String) -> void:
	_filter = fold(text)
	_scroll = 0.0
	_rebuild()

func visible_count() -> int:
	var n := 0
	for r in _rows:
		if str(r["kind"]) == "row":
			n += 1
	return n

## Lower-case with Turkish letters folded to ASCII so "Osmanli" finds "Osmanlı".
static func fold(s: String) -> String:
	var t := s.replace("İ", "i").replace("I", "i").replace("ı", "i").to_lower()
	for pair in [["ç", "c"], ["ğ", "g"], ["ö", "o"], ["ş", "s"], ["ü", "u"], ["â", "a"], ["î", "i"], ["û", "u"], ["é", "e"], ["á", "a"], ["ó", "o"]]:
		t = t.replace(pair[0], pair[1])
	return t.strip_edges()

func _rebuild() -> void:
	_rows.clear()
	if _filter != "":
		for e in _entries:
			if str((e as Dictionary)["fold"]).contains(_filter):
				_rows.append({"kind": "row", "entry": e})
	else:
		var rec: Array = []
		var rest: Array = []
		for e in _entries:
			(rec if bool((e as Dictionary).get("recommended", false)) else rest).append(e)
		if not rec.is_empty():
			_rows.append({"kind": "head", "text": Loc.t("CS_RECOMMENDED")})
			for e in rec:
				_rows.append({"kind": "row", "entry": e})
			_rows.append({"kind": "head", "text": Loc.t("CS_ALL_NATIONS")})
		for e in rest:
			_rows.append({"kind": "row", "entry": e})
	_clamp_scroll()
	queue_redraw()

func _row_height(i: int) -> float:
	return row_h * 0.55 if str(_rows[i]["kind"]) == "head" else row_h

func _content_h() -> float:
	var h := 0.0
	for i in _rows.size():
		h += _row_height(i)
	return h

func _clamp_scroll() -> void:
	_scroll = clampf(_scroll, 0.0, maxf(0.0, _content_h() - size.y))

func ensure_visible(id: String) -> void:
	var y := 0.0
	for i in _rows.size():
		var e: Variant = _rows[i].get("entry", null)
		if e is Dictionary and str((e as Dictionary)["id"]) == id:
			if y < _scroll:
				_scroll = y
			elif y + row_h > _scroll + size.y:
				_scroll = y + row_h - size.y
			_clamp_scroll()
			queue_redraw()
			return
		y += _row_height(i)

## Index (into the visible rows) of the row under local y, or -1.
func row_at(local_y: float) -> int:
	var y := -_scroll
	for i in _rows.size():
		var h := _row_height(i)
		if local_y >= y and local_y < y + h:
			return i
		y += h
	return -1

## Centre of the visible row showing country `id` in global coordinates (tests), or Vector2.ZERO.
func row_center(id: String) -> Vector2:
	var y := -_scroll
	for i in _rows.size():
		var h := _row_height(i)
		var e: Variant = _rows[i].get("entry", null)
		if e is Dictionary and str((e as Dictionary)["id"]) == id:
			return global_position + Vector2(size.x * 0.5, y + h * 0.5)
		y += h
	return Vector2.ZERO

func scroll_offset() -> float:
	return _scroll

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_scroll_by(-row_h * 1.5)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_scroll_by(row_h * 1.5)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_pressing = true
				_dragging = false
				_tap.begin(mb.global_position)
				_vel = 0.0
				_press_y = mb.position.y
				_last_y = mb.position.y
				_press_scroll = _scroll
			else:
				if _pressing and not _dragging and _tap.finish(mb.global_position):
					_pick_at(mb.position.y)
				_pressing = false
				_dragging = false
	elif event is InputEventMouseMotion and _pressing:
		var mm := event as InputEventMouseMotion
		if not _dragging and _tap.move(mm.global_position):
			_dragging = true
		if _dragging:
			_scroll = _press_scroll - (mm.position.y - _press_y)
			_vel = -(mm.position.y - _last_y)
			_clamp_scroll()
			queue_redraw()
		_last_y = mm.position.y

func _scroll_by(d: float) -> void:
	_scroll += d
	_clamp_scroll()
	queue_redraw()

func _pick_at(y: float) -> void:
	var i := row_at(y)
	if i < 0 or str(_rows[i]["kind"]) != "row":
		return
	var id := str((_rows[i]["entry"] as Dictionary)["id"])
	Audio.sfx("ui_click")
	picked.emit(id)

func _process(_dt: float) -> void:
	if not _pressing and absf(_vel) > 0.5:
		_scroll += _vel
		_vel *= 0.92
		var before := _scroll
		_clamp_scroll()
		if before != _scroll:
			_vel = 0.0
		queue_redraw()

## Splits `text` at a space into two lines so that the first fits `w` (the rest goes to line two).
static func split_two(font: Font, text: String, fsize: int, w: float) -> Array[String]:
	var words := text.split(" ")
	var first := ""
	var i := 0
	while i < words.size():
		var cand := words[i] if first == "" else first + " " + words[i]
		if first != "" and font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > w:
			break
		first = cand
		i += 1
	var rest := " ".join(words.slice(i))
	return [first, rest]

static func _ellipsize(font: Font, text: String, fsize: int, w: float) -> String:
	if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x <= w:
		return text
	var t := text
	while t.length() > 1 and font.get_string_size(t + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > w:
		t = t.left(t.length() - 1)
	return t + "…"

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_clamp_scroll()
		queue_redraw()

func _draw() -> void:
	_flags_shown.clear()
	var th := UI.theme()
	var name_font := UI.font("ui_bold")
	var sub_font := UI.font("ui")
	var name_sz := UI.fs(19)
	var sub_sz := UI.fs(14)
	var sc := get_global_transform_with_canvas().get_scale()
	var y := -_scroll
	var tx := 8.0 + FLAG_SIZE.x + 10.0
	var gold_ic := UI.icon("sparkle")
	for i in _rows.size():
		var h := _row_height(i)
		if y + h < 0.0:
			y += h
			continue
		if y > size.y:
			break
		var row: Dictionary = _rows[i]
		if str(row["kind"]) == "head":
			var hf := UI.font("heading")
			draw_string(hf, Vector2(10.0, y + h * 0.5 + 6.0), str(row["text"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 20.0, UI.fs(15), UI.GOLD)
			draw_line(Vector2(8.0, y + h - 3.0), Vector2(size.x - 8.0, y + h - 3.0), Color(UI.GOLD, 0.35), 1.0)
		else:
			var e: Dictionary = row["entry"]
			var sel := str(e["id"]) == selected
			var sb: StyleBox = th.get_stylebox("normal", "Primary" if sel else "Tab")
			draw_style_box(sb, Rect2(2.0, y + 2.0, size.x - 4.0, h - 4.0))
			var fr := Rect2(10.0, y + (h - FLAG_SIZE.y) * 0.5, FLAG_SIZE.x, FLAG_SIZE.y)
			var fw := clampi(roundi(FLAG_SIZE.x * maxf(sc.x, 1.0)), 8, 400)
			var fh := clampi(roundi(FLAG_SIZE.y * maxf(sc.y, 1.0)), 8, 400)
			var ftex := FlagLib.texture(e["flag"], e["color"], fw, fh)
			_flags_shown.append(ftex)
			draw_texture_rect(ftex, fr, false)
			draw_rect(fr, Color(0, 0, 0, 0.55), false, 1.0)
			var right := size.x - 12.0 - (22.0 if bool(e.get("recommended", false)) and gold_ic != null else 0.0)
			var avail := right - tx
			var nm := str(e["name"])
			var fit_sz := name_sz
			while fit_sz > NAME_MIN_PX and name_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fit_sz).x > avail:
				fit_sz -= 1
			if name_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fit_sz).x <= avail:
				draw_string(name_font, Vector2(tx, y + h * 0.5 - 2.0), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fit_sz, Color("f4ecd6"))
				var sub_txt := str(e["sub"])
				var sub_fit := sub_sz
				while sub_fit > SUB_MIN_PX and sub_font.get_string_size(sub_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fit).x > avail:
					sub_fit -= 1
				if sub_font.get_string_size(sub_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fit).x > avail and sub_txt.contains(" · "):
					sub_txt = sub_txt.get_slice(" · ", 0)   # drop the rank part before cutting the government name
				draw_string(sub_font, Vector2(tx, y + h * 0.5 + float(sub_sz) + 1.0), _ellipsize(sub_font, sub_txt, sub_fit, avail), HORIZONTAL_ALIGNMENT_LEFT, -1, sub_fit, Color("b9b19a"))
			else:
				# still too long at the smallest size: two lines, no sub line (the name matters more)
				var lines := split_two(name_font, nm, NAME_MIN_PX, avail)
				draw_string(name_font, Vector2(tx, y + h * 0.5 - 3.0), lines[0], HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_MIN_PX, Color("f4ecd6"))
				draw_string(name_font, Vector2(tx, y + h * 0.5 + float(NAME_MIN_PX) - 1.0), _ellipsize(name_font, lines[1], NAME_MIN_PX, avail), HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_MIN_PX, Color("f4ecd6"))
			if bool(e.get("recommended", false)) and gold_ic != null:
				draw_texture_rect(gold_ic, Rect2(size.x - 30.0, y + (h - 20.0) * 0.5, 20.0, 20.0), false, UI.GOLD_LIGHT)
		y += h
	var total := _content_h()
	if total > size.y + 1.0:
		var bh := maxf(30.0, size.y * size.y / total)
		var by := (size.y - bh) * _scroll / maxf(1.0, total - size.y)
		draw_rect(Rect2(size.x - 4.0, by, 3.0, bh), Color(UI.GOLD, 0.55))
