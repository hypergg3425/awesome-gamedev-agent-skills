class_name RegionScope
extends RefCounted
## Map scope ("theatre") for large scenarios. In Regional mode only the polities around the player (the macro-region of its capital
## plus one ring of neighbours) are simulated. Every other polity is "outer world": it keeps its owner, colour and borders on the
## map as a frozen backdrop, but it runs no economy, AI, events or diplomacy, owns no armies, cannot be attacked or entered and takes
## no part in trade. See docs/MAP_SCOPE.md.
##
## State: state["scope"] = {"mode": "world"|"regional", "in": [country ids], "anchors": [ids], "prov_in": n}.
## Outer countries carry c["outer"] = true and outer provinces p["outer"] = true (both removed again in Whole-world mode).

const MODE_WORLD := "world"
const MODE_REGIONAL := "regional"
const MODES: Array[String] = ["auto", MODE_REGIONAL, MODE_WORLD]
## Theatre size (Settings "region_size"): {min, max} share of all provinces. The theatre aims at `min` (expand by rings) and may reach `max`
## with its neighbour ring. Medium is the default (the web build's complaint was that the old 12-30% theatre was too small).
const SIZE_SMALL := "small"
const SIZE_MEDIUM := "medium"
const SIZE_LARGE := "large"
const SIZES: Array[String] = [SIZE_SMALL, SIZE_MEDIUM, SIZE_LARGE]
const SHARES := {
	SIZE_SMALL: [0.12, 0.30],
	SIZE_MEDIUM: [0.25, 0.40],
	SIZE_LARGE: [0.40, 0.60],
}

## Theatre size recorded in a state (states from before the setting count as Small, their old 12-30% theatre).
static func size_of(s: Dictionary) -> String:
	return str((s.get("scope", {}) as Dictionary).get("size", SIZE_SMALL))

static func size_or_default(size: String) -> String:
	return size if SHARES.has(size) else SIZE_MEDIUM
## Scenarios with at least this many authored polities offer the selector at all.
const OFFER_MIN_POLITIES := 40
## Default for "auto": desktop (High tier) goes Regional from this many polities, phones (Balanced / Low) from OFFER_MIN_POLITIES.
const AUTO_REGIONAL_DESKTOP := 130

static func mode_of(s: Dictionary) -> String:
	return str((s.get("scope", {}) as Dictionary).get("mode", MODE_WORLD))

static func is_regional(s: Dictionary) -> bool:
	return mode_of(s) == MODE_REGIONAL

static func offered(polities: int) -> bool:
	return polities >= OFFER_MIN_POLITIES

## "auto" resolved against the scenario size and the performance tier. `polities` = number of authored countries.
static func resolve(mode: String, polities: int, tier: String) -> String:
	if mode == MODE_REGIONAL or mode == MODE_WORLD:
		return mode if offered(polities) or mode == MODE_WORLD else MODE_WORLD
	if tier == PerfProfile.HIGH:
		return MODE_REGIONAL if polities >= AUTO_REGIONAL_DESKTOP else MODE_WORLD
	return MODE_REGIONAL if offered(polities) else MODE_WORLD

static func is_outer_country(s: Dictionary, cid: String) -> bool:
	return bool(s["countries"].get(cid, {}).get("outer", false))

static func is_outer_province(s: Dictionary, pid: String) -> bool:
	return bool(s["provinces"].get(pid, {}).get("outer", false))

## Provinces that take part in the simulation (all of them in Whole-world mode). Cached in `_c` across cache rebuilds.
static func active_pids(s: Dictionary) -> Array:
	if not is_regional(s):
		return Defs.province_ids
	var c: Dictionary = s["_c"]
	if c.has("scope_pids"):
		return c["scope_pids"]
	var out: Array = []
	for pid in Defs.province_ids:
		if not bool(s["provinces"][pid].get("outer", false)):
			out.append(pid)
	c["scope_pids"] = out
	return out

## --- selection ------------------------------------------------------------------------------------------

static func _subregion_of(s: Dictionary, cid: String) -> String:
	var cap := str(s["countries"][cid].get("capital", ""))
	if cap == "" or not Defs.provinces.has(cap):
		return ""
	return str(Defs.provinces[cap].get("subregion", ""))

