class_name SettingsPanel
extends VBoxContainer
## Settings: language, audio, display, accessibility, performance and privacy / ads status.

static func show_dialog(host: Control) -> void:
	var dlg := Dialogs.custom(host, Loc.t("MENU_SETTINGS"), 760.0)
	var box: VBoxContainer = dlg["box"]
	var sp := SettingsPanel.new()
	sp.host = host
	box.add_child(sp)
	box.add_child(UI.button(Loc.t("UI_CLOSE"), func() -> void: dlg["close"].call(), "Primary"))

var host: Control   ## where nested dialogs (export result) are shown

func _init() -> void:
	add_theme_constant_override("separation", 10)
	_build()
	Loc.language_changed.connect(func(_l: String) -> void: _rebuild())

func _rebuild() -> void:
	UI.clear(self)
	_build()

func _section(key: String, parent: Control = null) -> VBoxContainer:
	var c := Sheet.card(parent if parent != null else self)
	Sheet.header(c, Loc.t(key))
	return c

func _slider(parent: Control, key: String, label_key: String, mn: float, mx: float, step: float, fmt_pct: bool = true) -> void:
	var v := float(Settings.get_value(key))
	var l := UI.label("", "Small")
	var update := func(x: float) -> void:
		l.text = "%s: %s" % [Loc.t(label_key), Util.pct_n(round(x * 100.0)) if fmt_pct else str(x)]
	update.call(v)
	parent.add_child(l)
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = step
	s.value = v
	s.custom_minimum_size = Vector2(0, 38)
	s.value_changed.connect(func(x: float) -> void:
		update.call(x)
		Settings.set_value(key, x))
	parent.add_child(s)

func _toggle(parent: Control, key: String, label_key: String) -> void:
	var c := CheckButton.new()
	c.text = Loc.t(label_key)
	c.button_pressed = bool(Settings.get_value(key))
	c.toggled.connect(func(on: bool) -> void:
		Settings.set_value(key, on)
		Audio.sfx("ui_click"))
	parent.add_child(c)

## Drop-down over `values` (strings or ints); the Loc key of a value is `prefix` + upper-case value (0 = AUTO).
func _choice(parent: Control, label_key: String, key: String, values: Array, prefix: String) -> void:
	parent.add_child(UI.label(Loc.t(label_key), "Small"))
	var ob := OptionButton.new()
	var cur: Variant = Settings.get_value(key)
	for i in values.size():
		var v: Variant = values[i]
		var suffix := "AUTO" if (v is int and int(v) == 0) else str(v).to_upper()
		ob.add_item(Loc.t(prefix + suffix), i)
		if v == cur:
			ob.selected = i
	ob.custom_minimum_size = Vector2(0, Layout.ctl_px())
	ob.item_selected.connect(func(i: int) -> void: Settings.set_value(key, values[i]))
	parent.add_child(ob)

## Interface detail: Simple / Normal / Full. The stored value may still be "auto" (then the device default is shown selected).
func _detail_choice(parent: Control) -> void:
	parent.add_child(UI.label(Loc.t("SET_DETAIL"), "Small"))
	var ob := OptionButton.new()
	for i in UiDetail.LEVELS.size():
		ob.add_item(Loc.t(UiDetail.KEYS[i]), i)
	ob.selected = UiDetail.level()
	ob.custom_minimum_size = Vector2(0, Layout.ctl_px())
	ob.item_selected.connect(func(i: int) -> void:
		Settings.set_value("ui_detail", UiDetail.LEVELS[i])
		_rebuild.call_deferred())
	parent.add_child(ob)
	UiDetail.note(parent, "SET_DETAIL_HINT", "Tiny")

