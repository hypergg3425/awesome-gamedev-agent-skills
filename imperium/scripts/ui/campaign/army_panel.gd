class_name ArmyPanel
extends PanelContainer
## Compact panel for the selected own army / fleet: name, strength, commander, morale, supply, orders, location and only the
## actions that are valid for it (stop orders, split, merge, inspect, disband with confirmation). It reuses the existing
## commands (`Game.cmd_*`); moving is done by tapping the target land (the move bar confirms). Rebuilt on every refresh.

var screen: CampaignScreen
var shown_army := ""
var _signature := ""

func _init(p_screen: CampaignScreen = null) -> void:
	screen = p_screen
	theme_type_variation = "Toast"
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	name = "ArmyPanel"

## Signature of everything the panel shows, so an unchanged selection does not rebuild (and never eats a touch mid-press).
static func signature(s: Dictionary, aid: String, group: Array) -> String:
	var a: Dictionary = s["armies"].get(aid, {})
	if a.is_empty():
		return ""
	return "%s|%s|%s|%d|%d|%s|%s|%s" % [aid, a["loc"], UnitUtil.army_size(a), int(float(a["morale"])), int(float(a.get("supply", 1.0)) * 100.0),
		str((a["path"] as Array).size()), str(a["general"] != null), str(group)]

## Actions valid for the army right now (ids, in display order). Pure: used by the panel and the tests.
static func valid_actions(s: Dictionary, viewer: String, aid: String) -> Array:
	var out: Array = []
	if not SelectionState.selectable(s, viewer, aid):
		return out
	var a: Dictionary = s["armies"][aid]
	if not (a["path"] as Array).is_empty() or a["transit"] != null:
		out.append("stop")
	if UnitUtil.army_size(a) >= 2.0 and not bool(a.get("naval", false)):
		out.append("split")
	elif bool(a.get("naval", false)) and (a["units"] as Dictionary).size() >= 2:
		out.append("split_fleet")
	for other in GS.armies_at(s, str(a["loc"])):
		if other != aid and str(s["armies"][other]["owner"]) == viewer and bool(s["armies"][other].get("naval", false)) == bool(a.get("naval", false)):
			out.append("merge")
			break
	out.append("inspect")
	out.append("disband")
	return out

func refresh(s: Dictionary, aid: String, group: Array) -> void:
	var sig := signature(s, aid, group)
	visible = sig != ""
	if sig == _signature:
		return
	_signature = sig
	shown_army = aid
	for c in get_children():
		remove_child(c)
		c.queue_free()
	if sig == "":
		return
	var a: Dictionary = s["armies"][aid]
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.add_child(UI.icon_rect("unit_naval" if bool(a.get("naval", false)) else "unit_infantry", 24.0, UI.GOLD_LIGHT))
	var title := ArmyInfo.title(a) + ("  (" + Loc.tf("SEL_GROUP_N", {"n": group.size() + 1}) + ")" if not group.is_empty() else "")
	var l := UI.label("%s  -  %s" % [title, UI.fmt(UnitUtil.army_size(a))], "Value")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	h.add_child(l)
	v.add_child(h)
	for line in [ArmyInfo.detail_line(a), "%s  |  %s" % [Loc.tf("SEL_AT", {"p": Defs.province_name(str(a["loc"]))}), ArmyInfo.orders(a)]]:
		var d := UI.label(line, "Tiny")
		d.clip_text = true   # one line each: the panel keeps a fixed, small height over the map
		v.add_child(d)
	var acts := valid_actions(s, Game.active_player, aid)
	var row := GridContainer.new()
	row.columns = acts.size()
	row.add_theme_constant_override("h_separation", 4)
	v.add_child(row)
	for act in acts:
		row.add_child(_button(str(act), aid))

func _button(act: String, aid: String) -> Button:
	var b: Button
	match act:
		"stop":
			b = UI.button(Loc.t("MIL_STOP"), func() -> void: Game.cmd_cancel_move(aid))
		"split":
			b = UI.button(Loc.t("MIL_SPLIT"), func() -> void: PanelsMilitary.split_dialog(screen, aid), "")
		"split_fleet":
			b = UI.button(Loc.t("MIL_SPLIT"), func() -> void: Game.cmd_split_fleet(aid), "")
		"merge":
			b = UI.button(Loc.t("MIL_MERGE"), func() -> void: _merge(aid), "")
		"inspect":
			b = UI.button(Loc.t("SEL_INSPECT"), func() -> void: UnitCard.show_dialog(screen, (Game.state["armies"][aid]["units"] as Dictionary).keys()))
		_:
			b = UI.button(Loc.t("MIL_DISBAND"), func() -> void:
				Dialogs.confirm(screen.overlay_layer, Loc.t("MIL_DISBAND"), Loc.t("MIL_DISBAND_CONFIRM"), func() -> void: Game.cmd_disband(aid), Loc.t("MIL_DISBAND"), true), "")
	b.name = "Act_" + act
	b.custom_minimum_size = Vector2(0.0, Layout.ctl_px())
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true
	return b

func _merge(aid: String) -> void:
	var s: Dictionary = Game.state
	var a: Dictionary = s["armies"].get(aid, {})
	for other in GS.armies_at(s, str(a.get("loc", ""))):
		if other != aid and str(s["armies"][other]["owner"]) == Game.active_player and bool(s["armies"][other].get("naval", false)) == bool(a.get("naval", false)):
			Game.cmd_merge(aid, str(other))
			return
