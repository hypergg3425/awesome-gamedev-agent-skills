class_name CasusBelli
extends RefCounted
## War reasons (casus belli): the single source for the diplomacy screens, `DiplomacySystem.available_cbs`, the rivals' war planning
## and `Game.cmd_declare_war`. Derived reasons follow the situation (core / claim provinces, holy war, containment, an exposed spy
## plot); stored reasons are entries of state["casus"] with an expiry (broken treaty, attack on a friend, bloc call, humiliation,
## fabricated claim, refused demand). Numbers: CbData. Randomness only through GS.rng_of(s). Player and rivals pay the same prices.
##   state["casus"] = {"v":1, "next":id, "list":[{id,holder,target,type,pid,other,created,expires}], "fab":[{holder,target,pid,ready}], "cool":{"h>t":turn}}

static func ensure(s: Dictionary) -> void:
	if not s.has("casus"):
		s["casus"] = {"v": 1, "next": 1, "list": [], "fab": [], "cool": {}}

static func tab(s: Dictionary) -> Dictionary:
	ensure(s)
	return s["casus"]

## --- what is held -------------------------------------------------------------------------------------------------
## Every reason `holder` has against `target` as [{type, pid, other, expires (-1: while the cause stands), id}], most specific first,
## always ending with "conquest" (no reason).
static func list_for(s: Dictionary, holder: String, target: String) -> Array:
	var out: Array = []
	if not s["countries"].has(holder) or not s["countries"].has(target):
		return out
	var claim_pid := ""
	var core_pid := ""
	for pid in GS.owned(s, target):
		var p: Dictionary = s["provinces"][pid]
		if holder in p["cores"]:
			if core_pid == "":
				core_pid = pid
		elif holder in p["claims"] and claim_pid == "":
			claim_pid = pid
	if core_pid != "":
		out.append(_item("core", core_pid, "", -1, -1))
	if claim_pid != "":
		out.append(_item("claim", claim_pid, "", -1, -1))
	var ch: Dictionary = s["countries"][holder]
	var ct: Dictionary = s["countries"][target]
	if ch["religion"] != ct["religion"] and "holy_war" in Defs.governments.get(ch["gov"], {}).get("features", []):
		out.append(_item("holy_war", "", "", -1, -1))
	if float(ct.get("infamy", 0.0)) >= CbData.CONTAINMENT_INFAMY and not GS.allied(s, holder, target):
		out.append(_item("containment", "", "", -1, -1))
	if EspionageSystem.has_incident(s, holder, target):
		out.append(_item("incident", "", "", int(EspionageSystem.st(s, holder)["cb"][target]), -1))
	for e in tab(s)["list"]:
		if e["holder"] == holder and e["target"] == target and int(e["expires"]) >= int(s["turn"]):
			out.append(_item(str(e["type"]), str(e["pid"]), str(e["other"]), int(e["expires"]), int(e["id"])))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return CbData.ORDER.find(a["type"]) < CbData.ORDER.find(b["type"]))
	out.append(_item("conquest", "", "", -1, -1))
	return out

static func _item(type: String, pid: String, other: String, expires: int, id: int) -> Dictionary:
	return {"type": type, "pid": pid, "other": other, "expires": expires, "id": id}

static func types_for(s: Dictionary, holder: String, target: String) -> Array:
	var out: Array = []
	for it in list_for(s, holder, target):
		out.append(it["type"])
	return out

static func has(s: Dictionary, holder: String, target: String, type: String) -> bool:
	return type in types_for(s, holder, target)

## The reason a war should be declared with: the first of the list ("conquest" when none is held).
static func best(s: Dictionary, holder: String, target: String) -> String:
	return str(list_for(s, holder, target)[0]["type"])

static func has_reason(s: Dictionary, holder: String, target: String) -> bool:
	return best(s, holder, target) != "conquest"

