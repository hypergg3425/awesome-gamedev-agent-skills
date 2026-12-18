class_name PanelsOrgs
extends RefCounted
## "Organizations" tab of the diplomacy sheet: one compact list (icon, name, members, your status), a tap opens the detail with the
## rules and a join / leave button that shows why it is blocked. Also the one-line bloc badge for the country sheets.

const SIMPLE_LIST := 8   ## others listed at Simple detail before "Show all"
const ICONS := {"military_alliance": "alliance", "economic_union": "trade_agreement", "world_body": "diplomacy", "trade_bloc": "trade_agreement", "regional_league": "guarantee"}
const MEMBER_NAMES := 40

static var focus_org := ""
static var _sheet: Sheet
static var _screen: CampaignScreen

static func build(sheet: Sheet, screen: CampaignScreen) -> void:
	_sheet = sheet
	_screen = screen
	sheet.add_tab("orgs", "TAB_ORGS", func(b: VBoxContainer) -> void: _page(b))

static func _page(b: VBoxContainer) -> void:
	var s: Dictionary = Game.state
	if focus_org != "" and OrgSystem.entry(s, focus_org).is_empty():
		focus_org = ""
	if focus_org != "":
		_detail(b, focus_org)
		return
	var me: String = Game.active_player
	var rows: Array = []
	for id in OrgSystem.known_ids(s):
		var st := str(OrgSystem.entry(s, id)["st"])
		if st == "dissolved":
			continue
		var mine := OrgSystem.is_member(s, id, me)
		rows.append([0 if mine else (1 if st == "active" else 2), -OrgSystem.members(s, id).size(), id])
	rows.sort()
	if rows.is_empty():
		b.add_child(UI.label(Loc.t("ORG_NONE"), "Small", -1, true))
		return
	UiDetail.note(b, "ORG_INTRO", "Small")
	var shown_max := rows.size() if (UiDetail.level() >= UiDetail.NORMAL or UiDetail.is_open("orgs:all")) else SIMPLE_LIST
	var n := 0
	for it in rows:
		if n >= shown_max and it[0] != 0:
			continue
		n += 1
		_row(b, str(it[2]), int(it[0]))
	if rows.size() > n:
		b.add_child(UI.button(Loc.tf("UI_SHOW_ALL", {"n": rows.size()}), func() -> void:
			UiDetail.set_open("orgs:all", true)
			_sheet.refresh(), "Flat"))

static func _row(b: VBoxContainer, id: String, rank: int) -> void:
	var s: Dictionary = Game.state
	var e := OrgSystem.entry(s, id)
	var h := Button.new()
	h.name = "Org_" + id
	h.theme_type_variation = "Tab"
	h.custom_minimum_size = Vector2(0, Layout.ctl_px() + 8.0)
	h.focus_mode = Control.FOCUS_NONE
	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	hb.offset_left = 8
	hb.offset_right = -8
	hb.add_theme_constant_override("separation", 8)
	var ir := UI.icon_rect(str(ICONS.get(OrgData.type_of(id), "info")), 26, UI.GOOD if rank == 0 else Color("d8d0b8"))
	ir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(ir)
	var nm := UI.label(OrgData.name_of(id), "Value")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nm.add_theme_font_size_override("font_size", UI.fs(18 if nm.text.length() <= 22 else 15))
	hb.add_child(nm)
	var right := UI.label(Loc.t("ORG_MEMBER") if rank == 0 else (Loc.tf("ORG_FORMS", {"year": int(OrgData.def(id)["founded"])}) if rank == 2 else str(OrgSystem.members(s, id).size())), "Small")
	if rank == 0:
		right.add_theme_color_override("font_color", UI.GOOD)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hb.add_child(right)
	h.add_child(hb)
	h.pressed.connect(func() -> void:
		Audio.sfx("ui_click")
		focus_org = id
		_sheet.refresh())
	if bool(e.get("approx", false)):
		h.tooltip_text = Loc.t("ORG_APPROX")
	b.add_child(h)

static func _bonus_text(id: String) -> String:
	var parts: Array = []
	var b: Dictionary = OrgData.rules(id).get("bonus", {})
	for k in b:
		parts.append("%s%d%% %s" % ["+" if float(b[k]) >= 0.0 else "", int(round(float(b[k]) * 100.0)), Loc.t("ORG_B_" + str(k).to_upper())])
	return ", ".join(parts)