## Polity adjacency (land borders and straits) with the number of border links: {cid: {other: links}}.
static func border_graph(s: Dictionary) -> Dictionary:
	var g := {}
	for pid in Defs.province_ids:
		var o: String = s["provinces"][pid]["owner"]
		if o == "" or o == "REB":
			continue
		for nb in Defs.neighbors(pid):
			var o2: String = s["provinces"][nb]["owner"]
			if o2 != o and o2 != "" and o2 != "REB":
				_link(g, o, o2)
		for sl in Defs.sea_links(pid):
			if sl[1] == "strait":
				var o3: String = s["provinces"][sl[0]]["owner"]
				if o3 != o and o3 != "" and o3 != "REB":
					_link(g, o, o3)
	return g

static func _link(g: Dictionary, a: String, b: String) -> void:
	if not g.has(a):
		g[a] = {}
	g[a][b] = int(g[a].get(b, 0)) + 1

static func _count(s: Dictionary, set: Dictionary) -> int:
	var n := 0
	for cid in set:
		n += GS.owned(s, cid).size()
	return n

## Countries inside the theatre of `anchors` (the human players): same-macro-region polities, expanded by neighbour rings up to
## the minimum share of `size` (SHARES), plus one neighbour ring while it stays under the maximum, closed over overlord / vassal links.
static func select(s: Dictionary, anchors: Array, size: String = SIZE_MEDIUM) -> Dictionary:
	var total := Defs.province_ids.size()
	var shares: Array = SHARES[size_or_default(size)]
	var minp := int(float(total) * float(shares[0]))
	var maxp := int(float(total) * float(shares[1]))
	var graph := border_graph(s)
	var subs := {}
	for a in anchors:
		var sr := _subregion_of(s, a)
		if sr != "":
			subs[sr] = true
	var in_set := {}
	for a in anchors:
		in_set[a] = true
	for cid in s["countries"]:
		if cid != "REB" and s["countries"][cid].get("alive", false) and subs.has(_subregion_of(s, cid)):
			in_set[cid] = true
	_close_over_vassals(s, in_set)
	while _count(s, in_set) < minp:
		var ring := _ring(graph, in_set)
		if ring.is_empty():
			break
		for cid in ring:
			in_set[cid] = true
	var ring1 := _ring(graph, in_set)
	var cands: Array = ring1.keys()
	cands.sort_custom(func(x: Variant, y: Variant) -> bool:
		var cx := _contact(graph, in_set, str(x))
		var cy := _contact(graph, in_set, str(y))
		return cx > cy or (cx == cy and str(x) < str(y)))
	var have := _count(s, in_set)
	for cid in cands:
		var n := GS.owned(s, cid).size()
		if have + n <= maxp:
			in_set[cid] = true
			have += n
	_close_over_vassals(s, in_set)
	return in_set

static func _ring(graph: Dictionary, in_set: Dictionary) -> Dictionary:
	var ring := {}
	for cid in in_set:
		for o in graph.get(cid, {}):
			if not in_set.has(o):
				ring[o] = true
	return ring

static func _contact(graph: Dictionary, in_set: Dictionary, cid: String) -> int:
	var n := 0
	for o in graph.get(cid, {}):
		if in_set.has(o):
			n += int(graph[cid][o])
	return n

static func _close_over_vassals(s: Dictionary, in_set: Dictionary) -> void:
	var changed := true
	while changed:
		changed = false
		for cid in s["countries"]:
			var c: Dictionary = s["countries"][cid]
			if not c.get("alive", false) or cid == "REB":
				continue
			var ov := str(c.get("overlord", ""))
			if ov != "" and in_set.has(ov) != in_set.has(cid):
				in_set[ov] = true
				in_set[cid] = true
				changed = true

## --- applying -----------------------------------------------------------------------------------------

