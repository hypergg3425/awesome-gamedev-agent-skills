class_name OrgSystem
extends RefCounted
## International organisations and blocs: membership, joining, leaving, expelling and the per-turn upkeep. Static, node-free; the whole
## state is the JSON dictionary `state["orgs"]`:
##   {"v":1, "o": {org_id: {"st": "active"|"pending"|"dissolved", "m": [sorted tags], "since": turn, "approx": bool}},
##    "seen": {war_id: turn}, "res": {war_id: n}, "sanc": {target: {"until": turn, "by": [tags], "org": id}}, "left": {"tag|org": turn}}
## Scenarios without an entry in data/organizations.json (or a scenario key "orgs") get no table at all and nothing below ever runs.
## Collective defence, resolutions and the AI live in OrgDefence / OrgAi. Randomness only via GS.rng_of(s) (in OrgAi).

const COOLDOWN := 16          ## turns before a country that left may rejoin (expelled: twice)
const SAMPLE := 10            ## members sampled for the opinion test (keeps UN-sized blocs cheap)
const BIG := 40               ## blocs larger than this do not touch every member's opinion on leaving
const PENALTY := {"military_alliance": 12.0, "economic_union": 8.0, "world_body": 4.0, "trade_bloc": 4.0, "regional_league": 5.0}

static func ensure(s: Dictionary) -> void:
	if s.has("orgs"):
		return
	var o := _empty()
	var sid := str(s.get("scenario", ""))
	var extra: Dictionary = (Defs.scenarios.get(sid, {}) as Dictionary).get("orgs", {})   # built-in scenario files only: no disk scan per turn
	var year := int(GS.date_of(s)["year"])
	for id in OrgData.ids():
		var d: Dictionary = OrgData.def(id)
		var raw: Array = extra.get(id, OrgData.scenario_entry(id, sid).get("members", []))
		var diss := int(d.get("dissolved", 0))
		if raw.is_empty() or (diss > 0 and year >= diss):
			continue
		var pending := int(d["founded"]) > year
		var mem: Array = []
		for t in raw:
			var c: Dictionary = s["countries"].get(str(t), {})
			if not c.is_empty() and (pending or bool(c.get("alive", false))) and str(t) not in mem:
				mem.append(str(t))
		if mem.size() < 2:
			continue
		mem.sort()
		(o["o"] as Dictionary)[id] = {"st": "pending" if pending else "active", "m": mem, "since": 0,
			"approx": bool(d.get("approximate", false)) or bool(OrgData.scenario_entry(id, sid).get("approximate", false))}
	if not (o["o"] as Dictionary).is_empty():
		s["orgs"] = o

static func _empty() -> Dictionary:
	return {"v": 1, "o": {}, "seen": {}, "res": {}, "sanc": {}, "left": {}}

## The state table; a game without any bloc has no "orgs" key at all (its saves and hashes are exactly those of a game from before blocs).
static func table(s: Dictionary) -> Dictionary:
	ensure(s)
	return s["orgs"] if s.has("orgs") else _empty()

static func entry(s: Dictionary, id: String) -> Dictionary:
	return (table(s)["o"] as Dictionary).get(id, {})

static func is_active(s: Dictionary, id: String) -> bool:
	return str(entry(s, id).get("st", "")) == "active"

static func members(s: Dictionary, id: String) -> Array:
	return entry(s, id).get("m", [])

static func is_member(s: Dictionary, id: String, cid: String) -> bool:
	return cid in members(s, id)

## Sorted ids of every org the state knows (active, pending and dissolved).
static func known_ids(s: Dictionary) -> Array:
	var ids: Array = (table(s)["o"] as Dictionary).keys()
	ids.sort()
	return ids

static func active_ids(s: Dictionary) -> Array:
	var out: Array = []
	for id in known_ids(s):
		if is_active(s, id):
			out.append(id)
	return out

static func dirty(s: Dictionary) -> void:
	(s["_c"] as Dictionary).erase("org_idx")
	(s["_c"] as Dictionary).erase("mods_turn")   # Mods.country rebuilds its per-turn cache

## Active orgs of a country (cached index, rebuilt after any change).
static func orgs_of(s: Dictionary, cid: String) -> Array:
	if not s.has("orgs") or (s["orgs"]["o"] as Dictionary).is_empty():
		return []
	var c: Dictionary = s["_c"]
	if not c.has("org_idx"):
		var idx := {}
		for id in active_ids(s):
			for m in members(s, id):
				if idx.has(m):
					(idx[m] as Array).append(id)
				else:
					idx[m] = [id]
		c["org_idx"] = idx
	return (c["org_idx"] as Dictionary).get(cid, [])

## National modifiers from bloc membership (added by Mods.country); every bonus is a small flat fraction.
static func mods_of(s: Dictionary, cid: String) -> Dictionary:
	var out := {}
	for id in orgs_of(s, cid):
		var b: Dictionary = OrgData.rules(id).get("bonus", {})
		for k in b:
			out[k] = float(out.get(k, 0.0)) + float(b[k])
	return out

