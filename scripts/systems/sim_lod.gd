class_name SimLod
extends RefCounted
## Simulation level of detail (workstream AN). A deliberate, documented design: far, small, peaceful countries are updated in full only every
## few turns; in between they run a cheap "light" tick that integrates the rates cached at the last full update (see SimLodTick), so every
## value a player can see keeps moving smoothly and the long-run averages equal full detail. Everything here is derived from the state
## (no RNG, no wall clock) and stored in `s["lod"]`, so save -> load -> continue is bit-identical. Mode `s["sim_lod"]`: "off" (also when the
## key is absent) = exactly the old behaviour; "on"; "auto" = on for scenarios with AUTO_MIN_POLITIES or more polities.
##
## Tier 0 (full detail, every turn): players, any country in a war, countries bordering / allied with / vassal-linked to a player, the TOP_N
##   largest countries, countries with unrest or occupied provinces. Tier 1 (near): neighbours of a war participant or a player, big countries.
##   Tier 2 (far dormant): everything else. A country that was tier 0 or 1 stays at most tier 1 for HOLD turns (no flapping).
## Cadence: a country is "due" (full update, all rates compensated for the k turns since its last one) every CAD[tier] turns, staggered by
## tag; other turns it runs the light tick. Tier 2 also skips AI planning except when due.

const MODES := ["auto", "on", "off"]
const AUTO_MIN_POLITIES := 40
const TOP_N := 14
const BIG := 14          ## provinces; larger countries are never tier 2
const HOLD := 5
const CAD := [1, 2, 4]
const K_MAX := 5
const AI_FAR_EVERY := 1
const FAR_DRIFT_MULT := 4   ## relation records between two far countries drift this many times less often

## Probability rate per turn r -> rate for one update standing for k turns. k == 1 returns r unchanged (exact old arithmetic).
static func rate(r: float, k: int) -> float:
	return r if k <= 1 else 1.0 - pow(1.0 - r, float(k))

static func mode_of(s: Dictionary) -> String:
	var m := str(s.get("sim_lod", "off"))
	return m if m in MODES else "off"

static func active(s: Dictionary) -> bool:
	match mode_of(s):
		"on":
			return true
		"auto":
			return (s["countries"] as Dictionary).size() >= AUTO_MIN_POLITIES
	return false

static func tier(s: Dictionary, cid: String) -> int:
	var l: Variant = s.get("lod")
	return 0 if l == null else int((l as Dictionary)["tier"].get(cid, 0))

## true when `cid` gets its full update this turn (always without LOD)
static func due(s: Dictionary, cid: String) -> bool:
	var l: Variant = s.get("lod")
	if l == null:
		return true
	var ld: Dictionary = l
	return int(ld["tier"].get(cid, 0)) == 0 or ld["k"].has(cid)

## turns the full update of `cid` stands for (1 without LOD)
static func elapsed(s: Dictionary, cid: String) -> int:
	var l: Variant = s.get("lod")
	return 1 if l == null else int((l as Dictionary)["k"].get(cid, 1))

## AI planning this turn? Tier 2 plans only when due (or the moment something happens to it).
static func ai_runs(s: Dictionary, cid: String) -> bool:
	var l: Variant = s.get("lod")
	if l == null or int((l as Dictionary)["tier"].get(cid, 0)) < 2:
		return true
	if not GS.wars_of(s, cid).is_empty():
		return true
	# due, and only every AI_FAR_EVERY-th due turn (planning is the costliest per-country step)
	return (l as Dictionary)["k"].has(cid) and (int(s["turn"]) / int(CAD[2]) + hash(cid)) % AI_FAR_EVERY == 0

## a far country the AI plans for only on its due turns: its own micro-state staggering is replaced by the cadence
static func ai_far(s: Dictionary, cid: String) -> bool:
	return tier(s, cid) >= 2

## Something happened to `cid` (event target, attacked, rebels): it stays out of tier 2 for HOLD turns.
static func touch(s: Dictionary, cid: String) -> void:
	var l: Variant = s.get("lod")
	if l != null:
		(l as Dictionary)["hold"][cid] = int(s["turn"]) + HOLD
		if int((l as Dictionary)["tier"].get(cid, 0)) >= 2:
			(l as Dictionary)["tier"][cid] = 1

