class_name PanelsObjectives
extends RefCounted
## Objectives, victory progress, score and campaign statistics / timeline.

static func build(sheet: Sheet, screen: CampaignScreen) -> void:
	sheet.add_tab("objectives", "TAB_OBJECTIVES", func(b: VBoxContainer) -> void: _objectives(b, screen))
	sheet.add_tab("victory", "TAB_VICTORY", func(b: VBoxContainer) -> void: _victory(b, screen))
	sheet.add_tab("stats", "TAB_STATS", func(b: VBoxContainer) -> void: _stats(b, screen))
	sheet.add_tab("timeline", "TAB_TIMELINE", func(b: VBoxContainer) -> void: _timeline(b, screen))

static func _objectives(b: VBoxContainer, screen: CampaignScreen) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	b.add_child(UI.label(Loc.t("OBJ_YOUR_GOALS"), "Sub"))
	UiDetail.note(b, "OBJ_INTRO", "Small")
	GoalCards.add_list(b, s, cid)

static func _victory(b: VBoxContainer, screen: CampaignScreen) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	UiDetail.note(b, "VIC_INTRO", "Small")
	UiDetail.group_toggle(b, "vic")
	var pr := VictorySystem.progress(s, cid)
	for t in ["territory", "economic", "diplomatic", "technological"]:
		var d: Dictionary = pr[t]
		var box := Sheet.card(b)
		box.add_child(UI.label(Loc.t("VIC_" + t.to_upper()), "Sub"))
		UiDetail.group_box(box, "vic").add_child(UI.label(Loc.t("VICD_" + t.to_upper()), "Tiny", -1, true))
		var v := float(d["value"])
		var tg := float(d["target"])
		var txt := "%s / %s" % [Util.dec(v, 2) if t in ["technological"] else Fmt.pct(v), Util.dec(tg, 1) if t == "technological" else Fmt.pct(tg)]
		box.add_child(UI.progress(minf(v, tg), tg, UI.GOOD if d["done"] else UI.GOLD, txt))
		if int(d.get("hold", 0)) > 0:
			box.add_child(UI.label(Loc.tf("VIC_HOLD", {"n": int(d["hold"]), "need": VictorySystem.HOLD_TURNS}), "Tiny"))
	var sv := Sheet.card(b)
	sv.add_child(UI.label(Loc.t("VIC_SURVIVAL"), "Sub"))
	UiDetail.group_box(sv, "vic").add_child(UI.label(Loc.tf("VIC_SURVIVAL_D", {"turn": int(s["turn_limit"])}), "Tiny", -1, true))

static func _stats(b: VBoxContainer, screen: CampaignScreen) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	var c: Dictionary = Game.pc()
	var st: Dictionary = c["stats"]
	var sc := VictorySystem.score(s, cid)
	var top := Sheet.card(b)
	Sheet.kv(top, Loc.t("STAT_SCORE"), UI.fmt(float(sc["total"])), "", UI.GOLD_LIGHT)
	for k in sc["parts"]:
		Sheet.kv(top, Loc.t(k), UI.fmt(float(sc["parts"][k])))
	var box := Sheet.card(b)
	Sheet.header(box, Loc.t("STAT_CAMPAIGN"))
	var rows := [["STAT_CONQUERED", "provinces_conquered"], ["STAT_BATTLES", "battles"], ["STAT_VICTORIES", "battles_won"], ["STAT_CASUALTIES", "casualties_taken"],
		["STAT_INFLICTED", "casualties_inflicted"], ["STAT_WARS_WON", "wars_won"], ["STAT_ANNEXED", "countries_annexed"], ["STAT_ALLIANCES", "alliances"],
		["STAT_TOTAL_INCOME", "total_income"], ["STAT_BUILDINGS", "buildings_built"], ["STAT_TECHS", "techs"]]
	for r in rows:
		Sheet.kv(box, Loc.t(r[0]), UI.fmt(float(st.get(r[1], 0.0))))
	Sheet.kv(box, Loc.t("STAT_DURATION"), Loc.tf("STAT_YEARS", {"n": Util.dec(float(s["turn"]) * float(Const.MONTHS_PER_TURN) / 12.0, 1)}))

static func _timeline(b: VBoxContainer, screen: CampaignScreen) -> void:
	var s: Dictionary = Game.state
	var cid: String = Game.active_player
	var hist: Array = s["history"]
	var n := 0
	for i in range(hist.size() - 1, -1, -1):
		var h: Dictionary = hist[i]
		if h["cid"] != cid:
			continue
		var d := GS.date_of(s, int(h["turn"]))
		var row := HBoxContainer.new()
		var dl := UI.label("%d" % int(d["year"]), "Small")
		dl.custom_minimum_size = Vector2(60, 0)
		dl.add_theme_color_override("font_color", UI.GOLD)
		row.add_child(dl)
		var tl := UI.label(NoteFmt.history_text(s, h), "Small", -1, true)
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(tl)
		b.add_child(row)
		n += 1
		if n >= 80:
			break
	if n == 0:
		b.add_child(UI.label(Loc.t("TIMELINE_EMPTY"), "Small", -1, true))
