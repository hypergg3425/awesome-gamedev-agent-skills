class_name CampaignMap
extends RefCounted
## Connects the simulation state to the MapView: colours per map mode, borders, fronts,
## labels, army markers, route previews and selection highlights.

var view: MapView
var mode := "political"
var borders: MapBorders
var owners: Array = []
var ctx: Dictionary = {}
var selected := ""
## False on the nation-select preview: no army, fleet, siege or battle marker (and no orders) is drawn, so rivals' forces do not clutter the choice.
var show_armies := true
var preview_route: Array = []
var preview_army := ""
var _label_cache: Array = []
var _label_sig := 0
var _geom: MapGeometry
var _scope_bounds := Rect2()

func attach(v: MapView, geom: MapGeometry) -> void:
	view = v
	_geom = geom
	borders = MapBorders.new(geom)
	var pts: Array = []
	for pid in Defs.province_ids:
		pts.append(Vector2((Defs.provinces[pid]["label"] as Array)[0], (Defs.provinces[pid]["label"] as Array)[1]))
	v.set_label_points(pts)

## Fog of war applies when the setting is on and the viewer is a live human player (not an observer / AI-only run).
func fog_on() -> bool:
	return Game.has_state() and VisionSystem.fog_active(Game.state, Game.active_player, VisionSystem.setting_on())

func color_of(cid: String, fallback: Color = Color(0.4, 0.4, 0.4)) -> Color:
	return MapModes.country_color(Game.state, cid, fallback)

## Recolour everything from the current state.
func refresh() -> void:
	if view == null or not Game.has_state():
		return
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	owners.clear()
	ctx = MapModes.context(s, me, mode, fog_on())
	var outer := _sync_scope(s)
	for i in Defs.province_ids.size():
		var pid: String = Defs.province_ids[i]
		owners.append(s["provinces"][pid]["owner"])
		if outer[i] != 0:   # frozen backdrop: one dimmed flat colour per polity, whatever the map mode
			var oc := MapModes.country_color(s, str(s["provinces"][pid]["owner"]), MapModes.NO_OWNER)
			view.set_base_color(i, oc.lerp(Color(0.40, 0.41, 0.42), 0.62).darkened(0.22))
			continue
		var col := MapModes.color(mode, s, pid, ctx)
		var shade := 0.94 + 0.08 * float(hash(pid) % 100) / 100.0
		view.set_base_color(i, Color(col.r * shade, col.g * shade, col.b * shade))
	apply_highlights()
	_rebuild_borders(s)
	_update_overlay(s)

## Pushes the regional scope (outer flags, camera limits) to the view; returns the per-province outer flags.
func _sync_scope(s: Dictionary) -> PackedByteArray:
	var mask := PackedByteArray()
	mask.resize(Defs.province_ids.size())
	if RegionScope.is_regional(s):
		for i in Defs.province_ids.size():
			if bool(s["provinces"][Defs.province_ids[i]].get("outer", false)):
				mask[i] = 1
	var bounds := _theatre_bounds(s, mask) if RegionScope.is_regional(s) else Rect2()
	if bounds != _scope_bounds:
		_scope_bounds = bounds
		view.set_scope(bounds, mask)
		view.fit_world()
	else:
		view.outer_mask = mask
	return mask

## Camera rectangle of a regional theatre: the 3rd..97th percentile of the province centres (a few overseas holdings must not stretch the
## camera over half the world) plus a margin of the median province width, and always every province of the players.
func _theatre_bounds(s: Dictionary, mask: PackedByteArray) -> Rect2:
	var xs := PackedFloat32Array()
	var ys := PackedFloat32Array()
	var widths := PackedFloat32Array()
	for i in mask.size():
		if mask[i] == 0:
			var c: Vector2 = view.prov_center[i]
			xs.append(c.x)
			ys.append(c.y)
			widths.append((view.prov_bbox[i] as Rect2).size.x)
	if xs.is_empty():
		return Rect2()
	xs.sort()
	ys.sort()
	widths.sort()
	var n := xs.size()
	var lo := int(float(n) * 0.03)
	var hi := n - 1 - lo
	var margin := maxf(widths[n / 2], 30.0)
	var r := Rect2(Vector2(xs[lo], ys[lo]), Vector2(xs[hi] - xs[lo], ys[hi] - ys[lo])).grow(margin)
	for pl in s["players"]:
		for pid in GS.owned(s, str(pl)):
			r = r.merge(Rect2(view.prov_center[Defs.province_index[pid]], Vector2.ZERO).grow(margin))
	return r

func apply_highlights() -> void:
	if view == null:
		return
	view.clear_highlights()
	var s: Dictionary = Game.state
	if selected != "" and Defs.province_index.has(selected):
		view.set_hi_color(Defs.province_index[selected], Color(1.0, 0.92, 0.5, 0.42))
		for nb in Defs.neighbors(selected):
			view.set_hi_color(Defs.province_index[nb], Color(1, 1, 1, 0.13))
	for pid in preview_route:
		if Defs.province_index.has(pid):
			view.set_hi_color(Defs.province_index[pid], Color(0.4, 0.8, 1.0, 0.32))
	view.push_colors()