static func _detail(b: VBoxContainer, id: String) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var e := OrgSystem.entry(s, id)
	var d := OrgData.def(id)
	var rules := OrgData.rules(id)
	b.add_child(UI.button("‹ " + Loc.t("UI_BACK"), func() -> void:
		focus_org = ""
		_sheet.refresh(), "Flat", "back"))
	var top := Sheet.card(b)
	top.add_child(UI.label(OrgData.name_of(id), "Heading", -1, true))
	Sheet.kv(top, Loc.t("ORG_TYPE"), Loc.t("ORG_TYPE_" + OrgData.type_of(id).to_upper()))
	Sheet.kv(top, Loc.t("ORG_FOUNDED"), str(int(d["founded"])))
	var active := str(e["st"]) == "active"
	if active:
		Sheet.kv(top, Loc.t("ORG_MEMBERS"), str(OrgSystem.members(s, id).size()))
	var def_key := str(rules.get("defence", "none"))
	Sheet.kv(top, Loc.t("ORG_DEFENCE"), Loc.t("ORG_DEF_" + def_key.to_upper()))
	var bonus := _bonus_text(id)
	if bonus != "":
		Sheet.kv(top, Loc.t("ORG_BONUS"), bonus, "", UI.GOOD)
	var veto: Array = rules.get("veto", [])
	if not veto.is_empty():
		Sheet.kv(top, Loc.t("ORG_VETO"), ", ".join(veto.map(func(t: Variant) -> String: return GS.country_name(s, str(t)))))
	if bool(e.get("approx", false)):
		top.add_child(UI.label(Loc.t("ORG_APPROX"), "Tiny", -1, true))
	UiDetail.note(top, "ORG_NOTE_" + OrgData.type_of(id).to_upper())
	if active:
		UiDetail.fold(b, "orgs:members", UiDetail.FULL, func(p: Control) -> void:
			var names: Array = []
			for m in OrgSystem.members(s, id):
				if names.size() >= MEMBER_NAMES:
					break
				names.append(GS.country_name(s, str(m)))
			var more := OrgSystem.members(s, id).size() - names.size()
			p.add_child(UI.label(", ".join(names) + (" +%d" % more if more > 0 else ""), "Small", -1, true)), "ORG_SHOW_MEMBERS", "UI_LESS")
	var act := Sheet.card(b)
	if str(e["st"]) == "pending":
		act.add_child(UI.label(Loc.tf("ORG_FORMS", {"year": int(d["founded"])}), "Small", -1, true))
	elif OrgSystem.is_member(s, id, me):
		var cost := OrgSystem.leave_cost(id)
		var lb := UI.button(Loc.t("ORG_LEAVE"), func() -> void:
			Dialogs.confirm(_screen.overlay_layer, Loc.t("ORG_LEAVE"), Loc.tf("ORG_LEAVE_CONFIRM", {"org": OrgData.name_of(id), "prestige": cost["prestige"], "turns": cost["turns"]}), func() -> void:
				if Game.cmd_org_leave(id).get("ok", false):
					_screen.toast(Loc.tf("ORG_LEFT_TOAST", {"org": OrgData.name_of(id)}), "diplomacy")
					_sheet.refresh(), Loc.t("ORG_LEAVE"), true))
		lb.name = "OrgLeave"
		act.add_child(lb)
	else:
		var chk := OrgSystem.check_join(s, id, me)
		var jb := UI.button(Loc.t("ORG_JOIN"), func() -> void:
			if Game.cmd_org_join(id).get("ok", false):
				Audio.sfx("diplomacy_notify")
				_screen.toast(Loc.tf("ORG_JOINED_TOAST", {"org": OrgData.name_of(id)}), "diplomacy")
				_sheet.refresh(), "Primary", "alliance")
		jb.name = "OrgJoin"
		jb.disabled = not chk["ok"]
		act.add_child(jb)
		if not chk["ok"]:
			var p: Dictionary = (chk.get("params", {}) as Dictionary).duplicate()
			if p.has("country"):
				p["country"] = GS.country_name(s, str(p["country"]))
			if p.has("gov"):
				p["gov"] = Defs.gov_name(str(p["gov"]))
			act.add_child(UI.label(NoteFmt.error_text(str(chk["reason"]), p), "Warn", -1, true))

## One line "Blocs: NATO - EU - UN" for a country sheet (nothing when the country belongs to none).
static func badge(parent: Control, cid: String) -> void:
	var ids: Array = OrgSystem.orgs_of(Game.state, cid)
	if ids.is_empty():
		return
	var names: Array = []
	for id in ids:
		if names.size() >= 4:
			break
		names.append(OrgData.short_of(str(id)))
	var more := ids.size() - names.size()
	Sheet.kv(parent, Loc.t("ORG_BLOCS"), " · ".join(names) + (" +%d" % more if more > 0 else ""))
