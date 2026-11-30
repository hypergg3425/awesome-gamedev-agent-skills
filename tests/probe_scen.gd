extends Node
## Scenario start-state probe (used to calibrate gameplay estimates):
## godot --headless --path . res://tests/probe_scen.tscn -- <scenario> [seed]
## Prints one `CAL <tag> <provinces> <income> <regiments> <manpower_max> <tech_avg>` line per country.

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc := a[0] if a.size() > 0 else "modern_world"
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", int(a[1]) if a.size() > 1 else 1)
	for cid in GS.alive_countries(s):
		var c: Dictionary = s["countries"][cid]
		print("CAL %s %d %.2f %.1f %.1f %.2f" % [cid, GS.owned(s, cid).size(), float(EconomySystem.budget(s, cid).get("income", 0.0)),
			UnitUtil.country_regiments(s, cid), EconomySystem.manpower_max(s, cid), TechSystem.avg_level(c)])
	get_tree().quit()