## What a war with this reason costs; the dialog shows exactly this and `DiplomacySystem.declare_war` charges it.
static func war_cost(cb: String) -> Dictionary:
	var d := CbData.data(cb)
	return {"infamy": float(d["infamy"]), "prestige": float(d["prestige"]), "stab": float(d["stab"]), "opinion_others": float(d["infamy"]) * CbData.OPINION_OTHERS,
		"opinion_victim": CbData.OPINION_VICTIM, "mult": float(d["mult"])}

static func score_mult(cb: String) -> float:
	return float(CbData.data(cb)["mult"])

## --- stored reasons -----------------------------------------------------------------------------------------------------------
static func add(s: Dictionary, holder: String, target: String, type: String, pid: String = "", other: String = "", turns: int = -1) -> void:
	if holder == target or not s["countries"].get(holder, {}).get("alive", false) or not s["countries"].get(target, {}).get("alive", false):
		return
	var t := tab(s)
	var until := int(s["turn"]) + (turns if turns >= 0 else int(CbData.STORED_TURNS.get(type, 12)))
	for e in t["list"]:
		if e["holder"] == holder and e["target"] == target and e["type"] == type and e["pid"] == pid:
			e["expires"] = maxi(int(e["expires"]), until)
			return
	t["list"].append({"id": int(t["next"]), "holder": holder, "target": target, "type": type, "pid": pid, "other": other, "created": int(s["turn"]), "expires": until})
	t["next"] = int(t["next"]) + 1
	if holder in s["players"]:
		GS.note(s, holder, "diplomacy", "NOTE_CB_GAINED", {"other": target, "cb": type})

## The reason is used up by the war it was spent on.
static func consume(s: Dictionary, holder: String, target: String, type: String) -> void:
	if type == "incident":
		EspionageSystem.st(s, holder)["cb"].erase(target)
		return
	var list: Array = tab(s)["list"]
	for i in list.size():
		if list[i]["holder"] == holder and list[i]["target"] == target and list[i]["type"] == type:
			list.remove_at(i)
			return

## After a declaration: spend the reason, and friends of the victim (allies, guarantors, bloc partners) gain one against the aggressor.
static func on_war_declared(s: Dictionary, a: String, b: String, cb: String) -> void:
	consume(s, a, b, cb)
	for oid in GS.alive_countries(s):
		if oid == a or oid == b or GS.at_war(s, oid, a):
			continue
		var r: Variant = s["relations"].get(GS.rel_key(oid, b))
		if r != null and (bool((r as Dictionary)["alliance"]) or bool((r as Dictionary)["guarantee"].get(b, false))):
			add(s, oid, a, "ally_attacked", "", b)
		elif _bloc_partners(s, oid, b, a):
			add(s, oid, a, "org_call", "", b)

static func _bloc_partners(s: Dictionary, x: String, y: String, attacker: String) -> bool:
	if not s.has("orgs"):
		return false
	for org in OrgSystem.orgs_of(s, x):
		if str(OrgData.rules(org).get("defence", "none")) != "none" and OrgSystem.is_member(s, org, y) and not OrgSystem.is_member(s, org, attacker):
			return true
	return false

static func on_treaty_broken(s: Dictionary, breaker: String, victim: String) -> void:
	add(s, victim, breaker, "broken_treaty")

## A dictated peace leaves the loser with a grievance that outlasts the truce.
static func on_peace(s: Dictionary, winner: String, loser: String, wid: String, terms: Dictionary) -> void:
	if terms.get("white", false) or DiplomacySystem.score_for(s, wid, winner) < CbData.HUMILIATION_MARGIN:
		return
	if (terms.get("provinces", []) as Array).is_empty() and float(terms.get("gold", 0.0)) <= 0.0 and not terms.get("vassalize", false):
		return
	add(s, loser, winner, "humiliation", "", "", DiplomacySystem.TRUCE_TURNS + int(CbData.STORED_TURNS["humiliation"]))

