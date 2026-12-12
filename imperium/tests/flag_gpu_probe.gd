extends Node
## Real-renderer probe (xvfb, opengl3): flags drawn once must stay visible after the FlagLib cache is churned by other lists.
## Usage: xvfb-run -a godot --rendering-driver opengl3 res://tests/flag_gpu_probe.tscn

func _ready() -> void:
	get_window().size = Vector2i(800, 400)
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.1, 0.4)
	bg.size = Vector2(800, 400)
	add_child(bg)
	var tr_ := FlagView.make({"ref": "tur"}, Color.RED, Vector2(160, 107))
	tr_.position = Vector2(20, 20)
	add_child(tr_)
	await get_tree().process_frame
	await get_tree().process_frame
	var before := get_viewport().get_texture().get_image()
	var ids: Array = FlagLib.library().keys()
	for i in FlagLib.MAX_CACHE + 40:
		FlagLib.texture({"ref": ids[i % ids.size()]}, Color.GRAY, 20 + i % 90, 14 + i % 50)
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var diff := 0.0
	var n := 0
	for y in range(30, 120, 3):
		for x in range(30, 170, 3):
			var a := before.get_pixel(x, y)
			var b := img.get_pixel(x, y)
			diff += absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)
			n += 1
	var white := diff / float(n) > 0.05 or _uniform(img)
	print("PROBE mean_diff=%.4f white=%s" % [diff / float(n), white])
	img.save_png("/tmp/claude-0/aa/probe.png")
	get_tree().quit(1 if white else 0)

static func _uniform(img: Image) -> bool:
	var first := img.get_pixel(40, 40)
	for y in range(30, 120, 5):
		for x in range(30, 170, 5):
			if absf(img.get_pixel(x, y).r - first.r) + absf(img.get_pixel(x, y).g - first.g) > 0.1:
				return false
	return true
