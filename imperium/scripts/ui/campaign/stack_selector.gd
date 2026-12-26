class_name StackSelector
extends PanelContainer
## Compact mobile panel that lists the forces of tokens too close to tell apart: one finger-sized row per army / fleet
## (icon, name, soldiers and composition, commander, morale, supply, owner flag), grouped into armies, fleets, allied and
## foreign forces. Own rows select; foreign rows inspect. "Select all" appears only when the rules allow one combined move.

var screen: CampaignScreen
var _scroll: ScrollContainer
var _body: VBoxContainer

static func close_all(host: CampaignScreen) -> bool:
	var had := false
	for c in host.ui_root.get_children():
		if c is StackSelector:
			host.ui_root.remove_child(c)
			c.queue_free()
			had = true
	return had

static func show_for(host: CampaignScreen, sections: Dictionary) -> StackSelector:
	close_all(host)
	var p := StackSelector.new()
	p.screen = host
	p.name = "StackSelector"
	host.ui_root.add_child(p)
	p.build(sections)
	p.place()
	return p

func _init() -> void:
	theme_type_variation = "Sheet"
	mouse_filter = Control.MOUSE_FILTER_STOP

func build(sections: Dictionary) -> void:
	var s: Dictionary = Game.state
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	add_child(v)
	var head := HBoxContainer.new()
	var t := UI.label(Loc.t("SEL_STACK_TITLE"), "Heading")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	head.add_child(UI.icon_button("close", func() -> void: StackSelector.close_all(screen), Loc.t("UI_CLOSE")))
	v.add_child(head)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.name = "Scroll"
	v.add_child(scroll)
	_scroll = scroll
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 3)
	scroll.add_child(body)
	_body = body
	for key in ["land", "fleets", "allied", "enemy"]:
		var ids: Array = sections[key]
		if ids.is_empty():
			continue
		body.add_child(UI.label(Loc.t("SEL_SEC_" + str(key).to_upper()), "Small"))
		if key in ["land", "fleets"] and ids.size() >= 2 and SelectionState.can_group_move(s, Game.active_player, ids)["ok"]:
			body.add_child(UI.button(Loc.tf("SEL_ALL", {"n": ids.size()}), func() -> void: screen.select_group(ids), "", "move"))
		for aid in ids:
			body.add_child(_row(s, str(aid), key in ["land", "fleets"]))

func _row(s: Dictionary, aid: String, own: bool) -> Button:
	var a: Dictionary = s["armies"][aid]
	var txt := "%s\n%s\n%s" % [ArmyInfo.title(a), ArmyInfo.strength_line(a), ArmyInfo.detail_line(a)]
	var b := UI.button(txt, func() -> void:
		StackSelector.close_all(screen)
		if own:
			screen.select_army(aid)
		else:
			screen.inspect_force(aid), "Primary" if aid == Game.selected_army else "", "unit_naval" if bool(a.get("naval", false)) else "move")
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.custom_minimum_size = Vector2(0, maxf(Layout.ctl_px(), 64.0))
	b.name = "Row_" + aid
	return b

func place() -> void:
	var vs := screen.get_viewport_rect().size
	var w := minf(440.0, vs.x - 24.0)
	var hmax := minf(vs.y * 0.7, vs.y - 80.0)
	_scroll.custom_minimum_size.y = minf(_body.get_combined_minimum_size().y, hmax - 90.0)
	custom_minimum_size = Vector2(w, 0.0)
	size = Vector2(w, 0.0)
	position = ((vs - size) * 0.5).floor()
