extends Node
## Map render cost probe (software GL under Xvfb: a RELATIVE proxy, absolute numbers are not phone numbers).
##   xvfb-run -a -s "-screen 0 2000x900x24" godot --path . --rendering-driver opengl3 --resolution 2000x900 res://tests/render_probe.tscn -- [perf=low|balanced|high] [set=extended] [frames=40] [shot=/path/prefix]
## Prints per state: mean wall ms per frame, draw calls, primitives, objects, node count, frames in which the RenderingServer wanted a redraw while nothing moved.

var args := {}

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	Settings.set_value("language", "en", false)
	Loc.set_language("en")
	Layout.install(get_window())
	get_tree().root.theme = UI.theme()
	Settings.set_value("animations", args.get("anim", "1") == "1", false)
	if args.has("perf"):
		Settings.set_value("performance", args["perf"], false)
	Defs.default_map_set = args.get("set", "extended")
	Game.new_game(args.get("scenario", "modern_world"), args.get("country", "FRA"), "normal", 5)
	for i in 3:
		TurnManager.end_turn(Game.state)
	var t0 := Time.get_ticks_msec()
	var camp: Control = load("res://scenes/campaign/campaign.tscn").instantiate()
	add_child(camp)
	await get_tree().create_timer(1.0).timeout
	print("RP load_ms=%d" % (Time.get_ticks_msec() - t0 - 1000))
	var cs := camp as CampaignScreen
	for c in cs.overlay_layer.get_children():
		c.queue_free()
	cs.close_sheets()
	cs.province_panel.dismiss()
	print("RP tier=%s lowproc=%s anim=%s ocean=%s fps=%d" % [PerfProfile.tier(), OS.low_processor_usage_mode, PerfProfile.ocean_animated(), cs.mapview.ocean_mat.shader.code.substr(0, 24).replace("\n", " "), Engine.max_fps])
	var n := int(args.get("frames", 40))
	var views := {"world": [0.0, Vector2.ZERO], "mid": [1.8, Vector2(100, -520)], "high": [4.2, Vector2(100, -520)]}
	for name in ["world", "mid", "high"]:
		var v: Array = views[name]
		if name == "world":
			cs.mapview.fit_world()
		else:
			cs.mapview.focus_on(v[1], v[0], false)
		await _measure(cs, "idle_" + name, n, false)
		if args.has("shot"):
			var img := get_viewport().get_texture().get_image()
			img.save_png("%s_%s.png" % [args["shot"], name])
	cs.mapview.focus_on(Vector2(100, -520), 1.8, false)
	await _measure(cs, "pan_mid", n, true)
	if args.get("layers", "0") == "1":
		await _layers(cs)
	get_tree().quit(0)

func _measure(cs: CampaignScreen, label: String, n: int, pan: bool) -> void:
	for i in 6:
		await get_tree().process_frame
	var changed := 0
	var t_sum := 0.0
	var dc := 0
	var prim := 0
	var obj := 0
	var proc := 0.0
	var ov_us := 0
	for i in n:
		if pan:
			var mv := cs.mapview
			mv.center += Vector2(6.0, 3.0 if i % 2 == 0 else -3.0) / mv.zoom
			mv.moving = true
			mv._apply_camera()
		elif RenderingServer.has_changed():
			changed += 1
		var t := Time.get_ticks_usec()
		if OS.low_processor_usage_mode and not RenderingServer.has_changed():
			await get_tree().process_frame   # nothing to draw: the engine sleeps (that is the point of the idle mode)
		else:
			await RenderingServer.frame_post_draw
		t_sum += float(Time.get_ticks_usec() - t)
		dc += int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		prim += int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		obj += int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))
		proc += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		ov_us += cs.mapview.overlay.last_draw_usec
	cs.mapview.moving = false
	print("RP %-10s frame_ms=%.1f draw_calls=%d prims=%d objs=%d process_ms=%.2f nodes=%d redraw_wanted_idle=%d/%d vram_mb=%.0f overlay_cpu_ms=%.2f" % [label, t_sum / n / 1000.0, dc / n, prim / n, obj / n, proc / n,
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), changed, n, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, float(ov_us) / n / 1000.0])

## Draw calls with one layer hidden at a time (attribution), at world zoom and at mid zoom.
func _layers(cs: CampaignScreen) -> void:
	var mv := cs.mapview
	var items := {"ocean": mv.world.get_child(0), "water": mv.water_layer, "land": mv.land_mesh, "provinces": mv.province_mesh, "lakes": mv.lake_mesh,
		"relief": mv.relief_layer, "borders": mv.border_layer, "border_lines": mv.border_lines, "features": mv.feature_layer, "overlay": mv.overlay}
	for zname in ["world", "mid"]:
		if zname == "world":
			mv.fit_world()
		else:
			mv.focus_on(Vector2(100, -520), 1.8, false)
		for k in items:
			var node: CanvasItem = items[k]
			var was := node.visible
			node.visible = false
			await _measure(cs, "hide_%s_%s" % [k, zname], 8, false)
			node.visible = was
		var hid: Array = []
		for ch in cs.get_children():
			if ch != mv and ch is CanvasItem:
				hid.append(ch)
				(ch as CanvasItem).visible = false
		await _measure(cs, "hide_ui_" + zname, 8, false)
		for ch in hid:
			(ch as CanvasItem).visible = true
