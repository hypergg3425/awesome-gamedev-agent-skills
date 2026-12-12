extends TestCase
## Workstream AE: persistent diagnostics log (rotation, error capture), export file, overlay setting, automatic quality tiers.

const DIR := "user://logs_t_ae"

func _wipe() -> void:
	var da := DirAccess.open(DIR)
	if da != null:
		for f in da.get_files():
			DirAccess.remove_absolute("%s/%s" % [DIR, f])

func test_log_rotation_keeps_the_newest_files() -> void:
	_wipe()
	var path := DIR + "/r.log"
	for i in 60:
		DiagFiles.append(path, "line %03d %s\n" % [i, "x".repeat(40)], 600, 3)
	ok(FileAccess.file_exists(path), "live log exists")
	ok(FileAccess.file_exists(path + ".1") and FileAccess.file_exists(path + ".2"), "two rotated files")
	ok(not FileAccess.file_exists(path + ".3"), "no more than `keep` files")
	for p in [path, path + ".1", path + ".2"]:
		var f := FileAccess.open(p, FileAccess.READ)
		ok(f.get_length() <= 700, "%s stays near the size limit (%d)" % [p, f.get_length()])
	ok(FileAccess.get_file_as_string(path).contains("line 059"), "newest line is in the live file")
	ok(not FileAccess.get_file_as_string(path + ".2").contains("line 000"), "oldest lines were dropped")
	eq(DiagFiles.tail(path, 2).split("\n").size(), 2, "tail returns requested lines")
	_wipe()

func test_prune_keeps_newest_exports() -> void:
	_wipe()
	for i in 8:
		var f := FileAccess.open("%s/diagnostics_2026010%d.txt" % [DIR, i], FileAccess.WRITE)
		f.store_string("x")
		f.close()
	DiagFiles.prune(DIR, "diagnostics_", 5)
	var da := DirAccess.open(DIR)
	eq(da.get_files().size(), 5, "five newest kept")
	ok(not FileAccess.file_exists(DIR + "/diagnostics_20260100.txt"), "oldest removed")
	_wipe()

func test_engine_errors_and_warnings_reach_the_log_file() -> void:
	_wipe()
	var keep: String = Diag.log_dir
	Diag.log_dir = DIR
	Diag.logger.drain()
	push_warning("ae_test_warning_marker")
	push_error("ae_test_error_marker")
	Diag.flush()
	var txt := FileAccess.get_file_as_string(Diag.log_path())
	ok(txt.contains("ae_test_warning_marker") and txt.contains("WARNING"), "warning captured")
	ok(txt.contains("ae_test_error_marker") and txt.contains("ERROR"), "error captured")
	Diag.write_line("SESSION test")
	ok(FileAccess.get_file_as_string(Diag.log_path()).contains("SESSION test"), "lines can be appended")
	Diag.log_dir = keep
	_wipe()

func test_logger_queue_is_bounded() -> void:
	var lg := DiagLogger.new()
	for i in DiagLogger.MAX_PENDING + 50:
		lg.push("m%d" % i)
	var out := lg.drain()
	eq(out.size(), DiagLogger.MAX_PENDING + 1, "bounded plus one summary line")
	ok(out[out.size() - 1].contains("50 more"), "reports dropped count")
	eq(lg.drain().size(), 0, "drained")

func test_turn_timings_are_logged_and_exported() -> void:
	_wipe()
	var keep: String = Diag.log_dir
	Diag.log_dir = DIR
	Diag.turns.clear()
	var s := new_state()
	var run := TurnManager.begin_turn(s)
	while not run.advance(1.0e9):
		pass
	ok(run.summary.has("step_ms") and (run.summary["step_ms"] as Dictionary).size() > 10, "turn summary carries per-step ms")
	Diag.record_turn(run.summary)
	eq(Diag.turns.size(), 1, "turn recorded")
	var rec: Dictionary = Diag.turns[0]
	ok(int(rec["total_ms"]) > 0 and str(rec["slowest"]) != "", "total and slowest step known")
	ok(FileAccess.get_file_as_string(Diag.log_path()).contains("TURN "), "turn line in the log")
	var lines := Diag.overlay_lines()
	ok(lines.size() >= 3, "overlay shows frame+tier, turn+slowest step, memory")
	ok("\n".join(lines).contains(str(rec["slowest"]).trim_prefix("_")), "overlay names the slowest step")
	var path: String = Diag.export_diagnostics()
	ok(path != "" and FileAccess.file_exists(path), "export wrote a file")
	var txt := FileAccess.get_file_as_string(path)
	for needle in ["IMPERIUM diagnostics", "== device ==", "model:", "renderer:", "ram_mb:", "== quality ==", "== last turns ==", "turn %d:" % int(rec["turn"]), "== log"]:
		ok(txt.contains(needle), "export contains '%s'" % needle)
	ok(path.begins_with(DIR), "export lives in the logs directory")
	Diag.log_dir = keep
	Diag.turns.clear()
	_wipe()

func test_overlay_is_off_by_default_and_follows_the_setting() -> void:
	eq(bool(Settings.DEFAULTS["debug_overlay"]), false, "off by default")
	Settings.set_value("debug_overlay", false, false)
	ok(get_overlay_count() == 0, "no overlay node while off")
	Settings.set_value("debug_overlay", true, false)
	Settings.set_value("debug_overlay", false, false)

func get_overlay_count() -> int:
	return Engine.get_main_loop().root.find_children("DebugOverlay", "CanvasLayer", false, false).size()

