class_name AIBuildScan
extends RefCounted
## Candidate scan of the AI's building search (AISystem._build_one). Produces exactly the candidate list that testing every
## (province, building) pair with ConstructionSystem.province_refuses + can_build(.., false) would produce, but hoists everything that
## does not depend on the pair: per-building static data, the province's queue/siege/slot state and the country's cost table.
## tests/t_build_scan_exact.gd keeps the straightforward version and compares both.

## Static per-building data (Defs.buildings does not change while the game runs; rebuilt when its size changes).
static var _info: Dictionary = {}
static var _info_n: int = -1

static func _binfo() -> Dictionary:
	if _info_n == Defs.buildings.size():
		return _info
	_info = {}
	for bid in Defs.buildings:
		var b: Dictionary = Defs.buildings[bid]
		var req: Dictionary = b["requires"]
		_info[bid] = {
			"max": int(b["max_level"]),
			"has_req": not req.is_empty(),
			"terrain": req.get("terrain", null),
			"coastal": bool(req.get("coastal", false)),
			"bname": str(req["building"][0]) if req.has("building") else "",
			"blv": int(req["building"][1]) if req.has("building") else 0,
			"min_dev": float(req["min_dev"]) if req.has("min_dev") else -1.0,
			"has_min_dev": req.has("min_dev"),
			"money": BuildingEconomy.is_money(bid),
		}
	_info_n = Defs.buildings.size()
	return _info

## Buildings of `buildable` that pass every province-level rule for `p` (level, slots, queue, terrain, coast, prerequisite, development),
## as [bid, level of the next step] pairs. Cached per province in `_c["bscan"]` (survives GS.rebuild_caches) and validated by comparing the
## inputs it was computed from, so a changed province, queue, development or building list is always re-evaluated.
static func _eligible(s: Dictionary, cid: String, pid: String, p: Dictionary, buildable: Array, info: Dictionary) -> Array:
	var blds: Dictionary = p["buildings"]
	var queue: Array = p["queue"]
	var dev := float(p["dev"])
	var slots_full := Mods.used_slots(p) >= Mods.building_slots(p)
	var qsig := PackedStringArray()
	for q in queue:
		qsig.append(str(q["bid"]) + ":" + str(int(q["level"])))
	var cache: Dictionary = s["_c"].get("bscan", {})
	var hit: Variant = cache.get(pid)
	if hit != null and hit["cid"] == cid and hit["slots_full"] == slots_full and float(hit["dev"]) == dev and hit["qsig"] == qsig \
			and (hit["b"] as Dictionary) == blds and ((hit["buildable"] as Array) == buildable):
		return hit["ids"]
	var pd: Dictionary = Defs.provinces[pid]
	var queued := {}
	for q in queue:
		if not queued.has(q["bid"]):
			queued[q["bid"]] = int(q["level"])
	var out: Array = []
	for bid in buildable:
		var bi: Dictionary = info[bid]
		var have := int(blds.get(bid, 0))
		if (have == 0 and slots_full) or have >= int(bi["max"]):
			continue
		if int(queued.get(bid, 0)) > 0:
			continue
		if bi["has_req"]:
			if bi["terrain"] != null and pd["terrain"] not in bi["terrain"]:
				continue
			if bi["coastal"] and not pd["coastal"]:
				continue
			if bi["bname"] != "" and int(blds.get(bi["bname"], 0)) < int(bi["blv"]):
				continue
			if bi["has_min_dev"] and dev < float(bi["min_dev"]):
				continue
		out.append([bid, have + 1])
	cache[pid] = {"cid": cid, "slots_full": slots_full, "dev": dev, "qsig": qsig, "b": blds.duplicate(), "buildable": buildable.duplicate(), "ids": out}
	s["_c"]["bscan"] = cache
	return out

## Candidates [score, pid, bid, gold cost] in (province, building) scan order.
static func scan(s: Dictionary, cid: String, owned: Array, buildable: Array, limit: int, gold: float, reserve: float,
		food_bal: float, at_war: bool, W: Dictionary, frontier: Array) -> Array:
	var info := _binfo()
	var cands: Array = []
	var considered := 0
	var max_q := ConstructionSystem.max_queue(s, cid)
	var provinces: Dictionary = s["provinces"]
	var base_gold := {}   # "bid#level" -> base gold of that level (NAN = the cost has no gold entry)
	for pid in owned:
		var p: Dictionary = provinces[pid]
		if p["controller"] != cid or (p["queue"] as Array).size() >= max_q:
			continue
		considered += 1
		if considered > limit:
			break
		if p.get("siege") != null:
			continue
		var pop := float(p["pop"])
		for e in _eligible(s, cid, pid, p, buildable, info):
			var bid: String = e[0]
			var lv: int = e[1]
			var bi: Dictionary = info[bid]
			var key: String = bid + "#" + str(lv)
			if not base_gold.has(key):
				var cdict: Dictionary = ConstructionSystem._cost_cached(s, cid, bid, lv)
				base_gold[key] = float(cdict["gold"]) if cdict.has("gold") else NAN
			var g: float = base_gold[key]
			var cost_gold: float
			if is_nan(g):
				cost_gold = 0.0
			elif bi["money"]:
				cost_gold = snappedf(g * BuildingEconomy.size_factor(pop), 0.1)
			else:
				cost_gold = g
			if gold < cost_gold:
				continue   # can_build: not enough gold
			var cost: float = 30.0 if is_nan(g) else cost_gold
			if gold - cost < reserve:
				continue
			var sc := AISystem._building_score(s, cid, pid, bid, lv, food_bal, at_war, W, frontier)
			sc = sc / maxf(cost, 20.0) * 100.0 / float(lv)
			cands.append([sc, pid, bid, cost])
	return cands
