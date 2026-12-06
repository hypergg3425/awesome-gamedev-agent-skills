class_name ToastStack
extends VBoxContainer
## The single toast layer of the campaign screen. Every toast sits on its own opaque plate (Toast style); an identical
## message that is already visible only refreshes its timer instead of stacking a second copy, at most MAX_VISIBLE are
## shown (oldest dropped at once, never half-faded on top of the new ones) and each fades out by itself.

const MAX_VISIBLE := 3
const FADE := 0.25

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 6)

func show_toast(text: String, icon: String, seconds: float) -> PanelContainer:
	for c in get_children():
		if c.get_meta("text", "") == text and not c.is_queued_for_deletion():
			_arm(c as PanelContainer, seconds)
			return c as PanelContainer
	var pc := PanelContainer.new()
	pc.theme_type_variation = "Toast"
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.set_meta("text", text)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(UI.icon_rect(icon, 26, UI.GOLD_LIGHT))
	var l := UI.label(text, "Value")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(l)
	pc.add_child(h)
	add_child(pc)
	while get_child_count() > MAX_VISIBLE:
		var old := get_child(0)
		remove_child(old)
		old.queue_free()
	_arm(pc, seconds)
	return pc

func _arm(pc: PanelContainer, seconds: float) -> void:
	if pc.has_meta("tween"):
		var old: Tween = pc.get_meta("tween")
		if old.is_valid():
			old.kill()
	pc.modulate.a = 1.0
	var tw := pc.create_tween()
	tw.tween_interval(seconds)
	if Anim.enabled():
		tw.tween_property(pc, "modulate:a", 0.0, FADE)
	tw.tween_callback(func() -> void:
		if is_instance_valid(pc):
			remove_child(pc)
			pc.queue_free())
	pc.set_meta("tween", tw)
