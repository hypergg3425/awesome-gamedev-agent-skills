extends TestCase
## A scenario must never start with a victory condition already satisfied for an AI power (found by tests/sim_balance:
## Qing won age_of_revolutions / industrial_era by default at turn 76 before the per-scenario thresholds were set).

func test_no_standard_victory_is_met_at_start() -> void:
	for sc in ["age_of_revolutions", "industrial_era", "early_modern", "modern_world"]:
		var def: Dictionary = Defs.all_scenarios()[sc]
		var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
		var agg := VictorySystem.aggregate(s)
		for cid in agg["alive"]:
			if not VictorySystem.major(s, cid):
				continue
			var pr := VictorySystem.progress(s, cid, agg)
			for t in ["economic", "technological"]:
				ok(not bool(pr[t]["done"]), "%s: %s already satisfies %s victory at start" % [sc, cid, t])

func test_era_thresholds_are_raised_for_late_scenarios() -> void:
	var aor: Dictionary = Defs.all_scenarios()["age_of_revolutions"]["victory"]
	ok(float(aor["tech_avg"]) > 3.8 and float(aor["econ_share"]) > 0.4, "age_of_revolutions thresholds")
	var ind: Dictionary = Defs.all_scenarios()["industrial_era"]["victory"]
	ok(float(ind["tech_avg"]) > 3.8, "industrial_era tech threshold")