func _rebuild_borders(s: Dictionary) -> void:
	var front := func(a: int, b: int) -> bool:
		var ca: String = s["provinces"][Defs.province_ids[a]]["controller"]
		var cb2: String = s["provinces"][Defs.province_ids[b]]["controller"]
		return ca != cb2 and GS.at_war(s, ca, cb2)
	view.set_border_classes(borders.classify(owners, front, view.outer_mask))

func _label_signature(s: Dictionary) -> int:
	var h := 7
	for pid in Defs.province_ids:
		h = (h * 31 + hash(s["provinces"][pid]["owner"])) & 0x7fffffff
	return h

func _country_labels(s: Dictionary) -> Array:
	var sig := _label_signature(s)
	if sig == _label_sig and not _label_cache.is_empty():
		return _label_cache
	_label_sig = sig
	var out: Array = []
	for cid in GS.alive_countries(s):
		var owned := GS.owned(s, cid)
		if owned.is_empty():
			continue
		# largest landmass cluster of the country
		var by_land := {}
		for pid in owned:
			var lm := int(Defs.provinces[pid]["landmass"])
			if not by_land.has(lm):
				by_land[lm] = []
			by_land[lm].append(pid)
		var best: Array = []
		var ba := -1.0
		for lm in by_land:
			var a := 0.0
			for pid in by_land[lm]:
				a += float(Defs.provinces[pid]["area_km2"])
			if a > ba:
				ba = a
				best = by_land[lm]
		var r := Rect2()
		var first := true
		var wsum := Vector2.ZERO
		var wt := 0.0
		for pid in best:
			var i: int = Defs.province_index[pid]
			var bb: Rect2 = view.prov_bbox[i]
			r = bb if first else r.merge(bb)
			first = false
			var w := float(Defs.provinces[pid]["area_km2"])
			wsum += view.prov_center[i] * w
			wt += w
		var center := wsum / maxf(wt, 1.0)
		out.append({"text": Loc.tx(s["countries"][cid]["short"]), "pos": center, "extent": maxf(r.size.x, r.size.y * 1.4), "cid": cid})
	_label_cache = out
	return out

func _update_overlay(s: Dictionary) -> void:
	var ov := view.overlay
	var me: String = Game.active_player
	ov.show_country_labels = true
	ov.show_province_labels = bool(Settings.get_value("map_labels"))
	ov.data["country_labels"] = _country_labels(s) if bool(Settings.get_value("map_labels")) else []
	# army markers: one token per (province, owner); foreign ones only where the fog of war lets the player see
	var markers: Array = []
	var sieges: Array = []
	var fog := fog_on()
	if show_armies and bool(Settings.get_value("army_markers")):
		markers = MapMarkers.army_tokens(s, me, Game.selected_army, view.prov_center, fog)
	for pid in Defs.province_ids:
		var sg: Variant = s["provinces"][pid].get("siege")
		if show_armies and sg != null and not (fog and not VisionSystem.is_visible(s, me, pid)):
			sieges.append({"pos": view.prov_center[Defs.province_index[pid]], "progress": clampf(float(sg["progress"]), 0.0, 1.0)})
	ov.data["markers"] = markers
	ov.data["cities"] = MapMarkers.cities(s, view.prov_center)
	ov.data["battles"] = MapMarkers.battles(s, view.prov_center, me if fog else "") if show_armies else []
	ov.data["supply"] = MapMarkers.supply_lines(s, me, view.prov_center) if mode in ["supply", "military"] else []
	ov.data["trade"] = MapMarkers.trade_routes(s, view.prov_center) if mode == "trade" else []
	ov.data["mode"] = mode
	view.water_layer.set_tint(MapMarkers.sea_tint(s, ctx) if mode == "naval" else [])
	ov.data["sieges"] = sieges
	var routes: Array = []
	# orders of the player's armies
	for aid in (GS.armies_of(s, me) if show_armies else []):
		var a2: Dictionary = s["armies"][aid]
		if not (a2["path"] as Array).is_empty() and a2["loc"] != "":
			var pts: Array = [view.prov_center[Defs.province_index[a2["loc"]]]]
			for pid in a2["path"]:
				pts.append(view.prov_center[Defs.province_index[pid]])
			routes.append({"points": pts, "color": Color(1, 0.85, 0.3, 0.9) if aid != Game.selected_army else Color(0.5, 0.9, 1, 1)})
	if not preview_route.is_empty() and preview_army != "" and s["armies"].has(preview_army):
		var a3: Dictionary = s["armies"][preview_army]
		if a3["loc"] != "":
			var pts2: Array = [view.prov_center[Defs.province_index[a3["loc"]]]]
			for pid in preview_route:
				pts2.append(view.prov_center[Defs.province_index[pid]])
			routes.append({"points": pts2, "color": Color(0.4, 0.9, 1.0, 1.0)})
	ov.data["routes"] = routes
	ov.queue_redraw()

func select(pid: String) -> void:
	selected = pid
	apply_highlights()
	if view and view.overlay:
		view.overlay.queue_redraw()

func set_preview(aid: String, route: Array) -> void:
	preview_army = aid
	preview_route = route
	apply_highlights()
	_update_overlay(Game.state)
