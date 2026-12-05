class_name MapImportLoader
extends RefCounted
## Custom map import: turns a GeoJSON FeatureCollection (Polygon / MultiPolygon features, WGS84 lon/lat) into a map set under
## user://maps/<id>/ in the same format as data/map: provinces.json, geometry.bin, seas.json, map_meta.json (+ empty features.json).
##
## Feature properties: id (required, [a-z0-9_]+, unique), name_en / name (display), name_tr, terrain (Const terrain id),
## optional adm0, culture, coastal (bool override), pop_m (millions), fert / iron / stone / coal / wood / lux.
## A feature with properties.sea = true is a named sea (not a province). Without one a single surrounding sea is created.
## Steps: validate -> project (Miller, like the built-in maps) -> simplify (borders shared with a neighbour stay exact) ->
## adjacency from shared edges -> triangulate -> write. Errors abort the import; warnings are reported and the import continues.
## Messages are "KEY" or "KEY:detail" strings; the editor shows Loc.t(KEY) followed by the detail.

const USER_DIR := "user://maps"
const TERRAINS := ["plains", "hills", "mountains", "forest", "desert", "jungle", "marsh", "steppe", "arctic"]
const CULTURES := ["latin", "germanic", "slavic", "hellenic", "magyar_finnic", "turkic", "arabic", "iranian", "caucasian", "indic", "sinic", "japonic",
	"southeast_asian", "african", "native_american", "latin_american", "oceanian", "native"]
const TERRAIN_RES := {
	"mountains": [0.24, 0.55, 0.81, 0.18, 0.38, 0.15], "hills": [0.56, 0.37, 0.53, 0.22, 0.49, 0.24], "desert": [0.18, 0.16, 0.22, 0.04, 0.01, 0.16],
	"plains": [0.83, 0.14, 0.16, 0.19, 0.29, 0.28], "steppe": [0.52, 0.12, 0.18, 0.10, 0.12, 0.27], "marsh": [0.76, 0.16, 0.16, 0.13, 0.30, 0.40],
	"forest": [0.54, 0.22, 0.17, 0.31, 0.85, 0.18], "jungle": [0.55, 0.11, 0.16, 0.06, 0.88, 0.45], "arctic": [0.15, 0.15, 0.18, 0.04, 0.20, 0.18]}
const MAX_PROVINCES := 1500
const SIMPLIFY_TOLERANCE := 1.5       # map units (0.15 degrees)
const MIN_RING_AREA := 0.05           # map units squared; smaller pieces are dropped as slivers
const SEA_LINK_MAX_KM := 1800.0
const SEA_LINKS_PER_PROVINCE := 3

static func sanitize_id(raw: String) -> String:
	var s := raw.to_lower().strip_edges().replace(" ", "_").replace("-", "_")
	var out := ""
	for ch in s:
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") or ch == "_":
			out += ch
	return out

static func user_set_dir(set_id: String) -> String:
	return "%s/%s" % [USER_DIR, set_id]

## Sets already imported (ids).
static func list_sets() -> Array:
	var out: Array = []
	var d := DirAccess.open(USER_DIR)
	if d != null:
		for sub in d.get_directories():
			if FileAccess.file_exists("%s/%s/map_meta.json" % [USER_DIR, sub]):
				out.append(sub)
	out.sort()
	return out

static func import_file(path: String, set_id: String = "") -> Dictionary:
	if not FileAccess.file_exists(path):
		return _fail(["IMP_ERR_NO_FILE:" + path])
	var id := set_id if set_id != "" else sanitize_id(path.get_file().get_basename())
	return import_text(FileAccess.get_file_as_string(path), id, path.get_file())

