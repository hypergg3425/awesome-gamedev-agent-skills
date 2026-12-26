class_name CampaignScreen
extends Control
## The main campaign scene: world map + HUD + side panels. Pure UI: all rules live in the systems.

const MODES := MapModes.MODES

## Toolbar entries: [sheet id, icon, title key (tooltip), short caption key]. Add new sheets here (and in _create_sheets).
const TOOLBAR := [["economy", "economy", "PANEL_ECONOMY", "TB_ECONOMY"], ["military", "military", "PANEL_MILITARY", "TB_MILITARY"],
	["diplomacy", "diplomacy", "PANEL_DIPLOMACY", "TB_DIPLOMACY"], ["technology", "technology", "PANEL_TECH", "TB_TECH"],
	["politics", "politics", "PANEL_POLITICS", "TB_POLITICS"], ["espionage", "spy", "PANEL_ESPIONAGE", "TB_ESPIONAGE"],
	["dynasty", "dynasty", "PANEL_DYNASTY", "TB_DYNASTY"], ["objectives", "objectives", "PANEL_OBJECTIVES", "TB_OBJECTIVES"]]

var mapview: MapView
var cmap: CampaignMap
var ui_root: Control
var hud: CampaignHud
var hud_box: HBoxContainer
var toolbar: FlowContainer
var layout := {}
var gestures: GestureLayer
var fx: MapFx
var sheet_layer: Control
var overlay_layer: Control
var toast_box: ToastStack
var end_btn: Button
var mode_strip: PanelContainer
var mode_row: GridContainer
var legend: MapLegend
var _mode_compact := false
var province_panel: ProvincePanel
var move_bar: PanelContainer
var advisor: AdvisorChip
var move_label: Label
var sheets := {}
var open_sheet_name := ""
var _refresh_queued := false
var _busy := false
var _pending_move: Dictionary = {}
var sel := SelectionState.new()
var army_panel: ArmyPanel
var hud_refs := {}

func _ready() -> void:
	WebPerf.log_mark("campaign_start")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	Layout.install(get_window())
	theme = UI.theme()
	_build()
	Game.state_changed.connect(_queue_refresh)
	Game.command_failed.connect(_on_command_failed)
	Game.achievement_unlocked.connect(func(aid: String) -> void:
		toast("%s: %s" % [Loc.t("MENU_ACHIEVEMENTS"), Loc.t("ACH_" + aid.to_upper())], "prestige", 4.5))
	Loc.language_changed.connect(func(_l: String) -> void: _rebuild_static())
	Settings.changed.connect(func(k: String) -> void:
		if k in ["map_labels", "army_markers", "colorblind", "fog_mode", "advisor_on", "tutorial_done", "ui_detail"]:
			_queue_refresh()
		elif k == "text_scale":
			theme = UI.rebuild_theme()
			_rebuild_static())
	get_viewport().size_changed.connect(_apply_layout)
	Audio.play_music("music_campaign")
	await get_tree().process_frame
	_apply_layout()
	mapview.fit_world()
	_focus_player()
	_refresh_all()
	_show_pending_events()
	Tutorial.start(self)
	WebPerf.log_mark("campaign_ready")

## --- construction ---------------------------------------------------------------------------------
func _build() -> void:
	mapview = MapView.new()
	mapview.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(mapview)
	mapview.setup(Defs.load_geometry(), Defs.map_meta)
	cmap = CampaignMap.new()
	cmap.attach(mapview, Defs.load_geometry())
	fx = MapFx.attach(mapview, self)
	gestures = GestureLayer.attach(mapview, self)
	gestures.province_tapped.connect(_on_province_tapped)
	gestures.long_pressed.connect(_on_long_pressed)
	gestures.empty_tapped.connect(_on_empty_tapped)
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_root)
	_build_hud()
	_build_toolbar()
	_build_mode_strip()
	sheet_layer = Control.new()
	sheet_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(sheet_layer)
	province_panel = ProvincePanel.new(self)
	province_panel.dismiss()
	ui_root.add_child(province_panel)
	_build_end_turn()
	_build_move_bar()
	army_panel = ArmyPanel.new(self)
	ui_root.add_child(army_panel)
	advisor = AdvisorChip.new()
	advisor.go_requested.connect(_on_advisor_go)
	ui_root.add_child(advisor)
	toast_box = ToastStack.new()
	toast_box.set_anchors_preset(Control.PRESET_TOP_LEFT)
	toast_box.custom_minimum_size = Vector2(600, 0)
	ui_root.add_child(toast_box)
	overlay_layer = Control.new()
	overlay_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay_layer)
	_create_sheets()

