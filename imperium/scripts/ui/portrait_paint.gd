class_name PortraitPaint
extends RefCounted
## Stylised ORIGINAL ruler/general portrait generated from (name, culture, government, age, role) with the software
## rasteriser: robe colour, headgear, hair and beard follow the culture; the face is deterministic from the name hash.
## Not a likeness of any real person.

const SKIN := ["#e7c7a5", "#d9ac84", "#c08e66", "#a06c48", "#7a4d33"]
const HAIR := ["#2a1d14", "#4a3020", "#6b4a2b", "#b9a37a", "#9a9a9a", "#1b1a19"]

static func _h(key: String, salt: int) -> int:
	return absi(("%s#%d" % [key, salt]).hash())

static func _skin_idx(culture: String, k: int) -> int:
	match culture:
		"arabic", "iranian", "indic", "turkic":
			return 1 + k % 2
		"african", "latin_american":
			return 3 + k % 2
		"sinic", "japonic", "southeast_asian", "mongolic":
			return 1
	return k % 2

static func render(key: String, culture: String, gov: String, age: int, female: bool, w: int = 96, h: int = 120) -> Image:
	var ss := 2
	var r := FlagRaster.new(w * ss, h * ss)
	var s := float(h * ss) / 120.0
	var hk := _h(key, 1)
	# backdrop: navy with a lighter oval
	r.img.fill(Color("#14203a"))
	r.circle(Vector2(w * ss * 0.5, h * ss * 0.5), 48.0 * s, Color("#22345a"))
	var cx := float(w * ss) * 0.5
	var skin := Color(SKIN[_skin_idx(culture, hk)])
	var hair := Color(HAIR[(hk >> 3) % HAIR.size()])
	if age >= 55:
		hair = hair.lerp(Color("#bdbdbd"), 0.75)
	var robe := _robe(culture, gov, hk)
	# shoulders / robe
	r.fill_poly(PackedVector2Array([Vector2(cx - 46 * s, 120 * s), Vector2(cx - 40 * s, 92 * s), Vector2(cx - 14 * s, 80 * s), Vector2(cx + 14 * s, 80 * s), Vector2(cx + 40 * s, 92 * s), Vector2(cx + 46 * s, 120 * s)]), robe)
	r.fill_poly(PackedVector2Array([Vector2(cx - 14 * s, 80 * s), Vector2(cx, 104 * s), Vector2(cx + 14 * s, 80 * s)]), robe.lightened(0.3))
	# collar trim in gold for monarchies
	if gov.contains("monarchy") or gov == "empire" or gov == "feudal_kingdom":
		r.stroke(PackedVector2Array([Vector2(cx - 40 * s, 92 * s), Vector2(cx - 14 * s, 80 * s), Vector2(cx, 104 * s), Vector2(cx + 14 * s, 80 * s), Vector2(cx + 40 * s, 92 * s)]), 2.2 * s, Color("#c9a24a"))
	# neck + head
	r.fill_poly(PackedVector2Array([Vector2(cx - 8 * s, 66 * s), Vector2(cx + 8 * s, 66 * s), Vector2(cx + 10 * s, 84 * s), Vector2(cx - 10 * s, 84 * s)]), skin.darkened(0.12))
	var head := PackedVector2Array()
	for i in 28:
		var a := TAU * float(i) / 28.0
		var rx := 19.0 if not female else 17.0
		head.append(Vector2(cx + cos(a) * rx * s, 50.0 * s + sin(a) * (24.0 if sin(a) < 0 else 27.0) * s))
	var back_hair := female or culture in ["sinic", "japonic"] and hk % 2 == 0
	if back_hair:
		r.fill_poly(PackedVector2Array([Vector2(cx - 24 * s, 40 * s), Vector2(cx + 24 * s, 40 * s), Vector2(cx + 26 * s, 92 * s), Vector2(cx - 26 * s, 92 * s)]), hair)
	r.fill_poly(head, skin)
	# eyes, brows, nose, mouth
	var ink := Color("#2a2118")
	for sx in [-1, 1]:
		r.circle(Vector2(cx + sx * 8 * s, 48 * s), 1.8 * s, ink)
		r.stroke(PackedVector2Array([Vector2(cx + sx * 12 * s, 43 * s), Vector2(cx + sx * 5 * s, 42.5 * s)]), 1.4 * s, hair.darkened(0.2))
	r.stroke(PackedVector2Array([Vector2(cx, 49 * s), Vector2(cx - 2 * s, 58 * s), Vector2(cx + 2 * s, 59 * s)]), 1.1 * s, skin.darkened(0.3))
	r.stroke(PackedVector2Array([Vector2(cx - 5 * s, 66 * s), Vector2(cx + 5 * s, 66 * s)]), 1.4 * s, skin.darkened(0.45))
	# hair cap
	if not female or hk % 3 == 0:
		r.fill_poly(PackedVector2Array([Vector2(cx - 20 * s, 48 * s), Vector2(cx - 19 * s, 34 * s), Vector2(cx - 8 * s, 27 * s), Vector2(cx + 8 * s, 27 * s), Vector2(cx + 19 * s, 34 * s), Vector2(cx + 20 * s, 48 * s), Vector2(cx + 14 * s, 38 * s), Vector2(cx - 14 * s, 38 * s)]), hair)
	# beard
	var beard_culture := culture in ["arabic", "iranian", "turkic", "indic", "slavic", "germanic", "latin"]
	if not female and beard_culture and (hk >> 5) % 3 != 0 and age >= 25:
		var long_beard := (hk >> 7) % 2 == 0 or culture in ["arabic", "iranian"]
		var by := 92.0 if long_beard else 76.0
		r.fill_poly(PackedVector2Array([Vector2(cx - 17 * s, 56 * s), Vector2(cx - 12 * s, 70 * s), Vector2(cx - 6 * s, by * s), Vector2(cx, (by + 4.0) * s), Vector2(cx + 6 * s, by * s), Vector2(cx + 12 * s, 70 * s), Vector2(cx + 17 * s, 56 * s), Vector2(cx + 8 * s, 63 * s), Vector2(cx - 8 * s, 63 * s)]), hair)
	elif not female and (hk >> 5) % 3 == 0 and culture in ["japonic", "sinic"]:
		r.stroke(PackedVector2Array([Vector2(cx - 8 * s, 63 * s), Vector2(cx - 12 * s, 72 * s)]), 1.6 * s, hair)
		r.stroke(PackedVector2Array([Vector2(cx + 8 * s, 63 * s), Vector2(cx + 12 * s, 72 * s)]), 1.6 * s, hair)
	_headgear(r, cx, s, culture, gov, female, hk)
	var img := r.img
	img.resize(w, h, Image.INTERPOLATE_LANCZOS)
	return img