## Removes every trace of a scope (flags, record).
static func clear_flags(s: Dictionary) -> void:
	for cid in s["countries"]:
		(s["countries"][cid] as Dictionary).erase("outer")
	for pid in s["provinces"]:
		(s["provinces"][pid] as Dictionary).erase("outer")
	# derived caches that read the outer flags (GS.rebuild_caches keeps the diplomacy index while the ownership digest is unchanged)
	for k in ["scope_pids", "dipl_idx", "near", "prov_sig"]:
		(s["_c"] as Dictionary).erase(k)

## Sets the outer flags for `in_set` (no other state change). Used for previews and by `apply`.
static func mark(s: Dictionary, in_set: Dictionary, anchors: Array, size: String = SIZE_MEDIUM) -> void:
	clear_flags(s)
	var in_n := 0
	for cid in s["countries"]:
		if cid != "REB" and not in_set.has(cid):
			s["countries"][cid]["outer"] = true
	for pid in Defs.province_ids:
		var o: String = s["provinces"][pid]["owner"]
		if o == "" or o == "REB":
			continue
		if not in_set.has(o):
			s["provinces"][pid]["outer"] = true
	for pid in Defs.province_ids:   # unowned land is in the theatre only when it touches it
		var p: Dictionary = s["provinces"][pid]
		if p["owner"] != "":
			continue
		var touches := false
		for nb in Defs.neighbors(pid):
			var q: Dictionary = s["provinces"][nb]
			if q["owner"] != "" and not q.get("outer", false):
				touches = true
				break
		if not touches:
			p["outer"] = true
	for pid in Defs.province_ids:
		if not s["provinces"][pid].get("outer", false):
			in_n += 1
	var ids: Array = in_set.keys()
	ids.sort()
	var anc := anchors.duplicate()
	anc.sort()
	s["scope"] = {"mode": MODE_REGIONAL, "in": ids, "anchors": anc, "prov_in": in_n, "size": size_or_default(size)}

## Chooses the theatre of the players and freezes everything else. Mode "world" just records the mode. Idempotent per call: the flags are
## recomputed, armies / wars of countries that became outer are removed.
static func apply(s: Dictionary, mode: String, size: String = SIZE_MEDIUM) -> void:
	if mode != MODE_REGIONAL:
		clear_flags(s)
		s["scope"] = {"mode": MODE_WORLD}
		return
	var anchors: Array = (s["players"] as Array).duplicate()
	if anchors.is_empty():
		anchors = [str(s["player"])]
	GS.rebuild_caches(s)
	mark(s, select(s, anchors, size), anchors, size)
	_freeze_world(s)
	ObjectivesSystem.filter_scope(s)
	GS.quantize(s)   # the frozen world is stored in its quantised form from the start
	GS.rebuild_caches(s)

## Where an army of `o` that must leave the outer world goes: the capital, else any province of the country ("" when it owns none).
static func _home_province(s: Dictionary, o: String) -> String:
	var home := str(s["countries"][o].get("capital", ""))
	if home == "" or is_outer_province(s, home):
		var own: Array = GS.owned(s, o)
		home = "" if own.is_empty() else str(own[0])
	return home

