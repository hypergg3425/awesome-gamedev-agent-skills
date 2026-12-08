extends Node
## Rasterises the downloaded Commons originals (SVG/PNG/JPG) into assets/flags/*.png (longest side <= 256 px, native aspect).
## Usage: godot --headless --path . res://tools/flags/verify/rasterize.tscn -- <jobs.json>
## jobs.json: [{"src": "/abs/original", "dst": "res://assets/flags/x.png"}, ...]; writes <jobs.json>.result with {dst: [w, h, ok]}.
const MAX_SIDE := 256

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var jobs: Array = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var result := {}
	for j in jobs:
		var src := str(j["src"])
		var dst := ProjectSettings.globalize_path(str(j["dst"]))
		var img := Image.new()
		var ok := false
		if src.to_lower().ends_with(".svg"):
			var buf := FileAccess.get_file_as_bytes(src)
			if img.load_svg_from_buffer(buf, 1.0) == OK and img.get_width() > 0:
				var sc := float(MAX_SIDE) / float(maxi(img.get_width(), img.get_height()))
				ok = img.load_svg_from_buffer(buf, sc) == OK
		else:
			img = Image.load_from_file(src)
			ok = img != null and not img.is_empty()
			if ok and maxi(img.get_width(), img.get_height()) > MAX_SIDE:
				var sc2 := float(MAX_SIDE) / float(maxi(img.get_width(), img.get_height()))
				img.resize(maxi(roundi(img.get_width() * sc2), 1), maxi(roundi(img.get_height() * sc2), 1), Image.INTERPOLATE_LANCZOS)
		if ok:
			img.convert(Image.FORMAT_RGBA8)
			DirAccess.make_dir_recursive_absolute(dst.get_base_dir())
			ok = img.save_png(dst) == OK
		result[str(j["dst"])] = [img.get_width() if img != null else 0, img.get_height() if img != null else 0, ok]
	var f := FileAccess.open(args[0] + ".result", FileAccess.WRITE)
	f.store_string(JSON.stringify(result))
	get_tree().quit()
