class_name PanelsTech
extends RefCounted
## Technology sheet: an overview tab (research queue, recommendation, eras) and one tab per branch.
## A branch tab lists every line as a row of level chips (+ its two specialisations); tapping a chip opens the detail dialog.

const ERA_COUNT := 5

static func build(sheet: Sheet, screen: CampaignScreen) -> void:
	sheet.add_tab("overview", "TECH_TAB_OVERVIEW", func(b: VBoxContainer) -> void: _overview(b, screen, sheet), "technology")
	for br in Const.BRANCHES:
		var branch: String = br
		sheet.add_tab(branch, "BRANCH_" + branch.to_upper(), func(b: VBoxContainer) -> void: _branch(b, screen, sheet, branch), "t_" + branch)

# ---------------------------------------------------------------------------------------------- shared pieces
static func _points_card(b: VBoxContainer) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	var top := Sheet.card(b)
	Sheet.kv(top, Loc.t("TECH_POINTS"), "%s / %s" % [Util.dec(TechSystem.points(s, cid), 1), Loc.t("UI_TURN_SHORT")], Loc.t("TIP_RESEARCH"))

## One row per branch: what is being researched, progress and the time left; an idle branch is a button to its tab.
static func _queue_card(b: VBoxContainer, screen: CampaignScreen, sheet: Sheet) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	var c: Dictionary = Game.pc()
	var card := Sheet.card(b)
	var busy := 0
	for br in Const.BRANCHES:
		if str(c["research"]["current"].get(br, "")) != "":
			busy += 1
	Sheet.header(card, "%s  (%d/%d)" % [Loc.t("TECH_QUEUE"), busy, Const.BRANCHES.size()])
	for br in Const.BRANCHES:
		var branch: String = br
		var cur := str(c["research"]["current"].get(branch, ""))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var bl := UI.label(Loc.t("BRANCH_" + branch.to_upper()), "Small")
		bl.custom_minimum_size.x = 96.0
		row.add_child(bl)
		if cur == "":
			var ib := UI.button(Loc.t("TECH_IDLE"), func() -> void: sheet.select_tab(branch), "Tab")
			ib.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(ib)
		else:
			var need := TechSystem.cost_rp(s, cid, cur)
			var prog := float(c["research"]["progress"].get(cur, 0.0))
			var col := VBoxContainer.new()
			col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			col.add_theme_constant_override("separation", 1)
			var eta := TechInfo.eta_turns(s, cid, cur)
			col.add_child(UI.label("%s%s" % [Defs.tech_name(cur), ("  ·  " + Loc.tf("TECH_ETA", {"n": eta})) if eta > 0 else ""], "Tiny"))
			col.add_child(UI.progress(prog, need, UI.GOLD, "%d / %d" % [int(prog), int(need)]))
			row.add_child(col)
			var tid := cur
			var ob := UI.button(Loc.t("UI_DETAILS"), func() -> void: _tech_dialog(screen, sheet, tid), "Tab")
			row.add_child(ob)
		card.add_child(row)

