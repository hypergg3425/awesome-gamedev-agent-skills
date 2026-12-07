extends TestCase
## Advertising policy: interstitial only (one every 5 turns), Google TEST ids everywhere except release exports,
## safe-moment rules, minimum interval, audio/pause restore, persisted counter. Uses a fake backend: nothing here (and
## nothing possible in this environment) talks to the real AdMob SDK.

class FakeBackend extends AdBackend:
	var available := true
	var can_request := true
	var load_ok := true
	var loads: Array[String] = []
	var shows := 0
	var show_fails := false
	var _dismiss := Callable()
	func is_available() -> bool:
		return available
	func start(on_done: Callable) -> void:
		consent_status = "obtained" if can_request else "required"
		on_done.call(can_request)
	func load_interstitial(unit_id: String, on_loaded: Callable, on_failed: Callable) -> void:
		loads.append(unit_id)
		if load_ok:
			on_loaded.call()
		else:
			on_failed.call("no fill")
	func show_interstitial(on_shown: Callable, on_dismissed: Callable, on_failed: Callable) -> void:
		shows += 1
		if show_fails:
			on_failed.call("show failed")
			return
		on_shown.call()
		_dismiss = on_dismissed
	func dismiss() -> void:
		_dismiss.call()

var _saved_counter := 0
var _ctx := {"campaign": true, "tutorial": false, "dialog": false, "busy": false, "touching": false}
var _now := 0

func _rig(fake: FakeBackend = null) -> Array:
	_ctx = {"campaign": true, "tutorial": false, "dialog": false, "busy": false, "touching": false}
	_now = 100000
	_saved_counter = int(Settings.get_value("ad_turn_counter"))
	Settings.set_value("ad_turn_counter", 0, false)
	var ads: Node = load("res://scripts/ads/ad_manager.gd").new()
	ads.clock = func() -> int: return _now
	ads.context = func() -> Dictionary: return _ctx
	var b := fake if fake != null else FakeBackend.new()
	ads.attach_backend(b)
	return [ads, b]

func _release(ads: Node) -> void:
	ads.free()
	Settings.set_value("ad_turn_counter", _saved_counter, false)

## One player-ended turn followed by a few polls past the settle time (a minute apart from the previous turn).
func _turn(ads: Node, fake: FakeBackend) -> bool:
	_now += 61000
	var before := fake.shows
	ads.on_turn_ended()
	ads.tick()
	_now += AdConfig.SETTLE_MSEC + 50
	ads.tick()
	var shown := fake.shows > before
	if shown:
		fake.dismiss()
	return shown

## --- configuration ----------------------------------------------------------------------------------------
func test_debug_and_tests_use_google_test_ids() -> void:
	ok(OS.is_debug_build(), "tests run in a debug build")
	ok(not AdConfig.production_ads(), "production ads are off outside release templates")
	eq(AdConfig.interstitial_unit(), "ca-app-pub-3940256099942544/1033173712", "debug/editor builds use Google's interstitial test unit")
	eq(AdConfig.app_id(), "ca-app-pub-3940256099942544~3347511713", "debug/editor builds use Google's test application id")
	ok(AdConfig.using_test_ads(), "using_test_ads() agrees")
	eq(str(ProjectSettings.get_setting("admob/general/android/app_id", "")), AdConfig.TEST_APP_ID, "project.godot carries the TEST application id (release CI swaps it)")

func test_production_ids_only_with_release_flag() -> void:
	eq(AdConfig.interstitial_unit(true), "ca-app-pub-1178249482215901/8579111329", "release flag selects the production interstitial unit")
	eq(AdConfig.interstitial_unit(false), AdConfig.TEST_INTERSTITIAL_UNIT, "no release flag selects the test unit")
	eq(AdConfig.app_id(true), "ca-app-pub-1178249482215901~1173982760", "release flag selects the production application id")
	eq(AdConfig.app_id(false), AdConfig.TEST_APP_ID, "no release flag selects the test application id")
	ok(AdConfig.PRODUCTION_INTERSTITIAL_UNIT.contains("/") and not AdConfig.PRODUCTION_INTERSTITIAL_UNIT.contains("~"), "a unit id has '/', an application id has '~'")
	ok(AdConfig.PRODUCTION_APP_ID.contains("~"), "production application id has '~'")

func test_no_banner_or_other_formats_in_code() -> void:
	var bad := ["AdView", "AdPosition", "AdSize", "show_banner", "hide_banner", "RewardedAd", "AppOpenAd", "RewardedInterstitial", "NativeOverlayAd"]
	var d := DirAccess.open("res://scripts/ads")
	for f in d.get_files():
		if not f.ends_with(".gd"):
			continue
		var src := FileAccess.get_file_as_string("res://scripts/ads/" + f)
		for b in bad:
			ok(not src.contains(b), "%s does not reference %s" % [f, b])
	eq(Ads.reserved_height(), 0.0, "no banner: nothing is reserved")