## Opinion drift target bonus for two members of the same bloc (small; world bodies count less).
static func bloc_affinity(s: Dictionary, a: String, b: String) -> float:
	var la: Array = orgs_of(s, a)
	if la.is_empty():
		return 0.0
	var lb: Array = orgs_of(s, b)
	var t := 0.0
	for id in la:
		if id in lb:
			t += 2.0 if OrgData.type_of(id) == "world_body" else 6.0
	return minf(t, 12.0)

## Opinion without creating a relation record.
static func op(s: Dictionary, a: String, b: String) -> float:
	var r: Variant = s["relations"].get(GS.rel_key(a, b))
	return 0.0 if r == null else float((r as Dictionary)["op"].get(a, 0.0))

## Mean opinion of up to SAMPLE members (evenly spread) towards `cid`, or of `cid` towards them when `of_them` is false.
static func mean_opinion(s: Dictionary, id: String, cid: String) -> float:
	var m: Array = members(s, id)
	if m.is_empty():
		return 0.0
	var step := maxi(1, m.size() / SAMPLE)
	var tot := 0.0
	var n := 0
	var i := 0
	while i < m.size():
		tot += op(s, str(m[i]), cid)
		n += 1
		i += step
	return tot / float(n)

static func check_join(s: Dictionary, id: String, cid: String) -> Dictionary:
	if not is_active(s, id):
		return {"ok": false, "reason": "ORG_ERR_INACTIVE"}
	var c: Dictionary = s["countries"].get(cid, {})
	if c.is_empty() or not bool(c.get("alive", false)) or cid == "REB" or str(cid).begins_with("NAT_") or RegionScope.is_outer_country(s, cid):
		return {"ok": false, "reason": "ORG_ERR_INVALID"}
	if is_member(s, id, cid):
		return {"ok": false, "reason": "ORG_ERR_MEMBER"}
	var rules: Dictionary = OrgData.rules(id)
	var left := int((table(s)["left"] as Dictionary).get(cid + "|" + id, -1))
	if left > int(s["turn"]):
		return {"ok": false, "reason": "ORG_ERR_COOLDOWN", "params": {"turns": left - int(s["turn"])}}
	if not bool(rules.get("open", true)):
		return {"ok": false, "reason": "ORG_ERR_CLOSED"}
	if str(c.get("gov", "")) in rules.get("gov_not", []):
		return {"ok": false, "reason": "ORG_ERR_GOV", "params": {"gov": str(c["gov"])}}
	var mem: Array = members(s, id)
	for m in mem:
		if GS.at_war(s, cid, str(m)):
			return {"ok": false, "reason": "ORG_ERR_WAR", "params": {"country": str(m)}}
	if str(rules.get("reach", "border")) == "border":
		var touches := false
		var nb: Dictionary = DiplomacySystem.bordering(s, cid)
		for m in mem:
			if nb.has(m):
				touches = true
				break
		if not touches:
			return {"ok": false, "reason": "ORG_ERR_REGION"}
	var need := float(rules.get("min_opinion", 0))
	var have := mean_opinion(s, id, cid)
	if have < need:
		return {"ok": false, "reason": "ORG_ERR_OPINION", "params": {"have": int(have), "need": int(need)}}
	return {"ok": true}

static func note_players(s: Dictionary, cids: Array, key: String, params: Dictionary) -> void:
	for cid in cids:
		if cid in s["players"]:
			GS.note(s, cid, "diplomacy", key, params)

static func join(s: Dictionary, id: String, cid: String) -> Dictionary:
	var chk := check_join(s, id, cid)
	if not chk["ok"]:
		return chk
	var e := entry(s, id)
	(e["m"] as Array).append(cid)
	(e["m"] as Array).sort()
	dirty(s)
	var c: Dictionary = s["countries"][cid]
	c["prestige"] = float(c["prestige"]) + 2.0
	GS.history(s, cid, "diplomacy", "HIST_ORG_JOINED", {"org": id})
	if (e["m"] as Array).size() <= BIG:
		for m in e["m"]:
			if m != cid:
				GS.add_opinion(s, str(m), cid, 3.0)
	note_players(s, e["m"], "NOTE_ORG_JOINED", {"org": id, "other": cid})
	return {"ok": true}

static func _remove(s: Dictionary, id: String, cid: String, cooldown: int, opinion: float, prestige: float) -> void:
	var e := entry(s, id)
	(e["m"] as Array).erase(cid)
	var left: Dictionary = table(s)["left"]
	left[cid + "|" + id] = int(s["turn"]) + cooldown
	var c: Dictionary = s["countries"][cid]
	c["prestige"] = float(c["prestige"]) - prestige
	if str(OrgData.type_of(id)) in ["military_alliance", "economic_union"]:
		c["stability"] = maxf(0.0, float(c["stability"]) - 1.0)
	if (e["m"] as Array).size() <= BIG:
		for m in e["m"]:
			GS.add_opinion(s, str(m), cid, -opinion)
	if (e["m"] as Array).size() < 2:
		e["st"] = "dissolved"
		note_players(s, [cid] + e["m"], "NOTE_ORG_DISSOLVED", {"org": id})
		e["m"] = []
	dirty(s)
	TradeSystem.invalidate(s)

