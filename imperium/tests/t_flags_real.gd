extends TestCase
## Verified real flags (WS-Y2): every image flag has a manifest entry with an existing file and an allowed licence, every
## generated emblem is a documented verified-absent case, distinct polities do not share a picture unless it is the same real flag.

const MANIFEST := "res://data/flags_sources.json"

var _man: Dictionary = {}

func _manifest() -> Dictionary:
	if _man.is_empty():
		_man = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	return _man

func _image_flags() -> Dictionary:
	var out := {}
	var lib := FlagLib.library()
	for id in lib:
		if (lib[id] as Dictionary).has("image"):
			out[id] = lib[id]
	return out

func test_manifest_shape() -> void:
	var m := _manifest()
	ok(m.has("licence_allow") and (m["licence_allow"] as Array).size() >= 5, "licence allow-list present")
	var pol: Dictionary = m["polities"]
	ok(pol.size() > 250, "manifest covers %d polities" % pol.size())
	var real := 0
	var absent := 0
	for pid in pol:
		var e: Dictionary = pol[pid]
		if e.has("image"):
			real += 1
		else:
			absent += 1
			ok(bool(e.get("verified_absent", false)), "%s has no image so must be verified_absent" % pid)
			ok(str(e.get("reason", "")) != "" and (e.get("searched", []) as Array).size() >= 1, "%s records reason and searched URLs" % pid)
	ok(real >= 60, "%d polities with a verified image" % real)
	ok(absent > 100, "%d verified-absent polities" % absent)

func test_every_real_image_has_provenance_and_allowed_licence() -> void:
	var m := _manifest()
	var allow: Array = m["licence_allow"]
	var pol: Dictionary = m["polities"]
	for pid in pol:
		var e: Dictionary = pol[pid]
		if not e.has("image"):
			continue
		ok(FileAccess.file_exists("res://" + str(e["image"])), "%s: image file exists" % pid)
		ok(str(e["licence"]) in allow, "%s: licence '%s' is allowed" % [pid, e["licence"]])
		ok(str(e["commons_url"]).begins_with("https://commons.wikimedia.org/wiki/File:"), "%s: Commons file page" % pid)
		ok(str(e["author"]) != "" and str(e["retrieved"]) != "", "%s: author and retrieval date" % pid)
		ok(str(e["status"]) in ["documented", "conventional", "heraldic"], "%s: status of a real image" % pid)

func test_library_image_flags_match_manifest() -> void:
	var pol: Dictionary = _manifest()["polities"]
	var imgs := _image_flags()
	ok(imgs.size() >= 40, "%d image flags in the library" % imgs.size())
	for id in imgs:
		var pid := str(id).trim_prefix("img_")
		ok(pol.has(pid) and (pol[pid] as Dictionary).has("image"), "%s has a manifest entry with an image" % id)
		if pol.has(pid):
			eq(str(imgs[id]["image"]), "res://" + str(pol[pid]["image"]), "%s image path" % id)
			eq(str(imgs[id]["status"]), str(pol[pid]["status"]), "%s status" % id)

func test_non_generated_flags_are_painted_or_verified() -> void:
	var lib := FlagLib.library()
	for id in lib:
		var st := str(lib[id]["status"])
		if st == "generated":
			ok(not (lib[id] as Dictionary).has("image"), "%s generated has no image" % id)
		elif (lib[id] as Dictionary).has("image"):
			ok(str(id).begins_with("img_"), "%s image flag id" % id)

func test_every_generated_country_is_verified_absent() -> void:
	var missing: Array = []
	var n := 0
	for sid in Defs.all_scenarios():
		var def: Dictionary = Defs.all_scenarios()[sid]
		for tag in def["countries"]:
			var c: Dictionary = def["countries"][tag]
			if str(c.get("flag_status", "")) != "generated":
				continue
			n += 1
			if not FlagLib.verified_absent(c["flag"]):
				missing.append("%s/%s" % [sid, tag])
	ok(n > 100, "%d generated entries" % n)
	eq(missing, [], "generated entries that were not verified absent")

func test_distinct_polities_do_not_share_a_picture() -> void:
	var pol: Dictionary = _manifest()["polities"]
	var seen := {}
	for pid in pol:
		var e: Dictionary = pol[pid]
		if not e.has("image"):
			continue
		var im := FlagPaint.load_flag_source("res://" + str(e["image"]))
		ok(im != null, "%s loads" % pid)
		if im == null:
			continue
		var h := hash(im.get_data())
		if seen.has(h):
			eq(str(pol[seen[h]]["commons_file"]), str(e["commons_file"]), "%s and %s share a picture" % [seen[h], pid])
		seen[h] = pid

func test_images_render_crisp_and_undistorted() -> void:
	var imgs := _image_flags()
	for id in imgs:
		var spec: Dictionary = imgs[id]
		var tex := FlagPaint.load_flag_source(str(spec["image"]))
		ok(tex.get_width() <= 256 and tex.get_height() <= 256, "%s texture <= 256 px" % id)
		near(float(spec["ar"]), float(tex.get_width()) / float(tex.get_height()), 0.01, "%s stored aspect" % id)
		for size in [Vector2i(54, 36), Vector2i(160, 107)]:
			var img := FlagPaint.render(spec, size.x, size.y)
			eq(img.get_size(), size, "%s render size" % id)
			var r := _opaque_rect(img)
			var want := float(spec["ar"])
			var got := float(r.size.x) / float(maxi(r.size.y, 1))
			ok(absf(got - want) / want < 0.12, "%s keeps aspect at %dx%d (%.2f vs %.2f)" % [id, size.x, size.y, got, want])
		var colours := {}
		var big := FlagPaint.render(spec, 160, 107)
		for y in range(0, 107, 3):
			for x in range(0, 160, 3):
				colours[big.get_pixel(x, y).to_html()] = true
		ok(colours.size() >= 3 or bool(spec.get("plain", false)), "%s is not a flat rectangle unless it is a documented plain flag" % id)

func _opaque_rect(img: Image) -> Rect2i:
	var r := img.get_used_rect()
	return r