func test_release_export_wiring() -> void:
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	ok(not presets.contains("1178249482215901"), "production ids are not baked into export_presets.cfg")
	var ci := FileAccess.get_file_as_string("res://tools/ci/set_admob_app_id.sh")
	ok(ci.contains(AdConfig.PRODUCTION_APP_ID) and ci.contains(AdConfig.TEST_APP_ID), "CI helper knows both application ids")

## --- schedule ---------------------------------------------------------------------------------------------------
func test_shown_exactly_on_every_fifth_turn() -> void:
	var r := _rig()
	var ads: Node = r[0]
	var fake: FakeBackend = r[1]
	var shown_on: Array[int] = []
	for t in range(1, 16):
		if _turn(ads, fake):
			shown_on.append(t)
	eq(shown_on, [5, 10, 15] as Array[int], "interstitial on turns 5, 10, 15 only")
	eq(fake.shows, 3, "three shows in fifteen turns")
	for u in fake.loads:
		eq(u, AdConfig.TEST_INTERSTITIAL_UNIT, "every load request used the TEST unit")
	ok(not fake.has_method("load_banner"), "the backend has no banner request at all")
	_release(ads)

func test_preloaded_before_due_turn() -> void:
	var r := _rig()
	var ads: Node = r[0]
	var fake: FakeBackend = r[1]
	for t in 1:
		_turn(ads, fake)
	eq(fake.loads.size(), 0, "nothing requested on turn 1")
	for t in 2:
		_turn(ads, fake)
	eq(fake.loads.size(), 1, "request issued on turn 3, two turns before it is due")
	_release(ads)

func test_not_shown_when_not_loaded() -> void:
	var fake := FakeBackend.new()
	fake.load_ok = false
	var r := _rig(fake)
	var ads: Node = r[0]
	for t in range(1, 11):
		ok(not _turn(ads, fake), "turn %d: no ad when nothing loaded" % t)
	eq(fake.shows, 0, "never shown")
	eq(ads.state, "failed", "failure recorded, game unaffected")
	eq(Settings.get_value("ad_turn_counter"), 10, "turns still counted")
	_release(ads)

func test_not_shown_in_tutorial_or_outside_campaign() -> void:
	var r := _rig()
	var ads: Node = r[0]
	var fake: FakeBackend = r[1]
	_ctx["tutorial"] = true
	for t in 6:
		_turn(ads, fake)
	eq(Settings.get_value("ad_turn_counter"), 0, "tutorial turns are not counted")
	_ctx["tutorial"] = false
	_ctx["campaign"] = false
	for t in 6:
		_turn(ads, fake)
	eq(fake.shows, 0, "nothing outside campaign play")
	eq(Settings.get_value("ad_turn_counter"), 0, "non-campaign turns are not counted")
	_release(ads)

func test_waits_for_dialogs_busy_and_touch() -> void:
	var r := _rig()
	var ads: Node = r[0]
	var fake: FakeBackend = r[1]
	var expected := 0
	for key in ["dialog", "busy", "touching"]:
		Settings.set_value("ad_turn_counter", 4, false)
		_ctx[key] = true
		_now += 61000
		ads.on_turn_ended()                    # the 5th turn ends while the UI is not safe
		_now += 2000
		ads.tick()
		eq(fake.shows, expected, "no ad while '%s'" % key)
		_ctx[key] = false
		_now += 500
		ads.tick()
		expected += 1
		eq(fake.shows, expected, "shown as soon as '%s' clears" % key)
		fake.dismiss()
	# a finger held down (real touch event) also blocks
	Settings.set_value("ad_turn_counter", 4, false)
	var ev := InputEventScreenTouch.new()
	ev.pressed = true
	ads._input(ev)
	_now += 61000
	ads.on_turn_ended()
	_now += 2000
	ads.tick()
	eq(fake.shows, expected, "no ad while a finger is down")
	ev = InputEventScreenTouch.new()
	ev.pressed = false
	ads._input(ev)
	ads.tick()
	eq(fake.shows, expected + 1, "shown after the finger is lifted")
	_release(ads)

func test_settle_delay_after_turn() -> void:
	var r := _rig()
	var ads: Node = r[0]
	var fake: FakeBackend = r[1]
	for t in 4:
		_turn(ads, fake)
	_now += 61000
	ads.on_turn_ended()
	ads.tick()
	eq(fake.shows, 0, "not in the same instant the turn finished")
	_now += AdConfig.SETTLE_MSEC
	ads.tick()
	eq(fake.shows, 1, "shown once the settle time has passed")
	_release(ads)