static func leave(s: Dictionary, id: String, cid: String) -> Dictionary:
	if not is_active(s, id) or not is_member(s, id, cid):
		return {"ok": false, "reason": "ORG_ERR_NOT_MEMBER"}
	_remove(s, id, cid, COOLDOWN, 6.0, float(PENALTY.get(OrgData.type_of(id), 5.0)))
	GS.history(s, cid, "diplomacy", "HIST_ORG_LEFT", {"org": id})
	return {"ok": true}

static func expel(s: Dictionary, id: String, cid: String) -> void:
	if not is_active(s, id) or not is_member(s, id, cid):
		return
	var others: Array = (members(s, id) as Array).duplicate()
	_remove(s, id, cid, COOLDOWN * 2, 10.0, 8.0)
	GS.history(s, cid, "diplomacy", "HIST_ORG_EXPELLED", {"org": id})
	note_players(s, others, "NOTE_ORG_EXPELLED", {"org": id, "other": cid})

## What leaving costs, for the confirmation text.
static func leave_cost(id: String) -> Dictionary:
	return {"prestige": int(PENALTY.get(OrgData.type_of(id), 5.0)), "turns": COOLDOWN}

## Why this member cannot leave right now ("" = free to go).
static func leave_block(s: Dictionary, id: String, cid: String) -> String:
	if not is_member(s, id, cid):
		return "ORG_ERR_NOT_MEMBER"
	return ""

## --- per-turn upkeep (world phase) ---------------------------------------------------------------------------------------
static func process_turn(s: Dictionary) -> void:
	if not s.has("orgs") or (s["orgs"]["o"] as Dictionary).is_empty():
		return
	var year := int(GS.date_of(s)["year"])
	var changed := false
	for id in known_ids(s):
		var e := entry(s, id)
		var d: Dictionary = OrgData.def(id)
		var st := str(e["st"])
		if st == "dissolved":
			continue
		var diss := int(d.get("dissolved", 0))
		if diss > 0 and year >= diss:
			note_players(s, e["m"], "NOTE_ORG_DISSOLVED", {"org": id})
			e["st"] = "dissolved"
			e["m"] = []
			changed = true
			continue
		if st == "pending":
			if year >= int(d["founded"]) and _found(s, id, e):
				changed = true
			continue
		var before: int = (e["m"] as Array).size()
		e["m"] = (e["m"] as Array).filter(func(t: Variant) -> bool: return bool(s["countries"].get(str(t), {}).get("alive", false)))
		if (e["m"] as Array).size() != before:
			changed = true
			if (e["m"] as Array).size() < 2:
				e["st"] = "dissolved"
				e["m"] = []
	if changed:
		dirty(s)
	OrgDefence.process(s)

static func _found(s: Dictionary, id: String, e: Dictionary) -> bool:
	var alive: Array = (e["m"] as Array).filter(func(t: Variant) -> bool: return bool(s["countries"].get(str(t), {}).get("alive", false)))
	if alive.size() < 2:
		return false
	for a in alive:
		for b in alive:
			if a < b and GS.at_war(s, str(a), str(b)):
				return false   # waits for peace between the founders
	e["m"] = alive
	e["st"] = "active"
	e["since"] = int(s["turn"])
	GS.history(s, str(alive[0]), "diplomacy", "HIST_ORG_FOUNDED", {"org": id})
	note_players(s, alive, "NOTE_ORG_FOUNDED", {"org": id})
	return true

## --- validation -----------------------------------------------------------------------------------------------------------
static func validate(s: Dictionary) -> Array:
	var errs: Array = []
	if not s.has("orgs"):
		return errs
	var o: Variant = s["orgs"]
	if not (o is Dictionary) or not ((o as Dictionary).get("o") is Dictionary):
		return ["orgs malformed"]
	for k in ["seen", "res", "sanc", "left"]:
		if not ((o as Dictionary).get(k) is Dictionary):
			errs.append("orgs.%s missing" % k)
	for id in (o["o"] as Dictionary):
		var e: Variant = o["o"][id]
		if not (e is Dictionary) or not ((e as Dictionary).get("m") is Array) or str((e as Dictionary).get("st", "")) not in ["active", "pending", "dissolved"]:
			errs.append("org %s malformed" % id)
			continue
		if OrgData.def(str(id)).is_empty():
			errs.append("org %s unknown" % id)
		for t in e["m"]:
			if not s["countries"].has(str(t)):
				errs.append("org %s member %s unknown" % [id, t])
	return errs
