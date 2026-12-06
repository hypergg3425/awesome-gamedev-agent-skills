class_name FlagCharges
extends RefCounted
## Vector charge library for FlagPaint. Every charge is an ORIGINAL drawing defined in a -1..1 unit box (y down) as
## layers: ["f", slot, path] fill, ["s", slot, width, path] stroke, upper-case F/S also mirror the layer about x=0,
## "sm" suffix smooths the outline. Slots: a primary tincture, b secondary, i auto ink, w ivory, k black.
## Path syntax (absolute only): M L H V C Q Z, numbers separated by spaces.

static var _cache: Dictionary = {}

static func layers(name: String) -> Array:
	if not _cache.has(name):
		_cache[name] = _build(name)
	return _cache[name]

static func exists(name: String) -> bool:
	return not layers(name).is_empty()

static func names() -> Array:
	var out: Array = []
	for k in FlagChargeDefs.DEFS.keys():
		if not str(k).ends_with("_body"):
			out.append(k)
	out.append_array(FlagChargeExt.DEFS.keys())
	out.append_array(["lion", "leopard", "winged_lion", "griffin", "keys", "star5", "star6", "star7", "star8", "star12", "sun16", "wheel24", "wheel8", "kiku", "aoi", "chains", "crescent", "crescent_up", "rose", "disc", "firesteel", "ermine"])
	return out

static func _circ(c: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 48:
		var a := TAU * float(i) / 48.0
		out.append(c + Vector2(cos(a), sin(a)) * r)
	return out

static func _layer(t: String, slot: String, w: float, polys: Array, closed: bool = true) -> Dictionary:
	return {"t": t, "slot": slot, "w": w, "polys": polys, "closed": closed}

static func _build(name: String) -> Array:
	if FlagChargeDefs.DEFS.has(name):
		return _from_defs(FlagChargeDefs.DEFS[name])
	if FlagChargeExt.DEFS.has(name):
		return _from_defs(FlagChargeExt.DEFS[name])
	if name.begins_with("star"):
		var n := int(name.substr(4))
		if n >= 4:
			return [_layer("f", "a", 0.0, [_star(n, 1.0, _inner_ratio(n))])]
	match name:
		"lion":
			return _from_defs(FlagChargeDefs.DEFS["lion_body"]) + _mane(Vector2(-0.42, -0.66), 0.4, 0.0) + _head_profile(Vector2(-0.42, -0.66), 1.0)
		"leopard":
			return _from_defs(FlagChargeDefs.DEFS["leopard_body"]) + _mane(Vector2(-0.74, -0.36), 0.36, 0.0) + _head_full(Vector2(-0.74, -0.36), 0.8)
		"winged_lion":
			return _winged_lion()
		"griffin":
			return _from_defs(FlagChargeDefs.DEFS["lion_body"]) + _griffin_head()
		"keys":
			return _keys()
		"disc":
			return [_layer("f", "a", 0.0, [_circ(Vector2.ZERO, 1.0)])]
		"sun16":
			return _sun(16)
		"wheel24":
			return _wheel(24)
		"wheel8":
			return _wheel(8)
		"kiku":
			return _kiku(16)
		"aoi":
			return _aoi()
		"chains":
			return _chains()
		"crescent":
			return [_layer("f", "a", 0.0, [_crescent(0.0)])]
		"crescent_up":
			return [_layer("f", "a", 0.0, [_crescent(-PI / 2.0)])]
		"rose":
			return _rose()
		"maple":
			return _maple()
		"firesteel":
			return _firesteel()
		"ermine":
			return _ermine()
	return []

static func _mane(c: Vector2, r: float, rot: float) -> Array:
	var p := PackedVector2Array()
	for i in 22:
		var a := rot + TAU * float(i) / 22.0
		p.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.74))
	return [_layer("f", "a", 0.0, [p])]

