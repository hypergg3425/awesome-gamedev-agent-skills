extends Node
## Start-of-scenario economy probe. godot --headless --path . res://tests/probe_econ.tscn -- [scenario ...] [worst=N]
## Per scenario: share of countries in food deficit, with import bill >30% / >10% of income, with net income < 0 at turn 1.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var names: Array = []
	var worst := 0
	for x in a:
		if x.begins_with("worst="):
			worst = int(x.substr(6))
		else:
			names.append(x)
	if names.is_empty():
		names = Defs.all_scenarios().keys()
		names.sort()
	for sc in names:
		var r := measure(sc)
		print("ECON %-24s n=%3d deficit=%3.0f%% import>10%%=%3.0f%% import>30%%=%3.0f%% neg_net=%3.0f%% bad_food=%3.0f%%" % [sc, r["n"], 100.0 * r["deficit"], 100.0 * r["imp10"], 100.0 * r["imp30"], 100.0 * r["neg"], 100.0 * r["bad_food"]])
		for w in r["worst"].slice(0, worst):
			print("    ", w)
	get_tree().quit()

## Returns shares over alive countries at the scenario start (turn-1 budget, what a player sees).
static func measure(sc: String) -> Dictionary:
	Defs.use_map_set(Defs.default_map_set)
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	var n := 0
	var deficit := 0
	var imp10 := 0
	var imp30 := 0
	var neg := 0
	var bad := 0
	var worst: Array = []
	TradeSystem.compute(s)
	for cid in GS.alive_countries(s):
		var b := EconomySystem.budget(s, cid)
		n += 1
		var inc := maxf(float(b["income"]), 1.0)
		var fb := float(b["food_balance"])
		var imp := float(b["food_import"]) / inc
		if fb < 0.0:
			deficit += 1
		if imp > 0.10:
			imp10 += 1
		if imp > 0.30:
			imp30 += 1
		if float(b["net"]) < 0.0:
			neg += 1
		# "bad food" = a deficit not covered by the stock or by a small (<10% of income) import bill
		var covered := fb >= 0.0 or float(s["countries"][cid]["stock"]["food"]) + fb >= 0.0
		var cons := float(b["food_cons"]) + float(b["food_army"])
		var short := maxf(0.0, -(float(s["countries"][cid]["stock"]["food"]) + fb)) 
		if fb < 0.0 and not covered and (imp > 0.10 or short > 0.0 and float(b["food_import"]) <= 0.0):
			bad += 1
		worst.append("%s fb=%.0f cons=%.0f stock=%.0f imp=%.0f%% net=%.1f inc=%.1f army=%.1f admin=%.1f bld=%.1f prov=%d" % [cid, fb, cons, float(s["countries"][cid]["stock"]["food"]), 100.0 * imp, float(b["net"]), float(b["income"]), float(b["army"]), float(b["admin"]), float(b["buildings"]), int(b["provinces"])])
	worst.sort_custom(func(x, y): return x < y)
	return {"n": n, "deficit": float(deficit) / maxf(n, 1), "imp10": float(imp10) / maxf(n, 1), "imp30": float(imp30) / maxf(n, 1), "neg": float(neg) / maxf(n, 1), "bad_food": float(bad) / maxf(n, 1), "worst": worst}
