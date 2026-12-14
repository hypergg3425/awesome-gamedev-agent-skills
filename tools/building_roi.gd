extends Node
## Building payback tool (see docs/BUILDING_ECONOMY.md).
##   godot --headless --path . res://tools/building_roi.tscn -- [scenario|all] [buildings=market,bank,...] [samples=N] [level=1]
## For every building it measures, on N provinces spread over the population range of every country in the scenario, the change of the
## owner's whole-budget net gold per turn when level `level` (default 1) is added (the same budget the turn processor uses), the gold cost of that
## level in that province and the payback (cost / net). Era, tech, slot and prerequisite-building requirements are ignored on purpose, so the
## economics of every building can be checked in every scenario; terrain and coastal requirements are kept. `materials` shows the
## non-gold yield (food / materials per turn, valued at the base market price) of the production buildings, which the gold net does not count.
## `measure` is also used by tests/t_building_roi.gd.

const DEFAULT_BUILDINGS := ["market", "tax_office", "workshop", "port", "trading_center", "bank", "stock_exchange", "power_plant", "oil_refinery",
	"container_port", "financial_district", "tech_park", "nuclear_plant", "industrial_park", "renewable_park", "farm", "mine", "sawmill"]

## {net, cost, payback, mats} for raising `bid` in `pid` from level `lv - 1` to `lv` (whatever level it really has is restored afterwards),
## or {} when the terrain / coast forbids the building or `lv` exceeds its maximum level.
static func measure(s: Dictionary, pid: String, bid: String, lv: int = 1) -> Dictionary:
	var p: Dictionary = s["provinces"][pid]
	var cid: String = p["owner"]
	var req: Dictionary = Defs.buildings[bid]["requires"]
	if req.has("terrain") and Defs.provinces[pid]["terrain"] not in req["terrain"]:
		return {}
	if req.get("coastal", false) and not Defs.provinces[pid]["coastal"]:
		return {}
	if lv > int(Defs.buildings[bid]["max_level"]):
		return {}
	var real: Variant = p["buildings"].get(bid)
	_set_level(p, bid, lv - 1)
	EconomySystem.invalidate_calc(s)
	var b0 := EconomySystem.budget(s, cid)
	var pc0 := EconomySystem.province_calc(s, pid)
	var f0 := float(pc0["food_prod"])
	var m0: Dictionary = (pc0["mats"] as Dictionary).duplicate()
	_set_level(p, bid, lv)
	EconomySystem.invalidate_calc(s)
	var b1 := EconomySystem.budget(s, cid)
	var pc1 := EconomySystem.province_calc(s, pid)
	var mats := (float(pc1["food_prod"]) - f0) * EconomySystem.IMPORT_GOLD_PER_FOOD
	for k in m0:
		mats += (float(pc1["mats"][k]) - float(m0[k])) * float(EconomySystem.BASE_PRICE[k])
	_set_level(p, bid, 0 if real == null else int(real))
	EconomySystem.invalidate_calc(s)
	var cost := float(BuildingEconomy.scaled_cost(ConstructionSystem.cost_of(s, cid, bid, lv), bid, float(p["pop"])).get("gold", 0.0))
	var net := float(b1["net"]) - float(b0["net"])
	return {"net": net, "cost": cost, "payback": cost / net if net > 0.0001 else -1.0, "mats": mats}

static func _set_level(p: Dictionary, bid: String, lv: int) -> void:
	if lv <= 0:
		p["buildings"].erase(bid)
	else:
		p["buildings"][bid] = lv

## Provinces of all countries spread evenly over the population range: [pid, ...] of at most n entries.
static func sample(s: Dictionary, n: int) -> Array:
	var ids: Array = []
	for pid in s["provinces"]:
		var o: String = s["provinces"][pid]["owner"]
		if o != "" and o != "REB" and not s["provinces"][pid].get("outer", false) and bool(s["countries"].get(o, {}).get("alive", false)):
			ids.append(pid)
	ids.sort_custom(func(x, y): return float(s["provinces"][x]["pop"]) < float(s["provinces"][y]["pop"]))
	var out: Array = []
	for i in n:
		out.append(ids[mini(ids.size() - 1, int((float(i) + 0.5) / float(n) * float(ids.size())))])
	return out

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var scs: Array = []
	var blds: Array = DEFAULT_BUILDINGS
	var n := 24
	var level := 1
	for x in a:
		if str(x).begins_with("buildings="):
			blds = str(x).substr(10).split(",")
		elif str(x).begins_with("level="):
			level = int(str(x).substr(6))
		elif str(x).begins_with("samples="):
			n = int(str(x).substr(8))
		elif x == "all":
			scs = Defs.all_scenarios().keys()
		else:
			scs.append(x)
	if scs.is_empty():
		scs = ["world_conquest"]
	Defs.use_map_set(Defs.default_map_set)
	for sc in scs:
		var def: Dictionary = Defs.all_scenarios()[sc]
		var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
		TradeSystem.compute(s)
		print("ROI scenario=%s sampled provinces=%d level=%d" % [sc, n, level])
		var smp := sample(s, n)
		for bid in blds:
			var pbs: Array = []
			var nets: Array = []
			var mats: Array = []
			var neg := 0
			for pid in smp:
				var m := measure(s, pid, bid, level)
				if m.is_empty():
					continue
				nets.append(float(m["net"]))
				mats.append(float(m["mats"]))
				if float(m["payback"]) < 0.0:
					neg += 1
				else:
					pbs.append(float(m["payback"]))
			if nets.is_empty():
				print("  %-18s not buildable" % bid)
				continue
			pbs.sort()
			nets.sort()
			mats.sort()
			print("  %-18s n=%2d no_payback=%2d payback p10/med/p90 = %s / %s / %s  net/turn med=%+.2f  materials value/turn med=%+.2f" % [bid, nets.size(), neg,
				_at(pbs, 0.1), _at(pbs, 0.5), _at(pbs, 0.9), nets[nets.size() / 2], mats[mats.size() / 2]])
	get_tree().quit()

static func _at(a: Array, q: float) -> String:
	return "-" if a.is_empty() else "%.0f" % float(a[mini(a.size() - 1, int(q * float(a.size())))])