static func _head_profile(c: Vector2, s: float) -> Array:
	var snout := PackedVector2Array([c + Vector2(-0.05, -0.12) * s, c + Vector2(-0.36, -0.1) * s, c + Vector2(-0.42, 0.03) * s, c + Vector2(-0.3, 0.12) * s, c + Vector2(-0.05, 0.14) * s])
	var tongue := PackedVector2Array([c + Vector2(-0.36, 0.1) * s, c + Vector2(-0.5, 0.2) * s, c + Vector2(-0.34, 0.18) * s])
	return [_layer("f", "a", 0.0, [snout]), _layer("f", "b", 0.0, [tongue]), _layer("f", "i", 0.0, [_circ(c + Vector2(-0.12, -0.05) * s, 0.045 * s)]), _layer("s", "i", 0.035 * s, [PackedVector2Array([c + Vector2(-0.4, 0.06) * s, c + Vector2(-0.12, 0.1) * s])], false)]

static func _head_full(c: Vector2, s: float) -> Array:
	return [_layer("f", "a", 0.0, [_circ(c, 0.22 * s)]), _layer("f", "i", 0.0, [_circ(c + Vector2(-0.08, -0.04) * s, 0.035 * s), _circ(c + Vector2(0.08, -0.04) * s, 0.035 * s)]),
		_layer("f", "i", 0.0, [PackedVector2Array([c + Vector2(-0.05, 0.03) * s, c + Vector2(0.05, 0.03) * s, c + Vector2(0, 0.09) * s])]),
		_layer("s", "i", 0.03 * s, [PackedVector2Array([c + Vector2(0, 0.09) * s, c + Vector2(0, 0.15) * s]), PackedVector2Array([c + Vector2(-0.07, 0.19) * s, c + Vector2(0, 0.15) * s, c + Vector2(0.07, 0.19) * s])], false)]

static func _griffin_head() -> Array:
	var head := PackedVector2Array([Vector2(-0.05, -0.55), Vector2(-0.25, -0.62), Vector2(-0.5, -0.62), Vector2(-0.8, -0.5), Vector2(-0.62, -0.42), Vector2(-0.42, -0.4), Vector2(-0.3, -0.3), Vector2(-0.12, -0.38)])
	var wing := PackedVector2Array([Vector2(0.0, -0.5), Vector2(0.35, -0.95), Vector2(0.7, -1.0), Vector2(0.62, -0.8), Vector2(0.75, -0.7), Vector2(0.55, -0.55), Vector2(0.5, -0.4), Vector2(0.25, -0.3)])
	var ear := PackedVector2Array([Vector2(-0.3, -0.62), Vector2(-0.28, -0.95), Vector2(-0.16, -0.7)])
	return [_layer("f", "a", 0.0, [head]), _layer("f", "a", 0.0, [wing]), _layer("f", "a", 0.0, [ear]), _layer("f", "i", 0.0, [_circ(Vector2(-0.3, -0.5), 0.04)])]

static func _winged_lion() -> Array:
	var out: Array = [_layer("f", "b", 0.0, [_circ(Vector2(-0.58, -0.6), 0.4)])]
	out.append_array(_from_defs(FlagChargeDefs.DEFS["leopard_body"]))
	out.append_array(_mane(Vector2(-0.58, -0.5), 0.3, 0.0))
	out.append_array(_head_profile(Vector2(-0.58, -0.5), 0.85))
	var wing := PackedVector2Array([Vector2(0.0, -0.25), Vector2(0.25, -0.75), Vector2(0.6, -0.95), Vector2(0.95, -0.9), Vector2(0.78, -0.75), Vector2(0.9, -0.6), Vector2(0.7, -0.45), Vector2(0.72, -0.3), Vector2(0.5, -0.2), Vector2(0.3, -0.12)])
	out.append(_layer("f", "a", 0.0, [wing]))
	out.append(_layer("s", "i", 0.035, [PackedVector2Array([Vector2(0.1, -0.2), Vector2(0.45, -0.55), Vector2(0.8, -0.8)])], false))
	var book := PackedVector2Array([Vector2(-0.8, 0.72), Vector2(-0.2, 0.72), Vector2(-0.2, 0.9), Vector2(-0.8, 0.9)])
	out.append(_layer("f", "w", 0.0, [book]))
	out.append(_layer("s", "k", 0.03, [book], true))
	return out

