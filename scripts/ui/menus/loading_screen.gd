class_name LoadingScreen
extends RefCounted
## Full-screen "loading" cover shown while a campaign scene starts: one of four engraved backgrounds plus a gameplay tip.

const TIP_COUNT := 12

static func show(tree: SceneTree, seed_value: int = -1) -> void:
	if tree.root.has_node("LoadingCover"):
		return
	var n := seed_value if seed_value >= 0 else int(Time.get_ticks_msec())
	var layer := CanvasLayer.new()
	layer.name = "LoadingCover"
	layer.layer = 110
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(root)
	var tex := load("res://assets/backgrounds/loading_%d.png" % (n % 4 + 1)) as Texture2D
	var bg := TextureRect.new()
	bg.texture = tex
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	root.add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.07, 0.14, 0.45)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	box.offset_left = 40
	box.offset_right = -40
	box.offset_top = -170
	box.offset_bottom = -40
	box.add_theme_constant_override("separation", 8)
	root.add_child(box)
	box.add_child(UI.label(Loc.t("LOAD_TITLE"), "Heading", 1))
	box.add_child(UI.label(Loc.t("LOAD_TIP_%d" % (n / 4 % TIP_COUNT + 1)), "Small", 1, true))
	tree.root.add_child(layer)
	var tw := layer.create_tween()
	tw.tween_interval(0.9)
	tw.tween_property(root, "modulate:a", 0.0, 0.3)
	tw.tween_callback(layer.queue_free)
