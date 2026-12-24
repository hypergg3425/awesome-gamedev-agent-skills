class_name UnitCard
extends RefCounted
## Unit information for the recruit list and army cards: role, strengths, weaknesses and the years a unit is in service
## (all derived by UnitInfo from the real combat tables).

## Role, strengths (green) and weaknesses (red) of a unit as small labels.
static func add_lines(parent: Control, uid: String) -> void:
	parent.add_child(UI.label(UnitInfo.role_text(uid), "Tiny", -1, true))
	var st := UI.label("%s: %s" % [Loc.t("UNIT_STRENGTHS"), UnitInfo.strengths_text(uid)], "Tiny", -1, true)
	st.add_theme_color_override("font_color", UI.GOOD)
	parent.add_child(st)
	var wk := UI.label("%s: %s" % [Loc.t("UNIT_WEAKNESSES"), UnitInfo.weaknesses_text(uid)], "Tiny", -1, true)
	wk.add_theme_color_override("font_color", UI.BAD)
	parent.add_child(wk)
	var era := UnitInfo.era_text(uid)
	if era != "":
		parent.add_child(UI.label(era, "Tiny", -1, true))

## "Unit details" dialog of an army: every unit type in it with statistics and the lines above.
static func show_dialog(screen: CampaignScreen, uids: Array) -> void:
	var dlg := Dialogs.custom(screen.overlay_layer, Loc.t("UNIT_INFO"), 640.0)
	var box: VBoxContainer = dlg["box"]
	box.add_theme_constant_override("separation", 6)
	var sorted := uids.duplicate()
	sorted.sort()
	for uid in sorted:
		var u: Dictionary = Defs.units[uid]
		box.add_child(UI.label(Defs.unit_name(uid), "Value", -1, true))
		box.add_child(UI.label(Loc.tf("UNIT_STATS", {"f": u["fire"], "s": u["shock"], "d": u["defense"], "m": u["morale"], "mv": u["move"], "up": u["upkeep"]}), "Tiny", -1, true))
		add_lines(box, str(uid))
