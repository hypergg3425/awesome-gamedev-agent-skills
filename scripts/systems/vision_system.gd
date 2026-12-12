class_name VisionSystem
extends RefCounted
## Fog of war: which provinces a country can currently see foreign armies and fleets in. This is information only; the
## simulation and the AI never consult it. Maps and ownership stay known, only foreign units (and what derives from
## them: battle flashes, military / naval map modes, province army lists) are hidden when out of sight.
##
## Modes (the Settings row "fog_mode", docs/FOG_OF_WAR.md): OFF sees everything; STANDARD and STRICT differ in own reach.
## Sources of sight:
##   * the viewer's own provinces (owned or controlled) and armies see outward: STANDARD 2 hops, STRICT 1 hop.
##     STANDARD only: a fort of level >= 3 / a general with tactics >= 7 adds one hop
##   * allies, vassals and the overlord contribute only what they own / control and the provinces their armies stand in
##     (range 0, no outward ring) in both modes
##   * the country modifier "vision_range" (techs / buildings) adds hops to the viewer's own reach
##   * spy networks: level >= 2 shows the target's capital region, level >= 4 the whole target
##   * the viewer's own fleets watch their sea zone: foreign fleets in ports of that zone are visible. Allied / vassal
##     fleets reveal only the port they stand in (like any allied army), never the rest of their zone
## The result is cached in state["_c"]["vision"], keyed by viewer and a signature of everything it depends on.

const OFF := "off"
const STANDARD := "standard"
const STRICT := "strict"
const MODES: Array = [OFF, STANDARD, STRICT]

const BASE_RANGE := 1
const STANDARD_RANGE := 2
const FORT_RANGE_LEVEL := 3
const GENERAL_RANGE_TAC := 7
const SPY_REGION_LEVEL := 2
const SPY_FULL_LEVEL := 4

## Current fog mode (kept in sync with the Settings value "fog_mode" by Settings.apply_runtime; tests set it directly).
static var mode: String = STANDARD

static func setting_on() -> bool:
	return mode != OFF

## Migrates the pre-modes boolean setting: on -> standard, off -> off.
static func mode_from_legacy(on: bool) -> String:
	return STANDARD if on else OFF

## Fog applies to a human viewer only: observers, editors and AI-vs-AI runs (no live country) see everything.
static func fog_active(s: Dictionary, viewer: String, setting_on: bool) -> bool:
	if not setting_on or viewer == "" or bool(s.get("game_over", false)):
		return false
	var c: Dictionary = s["countries"].get(viewer, {})
	return not c.is_empty() and bool(c.get("alive", false)) and viewer in (s.get("players", []) as Array)

## Countries whose eyes the viewer shares: itself, allies, vassals and the overlord.
static func sharers(s: Dictionary, viewer: String) -> Array:
	var out: Array = [viewer]
	var ol := GS.overlord_of(s, viewer)
	if ol != "" and s["countries"].has(ol):
		out.append(ol)
	for cid in s["countries"]:
		if cid == viewer or cid == "REB":
			continue
		var c: Dictionary = s["countries"][cid]
		if not c.get("alive", false):
			continue
		if GS.allied(s, viewer, cid) or str(c.get("overlord", "")) == viewer:
			out.append(cid)
	return out

static func _signature(s: Dictionary, group: Array) -> int:
	var h := int(s["turn"]) * 7919 + group.size() + (17 if mode == STRICT else 0)
	var idx: Dictionary = GS.armies_by_owner(s)
	for cid in group:
		h = (h * 31 + hash(cid)) & 0x7fffffff
		for aid in idx.get(cid, []):
			var a: Dictionary = s["armies"][aid]
			h = (h * 31 + hash(str(a["loc"]))) & 0x7fffffff
		h = (h * 31 + int(Mods.get_mod(s, cid, "vision_range") * 10.0) + GS.owned(s, cid).size() * 131 + GS.controlled(s, cid).size()) & 0x7fffffff
	var net: Dictionary = (s["countries"][group[0]].get("esp", {}) as Dictionary).get("net", {})
	for tid in net:
		h = (h * 31 + hash(tid) + int((net[tid] as Dictionary).get("lvl", 0))) & 0x7fffffff
	return h

## Provinces one hop away: land neighbours and the far shore of a strait (a sea border within sight).
static func _reach(pid: String) -> Array:
	var sl: Array = Defs.sea_links(pid)
	if sl.is_empty():
		return Defs.neighbors(pid)
	var out: Array = Defs.neighbors(pid).duplicate()
	for l in sl:
		if l[1] == "strait":
			out.append(l[0])
	return out