static func _recommend_card(b: VBoxContainer, screen: CampaignScreen, sheet: Sheet, branch: String) -> void:
	var rec := TechInfo.recommend(Game.state, Game.active_player, branch)
	if rec.is_empty():
		return
	var tid: String = rec["tid"]
	var card := Sheet.card(b)
	card.add_child(UI.label(Loc.t("TECH_RECOMMEND"), "Small"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(UI.label(Defs.tech_name(tid), "Value", -1, true))
	var why := Loc.t("TECH_WHY_VALUE")
	if str(rec["why_kind"]) != "effect":
		why = Loc.tf("TECH_WHY_UNLOCK", {"name": TechInfo.unlock_name(str(rec["why_kind"]), str(rec["why_id"]))})
	col.add_child(UI.label(why + "  ·  " + _short_effects(Defs.techs[tid]["effects"], 2), "Tiny", -1, true))
	row.add_child(col)
	row.add_child(UI.button(Loc.t("UI_DETAILS"), func() -> void: _tech_dialog(screen, sheet, tid), "Primary"))
	card.add_child(row)

static func _short_effects(effects: Dictionary, n: int) -> String:
	var l := Fmt.effects_list(effects)
	return ", ".join(l.slice(0, n)) + (" …" if l.size() > n else "")

## Colour for an effect line: green when it helps, red when it hurts (a cheaper building cost is good, a cost increase is not).
static func effect_color(key: String, v: float) -> Color:
	return UI.GOOD if (v > 0.0) == TechInfo.positive_is_good(key) else UI.BAD

static func _era_name(era: int) -> String:
	return Loc.t("TECH_ERA_%d" % clampi(era, 1, ERA_COUNT))

# ---------------------------------------------------------------------------------------------- overview tab
static func _overview(b: VBoxContainer, screen: CampaignScreen, sheet: Sheet) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	var c: Dictionary = Game.pc()
	var year := TechEra.year_of(s)
	_points_card(b)
	_queue_card(b, screen, sheet)
	_recommend_card(b, screen, sheet, "")
	for era in range(1, ERA_COUNT + 1):
		var ids: Array = []
		var done := 0
		for tid in Defs.techs:
			var t: Dictionary = Defs.techs[tid]
			if int(t["era"]) != era or TechEra.is_archived(year, c, tid):
				continue
			ids.append(tid)
			if c["researched"].has(tid):
				done += 1
		if ids.is_empty():
			continue
		ids.sort_custom(func(x: String, y: String) -> bool:
			var ex: int = int(Defs.techs[x]["era_year"])
			var ey: int = int(Defs.techs[y]["era_year"])
			return x < y if ex == ey else ex < ey)
		var card := Sheet.card(b)
		var yrs := TechInfo.era_years(era)
		var head := HBoxContainer.new()
		var hl := UI.label(Loc.tf("TECH_ERA_ROW", {"n": Fmt.roman(era), "name": _era_name(era)}), "Sub")
		hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(hl)
		head.add_child(UI.label(Loc.tf("TECH_ERA_YEARS", {"a": yrs[0], "b": yrs[1]}) if yrs[0] != yrs[1] else Loc.tf("TECH_ERA_YEAR", {"a": yrs[0]}), "Tiny"))
		card.add_child(head)
		card.add_child(UI.progress(float(done), float(ids.size()), UI.GOLD, "%d / %d" % [done, ids.size()]))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 4)
		flow.add_theme_constant_override("v_separation", 4)
		for tid in ids:
			var st := TechInfo.state(s, cid, tid)
			if st in ["available", "active", "busy"]:
				flow.add_child(_name_button(screen, sheet, tid, st))
		if flow.get_child_count() > 0:
			card.add_child(flow)

static func _name_button(screen: CampaignScreen, sheet: Sheet, tid: String, st: String) -> Button:
	var btn := UI.button(Defs.tech_name(tid), func() -> void: _tech_dialog(screen, sheet, tid), "Primary" if st == "active" else "")
	btn.add_theme_font_size_override("font_size", UI.fs(14))
	btn.custom_minimum_size = Vector2(0, Layout.ctl_px())
	if st == "busy":
		btn.modulate = Color(1, 1, 1, 0.7)
	return btn

# ---------------------------------------------------------------------------------------------- branch tab
static func _branch(b: VBoxContainer, screen: CampaignScreen, sheet: Sheet, branch: String) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	var c: Dictionary = Game.pc()
	var top := Sheet.card(b)
	var rp := TechSystem.points(s, cid)
	Sheet.kv(top, Loc.t("TECH_POINTS"), "%s / %s" % [Util.dec(rp, 1), Loc.t("UI_TURN_SHORT")], Loc.t("TIP_RESEARCH"))
	var alloc := float(c["research"]["alloc"].get(branch, 1.0))
	var al := UI.label("%s: ×%s" % [Loc.t("TECH_FOCUS"), Util.dec(alloc, 1)], "Small")
	top.add_child(al)
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 3.0
	sl.step = 0.5
	sl.value = alloc
	sl.custom_minimum_size = Vector2(0, 34)
	sl.value_changed.connect(func(v: float) -> void: al.text = "%s: ×%s" % [Loc.t("TECH_FOCUS"), Util.dec(v, 1)])
	sl.drag_ended.connect(func(ch: bool) -> void:
		if ch:
			Game.cmd_set_research_alloc(branch, sl.value))
	top.add_child(sl)
	var cur := str(c["research"]["current"].get(branch, ""))
	if cur != "":
		var need := TechSystem.cost_rp(s, cid, cur)
		var prog := float(c["research"]["progress"].get(cur, 0.0))
		var cc := Sheet.card(b)
		var eta := TechInfo.eta_turns(s, cid, cur)
		cc.add_child(UI.label(Loc.tf("TECH_RESEARCHING", {"tech": Defs.tech_name(cur)}) + (("  ·  " + Loc.tf("TECH_ETA", {"n": eta})) if eta > 0 else ""), "Value", -1, true))
		cc.add_child(UI.progress(prog, need, UI.GOLD, "%d / %d" % [int(prog), int(need)]))
		var bh := HBoxContainer.new()
		bh.add_theme_constant_override("separation", 6)
		bh.add_child(UI.button(Loc.t("UI_DETAILS"), func() -> void: _tech_dialog(screen, sheet, cur), "Tab"))
		bh.add_child(UI.button(Loc.t("TECH_CANCEL"), func() -> void:
			Dialogs.confirm(screen.overlay_layer, Loc.t("TECH_CANCEL"), Loc.t("TECH_CANCEL_CONFIRM"), func() -> void: Game.cmd_cancel_research(branch), "", true)))
		cc.add_child(bh)
	else:
		_recommend_card(b, screen, sheet, branch)
	var lines: Array = []
	for lid in Defs.tech_lines:
		if Defs.tech_lines[lid]["branch"] == branch:
			lines.append(lid)
	lines.sort()
	for lid in lines:
		_line_card(b, screen, sheet, str(lid))

static func _line_card(b: VBoxContainer, screen: CampaignScreen, sheet: Sheet, lid: String) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	var c: Dictionary = Game.pc()
	var box := Sheet.card(b)
	var nxt := TechInfo.line_next(c, lid)
	var year := TechEra.year_of(s)
	var head := HBoxContainer.new()
	var hl := UI.label(Loc.tx(Defs.tech_lines[lid]["name"]), "Sub")
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hl)
	head.add_child(UI.label("%d/%d" % [TechSystem.level(c, lid), _line_max(lid)], "Tiny"))
	box.add_child(head)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var folded := 0
	for lv in range(1, TechInfo.LEVEL_MAX + 1):
		var tid := "%s_%d" % [lid, lv]
		if not Defs.techs.has(tid):
			continue
		if TechEra.is_archived(year, c, tid):
			folded += 1
			continue
		row.add_child(_chip(screen, sheet, tid, true))
	if folded > 0:
		box.add_child(UI.label(Loc.tf("TECH_ARCHIVED", {"n": folded}), "Tiny", -1, true))
	box.add_child(row)
	var specs := HFlowContainer.new()
	specs.add_theme_constant_override("h_separation", 6)
	specs.add_theme_constant_override("v_separation", 6)
	for sid in TechInfo.specs_of(lid):
		if not TechEra.is_archived(year, c, sid):
			specs.add_child(_chip(screen, sheet, sid, false))
	if specs.get_child_count() > 0:
		box.add_child(specs)
	if nxt == "":
		box.add_child(UI.label(Loc.t("TECH_LINE_DONE"), "Tiny"))
	else:
		box.add_child(UI.label(Loc.tf("TECH_NEXT_ROW", {"tech": Defs.tech_name(nxt), "fx": _short_effects(Defs.techs[nxt]["effects"], 2)}), "Tiny", -1, true))

