class_name FlagPaint
extends RefCounted
## Renders a flag spec (see docs/FLAGS.md "Spec language") into an Image with the software rasteriser.
## Spec: {ar: aspect, shape: rect|swallow|pennant|banner, ops: [[op, args...], ...]}. Coordinates are fractions of the
## current frame (flag, or the region/canton being painted); thicknesses and charge sizes are fractions of frame height.

const TINCT := {
	"red": "#b3232f", "gules": "#b3232f", "crimson": "#8f1d2c", "scarlet": "#cf2a2a", "maroon": "#6e1f2b",
	"white": "#f5f1e6", "argent": "#f5f1e6", "silver": "#d5d6d8",
	"gold": "#e0b030", "or": "#e0b030", "yellow": "#f0c930", "saffron": "#e8962a", "orange": "#e07a22",
	"blue": "#1f428f", "azure": "#1f428f", "navy": "#14284f", "sky": "#5d93d1", "teal": "#1d7f86",
	"green": "#23703c", "vert": "#23703c", "emerald": "#0d8a52", "olive": "#6a7a2e",
	"black": "#1b1a19", "sable": "#1b1a19", "grey": "#7d7f84", "brown": "#6b4a2b",
	"purple": "#5f2b6c", "purpure": "#5f2b6c", "pink": "#d98aa6", "tan": "#c9a56c",
}
const INK := Color(0.09, 0.07, 0.06)

static func col(v: Variant) -> Color:
	var s := str(v)
	if s.begins_with("#"):
		return Color.html(s)
	if TINCT.has(s):
		return Color.html(TINCT[s])
	return Color.MAGENTA

static func ink_for(c: Color) -> Color:
	return c.lerp(INK, 0.72) if c.get_luminance() > 0.38 else c.lerp(Color.WHITE, 0.6)

static func ss_for(w: int) -> int:
	if w <= 64:
		return 4
	if w <= 180:
		return 3
	return 2

## Shape outline polygon in unit coordinates of the flag rectangle.
static func shape_poly(shape: String) -> PackedVector2Array:
	match shape:
		"swallow":
			return PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(0.78, 0.5), Vector2(1, 1), Vector2(0, 1)])
		"pennant":
			return PackedVector2Array([Vector2(0, 0), Vector2(1, 0.5), Vector2(0, 1)])
		"banner":
			return PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.88), Vector2(0.75, 1), Vector2(0.5, 0.88), Vector2(0.25, 1), Vector2(0, 0.88)])
		"tails":
			return PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(0.85, 0.2), Vector2(1, 0.4), Vector2(0.85, 0.6), Vector2(1, 0.8), Vector2(0.85, 1), Vector2(0, 1)])
		"nepal":
			return PackedVector2Array([Vector2(0, 0), Vector2(0.72, 0.42), Vector2(0.36, 0.42), Vector2(0.72, 1), Vector2(0, 1)])
		"square_swallow":
			return PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.33), Vector2(0.7, 0.33), Vector2(0.7, 0.66), Vector2(1, 0.66), Vector2(1, 1), Vector2(0, 1)])
	return PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])

static var _src: Dictionary = {}

## Decode the PNG bytes directly. The files are imported with importer=keep (see assets/flags/*.png.import) so they ship in the
## export as plain files; load()/Texture2D.get_image() is avoided because on a GPU renderer it is a texture read-back.
static func load_flag_source(path: String) -> Image:
	if not _src.has(path):
		var img: Image = null
		if FileAccess.file_exists(path):
			var im := Image.new()
			if im.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) == OK:
				img = im
		_src[path] = img
	return _src[path]