func test_auto_tier_uses_cores_and_ram() -> void:
	eq(PerfProfile.auto_tier_for("Linux", 4, 8_000_000_000), PerfProfile.HIGH, "desktop is High")
	eq(PerfProfile.auto_tier_for("Android", 8, 8_000_000_000), PerfProfile.BALANCED, "strong phone is Balanced")
	eq(PerfProfile.auto_tier_for("Android", 4, 8_000_000_000), PerfProfile.LOW, "few cores is Low")
	eq(PerfProfile.auto_tier_for("Android", 8, 2_000_000_000), PerfProfile.LOW, "2 GB phone is Low even with 8 cores")
	eq(PerfProfile.auto_tier_for("Android", 8, -1), PerfProfile.BALANCED, "unknown RAM does not force Low")
	eq(PerfProfile.auto_tier_for("Web", 8, -1), PerfProfile.BALANCED, "web is Balanced")
	eq(PerfProfile.lowered(PerfProfile.HIGH, 1), PerfProfile.BALANCED, "one step down")
	eq(PerfProfile.lowered(PerfProfile.BALANCED, 5), PerfProfile.LOW, "never below Low")

func test_low_tier_reduces_map_and_ui_cost() -> void:
	var keep := str(Settings.get_value("performance"))
	var keep_anim := bool(Settings.get_value("animations"))
	Settings.set_value("animations", true, false)
	Settings.set_value("performance", "high", false)
	ok(PerfProfile.rivers_drawn() and PerfProfile.ui_animations(), "High draws rivers and animates the UI")
	Settings.set_value("performance", "low", false)
	ok(not PerfProfile.rivers_drawn(), "Low skips rivers")
	ok(not PerfProfile.ui_animations() and not Anim.enabled(), "Low turns UI tweens off")
	ok(not PerfProfile.border_aa() and PerfProfile.coast_bands() == 0 and PerfProfile.relief_marks_percent() == 0, "Low keeps its earlier reductions")
	Settings.set_value("performance", keep, false)
	Settings.set_value("animations", keep_anim, false)

func test_runtime_drop_lowers_auto_tier_only() -> void:
	var keep := str(Settings.get_value("performance"))
	Settings.set_value("performance", "auto", false)
	var base := PerfProfile.auto_tier()
	PerfProfile.runtime_drop = 1
	eq(PerfProfile.tier(), PerfProfile.lowered(base, 1), "auto tier drops one step")
	Settings.set_value("performance", "high", false)
	eq(PerfProfile.tier(), PerfProfile.HIGH, "an explicit choice is never overridden")
	PerfProfile.runtime_drop = 0
	Settings.set_value("performance", keep, false)

func test_auto_quality_judges_sustained_slow_windows() -> void:
	var slow := PackedFloat32Array()
	var fast := PackedFloat32Array()
	for i in 50:
		slow.append(60.0)
		fast.append(16.0)
	var j := AutoQuality.judge(slow, 0, 0)
	ok(not j["drop"] and j["slow"] == 1, "one slow window is not enough")
	j = AutoQuality.judge(slow, 2, 0)
	ok(j["drop"], "third slow window drops a tier")
	j = AutoQuality.judge(fast, 2, 0)
	ok(not j["drop"] and j["slow"] == 0, "a fast window resets the count")
	j = AutoQuality.judge(slow, 2, AutoQuality.MAX_DROP)
	ok(not j["drop"], "never beyond the maximum drop")
	var few := PackedFloat32Array([90.0, 90.0])
	ok(not AutoQuality.judge(few, 5, 0)["drop"], "too few samples: no decision")
	var spiky := fast.duplicate()
	spiky[3] = 2000.0
	near(AutoQuality.window_average(spiky), 16.0, 0.01, "stalls above 400 ms are ignored")

func test_runtime_judge_drops_tier_and_notifies_the_map() -> void:
	var keep := str(Settings.get_value("performance"))
	Settings.set_value("performance", "auto", false)
	PerfProfile.runtime_drop = 0
	var seen := [0]
	var cb := func(k: String) -> void:
		if k == "performance":
			seen[0] += 1
	Settings.changed.connect(cb)
	Diag.force_auto_quality = true
	for round in AutoQuality.SLOW_WINDOWS:
		Diag._window = PackedFloat32Array()
		for i in AutoQuality.MIN_SAMPLES:
			Diag._window.append(80.0)
		Diag._judge_window()
	Diag.force_auto_quality = false
	eq(PerfProfile.runtime_drop, 1, "tier dropped once")
	eq(seen[0], 1, "map was told to re-apply quality")
	Settings.changed.disconnect(cb)
	PerfProfile.runtime_drop = 0
	Diag._slow_windows = 0
	Settings.set_value("performance", keep, false)

func test_strings_exist_in_both_languages() -> void:
	for k in ["SET_DEVELOPER", "SET_DEV_OVERLAY", "SET_DEV_HINT", "SET_DEV_EXPORT", "DIAG_EXPORT_T", "DIAG_EXPORT_OK", "DIAG_EXPORT_FAIL", "OVL_FRAME", "OVL_TURN", "OVL_SLOWEST", "OVL_NO_TURN", "OVL_MEM", "OVL_TIER", "SAVE_FELL_BACK"]:
		for lang in ["en", "tr"]:
			Loc.set_language(lang)
			ok(Loc.t(k) != k and Loc.t(k) != "", "%s present in %s" % [k, lang])
	Loc.set_language("en")
