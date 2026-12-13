extends Node
## Prints a hash of the whole game state after N AI-only turns, to prove an optimisation did not change results.
## godot --headless --path . res://tests/golden.tscn -- <scenario> <turns> [seed]   (IMPERIUM_MAP_SET=extended for the big map)

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc := a[0] if a.size() > 0 else "world_conquest"
	var turns := int(a[1]) if a.size() > 1 else 30
	var def: Dictionary = Defs.all_scenarios()[sc]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", int(a[2]) if a.size() > 2 else 1)
	s["players"] = []
	if a.size() > 3 and a[3] != "off":
		s["sim_lod"] = a[3]   # on | auto | off (absent = off = the old behaviour)
	for i in turns:
		TurnManager.end_turn(s)
	var txt := JSON.stringify(Saves.export_state(s), "", false, true)
	print("GOLDEN %s %s turns=%d hash=%d lod=%s" % [sc, Defs.map_set, turns, txt.hash(), str(s.get("sim_lod", "off"))])
	get_tree().quit()