func test_minimum_interval_honoured() -> void:
	var r := _rig()
	var ads: Node = r[0]
	var fake: FakeBackend = r[1]
	Settings.set_value("ad_turn_counter", 4, false)
	ads.on_turn_ended()                       # turn 5 -> armed
	_now += 1000
	ads.tick()
	eq(fake.shows, 1, "first ad shown")
	fake.dismiss()
	Settings.set_value("ad_turn_counter", 9, false)
	_now += 5000
	ads.on_turn_ended()                       # turn 10 only 6 s later
	for i in 5:
		_now += 1000
		ads.tick()
	eq(fake.shows, 1, "second ad suppressed inside the minimum interval")
	_now += AdConfig.SAFE_WAIT_MSEC + 1000
	ads.tick()
	_now += AdConfig.MIN_GAP_MSEC
	ads.tick()
	eq(fake.shows, 1, "a suppressed ad is dropped, not shown late")
	ok(AdPolicy.gap_ok(AdConfig.MIN_GAP_MSEC, 0), "gap_ok after exactly the interval")
	ok(not AdPolicy.gap_ok(AdConfig.MIN_GAP_MSEC - 1, 0), "gap not ok one ms earlier")
	ok(AdPolicy.gap_ok(5, -1), "gap ok when nothing was ever shown")
	_release(ads)

## --- audio / pause -------------------------------------------------------------------------------------------------
func test_audio_and_pause_restored() -> void:
	var master := AudioServer.get_bus_index("Master")
	for premuted in [false, true]:
		AudioServer.set_bus_mute(master, premuted)
		var r := _rig()
		var ads: Node = r[0]
		var fake: FakeBackend = r[1]
		Settings.set_value("ad_turn_counter", 4, false)
		ads.on_turn_ended()
		_now += 1000
		ads.tick()
		eq(ads.state, "showing", "ad is up")
		ok(AudioServer.is_bus_mute(master), "game audio muted during the ad")
		ok(ads.game_paused, "game paused during the ad")
		ads.tick()
		eq(fake.shows, 1, "no second show while the first is up")
		fake.dismiss()
		eq(AudioServer.is_bus_mute(master), premuted, "master mute restored to its previous value (%s)" % str(premuted))
		ok(not ads.game_paused, "game resumes after the ad")
		_release(ads)
	AudioServer.set_bus_mute(master, false)

func test_failed_show_restores_state() -> void:
	var fake := FakeBackend.new()
	fake.show_fails = true
	var r := _rig(fake)
	var ads: Node = r[0]
	Settings.set_value("ad_turn_counter", 4, false)
	ads.on_turn_ended()
	_now += 1000
	ads.tick()
	ok(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")), "audio restored after a failed show")
	ok(not ads.game_paused, "not paused after a failed show")
	eq(ads.last_error, "show failed", "error recorded")
	_release(ads)

## --- consent / availability / persistence -------------------------------------------------------------------
func test_no_ads_without_consent() -> void:
	var fake := FakeBackend.new()
	fake.can_request = false
	var r := _rig(fake)
	var ads: Node = r[0]
	for t in range(1, 11):
		_turn(ads, fake)
	eq(fake.loads.size(), 0, "no ad request without consent")
	eq(fake.shows, 0, "no ad without consent")
	eq(ads.state, "unavailable", "state reflects it")
	eq(ads.consent_status, "required", "consent status exposed for Settings")
	ok(not AdPolicy.consent_allows("required") and not AdPolicy.consent_allows("unknown"), "unsettled consent does not allow ads")
	ok(AdPolicy.consent_allows("obtained") and AdPolicy.consent_allows("not_required"), "settled consent allows ads")
	_release(ads)

func test_graceful_without_plugin() -> void:
	var ads: Node = load("res://scripts/ads/ad_manager.gd").new()
	ads.context = func() -> Dictionary: return {"campaign": true, "tutorial": false, "dialog": false, "busy": false, "touching": false}
	var saved := int(Settings.get_value("ad_turn_counter"))
	ads.attach_backend(PluginAdBackend.new())
	eq(ads.state, "unavailable", "plugin classes absent: unavailable")
	for t in 12:
		ads.on_turn_ended()
		ads.tick()
	ok(not ads.game_paused, "never paused")
	ads.show_privacy_options()
	ads.free()
	Settings.set_value("ad_turn_counter", saved, false)

func test_counter_survives_save_and_load() -> void:
	var saved := int(Settings.get_value("ad_turn_counter"))
	Settings.set_value("ad_turn_counter", 3)
	Settings.values["ad_turn_counter"] = 0          # simulate a fresh process / scene change
	Settings.load_settings()
	eq(Settings.get_value("ad_turn_counter"), 3, "counter read back from user://settings.cfg")
	var def: Dictionary = Settings.DEFAULTS
	ok(def.has("ad_turn_counter"), "counter has a default (older settings files load)")
	ok(not Game.state.has("ad_turn_counter"), "the counter is not in game state, so loading a save cannot reset it")
	Settings.set_value("ad_turn_counter", saved)
