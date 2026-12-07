extends Node
## AdManager (autoload "Ads"). One full-screen interstitial every AdConfig.INTERVAL_TURNS turns the player ends, in
## campaign play only. No banner exists. The manager listens to Game.turn_ended, keeps a persisted turn counter
## (Settings "ad_turn_counter"), preloads the ad, and shows it at a safe moment: after the turn has finished
## processing, never over a dialog / battle report / tutorial, never while a finger is down, never twice within
## AdConfig.MIN_GAP_MSEC. While the ad is up game audio is muted and the tree is paused; both are restored.
## Any problem (no plugin, no consent, not loaded, load failure) is a silent no-op: the game is never affected.

signal state_changed(state: String)

var state := "idle"    # idle | unavailable | consent | loading | loaded | showing | failed
var last_error := ""
var backend: AdBackend = null
var clock: Callable = Time.get_ticks_msec          ## injectable for tests
var context: Callable = Callable()                 ## injectable for tests: returns the dictionary documented at _ui_context()
var game_paused := false

var _can_request := false
var _loaded := false
var _loading := false
var _pending_since := -1
var _last_shown := -1
var _next_load_at := 0
var _touches := 0
var _saved_master_mute := false
var _saved_tree_paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.get_name() not in ["Android", "iOS"] or not bool(Settings.get_value("ads_enabled")):
		_set_state("unavailable")
		return
	var plugin := PluginAdBackend.new()
	if not plugin.is_available():
		last_error = "AdMob plugin not installed"
		_set_state("unavailable")
		return
	attach_backend(plugin)
	_connect_game.call_deferred()

func _connect_game() -> void:
	Game.turn_ended.connect(func(_summary: Dictionary) -> void: on_turn_ended())

## Start the consent / init / preload sequence on `b`. Also the seam used by tests (fake backend).
func attach_backend(b: AdBackend) -> void:
	backend = b
	if not b.is_available():
		_set_state("unavailable")
		return
	_set_state("consent")
	b.start(func(allowed: bool) -> void:
		_can_request = allowed
		_set_state("idle" if allowed else "unavailable"))

func _set_state(s: String) -> void:
	state = s
	state_changed.emit(s)

var consent_status: String:
	get:
		return backend.consent_status if backend != null else "unknown"
var privacy_options_required: bool:
	get:
		return backend != null and backend.privacy_options_required

func show_privacy_options() -> void:
	if backend != null:
		backend.show_privacy_options()

func status_text_key() -> String:
	return "ADS_STATE_" + state.to_upper()

## Banners were removed; kept only because UI.bottom_reserve() still reads it. Always zero.
func reserved_height() -> float:
	return 0.0

## --- turn counting + scheduling -----------------------------------------------------------------------------------
func turn_counter() -> int:
	return int(Settings.get_value("ad_turn_counter"))

## Called once per fully processed turn. Counts it (unless tutorial / not campaign) and arms a show when due.
func on_turn_ended() -> void:
	var ctx := _ui_context()
	if not bool(ctx["campaign"]) or bool(ctx["tutorial"]):
		return
	var n := turn_counter() + 1
	Settings.set_value("ad_turn_counter", n)
	if AdPolicy.is_due(n):
		_pending_since = int(clock.call())
	if n % AdConfig.INTERVAL_TURNS >= AdConfig.INTERVAL_TURNS - 2 or n % AdConfig.INTERVAL_TURNS == 0:
		_preload()     # two turns ahead, so the ad is ready (and fresh: loaded ads expire) when it is due

func _process(_dt: float) -> void:
	tick()

## Polled; shows the armed ad as soon as the moment is safe, drops it after SAFE_WAIT_MSEC.
func tick() -> void:
	if _pending_since < 0 or state == "showing":
		return
	var now := int(clock.call())
	if now - _pending_since > AdConfig.SAFE_WAIT_MSEC:
		_pending_since = -1
		return
	if not _loaded:
		_preload()
		return
	if now - _pending_since < AdConfig.SETTLE_MSEC or not AdPolicy.gap_ok(now, _last_shown) or not _safe_now():
		return
	_show()

func _safe_now() -> bool:
	var ctx := _ui_context()
	return bool(ctx["campaign"]) and not bool(ctx["tutorial"]) and not bool(ctx["dialog"]) and not bool(ctx["busy"]) \
		and not bool(ctx["touching"]) and _touches == 0

## {campaign, tutorial, dialog, busy, touching}: campaign = a live campaign screen with state; dialog = any modal
## (event, battle report, request, pause menu) open; busy = turn resolving, game over or events pending.
func _ui_context() -> Dictionary:
	if context.is_valid():
		return context.call()
	var scene := get_tree().current_scene if is_inside_tree() else null
	var campaign := scene is CampaignScreen and Game.has_state()
	var ctx := {"campaign": campaign, "tutorial": false, "dialog": false, "busy": false,
		"touching": Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)}
	if campaign:
		var cs: CampaignScreen = scene
		ctx["dialog"] = cs.overlay_layer.get_child_count() > 0
		for c in cs.get_children():
			if c is Tutorial:
				ctx["tutorial"] = true
		ctx["busy"] = Game.turn_busy or bool(Game.state.get("game_over", false)) or not Game.pending_events().is_empty()
	return ctx

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		_touches += 1 if (e as InputEventScreenTouch).pressed else -1
		_touches = maxi(_touches, 0)

## --- load / show ----------------------------------------------------------------------------------------------------
func _preload() -> void:
	if _loaded or _loading or not _can_request or backend == null or int(clock.call()) < _next_load_at:
		return
	_loading = true
	_set_state("loading")
	backend.load_interstitial(AdConfig.interstitial_unit(),
		func() -> void:
			_loading = false
			_loaded = true
			_set_state("loaded"),
		func(msg: String) -> void:
			_loading = false
			last_error = msg
			_next_load_at = int(clock.call()) + AdConfig.RETRY_LOAD_MSEC
			_set_state("failed"))

func _show() -> void:
	_pending_since = -1
	_loaded = false
	_last_shown = int(clock.call())
	_set_state("showing")
	_enter_ad()
	backend.show_interstitial(func() -> void: pass, func() -> void: _leave_ad(), func(msg: String) -> void:
		last_error = msg
		_leave_ad())

## Mute game audio and pause the game for the duration of the ad; _leave_ad() restores the previous values.
func _enter_ad() -> void:
	var master := AudioServer.get_bus_index("Master")
	_saved_master_mute = AudioServer.is_bus_mute(master)
	AudioServer.set_bus_mute(master, true)
	game_paused = true
	if is_inside_tree():
		_saved_tree_paused = get_tree().paused
		get_tree().paused = true

func _leave_ad() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), _saved_master_mute)
	game_paused = false
	if is_inside_tree():
		get_tree().paused = _saved_tree_paused
	_set_state("idle")

func _exit_tree() -> void:
	if backend != null:
		backend.destroy()
