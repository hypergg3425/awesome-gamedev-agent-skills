class_name AdBackend
extends RefCounted
## Interface between AdManager (policy) and an ad SDK. PluginAdBackend implements it with the Poing Studios AdMob
## plugin; tests use a fake. Callbacks are plain Callables so the manager never touches plugin classes.

var consent_status := "unknown"            ## unknown | not_required | required | obtained
var privacy_options_required := false

func is_available() -> bool:
	return false

## Run consent (UMP) and SDK initialisation; calls on_done(can_request_ads: bool) exactly once.
func start(_on_done: Callable) -> void:
	pass

## Request one interstitial. Exactly one of on_loaded() / on_failed(message: String) is called.
func load_interstitial(_unit_id: String, _on_loaded: Callable, _on_failed: Callable) -> void:
	pass

## Show the loaded interstitial. on_shown() / on_dismissed() / on_failed(message: String); the ad is single use.
func show_interstitial(_on_shown: Callable, _on_dismissed: Callable, _on_failed: Callable) -> void:
	pass

func show_privacy_options() -> void:
	pass

func destroy() -> void:
	pass
