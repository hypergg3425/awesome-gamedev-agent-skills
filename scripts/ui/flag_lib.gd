class_name FlagLib
extends RefCounted
## Flag library + render cache. A country's `flag` is {ref: id} (entry in data/flags.json), an inline spec
## {ops: [...], ar, shape}, or the legacy {p, c, charge} (converted). Textures are cached per (spec, pixel size).

const LIB_PATH := "res://data/flags.json"
const MAX_CACHE := 320

static var _lib: Dictionary = {}
static var _loaded := false
static var _tex: Dictionary = {}
static var _retired: Dictionary = {}   ## previous generation: still alive for one more eviction so freshly queued draw commands never see a freed texture

static func library() -> Dictionary:
	if not _loaded:
		_loaded = true
		var f := FileAccess.open(LIB_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_lib = (parsed as Dictionary).get("flags", {})
	return _lib

static func has_ref(id: String) -> bool:
	return library().has(id)

## Resolve any flag dictionary to a renderable spec ({ar, shape, ops}). Never empty.
static func resolve(flag: Dictionary, fallback: Color = Color.GRAY) -> Dictionary:
	if flag.has("ref"):
		var e: Variant = library().get(str(flag["ref"]), null)
		if e is Dictionary:
			return e
	elif flag.has("ops"):
		return flag
	elif flag.has("p"):
		return from_legacy(flag, fallback)
	return emblem(fallback, str(flag).hash())

## Generated heraldic fallback (never a flat rectangle): ordinary + charge picked deterministically from `seed_hash`.
static func emblem(color: Color, seed_hash: int) -> Dictionary:
	var h := absi(seed_hash ^ color.to_rgba32())
	var tpl: String = TEMPLATES[1 + h % (TEMPLATES.size() - 1)]
	var charges: Array = ["star5", "crescent", "lion", "eagle", "fleur", "castle", "crown", "sun16", "cross", "keys", "rose"]
	var chg: String = charges[(h / 7) % charges.size()]
	if not FlagCharges.exists(chg):
		chg = "star5"
	return generic(color, tpl, chg)

static func kind_of(flag: Dictionary) -> String:
	if flag.has("ref"):
		var e: Variant = library().get(str(flag["ref"]), null)
		if e is Dictionary:
			return str((e as Dictionary).get("kind", "generic"))
	return str(flag.get("kind", "generic"))

## Provenance: documented | heraldic | conventional | generated (see docs/FLAGS.md). Unknown flags count as generated.
static func status_of(flag: Dictionary) -> String:
	if flag.has("ref"):
		var e: Variant = library().get(str(flag["ref"]), null)
		if e is Dictionary:
			return str((e as Dictionary).get("status", "generated"))
	return "generated"

## True when the polity was searched on Wikidata/Wikipedia/Commons and no usable real flag exists (a generated emblem is shown).
static func verified_absent(flag: Dictionary) -> bool:
	if flag.has("ref"):
		var e: Variant = library().get(str(flag["ref"]), null)
		if e is Dictionary:
			return bool((e as Dictionary).get("verified_absent", false))
	return false

## Verified real picture (res:// PNG from Wikimedia Commons) or "" for painted flags.
static func image_of(flag: Dictionary) -> String:
	if flag.has("ref"):
		var e: Variant = library().get(str(flag["ref"]), null)
		if e is Dictionary:
			return str((e as Dictionary).get("image", ""))
	return ""

## Attribution lines (polity, Commons file, author, licence) for the files whose licence requires credit (CC BY / CC BY-SA).
static func credit_lines() -> PackedStringArray:
	var out := PackedStringArray()
	var f := FileAccess.open("res://data/flags_sources.json", FileAccess.READ)
	if f == null:
		return out
	var man: Variant = JSON.parse_string(f.get_as_text())
	if not (man is Dictionary):
		return out
	var pol: Dictionary = (man as Dictionary).get("polities", {})
	for pid in pol:
		var e: Dictionary = pol[pid]
		if e.has("image") and str(e.get("licence", "")).begins_with("CC BY"):
			out.append("%s: %s by %s (%s)" % [e["title"], e["commons_file"], e["author"], e["licence"]])
	out.sort()
	return out

const TEMPLATES: Array = ["plain", "pale", "fess", "cross", "saltire", "bend", "chevron", "bordure"]
const EDITOR_CHARGES: Array = ["none", "star5", "crescent", "lion", "eagle", "fleur", "castle", "crown", "sun16", "ship", "cross", "dragon", "keys", "rose"]

static func _hex(c: Color) -> String:
	return "#" + c.to_html(false)

## Sober geometric banner in a country colour (used for editor-made and unknown countries).
static func generic(color: Color, template: String, charge: String) -> Dictionary:
	var main := _hex(color)
	var light := color.get_luminance() > 0.5
	var trim := "#1b1a19" if light else "#f5f1e6"
	var ops: Array = [["f", main]]
	match template:
		"pale":
			ops.append(["pale", trim, 0.4, 0.6])
		"fess":
			ops.append(["fess", trim, 0.4, 0.6])
		"cross":
			ops.append(["+", trim, 0.2, 0.4])
		"saltire":
			ops.append(["x", trim, 0.2])
		"bend":
			ops.append(["bend", trim, 0.3])
		"chevron":
			ops.append(["tri", trim, 0.45])
		"bordure":
			ops.append(["border", trim, 0.1])
	if charge != "" and charge != "none":
		var cx := 0.4 if template == "cross" else 0.5
		ops.append(["ch", charge, cx, 0.5, 0.42, trim if template == "plain" or template == "bordure" else main])
	return {"kind": "generic", "ar": 1.5, "ops": ops, "tpl": template, "chg": charge}

static func from_legacy(flag: Dictionary, fallback: Color) -> Dictionary:
	var cs: Array = flag.get("c", [])
	var c0 := Color.html(str(cs[0])) if cs.size() > 0 else fallback
	var c1 := str(cs[1]) if cs.size() > 1 else "#f5f1e6"
	var c2 := str(cs[2]) if cs.size() > 2 else c1
	var m := _hex(c0)
	var ops: Array = [["f", m]]
	match str(flag.get("p", "plain")):
		"hstripes":
			ops = [["h", m, c1, c2] if cs.size() > 2 else ["h", m, c1]]
		"vstripes":
			ops = [["v", m, c1, c2] if cs.size() > 2 else ["v", m, c1]]
		"cross", "nordic":
			ops.append(["+", c1, 0.2, 0.36 if str(flag["p"]) == "nordic" else 0.5])
		"saltire":
			ops.append(["x", c1, 0.22])
		"bend", "diagonal":
			ops.append(["bend", c1, 0.3])
		"chevron", "triangle":
			ops.append(["tri", c1, 0.5])
		"border", "bordure":
			ops.append(["border", c1, 0.1])
		"fess":
			ops.append(["fess", c1, 0.5, 1.0])
		"pale", "pale_half":
			ops.append(["pale", c1, 0.5, 1.0])
		"canton":
			ops.append(["region", 0.0, 0.0, 0.42, 0.55, [["f", c1]]])
		"quartered":
			ops.append(["region", 0.5, 0.0, 1.0, 0.5, [["f", c1]]])
			ops.append(["region", 0.0, 0.5, 0.5, 1.0, [["f", c1]]])
		"disc":
			ops.append(["circ", c1, 0.5, 0.5, 0.3])
		"chequy":
			ops = [["chequy", m, c1, 6, 4]]
	var ch := str(flag.get("charge", "none"))
	var names := {"star": "star5", "sun": "sun16", "key": "keys", "moon_star": "crescent"}
	ch = str(names.get(ch, ch))
	if FlagCharges.exists(ch):
		ops.append(["ch", ch, 0.5, 0.5, 0.45, c2 if str(flag.get("p", "")) == "disc" else c1])
	return {"kind": "generic", "ar": 1.5, "ops": ops}

static func render_image(flag: Dictionary, fallback: Color, w: int, h: int) -> Image:
	return FlagPaint.render(resolve(flag, fallback), w, h)

static func texture(flag: Dictionary, fallback: Color, w: int, h: int) -> ImageTexture:
	var key := "%d|%s|%d|%d" % [str(flag).hash(), fallback.to_html(false) if flag.has("p") or flag.is_empty() else "", w, h]
	if _tex.has(key):
		return _tex[key]
	if _tex.size() >= MAX_CACHE:
		_retired = _tex   # NOT freed: a Control that drew it earlier may still hold the RID in its canvas item (freed RID = white rectangle on screen)
		_tex = {}
	var img := render_image(flag, fallback, w, h)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	_tex[key] = t
	return t

static func clear_cache() -> void:
	_tex.clear()
	_retired.clear()