func _rebuild_static() -> void:
	# language / text scale changed: rebuild HUD & toolbar texts
	UI.clear(toolbar)
	UI.clear(mode_row)
	hud.build()
	_fill_toolbar()
	_fill_mode_strip()
	end_btn.text = Loc.t("UI_END_TURN")
	for s in sheets.values():
		(s as Sheet).relocalize()
	_apply_layout()
	_queue_refresh()

func _build_hud() -> void:
	hud = CampaignHud.new()
	hud.sheet_requested.connect(func(id: String) -> void: open_sheet(id))
	hud.menu_requested.connect(func() -> void: _open_menu())
	hud_box = hud.box
	hud_refs = hud.refs
	hud.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ui_root.add_child(hud)
	ui_root.add_child(hud.detail)

func _build_toolbar() -> void:
	toolbar = FlowContainer.new()   # wraps into two rows on very short landscape screens (CampaignLayout decides the rect)
	toolbar.add_theme_constant_override("h_separation", 6)
	toolbar.add_theme_constant_override("v_separation", 6)
	ui_root.add_child(toolbar)
	_fill_toolbar()

func _fill_toolbar() -> void:
	var tb := _tb()
	for t in TOOLBAR:
		var key: String = t[0]
		var b := UI.caption_button(t[1], Loc.t(t[3]), func() -> void: open_sheet(key), Loc.t(t[2]), tb)
		b.set_meta("sheet", key)
		toolbar.add_child(b)
	var mb := UI.caption_button("map", Loc.t("TB_MAP"), func() -> void: _toggle_modes(), Loc.t("UI_MAP_MODES"), tb)
	mb.set_meta("sheet", "_modes")
	toolbar.add_child(mb)

func _tb() -> float:
	return maxf(Layout.touch_min(get_window()), 48.0)

func _toggle_modes() -> void:
	mode_strip.visible = not mode_strip.visible
	_sync_chrome_visibility()
	if mode_strip.visible:
		Anim.pop_in(mode_strip)

func _build_mode_strip() -> void:
	mode_strip = PanelContainer.new()
	mode_strip.theme_type_variation = "HudDrop"
	mode_strip.visible = false
	mode_row = GridContainer.new()
	mode_row.columns = CampaignLayout.MODE_COLUMNS
	mode_row.add_theme_constant_override("h_separation", 4)
	mode_row.add_theme_constant_override("v_separation", 4)
	mode_strip.add_child(mode_row)
	ui_root.add_child(mode_strip)
	_fill_mode_strip()
	legend = MapLegend.new()
	legend.collapsed = Layout.compact(get_viewport_rect().size)
	legend.resized.connect(func() -> void: _place_advisor())
	ui_root.add_child(legend)

func _fill_mode_strip() -> void:
	_mode_compact = Layout.compact(get_viewport_rect().size)
	for m in MODES:
		var mm: String = m
		var sel := "Primary" if cmap and cmap.mode == mm else ""
		var name := Loc.t("MODE_" + mm.to_upper())
		var b: Button
		if _mode_compact:
			b = UI.icon_button("mode_" + mm, func() -> void: set_map_mode(mm), name, float(layout.get("tb", _tb())), sel)
		else:
			b = UI.button(name, func() -> void: set_map_mode(mm), sel, "mode_" + mm)
			b.tooltip_text = name
			b.custom_minimum_size = Vector2(float(layout.get("mode_btn_w", CampaignLayout.MODE_BTN_W)), float(layout.get("tb", _tb())))
			b.add_theme_font_size_override("font_size", UI.fs(12))
			b.add_theme_constant_override("icon_max_width", 20)
			b.add_theme_constant_override("h_separation", 4)
			b.clip_text = true
		b.set_meta("mode", mm)
		mode_row.add_child(b)

func set_map_mode(m: String) -> void:
	cmap.mode = m
	fx.mode_flash()
	mode_strip.visible = false
	_sync_chrome_visibility()
	UI.clear(mode_row)
	_fill_mode_strip()
	cmap.refresh()
	legend.show_mode(m, Game.state, Game.active_player)
	toast(Loc.t("MODE_" + m.to_upper()), "map")

func _build_end_turn() -> void:
	end_btn = UI.button(Loc.t("UI_END_TURN"), func() -> void: _on_end_turn(), "Primary", "end_turn")
	end_btn.add_theme_font_size_override("font_size", UI.fs(22))
	end_btn.add_theme_constant_override("icon_max_width", 34)
	ui_root.add_child(end_btn)

