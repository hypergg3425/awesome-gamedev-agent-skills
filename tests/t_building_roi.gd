extends TestCase
## Money buildings (flat_gold) must be a sound investment on small and large provinces in every era (docs/BUILDING_ECONOMY.md).
## Uses the measurement of tools/building_roi.gd: change of the owner's whole-budget net gold per turn when the first level is added.

const Roi := preload("res://tools/building_roi.gd")
const BASIC := ["market", "tax_office", "workshop", "port"]
const ADVANCED := ["trading_center", "bank", "stock_exchange", "power_plant", "oil_refinery", "container_port", "financial_district", "tech_park",
	"nuclear_plant", "industrial_park", "renewable_park"]
const SCENARIOS := ["medieval_europe", "early_modern", "world_conquest", "modern_world"]
## No payback faster than this anywhere (no runaway), median payback bounds per class.
const MIN_PAYBACK := 8.0
const BASIC_MAX_MEDIAN := 40.0
const ADVANCED_MAX_MEDIAN := 55.0

func test_money_buildings_are_defined_consistently() -> void:
	for bid in BASIC + ADVANCED + ["trading_center"]:
		ok(BuildingEconomy.is_money(bid), "%s has flat_gold" % bid)
		var b: Dictionary = Defs.buildings[bid]
		ok(float(b["effects"]["flat_gold"]) > float(b["upkeep"]), "%s yields more flat gold than its upkeep" % bid)
	for bid in ["farm", "mine", "sawmill", "fort", "road"]:
		ok(not BuildingEconomy.is_money(bid), "%s is not a money building" % bid)
	near(BuildingEconomy.size_factor(500.0), 1.0, 0.0001, "size factor 1 at the reference population")
	ok(BuildingEconomy.size_factor(1.0) == BuildingEconomy.SIZE_MIN and BuildingEconomy.size_factor(1e9) == BuildingEconomy.SIZE_MAX, "size factor is clamped")

func test_payback_bounds_in_every_scenario() -> void:
	for sc in SCENARIOS:
		var s := new_state(sc)
		TradeSystem.compute(s)
		var smp := Roi.sample(s, 12)
		for bid in BASIC + ADVANCED:
			var pbs: Array = []
			for pid in smp:
				var m: Dictionary = Roi.measure(s, pid, bid)
				if m.is_empty():
					continue
				ok(float(m["net"]) > 0.0, "%s/%s on %s (pop %.0f) earns a net gain (%.3f)" % [sc, bid, pid, float(s["provinces"][pid]["pop"]), float(m["net"])])
				if float(m["payback"]) > 0.0:
					pbs.append(float(m["payback"]))
					ok(float(m["payback"]) >= MIN_PAYBACK, "%s/%s on %s pays back in %.1f turns: not a runaway" % [sc, bid, pid, float(m["payback"])])
			if pbs.is_empty():
				continue
			pbs.sort()
			var med: float = pbs[pbs.size() / 2]
			ok(med <= (BASIC_MAX_MEDIAN if bid in BASIC else ADVANCED_MAX_MEDIAN), "%s/%s median payback %.1f turns" % [sc, bid, med])

func test_estimate_matches_the_budget_and_restores_state() -> void:
	var s := new_state("world_conquest")
	TradeSystem.compute(s)
	for pid in Roi.sample(s, 8):
		var p: Dictionary = s["provinces"][pid]
		p["buildings"].erase("market")
		var before := JSON.stringify(p["buildings"])
		var m: Dictionary = Roi.measure(s, pid, "market")
		eq(JSON.stringify(p["buildings"]), before, "measure leaves the buildings untouched")
		var e := BuildingEconomy.estimate(s, p["owner"], pid, "market", float(m["cost"]))
		eq(JSON.stringify(p["buildings"]), before, "estimate leaves the buildings untouched")
		near(float(e["net"]), float(m["net"]), maxf(0.02, absf(float(m["net"])) * 0.02), "estimate agrees with the budget delta on %s" % pid)

func test_ui_shows_the_expected_return() -> void:
	var s := new_state("world_conquest")
	var cid: String = str(scenario("world_conquest")["default_player"])
	var pid: String = GS.owned(s, cid)[0]
	s["provinces"][pid]["buildings"].erase("market")
	var chk := ConstructionSystem.can_build(s, cid, pid, "market", false)
	if not chk["ok"] and chk["reason"] != "ERR_NO_GOLD":
		return
	var line := Fmt.building_roi_line(s, cid, pid, "market", float(ConstructionSystem.cost_of(s, cid, "market", 1)["gold"]))
	ok(line != "" and line.contains("~") and line.contains("/"), "market shows its payback line (%s)" % line)
	eq(Fmt.building_roi_line(s, cid, pid, "fort", 100.0), "", "no return line for a building that does not earn gold")
	ok(Loc.has_key("MOD_FLAT_GOLD") and Loc.has_key("UI_ROI") and Loc.has_key("UI_ROI_NONE"), "strings exist")

func test_cost_and_upkeep_scale_with_province_size() -> void:
	var small := BuildingEconomy.scaled_cost({"gold": 100.0, "wood": 5.0}, "market", 50.0)
	var large := BuildingEconomy.scaled_cost({"gold": 100.0, "wood": 5.0}, "market", 4000.0)
	ok(float(small["gold"]) < 100.0 and float(large["gold"]) > 100.0, "gold cost follows province size")
	eq(float(small["wood"]), 5.0, "material costs are unchanged")
	eq(float(BuildingEconomy.scaled_cost({"gold": 100.0}, "fort", 4000.0)["gold"]), 100.0, "other buildings are unscaled")
	ok(BuildingEconomy.upkeep_of("market", 1, 50.0) < BuildingEconomy.upkeep_of("market", 1, 4000.0), "money building upkeep follows province size")
	near(BuildingEconomy.upkeep_of("road", 1, 50.0), BuildingEconomy.upkeep_of("road", 1, 4000.0), 0.0001, "other upkeep is flat")