## --- creating a reason ---------------------------------------------------------------------------------------------------------
## Common preconditions of fabricating, pressing and demanding: a war would be possible in principle.
static func _reachable(s: Dictionary, h: String, t: String) -> Dictionary:
	if h == t or not s["countries"].get(t, {}).get("alive", false) or t == "REB" or not s["countries"].get(h, {}).get("alive", false):
		return {"ok": false, "reason": "ERR_INVALID"}
	if RegionScope.is_outer_country(s, h) or RegionScope.is_outer_country(s, t):
		return {"ok": false, "reason": "WAR_ERR_OUT_OF_THEATRE"}
	if GS.at_war(s, h, t):
		return {"ok": false, "reason": "WAR_ERR_ALREADY"}
	if GS.allied(s, h, t):
		return {"ok": false, "reason": "WAR_ERR_ALLIED"}
	if GS.overlord_of(s, h) != "" or GS.overlord_of(s, t) == h:
		return {"ok": false, "reason": "DIPLO_ERR_VASSAL"}
	if not DiplomacySystem.can_reach(s, h, t):
		return {"ok": false, "reason": "WAR_ERR_NO_REACH"}
	return {"ok": true}

static func _afford(s: Dictionary, h: String, gold: float, admin: float) -> Dictionary:
	var c: Dictionary = s["countries"][h]
	if float(c["gold"]) < gold:
		return {"ok": false, "reason": "ERR_NO_GOLD", "params": {"need": int(ceil(gold))}}
	if float(c["admin"]) < admin:
		return {"ok": false, "reason": "ERR_NO_ADMIN", "params": {"need": int(ceil(admin))}}
	return {"ok": true, "gold": gold, "admin": admin}

static func _by_value(s: Dictionary, pids: Array) -> Array:
	pids.sort_custom(func(a: String, b: String) -> bool:
		var va := DiplomacySystem.prov_value(s, a)
		var vb := DiplomacySystem.prov_value(s, b)
		return va > vb or (va == vb and a < b))
	return pids.slice(0, CbData.FAB_MAX_PICKS)

static func pending_fab(s: Dictionary, h: String, t: String) -> Dictionary:
	for f in tab(s)["fab"]:
		if f["holder"] == h and f["target"] == t:
			return f
	return {}

## Provinces a case can be built on: unclaimed, and next to our land (or on the coast for an overseas target).
static func fab_candidates(s: Dictionary, h: String, t: String) -> Array:
	var out: Array = []
	var land := DiplomacySystem.borders(s, h, t)
	for pid in GS.owned(s, t):
		var p: Dictionary = s["provinces"][pid]
		if h in p["claims"] or h in p["cores"]:
			continue
		var ok := false
		if land:
			for nb in Defs.neighbors(pid):
				if s["provinces"][nb]["owner"] == h:
					ok = true
					break
		else:
			ok = bool(Defs.provinces[pid]["coastal"])
		if ok:
			out.append(pid)
	return _by_value(s, out)

static func fab_cost(s: Dictionary, h: String) -> float:
	return snappedf(CbData.FAB_GOLD * (1.0 + float(s["countries"][h].get("inflation", 0.0))), 0.1)

static func can_fabricate(s: Dictionary, h: String, t: String, pid: String = "") -> Dictionary:
	var chk := _reachable(s, h, t)
	if not chk["ok"]:
		return chk
	if not pending_fab(s, h, t).is_empty():
		return {"ok": false, "reason": "CB_ERR_PENDING"}
	if has(s, h, t, "fabricated"):
		return {"ok": false, "reason": "CB_ERR_HAVE"}
	var cands := fab_candidates(s, h, t)
	if cands.is_empty() or (pid != "" and pid not in cands):
		return {"ok": false, "reason": "CB_ERR_NO_PROVINCE"}
	return _afford(s, h, fab_cost(s, h), CbData.FAB_ADMIN)

