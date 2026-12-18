class_name OrgDefence
extends RefCounted
## Collective defence, expulsion of aggressors and world-body resolutions. Runs once per turn from OrgSystem.process_turn (world phase).
## An attack on a member of a bloc with `defence` "binding"/"consult" calls the other members to arms: AI members decide with a probability
## from relations, war weariness, strength and personality (never free units or gold, they simply join the war through
## DiplomacySystem.join_war); a player gets a request (action "org_defend") to accept or decline. Randomness only through GS.rng_of(s).

const VOTE_EVERY := 8        ## turns between votes of a world body
const MAX_VOTES := 3         ## condemn, sanction, peace call; then the body leaves the war alone
const SANCTION_TURNS := 12
const SANCTION_MEMBERS := 8
const BASE := {"binding": 0.85, "consult": 0.45}

static func process(s: Dictionary) -> void:
	var t: Dictionary = s["orgs"]
	var seen: Dictionary = t["seen"]
	var wars: Dictionary = s["wars"]
	for wid in seen.keys():
		if not wars.has(wid) or bool(wars[wid].get("ended", false)):
			seen.erase(wid)
			(t["res"] as Dictionary).erase(wid)
	var ids: Array = wars.keys()
	ids.sort()
	for wid in ids:
		var w: Dictionary = wars[wid]
		if bool(w.get("ended", false)) or int(w["start_turn"]) <= 0:
			continue   # wars already running at the scenario start are grandfathered
		if not seen.has(wid):
			seen[wid] = int(s["turn"])
			_call_to_arms(s, wid, w)
		elif int(s["turn"]) > int(seen[wid]):
			_expel_aggressor(s, w)
	_resolutions(s)
	_expire_sanctions(s)

static func join_chance(s: Dictionary, org: String, m: String, victim: String, foe: String) -> float:
	var p: float = BASE.get(str(OrgData.rules(org).get("defence", "none")), 0.0)
	p += clampf(OrgSystem.op(s, m, victim) / 400.0, -0.2, 0.2)
	p -= float(s["countries"][m].get("war_exhaustion", 0.0)) / 150.0
	p -= 0.12 * float(GS.wars_of(s, m).size())
	if DiplomacySystem.power_score(s, m) < 0.25 * DiplomacySystem.power_score(s, foe):
		p -= 0.2
	p += {"aggressive": 0.1, "diplomatic": 0.05, "isolationist": -0.25}.get(DiplomacySystem.personality(s, m), 0.0)
	return clampf(p, 0.05, 0.95)

static func _call_to_arms(s: Dictionary, wid: String, w: Dictionary) -> void:
	var victim: String = w["leader_d"]
	var foe: String = w["leader_a"]
	var called := {}
	var rng := GS.rng_of(s)
	var orgs: Array = OrgSystem.orgs_of(s, victim).duplicate()
	orgs.sort_custom(func(x: Variant, y: Variant) -> bool: return BASE.get(OrgData.rules(str(x)).get("defence", ""), 0.0) > BASE.get(OrgData.rules(str(y)).get("defence", ""), 0.0))
	for org in orgs:   # binding pacts first: a member in several blocs is called once, by the strongest
		if str(OrgData.rules(org).get("defence", "none")) == "none" or OrgSystem.is_member(s, org, foe):
			continue
		for m in OrgSystem.members(s, org):
			var mm := str(m)
			if mm == victim or called.has(mm) or mm in w["attackers"] or mm in w["defenders"] or not bool(s["countries"][mm].get("alive", false)) or RegionScope.is_outer_country(s, mm):
				continue
			called[mm] = true
			if mm in s["players"]:
				_ask_player(s, wid, org, victim, mm)
			elif rng.chance(join_chance(s, org, mm, victim, foe)) and DiplomacySystem.join_war(s, mm, wid, victim):
				GS.add_opinion(s, victim, mm, 10.0)
				GS.note(s, mm, "diplomacy", "NOTE_ORG_JOINED_WAR", {"org": org, "other": victim})
				OrgSystem.note_players(s, [victim, foe], "NOTE_ORG_ALLY_CALLED", {"org": org, "other": mm})
			elif str(OrgData.rules(org).get("defence", "")) == "binding":
				GS.add_opinion(s, victim, mm, -10.0)

static func _ask_player(s: Dictionary, wid: String, org: String, victim: String, player: String) -> void:
	var id := "O%d_%s_%s" % [int(s["turn"]), wid, org]
	for r in s["pending_requests"]:
		if r["id"] == id:
			return
	(s["pending_requests"] as Array).append({"id": id, "from": victim, "to": player, "action": "org_defend", "params": {"war": wid, "org": org}, "turn": int(s["turn"])})
	GS.note(s, player, "diplomacy", "NOTE_ORG_CALL", {"org": org, "other": victim})

