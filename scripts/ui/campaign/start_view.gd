class_name StartView
extends RefCounted
## Initial camera of a campaign: frame the player's home region (the capital plus the provinces connected to it, up to
## CORE_MAX) instead of one province, so a newcomer sees their own country and its neighbours, never a patch of sea.

const CORE_MAX := 24
const MIN_ZOOM_FACTOR := 1.6   ## never wider than 1.6 x the map's minimum zoom (the world would be a blur)
const MAX_ZOOM := 3.2          ## never tighter than this: a one-province country still shows its surroundings
const FILL := 0.55             ## the region fills this share of the view (room for the HUD and panels around it)

## Capital first, then owned provinces reachable over owned land, breadth first (deterministic: sorted neighbours).
static func core_provinces(s: Dictionary, me: String) -> Array:
	var cap := str(s["countries"][me].get("capital", ""))
	if cap == "" or not s["provinces"].has(cap):
		return []
	var out: Array = [cap]
	var seen := {cap: true}
	var i := 0
	while i < out.size() and out.size() < CORE_MAX:
		var nbs: Array = (Defs.neighbors(str(out[i])) as Array).duplicate()
		nbs.sort()
		for nb in nbs:
			if out.size() < CORE_MAX and not seen.has(nb) and s["provinces"][nb]["owner"] == me:
				seen[nb] = true
				out.append(nb)
		i += 1
	return out

## Zoom that fits a world-space `box` into `view` pixels at FILL, clamped to [lo, hi].
static func zoom_for(box: Vector2, view: Vector2, lo: float, hi: float) -> float:
	var z := minf(view.x * FILL / maxf(box.x, 1.0), view.y * FILL / maxf(box.y, 1.0))
	return clampf(z, lo, maxf(lo, hi))

## Camera for `box` (world rect) so that it fills `free` (the part of the view no panel covers, in view pixels).
static func camera_for(box: Rect2, view: Vector2, free: Rect2, lo: float, hi: float) -> Dictionary:
	var z := zoom_for(box.size, free.size, lo, hi)
	var center := box.get_center() - (free.get_center() - view * 0.5) / z
	return {"zoom": z, "center": center}

static func frame(mv: MapView, s: Dictionary, me: String, free: Rect2 = Rect2()) -> void:
	var core := core_provinces(s, me)
	if core.is_empty():
		return
	var box := Rect2()
	for k in core.size():
		var r: Rect2 = mv.prov_bbox[Defs.province_index[core[k]]]
		box = r if k == 0 else box.merge(r)
	if free.size.x < 50.0 or free.size.y < 50.0:
		free = Rect2(Vector2.ZERO, mv.size)
	var cam := camera_for(box, mv.size, free, mv.min_zoom * MIN_ZOOM_FACTOR, MAX_ZOOM)
	mv.focus_on(cam["center"], float(cam["zoom"]), false)
