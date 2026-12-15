class_name Advisor
extends RefCounted
## "What to do now" advisor for new players. `suggest` is a pure, deterministic function of the game state: it
## never changes the state (the building estimate restores what it touches) and only proposes actions the rules allow
## right now (it asks ConstructionSystem.can_build / MilitarySystem.can_recruit / TechSystem.can_research). It reads
## armies through the fog of war, so it cannot leak what the player may not see. The chip (AdvisorChip) renders it.
## Priority: threat > falling treasury > unrest > best money building > saving for one > research > end turn.
## Dismissed suggestions are snoozed for a few turns (session only, never saved).

const UNREST_LIMIT := 40.0
const MAX_PAYBACK := 60.0       ## turns; slower money buildings are not worth recommending to a beginner
const RESERVE_TURNS := 6.0      ## a deficit budget keeps this many turns of it in the treasury after a build
const CANDIDATE_PROVINCES := 10 ## the most populous provinces are searched for a build
const MAX_ACTIVE_BUILDS := 2
const END_TURN_UNTIL := 12      ## "press End turn" only helps in the first turns
const SNOOZE_TURNS := 4
const THREAT_RATIO := 0.6       ## visible enemy strength next to your land / your own field army

static var _snoozed: Dictionary = {}   ## key -> turn until which it stays hidden

static func enabled(s: Dictionary) -> bool:
	return bool(Settings.get_value("advisor_on")) and bool(Settings.get_value("tutorial_done")) and (s["players"] as Array).size() == 1

static func snooze(key: String, turn: int) -> void:
	_snoozed[key] = turn + SNOOZE_TURNS

static func reset_snooze() -> void:
	_snoozed.clear()

## The suggestion to show now ({} = nothing). Keys: id, key (snooze identity), params (raw ids), action {kind, ...}.
static func suggest(s: Dictionary, me: String) -> Dictionary:
	# the economy estimates lazily create default diplomacy records; they are dropped again so that asking for advice can
	# never change the order the turn processes them in (determinism: the same game with or without the advisor)
	var known: int = (s["relations"] as Dictionary).size()
	var out := _suggest(s, me)
	var rel: Dictionary = s["relations"]
	if rel.size() > known:
		var keys := rel.keys()
		for i in range(known, keys.size()):
			rel.erase(keys[i])
	return out

static func _suggest(s: Dictionary, me: String) -> Dictionary:
	if not s["countries"].has(me) or not bool(s["countries"][me].get("alive", false)) or bool(s.get("game_over", false)):
		return {}
	var turn := int(s["turn"])
	var cands: Array = []
	var threat := _threat(s, me)
	if not threat.is_empty():
		cands.append(threat)
	var gold := _gold_trend(s, me)
	if not gold.is_empty():
		cands.append(gold)
	var unrest := _unrest(s, me)
	if not unrest.is_empty():
		cands.append(unrest)
	var build := _best_build(s, me)
	if not build.is_empty():
		cands.append(build)
	var research := _research(s, me)
	if not research.is_empty():
		cands.append(research)
	if turn <= END_TURN_UNTIL:
		cands.append({"id": "end_turn", "key": "adv:end", "params": {}, "action": {"kind": "end_turn"}})
	for c in cands:
		if int(_snoozed.get(str(c["key"]), -1)) <= turn:
			return c
	return {}

## --- individual advice -------------------------------------------------------------------------------------------
static func _my_field_strength(s: Dictionary, me: String) -> float:
	var n := 0.0
	for aid in GS.armies_of(s, me):
		var a: Dictionary = s["armies"][aid]
		if not bool(a.get("naval", false)):
			n += UnitUtil.army_size(a)
	return n

## A visible enemy army on or next to your land that is not clearly outmatched: recruit, or at least look at it.
static func _threat(s: Dictionary, me: String) -> Dictionary:
	if GS.wars_of(s, me).is_empty():
		return {}
	var fog := VisionSystem.fog_active(s, me, VisionSystem.setting_on())
	var seen_at := ""
	var seen_strength := 0.0
	var owned: Array = GS.owned(s, me)
	var near: Dictionary = {}
	for pid in owned:
		near[pid] = true
		for nb in Defs.neighbors(pid):
			near[nb] = true
	for pid in near:
		for aid in GS.armies_at(s, pid):
			var a: Dictionary = s["armies"][aid]
			if bool(a.get("naval", false)) or not GS.at_war(s, me, str(a["owner"])):
				continue
			if fog and not VisionSystem.army_visible(s, me, a):
				continue
			seen_strength += UnitUtil.army_size(a)
			if seen_at == "" or (owned.has(pid) and not owned.has(seen_at)):
				seen_at = pid
	if seen_at == "":
		return {}
	var mine := _my_field_strength(s, me)
	if mine > 0.0 and seen_strength <= THREAT_RATIO * mine:
		return {}
	var rec := _recruit_option(s, me, seen_at)
	if not rec.is_empty() and (s["countries"][me]["recruit_queue"] as Array).size() < 2:
		return {"id": "threat_recruit", "key": "adv:recruit", "params": {"pid": seen_at, "at": rec["pid"]},
			"action": {"kind": "recruit", "pid": rec["pid"], "uid": rec["uid"]}}
	return {"id": "threat_watch", "key": "adv:watch:" + seen_at, "params": {"pid": seen_at}, "action": {"kind": "province", "pid": seen_at, "tab": "info"}}