static func _key(rot: float, slot: String) -> Array:
	var polys: Array = []
	var bow := [_circ(Vector2(0, -0.66), 0.3), _circ(Vector2(0, -0.66), 0.13)]
	var shaft := PackedVector2Array([Vector2(-0.08, -0.4), Vector2(0.08, -0.4), Vector2(0.08, 0.95), Vector2(-0.08, 0.95)])
	var bit := PackedVector2Array([Vector2(0.08, 0.62), Vector2(0.36, 0.62), Vector2(0.36, 0.78), Vector2(0.24, 0.78), Vector2(0.24, 0.9), Vector2(0.08, 0.9)])
	for g in [bow, [shaft], [bit]]:
		var rp: Array = []
		for p in g:
			var q := PackedVector2Array()
			for v in (p as PackedVector2Array):
				q.append(v.rotated(rot) * 1.0)
			rp.append(q)
		polys.append(_layer("f", slot, 0.0, rp))
	return polys

static func _keys() -> Array:
	var out := _key(deg_to_rad(38.0), "b")
	out.append_array(_key(deg_to_rad(-38.0), "a"))
	return out

static func _inner_ratio(n: int) -> float:
	match n:
		5:
			return 0.382
		6:
			return 0.577
		7:
			return 0.45
		8:
			return 0.5
	return 0.5

static func _star(n: int, r: float, ratio: float, rot: float = -PI / 2.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n * 2:
		var a := rot + float(i) * PI / float(n)
		p.append(Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * ratio))
	return p

static func _crescent(rot: float) -> PackedVector2Array:
	var d := 0.36
	var rin := 0.78
	var x0 := (1.0 - rin * rin + d * d) / (2.0 * d)
	var y0 := sqrt(1.0 - x0 * x0)
	var a1 := atan2(y0, x0)
	var pts := PackedVector2Array()
	var steps := 40
	for i in steps + 1:
		var a := a1 + (TAU - 2.0 * a1) * float(i) / float(steps)
		pts.append(Vector2(cos(a), sin(a)))
	var b1 := atan2(y0, x0 - d)
	for i in steps + 1:
		var t := (TAU - b1) - (TAU - 2.0 * b1) * float(i) / float(steps)
		pts.append(Vector2(d + rin * cos(t), rin * sin(t)))
	var out := PackedVector2Array()
	for v in pts:
		out.append(v.rotated(rot))
	return out

static func _sun(n: int) -> Array:
	var polys: Array = []
	for i in n:
		var a := TAU * float(i) / float(n) - PI / 2.0
		var rl := 1.0 if i % 2 == 0 else 0.76
		var half := PI / float(n) * 0.62
		polys.append(PackedVector2Array([Vector2(cos(a - half), sin(a - half)) * 0.52, Vector2(cos(a), sin(a)) * rl, Vector2(cos(a + half), sin(a + half)) * 0.52]))
	return [_layer("f", "a", 0.0, polys), _layer("f", "a", 0.0, [_circ(Vector2.ZERO, 0.5)])]

static func _wheel(n: int) -> Array:
	var spokes: Array = []
	for i in n:
		var a := TAU * float(i) / float(n)
		spokes.append(PackedVector2Array([Vector2(cos(a), sin(a)) * 0.2, Vector2(cos(a), sin(a)) * 0.86]))
	return [_layer("f", "a", 0.0, [_circ(Vector2.ZERO, 1.0), _circ(Vector2.ZERO, 0.84)]), _layer("s", "a", 0.07, spokes, false), _layer("f", "a", 0.0, [_circ(Vector2.ZERO, 0.24)])]