static func _robe(culture: String, gov: String, hk: int) -> Color:
	if gov == "republic" or gov == "merchant_republic":
		return Color("#2b2b33")
	if gov == "theocracy":
		return Color("#8a2b38")
	if gov == "military_government":
		return Color("#3a4a3a")
	match culture:
		"arabic", "iranian", "turkic":
			return [Color("#2f6b4a"), Color("#7a2530"), Color("#2a4a7a")][hk % 3]
		"sinic", "japonic":
			return [Color("#a02030"), Color("#c9a24a"), Color("#2a4a7a")][hk % 3]
		"indic", "southeast_asian":
			return [Color("#c0702a"), Color("#8a2b38"), Color("#2f6b4a")][hk % 3]
		"african":
			return [Color("#c9a24a"), Color("#2f6b4a"), Color("#7a2530")][hk % 3]
	return [Color("#5b1a24"), Color("#22345a"), Color("#3f7a6e"), Color("#4a3a5a")][hk % 4]

static func _headgear(r: FlagRaster, cx: float, s: float, culture: String, gov: String, female: bool, hk: int) -> void:
	var gold := Color("#c9a24a")
	var white := Color("#e9dfc4")
	if culture in ["arabic", "turkic", "iranian", "indic"] and gov != "republic":
		# turban / headcloth
		r.fill_poly(PackedVector2Array([Vector2(cx - 22 * s, 38 * s), Vector2(cx - 16 * s, 22 * s), Vector2(cx, 16 * s), Vector2(cx + 16 * s, 22 * s), Vector2(cx + 22 * s, 38 * s), Vector2(cx + 14 * s, 33 * s), Vector2(cx - 14 * s, 33 * s)]), white)
		r.stroke(PackedVector2Array([Vector2(cx - 18 * s, 30 * s), Vector2(cx, 25 * s), Vector2(cx + 18 * s, 30 * s)]), 1.2 * s, Color("#b9ad8a"))
		if gov.contains("monarchy") or gov == "empire":
			r.fill_poly(_star(Vector2(cx, 27 * s), 4.0 * s), gold)
		return
	if culture == "japonic":
		r.fill_poly(PackedVector2Array([Vector2(cx - 5 * s, 30 * s), Vector2(cx - 3 * s, 12 * s), Vector2(cx + 8 * s, 10 * s), Vector2(cx + 6 * s, 30 * s)]), Color("#1b1a19"))
		return
	if culture == "sinic":
		r.fill_poly(PackedVector2Array([Vector2(cx - 24 * s, 34 * s), Vector2(cx - 12 * s, 24 * s), Vector2(cx + 12 * s, 24 * s), Vector2(cx + 24 * s, 34 * s)]), Color("#1b1a19"))
		r.fill_poly(PackedVector2Array([Vector2(cx - 6 * s, 24 * s), Vector2(cx + 6 * s, 24 * s), Vector2(cx + 4 * s, 16 * s), Vector2(cx - 4 * s, 16 * s)]), gold)
		return
	if gov == "republic" or gov == "merchant_republic" or gov == "military_government":
		r.fill_poly(PackedVector2Array([Vector2(cx - 24 * s, 34 * s), Vector2(cx - 18 * s, 22 * s), Vector2(cx + 18 * s, 22 * s), Vector2(cx + 24 * s, 34 * s), Vector2(cx + 14 * s, 31 * s), Vector2(cx - 14 * s, 31 * s)]), Color("#1b1a19"))
		return
	if gov == "theocracy":
		r.fill_poly(PackedVector2Array([Vector2(cx - 17 * s, 34 * s), Vector2(cx - 12 * s, 12 * s), Vector2(cx, 4 * s), Vector2(cx + 12 * s, 12 * s), Vector2(cx + 17 * s, 34 * s)]), white)
		r.stroke(PackedVector2Array([Vector2(cx - 15 * s, 26 * s), Vector2(cx + 15 * s, 26 * s)]), 1.4 * s, gold)
		return
	# crown for kings/emperors/tribal chiefs
	var top := 30.0
	r.fill_poly(PackedVector2Array([Vector2(cx - 17 * s, 34 * s), Vector2(cx - 18 * s, top * s - 14 * s), Vector2(cx - 9 * s, 26 * s), Vector2(cx - 5 * s, top * s - 18 * s), Vector2(cx, 24 * s), Vector2(cx + 5 * s, top * s - 18 * s), Vector2(cx + 9 * s, 26 * s), Vector2(cx + 18 * s, top * s - 14 * s), Vector2(cx + 17 * s, 34 * s)]), gold)
	r.fill_rect_f(Rect2(cx - 17 * s, 31 * s, 34 * s, 4 * s), gold.darkened(0.2))
	r.circle(Vector2(cx, 33 * s), 1.6 * s, Color("#8a2b38"))

static func _star(c: Vector2, rad: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + float(i) * PI / 5.0
		p.append(c + Vector2(cos(a), sin(a)) * (rad if i % 2 == 0 else rad * 0.45))
	return p

static var _cache: Dictionary = {}

static func texture(key: String, culture: String, gov: String, age: int, female: bool, w: int = 96, h: int = 120) -> ImageTexture:
	var k := "%s|%s|%s|%d|%s|%d" % [key, culture, gov, age / 10, str(female), w]
	if not _cache.has(k):
		if _cache.size() > 200:
			_cache.clear()
		_cache[k] = ImageTexture.create_from_image(render(key, culture, gov, age, female, w, h))
	return _cache[k]
