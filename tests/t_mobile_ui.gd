extends TestCase
## Workstream Q: touch density, tap targets, country list model, toast de-duplication, fallback emblems, Turkish rename.

func test_touch_density_is_denser_than_one_dp_per_pixel() -> void:
	Layout.override_mobile = true
	Layout.override_dpi = 420.0
	var win := Vector2(2000, 900)
	var s := Layout.target_scale(win)
	near(s, 420.0 / 160.0 / Layout.DENSITY, 0.01, "2000x900 @420dpi scale")
	var vs := win / s
	ok(vs.x >= 1150.0 and vs.y >= 500.0, "virtual size %s offers >= 1.4x the old 800x360" % vs)
	ok(vs.x / 800.0 >= 1.4, "content density gain >= 1.4x (%.2f)" % (vs.x / 800.0))
	# one 44 dp touch target in virtual px: the minimum the layout hands out
	var min_virtual := Layout.MIN_TOUCH_DP * (420.0 / 160.0) / s
	ok(min_virtual <= 72.0 and min_virtual >= 44.0, "44 dp = %.1f virtual px" % min_virtual)
	Layout.override_mobile = false
	Layout.override_dpi = 0.0

func test_small_windows_keep_height_floor() -> void:
	Layout.override_mobile = true
	Layout.override_dpi = 420.0
	var s := Layout.target_scale(Vector2(854, 393))
	ok(393.0 / s >= 359.0, "at least 360 virtual px of height remain (%.0f)" % (393.0 / s))
	Layout.override_mobile = false
	Layout.override_dpi = 0.0

func test_font_floor_on_touch_only() -> void:
	Layout.override_mobile = true
	ok(UI.fs(10) >= Layout.MIN_TOUCH_FONT, "touch: tiny fonts are raised to the floor")
	Layout.override_mobile = false
	ok(UI.fs(10) < Layout.MIN_TOUCH_FONT, "desktop: no floor")

func test_no_bottom_reserve() -> void:
	near(UI.bottom_reserve(), 0.0, 0.001, "no banner: nothing is reserved at the bottom")

func test_project_is_1920x1080_landscape() -> void:
	eq(int(ProjectSettings.get_setting("display/window/size/viewport_width")), 1920, "viewport width")
	eq(int(ProjectSettings.get_setting("display/window/size/viewport_height")), 1080, "viewport height")
	eq(Layout.BASE, Vector2(1920.0, 1080.0), "Layout.BASE matches the project viewport")
	var o := int(ProjectSettings.get_setting("display/window/handheld/orientation"))
	ok(o == 0 or o == 2 or o == 4, "orientation is a landscape mode (%d)" % o)

func test_desktop_grid_is_independent_of_the_1920_base() -> void:
	Layout.override_mobile = false
	near(Layout.target_scale(Vector2(1920, 1080)), 1.5, 0.001, "1920x1080 desktop lays out a 1280x720 grid")
	near(Layout.target_scale(Vector2(2400, 1080)), 1.5, 0.001, "2400x1080: height limits the scale")
	near(Layout.target_scale(Vector2(1024, 768)), 0.9, 0.001, "1024x768: never below 0.9")

func test_compact_controls_are_smaller_than_primary_chrome() -> void:
	Layout.override_mobile = true
	Layout.override_dpi = 420.0
	ok(Layout.ctl_px() >= 40.0 and Layout.ctl_px() <= 56.0, "ctl_px %.1f in 40..56" % Layout.ctl_px())
	ok(Layout.ctl_px() <= Layout.touch_px() + 0.01, "panel controls never exceed primary chrome")
	Layout.override_mobile = false
	Layout.override_dpi = 0.0

func test_turkish_folding_for_search() -> void:
	eq(CountryList.fold("Osmanlı İmparatorluğu"), "osmanli imparatorlugu", "Turkish letters folded")
	ok(CountryList.fold("ÇIKIŞ").contains("cikis"), "upper case Turkish folded")

func test_country_list_model_and_filter() -> void:
	var l := CountryList.new()
	var entries: Array = []
	for i in 120:
		var nm := "Nation %d" % i
		entries.append({"id": "N%d" % i, "name": nm, "sub": "Republic · #%d" % (i + 1), "flag": {}, "color": Color.RED, "fold": CountryList.fold(nm), "recommended": i < 4})
	l.setup(entries)
	eq(l.visible_count(), 120, "all entries listed")
	l.set_filter("nation 11")
	ok(l.visible_count() >= 1 and l.visible_count() < 15, "filter narrows (%d)" % l.visible_count())
	l.set_filter("")
	eq(l.visible_count(), 120, "clearing the filter restores the list")
	l.free()

func test_fallback_flag_is_a_heraldic_emblem_not_a_flat_rectangle() -> void:
	var spec := FlagLib.resolve({"ref": "no_such_flag_id"}, Color("336699"))
	ok((spec["ops"] as Array).size() >= 2, "fallback has more than a flat fill")
	var img := FlagLib.render_image({"ref": "no_such_flag_id"}, Color("336699"), 90, 60)
	var distinct := {}
	for x in range(0, 90, 3):
		for y in range(0, 60, 3):
			distinct[img.get_pixel(x, y).to_html()] = true
	ok(distinct.size() >= 2, "rendered fallback uses at least two colours (%d)" % distinct.size())

func test_turkish_scenario_mode_names() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	eq(Loc.t("MENU_NEW"), "Senaryo Modu", "main menu entry")
	eq(Loc.t("MENU_NEW_TITLE"), "Yeni Senaryo", "new game screen title")
	eq(Loc.t("CS_START"), "Senaryoyu başlat", "start button")
	var all := ""
	for k in ["CONFIRM_QUIT_MENU", "GAME_OVER", "NOTE_GAME_OVER", "END_REASON_SCORE", "CS_GOALS_MORE", "STATS_CAMPAIGNS", "STATS_VICTORIES", "STAT_CAMPAIGN", "STAT_DURATION", "TUT_S12_T"]:
		all += Loc.t(k) + "|"
	ok(not all.to_lower().contains("kampanya"), "no 'kampanya' left in the renamed strings")
	Loc.set_language("en")
	eq(Loc.t("MENU_NEW"), "New campaign", "English keeps 'campaign'")
	Loc.set_language(prev)

func test_toolbar_captions_exist_in_both_languages() -> void:
	var prev := Loc.lang
	for lang in ["en", "tr"]:
		Loc.set_language(lang)
		for t in CampaignScreen.TOOLBAR:
			var cap := Loc.t(t[3])
			ok(cap != t[3] and cap.length() > 0 and cap.length() <= 9, "%s caption %s = '%s' is short" % [lang, t[3], cap])
		ok(Loc.t("TB_MAP").length() > 0, "map caption")
	Loc.set_language(prev)