## Pays the price and starts the plot; CbData.FAB_TURNS later it either becomes a "fabricated" reason or is uncovered (see `process`).
static func start_fabrication(s: Dictionary, h: String, t: String, pid: String = "") -> Dictionary:
	var chk := can_fabricate(s, h, t, pid)
	if not chk["ok"]:
		return chk
	var c: Dictionary = s["countries"][h]
	c["gold"] = float(c["gold"]) - float(chk["gold"])
	c["admin"] = float(c["admin"]) - float(chk["admin"])
	var target_pid := pid if pid != "" else str(fab_candidates(s, h, t)[0])
	tab(s)["fab"].append({"holder": h, "target": t, "pid": target_pid, "ready": int(s["turn"]) + CbData.FAB_TURNS})
	GS.stat_add(s, h, "cb_fabricated", 1.0)
	return {"ok": true, "pid": target_pid, "ready": int(s["turn"]) + CbData.FAB_TURNS}

static func discover_chance(s: Dictionary, target: String) -> float:
	return clampf(CbData.FAB_DISCOVER + CbData.FAB_DISCOVER_CI * EspionageSystem.ci_strength(s, target), 0.0, CbData.FAB_DISCOVER_MAX)

## Provinces of `t` whose culture is ours and that we do not claim yet.
static func press_candidates(s: Dictionary, h: String, t: String) -> Array:
	var out: Array = []
	var cul := str(s["countries"][h]["culture"])
	for pid in GS.owned(s, t):
		var p: Dictionary = s["provinces"][pid]
		if str(p["culture"]) == cul and h not in p["claims"] and h not in p["cores"]:
			out.append(pid)
	return _by_value(s, out)

static func can_press(s: Dictionary, h: String, t: String, pid: String = "") -> Dictionary:
	var chk := _reachable(s, h, t)
	if not chk["ok"]:
		return chk
	var cands := press_candidates(s, h, t)
	if cands.is_empty() or (pid != "" and pid not in cands):
		return {"ok": false, "reason": "CB_ERR_NO_KIN"}
	return _afford(s, h, 0.0, CbData.PRESS_ADMIN)

## The claim is written onto the province, so "claim" is a held reason at once.
static func press_claim(s: Dictionary, h: String, t: String, pid: String) -> Dictionary:
	var chk := can_press(s, h, t, pid)
	if not chk["ok"]:
		return chk
	var c: Dictionary = s["countries"][h]
	c["admin"] = float(c["admin"]) - float(chk["admin"])
	(s["provinces"][pid]["claims"] as Array).append(h)
	s["_c"].erase("dipl_idx")
	GS.add_opinion(s, t, h, -CbData.PRESS_OPINION)
	GS.history(s, h, "diplomacy", "HIST_CB_PRESSED", {"other": t, "province": pid})
	return {"ok": true}

static func demand_amount(s: Dictionary, target: String) -> float:
	var t: Dictionary = s["countries"][target]
	return snappedf(minf(maxf(0.0, float(t["gold"])), DiplomacySystem.economic_power(s, target) * CbData.DEMAND_TURNS), 0.1)

static func demand_accepts(s: Dictionary, h: String, t: String) -> bool:
	return DiplomacySystem.power_score(s, h) >= DiplomacySystem.power_score(s, t) * CbData.DEMAND_RATIO

static func can_demand(s: Dictionary, h: String, t: String) -> Dictionary:
	var chk := _reachable(s, h, t)
	if not chk["ok"]:
		return chk
	if t in s["players"]:
		return {"ok": false, "reason": "CB_ERR_HUMAN"}
	var until := int(tab(s)["cool"].get(h + ">" + t, -1))
	if until > int(s["turn"]):
		return {"ok": false, "reason": "CB_ERR_COOLDOWN", "params": {"n": until - int(s["turn"])}}
	return {"ok": true}

