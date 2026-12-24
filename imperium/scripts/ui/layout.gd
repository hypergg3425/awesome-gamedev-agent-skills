class_name Layout
extends RefCounted
## Responsive layout metrics. The project is a 1920x1080 landscape design (`canvas_items`/`expand`, landscape-locked).
## `apply()` sets Window.content_scale_factor so that the UI is laid out on a virtual canvas whose pixel density is
## chosen per device class, independent of the 1920x1080 base: on desktop one virtual pixel is `min(w/1280, h/720)`
## physical pixels (>= 0.9, the legacy 1280x720 design grid, so a 1920x1080 window lays out 1280x720 virtual px), on
## touch devices it is 1/DENSITY dp. The UI is then laid out from the resulting virtual size using three size classes
## (COMPACT / MEDIUM / REGULAR); all pixel constants in scripts/ui are expressed on that grid.

enum SizeClass { COMPACT, MEDIUM, REGULAR }

## Stretch base size (project.godot display/window/size/viewport_*): 1920x1080 landscape.
const BASE := Vector2(1920.0, 1080.0)
## Desktop UI grid: the window is mapped onto this reference size (pixel constants in the UI were authored for it).
const DESKTOP_REF := Vector2(1280.0, 720.0)
const MIN_DESKTOP_SCALE := 0.9
const MIN_TOUCH_DP := 40.0
## Compact controls (panel tabs, close buttons, list rows) are this fraction of touch_min(): panels must show content, not chrome.
const CTL_RATIO := 0.87
## On touch devices one virtual pixel is 1/DENSITY dp (160 dpi baseline), i.e. the layout is DENSITY times denser than a
## 1:1 dp mapping. 1.8 fits ~1.7x more content on a phone (800x360 -> 1372x617 virtual px on a 420 dpi 2000x900 screen)
## while body text stays ~12 dp and primary touch targets ~34 dp (panel controls ~30 dp).
const DENSITY := 1.8
## Smallest font size (virtual px) used on touch devices (about 10 dp at DENSITY).
const MIN_TOUCH_FONT := 17
## Phone browsers lay out on a virtual canvas this many pixels high (a browser tab has less room than an app).
const WEB_TOUCH_VIRTUAL_H := 563.0

## Test hooks: force touch metrics (dpi > 0) so desktop runs can exercise the phone code path.
static var override_dpi := 0.0
static var override_mobile := false
static var _installed := false

## Connects the window resize handler once. Call from every entry scene (idempotent).
static func install(window: Window) -> void:
	if _installed:
		return
	_installed = true
	TapGuard.install(window.get_tree())
	window.size_changed.connect(func() -> void: apply(window))
	apply(window)

static func is_touch_device() -> bool:
	return override_mobile or OS.get_name() in ["Android", "iOS"] or OS.has_feature("mobile") or WebPerf.is_touch_web()

static func dpi() -> float:
	if override_dpi > 0.0:
		return override_dpi
	if OS.has_feature("web"):
		return 160.0 * WebPerf.render_scale()   # CSS px are dp in a browser; the canvas may be rendered below the device density
	var d := float(DisplayServer.screen_get_dpi())
	return d if d > 0.0 else 160.0

## Physical pixels per virtual pixel that the stretch mode alone (1920x1080 base) would produce.
static func base_scale(win: Vector2) -> float:
	return maxf(0.01, minf(win.x / BASE.x, win.y / BASE.y))

## Desired physical pixels per virtual pixel.
static func target_scale(win: Vector2) -> float:
	var sb := maxf(0.01, minf(win.x / DESKTOP_REF.x, win.y / DESKTOP_REF.y))
	if is_touch_device():
		if override_dpi <= 0.0 and WebPerf.is_touch_web():
			return clampf(win.y / WEB_TOUCH_VIRTUAL_H, 0.5, 3.5)
		var s := clampf(dpi() / 160.0 / DENSITY, MIN_DESKTOP_SCALE, 3.5)
		s = minf(s, win.y / 360.0)      # never fewer than 360 virtual px of height
		s = maxf(s, win.y / 960.0)      # never more than 960
		return s
	return maxf(sb, MIN_DESKTOP_SCALE)

## Applies the content scale factor; returns the virtual size.
static func apply(window: Window) -> Vector2:
	var win := Vector2(window.size)
	if win.x < 2.0 or win.y < 2.0:
		return BASE
	var f := target_scale(win) / base_scale(win)
	f = clampf(f, 0.5, 8.0)
	if absf(window.content_scale_factor - f) > 0.001:
		window.content_scale_factor = f
	return virtual_size(window)

static func virtual_size(window: Window) -> Vector2:
	return window.get_visible_rect().size if window.get_viewport() != null else BASE

static func size_class(vs: Vector2) -> SizeClass:
	# phones are always COMPACT in landscape (their virtual height is ~480..680 px)
	if vs.y < 560.0 or vs.x < 980.0 or (is_touch_device() and vs.y < 700.0):
		return SizeClass.COMPACT
	if vs.y < 700.0 or vs.x < 1200.0:
		return SizeClass.MEDIUM
	return SizeClass.REGULAR

static func compact(vs: Vector2) -> bool:
	return size_class(vs) == SizeClass.COMPACT

## Minimum edge of primary chrome (HUD chips, toolbar, End turn) in virtual pixels: 40 dp on touch devices, capped at 10% of
## the screen height so a landscape phone keeps room for the map (>= 44 px, <= 64 px); 44 px on desktop.
static func touch_min(window: Window = null) -> float:
	if not is_touch_device() or window == null:
		return 44.0
	var win := Vector2(window.size)
	var cap := clampf(virtual_size(window).y * 0.10, 44.0, 64.0)
	return clampf(MIN_TOUCH_DP * (dpi() / 160.0) / target_scale(win), 44.0, cap)

## Virtual pixels covered by `dp` density-independent pixels on the main window (movement slops, touch tolerances).
static func dp_px(dp: float) -> float:
	var loop := Engine.get_main_loop()
	var win: Window = (loop as SceneTree).root if loop is SceneTree else null
	var scale := target_scale(Vector2(win.size)) if win != null and win.size.x > 1 else 1.0
	return dp * (dpi() / 160.0) / maxf(scale, 0.01)

## Usable width of a side panel (province panel, sheets) for a given available width.
static func panel_width(avail_w: float, want: float, min_w: float = 320.0) -> float:
	return clampf(minf(want, avail_w * 0.92), minf(min_w, avail_w), avail_w)

## touch_min() for the main window (0 on desktop): lets widget helpers that have no window at hand size their buttons.
static func touch_px() -> float:
	if not is_touch_device():
		return 0.0
	var loop := Engine.get_main_loop()
	var win: Window = (loop as SceneTree).root if loop is SceneTree else null
	return touch_min(win) if win != null else 0.0

## Height of compact controls (panel tabs, panel close buttons, buttons in lists): 40..56 px on touch devices, 44 px on desktop.
static func ctl_px() -> float:
	if not is_touch_device():
		return 44.0
	return clampf(touch_px() * CTL_RATIO, 40.0, 56.0)

## Height of tab strips and of the icon buttons in a panel header (a notch below ctl_px(): 40..48 px on touch devices).
static func tab_px() -> float:
	if not is_touch_device():
		return 44.0
	return clampf(ctl_px() * 0.85, 40.0, 48.0)
