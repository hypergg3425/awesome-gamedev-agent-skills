class_name BuildingEconomy
extends RefCounted
## Money buildings: buildings with a `flat_gold` effect (market, tax office, workshop, port, trading center, bank, stock exchange and the
## modern economic ones). Province populations differ by a factor of ~150 between the smallest and the largest province and by ~30
## between eras, so a flat cost / upkeep / yield would be hopeless on small provinces and runaway on large ones. For these buildings the
## gold cost, the upkeep and the flat gold yield therefore all scale with the same province size factor; the multiplicative parts
## (tax_mult, prod_mult) keep scaling with the tax base on their own. Payback is then close to cost / (flat_gold - upkeep) everywhere.
## The AI uses exactly the same rules (it reads costs through ConstructionSystem.can_build).

## Province population (thousands of heads) at which the size factor is 1.
const SIZE_REF := 500.0
const SIZE_MIN := 0.2
const SIZE_MAX := 3.0

static func size_factor(pop: float) -> float:
	return clampf(sqrt(maxf(pop, 0.0) / SIZE_REF), SIZE_MIN, SIZE_MAX)

static func is_money(bid: String) -> bool:
	return Defs.buildings.get(bid, {}).get("effects", {}).has("flat_gold")

## Gold cost of a level of a money building in a province of the given population (other costs are unchanged).
static func scaled_cost(cost: Dictionary, bid: String, pop: float) -> Dictionary:
	if not is_money(bid) or not cost.has("gold"):
		return cost
	var out := cost.duplicate()
	out["gold"] = snappedf(float(cost["gold"]) * size_factor(pop), 0.1)
	return out

## Upkeep of `lv` levels of a building in a province of the given population.
static func upkeep_of(bid: String, lv: int, pop: float) -> float:
	var b: Dictionary = Defs.buildings[bid]
	var up := float(b["upkeep"]) * float(lv)
	if b["effects"].has("flat_gold"):
		up *= size_factor(pop)
	return up

## Gross flat gold per turn from the province's summed `flat_gold` modifier (before stability and devastation).
static func flat_income(pm: Dictionary, pop: float) -> float:
	var fg := float(pm.get("flat_gold", 0.0))
	return 0.0 if fg == 0.0 else fg * size_factor(pop)

## Expected effect of building the next level of `bid` in `pid`: {gold: net gold per turn, gross, upkeep, cost, payback}.
## payback is cost / net in turns (-1 when the building does not pay back). Province-level numbers (tax, production, flat gold, upkeep),
## scaled by the owner's tax factor and overextension like the budget does; trade routing is not included. The state is restored.
## `memo` (optional, owned by the caller) keeps the "before" figures of a province between several estimates of the same unchanged state.
static func estimate(s: Dictionary, cid: String, pid: String, bid: String, cost_gold: float, memo: Dictionary = {}) -> Dictionary:
	var p: Dictionary = s["provinces"][pid]
	var had: bool = p["buildings"].has(bid)
	var old := int(p["buildings"].get(bid, 0))
	var c: Dictionary = s["countries"][cid]
	var over := float(EconomySystem.admin_capacity(s, cid)["overextension"])
	var taxf := FactionsSystem.tax_factor(c)
	var before: Dictionary
	if memo.has(pid):
		before = memo[pid]
	else:
		before = _income(s, pid, over, taxf)
		memo[pid] = before
	var entry: Dictionary = Mods._entry(s, pid, p)   # the province's modifier entry for the real buildings: put back afterwards instead of being rebuilt
	p["buildings"][bid] = old + 1
	var after := _income(s, pid, over, taxf)
	if had:
		p["buildings"][bid] = old
	else:
		p["buildings"].erase(bid)
	(s["_c"]["pmods"] as Dictionary)[pid] = entry
	_drop_calc(s, pid)
	var net := float(after["net"]) - float(before["net"])
	return {"net": net, "gross": float(after["gross"]) - float(before["gross"]), "upkeep": float(after["upkeep"]) - float(before["upkeep"]), "cost": cost_gold,
		"payback": cost_gold / net if net > 0.0001 else -1.0}

static func _drop_calc(s: Dictionary, pid: String) -> void:
	(s["_c"].get("pcalc", {}) as Dictionary).erase(pid)

static func _income(s: Dictionary, pid: String, over: float, taxf: float) -> Dictionary:
	_drop_calc(s, pid)
	var pc := EconomySystem.province_calc(s, pid)
	var gross := ((float(pc["tax"]) - float(pc["flat_gold"])) * (1.0 - minf(0.45, over * 0.5)) + float(pc["flat_gold"])) * taxf + float(pc["production"])
	return {"gross": gross, "upkeep": float(pc["upkeep"]), "net": gross - float(pc["upkeep"])}