## {"land": {pid: true}, "naval": {pid: true}} for the viewer. Cheap enough to rebuild per army move (see tests).
static func compute(s: Dictionary, viewer: String) -> Dictionary:
	var cache: Dictionary = s["_c"].get("vision", {})
	var group := sharers(s, viewer)
	var sig := _signature(s, group)
	if cache.has(viewer) and int(cache[viewer]["sig"]) == sig:
		return cache[viewer]
	var best := {}   # pid -> remaining hops
	var buckets: Array = []
	var extra := int(Mods.get_mod(s, viewer, "vision_range"))
	var own_base := STANDARD_RANGE if mode == STANDARD else BASE_RANGE
	var max_r := STANDARD_RANGE + 1 + extra
	for _i in max_r + 1:
		buckets.append([])
	var seed_at := func(pid: String, r: int) -> void:
		r = mini(r, max_r)
		if int(best.get(pid, -1)) < r:
			best[pid] = r
			(buckets[r] as Array).append(pid)
	var armies_idx: Dictionary = GS.armies_by_owner(s)
	for cid in group:
		var mine: bool = cid == viewer
		var bonus := extra if mine else 0
		for pid in GS.owned(s, cid):
			var fort := 1 if mine and mode == STANDARD and Mods.fort_level(s, pid) >= FORT_RANGE_LEVEL else 0
			seed_at.call(pid, (own_base + fort + bonus) if mine else 0)
		if mine:
			for pid in GS.controlled(s, cid):
				seed_at.call(pid, own_base + bonus)
		else:
			for pid in GS.controlled(s, cid):
				seed_at.call(pid, 0)
		for aid in (armies_idx.get(cid, []) as Array):
			var a: Dictionary = s["armies"][aid]
			var loc: String = a["loc"]
			if loc == "" or not s["provinces"].has(loc):
				continue
			if not mine:
				seed_at.call(loc, 0)
				continue
			var tac := int((a.get("general", {}) as Dictionary).get("tac", 0)) if a.get("general") is Dictionary else 0
			var gen := 1 if mode == STANDARD and tac >= GENERAL_RANGE_TAC and not bool(a.get("naval", false)) else 0
			seed_at.call(loc, own_base + gen + bonus)
	var net: Dictionary = (s["countries"][viewer].get("esp", {}) as Dictionary).get("net", {})
	for tid in net:
		var lvl := EspionageSystem.level(s, viewer, tid)
		if lvl >= SPY_FULL_LEVEL:
			for pid in GS.owned(s, tid):
				seed_at.call(pid, extra)
		elif lvl >= SPY_REGION_LEVEL:
			var cap := str(s["countries"].get(tid, {}).get("capital", ""))
			if cap != "" and s["provinces"].has(cap):
				seed_at.call(cap, BASE_RANGE + extra)
	for r in range(max_r, 0, -1):
		for pid in buckets[r]:
			if int(best[pid]) != r:
				continue
			for nb in _reach(pid):
				if int(best.get(nb, -1)) < r - 1:
					best[nb] = r - 1
					(buckets[r - 1] as Array).append(nb)
	var land := {}
	for pid in best:
		land[pid] = true
	var naval := land.duplicate()
	var zones := {}
	for aid in (GS.armies_by_owner(s).get(viewer, []) as Array):
		var a2: Dictionary = s["armies"][aid]
		if bool(a2.get("naval", false)):
			var z := SeaZones.zone_of_fleet(a2)
			if z != "":
				zones[z] = true
	for z in zones:
		for pid in SeaZones.members(z):
			naval[pid] = true
	var res := {"sig": sig, "land": land, "naval": naval}
	cache[viewer] = res
	s["_c"]["vision"] = cache
	return res

static func visible_set(s: Dictionary, viewer: String, naval: bool = false) -> Dictionary:
	return compute(s, viewer)["naval" if naval else "land"]

static func is_visible(s: Dictionary, viewer: String, pid: String, naval: bool = false) -> bool:
	if viewer == "":
		return true
	return visible_set(s, viewer, naval).has(pid)

## Can the viewer see this army? Own and shared armies always; others only when their province is in sight.
static func army_visible(s: Dictionary, viewer: String, a: Dictionary) -> bool:
	if viewer == "" or str(a["owner"]) == viewer:
		return true
	var loc := str(a["loc"])
	if loc == "":
		return false
	return visible_set(s, viewer, bool(a.get("naval", false))).has(loc)

## Army ids at a province that the viewer may see.
static func armies_seen_at(s: Dictionary, viewer: String, pid: String, fog: bool) -> Array:
	var out: Array = []
	for aid in GS.armies_at(s, pid):
		if not fog or army_visible(s, viewer, s["armies"][aid]):
			out.append(aid)
	return out

## Coarse "about lo-hi" band around a hidden or estimated strength (regiments); bands widen with size.
static func approx_range(v: float) -> Array:
	if v < 1.0:
		return [0, 1]
	var step := 1.0 if v < 8.0 else (2.0 if v < 20.0 else (5.0 if v < 80.0 else 20.0))
	var lo := floorf(v / step) * step
	return [int(lo), int(lo + step * 2.0)]
