extends Node
func _ready() -> void:
	var def: Dictionary = Defs.all_scenarios()["medieval_europe"]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	s["players"] = []
	for i in 8:
		TurnManager.end_turn(s)
	GS.rebuild_caches(s)
	var t := Time.get_ticks_usec()
	var n := 0
	for cid in GS.alive_countries(s):
		if not VictorySystem.major(s, cid) or (GS.owned(s, cid).size() < 8):
			continue
		n += 1
		VictorySystem.progress(s, cid)
	print("Q progress x%d %d us" % [n, Time.get_ticks_usec() - t])
	t = Time.get_ticks_usec()
	for cid in GS.alive_countries(s):
		if not VictorySystem.major(s, cid) or (GS.owned(s, cid).size() < 8):
			continue
	print("Q bloc %d us" % [Time.get_ticks_usec() - t])
	t = Time.get_ticks_usec()
	for cid in GS.alive_countries(s):
		if not VictorySystem.major(s, cid) or (GS.owned(s, cid).size() < 8):
			continue
		TechSystem.avg_level(s["countries"][cid])
	print("Q avg_level %d us" % [Time.get_ticks_usec() - t])
	t = Time.get_ticks_usec()
	VictorySystem.process_turn(s)
	print("Q process_turn %d us" % [Time.get_ticks_usec() - t])
	t = Time.get_ticks_usec()
	VictorySystem.snapshot(s)
	print("Q snapshot %d us" % [Time.get_ticks_usec() - t])
	get_tree().quit()