static func _line_max(lid: String) -> int:
	var m := 0
	for lv in range(1, TechInfo.LEVEL_MAX + 1):
		if Defs.techs.has("%s_%d" % [lid, lv]):
			m = lv
	return m

## A level chip (roman numeral, mark) or, for a specialisation, a chip with the technology name.
static func _chip(screen: CampaignScreen, sheet: Sheet, tid: String, main: bool) -> Button:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	var t: Dictionary = Defs.techs[tid]
	var st := TechInfo.state(s, cid, tid)
	var mark := ""
	match st:
		"done": mark = ""
		"active":
			var need := TechSystem.cost_rp(s, cid, tid)
			mark = "%d%%" % int(100.0 * float(Game.pc()["research"]["progress"].get(tid, 0.0)) / maxf(need, 1.0))
		"locked_era": mark = "%d" % int(t["era_year"])
		"locked_prereq": mark = "–"
		_: mark = str(int(TechSystem.cost_rp(s, cid, tid)))
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0, Layout.ctl_px() + (16.0 if main else 8.0))
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not main:
		btn.custom_minimum_size.x = 150.0
	btn.theme_type_variation = "Primary" if st in ["done", "active"] else ("" if st in ["available", "busy"] else "Tab")
	btn.clip_text = true
	var top := Fmt.roman(int(t["level"])) if main else Defs.tech_name(tid)
	btn.text = "%s\n%s" % [top, mark] if mark != "" else top
	if st == "done":   # drawn check icon: the fonts have no check-mark glyph
		btn.icon = UI.icon("check")
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_BOTTOM
		btn.add_theme_constant_override("icon_max_width", 18)
	btn.add_theme_font_size_override("font_size", UI.fs(17 if main else 13))
	btn.tooltip_text = Defs.tech_name(tid) + "\n" + Fmt.effects_text(t["effects"])
	if st in ["locked_prereq", "locked_era"]:
		btn.modulate = Color(1, 1, 1, 0.55)
	elif st == "busy":
		btn.modulate = Color(1, 1, 1, 0.8)
	btn.pressed.connect(func() -> void:
		Audio.sfx("ui_click")
		_tech_dialog(screen, sheet, tid))
	return btn

