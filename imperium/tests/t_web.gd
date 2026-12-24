extends TestCase
## Web (GitHub Pages) build profile: WebPerf helpers, the Low tier, calm events, autosave cadence, Settings.WEB_DEFAULTS migration,
## phone-browser layout, and the export preset / HTML shell contract.

func _reset() -> void:
	WebPerf.override_web = false
	WebPerf.override_touch = false
	Layout.override_mobile = false

func test_query_params_are_parsed() -> void:
	eq(WebPerf.query_param("?perf&hide=borders,fill&cap=960", "cap"), "960", "value")
	eq(WebPerf.query_param("?perf&hide=borders,fill", "hide"), "borders,fill", "list value")
	eq(WebPerf.query_param("?perf", "perf"), "", "flag without value")
	eq(WebPerf.query_param("", "perf"), "", "empty query")
	eq(WebPerf.query_param("?a=1", "b"), "", "absent key")
	eq(WebPerf.query_param("?q=a%20b", "q"), "a b", "percent decoding")

func test_overrides_and_native_defaults() -> void:
	_reset()
	ok(not WebPerf.is_web(), "a desktop test run is not the web")
	ok(not WebPerf.is_touch_web(), "and not a phone browser")
	WebPerf.override_web = true
	ok(WebPerf.is_web(), "override_web")
	WebPerf.override_web = false
	WebPerf.override_touch = true
	ok(WebPerf.is_touch_web(), "override_touch")
	ok(Layout.is_touch_device(), "a phone browser gets the touch layout")
	_reset()
	ok(not Layout.is_touch_device(), "desktop stays non-touch")
	eq(WebPerf.render_scale(), 1.0, "render scale outside a browser")

func test_web_is_the_low_tier() -> void:
	eq(WebPerf.auto_tier(), PerfProfile.LOW, "web auto tier")
	eq(PerfProfile.auto_tier_for("Web", 16, 16_000_000_000), PerfProfile.LOW, "even a strong machine in a browser is Low")
	eq(PerfProfile.auto_tier_for("Linux", 4, -1), PerfProfile.HIGH, "desktop unchanged")
	eq(PerfProfile.lowered(PerfProfile.LOW, 2), PerfProfile.LOW, "Low is the floor")

func test_autosave_every_fifth_turn_on_web() -> void:
	eq(PerfProfile.autosave_every(), 1, "native saves every turn")
	WebPerf.override_web = true
	eq(PerfProfile.autosave_every(), 5, "web saves every fifth turn")
	var due := 0
	for t in range(1, 21):
		if t % PerfProfile.autosave_every() == 0:
			due += 1
			eq(t % 5, 0, "web autosave only on every 5th turn")
	WebPerf.override_web = false
	eq(due, 4, "four autosaves in 20 turns")

func test_calm_events_state_flag() -> void:
	var s := new_state("early_modern")
	WebPerf.override_web = true
	WebPerf.apply_to_state(s)
	ok(bool(s.get("events_calm", false)), "web marks the state calm")
	WebPerf.override_web = false
	WebPerf.apply_to_state(s)
	ok(not s.has("events_calm"), "native clears it")
	ok(EventSystem.CALM_MTTH_MULT > 1.0, "calm events are rarer for the player")
	eq(Saves.validate_state(s).size(), 0, "a calm state validates")

func _random_events_of(s: Dictionary, pl: String) -> int:
	var n := 0
	for e in s["events"]["pending"]:
		if e["cid"] == pl and not bool(Defs.events[e["id"]].get("historical", false)):
			n += 1
	return n

func test_calm_player_gets_fewer_random_events() -> void:
	var base := new_state("modern_world", "", "normal", 31)
	var pl := str(base["player"])
	var calm_total := 0
	var normal_total := 0
	for variant in 2:
		var s := base.duplicate(true)
		if variant == 0:
			s["events_calm"] = true
		var total := 0
		for t in range(1, 25):
			s["turn"] = t
			s["events"]["pending"] = []
			EventSystem.process_turn(s)
			total += _random_events_of(s, pl)
		if variant == 0:
			calm_total = total
		else:
			normal_total = total
	print("random events for the player in 24 turns: calm %d, normal %d" % [calm_total, normal_total])
	ok(calm_total <= normal_total, "calm never fires more")
	ok(normal_total == 0 or calm_total < normal_total, "calm fires fewer (%d vs %d)" % [calm_total, normal_total])

func test_web_defaults_migration() -> void:
	var v := Settings.DEFAULTS.duplicate()
	ok(not Settings.migrate_web(v, false), "no change off the web")
	eq(v["map_scope"], "auto", "native scope untouched")
	v["fog_mode"] = VisionSystem.OFF
	ok(Settings.migrate_web(v, true), "first web start migrates")
	eq(v["map_scope"], "regional", "regional scope")
	eq(v["animations"], false, "animations off")
	eq(v["ui_detail"], "simple", "simple UI")
	eq(v["fog_mode"], VisionSystem.STANDARD, "fog off from an old web build goes back to STANDARD")
	eq(int(v["web_defaults_v"]), Settings.WEB_REV, "version stamped")
	v["animations"] = true
	v["fog_mode"] = VisionSystem.STRICT
	ok(not Settings.migrate_web(v, true), "applied once only")
	eq(v["animations"], true, "later user choices survive")
	eq(v["fog_mode"], VisionSystem.STRICT, "a deliberate fog choice after the migration survives")
	var w := Settings.DEFAULTS.duplicate()
	Settings.migrate_web(w, true)
	eq(w["fog_mode"], VisionSystem.STANDARD, "fog stays STANDARD by default")
	ok(not Settings.WEB_DEFAULTS.has("fog_mode"), "WEB_DEFAULTS never touches fog")

func test_phone_browser_layout_is_narrow_single_column() -> void:
	var nw: float = load("res://scripts/ui/menus/main_menu.gd").NARROW_W
	ok(393.0 < nw, "a portrait phone window is narrow")
	ok(not 851.0 < nw, "landscape is not")
	ok(not 1280.0 < nw, "desktop is not")
	Layout.override_mobile = true
	ok(Layout.is_touch_device(), "mobile override")
	Layout.override_mobile = false

func test_export_preset_and_shell_contract() -> void:
	var cfg := FileAccess.get_file_as_string("res://export_presets.cfg")
	ok(cfg.contains('name="Web (GitHub Pages)"'), "preset exists")
	ok(cfg.contains("variant/thread_support=false"), "single threaded (GitHub Pages cannot send COOP/COEP headers)")
	ok(cfg.contains('html/custom_html_shell="res://web/shell.html"'), "custom shell")
	for d in ["tests/*", "docs/*", ".claude/*", "studio-tests/*", "design/*", "production/*"]:
		ok(cfg.contains(d), "web export excludes " + d)
	var shell := FileAccess.get_file_as_string("res://web/shell.html")
	for needle in ["$GODOT_CONFIG", "$GODOT_URL", "GODOT_THREADS_ENABLED", "Tap to start", "addEventListener('click'", "requestFullscreen", "orientation.lock('landscape')"]:
		ok(shell.contains(needle), "shell contains " + needle)