## Cheapest land regiment that can be recruited now: in the threatened province or one next to the enemy, else in the capital, else anywhere.
static func _recruit_option(s: Dictionary, me: String, danger: String) -> Dictionary:
	var c: Dictionary = s["countries"][me]
	var provs: Array = []
	if s["provinces"][danger]["owner"] == me:
		provs.append(danger)
	var nbs: Array = (Defs.neighbors(danger) as Array).duplicate()
	nbs.sort()
	for nb in nbs:
		if s["provinces"][nb]["owner"] == me:
			provs.append(nb)
	var cap := str(c.get("capital", ""))
	if cap != "" and s["provinces"].has(cap) and s["provinces"][cap]["owner"] == me and cap not in provs:
		provs.append(cap)
	for pid in GS.owned(s, me):
		if pid not in provs and provs.size() < 8:
			provs.append(pid)
	var uids: Array = Defs.units.keys()
	uids.sort()
	for pid in provs:
		var best := ""
		var best_gold := INF
		for uid in uids:
			if bool(Defs.units[uid]["naval"]):
				continue
			if MilitarySystem.can_recruit(s, me, pid, uid)["ok"]:
				var g := float(MilitarySystem.recruit_cost(s, me, uid).get("gold", 0.0))
				if g < best_gold:
					best_gold = g
					best = uid
		if best != "":
			return {"pid": pid, "uid": best}
	return {}

static func _gold_trend(s: Dictionary, me: String) -> Dictionary:
	var c: Dictionary = s["countries"][me]
	var gold := float(c["gold"])
	var net := float(c.get("budget", {}).get("net", 0.0))
	if gold < 0.0 or (net < 0.0 and gold < -net * 8.0):
		return {"id": "low_gold", "key": "adv:gold", "params": {"net": net}, "action": {"kind": "sheet", "sheet": "economy"}}
	return {}

static func _unrest(s: Dictionary, me: String) -> Dictionary:
	var worst := ""
	var worst_v := UNREST_LIMIT
	for pid in GS.owned(s, me):
		var u := float(s["provinces"][pid]["unrest"])
		if u > worst_v:
			worst_v = u
			worst = pid
	if worst == "":
		return {}
	return {"id": "unrest", "key": "adv:unrest", "params": {"pid": worst, "n": int(worst_v)}, "action": {"kind": "province", "pid": worst, "tab": "info"}}

static func _active_builds(s: Dictionary, me: String) -> int:
	var n := 0
	for pid in GS.owned(s, me):
		n += (s["provinces"][pid]["queue"] as Array).size()
	return n

## The money building with the fastest payback that can be started now (BUILD), else the best one the treasury cannot pay yet (SAVE).
static func _best_build(s: Dictionary, me: String) -> Dictionary:
	if _active_builds(s, me) >= MAX_ACTIVE_BUILDS:
		return {}
	var provs: Array = (GS.owned(s, me) as Array).duplicate()
	provs.sort_custom(func(a: String, b: String) -> bool:
		var pa := float(s["provinces"][a]["pop"])
		var pb := float(s["provinces"][b]["pop"])
		return pa > pb or (pa == pb and a < b))
	var bids: Array = []
	for bid in Defs.buildings:
		if BuildingEconomy.is_money(bid):
			bids.append(bid)
	bids.sort()
	var c: Dictionary = s["countries"][me]
	var reserve := maxf(0.0, -float(c.get("budget", {}).get("net", 0.0))) * RESERVE_TURNS
	var best := {}
	var save := {}
	for pid in provs.slice(0, CANDIDATE_PROVINCES):
		for bid in bids:
			var chk := ConstructionSystem.can_build(s, me, pid, bid, false)
			var gold := float(chk["cost"].get("gold", 0.0)) if chk.has("cost") else 0.0
			var short: bool = not bool(chk["ok"]) and chk["reason"] == "ERR_NO_GOLD"
			var affordable := bool(chk["ok"]) and (chk["shortage"] as Dictionary).is_empty() and float(c["gold"]) - gold >= reserve
			if not short and not (bool(chk["ok"]) and (chk["shortage"] as Dictionary).is_empty()):
				continue
			var e := BuildingEconomy.estimate(s, me, pid, bid, gold)
			var pay := float(e["payback"])
			if pay < 0.0 or pay > MAX_PAYBACK:
				continue
			var cand := {"pid": pid, "bid": bid, "cost": gold, "gold": gold if affordable else gold + reserve, "net": float(e["net"]), "payback": pay}
			var slot: Dictionary = best if affordable else save
			if slot.is_empty() or pay < float(slot["payback"]) - 0.0001:
				if affordable:
					best = cand
				else:
					save = cand
	if not best.is_empty():
		return {"id": "build", "key": "adv:build:%s:%s" % [best["pid"], best["bid"]], "params": best,
			"action": {"kind": "build", "pid": best["pid"], "bid": best["bid"]}}
	if not save.is_empty():
		return {"id": "save", "key": "adv:save", "params": save, "action": {"kind": "sheet", "sheet": "economy"}}
	return {}

static func _research(s: Dictionary, me: String) -> Dictionary:
	var c: Dictionary = s["countries"][me]
	var idle := {}
	for b in Const.BRANCHES:
		if str(c["research"]["current"].get(b, "")) == "":
			idle[b] = true
	if idle.is_empty():
		return {}
	for tid in TechSystem.available(s, me):
		var t: Dictionary = Defs.techs[tid]
		if idle.has(t["branch"]) and TechSystem.can_research(s, me, tid)["ok"] and float(c["gold"]) >= float(t["cost_gold"]) * (1.0 + float(c.get("inflation", 0.0))):
			return {"id": "research", "key": "adv:research", "params": {"tid": tid, "branch": t["branch"]}, "action": {"kind": "sheet", "sheet": "technology"}}
	return {}
