extends Node
## Icon gallery: renders every assets/icons/*.svg in a labelled grid (64, 32 and 24 px, gold on navy) and the unit roundels, as PNG pages for visual review.
## Usage: xvfb-run -a -s "-screen 0 1400x900x24" godot --path . --rendering-driver opengl3 res://tests/ui_icon_gallery.tscn -- /tmp/icons [prefix,prefix,...]
## Pages are written to <dir>/icons_<n>.png (one page per 40 icons, grouped by prefix); optional prefixes restrict the set (b_,unit_,t_,terrain_ ...).

const COLS := 8
const PER_PAGE := 40
const GOLD := Color("e6c876")

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := args[0] if args.size() > 0 else "/tmp/icon_gallery"
	var prefixes: PackedStringArray = PackedStringArray(args[1].split(",")) if args.size() > 1 else PackedStringArray()
	DirAccess.make_dir_recursive_absolute(dir)
	var ids: Array = []
	for f in DirAccess.get_files_at("res://assets/icons"):
		if f.ends_with(".svg"):
			var id := f.get_basename()
			if prefixes.is_empty() or _has_prefix(id, prefixes):
				ids.append(id)
	ids.sort()
	var page := 0
	var i := 0
	while i < ids.size():
		await _render_page(dir, page, ids.slice(i, i + PER_PAGE))
		page += 1
		i += PER_PAGE
	get_tree().quit()

func _has_prefix(id: String, prefixes: PackedStringArray) -> bool:
	for p in prefixes:
		if id.begins_with(p):
			return true
	return false

func _render_page(dir: String, page: int, ids: Array) -> void:
	var win := get_window()
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	win.size = Vector2i(COLS * 160 + 16, PER_PAGE / COLS * 118 + 16)
	var bg := ColorRect.new()
	bg.color = Color("14203a")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var grid := GridContainer.new()
	grid.columns = COLS
	grid.position = Vector2(8, 8)
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	bg.add_child(grid)
	for id in ids:
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(156, 114)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("0b1326")
		sb.set_corner_radius_all(4)
		cell.add_theme_stylebox_override("panel", sb)
		var v := VBoxContainer.new()
		cell.add_child(v)
		var h := HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", 10)
		var tex: Texture2D = load("res://assets/icons/%s.svg" % id)
		for px in [64, 32, 24]:
			var r := TextureRect.new()
			r.texture = tex
			r.custom_minimum_size = Vector2(px, px)
			r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r.modulate = GOLD
			h.add_child(r)
		v.add_child(h)
		var l := Label.new()
		l.text = id
		l.add_theme_font_size_override("font_size", 12)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		grid.add_child(cell)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/icons_%d.png" % [dir, page])
	print("saved %s/icons_%d.png (%d icons)" % [dir, page, ids.size()])
	bg.queue_free()
	await get_tree().process_frame