func _build_move_bar() -> void:
	move_bar = PanelContainer.new()
	move_bar.theme_type_variation = "Toast"
	move_bar.visible = false
	move_bar.resized.connect(_realign_move_bar)
	move_bar.minimum_size_changed.connect(_realign_move_bar)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	move_bar.add_child(h)
	move_label = UI.label("", "Value")
	move_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	move_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	move_label.max_lines_visible = 3   # a long destination name at a large text scale must not grow the bar up under the top bar
	move_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	h.add_child(move_label)
	h.add_child(UI.button(Loc.t("UI_CANCEL"), func() -> void: _cancel_move_preview()))
	h.add_child(UI.button(Loc.t("UI_CONFIRM"), func() -> void: _confirm_move(), "Primary", "check"))
	ui_root.add_child(move_bar)

## --- layout (safe area + banner) ------------------------------------------------------------------------------
func _apply_layout() -> void:
	if ui_root == null:
		return
	var vs := get_viewport_rect().size
	var ins := UI.safe_insets(get_viewport())
	var banner := UI.bottom_reserve()
	# the root fills the whole viewport; chrome is placed in absolute (virtual) coordinates so it can sit on top of the map
	ui_root.offset_left = 0.0
	ui_root.offset_top = 0.0
	ui_root.offset_right = 0.0
	ui_root.offset_bottom = 0.0
	mapview.offset_bottom = -(float(ins["bottom"]) + banner)
	layout = CampaignLayout.compute(vs, ins, banner, TOOLBAR.size() + 1, _tb(), province_panel != null and province_panel.visible, MODES.size(), hud.get_combined_minimum_size().y)
	var tb: float = layout["tb"]
	_place(hud, layout["hud"])
	hud.custom_minimum_size = Vector2(0, tb + 10.0)
	_fit_hud()
	var drop_w := maxf(hud.detail.get_combined_minimum_size().x, 300.0)
	hud.detail.position = Vector2((layout["hud"] as Rect2).end.x - drop_w - 8.0, (layout["hud"] as Rect2).end.y + 4.0)
	hud.detail.size = Vector2(drop_w, hud.detail.get_combined_minimum_size().y)
	toolbar.vertical = layout["toolbar_vertical"]
	_place(toolbar, layout["toolbar"])
	for b in toolbar.get_children():
		(b as Control).custom_minimum_size = Vector2(float(layout["tool_w"]), tb)
	end_btn.add_theme_font_size_override("font_size", UI.fs(16 if bool(layout["compact"]) else 22))   # the label must fit the layout height on phones
	_place(end_btn, layout["end"])
	if _mode_compact != bool(layout["compact"]):
		UI.clear(mode_row)
		_fill_mode_strip()
	mode_row.columns = int(layout["mode_cols"])
	if not _mode_compact:
		for mb in mode_row.get_children():
			(mb as Control).custom_minimum_size.x = float(layout["mode_btn_w"])
	_place(mode_strip, layout["modes"])
	legend.position = (layout["legend"] as Rect2).position
	var drop := (layout["toast"] as Rect2)
	toast_box.position = drop.position
	toast_box.custom_minimum_size = Vector2(drop.size.x, 0)
	toast_box.size = Vector2(drop.size.x, toast_box.size.y)
	_place(move_bar, layout["move"])
	_place_move_bar()
	_place_army_panel()
	_place_advisor()
	for s in sheets.values():
		_place_sheet(s)
	province_panel.place(layout["province"])
	_sync_chrome_visibility()

## The chip uses the strip right of the map legend: its real width (collapsed on phones, wider when expanded), up to the layout's rect.
func _place_advisor() -> void:
	if layout.is_empty():
		return
	var r: Rect2 = layout["advisor"]
	var legend_end := legend.position.x + maxf(legend.get_combined_minimum_size().x, legend.size.x) + CampaignLayout.GAP
	var x := minf(legend_end, r.end.x - 200.0)
	advisor.position = Vector2(x, r.position.y)
	advisor.custom_minimum_size = Vector2(r.end.x - x, 0.0)
	advisor.size = Vector2(r.end.x - x, 0.0)

static func _place(c: Control, r: Rect2) -> void:
	c.set_anchors_preset(Control.PRESET_TOP_LEFT)
	c.position = r.position
	c.custom_minimum_size = r.size if not (c is BoxContainer or c is PanelContainer) else c.custom_minimum_size
	c.size = r.size

func _place_sheet(s: Sheet) -> void:
	if layout.is_empty():
		return
	var r: Rect2 = layout["sheet"]
	s.set_anchors_preset(Control.PRESET_TOP_LEFT)
	s.custom_minimum_size = Vector2(r.size.x, 0)
	s.position = r.position
	s.size = r.size

