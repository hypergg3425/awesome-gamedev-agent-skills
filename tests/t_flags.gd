extends TestCase
## Flag system: every country of every scenario has a valid, renderable historical/heraldic/generic flag.

const KINDS := ["historical", "heraldic_approx", "generic"]

func _spec_valid(spec: Dictionary) -> bool:
	if spec.has("image"):
		return ResourceLoader.exists(str(spec["image"]))
	if not (spec.get("ops") is Array) or (spec["ops"] as Array).is_empty():
		return false
	for op in _all_ops(spec["ops"]):
		var o: Array = op
		if str(o[0]) == "ch" and not FlagCharges.exists(str(o[1])):
			return false
	return true

func _all_ops(ops: Array) -> Array:
	var out: Array = []
	for op in ops:
		out.append(op)
		if str(op[0]) == "region":
			out.append_array(_all_ops(op[5]))
	return out

func _distinct_colours(img: Image) -> int:
	var seen := {}
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			seen[img.get_pixel(x, y).to_html()] = true
	return seen.size()

func test_every_country_has_a_valid_flag() -> void:
	var n := 0
	for sid in Defs.all_scenarios():
		var def: Dictionary = Defs.all_scenarios()[sid]
		for tag in def["countries"]:
			var c: Dictionary = def["countries"][tag]
			n += 1
			ok(c["flag"].has("ref") and FlagLib.has_ref(str(c["flag"]["ref"])), "%s/%s flag ref exists" % [sid, tag])
			ok(str(c.get("flag_kind", "")) in KINDS, "%s/%s has flag_kind" % [sid, tag])
			eq(FlagLib.kind_of(c["flag"]), str(c.get("flag_kind", "")), "%s/%s flag_kind matches library" % [sid, tag])
	ok(n >= 800, "all scenario countries covered (%d)" % n)

func test_library_specs_and_rendering() -> void:
	var lib := FlagLib.library()
	ok(lib.size() > 100, "library has flags (%d)" % lib.size())
	for id in lib:
		var spec: Dictionary = lib[id]
		ok(_spec_valid(spec), "%s spec valid (ops, known charges)" % id)
		ok(str(spec.get("kind", "")) in KINDS, "%s kind" % id)
		var small := FlagPaint.render(spec, 46, 31)
		ok(small.get_width() == 46 and small.get_height() == 31, "%s small size" % id)
		var hoist := small.get_pixel(int(46.0 * (0.5 - 0.5 * minf(1.0, float(spec.get("ar", 1.5)) / 1.5))) + 2, 15)
		ok(hoist.a > 0.9 or spec.has("image"), "%s hoist opaque" % id)
		ok(_distinct_colours(FlagPaint.render(spec, 96, 64)) >= 1, "%s renders" % id)

func test_rich_flags_are_not_flat() -> void:
	for id in ["fr_modern", "eng_quartered_modern", "ven_lion", "byz_palaiologos", "qing_dragon_tri", "usa_1896", "hre_eagle2", "kor_taegukgi"]:
		var img := FlagPaint.render(FlagLib.library()[id], 96, 64)
		ok(_distinct_colours(img) >= 4, "%s has several colours" % id)

func test_shapes_cut_corners() -> void:
	var img := FlagPaint.render(FlagLib.library()["maratha"], 96, 64)
	ok(img.get_pixel(94, 2).a < 0.2, "pennant top-right is transparent")
	ok(img.get_pixel(5, 32).a > 0.9, "pennant hoist is opaque")

func test_legacy_and_generic_specs() -> void:
	var legacy := {"p": "hstripes", "c": ["#1f3a93", "#ffffff"], "charge": "star"}
	var img := FlagLib.render_image(legacy, Color.GRAY, 46, 31)
	ok(_distinct_colours(img) >= 2, "legacy flag renders")
	var g := FlagLib.generic(Color("#336699"), "cross", "lion")
	ok(_spec_valid(g), "generic editor spec valid")
	ok(_distinct_colours(FlagLib.render_image(g, Color.GRAY, 46, 31)) >= 2, "generic renders")
	ok(_distinct_colours(FlagLib.render_image({}, Color.RED, 46, 31)) >= 1, "empty flag falls back to colour")
	ok(FlagLib.texture({"ref": "fr_modern"}, Color.GRAY, 46, 31) == FlagLib.texture({"ref": "fr_modern"}, Color.GRAY, 46, 31), "texture cache hit")

func test_charge_library() -> void:
	for n in FlagCharges.names():
		ok(not FlagCharges.layers(str(n)).is_empty(), "charge %s has geometry" % n)

func test_unit_art_and_portraits() -> void:
	for uid in Defs.units:
		ok(UnitArt.texture(str(uid)) != null, "unit %s has an illustration" % uid)
	var a := PortraitPaint.render("Test|House", "latin", "feudal_kingdom", 40, false)
	var b := PortraitPaint.render("Other|House", "arabic", "absolute_monarchy", 60, false)
	eq(a.get_size(), Vector2i(96, 120), "portrait size")
	ok(a.get_data() != b.get_data(), "portraits differ by culture/name")
	ok(PortraitPaint.render("Test|House", "latin", "feudal_kingdom", 40, false).get_data() == a.get_data(), "portrait deterministic")
