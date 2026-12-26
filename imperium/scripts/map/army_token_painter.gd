class_name ArmyTokenPainter
extends RefCounted
## Screen-space drawing of army / fleet tokens (see MapMarkers.army_tokens): a heater-shield banner in the owner's colour
## with crossed swords (land) or a ship (fleet) and the strength as a small badge. The rim tells whose it is: gold for
## the player's own, green for allies, red for enemies, dark for the rest; the selected token glows. At far zoom tokens
## collapse to small dots, and every size follows MapZoom.marker_scale so they never swallow the map.

const INK := Color(0.07, 0.05, 0.04, 0.95)
const GOLD := Color(0.96, 0.8, 0.28)
const ALLY := Color(0.45, 0.85, 0.5)
const FOE := Color(0.88, 0.2, 0.16)
const DOT_ZOOM := 0.6          # below: dots
const BADGE_ZOOM := 0.9        # below: no count badge
const W := 15.0                # base shield width / height (px at marker scale 1)
const H := 19.0

static func rim_color(t: Dictionary) -> Color:
	if t.get("own", false):
		return GOLD
	if t.get("hostile", false):
		return FOE
	if t.get("shared", false):
		return ALLY
	return INK

## Draws every token inside the viewport; the selected one last so it is never covered. Returns the number drawn.
static func draw_tokens(ci: CanvasItem, view: MapView, font: Font, tokens: Array) -> int:
	var vr := Rect2(Vector2.ZERO, view.size).grow(24.0)
	var z := view.zoom
	var sc := MapZoom.marker_scale(z)
	var drawn := 0
	var sel: Array = []
	for t in tokens:
		var sp := _screen_pos(view, t, sc, z)
		if not vr.has_point(sp):
			continue
		if t.get("sel", false):
			sel.append([t, sp])
			continue
		_token(ci, font, t, sp, sc, z)
		drawn += 1
	for e in sel:
		_token(ci, font, e[0], e[1], sc, z)
		drawn += 1
	return drawn

## Screen rect covered by a token (shield, shadow and count badge; the dot at far zoom): labels keep clear of it.
static func token_rect(view: MapView, t: Dictionary) -> Rect2:
	var z := view.zoom
	var sc := MapZoom.marker_scale(z)
	var sp := _screen_pos(view, t, sc, z)
	if z < DOT_ZOOM:
		var r := 4.5 * sc + 2.0
		return Rect2(sp - Vector2(r, r), Vector2(r, r) * 2.0)
	var r := Rect2(sp - Vector2(W * sc * 0.5 + 2.0, H * sc * 0.5 + 2.0), Vector2(W * sc + 4.0, H * sc + 4.0))
	if z >= BADGE_ZOOM:
		r = r.merge(Rect2(sp + Vector2(W * sc * 0.5 - 6.0 * sc, H * sc * 0.5 - 8.0 * sc), Vector2(14.0, 14.0) * sc))
	return r

## Smallest radius (screen px) within which a tap counts as hitting a token: 22 dp, the half of a 44 dp touch target. The drawn token stays
## small (a ghost is ~22 px at 854 wide); this invisible area is what a finger has to hit.
static func tap_radius(z: float) -> float:
	var r := maxf(Layout.dp_px(22.0), 26.0)
	return r if z >= DOT_ZOOM else r * 0.55   # far-zoom dots are dense: a smaller area so they do not swallow province taps

## Two tokens whose distances to the finger differ by less than this (dp) cannot be told apart: the caller opens a selector instead of guessing.
const AMBIGUITY_DP := 4.0

## Every token whose hit area (screen-space, from the real drawn position incl. zoom, fan offset and stacking) contains `mp`, nearest first.
## Ties are broken by what the token is (own before foreign, land before sea, owner, province), never by array order. [{t, d}]
static func hit_tokens(view: MapView, tokens: Array, mp: Vector2, radius: float) -> Array:
	var sc := MapZoom.marker_scale(view.zoom)
	var out: Array = []
	for t: Dictionary in tokens:
		var sp := _screen_pos(view, t, sc, view.zoom)
		if absf(sp.x - mp.x) > radius or absf(sp.y - mp.y) > radius:
			continue   # cheap reject: most tokens are far from the finger
		var d := sp.distance_to(mp)
		if d < radius:
			out.append({"t": t, "d": d})
	out.sort_custom(_nearer)
	return out

static func _nearer(x: Dictionary, y: Dictionary) -> bool:
	var dx: float = snappedf(float(x["d"]), 0.01)
	var dy: float = snappedf(float(y["d"]), 0.01)
	if dx != dy:
		return dx < dy
	var tx: Dictionary = x["t"]
	var ty: Dictionary = y["t"]
	if bool(tx.get("own", false)) != bool(ty.get("own", false)):
		return bool(tx.get("own", false))
	if bool(tx.get("naval", false)) != bool(ty.get("naval", false)):
		return not bool(tx.get("naval", false))
	if str(tx["owner"]) != str(ty["owner"]):
		return str(tx["owner"]) < str(ty["owner"])
	return str(tx["pid"]) < str(ty["pid"])

## True when the two nearest hits are too close to call (see AMBIGUITY_DP).
static func is_ambiguous(hits: Array) -> bool:
	return hits.size() >= 2 and float(hits[1]["d"]) - float(hits[0]["d"]) < Layout.dp_px(AMBIGUITY_DP)

## The token nearest to screen point `mp` within `radius` (the tap slop of the gesture layer is added by the caller); {} when none.
static func hit_token(view: MapView, tokens: Array, mp: Vector2, radius: float) -> Dictionary:
	var hits := hit_tokens(view, tokens, mp, radius)
	return {} if hits.is_empty() else hits[0]["t"]