func _build() -> void:
	var lang := _section("SET_LANGUAGE")
	var ob := OptionButton.new()
	ob.add_item("English", 0)
	ob.add_item("Türkçe", 1)
	ob.selected = 0 if Loc.lang == "en" else 1
	ob.custom_minimum_size = Vector2(0, Layout.ctl_px())
	ob.item_selected.connect(func(i: int) -> void: Settings.set_value("language", "en" if i == 0 else "tr"))
	lang.add_child(ob)
	var snd := _section("SET_AUDIO")
	_toggle(snd, "muted", "SET_MUTE")
	_slider(snd, "music_volume", "SET_MUSIC", 0.0, 1.0, 0.05)
	_slider(snd, "sfx_volume", "SET_SFX", 0.0, 1.0, 0.05)
	var disp := _section("SET_DISPLAY")
	_detail_choice(disp)
	if OS.has_feature("web"):
		disp.add_child(UI.button(Loc.t("SET_FULLSCREEN"), func() -> void: WebPerf.toggle_fullscreen(), "", "info"))
	_toggle(disp, "map_labels", "SET_MAP_LABELS")
	_toggle(disp, "army_markers", "SET_ARMY_MARKERS")
	_toggle(disp, "animations", "SET_ANIMATIONS")
	_toggle(disp, "colorblind", "SET_COLORBLIND")
	var ts: float = float(Settings.get_value("text_scale"))
	var tl := UI.label("%s: %s" % [Loc.t("SET_TEXT_SCALE"), Util.pct_n(float(ts) * 100.0)], "Small")
	disp.add_child(tl)
	var tsl := HSlider.new()
	tsl.min_value = 0.85
	tsl.max_value = 1.3
	tsl.step = 0.05
	tsl.value = float(ts)
	tsl.custom_minimum_size = Vector2(0, 38)
	tsl.value_changed.connect(func(x: float) -> void: tl.text = "%s: %s" % [Loc.t("SET_TEXT_SCALE"), Util.pct_n(x * 100.0)])
	tsl.drag_ended.connect(func(ch: bool) -> void:
		if ch:
			Settings.set_value("text_scale", tsl.value))
	disp.add_child(tsl)
	var game := _section("SET_GAMEPLAY")
	_toggle(game, "confirm_actions", "SET_CONFIRM")
	_choice(game, "SET_FOG", "fog_mode", VisionSystem.MODES, "SET_FOG_")
	UiDetail.note(game, "SET_FOG_HINT", "Tiny")
	_toggle(game, "autosave", "SET_AUTOSAVE")
	_toggle(game, "hints_on", "SET_HINTS")
	_toggle(game, "advisor_on", "SET_ADVISOR")
	UiDetail.note(game, "SET_ADVISOR_HINT", "Tiny")
	game.add_child(UI.button(Loc.t("TUT_REPLAY"), func() -> void:
		Settings.set_value("hints_seen", [])
		Advisor.reset_snooze()
		Settings.set_value("tutorial_done", false), "", "info"))
	UiDetail.fold(self, "set:more", UiDetail.NORMAL, _build_more, "SET_MORE", "UI_LESS")

## Performance, developer, privacy and about sections (folded behind "More settings" at Simple detail).
func _build_more(p: Control) -> void:
	var perf := _section("SET_PERFORMANCE", p)
	_choice(perf, "SET_PERF_TIER", "performance", PerfProfile.TIERS, "SET_PERF_")
	perf.add_child(UI.label(Loc.t("SET_PERF_HINT"), "Tiny", -1, true))
	_choice(perf, "SET_MAP_DETAIL", "map_detail", PerfProfile.MAP_DETAIL, "SET_MAP_DETAIL_")
	perf.add_child(UI.label(Loc.t("SET_MAP_DETAIL_HINT"), "Tiny", -1, true))
	_choice(perf, "SET_SCOPE", "map_scope", RegionScope.MODES, "SET_SCOPE_")
	perf.add_child(UI.label(Loc.t("SET_SCOPE_HINT"), "Tiny", -1, true))
	_choice(perf, "SET_RSIZE", "region_size", RegionScope.SIZES, "RSIZE_")
	_choice(perf, "SET_FPS", "fps_cap", PerfProfile.FPS_CHOICES, "SET_FPS_")
	var dev := _section("SET_DEVELOPER", p)
	_toggle(dev, "debug_overlay", "SET_DEV_OVERLAY")
	dev.add_child(UI.label(Loc.t("SET_DEV_HINT"), "Tiny", -1, true))
	_choice(dev, "SET_SIMLOD", "sim_lod", SimLod.MODES, "SET_SIMLOD_")
	dev.add_child(UI.label(Loc.t("SET_SIMLOD_HINT"), "Tiny", -1, true))
	dev.add_child(UI.button(Loc.t("SET_DEV_EXPORT"), _export_diagnostics, "", "info"))
	var ads := _section("SET_PRIVACY", p)
	ads.add_child(UI.label(Loc.t("SET_ADS_INFO"), "Small", -1, true))
	ads.add_child(UI.label("%s: %s" % [Loc.t("SET_ADS_STATUS"), Loc.t(Ads.status_text_key())], "Tiny"))
	if AdConfig.using_test_ads():
		ads.add_child(UI.label(Loc.t("SET_ADS_TEST"), "Tiny"))
	ads.add_child(UI.label("%s: %s" % [Loc.t("SET_CONSENT"), Loc.t("CONSENT_" + Ads.consent_status.to_upper())], "Tiny"))
	if Ads.privacy_options_required:
		ads.add_child(UI.button(Loc.t("SET_PRIVACY_OPTIONS"), func() -> void: Ads.show_privacy_options(), "", "info"))
	var about := _section("SET_ABOUT", p)
	about.add_child(UI.label("IMPERIUM: " + Loc.t("APP_SUBTITLE") + "  v" + Const.VERSION + "  (Godot " + Engine.get_version_info()["string"] + ")", "Tiny", -1, true))

func _export_diagnostics() -> void:
	var path: String = Diag.export_diagnostics()
	if path == "":
		Dialogs.info(host if host != null else self, Loc.t("DIAG_EXPORT_T"), Loc.t("DIAG_EXPORT_FAIL"))
	else:
		Dialogs.info(host if host != null else self, Loc.t("DIAG_EXPORT_T"), Loc.tf("DIAG_EXPORT_OK", {"path": ProjectSettings.globalize_path(path)}))