## On phones the sheet covers the toolbar/End-turn; with a narrow width it also hides the province panel.
func _sync_chrome_visibility() -> void:
	if layout.is_empty():
		return
	var sheet_open: bool = open_sheet_name != "" and sheets.has(open_sheet_name) and sheets[open_sheet_name].visible
	var compact: bool = layout["compact"]
	toolbar.visible = not (compact and sheet_open)
	end_btn.visible = not (compact and sheet_open)
	var army_r := army_panel.get_rect() if army_panel != null and army_panel.visible else Rect2()
	var move_r := move_bar.get_rect() if move_bar != null and move_bar.visible else Rect2()
	var legend_r := Rect2(legend.position, legend.get_combined_minimum_size().max(legend.size))
	legend.visible = not sheet_open and not mode_strip.visible and not (army_r.has_area() and legend_r.intersects(army_r)) and not (move_r.has_area() and legend_r.intersects(move_r))   # the legend can be taller than its slot: it must not cover the mode buttons or the selection panel
	if sheet_open and compact:
		mode_strip.visible = false
	# phones: the mode strip spans the screen like a sheet, the province panel steps aside while it is open
	var advisor_r := Rect2(advisor.position, advisor.get_combined_minimum_size().max(advisor.size))
	advisor.suppressed = sheet_open or mode_strip.visible or (army_r.has_area() and advisor_r.intersects(army_r)) or (move_r.has_area() and advisor_r.intersects(move_r))   # the map-mode strip can reach up under the top bar on short screens
	advisor.apply_visibility()
	province_panel.suppressed = (sheet_open and bool(layout["sheet_hides_province"])) or (compact and mode_strip.visible)
	province_panel.apply_visibility()

## --- sheets --------------------------------------------------------------------------------------------------------------
func _create_sheets() -> void:
	var defs := {
		"country": ["PANEL_COUNTRY", "country", PanelsCountry],
		"economy": ["PANEL_ECONOMY", "economy", PanelsEconomy],
		"military": ["PANEL_MILITARY", "military", PanelsMilitary],
		"diplomacy": ["PANEL_DIPLOMACY", "diplomacy", PanelsDiplomacy],
		"technology": ["PANEL_TECH", "technology", PanelsTech],
		"politics": ["PANEL_POLITICS", "politics", PanelsPolitics],
		"objectives": ["PANEL_OBJECTIVES", "objectives", PanelsObjectives],
		"events": ["PANEL_EVENTS", "events", PanelsEvents],
		"espionage": ["PANEL_ESPIONAGE", "spy", PanelsEspionage],
		"dynasty": ["PANEL_DYNASTY", "dynasty", PanelsDynasty],
	}
	for id in defs:
		var d: Array = defs[id]
		var sh := Sheet.new(d[0], d[1])
		sh.visible = false
		sheet_layer.add_child(sh)
		d[2].build(sh, self)
		sh.closed.connect(func() -> void:
			open_sheet_name = ""
			_sync_chrome_visibility())
		sheets[id] = sh
		_place_sheet(sh)

func open_sheet(id: String) -> void:
	if not sheets.has(id):
		return
	hud.close_detail()
	var was_open: bool = open_sheet_name == id and sheets[id].visible
	for k in sheets:
		sheets[k].visible = false
	if was_open:
		open_sheet_name = ""
		_sync_chrome_visibility()
		return
	open_sheet_name = id
	_place_sheet(sheets[id])
	(sheets[id] as Sheet).open()
	_sync_chrome_visibility()
	_highlight_toolbar(id)

func close_sheets() -> void:
	for k in sheets:
		sheets[k].visible = false
	open_sheet_name = ""
	_sync_chrome_visibility()
	_highlight_toolbar("")

func _highlight_toolbar(id: String) -> void:
	for b in toolbar.get_children():
		(b as Button).theme_type_variation = "ToolOn" if str(b.get_meta("sheet", "")) == id and id != "" else "Tool"

func refresh_open_sheet() -> void:
	if open_sheet_name != "" and sheets[open_sheet_name].visible:
		(sheets[open_sheet_name] as Sheet).refresh()

## --- refresh ---------------------------------------------------------------------------------------------------------------
func _queue_refresh() -> void:
	if _refresh_queued:
		return
	_refresh_queued = true
	call_deferred("_refresh_all")

func _refresh_all() -> void:
	_refresh_queued = false
	if not Game.has_state():
		return
	_sync_selection()
	cmap.refresh()
	legend.show_mode(cmap.mode, Game.state, Game.active_player)
	fx.track_armies(Game.state)
	fx.track_sieges(Game.state)
	update_hud()
	refresh_open_sheet()
	province_panel.refresh()

