extends Node
## Screenshots of the Organizations tab (list, member detail, non-member detail), the country badge and the call-to-arms prompt.
## xvfb-run -a -s "-screen 0 2560x1440x24" godot --path . --rendering-driver opengl3 --resolution 854x393 res://tests/ui_orgs_shot.tscn -- /tmp/claude-0/ui_orgs [en|tr]

func _snap(path: String) -> void:
	OS.low_processor_usage_mode = false
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/claude-0/ui_orgs"
	var lang := args[1] if args.size() > 1 else "en"
	Settings.set_value("language", lang, false)
	Loc.set_language(lang)
	Layout.override_mobile = true
	Layout.override_dpi = 420.0
	Layout.install(get_window())
	get_tree().root.theme = UI.theme()
	Defs.load_geometry()
	Settings.set_value("animations", false, false)
	Settings.set_value("tutorial_done", true, false)
	Game.new_game("modern_world", "DEU", "normal", 5)
	var camp: Control = load("res://scenes/campaign/campaign.tscn").instantiate()
	add_child(camp)
	await get_tree().create_timer(0.8).timeout
	var cs := camp as CampaignScreen
	cs.open_sheet("country")
	await get_tree().create_timer(0.4).timeout
	await _snap(out + "_country.png")
	(cs.sheets["country"] as Sheet).scroller.scroll_vertical = 600
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_country_badge.png")
	cs.close_sheets()
	cs.open_sheet("diplomacy")
	await get_tree().create_timer(0.3).timeout
	var sh: Sheet = cs.sheets["diplomacy"]
	sh.select_tab("orgs")
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_list.png")
	PanelsOrgs.focus_org = "nato"
	sh.refresh()
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_member.png")
	PanelsOrgs.focus_org = "brics"
	sh.refresh()
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_nonmember.png")
	PanelsOrgs.focus_org = "un"
	sh.refresh()
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_un.png")
	PanelsOrgs.focus_org = ""
	cs.close_sheets()
	DiplomacyPrompts.show_request(cs.overlay_layer, {"id": "x", "from": "POL", "to": "DEU", "action": "org_defend", "params": {"war": "W1", "org": "nato"}, "turn": 1})
	await get_tree().create_timer(0.4).timeout
	await _snap(out + "_call.png")
	get_tree().quit()
