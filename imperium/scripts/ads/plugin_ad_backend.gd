class_name PluginAdBackend
extends AdBackend
## AdBackend on the Poing Studios godot-admob-plugin v5.x (not vendored; tools/ci/install_admob.sh adds it at build time).
## Plugin classes are bound by name from the global class list so that this file parses and the game runs without the
## plugin (desktop, headless, plugin-less builds): is_available() is then false.
## API used (verified against v5.1.0 sources): InterstitialAdLoader.load(unit, AdRequest, InterstitialAdLoadCallback),
## InterstitialAd.full_screen_content_callback / show() / destroy(), MobileAds.initialize / set_request_configuration,
## UserMessagingPlatform.consent_information.update, load_consent_form, ConsentForm.show, show_privacy_options_form.

const NEEDED := ["InterstitialAdLoader", "InterstitialAdLoadCallback", "InterstitialAd", "FullScreenContentCallback", "AdRequest",
	"MobileAds", "UserMessagingPlatform", "ConsentRequestParameters", "RequestConfiguration"]

var _classes := {}
var _ad: Object = null
var _initialized := false

func is_available() -> bool:
	if not _classes.is_empty():
		return true
	for gc in ProjectSettings.get_global_class_list():
		_classes[str(gc["class"])] = str(gc["path"])
	for need in NEEDED:
		if not _classes.has(need):
			_classes.clear()
			return false
	return true

func _cls(name: String) -> GDScript:
	return load(_classes[name])

## --- consent + init ---------------------------------------------------------------------------------------
func start(on_done: Callable) -> void:
	var ci: Object = _cls("UserMessagingPlatform").consent_information
	var params: Object = _cls("ConsentRequestParameters").new()    # the game is not child-directed; no under-age flag is set
	ci.update(params, func() -> void: _on_consent_info_ok(on_done), func(_err: Object) -> void: _finish(on_done))

func _on_consent_info_ok(on_done: Callable) -> void:
	var ump: Object = _cls("UserMessagingPlatform")
	var ci: Object = ump.consent_information
	_refresh_consent_flags()
	if not bool(ci.get_is_consent_form_available()):
		_finish(on_done)
		return
	ump.load_consent_form(func(form: Object) -> void:
		if int(ci.get_consent_status()) == 2:     # ConsentInformation.ConsentStatus.REQUIRED
			form.show(func(_e: Object) -> void: _finish(on_done))
		else:
			_finish(on_done),
	func(_err: Object) -> void: _finish(on_done))

func _refresh_consent_flags() -> void:
	var ci: Object = _cls("UserMessagingPlatform").consent_information
	consent_status = ["unknown", "not_required", "required", "obtained"][clampi(int(ci.get_consent_status()), 0, 3)]
	privacy_options_required = int(ci.get_privacy_options_requirement_status()) == 2

func _finish(on_done: Callable) -> void:
	_refresh_consent_flags()
	var allowed := AdPolicy.consent_allows(consent_status)
	if allowed and not _initialized:
		_initialized = true
		var rc: Object = _cls("RequestConfiguration").new()
		rc.max_ad_content_rating = "T"      # historical warfare strategy game: no mature-rated ads
		_cls("MobileAds").set_request_configuration(rc)
		_cls("MobileAds").initialize()
	on_done.call(allowed)

func show_privacy_options() -> void:
	if is_available():
		_cls("UserMessagingPlatform").show_privacy_options_form(func(_e: Object) -> void: _refresh_consent_flags())

## --- interstitial ---------------------------------------------------------------------------------------------
func load_interstitial(unit_id: String, on_loaded: Callable, on_failed: Callable) -> void:
	var loader: Object = _cls("InterstitialAdLoader").new()
	var cb: Object = _cls("InterstitialAdLoadCallback").new()
	cb.on_ad_loaded = func(ad: Object) -> void:
		_ad = ad
		on_loaded.call()
	cb.on_ad_failed_to_load = func(err: Object) -> void:
		on_failed.call(str(err.message) if err != null and "message" in err else "load failed")
	loader.load(unit_id, _cls("AdRequest").new(), cb)

func show_interstitial(on_shown: Callable, on_dismissed: Callable, on_failed: Callable) -> void:
	if _ad == null:
		on_failed.call("not loaded")
		return
	var fs: Object = _cls("FullScreenContentCallback").new()
	fs.on_ad_showed_full_screen_content = func() -> void: on_shown.call()
	fs.on_ad_dismissed_full_screen_content = func() -> void:
		destroy()
		on_dismissed.call()
	fs.on_ad_failed_to_show_full_screen_content = func(err: Object) -> void:
		destroy()
		on_failed.call(str(err.message) if err != null and "message" in err else "show failed")
	_ad.full_screen_content_callback = fs
	_ad.show()

func destroy() -> void:
	if _ad != null:
		_ad.destroy()     # frees native memory (required by the plugin after dismiss / failed show)
		_ad = null
