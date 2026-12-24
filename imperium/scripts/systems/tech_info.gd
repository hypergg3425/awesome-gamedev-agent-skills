class_name TechInfo
extends RefCounted
## Read-only questions the research screen asks: state of a technology, what it unlocks, how long it takes, what to research next.

const UNLOCK_KINDS: Array[String] = ["units", "buildings", "reforms", "doctrines", "governments"]
const LEVEL_MAX := 7

static var _unlocks: Dictionary = {}

static func is_spec(tid: String) -> bool:
	return bool(Defs.techs.get(tid, {}).get("spec", false))

## Ids per kind that this technology makes available (specialisations do not raise the line level, so they unlock nothing).
static func unlocks(tid: String) -> Dictionary:
	if _unlocks.has(tid):
		return _unlocks[tid]
	var out := {"units": [], "buildings": [], "reforms": [], "doctrines": [], "governments": []}
	var t: Dictionary = Defs.techs.get(tid, {})
	if not t.is_empty() and not is_spec(tid):
		for uid in Defs.units:
			var u: Dictionary = Defs.units[uid]
			if _is_req(u.get("tech"), t) or _is_req(u.get("tech_also"), t):
				out["units"].append(uid)
		for bid in Defs.buildings:
			if _is_req(Defs.buildings[bid]["requires"].get("tech"), t):
				out["buildings"].append(bid)
		for rid in Defs.reforms:
			if _is_req(Defs.reforms[rid].get("requires", {}).get("tech"), t):
				out["reforms"].append(rid)
		for did in DoctrineSystem.defs():
			for req in DoctrineSystem.defs()[did].get("unlock", []):
				if _is_req(req, t):
					out["doctrines"].append(did)
		for gid in Defs.gov_transitions:
			for to in Defs.gov_transitions[gid]:
				if _is_req(Defs.gov_transitions[gid][to].get("requires", {}).get("tech"), t) and not (to in out["governments"]):
					out["governments"].append(to)
	for k in UNLOCK_KINDS:
		(out[k] as Array).sort()
	_unlocks[tid] = out
	return out

## `req` is a [line, level] requirement as stored in the data (JSON numbers are floats, so compare by value).
static func _is_req(req: Variant, t: Dictionary) -> bool:
	return req is Array and (req as Array).size() == 2 and str(req[0]) == str(t["line"]) and int(req[1]) == int(t["level"])

static func unlock_count(tid: String) -> int:
	var n := 0
	var u := unlocks(tid)
	for k in UNLOCK_KINDS:
		n += (u[k] as Array).size()
	return n

static func unlock_name(kind: String, id: String) -> String:
	match kind:
		"units": return Defs.unit_name(id)
		"buildings": return Defs.building_name(id)
		"reforms": return Loc.tx(Defs.reforms.get(id, {}).get("name"))
		"doctrines": return DoctrineSystem.doctrine_name(id)
		_: return Defs.gov_name(id)

## "done", "active", "available" (can be started now), "busy" (its branch researches something else),
## "locked_prereq", "locked_era" or "obsolete" (a specialisation retired by TechEra).
static func state(s: Dictionary, cid: String, tid: String) -> String:
	var c: Dictionary = s["countries"][cid]
	if c["researched"].has(tid):
		return "done"
	var t: Dictionary = Defs.techs[tid]
	if str(c["research"]["current"].get(t["branch"], "")) == tid:
		return "active"
	var chk := TechSystem.can_research(s, cid, tid)
	if chk["ok"]:
		return "available"
	match str(chk["reason"]):
		"TECH_ERR_BUSY": return "busy"
		"TECH_ERR_ERA": return "locked_era"
		"TECH_ERR_OBSOLETE": return "obsolete"
	return "locked_prereq"

