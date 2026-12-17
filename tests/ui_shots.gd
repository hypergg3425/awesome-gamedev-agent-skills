extends Node
## Renders the main screens and saves PNGs (run under Xvfb). Usage: ui_shots.tscn -- <outprefix> [lang] [touch=1] [size=WxH scenario=id:TAG only=campaign,province_info,sheet_politics,country,...]

var out := "/tmp/claude-0/ui"

var only: Array = []
var scen := "early_modern"
var player := "FRA"
var scope := "world"

func _want(name: String) -> bool:
	if name.begins_with("tutorial_") or name == "advisor_build" or name == "advisor_build_roi":
		return name in only or ("tutorial" in only and name.begins_with("tutorial_"))
	return only.is_empty() or name in only or (name == "scope_ghost" and "scope_frontier" in only)

func _snap(name: String) -> void:
	if not _want(name):
		return
	OS.low_processor_usage_mode = false   # an idle screen would otherwise never reach frame_post_draw
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s_%s.png" % [out, name])
	print("saved ", name, " ", img.get_size())

func _show(scene: Node) -> void:
	for c in get_children():
		c.queue_free()
	add_child(scene)

func _battle(cs: CampaignScreen, naval := false) -> void:
	BattleReportView.show_reports(cs.overlay_layer, Game.state, [UiFixtures.battle_report(Game.state, Game.active_player, naval)], func() -> void: pass)

