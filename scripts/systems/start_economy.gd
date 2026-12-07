class_name StartEconomy
extends RefCounted
## Start-of-scenario affordability: a country must not open the game with building upkeep it cannot pay.
## The scenario loader auto-places buildings by development and tech, which for a small, poor state can cost more per turn
## than its whole tax base. Nothing is added here and nobody gets money: the costliest non-productive buildings are
## simply not yet built (the AI or the player builds them later when the treasury allows it).

## Buildings that pay for themselves or carry the state; they are never dropped.
const KEEP := ["farm", "market", "sawmill", "granary", "government_office", "tax_office", "port", "mine", "workshop", "road"]
## Dropped only when nothing else is left to drop.
const NEVER := ["government_office", "tax_office", "farm"]
## Last resort: a state whose budget is still negative opens with a slightly higher tax rate, up to this ceiling (a normal policy choice).
const MAX_START_TAX := 0.32
const TAX_STEP := 0.02
## And army funding is eased to this level (the same level AI treasuries use when short of gold).
const MIN_START_FUNDING := 0.8
## The share of income building upkeep may take at game start.
const MAX_UPKEEP_SHARE := 0.45

## Drops the costliest starting buildings of `cid` until the opening budget is not negative and building upkeep is at most
## MAX_UPKEEP_SHARE of income, then eases army funding and nudges the tax rate up if the budget is still negative. Returns the number of building levels removed.
static func afford(s: Dictionary, cid: String) -> int:
	var removed := 0
	for _i in 60:
		EconomySystem.invalidate_calc(s)
		var b := EconomySystem.budget(s, cid)
		var income := float(b["income"])
		if float(b["net"]) >= 0.0 and float(b["buildings"]) <= income * MAX_UPKEEP_SHARE:
			break
		var best_pid := ""
		var best_bid := ""
		var best_up := 0.0
		for pid in GS.owned(s, cid):
			var bl: Dictionary = s["provinces"][pid]["buildings"]
			for bid in bl:
				if bid in KEEP or int(bl[bid]) <= 0:
					continue
				var up := float(Defs.buildings[bid]["upkeep"])
				if up > best_up:
					best_up = up
					best_pid = pid
					best_bid = bid
		if best_pid == "":
			best_up = 0.0
			for pid in GS.owned(s, cid):
				var bl2: Dictionary = s["provinces"][pid]["buildings"]
				for bid in bl2:
					if bid in NEVER or int(bl2[bid]) <= 0:
						continue
					var up2 := float(Defs.buildings[bid]["upkeep"])
					if up2 > best_up:
						best_up = up2
						best_pid = pid
						best_bid = bid
		if best_pid == "":
			break
		var bl: Dictionary = s["provinces"][best_pid]["buildings"]
		bl[best_bid] = int(bl[best_bid]) - 1
		if int(bl[best_bid]) <= 0:
			bl.erase(best_bid)
		removed += 1
	var c: Dictionary = s["countries"][cid]
	if float(EconomySystem.budget(s, cid)["net"]) < 0.0:
		c["army_funding"] = minf(float(c["army_funding"]), MIN_START_FUNDING)
	for _j in 8:
		EconomySystem.invalidate_calc(s)
		if float(EconomySystem.budget(s, cid)["net"]) >= 0.0 or float(c["tax_rate"]) >= MAX_START_TAX:
			break
		c["tax_rate"] = minf(float(c["tax_rate"]) + TAX_STEP, MAX_START_TAX)
	EconomySystem.invalidate_calc(s)
	return removed