## Turns until `tid` completes at the present rate (progress counted, branch focus weighted, banked points added). -1 if no points.
static func eta_turns(s: Dictionary, cid: String, tid: String) -> int:
	var c: Dictionary = s["countries"][cid]
	var t: Dictionary = Defs.techs[tid]
	var pts := TechSystem.points(s, cid)
	var alloc: Dictionary = c["research"]["alloc"]
	var wsum := 0.0
	for b in Const.BRANCHES:
		if str(c["research"]["current"].get(b, "")) != "" or b == t["branch"]:
			wsum += float(alloc.get(b, 1.0))
	var share := pts * float(alloc.get(t["branch"], 1.0)) / maxf(wsum, 0.001)
	if share <= 0.01:
		return -1
	var left := maxf(0.0, TechSystem.cost_rp(s, cid, tid) - float(c["research"]["progress"].get(tid, 0.0)))
	return maxi(1, int(ceil(left / share)))

static var _specs: Dictionary = {}

## Specialisations of a line, oldest first (cached).
static func specs_of(line: String) -> Array:
	if _specs.is_empty():
		for tid in Defs.techs:
			if is_spec(tid):
				var l: String = Defs.techs[tid]["line"]
				if not _specs.has(l):
					_specs[l] = []
				(_specs[l] as Array).append(tid)
		for l in _specs:
			(_specs[l] as Array).sort_custom(func(x: String, y: String) -> bool:
				var ex: int = int(Defs.techs[x]["era_year"])
				var ey: int = int(Defs.techs[y]["era_year"])
				return x < y if ex == ey else ex < ey)
	return _specs.get(line, [])

## Techs of the same line that follow `tid` (level + 1 of a main technology), "" for the end of the line or specialisations.
static func next_in_line(tid: String) -> String:
	var t: Dictionary = Defs.techs.get(tid, {})
	if t.is_empty() or is_spec(tid):
		return ""
	var nxt := "%s_%d" % [t["line"], int(t["level"]) + 1]
	return nxt if Defs.techs.has(nxt) else ""

## First main technology of the line that is not researched yet ("" when the line is complete).
static func line_next(c: Dictionary, line: String) -> String:
	for lv in range(1, LEVEL_MAX + 1):
		var tid := "%s_%d" % [line, lv]
		if Defs.techs.has(tid) and not c["researched"].has(tid):
			return tid
	return ""

## Best technology to start now: highest value per research cost among those that can be started.
## Unlocks weigh most, then the size of the effects. `branch` limits the search ("" = all branches whose slot is free).
## Returns {"tid", "why_kind", "why_id"} or {} when nothing can be started.
static func recommend(s: Dictionary, cid: String, branch: String = "") -> Dictionary:
	var best := ""
	var best_score := -1.0
	for tid in TechSystem.available(s, cid):
		var t: Dictionary = Defs.techs[tid]
		if branch != "" and t["branch"] != branch:
			continue
		if state(s, cid, tid) != "available":
			continue
		var eff := 0.0
		for k in t["effects"]:
			eff += minf(absf(float(t["effects"][k])), 1.0) if not (k in Fmt.FLAT_KEYS) else absf(float(t["effects"][k])) * 0.1
		var score := (float(unlock_count(tid)) * 0.6 + eff * 4.0 + 0.2) / sqrt(float(t["cost_rp"]))
		if is_spec(tid):
			score *= 0.85
		if score > best_score or (is_equal_approx(score, best_score) and tid < best):
			best = tid
			best_score = score
	if best == "":
		return {}
	var u := unlocks(best)
	for k in UNLOCK_KINDS:
		if not (u[k] as Array).is_empty():
			return {"tid": best, "why_kind": k, "why_id": (u[k] as Array)[0]}
	return {"tid": best, "why_kind": "effect", "why_id": ""}

## Year range of an era (1..5) over all technologies, as [min, max].
static func era_years(era: int) -> Array:
	var lo := 99999
	var hi := 0
	for tid in Defs.techs:
		var t: Dictionary = Defs.techs[tid]
		if int(t["era"]) == era and not is_spec(tid):
			lo = mini(lo, int(t["era_year"]))
			hi = maxi(hi, int(t["era_year"]))
	return [lo, hi]

## Whether a positive value of an effect key is good for the player (false for costs, unrest, attrition, ...).
static func positive_is_good(key: String) -> bool:
	return not (key in ["attrition", "corruption", "unrest", "build_cost", "interest", "disease", "army_upkeep", "recruit_cost", "reform_cost"])
