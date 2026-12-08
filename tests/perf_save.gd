extends Node
## Save/load cost breakdown. godot --headless --path . res://tests/perf_save.tscn -- <scenario> <turns>

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var def: Dictionary = Defs.all_scenarios()[a[0]]
	var s := ScenarioLoader.build(def, def["default_player"], "normal", 1)
	s["players"] = []
	for i in int(a[1]):
		TurnManager.end_turn(s)
	var t := Time.get_ticks_usec()
	var body := JSON.stringify(Saves.export_state(s), "", false, true)
	print("SAVEPERF stringify %.0f ms (%d KB)" % [(Time.get_ticks_usec() - t) / 1000.0, body.length() / 1024])
	t = Time.get_ticks_usec()
	var doc := JSON.stringify({"state_json": body, "crc": body.hash()})
	print("SAVEPERF wrap %.0f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	Saves.save_slot("perf_tmp", s)
	print("SAVEPERF save_slot %.0f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	Saves.autosave(s)
	print("SAVEPERF autosave (2 slots) %.0f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	Saves.autosave_async(s)
	print("SAVEPERF autosave_async main-thread cost %.0f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	Saves.flush()
	print("SAVEPERF ... worker finished after a further %.0f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	var r := Saves.load_slot("perf_tmp")
	print("SAVEPERF load_slot %.0f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	t = Time.get_ticks_usec()
	var jp := JSON.new()
	jp.parse(body)
	print("SAVEPERF parse only %.0f ms" % [(Time.get_ticks_usec() - t) / 1000.0])
	Saves.delete_slot("perf_tmp")
	Saves.delete_slot("last")
	for i in 3:
		Saves.delete_slot("auto_%d" % (i + 1))
	get_tree().quit()
