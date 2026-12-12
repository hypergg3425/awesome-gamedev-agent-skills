extends TestCase
## Workstream AE: interruption robustness. App pause / resume around autosaves, a process kill at every stage of the atomic write,
## and loading damaged saves (must fail with a reason, never crash, never touch the running game).

const SLOT := "t_ae_crash"

func _raw(slot: String, text: String, suffix: String = "") -> void:
	var f := FileAccess.open(Saves.slot_path(slot) + suffix, FileAccess.WRITE)
	f.store_string(text)
	f.close()

func _clean(slot: String) -> void:
	Saves.delete_slot(slot)
	for suffix in [".tmp", ".corrupt", ".bak"]:
		DirAccess.remove_absolute(Saves.slot_path(slot) + suffix)

func _wrap(state_json: String, meta: Dictionary = {}) -> String:
	return JSON.stringify({"format": "imperium-save", "version": Const.SAVE_VERSION, "meta": meta, "crc": state_json.hash(), "len": state_json.length(), "state_json": state_json})

func test_kill_at_every_stage_of_the_atomic_write() -> void:
	var s := new_state()
	Saves.save_slot(SLOT, s)
	var good := FileAccess.get_file_as_string(Saves.slot_path(SLOT))
	run_turns(s, 1)
	var doc := Saves.build_doc(Saves.export_state(s), Saves.meta_of(s))
	# stage 1: killed while the temp file is half written
	_raw(SLOT, doc.substr(0, doc.length() / 2), ".tmp")
	var l1: Dictionary = Saves.load_slot(SLOT)
	ok(l1["ok"] and int(l1["state"]["turn"]) == 0 and not l1.get("recovered", false), "half-written .tmp: previous save loads untouched")
	eq(FileAccess.get_file_as_string(Saves.slot_path(SLOT)), good, "main file unchanged")
	# stage 2: killed after the full temp file exists but before the rename
	_raw(SLOT, doc, ".tmp")
	var l2: Dictionary = Saves.load_slot(SLOT)
	ok(l2["ok"] and int(l2["state"]["turn"]) == 0, "complete .tmp that was never moved: old save still current")
	# stage 3: killed while the backup copy is half written (main still intact)
	_raw(SLOT, good.substr(0, 100), ".bak")
	var l3: Dictionary = Saves.load_slot(SLOT)
	ok(l3["ok"] and not l3.get("recovered", false), "half-written .bak does not affect loading the intact main file")
	# the next save repairs everything: new main, valid backup, no temp left
	ok(Saves.save_slot(SLOT, s)["ok"], "save after the crash")
	ok(not FileAccess.file_exists(Saves.slot_path(SLOT) + ".tmp"), "temp file gone")
	var bak: Variant = JSON.parse_string(FileAccess.get_file_as_string(Saves.slot_path(SLOT) + ".bak"))
	ok(bak is Dictionary and int((bak as Dictionary)["crc"]) == str((bak as Dictionary)["state_json"]).hash(), "backup is complete and verified")
	eq(int(Saves.load_slot(SLOT)["state"]["turn"]), 1, "new save current")
	_clean(SLOT)

func test_kill_between_the_two_autosave_slots() -> void:
	var s := new_state()
	Saves.autosave(s)
	run_turns(s, 2)
	# the process died after auto_N was replaced but before "last" was: both files are individually valid
	var idx := int(s["turn"]) % Saves.AUTOSLOTS + 1
	var doc := Saves.build_doc(Saves.export_state(s), Saves.meta_of(s))
	Saves.write_doc("auto_%d" % idx, doc)
	ok(Saves.load_slot("auto_%d" % idx)["ok"], "new autosave slot loads")
	var last: Dictionary = Saves.load_slot("last")
	ok(last["ok"] and int(last["state"]["turn"]) == 0, "'last' is still the previous complete save")
	for sl in ["last", "auto_1", "auto_2", "auto_3"]:
		Saves.delete_slot(sl)

func test_pause_during_async_autosave_then_resume() -> void:
	var keep_state: Dictionary = Game.state
	var keep_in: bool = Game.in_campaign
	var s := new_state()
	run_turns(s, 3)
	Game.state = s
	Game.active_player = s["player"]
	Game.in_campaign = true
	for slot in ["last", "auto_1", "auto_2", "auto_3"]:
		Saves.delete_slot(slot)
	for round in 3:
		Saves.autosave_async(s)             # background write in flight ...
		Game._notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)   # ... when the app is backgrounded (waits for it, then saves again)
		Game._notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
		run_turns(s, 1)
	Saves.flush()
	for slot in ["last", "auto_1", "auto_2", "auto_3"]:
		var l: Dictionary = Saves.load_slot(slot) if Saves.has_save(slot) else {"ok": true}
		ok(l["ok"] and not l.get("recovered", false), "%s is complete after pause/resume (no recovery needed)" % slot)
		ok(not FileAccess.file_exists(Saves.slot_path(slot) + ".tmp"), "%s: no temp file left" % slot)
		ok(not FileAccess.file_exists(Saves.slot_path(slot) + ".corrupt"), "%s: nothing flagged corrupt" % slot)
	var last2: Dictionary = Saves.load_slot("last")
	eq(int(last2["state"]["turn"]), int(s["turn"]) - 1, "'last' holds the state at the final pause")
	# the in-memory campaign is untouched by pausing
	ok(Game.in_campaign and Game.state == s, "campaign still running after resume")
	Game.state = keep_state
	Game.in_campaign = keep_in
	for slot in ["last", "auto_1", "auto_2", "auto_3"]:
		Saves.delete_slot(slot)

