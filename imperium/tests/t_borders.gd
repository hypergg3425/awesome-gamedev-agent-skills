extends TestCase
## Mesh-based borders (BorderLines + border_line.gdshader) and pooled map text (MapText).

func test_classed_line_mesh_encoding() -> void:
	var a := PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 10)])
	var b := PackedVector2Array([Vector2(20, 0), Vector2(30, 5)])
	var mesh := LineMesh.build([a, b], PackedInt32Array([300, 7]))
	eq(mesh.get_surface_count(), 1, "one surface for all polylines")
	var arr := mesh.surface_get_arrays(0)
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	eq(cols.size(), (3 + 2) * 2, "two vertices per polyline point")
	ok(absf(cols[0].g * 255.0 - 1.0) < 0.5 and absf(cols[0].b * 255.0 - 44.0) < 0.5, "id 300 = 1*256 + 44 in the green/blue channels")
	ok(cols[0].r > 0.99 and cols[1].r < 0.01, "side is 1 / 0 (no negative colours)")
	ok(absf(cols[6].g * 255.0) < 0.5 and absf(cols[6].b * 255.0 - 7.0) < 0.5, "id 7 on the second polyline")

func test_border_chunks_carry_their_entry_ids() -> void:
	## Regression: the ids were appended to a packed-array copy, every vertex colour then said "entry 0" and all borders took its class.
	Defs.use_map_set("classic")
	var geom := Defs.load_geometry()
	var mv := MapView.new()
	mv.size = Vector2(1280, 720)
	mv.setup(geom, Defs.map_meta)
	var seen := {}
	for ch in mv.border_lines._full_chunks:
		var cols: PackedColorArray = ch.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		for i in range(0, cols.size(), 2):
			seen[int(round(cols[i].g * 255.0)) * 256 + int(round(cols[i].b * 255.0))] = true
	ok(seen.size() > geom.borders.size() / 2, "border vertices carry many different entry ids (%d of %d)" % [seen.size(), geom.borders.size()])
	mv.free()

func test_borders_follow_ownership_without_rebuilding_meshes() -> void:
	Defs.use_map_set("classic")
	var geom := Defs.load_geometry()
	var mv := MapView.new()
	mv.size = Vector2(1280, 720)
	mv.setup(geom, Defs.map_meta)
	var bl: BorderLines = mv.border_lines
	ok(bl != null and bl.get_child_count() > 0, "border chunks exist")
	ok(bl.vertex_count > 10000, "borders are meshed (%d vertices)" % bl.vertex_count)
	var meshes_before: Array = []
	for ch in bl._full_chunks:
		meshes_before.append(ch.mesh)
	var mb := MapBorders.new(geom)
	var owners: Array = []
	for i in Defs.province_ids.size():
		owners.append(str(Defs.provinces[Defs.province_ids[i]]["adm0"]))
	var cls := mb.classify(owners)
	eq(cls.size(), geom.borders.size(), "one class per border entry")
	ok(cls.count(BorderLines.CLS_COUNTRY) > 20 and cls.count(BorderLines.CLS_PROVINCE) > 100, "both province and country borders classified")
	eq(cls.count(BorderLines.CLS_FRONT), 0, "no fronts without a front callback")
	mv.set_border_classes(cls)
	var front := mb.classify(owners, func(a: int, b: int) -> bool: return a % 2 == 0)
	ok(front.count(BorderLines.CLS_FRONT) > 0, "front callback marks fronts only between different owners")
	for k in cls.size():
		if cls[k] == BorderLines.CLS_PROVINCE:
			eq(front[k], BorderLines.CLS_PROVINCE, "a border inside one owner is never a front")
			break
	mv.set_border_classes(front)
	for i in bl._full_chunks.size():
		ok(bl._full_chunks[i].mesh == meshes_before[i], "ownership change reuses the mesh")
	mv.free()

func test_map_text_is_shaped_once() -> void:
	var font := ThemeDB.fallback_font
	MapText.flush()
	var n0 := MapText.shaped_total
	for i in 5:
		MapText.width(font, "Constantinople", 14)
		MapText.width(font, "Constantinople", 14)
	eq(MapText.shaped_total - n0, 1, "the same label and size is shaped once")
	MapText.width(font, "Constantinople", 15)
	eq(MapText.shaped_total - n0, 2, "another size is another line")
	ok(MapText.width(font, "Constantinople", 14) > MapText.width(font, "Rome", 14), "width follows the text")