## Tribute demand: paid if the demander is much stronger, otherwise the refusal is a reason for war.
static func demand(s: Dictionary, h: String, t: String) -> Dictionary:
	var chk := can_demand(s, h, t)
	if not chk["ok"]:
		return chk
	tab(s)["cool"][h + ">" + t] = int(s["turn"]) + CbData.DEMAND_COOLDOWN
	if demand_accepts(s, h, t):
		var g := demand_amount(s, t)
		s["countries"][t]["gold"] = float(s["countries"][t]["gold"]) - g
		s["countries"][h]["gold"] = float(s["countries"][h]["gold"]) + g
		GS.add_opinion(s, t, h, -CbData.DEMAND_OPINION)
		return {"ok": true, "accepted": true, "gold": g}
	GS.add_opinion(s, t, h, -CbData.DEMAND_REFUSED_OPINION)
	add(s, h, t, "demand_refused")
	return {"ok": true, "accepted": false}

## --- per turn ----------------------------------------------------------------------------------------------------------------------
static func process(s: Dictionary) -> void:
	var t := tab(s)
	var list: Array = t["list"]
	for i in range(list.size() - 1, -1, -1):
		var e: Dictionary = list[i]
		if int(e["expires"]) < int(s["turn"]) or not s["countries"].get(e["holder"], {}).get("alive", false) or not s["countries"].get(e["target"], {}).get("alive", false):
			list.remove_at(i)
	var cool: Dictionary = t["cool"]
	for k in cool.keys():
		if int(cool[k]) <= int(s["turn"]):
			cool.erase(k)
	var keep: Array = []
	for f in t["fab"]:
		var h: String = f["holder"]
		var tg: String = f["target"]
		if not s["countries"].get(h, {}).get("alive", false) or not s["countries"].get(tg, {}).get("alive", false):
			continue
		if int(f["ready"]) > int(s["turn"]):
			keep.append(f)
		elif GS.rng_of(s).chance(discover_chance(s, tg)):
			_uncovered(s, h, tg)
		else:
			add(s, h, tg, "fabricated", str(f["pid"]))
	t["fab"] = keep

static func _uncovered(s: Dictionary, h: String, t: String) -> void:
	GS.add_opinion(s, t, h, -CbData.FAB_OPINION)
	var hc: Dictionary = s["countries"][h]
	hc["infamy"] = minf(100.0, float(hc.get("infamy", 0.0)) + CbData.FAB_INFAMY)
	if h in s["players"]:
		GS.note(s, h, "diplomacy", "NOTE_CB_FAB_FOUND", {"other": t})
	if t in s["players"]:
		GS.note(s, t, "diplomacy", "NOTE_CB_FAB_FOUND_THEM", {"other": h})
	GS.history(s, h, "diplomacy", "HIST_CB_FAB_FOUND", {"other": t})

## Stored reasons of one country, soonest to expire first (the "Offers" tab).
static func held_by(s: Dictionary, holder: String) -> Array:
	var out: Array = []
	for e in tab(s)["list"]:
		if e["holder"] == holder and int(e["expires"]) >= int(s["turn"]):
			out.append({"target": e["target"], "type": e["type"], "pid": e["pid"], "other": e["other"], "expires": int(e["expires"])})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["expires"] < b["expires"] or (a["expires"] == b["expires"] and a["target"] < b["target"]))
	return out

static func validate(s: Dictionary) -> Array:
	var errs: Array = []
	if not s.has("casus"):
		return errs
	var t: Variant = s["casus"]
	if not (t is Dictionary) or not (t as Dictionary).has("list") or not ((t as Dictionary)["list"] is Array) or not ((t as Dictionary).get("fab", []) is Array):
		return ["casus table malformed"]
	for e in (t as Dictionary)["list"]:
		if not (e is Dictionary) or not s["countries"].has(str((e as Dictionary).get("holder", ""))) or not s["countries"].has(str((e as Dictionary).get("target", ""))):
			errs.append("casus entry with unknown country")
		elif str((e as Dictionary).get("type", "")) not in CbData.STORED:
			errs.append("casus entry with unknown type")
		if errs.size() > 3:
			break
	return errs