static func _kiku(n: int) -> Array:
	var polys: Array = []
	for i in n:
		var a := TAU * float(i) / float(n) - PI / 2.0
		var dir := Vector2(cos(a), sin(a))
		var nrm := Vector2(-dir.y, dir.x)
		var pts := PackedVector2Array()
		for k in 9:
			var t := PI * float(k) / 8.0
			pts.append(dir * (0.32 + 0.66 * sin(t * 0.5)) + nrm * sin(t) * 0.17)
		for k in range(8, -1, -1):
			var t := PI * float(k) / 8.0
			pts.append(dir * (0.32 + 0.66 * sin(t * 0.5)) - nrm * sin(t) * 0.17)
		polys.append(pts)
	return [_layer("f", "a", 0.0, polys), _layer("f", "a", 0.0, [_circ(Vector2.ZERO, 0.42)]), _layer("f", "b", 0.0, [_circ(Vector2.ZERO, 0.2)])]

static func _aoi() -> Array:
	var out: Array = []
	var leaf := PackedVector2Array()
	for k in 25:
		var t := PI * 2.0 * float(k) / 24.0
		var x := 16.0 * pow(sin(t), 3.0)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		leaf.append(Vector2(x, y) / 17.0 * 0.5)
	var veins: Array = []
	for i in 3:
		var a := -PI / 2.0 + TAU * float(i) / 3.0
		var polys := PackedVector2Array()
		for v in leaf:
			polys.append((Vector2(v.x, -v.y) + Vector2(0, 0.62)).rotated(a + PI / 2.0))
		out.append(_layer("f", "a", 0.0, [polys]))
		var vp := PackedVector2Array([Vector2(0, 0.12), Vector2(0, 0.62), Vector2(-0.2, 0.7)])
		var vp2 := PackedVector2Array([Vector2(0, 0.62), Vector2(0.2, 0.7)])
		var vp3 := PackedVector2Array([Vector2(0, 0.62), Vector2(0, 0.92)])
		for q in [vp, vp2, vp3]:
			var rq := PackedVector2Array()
			for v in q:
				rq.append(v.rotated(a + PI / 2.0))
			veins.append(rq)
	out.append(_layer("s", "b", 0.05, veins, false))
	return out

static func _chains() -> Array:
	var links: Array = []
	for i in 8:
		var a := TAU * float(i) / 8.0
		var d := Vector2(cos(a), sin(a))
		for k in 5:
			var c := d * (0.4 + 0.15 * float(k))
			var pts := PackedVector2Array()
			for q in 12:
				var t := TAU * float(q) / 12.0
				pts.append(c + d * cos(t) * 0.11 + Vector2(-d.y, d.x) * sin(t) * 0.06)
			links.append(pts)
	return [_layer("s", "a", 0.05, links, true), _layer("f", "a", 0.0, [_circ(Vector2.ZERO, 0.3)]), _layer("f", "b", 0.0, [_circ(Vector2.ZERO, 0.15)])]

static func _rose() -> Array:
	var polys: Array = []
	for i in 5:
		var a := -PI / 2.0 + TAU * float(i) / 5.0
		polys.append(_circ(Vector2(cos(a), sin(a)) * 0.58, 0.44))
	return [_layer("f", "a", 0.0, polys), _layer("s", "i", 0.06, polys, true), _layer("f", "b", 0.0, [_circ(Vector2.ZERO, 0.3)]), _layer("f", "a", 0.0, [_circ(Vector2.ZERO, 0.14)])]

static func _maple() -> Array:
	var p := PackedVector2Array()
	var pts := [[0, -1], [0.14, -0.62], [0.36, -0.7], [0.3, -0.36], [0.7, -0.5], [0.6, -0.2], [0.95, -0.05], [0.7, 0.2], [0.78, 0.45], [0.4, 0.4], [0.3, 0.45], [0.06, 0.45], [0.06, 1.0]]
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	for i in range(pts.size() - 2, 0, -1):
		p.append(Vector2(-pts[i][0], pts[i][1]))
	return [_layer("f", "a", 0.0, [p])]

static func _firesteel() -> Array:
	return _from_defs([["s", "a", 0.3, "M -0.45 -0.85 L -0.45 0.85"], ["s", "a", 0.3, "M -0.45 -0.85 C 0.75 -0.85 0.75 0.0 -0.45 0.0"], ["s", "a", 0.3, "M -0.45 0.0 C 0.95 0.0 0.95 0.85 -0.45 0.85"]])

