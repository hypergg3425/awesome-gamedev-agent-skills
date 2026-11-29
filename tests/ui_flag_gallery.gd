extends Node
## Flag gallery: renders every flag of data/flags.json (large and 46x31) as contact sheets for visual review.
## Usage: xvfb-run -a godot --path . --rendering-driver opengl3 res://tests/ui_flag_gallery.tscn -- /tmp/flags [per_page]
## Writes <dir>/flags_<n>.png. Also works headless (software rasteriser): the sheets are composed in Images.

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := args[0] if args.size() > 0 else "/tmp/flag_gallery"
	var per := int(args[1]) if args.size() > 1 else 60
	DirAccess.make_dir_recursive_absolute(dir)
	var ids: Array = FlagLib.library().keys()
	ids.sort()
	var cols := 10
	var cw := 128
	var ch := 112
	var page := 0
	var i := 0
	while i < ids.size():
		var n := mini(per, ids.size() - i)
		var rows := ceili(float(n) / cols)
		var sheet := Image.create_empty(cols * cw, rows * ch, false, Image.FORMAT_RGBA8)
		sheet.fill(Color(0.08, 0.12, 0.2))
		for k in n:
			var id: String = ids[i + k]
			var big := FlagLib.render_image({"ref": id}, Color.GRAY, 108, 72)
			var small := FlagLib.render_image({"ref": id}, Color.GRAY, 46, 31)
			var o := Vector2i((k % cols) * cw + 8, (k / cols) * ch + 4)
			sheet.blend_rect(big, Rect2i(0, 0, 108, 72), o)
			sheet.blend_rect(small, Rect2i(0, 0, 46, 31), o + Vector2i(0, 76))
			var kind := str(FlagLib.library()[id].get("kind", ""))
			sheet.fill_rect(Rect2i(o.x + 56, o.y + 80, 8, 8), {"historical": Color(0.3, 0.8, 0.4), "heraldic_approx": Color(0.9, 0.7, 0.2), "generic": Color(0.6, 0.6, 0.6)}.get(kind, Color.RED))
		sheet.save_png("%s/flags_%d.png" % [dir, page])
		print("saved %s/flags_%d.png (%d flags)" % [dir, page, n])
		page += 1
		i += n
	get_tree().quit()
