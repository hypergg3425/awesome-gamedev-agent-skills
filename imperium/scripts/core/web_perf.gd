class_name WebPerf
extends RefCounted
## Browser (HTML5 / GitHub Pages) build profile. One place answers "are we in a browser", "is it a phone browser" and what the web
## build trades away for speed: the Low performance tier, calmer player events (EventSystem.CALM_MTTH_MULT), autosave every
## PerfProfile.autosave_every() turns, Settings.WEB_DEFAULTS.
## Pure helpers take their inputs as arguments so the headless tests can exercise every branch.

## Test hooks.
static var override_web := false
static var override_touch := false

static func is_web() -> bool:
	return override_web or OS.has_feature("web")

## Camera zoom of the map on screen (set by MapView while it runs), shown in the `?perf` log.
static var map_zoom := 0.0

static var _touch := -1

## A browser on a phone / tablet: Android or iOS user agent, or a touch screen with a coarse pointer (cached).
static func is_touch_web() -> bool:
	if override_touch:
		return true
	if _touch < 0:
		_touch = 0
		if OS.has_feature("web"):
			_touch = 1 if (OS.has_feature("web_android") or OS.has_feature("web_ios") or _js_bool("('ontouchstart' in window) || (window.matchMedia && window.matchMedia('(pointer: coarse)').matches)")) else 0
	return _touch == 1

static func _js_bool(expr: String) -> bool:
	if not OS.has_feature("web"):
		return false
	return bool(JavaScriptBridge.eval("!!(%s)" % expr, true))

static func _js_string(expr: String) -> String:
	if not OS.has_feature("web"):
		return ""
	var v: Variant = JavaScriptBridge.eval(expr, true)
	return "" if v == null else str(v)

## Value of `key` in a URL query string ("?perf&hide=borders,fill"), "" when absent. Pure.
static func query_param(query: String, key: String) -> String:
	for part in query.trim_prefix("?").split("&", false):
		var kv := part.split("=", true, 1)
		if kv[0] == key:
			return kv[1].uri_decode() if kv.size() > 1 else ""
	return ""

## True when the URL carries `?perf`: the page then prints frame statistics and phase marks to the console.
static func _enabled() -> bool:
	return OS.has_feature("web") and _js_bool("new URLSearchParams(location.search).has('perf')")

## Layers named in `?hide=borders,coast,overlay,fill,land,ocean` (debug aid for measuring what each layer costs).
static func hidden_layers() -> PackedStringArray:
	if not _enabled():
		return PackedStringArray()
	return _js_string("new URLSearchParams(location.search).get('hide') || ''").split(",", false)

static func log_mark(label: String) -> void:
	if _enabled():
		print("[perf] %s t=%d" % [label, Time.get_ticks_msec()])

static func toggle_fullscreen() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.imperiumToggleFullscreen && window.imperiumToggleFullscreen()", true)

## Prints fps, draw calls and primitives every 3 s (only with `?perf`).
static func start_fps_log(host: Node) -> void:
	if not _enabled():
		return
	var t := Timer.new()
	t.wait_time = 3.0
	var last: Array = [Engine.get_frames_drawn(), Time.get_ticks_msec()]
	t.timeout.connect(func() -> void:
		var f := Engine.get_frames_drawn()
		var now := Time.get_ticks_msec()
		print("[perf] fps=%.1f" % (float(f - int(last[0])) * 1000.0 / maxf(1.0, float(now - int(last[1])))))
		print("[perf] draws=%d prims=%d objs=%d process_ms=%.1f zoom=%.2f" % [
			int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)),
			int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, map_zoom])
		last[0] = f
		last[1] = now)
	host.add_child(t)
	t.start()

## The automatic tier of a browser: Low (a single-threaded WASM build on a phone).
static func auto_tier() -> String:
	return PerfProfile.LOW

## Marks / unmarks the state for the calm event cadence; the state stores it so save / load keeps the pace.
static func apply_to_state(s: Dictionary) -> void:
	if is_web():
		s["events_calm"] = true
	else:
		s.erase("events_calm")

## The browser's window.devicePixelRatio (at least 0.5); 1.0 outside a browser.
static func device_pixel_ratio() -> float:
	if not OS.has_feature("web"):
		return 1.0
	return maxf(0.5, float(JavaScriptBridge.eval("window.devicePixelRatio", true)))

## Canvas pixels per CSS pixel chosen by web/shell.html (adaptive render-size cap); the device pixel ratio when the page
## has no such cap; 1.0 outside a browser. Layout reads it for dpi.
static func render_scale() -> float:
	if not OS.has_feature("web"):
		return 1.0
	var v: Variant = JavaScriptBridge.eval("window.__imperium ? window.__imperium.scale : null", true)
	return clampf(float(v) if v != null else device_pixel_ratio(), 0.25, 4.0)