## Computes tiers and the due set for this turn. Called once at the start of the turn (after the caches are rebuilt).
static func update(s: Dictionary) -> void:
	if not active(s):
		s.erase("lod")
		return
	var turn := int(s["turn"])
	var ld: Dictionary = s.get("lod", {})
	for key in ["tier", "last", "next", "hold", "k"]:
		if not ld.has(key):
			ld[key] = {}
	var alive := GS.alive_countries(s)
	var size := {}
	var restless := {}
	for pid in s["provinces"]:
		var p: Dictionary = s["provinces"][pid]
		var o: String = p["owner"]
		if o == "" or o == "REB":
			continue
		size[o] = int(size.get(o, 0)) + 1
		if float(p["unrest"]) > 55.0 or p["controller"] != o:
			restless[o] = true
			if p["controller"] != o:
				restless[p["controller"]] = true
	var t0 := {}
	var t1 := {}
	for pl in s["players"]:
		t0[pl] = true
	var at_war: Dictionary = GS.war_index(s)["wars"]
	for cid in alive:
		if at_war.has(cid) or restless.has(cid):
			t0[cid] = true
	# the TOP_N largest: repeated selection beats sorting 170 entries with a lambda
	var best: Array = []   # [size, cid] descending
	for cid in alive:
		var sz := int(size.get(cid, 0))
		if best.size() == TOP_N and sz <= int(best[TOP_N - 1][0]):
			continue
		var at := best.size()
		while at > 0 and int(best[at - 1][0]) < sz:
			at -= 1
		best.insert(at, [sz, cid])   # alive is sorted by id, so ties keep the lower id first
		if best.size() > TOP_N:
			best.pop_back()
	for e in best:
		t0[e[1]] = true
	# player links: neighbours, allies, vassals, overlords
	for pl in s["players"]:
		for nb in DiplomacySystem.bordering(s, pl):
			t0[nb] = true
		var ov := GS.overlord_of(s, pl)
		if ov != "":
			t0[ov] = true
		for v in GS.vassals_of(s, pl):
			t0[v] = true
	if not (s["players"] as Array).is_empty():
		for k in s["relations"]:
			if bool(s["relations"][k]["alliance"]):
				var ab: PackedStringArray = (k as String).split("|")
				if s["players"].has(ab[0]):
					t0[ab[1]] = true
				elif s["players"].has(ab[1]):
					t0[ab[0]] = true
	# near: neighbours of every war participant / player / restless country, and the big countries
	for cid in t0.keys():
		if s["players"].has(cid) or at_war.has(cid) or restless.has(cid):
			for nb in DiplomacySystem.bordering(s, cid):
				if not t0.has(nb):
					t1[nb] = true
	for cid in alive:
		if int(size.get(cid, 0)) > BIG and not t0.has(cid):
			t1[cid] = true
	var tiers: Dictionary = ld["tier"]
	var hold: Dictionary = ld["hold"]
	tiers.clear()
	var due: Dictionary = ld["k"]
	due.clear()
	var last: Dictionary = ld["last"]
	var nxt: Dictionary = ld["next"]
	for cid in alive:
		var t := 0 if t0.has(cid) else (1 if t1.has(cid) else 2)
		if t < 2:
			hold[cid] = turn + HOLD
		elif int(hold.get(cid, -1)) >= turn:
			t = 1
		tiers[cid] = t
		if t == 0:
			continue
		if not last.has(cid):
			last[cid] = turn - 1
			nxt[cid] = turn + hash(cid) % int(CAD[t])
		var cad: int = CAD[t]
		if turn >= int(last[cid]) + cad or turn >= int(nxt[cid]):
			due[cid] = clampi(turn - int(last[cid]), 1, K_MAX)
	for cid in hold.keys():
		if int(hold[cid]) < turn - 40 or not s["countries"].get(cid, {}).get("alive", false):
			hold.erase(cid)
	s["lod"] = ld

## End of turn: the countries that got their full update are stamped; dead countries are dropped.
static func finish(s: Dictionary) -> void:
	var l: Variant = s.get("lod")
	if l == null:
		return
	var ld: Dictionary = l
	var turn := int(s["turn"]) - 1   # the turn counter has already advanced
	var last: Dictionary = ld["last"]
	var nxt: Dictionary = ld["next"]
	for cid in (ld["tier"] as Dictionary):
		var t: int = ld["tier"][cid]
		if t == 0 or (ld["k"] as Dictionary).has(cid):
			last[cid] = turn
			nxt[cid] = turn + int(CAD[t])
	for cid in last.keys():
		if not s["countries"].get(cid, {}).get("alive", false):
			last.erase(cid)
			nxt.erase(cid)
	ld["k"] = {}   # consumed

## Tier counts for tests and the diagnostics line: [t0, t1, t2].
static func counts(s: Dictionary) -> Array:
	var n := [0, 0, 0]
	var l: Variant = s.get("lod")
	if l != null:
		for cid in (l as Dictionary)["tier"]:
			n[int((l as Dictionary)["tier"][cid])] += 1
	return n
