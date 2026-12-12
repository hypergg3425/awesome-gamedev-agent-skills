extends Node
## Screenshots of the performance overlay and the Settings > Developer section (run under Xvfb, touch layout).
## xvfb-run -a -s "-screen 0 2560x1440x24" godot --path . --rendering-driver opengl3 --resolution 854x393 res://tests/ui_diag_shot.tscn -- /tmp/claude-0/ui_diag [en|tr]

func _snap(path: String) -> void:
	OS.low_processor_usage_mode = false
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("saved ", path, " ", img.get_size())

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "/tmp/claude-0/ui_diag"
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
	Game.new_game("early_modern", "FRA", "normal", 5)
	var camp: Control = load("res://scenes/campaign/campaign.tscn").instantiate()
	add_child(camp)
	await get_tree().create_timer(0.6).timeout
	var cs := camp as CampaignScreen
	await Game.end_turn_sliced(func(_p: float) -> void: pass)
	await get_tree().create_timer(0.3).timeout
	Settings.set_value("debug_overlay", true, false)
	await get_tree().create_timer(0.5).timeout
	await _snap(out + "_overlay_campaign.png")
	SettingsPanel.show_dialog(cs.overlay_layer)
	await get_tree().create_timer(0.4).timeout
	var sc: ScrollContainer = _find_scroll(cs.overlay_layer)
	var target := _find_button(cs.overlay_layer, Loc.t("SET_DEV_EXPORT"))
	if sc != null and target != null:
		sc.ensure_control_visible(target)
		sc.scroll_vertical += 60
	await get_tree().create_timer(0.3).timeout
	await _snap(out + "_settings_developer.png")
	var btn := _find_button(cs.overlay_layer, Loc.t("SET_DEV_EXPORT"))
	print("export button found: ", btn != null)
	if btn != null:
		btn.pressed.emit()
		await get_tree().create_timer(0.4).timeout
		await _snap(out + "_export_done.png")
		print("export file: ", Diag.last_export, " exists=", FileAccess.file_exists(Diag.last_export))
	get_tree().quit()

func _find_scroll(n: Node) -> ScrollContainer:
	if n is ScrollContainer:
		return n
	for c in n.get_children():
		var r := _find_scroll(c)
		if r != null:
			return r
	return null

func _find_button(n: Node, text: String) -> Button:
	if n is Button and (n as Button).text == text:
		return n
	for c in n.get_children():
		var r := _find_button(c, text)
		if r != null:
			return r
	return null