static func import_text(text: String, set_id: String, source_name: String = "") -> Dictionary:
	var id := sanitize_id(set_id)
	if id == "" or Defs.MAP_DIRS.has(id):
		return _fail(["IMP_ERR_BAD_SET_ID:" + set_id])
	var parser := JSON.new()
	if parser.parse(text) != OK:
		return _fail(["IMP_ERR_JSON:line %d: %s" % [parser.get_error_line(), parser.get_error_message()]])
	var parsed := parse_collection(parser.data)
	var errors: Array = parsed["errors"]
	var warnings: Array = parsed["warnings"]
	if not errors.is_empty():
		return {"ok": false, "id": id, "errors": errors, "warnings": warnings}
	var built := _build(parsed["provinces"], parsed["seas"], source_name, warnings)
	if not (built["errors"] as Array).is_empty():
		return {"ok": false, "id": id, "errors": built["errors"], "warnings": warnings}
	var dir := user_set_dir(id)
	var wr := _write_set(dir, id, built, source_name)
	if not wr.is_empty():
		return {"ok": false, "id": id, "errors": [wr], "warnings": warnings}
	Defs.register_user_map_set(id, dir)
	return {"ok": true, "id": id, "dir": dir, "provinces": (built["records"] as Array).size(), "seas": (built["seas_out"] as Array).size(),
		"errors": [], "warnings": warnings}

static func _fail(errs: Array) -> Dictionary:
	return {"ok": false, "id": "", "errors": errs, "warnings": []}

## Structural validation + extraction. Returns {provinces: [{id, props, polys: [PackedVector2Array lon/lat outer rings]}], seas, errors, warnings}.
static func parse_collection(data: Variant) -> Dictionary:
	var errors: Array = []
	var warnings: Array = []
	var provinces: Array = []
	var seas: Array = []
	if not (data is Dictionary) or str((data as Dictionary).get("type", "")) != "FeatureCollection" or not ((data as Dictionary).get("features") is Array):
		return {"provinces": provinces, "seas": seas, "errors": ["IMP_ERR_NOT_COLLECTION"], "warnings": warnings}
	var seen := {}
	var idx := -1
	for ft in (data as Dictionary)["features"]:
		idx += 1
		if not (ft is Dictionary) or not ((ft as Dictionary).get("geometry") is Dictionary):
			errors.append("IMP_ERR_NO_GEOMETRY:#%d" % idx)
			continue
		var props: Dictionary = (ft as Dictionary).get("properties", {}) if (ft as Dictionary).get("properties") is Dictionary else {}
		var geom: Dictionary = (ft as Dictionary)["geometry"]
		var gtype := str(geom.get("type", ""))
		var rings_in: Array = []
		var holes := 0
		if gtype == "Polygon" and geom.get("coordinates") is Array:
			rings_in = [geom["coordinates"]]
		elif gtype == "MultiPolygon" and geom.get("coordinates") is Array:
			rings_in = geom["coordinates"]
		else:
			errors.append("IMP_ERR_GEOMETRY_TYPE:#%d %s" % [idx, gtype])
			continue
		var is_sea := bool(props.get("sea", false))
		var pid := sanitize_id(str(props.get("id", "")))
		if not is_sea:
			if pid == "":
				errors.append("IMP_ERR_NO_ID:#%d" % idx)
				continue
			if str(props.get("id", "")) != pid:
				warnings.append("IMP_WARN_ID_CLEANED:%s -> %s" % [str(props.get("id", "")), pid])
			if seen.has(pid):
				errors.append("IMP_ERR_DUP_ID:" + pid)
				continue
			seen[pid] = true
		var polys: Array = []
		var bad := false
		for poly in rings_in:
			if not (poly is Array) or (poly as Array).is_empty():
				bad = true
				continue
			var ring_pts := _read_ring((poly as Array)[0])
			if ring_pts.size() < 3:
				errors.append("IMP_ERR_RING:%s" % (pid if pid != "" else "#%d" % idx))
				bad = true
				continue
			if (poly as Array).size() > 1:
				holes += (poly as Array).size() - 1
			polys.append(ring_pts)
		if bad or polys.is_empty():
			continue
		if holes > 0:
			warnings.append("IMP_WARN_HOLES:%s (%d)" % [pid, holes])
		var entry := {"id": pid, "props": props, "polys": polys}
		if is_sea:
			seas.append(entry)
		else:
			provinces.append(entry)
	if provinces.size() < 2 and errors.is_empty():
		errors.append("IMP_ERR_TOO_FEW:%d" % provinces.size())
	if provinces.size() > MAX_PROVINCES:
		errors.append("IMP_ERR_TOO_MANY:%d" % provinces.size())
	return {"provinces": provinces, "seas": seas, "errors": errors, "warnings": warnings}

