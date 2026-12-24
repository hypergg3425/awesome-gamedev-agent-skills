class_name UiDetail
extends RefCounted
## Interface detail level (Settings "ui_detail": simple / normal / full; "auto" = simple on touch devices, normal on desktop).
## Progressive disclosure: secondary content is built into a folded section that a "More" / "Info" button opens.
## The open/closed state of every fold is remembered in Settings "ui_open". Nothing is removed, only folded.
## Level meaning: a fold with `min_level` L is shown inline when level() >= L and folded otherwise.
##   SIMPLE (0) core numbers and actions only; NORMAL (1) + short explanations; FULL (2) everything inline (the pre-2.7 layout).

const SIMPLE := 0
const NORMAL := 1
const FULL := 2
const LEVELS := ["simple", "normal", "full"]
const KEYS := ["SET_DETAIL_SIMPLE", "SET_DETAIL_NORMAL", "SET_DETAIL_FULL"]   ## Loc keys of the three levels
const MAX_OPEN := 80   ## remembered fold states (oldest dropped)

static func level() -> int:
	var i := LEVELS.find(str(Settings.get_value("ui_detail")))
	if i >= 0:
		return i
	return SIMPLE if Layout.is_touch_device() or WebPerf.is_web() else NORMAL

static func is_open(key: String) -> bool:
	return key in (Settings.get_value("ui_open") as Array)

static func set_open(key: String, on: bool) -> void:
	var cur: Array = (Settings.get_value("ui_open") as Array).duplicate()
	cur.erase(key)
	if on:
		cur.append(key)
	while cur.size() > MAX_OPEN:
		cur.pop_front()
	Settings.set_value("ui_open", cur)

## One shared row of small toggle buttons per panel (Info, Show details ...) so several toggles cost one line of height, not one each.
static func _row(parent: Control) -> HBoxContainer:
	if parent.has_meta("ui_detail_row"):
		var r: Variant = parent.get_meta("ui_detail_row")
		if is_instance_valid(r) and (r as Node).get_parent() == parent:
			return r as HBoxContainer
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	parent.set_meta("ui_detail_row", row)
	return row

static func _toggle_button(text: String) -> Button:
	var btn := UI.button(text, Callable(), "Flat")
	btn.custom_minimum_size = Vector2(0, Layout.tab_px())
	btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return btn

## Builds `build(container)` inline when the level allows, else into a hidden container behind a toggle button
## (`open_key` / `close_key` are Loc keys of the button captions). `key` identifies the fold for the remembered state.
static func fold(parent: Control, key: String, min_level: int, build: Callable, open_key := "UI_MORE", close_key := "UI_LESS") -> void:
	if level() >= min_level:
		build.call(parent)
		return
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", parent.get_theme_constant("separation", "VBoxContainer"))
	build.call(box)
	var open := is_open(key)
	box.visible = open
	var btn := _toggle_button(Loc.t(close_key if open else open_key))
	btn.pressed.connect(func() -> void:
		Audio.sfx("ui_click")
		var on := not box.visible
		box.visible = on
		btn.text = Loc.t(close_key if on else open_key)
		set_open(key, on))
	_row(parent).add_child(btn)
	parent.add_child(box)

## Explanatory text: a paragraph (Loc key `loc_key`) shown inline from `min_level` on, otherwise behind an "Info" button.
static func note(parent: Control, loc_key: String, variation := "Small", min_level := NORMAL) -> void:
	fold(parent, "note:" + loc_key, min_level, func(p: Control) -> void: p.add_child(UI.label(Loc.t(loc_key), variation, -1, true)), "UI_NOTE", "UI_LESS")

## Splits long prose into a teaser (whole sentences up to about `max_chars`) and the rest; the rest is empty when the text is short.
static func split_text(text: String, max_chars: int) -> Array:
	if text.length() <= max_chars + 40:
		return [text, ""]
	var cut := -1
	var i := 0
	while i < text.length() and i < max_chars + 40:
		var ch := text[i]
		if (ch == "." or ch == "!" or ch == "?") and i + 1 < text.length() and text[i + 1] == " " and i + 1 >= max_chars * 0.5:
			cut = i + 1
			if i + 1 >= max_chars:
				break
		i += 1
	if cut < 0:
		return [text, ""]
	return [text.substr(0, cut).strip_edges(), text.substr(cut).strip_edges()]

## Prose with a "More" fold for everything after the first sentences when the level is Simple (full text inline otherwise).
static func prose(parent: Control, key: String, text: String, variation := "", max_chars := 170) -> void:
	var parts: Array = [text, ""] if level() >= NORMAL else split_text(text, max_chars)
	parent.add_child(UI.label(str(parts[0]), variation, -1, true))
	if str(parts[1]) != "":
		var rest: String = str(parts[1])
		fold(parent, key, FULL + 1, func(p: Control) -> void: p.add_child(UI.label(rest, variation, -1, true)))

## --- one toggle for a whole list of cards -----------------------------------------------------------------------------
## Lists of similar cards (goals, doctrines, classes) get ONE "Details" button for all of their secondary lines instead of a button per card.

## Adds the list's single toggle (Simple detail only; at Normal / Full the detail boxes are always shown).
static func group_toggle(parent: Control, group: String) -> void:
	if level() >= NORMAL:
		return
	var btn := _toggle_button(Loc.t("UI_DETAILS_SHOW" if not is_open("grp:" + group) else "UI_DETAILS_HIDE"))
	btn.pressed.connect(func() -> void:
		Audio.sfx("ui_click")
		var on := not is_open("grp:" + group)
		set_open("grp:" + group, on)
		btn.text = Loc.t("UI_DETAILS_HIDE" if on else "UI_DETAILS_SHOW")
		btn.get_tree().call_group("uid_" + group, "set_visible", on))
	_row(parent).add_child(btn)

## Container for one card's secondary lines; visible at Normal / Full, at Simple only while the list's toggle is on.
static func group_box(parent: Control, group: String) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.visible = level() >= NORMAL or is_open("grp:" + group)
	box.add_to_group("uid_" + group)
	parent.add_child(box)
	return box