## Province id of the token nearest to screen point `mp` within `radius`, or "".
static func hit_pid(view: MapView, tokens: Array, mp: Vector2, radius: float) -> String:
	return str(hit_token(view, tokens, mp, radius).get("pid", ""))

## Anchor of a token: the province point, fanned out sideways when several tokens share the province.
static func _screen_pos(view: MapView, t: Dictionary, sc: float, z: float) -> Vector2:
	var step := (4.0 if z < DOT_ZOOM else (W - 3.0) * sc)
	var fan := (float(t.get("slot", 0)) - float(int(t.get("slots", 1)) - 1) * 0.5) * step
	return view.world_to_screen(t["pos"]) + Vector2(fan, -3.0 * sc)

static func _token(ci: CanvasItem, font: Font, t: Dictionary, sp: Vector2, sc: float, z: float) -> void:
	var col: Color = t["color"]
	var rim := rim_color(t)
	var ghost: bool = t.get("ghost", false)   # last-known position (fog of war): faded, count shown as "?"
	if ghost:
		col = Color(col, 0.62)
		rim = Color(rim, 0.85)
	var sel: bool = t.get("sel", false)
	if z < DOT_ZOOM:
		var r := 4.5 * sc
		if sel:
			ci.draw_circle(sp, r + 4.0, Color(GOLD, 0.35))
		ci.draw_circle(sp, r + 1.8, rim if rim != INK else Color(0, 0, 0, 0.9))
		ci.draw_circle(sp, r, col)
		return
	var w := W * sc
	var h := H * sc
	var pts := shield_points(sp, w, h)
	if sel:
		ci.draw_circle(sp + Vector2(0, h * 0.05), h * 0.95, Color(GOLD, 0.3))
	ci.draw_colored_polygon(shield_points(sp + Vector2(0, 1.2), w + 3.0, h + 3.0), Color(0, 0, 0, 0.35))   # soft drop shadow
	ci.draw_colored_polygon(pts, col)
	# darker pennant band along the top edge
	ci.draw_colored_polygon(PackedVector2Array([pts[0], pts[1], pts[1] + Vector2(0, h * 0.2), pts[0] + Vector2(0, h * 0.2)]), col.darkened(0.3))
	var closed := pts.duplicate()
	closed.append(pts[0])
	ci.draw_polyline(closed, rim, (3.0 if sel else 2.2) if rim != INK else 1.6, true)
	var ink := Color.BLACK if col.get_luminance() > 0.55 else Color.WHITE
	var c := sp + Vector2(0, h * 0.06)
	if t.get("naval", false):
		_ship_icon(ci, c, sc, ink)
	else:
		_swords_icon(ci, c, sc, ink)
	if z >= BADGE_ZOOM:
		_badge(ci, font, sp + Vector2(w * 0.5, h * 0.5 - 1.0 * sc), sc, -1 if ghost else int(round(float(t["n"]))), rim)

## Heater shield: flat top, straight sides, pointed bottom, centred on `c`.
static func shield_points(c: Vector2, w: float, h: float) -> PackedVector2Array:
	var hw := w * 0.5
	var hh := h * 0.5
	return PackedVector2Array([c + Vector2(-hw, -hh), c + Vector2(hw, -hh), c + Vector2(hw, hh * 0.15), c + Vector2(hw * 0.62, hh * 0.62),
		c + Vector2(0, hh), c + Vector2(-hw * 0.62, hh * 0.62), c + Vector2(-hw, hh * 0.15)])

static func _swords_icon(ci: CanvasItem, c: Vector2, sc: float, ink: Color) -> void:
	var r := 4.6 * sc
	ci.draw_line(c + Vector2(-r, -r), c + Vector2(r, r), ink, 1.8)
	ci.draw_line(c + Vector2(r, -r), c + Vector2(-r, r), ink, 1.8)
	# crossguards
	ci.draw_line(c + Vector2(-r, -r * 0.2), c + Vector2(-r * 0.2, -r), ink, 1.4)
	ci.draw_line(c + Vector2(r, -r * 0.2), c + Vector2(r * 0.2, -r), ink, 1.4)

static func _ship_icon(ci: CanvasItem, c: Vector2, sc: float, ink: Color) -> void:
	var u := 4.2 * sc
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-u * 1.2, u * 0.3), c + Vector2(u * 1.2, u * 0.3), c + Vector2(u * 0.7, u * 1.0), c + Vector2(-u * 0.7, u * 1.0)]), ink)
	ci.draw_line(c + Vector2(0, u * 0.3), c + Vector2(0, -u * 1.1), ink, 1.4)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.8, -u * 1.0), c + Vector2(u * 1.1, u * 0.0), c + Vector2(0.8, u * 0.0)]), ink)

static func badge_text(n: int) -> String:
	if n < 0:
		return "?"
	return "%.1fk" % (float(n) / 1000.0) if n >= 10000 else str(n)

static func _badge(ci: CanvasItem, font: Font, p: Vector2, sc: float, n: int, rim: Color) -> void:
	var txt := badge_text(n)
	var r := (6.2 + 1.2 * float(maxi(txt.length() - 2, 0))) * sc
	ci.draw_circle(p, r + 1.0, rim if rim != INK else Color(0.95, 0.92, 0.85, 0.9))
	ci.draw_circle(p, r, Color(0.1, 0.08, 0.06, 0.96))
	MapText.draw(ci, font, p + Vector2(-r - 4.0, 3.6 * sc), txt, int(clampf(10.0 * sc, 9.0, 14.0)), Color(1, 0.97, 0.88), 0, Color.BLACK, (r + 4.0) * 2.0)
