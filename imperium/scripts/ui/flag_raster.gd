class_name FlagRaster
extends RefCounted
## Tiny software rasteriser used by FlagPaint: even-odd polygon fill by scanline spans (native fill_rect per span),
## strokes as quads plus round joins. Works headless, so flags can be unit-tested and exported as PNG.

var img: Image
var width: int
var height: int
var clip := Rect2i()

func _init(w: int, h: int) -> void:
	width = w
	height = h
	img = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	clip = Rect2i(0, 0, w, h)

func set_clip(r: Rect2) -> void:
	var a := Vector2i(roundi(r.position.x), roundi(r.position.y))
	var b := Vector2i(roundi(r.end.x), roundi(r.end.y))
	clip = Rect2i(0, 0, width, height).intersection(Rect2i(a, b - a))

func fill_rect_f(r: Rect2, col: Color) -> void:
	var a := Vector2i(roundi(r.position.x), roundi(r.position.y))
	var b := Vector2i(roundi(r.end.x), roundi(r.end.y))
	var rr := clip.intersection(Rect2i(a, b - a))
	if rr.size.x > 0 and rr.size.y > 0:
		img.fill_rect(rr, col)

func fill_poly(pts: PackedVector2Array, col: Color) -> void:
	fill_polys([pts], col)

## Fill several sub-paths with the even-odd rule (inner sub-paths punch holes).
func fill_polys(polys: Array, col: Color) -> void:
	var ey0 := PackedFloat32Array()
	var ey1 := PackedFloat32Array()
	var ex0 := PackedFloat32Array()
	var esl := PackedFloat32Array()
	var ymin := 1.0e20
	var ymax := -1.0e20
	for poly in polys:
		var p: PackedVector2Array = poly
		var n := p.size()
		if n < 3:
			continue
		for i in n:
			var a := p[i]
			var b := p[(i + 1) % n]
			if is_equal_approx(a.y, b.y):
				continue
			var lo := a if a.y < b.y else b
			var hi := b if a.y < b.y else a
			ey0.append(lo.y)
			ey1.append(hi.y)
			ex0.append(lo.x)
			esl.append((hi.x - lo.x) / (hi.y - lo.y))
			ymin = minf(ymin, lo.y)
			ymax = maxf(ymax, hi.y)
	if ey0.is_empty():
		return
	var y_start := maxi(clip.position.y, ceili(ymin - 0.5))
	var y_end := mini(clip.end.y - 1, ceili(ymax - 0.5) - 1)
	var xs := PackedFloat32Array()
	var ne := ey0.size()
	for y in range(y_start, y_end + 1):
		var yc := float(y) + 0.5
		xs.clear()
		for i in ne:
			if yc >= ey0[i] and yc < ey1[i]:
				xs.append(ex0[i] + (yc - ey0[i]) * esl[i])
		if xs.size() < 2:
			continue
		xs.sort()
		var k := 0
		while k + 1 < xs.size():
			var x0 := maxi(clip.position.x, ceili(xs[k] - 0.5))
			var x1 := mini(clip.end.x, ceili(xs[k + 1] - 0.5))
			if x1 > x0:
				img.fill_rect(Rect2i(x0, y, x1 - x0, 1), col)
			k += 2

func circle(c: Vector2, r: float, col: Color) -> void:
	fill_poly(circle_pts(c, r), col)

static func circle_pts(c: Vector2, r: float) -> PackedVector2Array:
	var n := clampi(int(r * 1.2) + 10, 10, 72)
	var out := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		out.append(c + Vector2(cos(a), sin(a)) * r)
	return out

func ring(c: Vector2, r: float, t: float, col: Color) -> void:
	fill_polys([circle_pts(c, r), circle_pts(c, maxf(r - t, 0.1))], col)

## Stroke a polyline; each segment is its own quad (union by overdraw), joints/caps are round when thick enough.
func stroke(pts: PackedVector2Array, w: float, col: Color, closed: bool = false) -> void:
	var n := pts.size()
	if n < 2:
		return
	var segs := n if closed else n - 1
	for i in segs:
		var a := pts[i]
		var b := pts[(i + 1) % n]
		var d := b - a
		if d.length() < 0.001:
			continue
		var nrm := Vector2(-d.y, d.x).normalized() * w * 0.5
		fill_poly(PackedVector2Array([a + nrm, b + nrm, b - nrm, a - nrm]), col)
	if w > 1.6:
		for i in n:
			fill_poly(circle_pts(pts[i], w * 0.5), col)
