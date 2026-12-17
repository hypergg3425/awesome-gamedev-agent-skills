class_name TargetPicker
extends RefCounted
## Grouped, searchable country picker for sheets. Plain buttons inside the sheet's own scroll area (no nested scroll that
## could swallow a touch), one finger-sized row per country, the chosen one drawn as "Primary". The caller owns the state
## dictionary {"q": search text, "all": bool} so the choice survives the sheet being rebuilt on every refresh.
## Entries: {id, label, group, ok}; groups render in GROUPS order, the last one collapsed behind a button unless searching.

const GROUPS := ["neigh", "rival", "ally", "other"]
const GROUP_KEYS := {"neigh": "ESP_GRP_NEIGH", "rival": "ESP_GRP_RIVAL", "ally": "ESP_GRP_ALLY", "other": "ESP_GRP_OTHER"}

static func build(parent: Control, entries: Array, selected: String, on_pick: Callable, st: Dictionary) -> void:
	var search := LineEdit.new()
	search.placeholder_text = Loc.t("ESP_SEARCH")
	search.clear_button_enabled = true
	search.text = str(st.get("q", ""))
	search.custom_minimum_size = Vector2(0, Layout.ctl_px() if Layout.is_touch_device() else 40.0)
	parent.add_child(search)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3 if Layout.is_touch_device() else 5)
	parent.add_child(box)
	_fill(box, entries, selected, on_pick, st)
	search.text_changed.connect(func(t: String) -> void:
		st["q"] = t
		UI.clear(box)
		_fill(box, entries, selected, on_pick, st))

static func _fill(box: VBoxContainer, entries: Array, selected: String, on_pick: Callable, st: Dictionary) -> void:
	var q := CountryList.fold(str(st.get("q", "")))
	var any := false
	for g in GROUPS:
		var rows: Array = []
		for e in entries:
			if str(e["group"]) == g and (q == "" or CountryList.fold(str(e["label"])).contains(q)):
				rows.append(e)
		if rows.is_empty():
			continue
		any = true
		var collapsed: bool = g == "other" and q == "" and not bool(st.get("all", false))
		if g == "other":
			var tg := UI.button(Loc.tf("ESP_HIDE_ALL" if not collapsed else "ESP_SHOW_ALL", {"n": rows.size()}), func() -> void:
				st["all"] = collapsed
				UI.clear(box)
				_fill(box, entries, selected, on_pick, st), "Tab")
			box.add_child(tg)
			if collapsed:
				continue
		else:
			box.add_child(UI.label("%s (%d)" % [Loc.t(GROUP_KEYS[g]), rows.size()], "Sub"))
		for e in rows:
			var id: String = e["id"]
			var b := UI.button(str(e["label"]), func() -> void: on_pick.call(id), "Primary" if id == selected else "")
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.clip_text = true
			if not bool(e["ok"]):
				b.modulate = Color(1, 1, 1, 0.6)
			box.add_child(b)
	if not any:
		box.add_child(UI.label(Loc.t("ESP_NO_MATCH"), "Small", -1, true))
