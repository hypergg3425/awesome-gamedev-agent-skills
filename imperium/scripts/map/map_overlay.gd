extends Control
## Screen-space overlay: country/province/sea labels, army markers, routes, indicators.
## All content is supplied by the campaign controller through `data` (labels, markers, routes).

var view: MapView
var data: Dictionary = {"country_labels": [], "markers": [], "routes": [], "sieges": [], "cities": [], "battles": [], "supply": [], "trade": [], "mode": "political"}
var font: Font
var show_province_labels := true
var show_country_labels := true
var last_draw_usec := 0         # CPU cost of the last _draw (measured by tests/map_shots)
var last_city_glyphs := 0

func _ready() -> void:
	font = ThemeDB.fallback_font

func _draw() -> void:
	if view == null:
		return
	var t0 := Time.get_ticks_usec()
	var z := view.zoom
	var vr := Rect2(Vector2.ZERO, size)
	# sea labels
	if z < MapZoom.SEA_LABEL_MAX:
		for s in Defs.seas:
			var sp: Vector2 = view.world_to_screen(Vector2(s["pos"][0], s["pos"][1]))
			if not vr.grow(-20).has_point(sp):
				continue
			var txt: String = Loc.upper(s["name_tr"] if Loc.lang == "tr" else s["name"])
			var fs := int(clampf(float(s.get("size", 5)) * z * 1.1, 10, 22))
			var w := MapText.width(font, txt, fs)
			MapText.draw(self, font, sp - Vector2(w * 0.5, 0), txt, fs, Color(0.7, 0.8, 0.9, 0.35))
	# country labels
	if show_country_labels and z < MapZoom.COUNTRY_LABEL_MAX:
		for c in data.get("country_labels", []):
			var sp: Vector2 = view.world_to_screen(c["pos"])
			var ext: float = c["extent"] * z
			if ext < 36.0 or not vr.grow(60).has_point(sp):
				continue
			var fs := int(clampf(ext * 0.115, 11, 34))
			var txt: String = c["text"]
			var tw := MapText.width(font, txt, fs)
			var rot: float = c.get("rot", 0.0)
			draw_set_transform(sp, rot, Vector2.ONE)
			MapText.draw(self, font, Vector2(-tw * 0.5, fs * 0.35), txt, fs, Color(0.97, 0.93, 0.82, 0.88), 4, Color(0.05, 0.04, 0.03, 0.55))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# routes
	for r in data.get("routes", []):
		var pts: PackedVector2Array = PackedVector2Array()
		for p in r["points"]:
			pts.append(view.world_to_screen(p))
		if pts.size() >= 2:
			draw_polyline(pts, r.get("color", Color(1, 0.85, 0.3, 0.9)), 3.0, true)
			draw_circle(pts[pts.size() - 1], 5.0, r.get("color", Color(1, 0.85, 0.3, 0.9)))
	# trade routes, supply lines, settlements / infrastructure, battles
	MapMarkerPainter.draw_trade(self, view, data.get("trade", []))
	MapMarkerPainter.draw_supply(self, view, data.get("supply", []))
	# label collision avoidance: tokens are obstacles, then city names (by rank), then province names (below) offer themselves in priority order
	var placer := LabelPlacer.new()
	for t in data.get("markers", []):
		placer.block(ArmyTokenPainter.token_rect(view, t))
	last_city_glyphs = MapMarkerPainter.draw_cities(self, view, font, data.get("cities", []), placer)
	# province labels: bigger provinces win a contested spot; a label that collides everywhere is hidden
	if show_province_labels and z > (MapZoom.PROVINCE_LABEL_MIN_WEB if WebPerf.is_web() else MapZoom.PROVINCE_LABEL_MIN) and not view.moving:
		var shown: Array = []
		for pi in view.n_prov:
			var wpx: float = (view.prov_bbox[pi] as Rect2).size.x * z
			if wpx < 70.0 or view.is_outer(pi):
				continue
			if not vr.has_point(view.world_to_screen(view.prov_center[pi])):
				continue
			if z < 5.0 and Defs.provinces[Defs.province_ids[pi]].get("archipelago", false):
				continue
			shown.append([wpx, pi])
		shown.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
		for e in shown:
			var wpx: float = e[0]
			var sp: Vector2 = view.world_to_screen(view.prov_center[int(e[1])])
			var fs := int(clampf(wpx * 0.075, 10, 17))
			var txt: String = Defs.province_name(Defs.province_ids[int(e[1])]).split(" (")[0]   # long scenario names: short form on the map, full name in panels
			var tw := MapText.width(font, txt, fs)
			var offs := [18.0, 34.0]   # below the token / glyph, else further down
			var cands: Array = []
			for dy in offs:
				cands.append(LabelPlacer.text_rect(font, sp + Vector2(-tw * 0.5, dy), txt, fs, 3))
			var pick := placer.place_first(cands)
			if pick >= 0:
				MapText.draw(self, font, sp + Vector2(-tw * 0.5, offs[pick]), txt, fs, Color(1, 0.97, 0.88, 0.92), 3, Color(0, 0, 0, 0.55))
	MapMarkerPainter.draw_battles(self, view, data.get("battles", []))
	# sieges / fronts
	for s in data.get("sieges", []):
		var sp: Vector2 = view.world_to_screen(s["pos"])
		if vr.grow(10).has_point(sp):
			draw_arc(sp, 14.0, 0, TAU * float(s.get("progress", 0.5)), 24, Color(0.95, 0.35, 0.2), 3.0)
	# army / fleet tokens (banner shields)
	ArmyTokenPainter.draw_tokens(self, view, font, data.get("markers", []))
	last_draw_usec = Time.get_ticks_usec() - t0