## Drops a selection whose army is gone (disbanded, merged, captured, other hot-seat player) and keeps the panels in step.
func _sync_selection() -> void:
	var keep := sel.sync(Game.state, Game.active_player, Game.selected_army)
	if keep != Game.selected_army:
		Game.selected_army = ""
	if move_bar.visible and (_pending_move.is_empty() or str(_pending_move["aid"]) != keep):
		_cancel_move_preview()
	if sel.kind == SelectionState.Kind.ARMY_STACK_SELECTION and sel.candidates.is_empty():
		StackSelector.close_all(self)
	if army_panel != null:
		army_panel.refresh(Game.state, keep, sel.group)
		_place_army_panel()

## The move bar keeps the layout slot's width and bottom edge: when its text wraps the container grows upwards (never over the toolbar).
func _place_move_bar() -> void:
	if layout.is_empty():
		return
	var r: Rect2 = layout["move"]
	move_bar.size = Vector2(r.size.x, r.size.y)
	_realign_move_bar()

func _realign_move_bar() -> void:
	if layout.is_empty():
		return
	var slot: Rect2 = layout["move"]
	if move_bar.size.y > maxf(slot.size.y, move_bar.get_combined_minimum_size().y) + 1.0:
		move_bar.size = Vector2(slot.size.x, slot.size.y)   # a size never shrinks by itself: give back the height the wrapped text no longer needs
		return   # the resize fires this again
	move_bar.position = Vector2(slot.position.x, slot.end.y - move_bar.size.y)
	_place_army_panel()

## The selection panel sits right above the move bar (same left edge), growing upwards, and stops before the province panel.
## Whatever it would cover on a short screen (map legend, advisor chip, the move bar itself) steps aside while it is shown.
func _place_army_panel() -> void:
	if layout.is_empty() or army_panel == null or not army_panel.visible:
		_sync_chrome_visibility()
		return
	var r: Rect2 = layout["move"]
	var prov: Rect2 = layout["province"]
	var w := minf(minf(r.size.x, 560.0), maxf(300.0, prov.position.x - CampaignLayout.GAP - r.position.x))
	army_panel.size = Vector2(w, 0.0)
	var h := army_panel.get_combined_minimum_size().y
	army_panel.size = Vector2(w, h)
	var bottom := move_bar.position.y - CampaignLayout.GAP if move_bar.visible else r.end.y
	army_panel.position = Vector2(r.position.x, bottom - h)
	if army_panel.position.y < (layout["hud"] as Rect2).end.y + CampaignLayout.MARGIN:
		army_panel.visible = false   # no room above the move bar on a very short screen: the move bar carries the preview alone
	_sync_chrome_visibility()

func update_hud() -> void:
	var c: Dictionary = Game.pc()
	hud.update_from(Game.state, c, Game.pending_events().size())
	advisor.update_from(Game.state, Game.active_player)
	end_btn.disabled = bool(Game.state.get("game_over", false)) or _busy
	if not layout.is_empty():
		_fit_hud()

## Hides low-priority HUD elements until the bar fits, then restores its slot width (a panel never shrinks by itself
## after its content minimum dropped, which left the bar wider than the screen on narrow phones).
func _fit_hud() -> void:
	hud.fit((layout["hud"] as Rect2).size.x, (layout["avail"] as Rect2).size.x >= 1180.0)
	hud.size.x = (layout["hud"] as Rect2).size.x

## First view of a campaign (and after a hot-seat hand-over): the player's home region fills the map, the capital is selected.
func _focus_player() -> void:
	var cap: String = Game.pc().get("capital", "")
	if cap != "":
		var hud_r: Rect2 = layout["hud"]
		var prov_r: Rect2 = layout["province"]
		var top := hud_r.end.y - mapview.global_position.y
		StartView.frame(mapview, Game.state, Game.active_player, Rect2(0.0, top, prov_r.position.x - 8.0, mapview.size.y - top))
		select_province(cap)

## The advisor chip was tapped: take the player to where the advice applies (never changes the game by itself).
func _on_advisor_go(sug: Dictionary) -> void:
	var act: Dictionary = sug["action"]
	match str(act["kind"]):
		"build", "recruit", "province":
			var pid := str(act["pid"])
			close_sheets()
			province_panel.tab = "build" if act["kind"] == "build" else ("army" if act["kind"] == "recruit" else "info")
			province_panel.highlight_bid = str(act.get("bid", ""))
			select_province(pid)
			if act["kind"] != "province" or not mapview.world_to_screen(mapview.prov_center[Defs.province_index[pid]]).is_equal_approx(mapview.size * 0.5):
				mapview.focus_province(pid, maxf(mapview.zoom, 2.4))
		"sheet":
			open_sheet(str(act["sheet"]))
		"end_turn":
			Anim.punch(end_btn, 1.15, 0.3)