## The player's answer to a call to arms.
static func respond(s: Dictionary, req_id: String, accept: bool) -> Dictionary:
	var pend: Array = s["pending_requests"]
	for i in pend.size():
		var r: Dictionary = pend[i]
		if r["id"] != req_id:
			continue
		pend.remove_at(i)
		var me: String = r["to"]
		var wid: String = r["params"]["war"]
		var org: String = r["params"]["org"]
		var victim: String = r["from"]
		if accept:
			if not s["wars"].has(wid) or not DiplomacySystem.join_war(s, me, wid, victim):
				return {"ok": false, "reason": "ORG_ERR_CANNOT_JOIN"}
			GS.add_opinion(s, victim, me, 10.0)
		elif str(OrgData.rules(org).get("defence", "")) == "binding":
			GS.add_opinion(s, victim, me, -10.0)
			s["countries"][me]["prestige"] = float(s["countries"][me]["prestige"]) - 3.0
		return {"ok": true, "accepted": accept}
	return {"ok": false, "reason": "ERR_INVALID"}

## A member that attacks another member of a pact, union or league is expelled a turn later.
static func _expel_aggressor(s: Dictionary, w: Dictionary) -> void:
	var a: String = w["leader_a"]
	var d: String = w["leader_d"]
	for org in OrgSystem.orgs_of(s, a):
		if OrgData.type_of(org) != "world_body" and OrgSystem.is_member(s, org, d):
			OrgSystem.expel(s, org, a)

static func _resolutions(s: Dictionary) -> void:
	for org in OrgSystem.active_ids(s):
		if OrgData.type_of(org) != "world_body" or (int(s["turn"]) + hash(org)) % VOTE_EVERY != 0:
			continue
		var done := 0
		var ids: Array = s["wars"].keys()
		ids.sort()
		for wid in ids:
			var w: Dictionary = s["wars"][wid]
			var foe: String = w["leader_a"]
			if bool(w.get("ended", false)) or int(w["start_turn"]) <= 0 or int(w["start_turn"]) >= int(s["turn"]) or done >= 2:
				continue
			if not OrgSystem.is_member(s, org, w["leader_d"]) or not bool(s["countries"][foe].get("alive", false)):
				continue
			var n := int((s["orgs"]["res"] as Dictionary).get(wid, 0))
			if n >= MAX_VOTES:
				continue
			done += 1
			var vetoer := _vetoer(s, org, foe)
			if vetoer != "":
				OrgSystem.note_players(s, [foe, w["leader_d"]], "NOTE_ORG_VETO", {"org": org, "other": vetoer})
				continue
			(s["orgs"]["res"] as Dictionary)[wid] = n + 1
			_apply(s, org, w, n)

static func _vetoer(s: Dictionary, org: String, foe: String) -> String:
	for v in OrgData.rules(org).get("veto", []):
		var vv := str(v)
		if OrgSystem.is_member(s, org, vv) and (vv == foe or GS.allied(s, vv, foe) or GS.overlord_of(s, foe) == vv):
			return vv
	return ""

static func _apply(s: Dictionary, org: String, w: Dictionary, n: int) -> void:
	var foe: String = w["leader_a"]
	var victim: String = w["leader_d"]
	var key := "NOTE_ORG_CONDEMN"
	if n == 0:
		for m in OrgSystem.members(s, org):
			if m != foe and s["relations"].has(GS.rel_key(str(m), foe)):
				GS.add_opinion(s, str(m), foe, -4.0)
	elif n == 1:
		key = "NOTE_ORG_SANCTION"
		var by: Array = []
		for m in OrgSystem.members(s, org):
			var mm := str(m)
			if by.size() >= SANCTION_MEMBERS:
				break
			if mm != foe and s["relations"].has(GS.rel_key(mm, foe)) and not GS.allied(s, mm, foe):
				var r := GS.rel(s, mm, foe)
				if not bool(r["sanction"].get(mm, false)):
					r["sanction"][mm] = true
					by.append(mm)
		if not by.is_empty():
			(s["orgs"]["sanc"] as Dictionary)[foe] = {"until": int(s["turn"]) + SANCTION_TURNS, "by": by, "org": org}
			TradeSystem.invalidate(s)
	else:
		key = "NOTE_ORG_PEACE_CALL"
		for cid in [foe, victim]:
			var c: Dictionary = s["countries"][cid]
			c["war_exhaustion"] = minf(100.0, float(c.get("war_exhaustion", 0.0)) + 3.0)
	OrgSystem.note_players(s, [foe, victim], key, {"org": org, "other": foe})

static func _expire_sanctions(s: Dictionary) -> void:
	var sanc: Dictionary = s["orgs"]["sanc"]
	for foe in sanc.keys():
		var e: Dictionary = sanc[foe]
		if int(e["until"]) > int(s["turn"]):
			continue
		for m in e["by"]:
			if s["relations"].has(GS.rel_key(str(m), foe)):
				GS.rel(s, str(m), foe)["sanction"][str(m)] = false
		sanc.erase(foe)
		TradeSystem.invalidate(s)