## Verified real image (Wikimedia Commons PNG under assets/flags/, see data/flags_sources.json): aspect-preserving fit,
## Lanczos/cubic resample, thin outline like the painted flags. Falls back to a grey frame if the file cannot be loaded.
static func render_image_flag(spec: Dictionary, w: int, h: int) -> Image:
	var path := str(spec.get("image", ""))
	var out := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var src: Image = load_flag_source(path)
	if src == null:
		out.fill(Color(0.5, 0.5, 0.5))
		return out
	var ar := float(src.get_width()) / float(src.get_height())
	var fw := w
	var fh := roundi(float(w) / ar)
	if fh > h:
		fh = h
		fw = roundi(float(h) * ar)
	fw = maxi(fw, 2)
	fh = maxi(fh, 2)
	var img := src.duplicate() as Image
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(fw, fh, Image.INTERPOLATE_LANCZOS if fw < src.get_width() else Image.INTERPOLATE_CUBIC)
	var o := Vector2i((w - fw) / 2, (h - fh) / 2)
	if spec.has("backdrop"):   # coats of arms come on transparent ground: seat them on a parchment banner
		out.fill_rect(Rect2i(o.x, o.y, fw, fh), Color.html(str(spec["backdrop"])))
	out.blend_rect(img, Rect2i(0, 0, fw, fh), o)
	var edge := Color(0.08, 0.06, 0.05, 0.9)
	out.fill_rect(Rect2i(o.x, o.y, fw, 1), edge)
	out.fill_rect(Rect2i(o.x, o.y + fh - 1, fw, 1), edge)
	out.fill_rect(Rect2i(o.x, o.y, 1, fh), edge)
	out.fill_rect(Rect2i(o.x + fw - 1, o.y, 1, fh), edge)
	return out

## Render into a w x h image (flag letter-boxed to its aspect ratio, centred).
static func render(spec: Dictionary, w: int, h: int) -> Image:
	if spec.has("image"):
		return render_image_flag(spec, w, h)
	var ss := ss_for(w)
	var cw := w * ss
	var ch := h * ss
	var ar: float = float(spec.get("ar", 1.5))
	var fw := float(cw)
	var fh := fw / ar
	if fh > ch:
		fh = float(ch)
		fw = fh * ar
	var frame := Rect2((cw - fw) * 0.5, (ch - fh) * 0.5, fw, fh)
	var r := FlagRaster.new(cw, ch)
	r.set_clip(frame)
	r.fill_rect_f(frame, Color(0.5, 0.5, 0.5))
	for op in spec.get("ops", []):
		_op(r, frame, op)
	r.set_clip(Rect2(0, 0, cw, ch))
	if spec.get("shade", true):
		_apply_cloth(r.img, frame)
	var shape := str(spec.get("shape", "rect"))
	var poly := PackedVector2Array()
	for p in shape_poly(shape):
		poly.append(frame.position + p * frame.size)
	var canvas := r.img
	if shape != "rect":
		var mask := FlagRaster.new(cw, ch)
		mask.fill_poly(poly, Color.WHITE)
		var out := Image.create_empty(cw, ch, false, Image.FORMAT_RGBA8)
		out.blit_rect_mask(canvas, mask.img, Rect2i(0, 0, cw, ch), Vector2i.ZERO)
		canvas = out
		r.img = out
	if spec.get("outline", true):
		r.stroke(poly, maxf(float(ss) * 0.9, 1.0), Color(0.08, 0.06, 0.05), true)
	if ss > 1:
		canvas.resize(w, h, Image.INTERPOLATE_LANCZOS)
	return canvas

static var _cloth: Image = null

## Subtle cloth shading (soft vertical folds, lit from the top-left, darker edges) as a cached low-res overlay stretched over the flag.
static func cloth_overlay() -> Image:
	if _cloth == null:
		const W := 48
		const H := 32
		_cloth = Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
		for y in H:
			for x in W:
				var u := float(x) / float(W - 1)
				var v := float(y) / float(H - 1)
				var fold := 0.075 * sin(u * TAU * 1.5 + 0.5 + v * 0.8) * (0.35 + 0.65 * u)
				var light := 0.07 * (0.5 - u) + 0.05 * (0.5 - v)
				var edge := 1.0 - minf(minf(u, 1.0 - u) * 7.0, minf(v, 1.0 - v) * 9.0)
				var t := fold + light - 0.09 * maxf(edge, 0.0)
				_cloth.set_pixel(x, y, Color(1, 1, 1, t) if t > 0.0 else Color(0, 0, 0, -t))
	return _cloth

static func _apply_cloth(img: Image, frame: Rect2) -> void:
	var fw := maxi(roundi(frame.size.x), 2)
	var fh := maxi(roundi(frame.size.y), 2)
	var ov := cloth_overlay().duplicate() as Image
	ov.resize(fw, fh, Image.INTERPOLATE_BILINEAR)
	img.blend_rect(ov, Rect2i(0, 0, fw, fh), Vector2i(roundi(frame.position.x), roundi(frame.position.y)))

