extends TestCase
## Interface detail (Simple / Normal / Full): defaults per device, folds, remembered state, nothing removed, panels shrink at Simple.

func _reset() -> void:
	Settings.set_value("ui_detail", "auto", false)
	Settings.set_value("ui_open", [], false)
	Layout.override_mobile = false

func _visible_chars(n: Node) -> int:
	if n is CanvasItem and not (n as CanvasItem).visible:
		return 0
	var total := 0
	if n is Label:
		total += (n as Label).text.length()
	elif n is Button:
		total += (n as Button).text.length()
	for ch in n.get_children():
		total += _visible_chars(ch)
	return total

func _all_chars(n: Node) -> int:
	var total := 0
	if n is Label:
		total += (n as Label).text.length()
	elif n is Button:
		total += (n as Button).text.length()
	for ch in n.get_children():
		total += _all_chars(ch)
	return total

func test_defaults_follow_the_device() -> void:
	_reset()
	ok(Settings.DEFAULTS.has("ui_detail") and Settings.DEFAULTS.has("ui_open"), "settings defaults exist so old files load")
	eq(str(Settings.DEFAULTS["ui_detail"]), "auto", "default is automatic")
	eq(UiDetail.level(), UiDetail.NORMAL, "desktop: Normal")
	Layout.override_mobile = true
	eq(UiDetail.level(), UiDetail.SIMPLE, "phone: Simple")
	Settings.set_value("ui_detail", "full", false)
	eq(UiDetail.level(), UiDetail.FULL, "an explicit choice wins over the device")
	Settings.set_value("ui_detail", "bogus", false)
	eq(UiDetail.level(), UiDetail.SIMPLE, "an unknown value falls back to the device default")
	_reset()

func test_strings_exist_in_both_languages() -> void:
	for k in UiDetail.KEYS + ["SET_DETAIL", "SET_DETAIL_HINT", "SET_MORE", "UI_MORE", "UI_LESS", "UI_NOTE", "UI_SOURCE", "UI_DETAILS_SHOW", "UI_DETAILS_HIDE", "UI_SHOW_ALL", "UI_SHOW_FEWER"]:
		ok(Loc.has_key(k), "key " + k)
		var e: Dictionary = Loc.strings.get(k, {})
		ok(str(e.get("en", "")) != "" and str(e.get("tr", "")) != "", "EN and TR text for " + k)

func test_fold_inline_or_behind_a_button() -> void:
	_reset()
	var inline := VBoxContainer.new()
	UiDetail.fold(inline, "t:a", UiDetail.NORMAL, func(p: Control) -> void: p.add_child(UI.label("secondary", "Small")))
	eq(inline.get_child_count(), 1, "Normal: content added directly, no button")
	Layout.override_mobile = true
	var folded := VBoxContainer.new()
	UiDetail.fold(folded, "t:a", UiDetail.NORMAL, func(p: Control) -> void: p.add_child(UI.label("secondary", "Small")))
	eq(folded.get_child_count(), 2, "Simple: toggle row + hidden container")
	var box := folded.get_child(1) as Control
	ok(not box.visible, "folded by default")
	var btn := (folded.get_child(0) as Control).get_child(0) as Button
	eq(btn.text, Loc.t("UI_MORE"), "button reads More")
	btn.pressed.emit()
	ok(box.visible and UiDetail.is_open("t:a"), "tap opens it and remembers")
	eq(btn.text, Loc.t("UI_LESS"), "button reads Less")
	var again := VBoxContainer.new()
	UiDetail.fold(again, "t:a", UiDetail.NORMAL, func(p: Control) -> void: p.add_child(UI.label("secondary", "Small")))
	ok((again.get_child(1) as Control).visible, "a rebuilt panel starts expanded: the user's choice is remembered")
	btn.pressed.emit()
	ok(not box.visible and not UiDetail.is_open("t:a"), "tap again closes and forgets")
	ok(_all_chars(folded) >= _all_chars(inline), "content is built, only hidden")
	_reset()

func test_open_state_is_capped() -> void:
	_reset()
	for i in UiDetail.MAX_OPEN + 20:
		UiDetail.set_open("k%d" % i, true)
	eq((Settings.get_value("ui_open") as Array).size(), UiDetail.MAX_OPEN, "remembered folds are capped")
	ok(not UiDetail.is_open("k0") and UiDetail.is_open("k%d" % (UiDetail.MAX_OPEN + 19)), "oldest dropped first")
	_reset()

func test_split_text_keeps_whole_sentences() -> void:
	var short := "One short sentence."
	eq(UiDetail.split_text(short, 170), [short, ""], "short text stays whole")
	var long := "First sentence of the event is here. Second sentence follows right after it. Third sentence adds more colour to the story. Fourth sentence is the long tail that goes on and on and on and on and on and on. Fifth."
	var parts := UiDetail.split_text(long, 100)
	ok(str(parts[0]).ends_with(".") and str(parts[1]) != "", "cut at a sentence end")
	eq((str(parts[0]) + " " + str(parts[1])).strip_edges(), long, "no text is lost")
	eq(UiDetail.split_text("A very long text without any full stop at all " + "word ".repeat(80), 100)[1], "", "no sentence end: not cut mid-sentence")

func test_group_toggle_and_boxes() -> void:
	_reset()
	Layout.override_mobile = true
	var p := VBoxContainer.new()
	UiDetail.group_toggle(p, "t_grp")
	var b1 := UiDetail.group_box(p, "t_grp")
	ok(not b1.visible, "Simple: card details hidden")
	eq(p.get_child_count(), 2, "one toggle row for the whole list")
	Layout.override_mobile = false
	var q := VBoxContainer.new()
	UiDetail.group_toggle(q, "t_grp")
	eq(q.get_child_count(), 0, "Normal: no toggle")
	ok(UiDetail.group_box(q, "t_grp").visible, "Normal: details inline")
	_reset()

func test_panels_are_lighter_at_simple_and_lose_nothing() -> void:
	_reset()
	var r: Dictionary = Game.new_game("early_modern", "FRA", "normal", 5)
	ok(r["ok"], "new game")
	var simple := VBoxContainer.new()
	var full := VBoxContainer.new()
	Settings.set_value("ui_detail", "simple", false)
	PanelsDoctrine.build(simple, null)
	Settings.set_value("ui_detail", "full", false)
	PanelsDoctrine.build(full, null)
	ok(_visible_chars(simple) < _visible_chars(full) * 0.8, "doctrine tab: Simple shows clearly less text (%d vs %d)" % [_visible_chars(simple), _visible_chars(full)])
	eq(_all_chars(simple) - _all_chars(full), _toggle_chars(simple), "Simple has the same text as Full plus its toggle captions: nothing removed")
	var sp_s := SettingsPanel.new()
	Settings.set_value("ui_detail", "simple", false)
	sp_s._rebuild()
	var sp_f := SettingsPanel.new()
	Settings.set_value("ui_detail", "full", false)
	sp_f._rebuild()
	ok(_visible_chars(sp_s) < _visible_chars(sp_f), "settings: Simple folds the advanced sections")
	for n in [simple, full, sp_s, sp_f]:
		(n as Node).free()
	Game.quit_to_menu()
	_reset()

func _toggle_chars(n: Node) -> int:
	var total := 0
	for ch in n.get_children():
		if ch is Button and ch.get_parent().get_parent() != null and ch.get_parent() is HBoxContainer and ch.get_parent().get_parent().get_meta("ui_detail_row", null) == ch.get_parent():
			total += (ch as Button).text.length()
		total += _toggle_chars(ch)
	return total