static func _read_ring(raw: Variant) -> PackedVector2Array:
	var out := PackedVector2Array()
	if not (raw is Array):
		return out
	for c in raw:
		if not (c is Array) or (c as Array).size() < 2:
			return PackedVector2Array()
		var lon := float(c[0])
		var lat := float(c[1])
		if is_nan(lon) or is_nan(lat) or absf(lon) > 180.0 or absf(lat) > 90.0:
			return PackedVector2Array()
		out.append(Vector2(lon, lat))
	return MapImportGeom.open_ring(out)

static func _build(prov_in: Array, seas_in: Array, source_name: String, warnings: Array) -> Dictionary:
	var errors: Array = []
	var n := prov_in.size()
	# 1. projection + shared-edge table (original, unsimplified rings)
	var proj_rings: Array = []     # per province: Array of PackedVector2Array (map units)
	var edge_owner := {}           # edge key -> Array of province indices
	for i in n:
		var rings: Array = []
		for ll in prov_in[i]["polys"]:
			var r := PackedVector2Array()
			for p in ll:
				r.append(MapImportGeom.project(p.x, p.y))
			if absf(MapImportGeom.area_of(r)) < MIN_RING_AREA:
				warnings.append("IMP_WARN_SLIVER:" + str(prov_in[i]["id"]))
				continue
			rings.append(r)
			for k in r.size():
				var ek := MapImportGeom.ekey(MapImportGeom.vkey(r[k]), MapImportGeom.vkey(r[(k + 1) % r.size()]))
				if not edge_owner.has(ek):
					edge_owner[ek] = []
				if not (edge_owner[ek] as Array).has(i):
					(edge_owner[ek] as Array).append(i)
		if rings.is_empty():
			errors.append("IMP_ERR_EMPTY:" + str(prov_in[i]["id"]))
		proj_rings.append(rings)
	if not errors.is_empty():
		return {"errors": errors}
	var shared := {}
	var pair_edges := {}           # "a|b" -> Array of [Vector2, Vector2]
	var adj: Array = []
	for i in n:
		adj.append({})
	for i in n:
		for r in proj_rings[i]:
			for k in r.size():
				var pa: Vector2 = r[k]
				var pb: Vector2 = r[(k + 1) % r.size()]
				var ek := MapImportGeom.ekey(MapImportGeom.vkey(pa), MapImportGeom.vkey(pb))
				var owners: Array = edge_owner[ek]
				if owners.size() >= 2:
					shared[ek] = true
					for j in owners:
						if j != i:
							adj[i][j] = true
							var lo := mini(i, j)
							var hi := maxi(i, j)
							if i == lo:
								var pk := "%d|%d" % [lo, hi]
								if not pair_edges.has(pk):
									pair_edges[pk] = []
								(pair_edges[pk] as Array).append([pa, pb])
	# 2. simplify + triangulate + coasts
	var polys_out: Array = []
	var coasts_out: Array = []
	var records: Array = []
	var coast_len: Array = []
	var bounds := Rect2(proj_rings[0][0][0], Vector2.ZERO)
	for i in n:
		var plist: Array = []
		var coast_edges: Array = []
		var best_ring := PackedVector2Array()
		var total_area := 0.0
		for r in proj_rings[i]:
			var sr := MapImportGeom.simplify_ring(r, shared, SIMPLIFY_TOLERANCE)
			var tri := Geometry2D.triangulate_polygon(sr)
			if tri.is_empty():
				tri = Geometry2D.triangulate_polygon(r)   # simplification produced a self-touching ring: fall back to the exact one
				sr = r
			if tri.is_empty():
				errors.append("IMP_ERR_TRIANGULATE:" + str(prov_in[i]["id"]))
				continue
			plist.append({"v": sr, "i": tri})
			for k in sr.size():
				var pa: Vector2 = sr[k]
				var pb: Vector2 = sr[(k + 1) % sr.size()]
				if not shared.has(MapImportGeom.ekey(MapImportGeom.vkey(pa), MapImportGeom.vkey(pb))):
					coast_edges.append([pa, pb])
			var a := absf(MapImportGeom.area_of(r))
			total_area += a
			if best_ring.is_empty() or a > absf(MapImportGeom.area_of(best_ring)):
				best_ring = r
			for p in sr:
				bounds = bounds.expand(p)
		polys_out.append(plist)
		coasts_out.append(MapImportGeom.merge_edges(coast_edges))
		coast_len.append(coast_edges.size())
		records.append({"ring": best_ring, "area": total_area})
	if not errors.is_empty():
		return {"errors": errors}
	# 3. borders
	var borders_out: Array = []
	var pkeys: Array = pair_edges.keys()
	pkeys.sort()
	for pk in pkeys:
		var ab: PackedStringArray = (pk as String).split("|")
		borders_out.append({"a": int(ab[0]), "b": int(ab[1]), "lines": MapImportGeom.merge_edges(pair_edges[pk])})
	# 4. province records
	var ids: Array = []
	for pe in prov_in:
		ids.append(pe["id"])
	var provs_out: Array = []
	var coastal: Array = []
	for i in n:
		var props: Dictionary = prov_in[i]["props"]
		var ring: PackedVector2Array = records[i]["ring"]
		var c := MapImportGeom.centroid_of(ring)
		if Geometry2D.is_point_in_polygon(c, ring) == false:
			c = ring[0].lerp(ring[ring.size() / 2], 0.5)
		var ll_lon := c.x / MapImportGeom.UNITS_PER_DEGREE
		var ll_lat := _unproject_lat(c.y)
		var bb := Rect2(ring[0], Vector2.ZERO)
		for pl in polys_out[i]:
			for p in pl["v"]:
				bb = bb.expand(p)
		var terrain := str(props.get("terrain", "plains"))
		if terrain not in TERRAINS:
			warnings.append("IMP_WARN_TERRAIN:%s (%s)" % [ids[i], terrain])
			terrain = "plains"
		var culture := str(props.get("culture", "latin"))
		if culture not in CULTURES:
			warnings.append("IMP_WARN_CULTURE:%s (%s)" % [ids[i], culture])
			culture = "latin"
		var is_coastal: bool = bool(props["coastal"]) if props.has("coastal") else int(coast_len[i]) > 0
		coastal.append(is_coastal)
		var area_km2 := absf(float(records[i]["area"])) / (MapImportGeom.UNITS_PER_DEGREE * MapImportGeom.UNITS_PER_DEGREE) * MapImportGeom.KM_PER_DEGREE * MapImportGeom.KM_PER_DEGREE * cos(deg_to_rad(ll_lat))
		var pop_m := float(props.get("pop_m", maxf(0.2, area_km2 * 40.0 / 1.0e6)))
		var res: Array = TERRAIN_RES[terrain]
		var name_en := str(props.get("name_en", props.get("name", ids[i])))
		var nb_ids: Array = []
		for j in (adj[i] as Dictionary).keys():
			nb_ids.append(ids[j])
		nb_ids.sort()
		provs_out.append({"id": ids[i], "name": name_en, "name_tr": str(props.get("name_tr", name_en)), "adm0": str(props.get("adm0", "XXX")).to_upper(),
			"continent": str(props.get("continent", "Custom")), "subregion": "Custom", "area_km2": int(area_km2), "pop_modern_m": snappedf(pop_m, 0.001),
			"centroid": [snappedf(c.x, 0.01), snappedf(c.y, 0.01)], "label": [snappedf(c.x, 0.01), snappedf(c.y, 0.01)],
			"bbox": [snappedf(bb.position.x, 0.01), snappedf(bb.position.y, 0.01), snappedf(bb.end.x, 0.01), snappedf(bb.end.y, 0.01)],
			"lat": snappedf(ll_lat, 0.01), "lon": snappedf(ll_lon, 0.01), "terrain": terrain, "coastal": is_coastal, "landmass": 0, "archipelago": false,
			"culture": culture, "fert": float(props.get("fert", res[0])), "iron": float(props.get("iron", res[1])), "stone": float(props.get("stone", res[2])),
			"coal": float(props.get("coal", res[3])), "wood": float(props.get("wood", res[4])), "lux": float(props.get("lux", res[5])),
			"mountain_cover": 0.8 if terrain == "mountains" else 0.1, "adj": nb_ids, "sea": [], "parent": ids[i], "climate": "temperate_oceanic",
			"port": is_coastal, "coast_km": int(float(coast_len[i]) * 20.0), "hub": 1 if is_coastal else 0, "urban_k": int(pop_m * 90.0), "cities": [],
			"dev_hint": 0.5, "pop_share": 1.0, "tags": [], "reason": ""})
	# 5. sea links between nearby coastal provinces that do not touch
	var links: Array = []
	for i in n:
		links.append([])
	for i in n:
		if not coastal[i]:
			continue
		var cand: Array = []
		for j in n:
			if j == i or not coastal[j] or (adj[i] as Dictionary).has(j):
				continue
			var km := MapImportGeom.haversine_km(provs_out[i]["lon"], provs_out[i]["lat"], provs_out[j]["lon"], provs_out[j]["lat"])
			if km <= SEA_LINK_MAX_KM:
				cand.append([km, j])
		cand.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		for k in mini(SEA_LINKS_PER_PROVINCE, cand.size()):
			var j: int = cand[k][1]
			var km2 := int(cand[k][0])
			for pair in [[i, j], [j, i]]:
				var found := false
				for l in links[pair[0]]:
					if l[0] == ids[pair[1]]:
						found = true
				if not found:
					(links[pair[0]] as Array).append([ids[pair[1]], "lane", km2])
	for i in n:
		provs_out[i]["sea"] = links[i]
	# 6. seas
	var seas_out: Array = []
	for sp in seas_in:
		var pts := PackedVector2Array()
		for p in sp["polys"][0]:
			pts.append(MapImportGeom.project(p.x, p.y))
		var sc := MapImportGeom.centroid_of(pts)
		var props: Dictionary = sp["props"]
		var nm := str(props.get("name_en", props.get("name", "Sea")))
		seas_out.append({"name": nm, "name_tr": str(props.get("name_tr", nm)), "pos": [snappedf(sc.x, 0.1), snappedf(sc.y, 0.1)], "rank": 3,
			"size": snappedf(maxf(1.0, sqrt(absf(MapImportGeom.area_of(pts))) / 10.0), 0.01)})
	if seas_out.is_empty():
		seas_out.append({"name": "Surrounding Sea", "name_tr": "Çevre Denizi", "pos": [snappedf(bounds.get_center().x, 0.1), snappedf(bounds.end.y + 20.0, 0.1)], "rank": 3,
			"size": snappedf(maxf(2.0, bounds.size.x / 20.0), 0.01)})
	var pad := 30.0
	return {"errors": errors, "records": provs_out, "polys": polys_out, "borders": borders_out, "coasts": coasts_out, "seas_out": seas_out,
		"bounds": [snappedf(bounds.position.x - pad, 0.1), snappedf(bounds.position.y - pad, 0.1), snappedf(bounds.end.x + pad, 0.1), snappedf(bounds.end.y + pad, 0.1)]}