static func _pt(f: Rect2, u: float, v: float) -> Vector2:
	return f.position + Vector2(u * f.size.x, v * f.size.y)

static func _num(op: Array, i: int, d: float) -> float:
	return float(op[i]) if i < op.size() else d

static func _weights(op: Array) -> Array:
	var out: Array = []
	for i in range(1, op.size()):
		var s := str(op[i])
		var w := 1.0
		if ":" in s:
			var parts := s.split(":")
			s = parts[0]
			w = float(parts[1])
		out.append([col(s), w])
	return out

static func _band(r: FlagRaster, a: Vector2, b: Vector2, wpx: float, c: Color) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x) * wpx * 0.5
	r.fill_poly(PackedVector2Array([a - d * 4000.0 + n, b + d * 4000.0 + n, b + d * 4000.0 - n, a - d * 4000.0 - n]), c)

static func _op(r: FlagRaster, f: Rect2, op: Array) -> void:
	var kind := str(op[0])
	match kind:
		"f":
			r.fill_rect_f(f, col(op[1]))
		"h":
			var ws := _weights(op)
			var total := 0.0
			for e in ws:
				total += float(e[1])
			var y := f.position.y
			for e in ws:
				var hh := f.size.y * float(e[1]) / total
				r.fill_rect_f(Rect2(f.position.x, y, f.size.x, hh), e[0])
				y += hh
		"v":
			var ws2 := _weights(op)
			var tot2 := 0.0
			for e in ws2:
				tot2 += float(e[1])
			var x := f.position.x
			for e in ws2:
				var ww := f.size.x * float(e[1]) / tot2
				r.fill_rect_f(Rect2(x, f.position.y, ww, f.size.y), e[0])
				x += ww
		"+":
			var th := _num(op, 2, 0.2) * f.size.y
			var cx := _num(op, 3, 0.5)
			var cy := _num(op, 4, 0.5)
			var c := col(op[1])
			r.fill_rect_f(Rect2(f.position.x, f.position.y + cy * f.size.y - th * 0.5, f.size.x, th), c)
			r.fill_rect_f(Rect2(f.position.x + cx * f.size.x - th * 0.5, f.position.y, th, f.size.y), c)
		"x":
			var wpx := _num(op, 2, 0.2) * f.size.y
			_band(r, f.position, f.end, wpx, col(op[1]))
			_band(r, Vector2(f.end.x, f.position.y), Vector2(f.position.x, f.end.y), wpx, col(op[1]))
		"bend":
			_band(r, f.position, f.end, _num(op, 2, 0.3) * f.size.y, col(op[1]))
		"bends":
			_band(r, Vector2(f.end.x, f.position.y), Vector2(f.position.x, f.end.y), _num(op, 2, 0.3) * f.size.y, col(op[1]))
		"pale":
			r.fill_rect_f(Rect2(f.position.x + _num(op, 2, 0.33) * f.size.x, f.position.y, (_num(op, 3, 0.66) - _num(op, 2, 0.33)) * f.size.x, f.size.y), col(op[1]))
		"fess":
			r.fill_rect_f(Rect2(f.position.x, f.position.y + _num(op, 2, 0.33) * f.size.y, f.size.x, (_num(op, 3, 0.66) - _num(op, 2, 0.33)) * f.size.y), col(op[1]))
		"rect":
			r.fill_rect_f(Rect2(_pt(f, _num(op, 2, 0), _num(op, 3, 0)), Vector2((_num(op, 4, 1) - _num(op, 2, 0)) * f.size.x, (_num(op, 5, 1) - _num(op, 3, 0)) * f.size.y)), col(op[1]))
		"tri":
			var apex := _pt(f, _num(op, 2, 0.5), _num(op, 3, 0.5))
			r.fill_poly(PackedVector2Array([f.position, apex, Vector2(f.position.x, f.end.y)]), col(op[1]))
		"trir":
			var apx := _pt(f, 1.0 - _num(op, 2, 0.5), _num(op, 3, 0.5))
			r.fill_poly(PackedVector2Array([Vector2(f.end.x, f.position.y), apx, f.end]), col(op[1]))
		"poly":
			var pts := PackedVector2Array()
			var arr: Array = op[2]
			for i in range(0, arr.size() - 1, 2):
				pts.append(_pt(f, float(arr[i]), float(arr[i + 1])))
			r.fill_poly(pts, col(op[1]))
		"circ":
			r.circle(_pt(f, _num(op, 2, 0.5), _num(op, 3, 0.5)), _num(op, 4, 0.3) * f.size.y, col(op[1]))
		"ring":
			r.ring(_pt(f, _num(op, 2, 0.5), _num(op, 3, 0.5)), _num(op, 4, 0.3) * f.size.y, _num(op, 5, 0.05) * f.size.y, col(op[1]))
		"rays":
			_rays(r, f, op)
		"border":
			var bt := _num(op, 2, 0.08) * f.size.y
			var bc := col(op[1])
			r.fill_rect_f(Rect2(f.position, Vector2(f.size.x, bt)), bc)
			r.fill_rect_f(Rect2(Vector2(f.position.x, f.end.y - bt), Vector2(f.size.x, bt)), bc)
			r.fill_rect_f(Rect2(f.position, Vector2(bt, f.size.y)), bc)
			r.fill_rect_f(Rect2(Vector2(f.end.x - bt, f.position.y), Vector2(bt, f.size.y)), bc)
		"frame":
			var ins := _num(op, 2, 0.06) * f.size.y
			var ft := _num(op, 3, 0.04) * f.size.y
			var fr := Rect2(f.position + Vector2(ins, ins), f.size - Vector2(ins, ins) * 2.0)
			var fc := col(op[1])
			r.fill_rect_f(Rect2(fr.position, Vector2(fr.size.x, ft)), fc)
			r.fill_rect_f(Rect2(Vector2(fr.position.x, fr.end.y - ft), Vector2(fr.size.x, ft)), fc)
			r.fill_rect_f(Rect2(fr.position, Vector2(ft, fr.size.y)), fc)
			r.fill_rect_f(Rect2(Vector2(fr.end.x - ft, fr.position.y), Vector2(ft, fr.size.y)), fc)
		"bendy":
			var nb := int(_num(op, 3, 6))
			var bw := (f.size.x + f.size.y) / float(nb)
			var dgl := (f.end - f.position).normalized()
			var nrm2 := Vector2(-dgl.y, dgl.x)
			var cc := f.get_center()
			var span2 := float(nb)
			for i in nb:
				if i % 2 == 1:
					continue
				var off := (float(i) - span2 * 0.5 + 0.5) * bw * 0.62
				_band(r, cc + nrm2 * off, cc + nrm2 * off + dgl * 10.0, bw * 0.62, col(op[1]))
		"taeguk":
			var tc := _pt(f, _num(op, 3, 0.5), _num(op, 4, 0.5))
			var tr := _num(op, 5, 0.25) * f.size.y
			var tpts_u := PackedVector2Array()
			var tpts_l := PackedVector2Array()
			var rot := deg_to_rad(_num(op, 6, 0.0))
			for i in 33:
				var ang := PI * float(i) / 32.0
				tpts_u.append(tc + Vector2(-cos(ang), -sin(ang)).rotated(rot) * tr)
				tpts_l.append(tc + Vector2(cos(ang), sin(ang)).rotated(rot) * tr)
			r.fill_poly(tpts_u, col(op[1]))
			r.fill_poly(tpts_l, col(op[2]))
			r.circle(tc + Vector2(-tr * 0.5, 0).rotated(rot), tr * 0.5, col(op[1]))
			r.circle(tc + Vector2(tr * 0.5, 0).rotated(rot), tr * 0.5, col(op[2]))
		"chequy":
			var nx := int(_num(op, 3, 6))
			var ny := int(_num(op, 4, 4))
			var c1 := col(op[1])
			var c2 := col(op[2])
			for ix in nx:
				for iy in ny:
					var cell := Rect2(f.position.x + f.size.x * ix / nx, f.position.y + f.size.y * iy / ny, f.size.x / nx + 0.5, f.size.y / ny + 0.5)
					r.fill_rect_f(cell, c1 if (ix + iy) % 2 == 0 else c2)
		"lozy":
			_lozy(r, f, op)
		"semy":
			_semy(r, f, op)
		"region":
			var sub := Rect2(_pt(f, float(op[1]), float(op[2])), Vector2((float(op[3]) - float(op[1])) * f.size.x, (float(op[4]) - float(op[2])) * f.size.y))
			var old := r.clip
			r.set_clip(Rect2(sub).intersection(Rect2(Vector2(old.position), Vector2(old.size))))
			for sop in op[5]:
				_op(r, sub, sop)
			r.clip = old
		"ch":
			_charge(r, f, op)

