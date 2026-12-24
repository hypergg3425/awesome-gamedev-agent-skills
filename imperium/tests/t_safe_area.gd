extends TestCase
## UI.insets_from: per-axis safe-area insets; a window already inside the safe area gets none (no double inset).

func test_window_fills_screen_with_notch() -> void:
	# 2400x1080 screen, cutout 100 px on the left, window covers the whole screen
	var r := UI.insets_from(Rect2i(100, 0, 2300, 1080), Vector2i(0, 0), Vector2i(2400, 1080), Vector2(1200, 540))
	near(float(r["left"]), 50.0, 0.01, "left inset scales to viewport")
	near(float(r["right"]), 0.0, 0.01, "no right inset")
	near(float(r["top"]), 0.0, 0.01, "no top inset")

func test_os_inset_window_gets_nothing() -> void:
	# the OS already placed the window at x=100 with width 2300 (edge-to-edge off): applying the safe area again would double it
	var r := UI.insets_from(Rect2i(100, 0, 2300, 1080), Vector2i(100, 0), Vector2i(2300, 1080), Vector2(1150, 540))
	for k in ["left", "right", "top", "bottom"]:
		near(float(r[k]), 0.0, 0.01, "no %s inset for an inset window" % k)

func test_axes_independent() -> void:
	var r := UI.insets_from(Rect2i(0, 60, 2400, 960), Vector2i(0, 0), Vector2i(2400, 1080), Vector2(1200, 540))
	near(float(r["top"]), 30.0, 0.01, "top")
	near(float(r["bottom"]), 30.0, 0.01, "bottom")
	near(float(r["left"]), 0.0, 0.01, "left stays 0 when only the vertical axis is cut")

func test_degenerate() -> void:
	var r := UI.insets_from(Rect2i(0, 0, 0, 0), Vector2i.ZERO, Vector2i.ZERO, Vector2(100, 100))
	eq(float(r["left"]), 0.0, "zero window")