## Regional scope: zoom to the edge of the theatre (inner province next to the frozen backdrop) with a fogged last-known army token.
func _scope_frontier(cscr: CampaignScreen) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var edge := ""
	var dist := 0.0
	for pid in Defs.province_ids:
		if bool(s["provinces"][pid].get("outer", false)):
			continue
		for nb in Defs.neighbors(pid):
			if bool(s["provinces"][nb].get("outer", false)):
				var cap: Array = Defs.provinces[str(s["countries"][me]["capital"])]["centroid"]
				var c: Array = Defs.provinces[pid]["centroid"]
				if edge == "" or Vector2(c[0], c[1]).distance_to(Vector2(cap[0], cap[1])) < dist:
					edge = pid
					dist = Vector2(c[0], c[1]).distance_to(Vector2(cap[0], cap[1]))
				break
	print("frontier province ", edge)
	if edge == "":
		return
	var vis := VisionSystem.visible_set(s, me)
	var foe := ""
	for cid in GS.alive_countries(s):
		if cid != me and cid != "REB" and not bool(s["countries"][cid].get("outer", false)):
			foe = cid
			break
	var spot := ""
	for pid in Defs.province_ids:
		if not vis.has(pid) and not bool(s["provinces"][pid].get("outer", false)) and not Defs.province_ids.is_empty():
			var d: Vector2 = Vector2(Defs.provinces[pid]["centroid"][0], Defs.provinces[pid]["centroid"][1]) - Vector2(Defs.provinces[edge]["centroid"][0], Defs.provinces[edge]["centroid"][1])
			if d.length() < 400.0:
				spot = pid
				break
	if foe != "" and spot != "":
		var aid := MilitarySystem.create_army(s, foe, spot, {"riflemen": 4.0})
		GS.armies_dirty(s)
		var mem: Dictionary = s.get("intel", {}).get(me, {"seen": {}, "ghosts": {}})
		mem["ghosts"][aid] = {"pid": spot, "owner": foe, "naval": false, "turn": int(s["turn"])}
		if not s.has("intel"):
			s["intel"] = {}
		s["intel"][me] = mem
	print("ghost spot ", spot, " foe ", foe)
	cscr.mapview.focus_on(Vector2(Defs.provinces[edge]["centroid"][0], Defs.provinces[edge]["centroid"][1]), 4.0, false)
	cscr.cmap.refresh()
	await get_tree().create_timer(0.4).timeout
	await _snap("scope_frontier")
	if spot != "":
		cscr.mapview.focus_on(Vector2(Defs.provinces[spot]["centroid"][0], Defs.provinces[spot]["centroid"][1]), 3.0, false)
		await get_tree().create_timer(0.4).timeout
		await _snap("scope_ghost")

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	if args.size() > 1:
		Settings.set_value("language", args[1], false)
		Loc.set_language(args[1])
	for a in args.slice(2):
		if a == "touch=1":
			Layout.override_mobile = true
			Layout.override_dpi = 420.0
		elif a.begins_with("size="):
			var p := a.get_slice("=", 1).split("x")
			get_window().size = Vector2i(int(p[0]), int(p[1]))
		elif a.begins_with("scenario="):
			scen = a.get_slice("=", 1).get_slice(":", 0)
			player = a.get_slice("=", 1).get_slice(":", 1)
		elif a.begins_with("scope="):
			scope = a.get_slice("=", 1)
		elif a.begins_with("only="):
			only = a.get_slice("=", 1).split(",", false)
	Layout.install(get_window())
	get_tree().root.theme = UI.theme()
	Defs.load_geometry()
	Settings.set_value("animations", false, false)
	Settings.set_value("tutorial_done", true, false)
	Settings.set_value("text_scale", 1.0, false)
	var menu: Control = load("res://scenes/menus/main_menu.tscn").instantiate()
	_show(menu)
	await _snap("menu")
	Nav.mode = "new"
	var sel: Control = load("res://scenes/menus/scenario_select.tscn").instantiate()
	_show(sel)
	await _snap("scenarios")
	Nav.scenario_id = scen
	var cs: Control = load("res://scenes/menus/country_select.tscn").instantiate()
	_show(cs)
	await get_tree().create_timer(0.3).timeout
	await _snap("country")
	if _want("country_scope") and is_instance_valid(cs.scope_box):
		for sc in cs.find_children("*", "ScrollContainer", true, false):
			(sc as ScrollContainer).ensure_control_visible(cs.scope_info)
		await get_tree().create_timer(0.2).timeout
		await _snap("country_scope")
	if _want("country_opts"):
		for sc in cs.find_children("*", "ScrollContainer", true, false):
			(sc as ScrollContainer).scroll_vertical = 100000
		await get_tree().create_timer(0.2).timeout
		await _snap("country_opts")
	var r: Dictionary = Game.new_game(scen, player, "normal", 5, [], scope)
	print("new_game ", r)
	var camp: Control = load("res://scenes/campaign/campaign.tscn").instantiate()
	_show(camp)
	await get_tree().create_timer(0.6).timeout
	await _snap("campaign")
	var cscr := camp as CampaignScreen
	if "advisor_build" in only:   # the advisor's tip taken: the province's Build tab with the suggested building highlighted (explicit only=)
		Game.pc()["gold"] = 3000.0
		cscr.update_hud()
		if not cscr.advisor.sug.is_empty():
			cscr._on_advisor_go(cscr.advisor.sug)
		await get_tree().create_timer(0.4).timeout
		await _snap("advisor_build")
		if _want("advisor_build_roi") and cscr.province_panel.body.get_parent() is ScrollContainer:   # the same list scrolled to the cost / ROI lines of the first row
			(cscr.province_panel.body.get_parent() as ScrollContainer).scroll_vertical += 70
			await _snap("advisor_build_roi")
	if "tutorial" in only:   # every tutorial step as the first-time player sees it (explicit only=)
		Settings.set_value("tutorial_done", false, false)
		Tutorial.start(cscr, true)
		for i in Tutorial.STEPS.size():
			await get_tree().create_timer(0.5).timeout
			await _snap("tutorial_%02d" % (i + 1))
			for n in cscr.get_children():
				if n is Tutorial:
					(n as Tutorial).advance()
		Settings.set_value("tutorial_done", true, false)
	for sh in ["country", "economy", "military", "diplomacy", "technology", "politics", "objectives", "events", "espionage"]:
		cscr.open_sheet(sh)
		await _snap("sheet_" + sh)
	cscr.close_sheets()
	if _want("scope_frontier"):
		await _scope_frontier(cscr)
	cscr.select_province(Game.pc().get("capital", ""))
	await _snap("province_info")
	cscr.province_panel.tab = "build"
	cscr.province_panel.refresh()
	await _snap("province_build")
	cscr.province_panel.tab = "army"
	cscr.province_panel.refresh()
	await _snap("province_army")
	cscr.province_panel.dismiss()
	var dlg_shots := {
		"dialog_settings": func() -> void: SettingsPanel.show_dialog(cscr.overlay_layer),
		"dialog_load": func() -> void: SaveLoadDialog.show_load(cscr.overlay_layer, func() -> void: pass),
		"dialog_event": func() -> void: EventDialog.show_event(cscr.overlay_layer, Game.state, {"id": Defs.events.keys()[0], "uid": "shot", "cid": Game.active_player, "pid": "", "other": ""}, func() -> void: pass),
		"dialog_battle": func() -> void: _battle(cscr),
		"dialog_naval": func() -> void: _battle(cscr, true),
		"dialog_proposal": func() -> void: DiplomacyPrompts.show_request(cscr.overlay_layer, UiFixtures.proposal(Game.state, Game.active_player)),
	}
	for k in dlg_shots:
		if _want(k):
			(dlg_shots[k] as Callable).call()
			await _snap(k)
			for c in cscr.overlay_layer.get_children():
				c.queue_free()
	cscr.set_map_mode("economic")
	cscr.mapview.focus_on(Vector2(100, -520), 3.6, false)
	await _snap("map_economic")
	cscr.set_map_mode("diplomatic")
	await _snap("map_diplomatic")
	cscr.set_map_mode("political")
	var sc2: Control = load("res://scenes/menus/credits.tscn").instantiate()
	_show(sc2)
	await _snap("credits")
	var ed: Control = load("res://scenes/editor/editor.tscn").instantiate()
	_show(ed)
	await get_tree().create_timer(0.5).timeout
	await _snap("editor")
	get_tree().quit(0)
