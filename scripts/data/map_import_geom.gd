class_name MapImportGeom
extends RefCounted
## Geometry helpers of the GeoJSON map importer: projection, simplification that never touches shared borders, edge-based
## adjacency, line merging and the binary geometry writer (the layout MapGeometry reads).

const UNITS_PER_DEGREE := 10.0
const KM_PER_DEGREE := 111.32
const KEY_SCALE := 100000.0

## Miller projection with the same scale as the built-in maps (x = lon * 10).
static func project(lon: float, lat: float) -> Vector2:
	var phi := deg_to_rad(clampf(lat, -85.0, 85.0))
	var y := 1.25 * log(tan(PI / 4.0 + 0.4 * phi))
	return Vector2(lon * UNITS_PER_DEGREE, -rad_to_deg(y) * UNITS_PER_DEGREE)

static func vkey(p: Vector2) -> Vector2i:
	return Vector2i(roundi(p.x * KEY_SCALE), roundi(p.y * KEY_SCALE))

static func ekey(a: Vector2i, b: Vector2i) -> String:
	return "%d,%d|%d,%d" % [a.x, a.y, b.x, b.y] if (a.x < b.x or (a.x == b.x and a.y <= b.y)) else "%d,%d|%d,%d" % [b.x, b.y, a.x, a.y]

## Ring without the closing duplicate point.
static func open_ring(r: PackedVector2Array) -> PackedVector2Array:
	var out := r.duplicate()
	if out.size() > 1 and out[0].is_equal_approx(out[out.size() - 1]):
		out.remove_at(out.size() - 1)
	return out

static func area_of(r: PackedVector2Array) -> float:
	var a := 0.0
	for i in r.size():
		var p := r[i]
		var q := r[(i + 1) % r.size()]
		a += p.x * q.y - q.x * p.y
	return a * 0.5

static func centroid_of(r: PackedVector2Array) -> Vector2:
	var a := area_of(r)
	if absf(a) < 1e-12:
		var s := Vector2.ZERO
		for p in r:
			s += p
		return s / maxf(1.0, float(r.size()))
	var cx := 0.0
	var cy := 0.0
	for i in r.size():
		var p := r[i]
		var q := r[(i + 1) % r.size()]
		var f := p.x * q.y - q.x * p.y
		cx += (p.x + q.x) * f
		cy += (p.y + q.y) * f
	return Vector2(cx, cy) / (6.0 * a)

## Douglas-Peucker on an open polyline (both end points kept).
static func simplify_line(pts: PackedVector2Array, tol: float) -> PackedVector2Array:
	var n := pts.size()
	if n <= 2:
		return pts
	var keep := PackedByteArray()
	keep.resize(n)
	keep[0] = 1
	keep[n - 1] = 1
	var stack: Array = [[0, n - 1]]
	while not stack.is_empty():
		var seg: Array = stack.pop_back()
		var lo: int = seg[0]
		var hi: int = seg[1]
		var best := -1.0
		var bi := -1
		for i in range(lo + 1, hi):
			var d := _dist_to_segment(pts[i], pts[lo], pts[hi])
			if d > best:
				best = d
				bi = i
		if best > tol and bi >= 0:
			keep[bi] = 1
			stack.append([lo, bi])
			stack.append([bi, hi])
	var out := PackedVector2Array()
	for i in n:
		if keep[i] == 1:
			out.append(pts[i])
	return out

static func _dist_to_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 1e-18:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)

