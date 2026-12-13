extends TestCase
## Map label collision avoidance (LabelPlacer) and the touch area of army / ghost tokens (ArmyTokenPainter.hit_pid / tap_radius).

func test_placer_blocks_overlap_and_allows_touching() -> void:
	var p := LabelPlacer.new()
	ok(p.try_place(Rect2(100, 100, 60, 12)), "first label is placed")
	ok(not p.try_place(Rect2(130, 104, 60, 12)), "an overlapping label is rejected")
	ok(p.try_place(Rect2(160, 100, 40, 12)), "a label that only touches the edge is allowed")
	ok(p.try_place(Rect2(100, 140, 60, 12)), "a distant label is placed")
	ok(p.is_free(Rect2(1000, 1000, 50, 12)), "far away is free (hash grid cells do not leak)")

func test_placer_picks_first_free_candidate_and_hides_when_all_blocked() -> void:
	var p := LabelPlacer.new()
	p.block(Rect2(0, 0, 100, 20))   # an army token
	var cands := [Rect2(10, 5, 50, 12), Rect2(110, 5, 50, 12)]
	eq(p.place_first(cands), 1, "the second anchor is used when the first sits on the token")
	eq(p.place_first(cands), -1, "both anchors taken now: the label is hidden")
	ok(not p.is_free(Rect2(110, 5, 50, 12)), "a placed label is an obstacle for lower priority ones")

func test_text_rect_covers_the_drawn_string() -> void:
	var font := ThemeDB.fallback_font
	var r := LabelPlacer.text_rect(font, Vector2(50, 80), "Havana", 11, 3)
	ok(r.size.x >= MapText.width(font, "Havana", 11), "rect is at least as wide as the text")
	ok(r.has_point(Vector2(52, 78)) and r.position.y < 80.0, "baseline anchor lies inside, ascent above it")

func test_token_touch_area_is_larger_than_the_drawn_ghost() -> void:
	Defs.use_map_set("classic")
	var geom := Defs.load_geometry()
	var mv := MapView.new()
	mv.size = Vector2(854, 393)
	mv.setup(geom, Defs.map_meta)
	mv.focus_on(mv.bounds.get_center(), 3.0, false)
	var pid: String = str(Defs.province_ids[0])
	var pos: Vector2 = Defs.provinces[pid]["centroid"] as Vector2 if Defs.provinces[pid]["centroid"] is Vector2 else Vector2(Defs.provinces[pid]["centroid"][0], Defs.provinces[pid]["centroid"][1])
	mv.focus_on(pos, 3.0, false)
	var ghost := {"pid": pid, "pos": pos, "ghost": true, "slot": 0, "slots": 1, "owner": "X", "n": 0.0, "naval": false, "color": Color.RED}
	var drawn := ArmyTokenPainter.token_rect(mv, ghost)
	var rad := ArmyTokenPainter.tap_radius(mv.zoom)
	ok(rad >= 26.0, "touch radius is at least 26 px (%f)" % rad)
	ok(rad * 2.0 > drawn.size.x + 8.0, "the touch area (%f) is clearly bigger than the drawn token (%f)" % [rad * 2.0, drawn.size.x])
	var centre := mv.world_to_screen(pos)
	eq(ArmyTokenPainter.hit_pid(mv, [ghost], centre + Vector2(rad - 8.0, 0), rad), pid, "a tap just inside the invisible area hits the ghost")
	eq(ArmyTokenPainter.hit_pid(mv, [ghost], centre + Vector2(rad + 30.0, 0), rad), "", "a tap well outside does not")
	ok(ArmyTokenPainter.tap_radius(0.3) < rad, "dots at far zoom use a smaller area")
	mv.free()
