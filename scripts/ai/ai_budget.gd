class_name AIBudget
extends RefCounted
## Deterministic budget planner of the strategic AI (see docs/AI_ECONOMY.md).
## Same rules as the player: it only decides how much to keep (reserve) and where the rest goes; it never creates gold.
## Difficulty only changes decision quality: lower quality keeps a clumsier (bigger) reserve and reacts to trouble later.

const MONTHS_PEACE := 3.0       ## reserve = this many turns of expenses at peace ...
const MONTHS_WAR := 5.0         ## ... and in a war
const THREAT_MONTHS := 2.0      ## extra months when neighbours visibly outgun us
const MIN_RESERVE := 40.0
const DEBT_SHARE := 0.15        ## a debt raises the reserve by this share of itself (we want to repay it)
const CRISIS_MONTHS := 1.0      ## treasury below this many turns of expenses with a negative net = crisis
const WAR_CHEST_MONTHS := 2.0   ## a war is only declared with this many turns of expenses in the treasury

## Quality of the planner: 1.0 normal. `construct` of the difficulty table is the shared quality knob.
static func quality(P: Dictionary) -> float:
	return float(P["construct"])

static func expenses(c: Dictionary) -> float:
	var b: Dictionary = c.get("budget", {})
	return maxf(float(b.get("expenses", 10.0)), 10.0)

## Treasury the AI keeps untouched.
static func reserve(s: Dictionary, cid: String, P: Dictionary, at_war: bool) -> float:
	var c: Dictionary = s["countries"][cid]
	var months := MONTHS_WAR if at_war else MONTHS_PEACE
	var ai: Dictionary = s["ai"].get(cid, {})
	var threat := float(ai.get("threat", 0.0))
	if threat > 0.0:
		months += THREAT_MONTHS * clampf(threat / maxf(AISystem.my_regiments(s, cid) * 1.5, 1.0), 0.0, 1.0)
	months *= 1.0 + (1.0 - quality(P)) * 0.8   # easy hoards (x1.32), expert is leaner (x0.76)
	return MIN_RESERVE + expenses(c) * months + float(c["debt"]) * DEBT_SHARE

static func surplus(s: Dictionary, cid: String, P: Dictionary, at_war: bool) -> float:
	return float(s["countries"][cid]["gold"]) - reserve(s, cid, P, at_war)

## True when the treasury is about to run out: spending stops and costs are cut.
static func in_crisis(c: Dictionary) -> bool:
	var b: Dictionary = c.get("budget", {})
	var net := float(b.get("net", 0.0))
	if float(c["gold"]) < 0.0 or int(c.get("bankrupt_turns", 0)) > 0:
		return true
	return net < 0.0 and float(c["gold"]) + net * 3.0 < expenses(c) * CRISIS_MONTHS

static func war_chest_ok(c: Dictionary) -> bool:
	return float(c["debt"]) <= 0.0 and float(c["gold"]) >= expenses(c) * WAR_CHEST_MONTHS

## Number of constructions to start in one planning round: as many as the surplus pays for (about one per two turns of income), capped.
static func build_rounds(surplus_gold: float, income: float) -> int:
	return clampi(1 + int(surplus_gold / maxf(income * 2.0, 60.0)), 1, 5)

## Share of the surplus that may still go into military upkeep: a rich state may carry a bigger army.
static func army_share_bonus(surplus_gold: float, income: float) -> float:
	return clampf(surplus_gold / maxf(income * 20.0, 100.0), 0.0, 0.15)

## Controlled retrenchment before the treasury hits zero: lowers funding and disbands the weakest land army when the budget cannot carry it.
static func retrench(s: Dictionary, cid: String, at_war: bool) -> void:
	var c: Dictionary = s["countries"][cid]
	var b: Dictionary = c.get("budget", {})
	if not in_crisis(c):
		return
	c["army_funding"] = minf(float(c["army_funding"]), 0.7)
	var mil := float(b.get("army", 0.0)) + float(b.get("navy", 0.0))
	if float(b.get("net", 0.0)) >= 0.0 or mil < float(b.get("income", 0.0)) * 0.2:
		return
	if at_war and int(c.get("bankrupt_turns", 0)) == 0 and float(c["gold"]) > 0.0:
		return
	var worst := ""
	var wp := 1e9
	for aid in GS.armies_of(s, cid):
		var a: Dictionary = s["armies"][aid]
		if a.get("naval", false) or str(a["loc"]) == "":
			continue
		var pw := UnitUtil.army_strength_points(a)
		if pw < wp:
			wp = pw
			worst = aid
	if worst != "":
		MilitarySystem.disband_army(s, worst, true)