## Simplifies a closed ring. Vertices on edges shared with another province are anchors and the chains between them that are
## fully shared stay untouched, so neighbouring provinces keep matching borders; only free (coastal) chains are thinned.
static func simplify_ring(ring: PackedVector2Array, shared_edges: Dictionary, tol: float) -> PackedVector2Array:
	var n := ring.size()
	if n <= 4 or tol <= 0.0:
		return ring
	var keys: Array[Vector2i] = []
	for p in ring:
		keys.append(vkey(p))
	var anchor: Array[bool] = []
	for i in n:
		var e1 := shared_edges.has(ekey(keys[i], keys[(i + 1) % n]))
		var e0 := shared_edges.has(ekey(keys[(i + n - 1) % n], keys[i]))
		anchor.append(e1 != e0 or (e1 and e0 and false))
	var start := anchor.find(true)
	if start < 0:
		# no junction: all shared (enclave) or all free (island); split the ring at two far-apart points
		if shared_edges.has(ekey(keys[0], keys[1])):
			return ring
		var far := 0
		var fd := -1.0
		for i in n:
			var d := ring[0].distance_squared_to(ring[i])
			if d > fd:
				fd = d
				far = i
		var c1 := PackedVector2Array()
		var c2 := PackedVector2Array()
		for i in range(0, far + 1):
			c1.append(ring[i])
		for i in range(far, n):
			c2.append(ring[i])
		c2.append(ring[0])
		var s1 := simplify_line(c1, tol)
		var s2 := simplify_line(c2, tol)
		var out := s1.duplicate()
		for i in range(1, s2.size() - 1):
			out.append(s2[i])
		return out if out.size() >= 3 else ring
	var result := PackedVector2Array()
	var chain := PackedVector2Array()
	for k in n + 1:
		var i := (start + k) % n
		chain.append(ring[i])
		if k > 0 and (anchor[i] or k == n):
			var fully_shared := true
			for j in range(chain.size() - 1):
				if not shared_edges.has(ekey(vkey(chain[j]), vkey(chain[j + 1]))):
					fully_shared = false
					break
			var piece := chain if fully_shared else simplify_line(chain, tol)
			for j in range(0 if result.is_empty() else 1, piece.size()):
				result.append(piece[j])
			chain = PackedVector2Array([ring[i]])
	if result.size() > 1 and result[0].is_equal_approx(result[result.size() - 1]):
		result.remove_at(result.size() - 1)
	return result if result.size() >= 3 else ring

## Merges undirected edges ([Vector2, Vector2]) into polylines.
static func merge_edges(edges: Array) -> Array:
	var by_end := {}
	for i in edges.size():
		for end in [0, 1]:
			var k := vkey(edges[i][end])
			if not by_end.has(k):
				by_end[k] = []
			(by_end[k] as Array).append(i)
	var used := PackedByteArray()
	used.resize(edges.size())
	var lines: Array = []
	for i in edges.size():
		if used[i] == 1:
			continue
		used[i] = 1
		var line := PackedVector2Array([edges[i][0], edges[i][1]])
		for forward in [true, false]:
			var grow := true
			while grow:
				grow = false
				var tip: Vector2 = line[line.size() - 1] if forward else line[0]
				for j in by_end.get(vkey(tip), []):
					if used[j] == 1:
						continue
					used[j] = 1
					var other: Vector2 = edges[j][1] if vkey(edges[j][0]) == vkey(tip) else edges[j][0]
					if forward:
						line.append(other)
					else:
						line.insert(0, other)
					grow = true
					break
		lines.append(line)
	return lines

static func haversine_km(lon1: float, lat1: float, lon2: float, lat2: float) -> float:
	var dlat := deg_to_rad(lat2 - lat1)
	var dlon := deg_to_rad(lon2 - lon1)
	var a := sin(dlat / 2.0) * sin(dlat / 2.0) + cos(deg_to_rad(lat1)) * cos(deg_to_rad(lat2)) * sin(dlon / 2.0) * sin(dlon / 2.0)
	return 6371.0 * 2.0 * atan2(sqrt(a), sqrt(maxf(0.0, 1.0 - a)))

## geometry.bin (see MapGeometry.load_file): per province polygons, shared borders, coasts, land underlay, lakes.
static func write_geometry(path: String, polys: Array, borders: Array, coasts: Array) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer("IMPG".to_ascii_buffer())
	f.store_32(1)
	f.store_32(polys.size())
	for pl in polys:
		_write_polys(f, pl)
	f.store_32(borders.size())
	for b in borders:
		f.store_32(int(b["a"]))
		f.store_32(int(b["b"]))
		_write_lines(f, b["lines"])
	for c in coasts:
		_write_lines(f, c)
	var land: Array = []
	for pl in polys:
		land.append_array(pl)
	_write_polys(f, land)
	_write_polys(f, [])
	f.close()
	return true

static func _write_polys(f: FileAccess, list: Array) -> void:
	f.store_32(list.size())
	for p in list:
		var v: PackedVector2Array = p["v"]
		var idx: PackedInt32Array = p["i"]
		f.store_32(v.size())
		f.store_32(idx.size())
		var fl := PackedFloat32Array()
		for pt in v:
			fl.append(pt.x)
			fl.append(pt.y)
		f.store_buffer(fl.to_byte_array())
		f.store_buffer(idx.to_byte_array())

static func _write_lines(f: FileAccess, lines: Array) -> void:
	f.store_32(lines.size())
	for l in lines:
		var pts: PackedVector2Array = l
		f.store_32(pts.size())
		var fl := PackedFloat32Array()
		for pt in pts:
			fl.append(pt.x)
			fl.append(pt.y)
		f.store_buffer(fl.to_byte_array())