## --- selection / interaction ------------------------------------------------------------------------------------------------
func select_province(pid: String) -> void:
	Game.select_province(pid)
	cmap.select(pid)
	province_panel.show_province(pid)
	fx.select_burst(pid)

func _on_province_tapped(pid: String) -> void:
	Audio.sfx("ui_click", -6.0)
	hud.close_detail()
	ContextPopup.close_all(self)
	StackSelector.close_all(self)
	if RegionScope.is_outer_province(Game.state, pid):   # frozen backdrop of a regional map scope
		if move_bar.visible:
			_cancel_move_preview()
		toast(Loc.t("SCOPE_OUTER_TAP"), "info")
		return
	var tok: Dictionary = gestures.tapped_token if gestures.tapped_token.get("pid", "") == pid else {}
	var hits: Array = gestures.tapped_hits if not tok.is_empty() else []
	var act := TapResolver.resolve(Game.state, Game.active_player, Game.selected_army, pid, tok, hits)
	match str(act["kind"]):
		"stack_selector":
			_open_stack_selector(act["tokens"])
		"select_group":
			_select_stack(pid, int(act["naval"]))
		"inspect":
			_inspect_province(pid, bool(act["move"]))
		"preview_move":
			_preview_move(Game.selected_army, pid)
		_:
			if move_bar.visible:
				_cancel_move_preview()
			Game.select_army("")
			sel.select_province(pid)
			select_province(pid)

## Own units on a land (a token tap works on that token's group, a plain tap on all of them): selects the first one, a further tap
## on the same group the next one, and after the last one the land itself.
func _select_stack(pid: String, naval: int) -> void:
	if move_bar.visible:
		_cancel_move_preview()
	var stack := TapResolver.own_forces_at(Game.state, Game.active_player, pid, naval)
	var nxt := TapResolver.next_in_stack(stack, Game.selected_army)
	if nxt == "":
		Game.select_army("")
		sel.select_province(pid)
		select_province(pid)
		return
	select_army(nxt)
	cmap.select(pid)
	fx.select_burst(pid)

## Several tokens too close to tell apart: list their forces in the stack selector (nothing is selected until a row is chosen).
func _open_stack_selector(tokens: Array) -> void:
	var secs := TapResolver.armies_of_tokens(Game.state, Game.active_player, tokens, FogUI.on(Game.state))
	var ids: Array = []
	for k in secs:
		ids.append_array(secs[k])
	if ids.is_empty():
		return
	if move_bar.visible:
		_cancel_move_preview()
	sel.open_stack(ids)
	StackSelector.show_for(self, secs)

## A visible foreign force: its land opens in the province panel (armies tab); with an own force selected the land is also the move target.
func _inspect_province(pid: String, as_target: bool) -> void:
	sel.inspect_enemy(pid)
	province_panel.tab = "army"
	select_province(pid)
	if as_target:
		_preview_move(Game.selected_army, pid)

## Foreign row of the stack selector.
func inspect_force(aid: String) -> void:
	var a: Dictionary = Game.state["armies"].get(aid, {})
	if a.is_empty() or str(a["loc"]) == "":
		return
	var loc := str(a["loc"])
	var own: Dictionary = Game.state["armies"].get(Game.selected_army, {})
	_inspect_province(loc, not own.is_empty() and str(own["loc"]) != loc)

## Several own forces as one selection (only when `SelectionState.can_group_move` accepts them).
func select_group(ids: Array) -> void:
	var chk := SelectionState.can_group_move(Game.state, Game.active_player, ids)
	if not chk["ok"]:
		toast(NoteFmt.error_text(str(chk["reason"]), {}), "warning")
		return
	if move_bar.visible:
		_cancel_move_preview()
	Game.select_army(str(ids[0]))
	sel.select_group(Game.state, Game.active_player, ids)
	cmap.select(str(Game.state["armies"][ids[0]]["loc"]))
	toast(Loc.t("MOVE_TAP_TARGET"), "move")
	_queue_refresh()

func _on_long_pressed(kind: String, pid: String, at: Vector2) -> void:
	hud.close_detail()
	if RegionScope.is_outer_province(Game.state, pid):
		return
	if move_bar.visible:
		return
	ContextPopup.show_for(self, kind, pid, at)

func _on_empty_tapped() -> void:
	hud.close_detail()
	if ContextPopup.close_all(self) or StackSelector.close_all(self):
		return
	if move_bar.visible:
		_cancel_move_preview()
		return
	Game.selected_army = ""
	sel.clear()
	province_panel.dismiss()
	cmap.select("")
	close_sheets()
	_queue_refresh()