func test_back_to_back_async_autosaves_never_interleave() -> void:
	var s := new_state()
	for i in 6:
		s["turn"] = i
		Saves.autosave_async(s)
	Saves.flush()
	for sl in ["last", "auto_1", "auto_2", "auto_3"]:
		var l: Dictionary = Saves.load_slot(sl)
		ok(l["ok"] and not l.get("recovered", false), "%s valid after six overlapping requests" % sl)
	eq(int(Saves.load_slot("last")["state"]["turn"]), 5, "last = newest request")
	for sl in ["last", "auto_1", "auto_2", "auto_3"]:
		Saves.delete_slot(sl)

func test_damaged_state_bodies_fail_gracefully() -> void:
	# valid wrapper and checksum, but the game state inside is nonsense: must be refused with a reason, never crash
	var s := new_state()
	var good: Dictionary = Saves.export_state(s).duplicate(true)
	var bad: Dictionary = {
		"not_a_dict": "[1,2,3]",
		"empty_object": "{}",
		"number": "42",
		"countries_array": JSON.stringify(_with(good, "countries", [])),
		"countries_string": JSON.stringify(_with(good, "countries", "x")),
		"provinces_null": JSON.stringify(_with(good, "provinces", null)),
		"provinces_empty": JSON.stringify(_with(good, "provinces", {})),
		"armies_array": JSON.stringify(_with(good, "armies", [])),
		"player_unknown": JSON.stringify(_with(good, "player", "ZZZ")),
		"player_number": JSON.stringify(_with(good, "player", 7)),
		"turn_string": JSON.stringify(_with(good, "turn", "abc")),
		"relations_array": JSON.stringify(_with(good, "relations", [])),
		"market_null": JSON.stringify(_with(good, "market", null)),
		"events_number": JSON.stringify(_with(good, "events", 3)),
	}
	for k in bad:
		_raw(SLOT, _wrap(bad[k]))
		var l: Dictionary = Saves.load_slot(SLOT)
		ok(not l["ok"], "%s: refused" % k)
		ok(str(l.get("reason", "")).begins_with("SAVE_ERR"), "%s: reason key (%s)" % [k, str(l.get("reason", ""))])
		DirAccess.remove_absolute(Saves.slot_path(SLOT) + ".corrupt")
	_clean(SLOT)

func _with(d: Dictionary, key: String, value: Variant) -> Dictionary:
	var c := d.duplicate(false)
	c[key] = value
	return c

func test_random_byte_damage_never_crashes() -> void:
	var s := new_state()
	Saves.save_slot(SLOT, s)
	var good := FileAccess.get_file_as_string(Saves.slot_path(SLOT))
	DirAccess.remove_absolute(Saves.slot_path(SLOT) + ".bak")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var refused := 0
	for i in 12:
		var txt := good
		var pos := rng.randi_range(0, txt.length() - 40)
		match i % 3:
			0:
				txt = txt.substr(0, pos)
			1:
				txt = txt.substr(0, pos) + "\u0000ÿ}{\"" + txt.substr(pos + 5)
			2:
				txt = txt.substr(0, pos) + txt.substr(pos + 200)
		_raw(SLOT, txt)
		var l: Dictionary = Saves.load_slot(SLOT)
		if not l["ok"]:
			refused += 1
			ok(str(l.get("reason", "")).begins_with("SAVE_ERR"), "variant %d: error key" % i)
		DirAccess.remove_absolute(Saves.slot_path(SLOT) + ".corrupt")
	ok(refused >= 10, "damaged files are refused (%d of 12)" % refused)
	_clean(SLOT)

func test_game_load_of_a_broken_slot_keeps_the_running_game() -> void:
	var keep_state: Dictionary = Game.state
	var s := new_state()
	Game.state = s
	_raw(SLOT, "{ broken")
	var r: Dictionary = Game.load_game(SLOT)
	ok(not r["ok"], "load refused")
	ok(Game.state == s, "the running campaign is untouched by the failed load")
	eq(Loc.t(str(r["reason"])) != str(r["reason"]), true, "the reason has a translated message")
	for lang in ["en", "tr"]:
		Loc.set_language(lang)
		ok(NoteFmt.error_text(str(r["reason"])) != "", "%s error text" % lang)
	Loc.set_language("en")
	Game.state = keep_state
	_clean(SLOT)

func test_load_best_falls_back_to_an_autosave() -> void:
	var s := new_state()
	Saves.autosave(s)
	run_turns(s, 1)
	s["turn"] = 7
	Saves.autosave(s)
	_raw("last", "garbage")
	_raw("last", "garbage2", ".bak")
	var l: Dictionary = Saves.load_best("last")
	ok(l["ok"], "a damaged 'last' falls back to an autosave")
	ok(str(l.get("fell_back_to", "")).begins_with("auto_"), "reports the slot it used (%s)" % str(l.get("fell_back_to", "")))
	var miss: Dictionary = Saves.load_best("t_ae_missing_slot")
	ok(not miss["ok"] and miss["reason"] == "SAVE_ERR_MISSING", "a missing slot is a plain failure, no fallback")
	for sl in ["last", "auto_1", "auto_2", "auto_3"]:
		Saves.delete_slot(sl)
		DirAccess.remove_absolute(Saves.slot_path(sl) + ".corrupt")