static func _charge(r: FlagRaster, f: Rect2, op: Array) -> void:
	var name := str(op[1])
	var c := _pt(f, float(op[2]), float(op[3]))
	var sc := float(op[4]) * f.size.y * 0.5
	var a := col(op[5]) if op.size() > 5 else Color.WHITE
	var b := col(op[6]) if op.size() > 6 and str(op[6]) != "" else ink_for(a)
	var rot := deg_to_rad(_num(op, 7, 0.0))
	draw_charge(r, name, c, sc, a, b, rot)

static func draw_charge(r: FlagRaster, name: String, c: Vector2, sc: float, a: Color, b: Color, rot: float = 0.0) -> void:
	var ink := ink_for(a)
	for layer in FlagCharges.layers(name):
		var colr := a
		match str(layer["slot"]):
			"b":
				colr = b
			"i":
				colr = ink
			"w":
				colr = Color(0.96, 0.94, 0.88)
			"k":
				colr = INK
		var polys: Array = []
		for p in layer["polys"]:
			var q := PackedVector2Array()
			for v in (p as PackedVector2Array):
				q.append(c + (v.rotated(rot) if rot != 0.0 else v) * sc)
			polys.append(q)
		if layer["t"] == "f":
			r.fill_polys(polys, colr)
		else:
			for q in polys:
				r.stroke(q, maxf(float(layer["w"]) * sc, 1.0), colr, bool(layer.get("closed", false)))

