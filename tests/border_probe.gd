extends Node
## Pixel proof that the border meshes draw the per-entry class (province / country / front / frontier), on whatever GL driver runs this.
## Only every 7th border entry is a CLS_FRONTIER (amber), the rest CLS_HIDDEN, so amber pixels exist only if the id in the vertex colour
## reaches the shader (it was lost once: packed arrays appended through a cast are copies, every border then read the class of entry 0).
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 res://tests/border_probe.tscn -- [shot=/path/prefix]
## Exit code 0 = amber frontier lines drawn, and none when every entry is hidden.

var args := {}

func _snap(tag: String) -> Image:
	OS.low_processor_usage_mode = false
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if args.has("shot"):
		img.save_png("%s_%s.png" % [args["shot"], tag])
	return img

func _amber(img: Image) -> int:
	var n := 0
	for y in range(0, 720, 2):
		for x in range(0, 1280, 2):
			var c := img.get_pixel(x, y)
			if c.r > 0.9 and c.g > 0.7 and c.g < 0.88 and c.b < 0.45:
				n += 1
	return n

## Blue-ish river pixels (rivers are drawn in a desaturated blue with a dark halo).
func _blue(img: Image) -> int:
	var n := 0
	for y in range(0, 720, 2):
		for x in range(0, 1280, 2):
			var c := img.get_pixel(x, y)
			if c.b > c.r + 0.12 and c.b > 0.45 and c.g > c.r:
				n += 1
	return n

## Centre of the first river polyline (world units).
func _river_spot(mv: MapView) -> Vector2:
	for r in mv.feature_layer.rivers:
		var pts: PackedVector2Array = r["pts"]
		if pts.size() > 3:
			return pts[pts.size() / 2]
	return mv.bounds.get_center()

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	Defs.use_map_set("classic")
	var geom := Defs.load_geometry()
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.size = Vector2(1280, 720)
	add_child(bg)
	var mv := MapView.new()
	mv.size = Vector2(1280, 720)
	add_child(mv)
	mv.setup(geom, Defs.map_meta)
	for c in mv.world.get_children():
		if c != mv.border_lines and c != mv.border_lines.frontier_pass():
			c.visible = false
	mv.overlay.visible = false
	mv.focus_on(mv.bounds.get_center(), 1.2, false)
	if args.get("legacy", "0") == "1":   # the old order (frontier under the rivers), for the before/after numbers in docs
		mv.border_lines._mat.set_shader_parameter("frontier_mode", 0.0)
		mv.border_lines.frontier_pass().visible = false
	var classes := PackedByteArray()
	classes.resize(geom.borders.size())
	classes.fill(BorderLines.CLS_HIDDEN)
	mv.set_border_classes(classes)
	var none := _amber(await _snap("hidden"))
	for k in classes.size():
		if k % 7 == 0:
			classes[k] = BorderLines.CLS_FRONTIER
	mv.set_border_classes(classes)
	var some := _amber(await _snap("frontier"))
	print("BP amber pixels: all hidden=%d, every 7th entry frontier=%d" % [none, some])
	# frontier over rivers: every entry is a frontier line; the river layer is switched off, then on. Rivers follow province borders, so
	# wherever one runs the blue river line used to cover the amber frontier line (the frontier pass is drawn above the rivers).
	classes.fill(BorderLines.CLS_FRONTIER)
	mv.set_border_classes(classes)
	mv.focus_on(_river_spot(mv), 3.0, false)
	mv.feature_layer.visible = false
	var dry := _amber(await _snap("frontier_dry"))
	mv.feature_layer.visible = true
	mv.feature_layer.refresh_zoom()
	var wet := _amber(await _snap("frontier_rivers"))
	mv.border_lines.visible = false
	mv.border_lines.frontier_pass().visible = false
	var river_px := _blue(await _snap("rivers_only"))
	print("BP frontier over rivers: amber without rivers=%d, with rivers=%d (%.1f%%), river pixels=%d" % [dry, wet, 100.0 * float(wet) / maxf(float(dry), 1.0), river_px])
	var keeps := wet >= int(0.97 * float(dry))
	get_tree().quit(0 if none == 0 and some > 100 and river_px > 50 and keeps else 1)