func select_army(aid: String) -> void:
	Game.select_army(aid)
	if not sel.select_army(Game.state, Game.active_player, Game.selected_army):
		return
	toast(Loc.t("MOVE_TAP_TARGET"), "move")
	_queue_refresh()

func _preview_move(aid: String, target: String) -> void:
	var r := MilitarySystem.find_path(Game.state, aid, target)
	if not r["ok"]:
		toast(NoteFmt.error_text(str(r.get("reason", "ERR_INVALID")), r.get("params", {})), "warning")
		return
	if not sel.start_preview():
		return
	var a: Dictionary = Game.state["armies"][aid]
	var turns := _eta(a, r["path"])
	_pending_move = {"aid": aid, "target": target, "group": sel.group.duplicate()}
	cmap.set_preview(aid, r["path"])
	move_label.text = Loc.tf("MOVE_PREVIEW", {"to": Defs.province_name(target), "n": turns})
	if not sel.group.is_empty():
		move_label.text += "  (" + Loc.tf("SEL_GROUP_N", {"n": sel.group.size() + 1}) + ")"
	move_bar.visible = true
	_place_move_bar()
	_place_army_panel()

func _eta(a: Dictionary, path: Array) -> int:
	var mp := MilitarySystem.move_points(Game.state, a)
	var cost := 0.0
	var prev: String = a["loc"]
	var turns := 1
	var left := mp
	for pid in path:
		var lk: Array = MilitarySystem.link_between(prev, pid)
		var c: float
		if lk[0] == "lane":
			turns += maxi(1, int(ceil(float(lk[1]) / MilitarySystem.SEA_KM_PER_TURN)))
			left = 0.0
			prev = pid
			continue
		c = MilitarySystem.move_cost(Game.state, a, pid, lk[0])
		if left < c * 0.75:
			turns += 1
			left = mp
		left -= c
		prev = pid
	return turns

func _cancel_move_preview() -> void:
	sel.end_preview(Game.state)
	move_bar.visible = false
	_pending_move = {}
	cmap.set_preview("", [])
	_sync_selection()

func _confirm_move() -> void:
	if _pending_move.is_empty():
		return
	var r := Game.cmd_move(_pending_move["aid"], _pending_move["target"])
	for g in _pending_move.get("group", []):
		Game.cmd_move(str(g), _pending_move["target"])
	_cancel_move_preview()
	if r.get("ok", false):
		Audio.sfx("march")

func _on_command_failed(reason: String, params: Dictionary) -> void:
	Audio.sfx("ui_error")
	toast(NoteFmt.error_text(reason, params), "warning")

## --- toasts -------------------------------------------------------------------------------------------------------------------------
func toast(text: String, icon: String = "info", seconds: float = 3.2) -> void:
	toast_box.show_toast(text, icon, seconds)
	if icon == "diplomacy":
		Anim.shake(hud.refs["events_btn"])
		Audio.sfx("diplomacy_notify", -6.0)

## --- end turn flow -----------------------------------------------------------------------------------------------------------------------
func _on_end_turn() -> void:
	if _busy:
		return
	var chk := Game.can_end_turn()
	if not chk["ok"]:
		if chk["reason"] == "TURN_ERR_EVENTS":
			_show_pending_events()
		else:
			toast(NoteFmt.error_text(chk["reason"]), "warning")
		return
	# friendly warnings (never blocking)
	var c := Game.pc()
	var warns: Array = []
	if float(c["gold"]) < 0.0:
		warns.append(Loc.t("WARN_NEGATIVE_GOLD"))
	var idle_branches := 0
	for b in Const.BRANCHES:
		if str(c["research"]["current"].get(b, "")) == "":
			idle_branches += 1
	if idle_branches >= 3 and int(Game.state["turn"]) > 0:
		warns.append(Loc.t("WARN_IDLE_RESEARCH"))
	if not warns.is_empty() and bool(Settings.get_value("confirm_actions")):
		Dialogs.confirm(overlay_layer, Loc.t("WARN_TITLE"), "\n".join(warns), func() -> void: _run_end_turn(), Loc.t("UI_END_TURN"))
		return
	_run_end_turn()

func _run_end_turn() -> void:
	_busy = true
	WebPerf.log_mark("end_turn_start")
	end_btn.disabled = true
	var spin := _spinner()
	var spin_label: Label = spin.get_child(0)
	var resolving := Loc.t("UI_RESOLVING_TURN")
	Audio.sfx("turn_end")
	await get_tree().process_frame
	var res: Dictionary = await Game.end_turn_sliced(func(p: float) -> void: spin_label.text = "%s %s" % [resolving, Util.pct_n(p * 100.0)])
	spin.queue_free()
	_busy = false
	WebPerf.log_mark("end_turn_done")
	if res.get("passed", false):
		reset_tap_state()
		_hotseat_handoff()
		return
	_after_turn(res)

