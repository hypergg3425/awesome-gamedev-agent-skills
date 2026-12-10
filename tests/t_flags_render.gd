class_name TFlagsRender
extends TestCase
## Every flag in the library, rendered from its data, must be a real picture: not blank, not one flat colour, not the grey
## "could not load" fallback. Image flags must decode from the plain PNG bytes (importer=keep), which also holds in an exported pack
## (tools/pack_test.sh runs this suite from a .pck). Cache regression: textures evicted from FlagLib stay alive while a view holds them.

const SIZES: Array[Vector2i] = [Vector2i(96, 64), Vector2i(32, 21)]

static func stats(img: Image) -> Dictionary:
	var n := 0
	var sum := Vector3.ZERO
	var sq := Vector3.ZERO
	var grey := 0
	var white := 0
	for y in range(0, img.get_height(), 1):
		for x in range(0, img.get_width(), 1):
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			n += 1
			var v := Vector3(c.r, c.g, c.b)
			sum += v
			sq += v * v
			if absf(c.r - 0.5) < 0.01 and absf(c.g - 0.5) < 0.01 and absf(c.b - 0.5) < 0.01:
				grey += 1
			if c.r > 0.99 and c.g > 0.99 and c.b > 0.99:
				white += 1
	var m := sum / maxf(n, 1.0)
	var vr := sq / maxf(n, 1.0) - m * m
	return {"n": n, "std": sqrt(maxf(vr.x + vr.y + vr.z, 0.0)), "grey": float(grey) / maxf(n, 1.0), "white": float(white) / maxf(n, 1.0)}

## Empty string when the image looks like a real flag.
static func blank_reason(img: Image) -> String:
	var st := stats(img)
	if int(st["n"]) < 20:
		return "no opaque pixels"
	if float(st["grey"]) > 0.5:
		return "grey fallback"
	if float(st["white"]) > 0.97:
		return "plain white"
	if float(st["std"]) < 0.02:
		return "uniform (std %.3f)" % float(st["std"])
	return ""

func test_every_library_flag_renders_a_picture() -> void:
	var lib := FlagLib.library()
	ok(lib.size() > 250, "library has %d flags" % lib.size())
	for id in lib:
		for sz in SIZES:
			var img := FlagLib.render_image({"ref": id}, Color.GRAY, sz.x, sz.y)
			var why := blank_reason(img)
			ok(why == "", "flag %s at %s: %s" % [id, str(sz), why])

func test_image_flags_decode_from_plain_bytes() -> void:
	var n := 0
	for id in FlagLib.library():
		var path := FlagLib.image_of({"ref": id})
		if path == "":
			continue
		n += 1
		var src := FlagPaint.load_flag_source(path)
		ok(src != null and src.get_width() >= 8, "%s decodes from %s" % [id, path])
	ok(n >= 40, "%d image flags checked" % n)

func test_scenario_countries_all_render() -> void:
	for sid in ["modern_world", "world_1444"]:
		var sc := TestCase.scenario(sid)
		if sc.is_empty():
			continue
		var bad := 0
		for c in (sc.get("countries", {}) as Dictionary).values():
			var cd: Dictionary = c
			var img := FlagLib.render_image(cd.get("flag", {}), Util.color_from(cd.get("color", "#888")), 54, 36)
			if blank_reason(img) != "":
				bad += 1
		eq(bad, 0, "%s: countries with a blank flag" % sid)

func test_cache_eviction_keeps_held_textures() -> void:
	FlagLib.clear_cache()
	var held := FlagLib.texture({"ref": "tur"}, Color.RED, 54, 36)
	var rid := held.get_rid()
	var ids: Array = FlagLib.library().keys()
	for i in FlagLib.MAX_CACHE + 5:
		FlagLib.texture({"ref": ids[i % ids.size()]}, Color.GRAY, 20 + i % 70, 14 + i % 40)
	ok(held.get_rid() == rid and held.get_width() == 54, "held texture survives cache eviction")
	ok(blank_reason(held.get_image()) == "", "held texture still holds the flag pixels")
