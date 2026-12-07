class_name Sheet
extends PanelContainer
## Tabbed modal-ish panel used by every campaign screen (economy, military, diplomacy, ...).

signal closed()

var title_label: Label
var tab_bar: HBoxContainer
var tab_scroll: ScrollContainer
var head: HBoxContainer
var close_btn: Button
var _root: VBoxContainer
var _inline_tabs := false
var body: VBoxContainer
var scroller: ScrollContainer
var tabs: Array = []     # {id, button, builder}
var current := ""
var icon_id := ""
var title_key := ""

func _init(p_title_key: String = "", p_icon: String = "") -> void:
	theme_type_variation = "Sheet"
	title_key = p_title_key
	icon_id = p_icon
	var root := VBoxContainer.new()
	_root = root
	root.add_theme_constant_override("separation", 4 if Layout.is_touch_device() else 8)
	add_child(root)
	head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 6 if Layout.is_touch_device() else 10)
	root.add_child(head)
	if p_icon != "":
		head.add_child(UI.icon_rect(p_icon, 26 if Layout.is_touch_device() else 34, UI.GOLD_LIGHT))
	title_label = UI.label(Loc.t(p_title_key) if p_title_key != "" else "", "Heading")
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.clip_text = true   # a long (Turkish) title must never widen the whole sheet past the screen
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.add_child(title_label)
	close_btn = UI.icon_button("close", func() -> void: close(), Loc.t("UI_CLOSE"), Layout.tab_px())
	close_btn.name = "CloseButton"
	head.add_child(close_btn)
	tab_bar = HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 4)
	tab_scroll = TouchScroll.new()
	tab_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	tab_scroll.visible = false
	tab_scroll.add_child(tab_bar)
	root.add_child(tab_scroll)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 6 if Layout.is_touch_device() else 10)
	scroller = UI.scroll(body)
	root.add_child(scroller)
	Loc.language_changed.connect(func(_l: String) -> void: relocalize())

func relocalize() -> void:
	if title_key != "":
		title_label.text = Loc.t(title_key)
	for t in tabs:
		(t["button"] as Button).text = Loc.t(t["key"])
	refresh()

func add_tab(id: String, key: String, builder: Callable, icon: String = "") -> void:
	var b := UI.button(Loc.t(key), func() -> void: select_tab(id), "Tab", icon)
	b.custom_minimum_size = Vector2(0, Layout.tab_px())
	b.toggle_mode = false
	tab_bar.add_child(b)
	tabs.append({"id": id, "button": b, "builder": builder, "key": key})
	tab_scroll.visible = tabs.size() > 1
	if current == "":
		current = id

func select_tab(id: String) -> void:
	current = id
	refresh()

func refresh() -> void:
	for t in tabs:
		var b: Button = t["button"]
		b.theme_type_variation = "Primary" if t["id"] == current else "Tab"
	UI.clear(body)
	for t in tabs:
		if t["id"] == current:
			(t["builder"] as Callable).call(body)
			break

## On phones (compact layouts) the tab strip shares the title row, which gives the content ~70 px more height.
func _fit_header() -> void:
	var inline := Layout.compact(get_viewport_rect().size) and tabs.size() > 1
	if inline == _inline_tabs or tab_scroll == null:
		return
	_inline_tabs = inline
	tab_scroll.get_parent().remove_child(tab_scroll)
	if inline:
		head.add_child(tab_scroll)
		head.move_child(tab_scroll, close_btn.get_index())
		tab_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		title_label.clip_text = false
	else:
		_root.add_child(tab_scroll)
		_root.move_child(tab_scroll, 1)
		tab_scroll.size_flags_horizontal = Control.SIZE_FILL
		title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_label.clip_text = true

func open() -> void:
	visible = true
	_fit_header()
	refresh()
	Audio.sfx("ui_open")
	Anim.pop_in(self, 0.16)

func close() -> void:
	visible = false
	Audio.sfx("ui_close")
	closed.emit()

## helpers for building rows -----------------------------------------------------------------------
static func row(parent: Control, left: Control, right: Control = null) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(left)
	if right != null:
		h.add_child(right)
	parent.add_child(h)
	return h

static func kv(parent: Control, key: String, value: String, tip: String = "", tint: Color = Color("f4ecd6")) -> HBoxContainer:
	var h := HBoxContainer.new()
	var k := UI.label(key, "Small", -1, true)
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# width shares follow the text lengths, so a long value is not squeezed into half of the row and wrapped
	k.size_flags_stretch_ratio = clampf(float(key.length()), 5.0, 30.0)
	k.custom_minimum_size.x = _longest_word(key, "ui", 18)   # a word is never broken in the middle
	k.tooltip_text = tip
	k.mouse_filter = Control.MOUSE_FILTER_PASS
	h.add_child(k)
	var v := UI.label(value, "Value", HORIZONTAL_ALIGNMENT_RIGHT, true)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_stretch_ratio = clampf(float(value.length()) * 1.15, 4.0, 40.0)
	v.custom_minimum_size.x = _longest_word(value, "ui_bold", 20)
	v.add_theme_color_override("font_color", tint)
	h.add_child(v)
	parent.add_child(h)
	return h

## Width of the longest word of `text` at the given font kind and size (UI.fs-scaled), capped at 160 px.
static func _longest_word(text: String, kind: String, px: int) -> float:
	var f := UI.font(kind)
	var w := 0.0
	for word in text.split(" "):
		w = maxf(w, f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(px)).x)
	return minf(w + 2.0, 160.0)

static func card(parent: Control) -> VBoxContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = "Card"
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3 if Layout.is_touch_device() else 6)
	p.add_child(v)
	parent.add_child(p)
	return v

static func header(parent: Control, text: String) -> Label:
	var l := UI.label(text, "Sub")
	parent.add_child(l)
	parent.add_child(UI.hsep())
	return l