static func _rays(r: FlagRaster, f: Rect2, op: Array) -> void:
	var c := _pt(f, _num(op, 2, 0.5), _num(op, 3, 0.5))
	var r0 := _num(op, 4, 0.1) * f.size.y
	var r1 := _num(op, 5, 0.5) * f.size.y
	var n := int(_num(op, 6, 16))
	var ph := deg_to_rad(_num(op, 7, 0.0))
	var colr := col(op[1])
	for i in n:
		var a0 := ph + TAU * float(i) / float(n)
		var half := PI / float(n) * 0.8
		r.fill_poly(PackedVector2Array([c + Vector2(cos(a0 - half), sin(a0 - half)) * r0, c + Vector2(cos(a0), sin(a0)) * r1, c + Vector2(cos(a0 + half), sin(a0 + half)) * r0]), colr)

static func _lozy(r: FlagRaster, f: Rect2, op: Array) -> void:
	var n := int(_num(op, 2, 6))
	var rot := deg_to_rad(_num(op, 3, 0.0))
	var colr := col(op[1])
	var cell := f.size.y / float(n)
	var cen := f.get_center()
	var span := int(maxf(f.size.x, f.size.y) / cell) + 3
	for ix in range(-span, span):
		for iy in range(-span, span):
			var p := Vector2((ix + 0.5 * (iy & 1)) * cell * 1.2, iy * cell * 0.5)
			var d := PackedVector2Array([Vector2(0, -cell * 0.5), Vector2(cell * 0.6, 0), Vector2(0, cell * 0.5), Vector2(-cell * 0.6, 0)])
			var q := PackedVector2Array()
			for v in d:
				q.append(cen + (p + v * 0.95).rotated(rot))
			r.fill_poly(q, colr)

static func _semy(r: FlagRaster, f: Rect2, op: Array) -> void:
	var name := str(op[1])
	var a := col(op[2])
	var hh := _num(op, 3, 0.2)
	var nx := int(_num(op, 4, 5))
	var ny := int(_num(op, 5, 4))
	var stagger := _num(op, 6, 1.0) > 0.5
	var b := ink_for(a)
	for iy in ny:
		for ix in nx:
			var u := (float(ix) + 0.5 + (0.5 if stagger and iy % 2 == 1 else 0.0)) / float(nx)
			var v := (float(iy) + 0.5) / float(ny)
			draw_charge(r, name, _pt(f, u, v), hh * f.size.y * 0.5, a, b)
