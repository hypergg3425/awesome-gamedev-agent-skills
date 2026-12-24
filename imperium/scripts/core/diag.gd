extends Node
## Device diagnostics (autoload "Diag"): a persistent, rotating log in user://logs/ (engine errors and warnings, session header with device info,
## per-turn timings), the optional performance overlay (Settings "debug_overlay", off by default) and the "Export diagnostics" text file.
## Also watches frame times while the player pans the map and lowers the quality tier on weak phones (AutoQuality).

const LOG_DIR := "user://logs"
const LOG_NAME := "imperium.log"
const MAX_BYTES := 192 * 1024
const KEEP_FILES := 4
const KEEP_EXPORTS := 5
const FRAME_RING := 120
const MAX_TURNS := 30
const INTERACT_MS := 1500
const CLIPBOARD_CHARS := 6000

var log_dir := LOG_DIR
var logger := DiagLogger.new()
var turns: Array = []
var frames := PackedFloat32Array()
var last_export := ""
## Test hook: judge frame windows even on desktop.
var force_auto_quality := false

var _overlay: DebugOverlay
var _flush_in := 0.0
var _text_in := 0.0
var _last_input := -100000
var _window := PackedFloat32Array()
var _slow_windows := 0
var _ring_pos := 0

func _ready() -> void:
	OS.add_logger(logger)
	process_priority = 1000
	write_line("SESSION v%s %s" % [Const.VERSION, DiagReport.device_line()])
	write_line("QUALITY setting=%s tier=%s auto=%s" % [str(Settings.get_value("performance")), PerfProfile.tier(), PerfProfile.auto_tier()])
	Game.turn_ended.connect(record_turn)
	Settings.changed.connect(func(k: String) -> void:
		if k == "debug_overlay" or k == "performance":
			_apply_overlay())
	_apply_overlay()
	WebPerf.start_fps_log(self)

func log_path() -> String:
	return "%s/%s" % [log_dir, LOG_NAME]

## Appends one timestamped line to the log file.
func write_line(text: String) -> void:
	DiagFiles.append(log_path(), "%s %s\n" % [Time.get_datetime_string_from_system(false, true), text], MAX_BYTES, KEEP_FILES)

## Moves queued engine errors into the file.
func flush() -> void:
	var lines := logger.drain()
	if lines.is_empty():
		return
	var stamp := Time.get_datetime_string_from_system(false, true)
	var text := ""
	for l in lines:
		text += "%s %s\n" % [stamp, l]
	DiagFiles.append(log_path(), text, MAX_BYTES, KEEP_FILES)

func record_turn(summary: Dictionary) -> void:
	var step_ms: Dictionary = summary.get("step_ms", {})
	if step_ms.is_empty():
		return
	var rec := DiagReport.turn_record(int(summary.get("turn", 0)), step_ms)
	turns.append(rec)
	if turns.size() > MAX_TURNS:
		turns.pop_front()
	write_line("TURN %d total=%d ms slowest=%s %.0f ms" % [rec["turn"], rec["total_ms"], rec["slowest"], rec["slowest_ms"]])

func _needs_process() -> bool:
	return _overlay != null or force_auto_quality or (PerfProfile.is_mobile() and str(Settings.get_value("performance")) == PerfProfile.AUTO)

func _apply_overlay() -> void:
	var on := bool(Settings.get_value("debug_overlay"))
	if on and _overlay == null:
		_overlay = DebugOverlay.new()
		get_tree().root.add_child.call_deferred(_overlay)
	elif not on and _overlay != null:
		_overlay.queue_free()
		_overlay = null
	set_process(_needs_process())
	set_process_input(_needs_process())

func _input(event: InputEvent) -> void:
	if event is InputEventScreenDrag or event is InputEventScreenTouch or (event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask != 0):
		_last_input = Time.get_ticks_msec()

