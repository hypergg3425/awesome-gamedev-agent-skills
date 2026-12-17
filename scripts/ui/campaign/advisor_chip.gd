class_name AdvisorChip
extends PanelContainer
## The persistent "what to do now" chip under the top bar: one line of advice from Advisor.suggest, tap to go there, a
## small X hides that tip for a few turns, and Settings can switch it off. The first time a kind of tip appears (and
## hints are on) the target button pulses once; Settings.hints_seen remembers which kinds were shown.

signal go_requested(sug: Dictionary)

var sug: Dictionary = {}
var suppressed := false   ## a sheet covers the area under the top bar
var _icon: TextureRect
var _title: Label
var _sub: Label
var _skip: Button
var _pulse: Tween

const ICONS := {"build": "economy", "save": "economy", "threat_recruit": "military", "threat_watch": "military", "low_gold": "gold",
	"unrest": "stability", "research": "technology", "end_turn": "check"}

func _init() -> void:
	theme_type_variation = "HudDrop"
	mouse_filter = Control.MOUSE_FILTER_PASS
	visible = false
	# the whole chip is one tap target: a flat button fills it, the texts sit on top and let touches through (only X catches its own)
	var tap := Button.new()
	tap.theme_type_variation = "Flat"
	tap.focus_mode = Control.FOCUS_NONE
	tap.pressed.connect(func() -> void:
		if not sug.is_empty():
			Audio.sfx("ui_click")
			go_requested.emit(sug))
	add_child(tap)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(h)
	_icon = UI.icon_rect("check", 24, UI.GOLD_LIGHT)
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_icon)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	_title = UI.label("", "Small", -1, true)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_title)
	_sub = UI.label("", "Tiny", -1, true)
	_sub.add_theme_color_override("font_color", UI.GOOD)
	_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_sub)
	_skip = UI.icon_button("close", func() -> void: _on_skip(), Loc.t("ADV_SKIP"), maxf(Layout.touch_px(), 44.0))
	_skip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_skip)

func _on_skip() -> void:
	if sug.is_empty():
		return
	Advisor.snooze(str(sug["key"]), int(Game.state["turn"]))
	set_suggestion({})
	update_from(Game.state, Game.active_player)

## Shows `s`'s current suggestion (or hides the chip when there is none or the advisor is off).
func update_from(s: Dictionary, me: String) -> void:
	set_suggestion(Advisor.suggest(s, me) if Advisor.enabled(s) else {})

func apply_visibility() -> void:
	visible = not sug.is_empty() and not suppressed

func set_suggestion(p_sug: Dictionary) -> void:
	var changed := str(p_sug.get("key", "")) != str(sug.get("key", ""))
	sug = p_sug
	apply_visibility()
	if sug.is_empty():
		return
	var texts := text_of(Game.state, Game.active_player, sug)
	_title.text = texts[0]
	_sub.text = texts[1]
	_sub.visible = texts[1] != "" and UiDetail.level() >= UiDetail.NORMAL   # Simple: the headline only (the return is in the tooltip and the Build list)
	reset_size.call_deferred()   # as tall as the new text (a Control never shrinks by itself)
	_icon.texture = UI.icon(str(ICONS.get(sug["id"], "info")))
	tooltip_text = "%s\n%s" % [texts[0], texts[1]] if texts[1] != "" else texts[0]
	if changed:
		_first_time_pulse()

## Province name without its parenthetical part ("Rajputana (Jaipur & Ajmer)" -> "Rajputana"): the chip is a one-glance line.
static func short_name(pid: String) -> String:
	return Defs.province_name(pid).get_slice(" (", 0)

## [headline, detail] of a suggestion; the detail of a building is the province's expected return (Fmt.building_roi_line).
static func text_of(s: Dictionary, me: String, sg: Dictionary) -> Array:
	var p: Dictionary = sg["params"]
	var id := str(sg["id"])
	var args := {}
	var sub := ""
	match id:
		"build", "save":
			args = {"b": Defs.building_name(str(p["bid"])), "p": short_name(str(p["pid"])), "gold": int(ceil(float(p["gold"])))}
			sub = Fmt.building_roi_line(s, me, str(p["pid"]), str(p["bid"]), float(p["cost"]))
		"threat_recruit", "threat_watch":
			args = {"p": short_name(str(p["pid"])), "at": short_name(str(p.get("at", p["pid"])))}
		"low_gold":
			args = {"net": UI.signed(float(p["net"]), 1)}
		"unrest":
			args = {"p": short_name(str(p["pid"])), "n": int(p["n"])}
		"research":
			args = {"branch": Loc.t("BRANCH_" + str(p["branch"]).to_upper())}
	return [Loc.tf("ADV_" + id.to_upper(), args), sub]

func _first_time_pulse() -> void:
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	var key := "ADV_" + str(sug["id"]).to_upper()
	var seen: Array = (Settings.get_value("hints_seen") as Array).duplicate()
	if not bool(Settings.get_value("hints_on")) or key in seen:
		return
	seen.append(key)
	Settings.set_value("hints_seen", seen)
	_pulse = Anim.pulse(self, 0.3, 0.9)
	if _pulse != null:
		get_tree().create_timer(3.0).timeout.connect(func() -> void:
			if _pulse != null and _pulse.is_valid():
				_pulse.kill()
			modulate = Color.WHITE)
