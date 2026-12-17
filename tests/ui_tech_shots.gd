extends Node
## Screenshots of the technology sheet (overview, branch tab, detail dialog, unit recruit list). Run under Xvfb:
## ui_tech_shots.tscn -- <outprefix> [lang] [touch=1] [size=WxH] [scenario=id:TAG]

var out := "/tmp/claude-0/techui"
var scen := "early_modern"
var player := "FRA"

func _snap(name: String) -> void:
	OS.low_processor_usage_mode = false
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s_%s.png" % [out, name])
	print("saved ", name)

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
	Layout.install(get_window())
	get_tree().root.theme = UI.theme()
	Defs.load_geometry()
	Settings.set_value("animations", false, false)
	Settings.set_value("tutorial_done", true, false)
	Settings.set_value("text_scale", 1.0, false)
	Game.new_game(scen, player, "normal", 5, [], "world")
	var camp: Control = load("res://scenes/campaign/campaign.tscn").instantiate()
	add_child(camp)
	await get_tree().create_timer(0.6).timeout
	var cs := camp as CampaignScreen
	var c: Dictionary = Game.pc()
	c["gold"] = 3000.0
	for br in ["economic", "administration"]:
		var rec := TechInfo.recommend(Game.state, Game.active_player, br)
		if not rec.is_empty():
			TechSystem.start_research(Game.state, Game.active_player, str(rec["tid"]))
	for i in 3:
		TechSystem.process_turn(Game.state, Game.active_player)
	cs.open_sheet("technology")
	var sh: Sheet = cs.sheets["technology"]
	await _snap("overview")
	for sc in sh.find_children("*", "ScrollContainer", true, false):
		(sc as ScrollContainer).scroll_vertical = 100000
	await _snap("overview_end")
	sh.select_tab("military")
	for sc in sh.find_children("*", "ScrollContainer", true, false):
		(sc as ScrollContainer).scroll_vertical = 0
	await _snap("branch")
	for sc in sh.find_children("*", "ScrollContainer", true, false):
		(sc as ScrollContainer).scroll_vertical = 100000
	await _snap("branch_end")
	for tid in ["infantry_tactics_3", "infantry_tactics_4", "artillery_2", "legal_reform_a", "centralization_3"]:
		if Defs.techs.has(tid):
			PanelsTech._tech_dialog(cs, sh, tid)
			await _snap("detail_" + tid)
			for ch in cs.overlay_layer.get_children():
				ch.queue_free()
	get_tree().quit()