func _process(delta: float) -> void:
	var ms := delta * 1000.0
	if frames.size() < FRAME_RING:
		frames.append(ms)
	else:
		frames[_ring_pos] = ms
		_ring_pos = (_ring_pos + 1) % FRAME_RING
	_flush_in += delta
	_text_in += delta
	if _flush_in >= 2.0:
		_flush_in = 0.0
		flush()
	if _text_in >= 0.5:
		_text_in = 0.0
		if _overlay != null:
			_overlay.set_text(overlay_lines())
	if not Game.in_campaign or Game.turn_busy or Time.get_ticks_msec() - _last_input > INTERACT_MS:
		return
	_window.append(ms)
	if _window.size() >= AutoQuality.MIN_SAMPLES:
		_judge_window()

func _judge_window() -> void:
	var mode_auto := str(Settings.get_value("performance")) == PerfProfile.AUTO
	if mode_auto and (PerfProfile.is_mobile() or force_auto_quality):
		var j := AutoQuality.judge(_window, _slow_windows, PerfProfile.runtime_drop)
		_slow_windows = int(j["slow"])
		if bool(j["drop"]):
			PerfProfile.runtime_drop += 1
			write_line("AUTO-QUALITY avg frame %.1f ms: tier lowered to %s" % [AutoQuality.window_average(_window), PerfProfile.tier()])
			Settings.changed.emit("performance")
	_window = PackedFloat32Array()

## Text lines of the overlay (kept short: three lines so it covers little of the map).
func overlay_lines() -> PackedStringArray:
	var out := PackedStringArray()
	var worst := 0.0
	var sum := 0.0
	for f in frames:
		sum += f
		worst = maxf(worst, f)
	var avg := sum / maxf(float(frames.size()), 1.0)
	out.append(Loc.tf("OVL_FRAME", {"ms": "%.1f" % avg, "fps": int(Engine.get_frames_per_second()), "worst": "%.0f" % worst}) + "  " + Loc.tf("OVL_TIER", {"tier": PerfProfile.tier()}))
	if turns.is_empty():
		out.append(Loc.t("OVL_NO_TURN"))
	else:
		var t: Dictionary = turns[turns.size() - 1]
		out.append(Loc.tf("OVL_TURN", {"ms": int(t["total_ms"])}) + "  " + Loc.tf("OVL_SLOWEST", {"step": str(t["slowest"]).trim_prefix("_"), "ms": "%.0f" % float(t["slowest_ms"])}))
	out.append(Loc.tf("OVL_MEM", {"mem": "%.0f" % (OS.get_static_memory_usage() / 1048576.0),
		"tex": "%.0f" % (Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0), "obj": int(Performance.get_monitor(Performance.OBJECT_COUNT))}))
	return out

## Writes the shareable diagnostics file and returns its user:// path ("" on failure). Also copies the start of the text to the clipboard.
func export_diagnostics() -> String:
	flush()
	write_line("EXPORT diagnostics requested")
	var extra := {}
	if Game.in_campaign and not Game.state.is_empty():
		extra["game"] = "%s turn %d map=%s scope=%s" % [str(Game.state.get("scenario", "")), int(Game.state.get("turn", 0)), str(Game.state.get("map_set", "")), str(Game.state.get("scope", {}).get("mode", ""))]
	var text := DiagReport.build(turns, frames, DiagFiles.tail(log_path(), 200), extra)
	DirAccess.make_dir_recursive_absolute(log_dir)
	var path := "%s/diagnostics_%s.txt" % [log_dir, Time.get_datetime_string_from_system(false, true).replace(":", "").replace("-", "").replace("T", "_").replace(" ", "_")]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(text)
	f.close()
	DiagFiles.prune(log_dir, "diagnostics_", KEEP_EXPORTS)
	DisplayServer.clipboard_set(text.substr(0, CLIPBOARD_CHARS))
	last_export = path
	return path

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		flush()
		if what == NOTIFICATION_APPLICATION_PAUSED:
			write_line("LIFECYCLE app paused")
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		write_line("LIFECYCLE app resumed")