static func _ermine() -> Array:
	return _from_defs([["f", "a", "M 0 -1 C 0.2 -0.5 0.35 -0.1 0.3 0.3 L 0.45 0.3 L 0 0.75 L -0.45 0.3 L -0.3 0.3 C -0.35 -0.1 -0.2 -0.5 0 -1 Z"], ["f", "a", "M -0.15 0.7 L 0.15 0.7 L 0.3 1 L 0 0.9 L -0.3 1 Z"]])

static func _from_defs(defs: Array) -> Array:
	var out: Array = []
	for d in defs:
		var kind := str(d[0])
		var smooth := kind.ends_with("sm")
		var up := kind.substr(0, 1)
		var mirror := up == "F" or up == "S"
		var is_fill := up.to_lower() == "f"
		var path := str(d[3]) if not is_fill else str(d[2])
		var w := 0.0 if is_fill else float(d[2])
		var closed := is_fill
		var polys := _parse(path)
		if smooth:
			var sm: Array = []
			for p in polys:
				sm.append(_chaikin(p, 2, is_fill))
			polys = sm
		var layer := _layer("f" if is_fill else "s", str(d[1]), w, polys, closed or path.strip_edges().ends_with("Z"))
		out.append(layer)
		if mirror:
			var mp: Array = []
			for p in polys:
				var q := PackedVector2Array()
				for v in (p as PackedVector2Array):
					q.append(Vector2(-v.x, v.y))
				mp.append(q)
			out.append(_layer(layer["t"], layer["slot"], w, mp, layer["closed"]))
	return out

static func _chaikin(p: PackedVector2Array, iters: int, closed: bool) -> PackedVector2Array:
	var cur := p
	for it in iters:
		var nxt := PackedVector2Array()
		var n := cur.size()
		var last := n if closed else n - 1
		if not closed:
			nxt.append(cur[0])
		for i in last:
			var a := cur[i]
			var b := cur[(i + 1) % n]
			nxt.append(a.lerp(b, 0.25))
			nxt.append(a.lerp(b, 0.75))
		if not closed:
			nxt.append(cur[n - 1])
		cur = nxt
	return cur

static func _parse(path: String) -> Array:
	var toks := path.split(" ", false)
	var polys: Array = []
	var cur := PackedVector2Array()
	var i := 0
	var pos := Vector2.ZERO
	while i < toks.size():
		var t := toks[i]
		match t:
			"M":
				if cur.size() > 0:
					polys.append(cur)
				cur = PackedVector2Array()
				pos = Vector2(float(toks[i + 1]), float(toks[i + 2]))
				cur.append(pos)
				i += 3
			"L":
				pos = Vector2(float(toks[i + 1]), float(toks[i + 2]))
				cur.append(pos)
				i += 3
			"H":
				pos = Vector2(float(toks[i + 1]), pos.y)
				cur.append(pos)
				i += 2
			"V":
				pos = Vector2(pos.x, float(toks[i + 1]))
				cur.append(pos)
				i += 2
			"C":
				var c1 := Vector2(float(toks[i + 1]), float(toks[i + 2]))
				var c2 := Vector2(float(toks[i + 3]), float(toks[i + 4]))
				var e := Vector2(float(toks[i + 5]), float(toks[i + 6]))
				for k in range(1, 13):
					var u := float(k) / 12.0
					cur.append(pos.bezier_interpolate(c1, c2, e, u))
				pos = e
				i += 7
			"Q":
				var q1 := Vector2(float(toks[i + 1]), float(toks[i + 2]))
				var qe := Vector2(float(toks[i + 3]), float(toks[i + 4]))
				for k in range(1, 9):
					var u2 := float(k) / 8.0
					cur.append(pos.lerp(q1, u2).lerp(q1.lerp(qe, u2), u2))
				pos = qe
				i += 5
			"Z":
				i += 1
			_:
				i += 1
	if cur.size() > 0:
		polys.append(cur)
	return polys
