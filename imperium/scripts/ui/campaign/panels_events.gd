class_name PanelsEvents
extends RefCounted
## Notification log sheet.

static var log_group := "all"
static var log_q := ""

static func build(sheet: Sheet, screen: CampaignScreen) -> void:
	sheet.add_tab("log", "TAB_LOG", func(b: VBoxContainer) -> void: _log(b, screen))

static func _log(b: VBoxContainer, screen: CampaignScreen) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var pend := Game.pending_events()
	if not pend.is_empty():
		var box := Sheet.card(b)
		box.add_child(UI.label(Loc.tf("EVT_PENDING", {"n": pend.size()}), "Warn"))
		box.add_child(UI.button(Loc.t("EVT_OPEN"), func() -> void:
			screen.close_sheets()
			screen._show_pending_events(), "Primary", "events"))
	var search := LineEdit.new()
	search.name = "LogSearch"
	search.placeholder_text = Loc.t("LOG_SEARCH")
	search.clear_button_enabled = true
	search.text = log_q
	search.custom_minimum_size = Vector2(0, Layout.ctl_px() if Layout.is_touch_device() else 40.0)
	b.add_child(search)
	var chips := HFlowContainer.new()
	chips.name = "LogChips"
	chips.add_theme_constant_override("h_separation", 4)
	chips.add_theme_constant_override("v_separation", 4)
	b.add_child(chips)
	for g in LogFilter.GROUPS:
		var gid: String = g
		var chip := UI.button(Loc.t("LOG_FILTER_" + gid.to_upper()), func() -> void:
			log_group = gid
			screen.refresh_open_sheet(), "Primary" if gid == log_group else "Tab")
		chip.name = "LogChip_" + gid
		chips.add_child(chip)
	var list := VBoxContainer.new()
	list.name = "LogList"
	list.add_theme_constant_override("separation", 6)
	b.add_child(list)
	_fill(list, screen, not pend.is_empty())
	search.text_changed.connect(func(t: String) -> void:
		log_q = t
		UI.clear(list)
		_fill(list, screen, not pend.is_empty()))

static func _fill(list: VBoxContainer, screen: CampaignScreen, has_pending: bool) -> void:
	var s: Dictionary = Game.state
	var n := 0
	for note in LogFilter.query(s, Game.active_player, log_group, log_q):
		var d := GS.date_of(s, int(note["turn"]))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(UI.icon_rect(NoteFmt.category_icon(note["cat"]), 24, UI.GOLD))
		var dl := UI.label("%d" % int(d["year"]), "Tiny")
		dl.custom_minimum_size = Vector2(48, 0)
		row.add_child(dl)
		var tl := UI.label(NoteFmt.text(s, note), "Small", -1, true)
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(tl)
		if note.get("pid", "") != "":
			var pid: String = note["pid"]
			row.add_child(UI.icon_button("map", func() -> void:
				screen.mapview.focus_province(pid, 4.0)
				screen.select_province(pid), Loc.t("UI_FOCUS"), 38.0))
		list.add_child(row)
		n += 1
	if n == 0 and not has_pending:
		var any := log_group != "all" or log_q != ""
		list.add_child(UI.label(Loc.t("LOG_NO_MATCH" if any else "LOG_EMPTY"), "Small", -1, true))