# ---------------------------------------------------------------------------------------------- detail dialog
static func _tech_dialog(screen: CampaignScreen, sheet: Sheet, tid: String) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	var c: Dictionary = Game.pc()
	var t: Dictionary = Defs.techs[tid]
	var dlg := Dialogs.custom(screen.overlay_layer, Defs.tech_name(tid), 640.0)
	var box: VBoxContainer = dlg["box"]
	box.add_theme_constant_override("separation", 4)
	var st := TechInfo.state(s, cid, tid)
	var meta := Loc.tf("TECH_META", {"line": Loc.tx(t["line_name"]), "lv": Fmt.roman(int(t["level"])), "era": _era_name(int(t["era"])), "year": int(t["era_year"])})
	if TechInfo.is_spec(tid):
		meta += "  ·  " + Loc.t("TECH_SPEC")
	box.add_child(UI.label(meta, "Small", -1, true))
	if t.has("desc"):
		box.add_child(UI.label(Loc.tx(t["desc"]), "Tiny", -1, true))
	# exact effects, one chip each, coloured by whether they help
	var ef := HFlowContainer.new()
	ef.add_theme_constant_override("h_separation", 14)
	ef.add_theme_constant_override("v_separation", 0)
	for k in t["effects"]:
		if t["effects"][k] is float or t["effects"][k] is int:
			var l := UI.label(Fmt.mod_line(str(k), float(t["effects"][k])), "Small")
			l.add_theme_color_override("font_color", effect_color(str(k), float(t["effects"][k])))
			ef.add_child(l)
	box.add_child(ef)
	var need := TechSystem.cost_rp(s, cid, tid)
	var chk := TechSystem.can_research(s, cid, tid)
	if st in ["locked_prereq", "locked_era", "busy"]:
		var rl := UI.label(NoteFmt.error_text(chk["reason"], chk.get("params", {})), "Small", -1, true)
		rl.add_theme_color_override("font_color", UI.BAD)
		box.add_child(rl)
	# unlocks
	var un := TechInfo.unlocks(tid)
	var any := false
	for kind in TechInfo.UNLOCK_KINDS:
		var names: Array = []
		for id in un[kind]:
			names.append(TechInfo.unlock_name(kind, str(id)))
		if names.is_empty():
			continue
		any = true
		box.add_child(UI.label("%s: %s" % [Loc.t("TECH_UNLOCK_" + str(kind).to_upper()), ", ".join(names)], "Small", -1, true))
	if not any:
		box.add_child(UI.label(Loc.t("TECH_NO_UNLOCKS"), "Tiny", -1, true))
	# prerequisites: tap one to read it
	if not (t["prereq"] as Array).is_empty():
		box.add_child(UI.label(Loc.t("TECH_PREREQ"), "Tiny"))
		var pf := HFlowContainer.new()
		pf.add_theme_constant_override("h_separation", 4)
		for p in t["prereq"]:
			var pid: String = p
			var ok: bool = c["researched"].has(pid)
			var pb := UI.button(Defs.tech_name(pid), func() -> void:
				dlg["close"].call()
				_tech_dialog(screen, sheet, pid), "Tab")
			pb.icon = UI.icon("check" if ok else "cross")
			pb.add_theme_constant_override("icon_max_width", 16)
			pb.add_theme_font_size_override("font_size", UI.fs(14))
			pf.add_child(pb)
		box.add_child(pf)
	# next on the line
	var nx := TechInfo.next_in_line(tid)
	if nx != "":
		var nb := UI.button(Loc.tf("TECH_NEXT", {"tech": Defs.tech_name(nx)}), func() -> void:
			dlg["close"].call()
			_tech_dialog(screen, sheet, nx), "Tab")
		nb.add_theme_font_size_override("font_size", UI.fs(14))
		box.add_child(nb)
	elif not TechInfo.is_spec(tid):
		box.add_child(UI.label(Loc.t("TECH_LINE_END"), "Tiny"))
	# state, cost and time stay in the fixed footer beside the start button
	var foot: VBoxContainer = dlg["foot"]
	if st == "done":
		foot.add_child(UI.label(Loc.t("TECH_DONE"), "Good"))
	if st != "done":
		var eta2 := TechInfo.eta_turns(s, cid, tid)
		var fr := HBoxContainer.new()
		fr.add_theme_constant_override("separation", 8)
		fr.add_child(Fmt.cost_row({"gold": float(t["cost_gold"]) * (1.0 + float(c.get("inflation", 0.0)))}, {"gold": c["gold"]}))
		var tl_text := Loc.tf("TECH_COST_SHORT", {"rp": int(need), "n": eta2}) if eta2 > 0 else Loc.tf("TECH_COST_NOPTS", {"rp": int(need)})
		if st == "active":
			tl_text = "%s: %d / %d" % [Loc.t("TECH_STATE_ACTIVE"), int(c["research"]["progress"].get(tid, 0.0)), int(need)]
		var tl := UI.label(tl_text, "Tiny", -1, true)
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fr.add_child(tl)
		if st != "active":
			var bt := UI.button(Loc.t("TECH_START"), func() -> void:
				dlg["close"].call()
				var r := Game.cmd_research(tid)
				if r.get("ok", false):
					Audio.sfx("ui_confirm"), "Primary", "research")
			bt.disabled = st != "available"
			fr.add_child(bt)
		foot.add_child(fr)