func _spinner() -> Control:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.35)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var l := UI.label(Loc.t("UI_RESOLVING_TURN"), "Heading", HORIZONTAL_ALIGNMENT_CENTER)
	l.set_anchors_preset(Control.PRESET_CENTER)
	l.position = Vector2(size.x / 2.0 - 200, size.y / 2.0 - 20)
	l.custom_minimum_size = Vector2(400, 40)
	dim.add_child(l)
	overlay_layer.add_child(dim)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	return dim

func _hotseat_handoff() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.05, 0.1, 1.0)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.position = Vector2(size.x / 2.0 - 260, size.y / 2.0 - 120)
	v.custom_minimum_size = Vector2(520, 0)
	v.add_child(UI.label(Loc.t("HOTSEAT_PASS"), "Heading", HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.label(GS.country_name(Game.state, Game.active_player), "Title", HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.button(Loc.t("HOTSEAT_READY"), func() -> void:
		dim.queue_free()
		_focus_player()
		_queue_refresh()
		_show_pending_events(), "Primary"))
	dim.add_child(v)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_layer.add_child(dim)
	cmap.refresh()

## Forgets the army-selection tap sequence (selected unit, pending move preview): the next tap on a land with one of
## your units selects the unit again, and only the tap after that selects the land.
func reset_tap_state() -> void:
	if move_bar != null and move_bar.visible:
		_cancel_move_preview()
	_pending_move = {}
	Game.select_army("")
	sel.clear()
	StackSelector.close_all(self)

func _after_turn(res: Dictionary) -> void:
	reset_tap_state()
	_queue_refresh()
	var me := Game.active_player
	fx.turn_banner(GS.date_string(Game.state))
	for r in res.get("battles", []):
		if not FogUI.battle_visible(Game.state, r):
			continue
		var att_side: bool = me in r["attackers"]["owners"]
		fx.battle(str(r["pid"]), (r["winner"] == "attacker") == att_side)
	var notes := Game.notes_this_turn(me)
	var shown := 0
	for n in notes:
		if shown >= 4:
			break
		if n["cat"] in ["battle", "diplomacy", "war", "economy", "tech", "construction", "politics", "uprising", "disaster", "objective", "military", "world"]:
			toast(NoteFmt.text(Game.state, n), NoteFmt.category_icon(n["cat"]), 4.0)
			shown += 1
	Hints.show_next(self)
	# battle reports for the player
	var mine: Array = []
	for r in res.get("battles", []):
		if me in r["attackers"]["owners"] or me in r["defenders"]["owners"]:
			mine.append(r)
	if not mine.is_empty():
		Audio.sfx("clash")
		BattleReportView.show_reports(overlay_layer, Game.state, mine, func() -> void: _after_battles())
	else:
		_after_battles()

func _after_battles() -> void:
	if bool(Game.state.get("game_over", false)):
		_show_end_screen()
		return
	_show_pending_requests()
	_show_pending_events()

func _show_pending_requests() -> void:
	var pend: Array = Game.state["pending_requests"]
	for r in pend:
		if r["to"] == Game.active_player and not r.get("shown", false):
			r["shown"] = true
			DiplomacyPrompts.show_request(overlay_layer, r)
			return

func _show_pending_events() -> void:
	var evs := Game.pending_events()
	if evs.is_empty():
		return
	EventDialog.show_event(overlay_layer, Game.state, evs[0], func() -> void:
		_queue_refresh()
		_show_pending_events())

func _show_end_screen() -> void:
	EndScreen.show_end(self)

## Android back button: dismiss panels first, otherwise open the pause menu (never quits mid-campaign).
func on_back_requested() -> void:
	if overlay_layer.get_child_count() > 0:
		Dialogs.dismiss_top(overlay_layer)   # explicit-answer modals (events, proposals, battle reports) ignore back
		return
	if ContextPopup.close_all(self) or StackSelector.close_all(self):
		return
	if hud.detail.visible:
		hud.close_detail()
	elif mode_strip.visible:
		mode_strip.visible = false
		_sync_chrome_visibility()
	elif move_bar.visible:
		_cancel_move_preview()
	elif open_sheet_name != "":
		close_sheets()
	elif Game.selected_army != "":
		Game.selected_army = ""   # back first drops the army selection (and its panel), then the province panel, then opens the menu
		sel.clear()
		_queue_refresh()
	elif province_panel != null and province_panel.visible:
		province_panel.dismiss()
		cmap.select("")
	else:
		_open_menu()

func _open_menu() -> void:
	PauseMenu.show_menu(overlay_layer, self)
