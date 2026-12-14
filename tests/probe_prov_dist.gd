extends Node
func _ready() -> void:
	Defs.use_map_set(Defs.default_map_set)
	for sc in ["world_conquest", "medieval_europe"]:
		var def: Dictionary = Defs.all_scenarios()[sc]
		var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
		TradeSystem.compute(s)
		var taxes: Array = []
		var tot_up := 0.0
		for pid in GS.owned(s, def["default_player"]):
			taxes.append(float(EconomySystem.province_calc(s, pid)["tax"]))
		taxes.sort()
		var b := EconomySystem.budget(s, def["default_player"])
		print("DIST %s n=%d tax p10=%.1f p25=%.1f med=%.1f p75=%.1f p90=%.1f | income=%.1f net=%.1f bldg_upkeep=%.1f" % [sc, taxes.size(), taxes[taxes.size()/10], taxes[taxes.size()/4], taxes[taxes.size()/2], taxes[taxes.size()*3/4], taxes[taxes.size()*9/10], b["income"], b["net"], b["buildings"]])
	get_tree().quit()
