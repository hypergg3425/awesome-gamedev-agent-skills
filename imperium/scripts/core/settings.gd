extends Node
## Persistent user settings (autoload "Settings"). Stored in user://settings.cfg.

signal changed(key: String)

const PATH := "user://settings.cfg"
const DEFAULTS := {
	"language": "",
	"music_volume": 0.7,
	"sfx_volume": 0.8,
	"muted": false,
	"map_labels": true,
	"animations": true,
	"text_scale": 1.0,
	"colorblind": false,
	"confirm_actions": true,
	"performance": "auto",
	"map_detail": "auto",
	"map_scope": "auto",
	"fps_cap": 0,
	"army_markers": true,
	"fog_mode": "standard",
	"ads_enabled": true,
	"ad_turn_counter": 0,
	"autosave": true,
	"difficulty": "normal",
	"tutorial_done": false,
	"debug_overlay": false,
	"sim_lod": "auto",
	"hints_on": true,
	"advisor_on": true,
	"hints_seen": [],
	"ui_detail": "auto",
	"ui_open": [],
	"region_size": "medium",
	"web_defaults_v": 0,
}
## Browser build defaults (applied once, see migrate_web): regional scope, no animations, simple UI. Fog stays STANDARD.
const WEB_DEFAULTS := {"map_scope": "regional", "animations": false, "ui_detail": "simple"}
## Revision of the browser defaults below: raising it re-applies them once to every saved browser profile.
const WEB_REV := 2

var values: Dictionary = {}

func _ready() -> void:
	values = DEFAULTS.duplicate()
	load_settings()
	if str(values["language"]) == "":
		var os_loc := OS.get_locale_language()
		values["language"] = "tr" if os_loc == "tr" else "en"
	if migrate_web(values, WebPerf.is_web()):
		save_settings()
	apply_runtime()

## One-time browser migration of `vals`: WEB_DEFAULTS are applied once (version stamp), and fog saved as OFF by old web builds goes back
## to STANDARD. Returns true when something changed. Pure (tested).
static func migrate_web(vals: Dictionary, web: bool) -> bool:
	if not web or int(vals.get("web_defaults_v", 0)) >= WEB_REV:
		return false
	for k in WEB_DEFAULTS:
		vals[k] = WEB_DEFAULTS[k]
	if str(vals.get("fog_mode", "")) == VisionSystem.OFF:
		vals["fog_mode"] = VisionSystem.STANDARD
	vals["web_defaults_v"] = WEB_REV
	return true

func get_value(key: String) -> Variant:
	return values.get(key, DEFAULTS.get(key))

func set_value(key: String, v: Variant, persist: bool = true) -> void:
	if values.get(key) == v:
		return
	values[key] = v
	if persist:
		save_settings()
	apply_runtime()
	changed.emit(key)

func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	if not cf.has_section_key("settings", "fog_mode") and cf.has_section_key("settings", "fog_of_war"):
		values["fog_mode"] = VisionSystem.mode_from_legacy(bool(cf.get_value("settings", "fog_of_war")))
	for k in DEFAULTS.keys():
		if cf.has_section_key("settings", k):
			var v: Variant = cf.get_value("settings", k)
			# type-validate against default to avoid corrupt files breaking the game
			if typeof(v) == typeof(DEFAULTS[k]) or (DEFAULTS[k] is float and v is int):
				values[k] = v

func save_settings() -> void:
	var cf := ConfigFile.new()
	for k in values.keys():
		cf.set_value("settings", k, values[k])
	cf.save(PATH)

func apply_runtime() -> void:
	var fm := str(values.get("fog_mode", VisionSystem.STANDARD))
	VisionSystem.mode = fm if fm in VisionSystem.MODES else VisionSystem.STANDARD
	Engine.max_fps = PerfProfile.fps_cap()
	# redraw only when something changed (the animated sea is the one thing that never settles, see PerfProfile)
	OS.low_processor_usage_mode = PerfProfile.idle_sleep_allowed()
	TranslationServer.set_locale(str(values.get("language", "en")))
