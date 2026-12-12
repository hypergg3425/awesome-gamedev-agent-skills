class_name DiagReport
extends RefCounted
## Builds the plain-text diagnostics the owner can share: device, build, settings, quality tier, frame and turn timings, memory, log tail.

static func device_info() -> Dictionary:
	var mem := OS.get_memory_info()
	var ram := int(mem.get("physical", -1))
	return {
		"model": OS.get_model_name(),
		"os": "%s %s" % [OS.get_name(), OS.get_version()],
		"cpu": "%s (%d cores)" % [OS.get_processor_name(), OS.get_processor_count()],
		"ram_mb": ram / 1048576 if ram > 0 else -1,
		"renderer": "%s / %s" % [RenderingServer.get_current_rendering_method(), RenderingServer.get_current_rendering_driver_name()],
		"gpu": RenderingServer.get_video_adapter_name(),
		"screen": "%dx%d @ %d dpi" % [DisplayServer.screen_get_size().x, DisplayServer.screen_get_size().y, DisplayServer.screen_get_dpi()],
		"locale": OS.get_locale(),
		"build": "%s %s" % ["debug" if OS.is_debug_build() else "release", Engine.get_version_info()["string"]],
	}

static func device_line() -> String:
	var d := device_info()
	return "model=%s os=%s cpu=%s ram_mb=%d renderer=%s gpu=%s screen=%s build=%s" % [d["model"], d["os"], d["cpu"], int(d["ram_mb"]), d["renderer"], d["gpu"], d["screen"], d["build"]]

static func memory_line() -> String:
	return "static_mem_mb=%.1f texture_mem_mb=%.1f objects=%d nodes=%d" % [OS.get_static_memory_usage() / 1048576.0,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))]

## turns: [{turn, total_ms, slowest, slowest_ms}], frames: recent frame times (ms), extra: Dictionary of labelled lines.
static func build(turns: Array, frames: PackedFloat32Array, log_tail: String, extra: Dictionary = {}) -> String:
	var out: PackedStringArray = []
	out.append("IMPERIUM diagnostics")
	out.append("generated: %s" % Time.get_datetime_string_from_system(false, true))
	out.append("game version: %s (save format %d)" % [Const.VERSION, Const.SAVE_VERSION])
	out.append("")
	out.append("== device ==")
	var d := device_info()
	for k in d:
		out.append("%s: %s" % [k, d[k]])
	out.append("")
	out.append("== quality ==")
	out.append("setting: %s, effective tier: %s, auto tier: %s, runtime drop: %d" % [str(Settings.get_value("performance")), PerfProfile.tier(), PerfProfile.auto_tier(), PerfProfile.runtime_drop])
	out.append("fps cap: %d, map detail: %s, map scope: %s, animations: %s" % [PerfProfile.fps_cap(), str(Settings.get_value("map_detail")), str(Settings.get_value("map_scope")), str(Settings.get_value("animations"))])
	for k in extra:
		out.append("%s: %s" % [k, extra[k]])
	out.append("")
	out.append("== frames (last %d) ==" % frames.size())
	if frames.is_empty():
		out.append("no samples")
	else:
		var sorted := frames.duplicate()
		sorted.sort()
		var sum := 0.0
		for f in frames:
			sum += f
		out.append("avg %.1f ms, median %.1f ms, p95 %.1f ms, worst %.1f ms" % [sum / frames.size(), sorted[sorted.size() / 2], sorted[mini(sorted.size() - 1, int(sorted.size() * 0.95))], sorted[sorted.size() - 1]])
	out.append("")
	out.append("== memory ==")
	out.append(memory_line())
	out.append("")
	out.append("== last turns ==")
	if turns.is_empty():
		out.append("no turns played this session")
	for t in turns:
		out.append("turn %d: %d ms, slowest %s %.0f ms" % [int(t["turn"]), int(t["total_ms"]), str(t["slowest"]), float(t["slowest_ms"])])
	out.append("")
	out.append("== log (most recent lines) ==")
	out.append(log_tail if log_tail != "" else "(empty)")
	return "\n".join(out) + "\n"

## Summary of one finished turn from TurnRun.summary["step_ms"].
static func turn_record(turn: int, step_ms: Dictionary) -> Dictionary:
	var total := 0.0
	var slowest := ""
	var worst := 0.0
	for k in step_ms:
		var v := float(step_ms[k])
		total += v
		if v > worst:
			worst = v
			slowest = str(k)
	return {"turn": turn, "total_ms": int(round(total)), "slowest": slowest, "slowest_ms": worst}
