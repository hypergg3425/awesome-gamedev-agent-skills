extends TestCase
## Opening economy of every scenario (workstream U): food balance, food import bill and turn-1 net income. Thresholds are
## deliberately a little looser than the measured values (see docs/ECONOMY_START.md) so a small content change does not flap.

const MAX_BAD_FOOD := 0.15      # share of countries in an uncovered food deficit with an import bill above 10% of income
const MAX_IMPORT_30 := 0.06     # share whose import bill is above 30% of income
const MAX_NEG_NET := 0.20       # share with a negative net income at turn 1

func test_start_economy_all_scenarios() -> void:
	var probe: Variant = load("res://tests/probe_econ.gd")
	var ids: Array = Defs.all_scenarios().keys()
	ids.sort()
	eq(ids.size(), 12, "all 12 scenarios are measured")
	for sc in ids:
		var r: Dictionary = probe.measure(sc)
		ok(float(r["bad_food"]) <= MAX_BAD_FOOD, "%s: %.0f%% of countries start in a costly food deficit (max %.0f%%)" % [sc, 100.0 * float(r["bad_food"]), 100.0 * MAX_BAD_FOOD])
		ok(float(r["imp30"]) <= MAX_IMPORT_30, "%s: %.0f%% have an import bill >30%% of income (max %.0f%%)" % [sc, 100.0 * float(r["imp30"]), 100.0 * MAX_IMPORT_30])
		ok(float(r["neg"]) <= MAX_NEG_NET, "%s: %.0f%% start with negative net income (max %.0f%%)" % [sc, 100.0 * float(r["neg"]), 100.0 * MAX_NEG_NET])

func test_shortage_beyond_import_cap_is_hunger() -> void:
	var s := new_state("early_modern")
	TradeSystem.compute(s)
	var cid: String = s["player"]
	var c: Dictionary = s["countries"][cid]
	c["stock"]["food"] = 0.0
	c["import_food"] = true
	# wreck the harvest: nothing grows, so the shortage is the whole consumption
	for pid in GS.owned(s, cid):
		s["provinces"][pid]["devastation"] = 0.9
	EconomySystem.invalidate_calc(s)
	var b := EconomySystem.budget(s, cid)
	var need := float(b["food_cons"]) + float(b["food_army"])
	var shortage := -(float(b["food_balance"]))
	ok(shortage > 0.0, "devastated land runs a deficit")
	ok(float(b["food_import_qty"]) <= EconomySystem.IMPORT_CAP_SHARE * need + 0.001, "imports are capped at a share of consumption")
	ok(float(b["food_import_qty"]) < shortage, "the cap leaves part of the shortage unmet")
	EconomySystem.process_turn(s, cid)
	ok(float(c["food_ratio"]) < 1.0, "the unmet part is hunger (food_ratio %.2f)" % float(c["food_ratio"]))

func test_import_off_means_full_hunger_and_price_is_bounded() -> void:
	var s := new_state("early_modern")
	var cid: String = s["player"]
	s["market"]["food"]["price"] = 50.0
	var p := EconomySystem.import_unit_price(s)
	ok(p <= EconomySystem.IMPORT_GOLD_PER_FOOD * 3.0 * 1.5 + 0.0001, "a price spike is bounded (%.4f)" % p)
	var c: Dictionary = s["countries"][cid]
	c["import_food"] = false
	c["stock"]["food"] = 0.0
	for pid in GS.owned(s, cid):
		s["provinces"][pid]["devastation"] = 0.9
	EconomySystem.invalidate_calc(s)
	var b := EconomySystem.budget(s, cid)
	near(float(b["food_import"]), 0.0, 0.0001, "no import bill when importing is off")
	EconomySystem.process_turn(s, cid)
	ok(float(c["food_ratio"]) < 0.5, "importing off: the whole shortage hurts")

func test_food_text_shows_balance_and_runway() -> void:
	Loc.set_language("en")
	var surplus := UI.food_text(72.0, 5768.0)
	ok(surplus.begins_with("+") and not surplus.contains("mo"), "a surplus shows only the balance (%s)" % surplus)
	var deficit := UI.food_text(300.0, -100.0)
	ok(deficit.contains("9 mo"), "300 stock at -100/turn lasts 9 months (%s)" % deficit)
	ok(UI.food_text(10.0, -100.0).contains("1 mo"), "under a season of stock reads as under 1 month")
