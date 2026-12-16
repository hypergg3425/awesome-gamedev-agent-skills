extends Node
func _ready() -> void:
	var def: Dictionary = Defs.all_scenarios()["early_modern"]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 3)
	s["players"] = []
	for i in 150:
		TurnManager.end_turn(s)
	var rows: Array = []
	var fields := {}
	for k in s["relations"]:
		var r: Dictionary = s["relations"][k]
		rows.append([JSON.stringify(r).length(), k])
		for f in r:
			fields[f] = int(fields.get(f, 0)) + JSON.stringify(r[f]).length()
	rows.sort_custom(func(a, b): return a[0] > b[0])
	print("n rel ", rows.size(), " top ", rows.slice(0, 3))
	print(JSON.stringify(s["relations"][rows[0][1]]).left(1500))
	print("fields ", fields)
	var ev: Dictionary = s["events"]
	for k in ev:
		print("events.", k, " ", JSON.stringify(ev[k]).length())
	get_tree().quit()
