extends TestCase
## Every character a player can see must exist in the bundled UI fonts (Cinzel, EB Garamond, Noto Sans), including the
## font's own fallbacks. System fallback is not reliable on phones: missing glyphs (check marks, stars, arrows, pips ...)
## show as tofu boxes there. Use drawn icons (PipBar, StyleBox) or ASCII instead.

const FONTS: Array[String] = ["res://assets/fonts/Cinzel.ttf", "res://assets/fonts/EBGaramond.ttf", "res://assets/fonts/EBGaramond-Italic.ttf", "res://assets/fonts/NotoSans.ttf"]
const TURKISH := "çğıöşüÇĞİÖŞÜâîûÂÎÛ"
const DATA_DIRS: Array[String] = ["res://data", "res://data/scenarios", "res://data/scenarios/objectives", "res://data/events", "res://data/names", "res://data/map", "res://data/map600"]
const SCRIPT_DIRS: Array[String] = ["res://scripts/ui", "res://scripts/ui/campaign", "res://scripts/ui/menus", "res://scripts/ui/editor", "res://scripts/map", "res://scripts/systems", "res://scripts/managers", "res://scripts/core", "res://scripts/ai", "res://scripts/ads", "res://scripts/save", "res://scripts/data", "res://scripts/localization"]

## Vietnamese place and dynasty names (Nguyễn, Tây Sơn, Huế ...) are spelled in full in the shipped data. The bundled fonts have no
## Vietnamese-specific letters (U+01A0-01B0, U+1EA0-1EF9), so these render through the platform's fallback font, not a bundled glyph.
const VIETNAMESE_RANGES: Array[Vector2i] = [Vector2i(0x1A0, 0x1B0), Vector2i(0x1EA0, 0x1EF9)]

var _fonts: Array[Font] = []

func _is_vietnamese(cp: int) -> bool:
	for r in VIETNAMESE_RANGES:
		if cp >= r.x and cp <= r.y:
			return true
	return false

func _has(f: Font, cp: int) -> bool:
	if f.has_char(cp):
		return true
	for fb in f.get_fallbacks():
		if _has(fb, cp):
			return true
	return false

func _load() -> void:
	if _fonts.is_empty():
		for p in FONTS:
			_fonts.append(load(p) as Font)

## Characters of `text` that some UI font lacks (codepoints above ASCII only; control characters are layout, not glyphs).
func _missing(text: String) -> Dictionary:
	_load()
	var out := {}
	for i in text.length():
		var cp := text.unicode_at(i)
		if cp < 0x80 or cp == 0xA0 or cp == 0x200B or (cp >= 0xFE00 and cp <= 0xFE0F) or _is_vietnamese(cp):
			continue
		for f in _fonts:
			if not _has(f, cp):
				out[text[i]] = true
				break
	return out

func _report(bad: Dictionary) -> String:
	var parts: Array = []
	for ch in bad:
		parts.append("%s U+%04X (%s)" % [ch, (ch as String).unicode_at(0), ", ".join((bad[ch] as Array).slice(0, 3))])
	return "; ".join(parts.slice(0, 40))

func _add(bad: Dictionary, text: String, where: String) -> void:
	for ch in _missing(text):
		if not bad.has(ch):
			bad[ch] = []
		(bad[ch] as Array).append(where)

func test_turkish_letters_in_every_font() -> void:
	_load()
	for i in _fonts.size():
		for ch in TURKISH:
			ok(_has(_fonts[i], ch.unicode_at(0)), "%s lacks %s" % [FONTS[i].get_file(), ch])

func test_font_import_hinting_valid() -> void:
	for p in FONTS:
		var cfg := FileAccess.get_file_as_string(p + ".import")
		var m := RegEx.create_from_string("(?m)^hinting=(\\d+)").search(cfg)
		ok(m != null and int(m.get_string(1)) <= 2, "%s: hinting must be 0-2 (3 is invalid and renders blurry)" % p.get_file())

func test_string_table() -> void:
	var bad := {}
	for k in Loc.strings:
		var e: Dictionary = Loc.strings[k]
		for lang in e:
			_add(bad, str(e[lang]), "%s.%s" % [k, lang])
	ok(bad.is_empty(), "string table glyphs missing from fonts: %s" % _report(bad))

func _walk(v: Variant, path: String, bad: Dictionary) -> void:
	if v is String:
		_add(bad, v, path)
	elif v is Dictionary:
		for k in (v as Dictionary):
			_walk((v as Dictionary)[k], path, bad)
	elif v is Array:
		for e in (v as Array):
			_walk(e, path, bad)

func test_data_and_event_text() -> void:
	var bad := {}
	var seen := 0
	for d in DATA_DIRS:
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".json") and not f.begins_with("strings") and f != "flags_sources.json":   # sources file is never shown
				seen += 1
				_walk(JSON.parse_string(FileAccess.get_file_as_string("%s/%s" % [d, f])), "%s/%s" % [d.get_file(), f], bad)
	ok(seen > 20, "data files scanned (%d)" % seen)
	ok(bad.is_empty(), "data glyphs missing from fonts: %s" % _report(bad))

## Strips a trailing comment and returns only what is outside comments (quote-aware).
func _code_part(line: String) -> String:
	var quote := ""
	for i in line.length():
		var c := line[i]
		if quote != "":
			if c == "\\":
				continue
			if c == quote and (i == 0 or line[i - 1] != "\\"):
				quote = ""
		elif c == "\"" or c == "'":
			quote = c
		elif c == "#":
			return line.left(i)
	return line

func test_script_symbol_literals() -> void:
	var bad := {}
	var files := 0
	for d in SCRIPT_DIRS:
		for f in DirAccess.get_files_at(d):
			if not f.ends_with(".gd"):
				continue
			files += 1
			var n := 0
			for line in FileAccess.get_file_as_string("%s/%s" % [d, f]).split("\n"):
				n += 1
				if line.strip_edges().begins_with("#"):
					continue
				_add(bad, _code_part(line), "%s:%d" % [f, n])
	ok(files > 100, "scripts scanned (%d)" % files)
	ok(bad.is_empty(), "script literals use glyphs missing from fonts: %s" % _report(bad))

func test_turkish_caps_headings() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	eq(Loc.upper("Karadeniz"), "KARADENİZ", "dotted capital I in sea labels")
	eq(Loc.upper("Kiev Knezliği"), "KİEV KNEZLİĞİ", "ğ and dotted İ in caps")
	eq(Loc.upper("ışık"), "IŞIK", "dotless ı -> I")
	eq(Loc.upper("Taçların Çağı"), "TAÇLARIN ÇAĞI", "subtitle caps")
	Loc.set_language("en")
	eq(Loc.upper("title"), "TITLE", "English keeps plain I")
	Loc.set_language(prev)
	for s in ["KARADENİZ", "KNEZLİĞİ", "IŞIK", "TAÇLARIN ÇAĞI"]:
		ok(_missing(s).is_empty(), "caps '%s' drawable in all fonts" % s)
