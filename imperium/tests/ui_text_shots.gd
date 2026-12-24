extends Node
## Screenshots for the diplomacy / embassy, technology and espionage sheets (alignment audit).
## xvfb-run -a godot --path . --resolution 854x393 tests/ui_text_shots.tscn -- <outprefix> [en|tr] [touch=1]

func _snap(path: String) -> void:
	OS.low_processor_usage_mode = false
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/claude-0/text_shot"
	var lang := args[1] if args.size() > 1 else "tr"
	Settings.set_value("language", lang, false)
	Loc.set_language(lang)
	if args.has("touch=1"):
		Layout.override_mobile = true
		Layout.override_dpi = 420.0
	Layout.install(get_window())
	get_tree().root.theme = UI.theme()
	Defs.load_geometry()
	Settings.set_value("animations", false, false)
	Settings.set_value("tutorial_done", true, false)
	Game.new_game("early_modern", "FRA", "normal", 5)
	var camp: Control = load("res://scenes/campaign/campaign.tscn").instantiate()
	add_child(camp)
	await get_tree().create_timer(0.8).timeout
	var cs := camp as CampaignScreen
	cs.open_sheet("diplomacy")
	await get_tree().create_timer(0.3).timeout
	var sh: Sheet = cs.sheets["diplomacy"]
	await _snap(out + "_dip_list.png")
	var other := ""
	for cid in GS.alive_countries(Game.state):
		if cid != Game.active_player and cid != "REB":
			other = str(cid)
			break
	PanelsDiplomacy.focus_cid = other
	sh.refresh()
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_dip_detail.png")
	PanelsDiplomacy.focus_cid = ""
	cs.close_sheets()
	cs.open_sheet("technology")
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_tech.png")
	var tsh: Sheet = cs.sheets["technology"]
	tsh.select_tab("military")
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_tech_branch.png")
	tsh.scroller.scroll_vertical = 230
	await _snap(out + "_tech_branch2.png")
	cs.close_sheets()
	Game.pc()["gold"] = 5000.0
	for cid in GS.alive_countries(Game.state).slice(0, 4):
		if cid != Game.active_player and cid != "REB":
			Game.cmd_spy_build(str(cid))
	cs.open_sheet("espionage")
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_spy.png")
	var ssh: Sheet = cs.sheets["espionage"]
	ssh.scroller.scroll_vertical = 150
	await _snap(out + "_spy2.png")
	ssh.scroller.scroll_vertical = 100000
	await _snap(out + "_spy3.png")
	get_tree().quit()
