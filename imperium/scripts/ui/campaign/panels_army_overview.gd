class_name PanelsArmyOverview
extends RefCounted
## Military sheet tab "Overview": every own army and fleet in one scrollable list with filters (type, status, commander, text)
## and a strength sort. Tapping a row closes the sheet, focuses the map on the force and selects it (the same path as the map tap).
## Filter choices survive the sheet being rebuilt; only the list below the filter bar is rebuilt while typing.

static var filt: Dictionary = ArmyOverview.default_filter()

static func build(b: VBoxContainer, screen: CampaignScreen) -> void:
	var touch := Layout.is_touch_device()
	var search := LineEdit.new()
	search.name = "OverviewSearch"
	search.placeholder_text = Loc.t("OVW_SEARCH")
	search.clear_button_enabled = true
	search.text = str(filt["q"])
	search.custom_minimum_size = Vector2(0, Layout.ctl_px() if touch else 40.0)
	b.add_child(search)
	var bar := HFlowContainer.new()
	bar.name = "OverviewFilters"
	bar.add_theme_constant_override("h_separation", 4)
	bar.add_theme_constant_override("v_separation", 4)
	b.add_child(bar)
	var summary := UI.label("", "Tiny", -1, true)
	b.add_child(summary)
	var list := VBoxContainer.new()
	list.name = "OverviewList"
	list.add_theme_constant_override("separation", 3 if touch else 5)
	b.add_child(list)
	var rebuild := func() -> void: _fill(list, summary, screen)
	var cyc := func(field: String, options: Array, key_prefix: String, label_key: String) -> void:
		var bt := UI.button("%s: %s" % [Loc.t(label_key), Loc.t(key_prefix + str(filt[field]).to_upper())], func() -> void:
			filt[field] = ArmyOverview.cycle(options, str(filt[field]))
			screen.refresh_open_sheet(), "Tab")
		bt.name = "Filter_" + field
		bar.add_child(bt)
	cyc.call("kind", ArmyOverview.KINDS, "OVW_K_", "OVW_KIND")
	cyc.call("status", ArmyOverview.STATUSES, "OVW_ST_", "OVW_STATUS")
	cyc.call("cmd", ArmyOverview.COMMANDERS, "OVW_C_", "OVW_CMD")
	var sort_btn := UI.button(Loc.t("OVW_SORT_DESC" if bool(filt["desc"]) else "OVW_SORT_ASC"), func() -> void:
		filt["desc"] = not bool(filt["desc"])
		screen.refresh_open_sheet(), "Tab")
	sort_btn.name = "Filter_sort"
	bar.add_child(sort_btn)
	search.text_changed.connect(func(t: String) -> void:
		filt["q"] = t
		rebuild.call())
	rebuild.call()

static func _fill(list: VBoxContainer, summary: Label, screen: CampaignScreen) -> void:
	UI.clear(list)
	var s: Dictionary = Game.state
	var total := ArmyOverview.all_rows(s, Game.active_player).size()
	var rows := ArmyOverview.query(s, Game.active_player, filt)
	summary.text = Loc.tf("OVW_TOTAL", {"n": rows.size(), "m": total, "s": UI.fmt(ArmyOverview.total_strength(rows))})
	if rows.is_empty():
		list.add_child(UI.label(Loc.t("MIL_NO_ARMIES") if total == 0 else Loc.t("OVW_NONE"), "Small", -1, true))
		return
	for r in rows:
		list.add_child(_row(r, screen))

static func _row(r: Dictionary, screen: CampaignScreen) -> Button:
	var aid: String = r["id"]
	var l1 := "%s  -  %s" % [r["name"], UI.fmt(float(r["strength"]))]
	var l2 := "%s  |  %s" % [r["place"], Loc.t("OVW_ST_" + str(r["status"]).to_upper())]
	var who: String = Loc.t("MIL_NO_GENERAL") if not bool(r["has_cmd"]) else str(r["commander"])
	var l3 := Loc.tf("SEL_LINE", {"commander": who, "m": Util.pct_n(float(r["morale"])), "s": Util.pct_n(float(r["supply"]) * 100.0)})
	var bt := UI.button("%s\n%s\n%s" % [l1, l2, l3], func() -> void: focus_force(screen, aid), "", "unit_naval" if bool(r["naval"]) else "unit_infantry")
	bt.name = "Row_" + aid
	bt.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bt.clip_text = true
	bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bt.custom_minimum_size.y = Layout.ctl_px() * 2.0 if Layout.is_touch_device() else 76.0
	return bt

## Closes the sheet, centres the map on the force and selects it through the normal selection path (a force that is
## between lands only selects the land it left).
static func focus_force(screen: CampaignScreen, aid: String) -> void:
	var a: Dictionary = Game.state["armies"].get(aid, {})
	if a.is_empty():
		return
	var pid := ArmyOverview.focus_pid(a)
	screen.close_sheets()
	if pid == "":
		return
	screen.mapview.focus_province(pid, 4.0)
	screen.select_province(pid)
	if str(a["loc"]) != "":
		screen.select_army(aid)