static func _unproject_lat(y: float) -> float:
	var v := deg_to_rad(-y / MapImportGeom.UNITS_PER_DEGREE) / 1.25
	return rad_to_deg((atan(exp(v)) - PI / 4.0) / 0.4)

static func _write_set(dir: String, id: String, built: Dictionary, source_name: String) -> String:
	DirAccess.make_dir_recursive_absolute(dir)
	if not MapImportGeom.write_geometry(dir + "/geometry.bin", built["polys"], built["borders"], built["coasts"]):
		return "IMP_ERR_WRITE:geometry.bin"
	var files := {
		"provinces.json": built["records"], "seas.json": built["seas_out"], "features.json": {"rivers": [], "passes": []},
		"map_meta.json": {"bounds": built["bounds"], "scale": MapImportGeom.UNITS_PER_DEGREE, "provinces": (built["records"] as Array).size(), "projection": "Miller",
			"map_set": id, "source": "user import: " + source_name, "imported_unix": int(Time.get_unix_time_from_system())}}
	for fn in files:
		var f := FileAccess.open(dir + "/" + fn, FileAccess.WRITE)
		if f == null:
			return "IMP_ERR_WRITE:" + fn
		f.store_string(JSON.stringify(files[fn], " "))
		f.close()
	return ""

## Removes an imported set from disk and from the registry.
static func delete_set(set_id: String) -> void:
	var dir := user_set_dir(set_id)
	var d := DirAccess.open(dir)
	if d != null:
		for fn in d.get_files():
			d.remove(fn)
		DirAccess.remove_absolute(dir)
	Defs.user_map_dirs.erase(set_id)
