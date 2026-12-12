class_name FogIntel
extends RefCounted
## Fog-of-war information layer: what a human viewer may know about foreign military strength, and what it remembers of it.
## Everything the UI shows about foreign forces goes through here or through VisionSystem, so one test can enumerate the providers.
##
## Rules (docs/FOG_OF_WAR.md): exact numbers only for the viewer, its allies, vassals and overlord (they share sight). A country the
## viewer merely neighbours shows what stands in sight ("seen"); otherwise the last sighting ("last", with its turn) or nothing
## ("unknown"). The memory lives in state["intel"][viewer] = {"seen": {cid: {n, turn}}, "ghosts": {army_id: {pid, owner, naval, turn}}}
## (saved with the game, never read by the simulation or the AI).

const GHOST_TURNS := 24
const MAX_GHOSTS := 80

const EXACT := "exact"
const SEEN := "seen"
const LAST := "last"
const UNKNOWN := "unknown"

## The viewer itself, its allies, vassals and overlord: their forces are known exactly.
static func shares_sight(s: Dictionary, viewer: String, cid: String) -> bool:
	return cid == viewer or GS.allied(s, viewer, cid) or GS.overlord_of(s, cid) == viewer or GS.overlord_of(s, viewer) == cid

## Power score for ordering lists: the military part is left out for countries the viewer cannot see into.
static func safe_power(s: Dictionary, viewer: String, cid: String, fog: bool) -> float:
	if not fog or shares_sight(s, viewer, cid):
		return DiplomacySystem.power_score(s, cid)
	return DiplomacySystem.economic_power(s, cid) * 1.5 + DiplomacySystem.total_pop(s, cid) * 0.02

## What the viewer may say about the regiments (land) of `target`: {"kind", "lo", "hi", "turn"}.
static func strength(s: Dictionary, viewer: String, target: String, fog: bool, naval: bool = false) -> Dictionary:
	if not fog or shares_sight(s, viewer, target):
		var n := UnitUtil.country_regiments(s, target, naval)
		return {"kind": EXACT, "lo": n, "hi": n, "turn": int(s["turn"])}
	var seen := 0.0
	for aid in GS.armies_by_owner(s).get(target, []):
		var a: Dictionary = s["armies"][aid]
		if bool(a.get("naval", false)) == naval and VisionSystem.army_visible(s, viewer, a):
			seen += UnitUtil.army_size(a)
	if seen > 0.0:
		var r := VisionSystem.approx_range(seen)
		return {"kind": SEEN, "lo": r[0], "hi": r[1], "turn": int(s["turn"])}
	var rec: Dictionary = _memory(s, viewer).get("seen", {}).get(target + ("|n" if naval else ""), {})
	if not rec.is_empty():
		var r2 := VisionSystem.approx_range(float(rec["n"]))
		return {"kind": LAST, "lo": r2[0], "hi": r2[1], "turn": int(rec["turn"])}
	return {"kind": UNKNOWN, "lo": 0, "hi": 0, "turn": -1}

static func _memory(s: Dictionary, viewer: String) -> Dictionary:
	var intel: Dictionary = s.get("intel", {})
	return intel.get(viewer, {})

## Remembers what the viewer sees right now (call once per turn for every human player).
static func record(s: Dictionary, viewer: String) -> void:
	if viewer == "" or not s["countries"].has(viewer):
		return
	if not s.has("intel"):
		s["intel"] = {}
	var mem: Dictionary = s["intel"].get(viewer, {"seen": {}, "ghosts": {}})
	var seen: Dictionary = mem["seen"]
	var ghosts: Dictionary = mem["ghosts"]
	var now := {}
	var turn := int(s["turn"])
	var sums := {}
	for aid in s["armies"]:
		var a: Dictionary = s["armies"][aid]
		var o := str(a["owner"])
		if o == viewer or shares_sight(s, viewer, o):
			continue
		if not VisionSystem.army_visible(s, viewer, a):
			continue
		now[aid] = true
		var k := o + ("|n" if bool(a.get("naval", false)) else "")
		sums[k] = float(sums.get(k, 0.0)) + UnitUtil.army_size(a)
		ghosts[aid] = {"pid": str(a["loc"]), "owner": o, "naval": bool(a.get("naval", false)), "turn": turn}
	for k in sums:
		seen[k] = {"n": float(sums[k]), "turn": turn}
	for aid in ghosts.keys():
		if now.has(aid):
			continue
		var g: Dictionary = ghosts[aid]
		var gone: bool = not s["armies"].has(aid) or turn - int(g["turn"]) > GHOST_TURNS
		# the spot is in sight again and the army is not there: the memory is stale
		if not gone and VisionSystem.is_visible(s, viewer, str(g["pid"]), bool(g["naval"])):
			gone = true
		if gone:
			ghosts.erase(aid)
	if ghosts.size() > MAX_GHOSTS:
		var ids: Array = ghosts.keys()
		ids.sort_custom(func(x: Variant, y: Variant) -> bool: return int(ghosts[x]["turn"]) < int(ghosts[y]["turn"]))
		for i in ids.size() - MAX_GHOSTS:
			ghosts.erase(ids[i])
	s["intel"][viewer] = mem

static func record_all(s: Dictionary) -> void:
	for pl in s["players"]:
		record(s, str(pl))

## Last-known army positions (not currently in sight): [{pid, owner, naval, turn}] sorted for stable output.
static func ghosts(s: Dictionary, viewer: String, fog: bool) -> Array:
	var out: Array = []
	if not fog:
		return out
	var g: Dictionary = _memory(s, viewer).get("ghosts", {})
	var ids: Array = g.keys()
	ids.sort()
	for aid in ids:
		var e: Dictionary = g[aid]
		if s["armies"].has(aid) and VisionSystem.army_visible(s, viewer, s["armies"][aid]):
			continue
		out.append(e)
	return out
