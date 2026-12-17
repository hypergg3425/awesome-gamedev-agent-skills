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
}

var values: Dictionary = {}

func _ready() -> void:
	values = DEFAULTS.duplicate()
	load_settings()
	if str(values["language"]) == "":
		var os_loc := OS.get_locale_language()
		values["language"] = "tr" if os_loc == "tr" else "en"
	apply_runtime()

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