static func _freeze_world(s: Dictionary) -> void:
	# armies and fleets of outer countries disappear; inner armies standing on outer land go home
	for aid in s["armies"].keys():
		var a: Dictionary = s["armies"][aid]
		var o := str(a["owner"])
		var loc := str(a["loc"])
		if o == "REB" and loc != "" and is_outer_province(s, loc):
			s["armies"].erase(aid)
		elif is_outer_country(s, o):
			s["armies"].erase(aid)
		elif a.get("transit") != null and is_outer_province(s, str(a["transit"]["to"])):
			# a fleet / transport at sea bound for the outer world turns back (or lands at home when it set out from outside too)
			a["path"] = []
			if not is_outer_province(s, str(a["transit"]["from"])):
				a["transit"]["to"] = a["transit"]["from"]
			else:
				var port := _home_province(s, o)
				if port == "":
					s["armies"].erase(aid)
				else:
					a["transit"] = null
					a["loc"] = port
					a["prev_loc"] = port
					GS.move_army_cache(s, aid, "", port)
		elif loc != "" and is_outer_province(s, loc):
			var home := _home_province(s, o)
			if home == "":
				s["armies"].erase(aid)
			else:
				a["loc"] = home
				a["path"] = []
		else:
			var path: Array = a.get("path", [])
			for pid in path:
				if is_outer_province(s, str(pid)):
					a["path"] = []
					break
	GS.armies_dirty(s)
	# wars: outer participants leave; a war that lost one whole side ends
	for wid in s["wars"].keys():
		var w: Dictionary = s["wars"][wid]
		for side in ["attackers", "defenders"]:
			var keep: Array = []
			for cid in w[side]:
				if not is_outer_country(s, str(cid)):
					keep.append(cid)
			w[side] = keep
		if (w["attackers"] as Array).is_empty() or (w["defenders"] as Array).is_empty():
			s["wars"].erase(wid)
			continue
		if is_outer_country(s, str(w["leader_a"])):
			w["leader_a"] = w["attackers"][0]
		if is_outer_country(s, str(w["leader_d"])):
			w["leader_d"] = w["defenders"][0]
	GS.wars_dirty(s)
	# occupation and sieges across the frontier are undone
	for pid in Defs.province_ids:
		var p: Dictionary = s["provinces"][pid]
		var o := str(p["owner"])
		var c := str(p.get("controller", o))
		if c != o and (is_outer_province(s, pid) or is_outer_country(s, c)):
			p["controller"] = o
			p["siege"] = null
		elif is_outer_province(s, pid):
			p["siege"] = null
	s["pending_requests"] = (s["pending_requests"] as Array).filter(func(r: Variant) -> bool:
		return not is_outer_country(s, str((r as Dictionary).get("from", ""))))
	TradeSystem.invalidate(s)

## A country created while a regional scope is active (civil war, independence, event vassal) joins its parent's side of the frontier: it
## is listed in the theatre (or flagged outer when the parent is). Without this the scope record and the country flags disagree.
static func adopt(s: Dictionary, parent: String, child: String) -> void:
	if not is_regional(s):
		return
	if is_outer_country(s, parent):
		s["countries"][child]["outer"] = true
		return
	var inside: Array = s["scope"]["in"]
	if child not in inside:
		inside.append(child)

## --- persistence ---------------------------------------------------------------------------------------

## Old saves have no scope record and are Whole-world games (mode_of treats a missing record as "world"; nothing is added so a
## load stays byte-identical to the saved state). Stray flags without a regional record are dropped. Idempotent.
static func migrate(s: Dictionary) -> void:
	if not is_regional(s):
		for cid in s["countries"]:
			if bool(s["countries"][cid].get("outer", false)):
				clear_flags(s)
				return

## Consistency of the scope record with the flags on countries and provinces (used by validate_state).
static func validate(s: Dictionary) -> Array:
	var errs: Array = []
	var sc: Dictionary = s.get("scope", {})
	if sc.is_empty() or str(sc.get("mode", "")) != MODE_REGIONAL:
		for cid in s["countries"]:
			if bool(s["countries"][cid].get("outer", false)):
				errs.append("scope: outer country %s without regional scope" % cid)
				break
		return errs
	var in_set := {}
	for cid in sc.get("in", []):
		in_set[cid] = true
	for cid in s["countries"]:
		if cid == "REB":
			continue
		if bool(s["countries"][cid].get("outer", false)) == in_set.has(cid):
			errs.append("scope: country %s flag disagrees with the theatre" % cid)
			break
	for aid in s["armies"]:
		var a: Dictionary = s["armies"][aid]
		if is_outer_country(s, str(a["owner"])) or (str(a["loc"]) != "" and is_outer_province(s, str(a["loc"]))):
			errs.append("scope: army %s in the outer world" % aid)
			break
	return errs

## --- queries for UI and tests ---------------------------------------------------------------------------

## Counts shown in the info line: [in-theatre polities, outer polities, in-theatre provinces, all provinces].
static func counts(s: Dictionary) -> Array:
	var pin := 0
	var pout := 0
	for cid in s["countries"]:
		if cid == "REB" or not s["countries"][cid].get("alive", false):
			continue
		if bool(s["countries"][cid].get("outer", false)):
			pout += 1
		else:
			pin += 1
	return [pin, pout, active_pids(s).size(), Defs.province_ids.size()]
