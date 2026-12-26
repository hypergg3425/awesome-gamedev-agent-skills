class_name CampaignLayout
extends RefCounted
## Pure geometry for the campaign screen (no nodes): given the virtual viewport, safe-area insets and the banner
## height it returns the rectangle of every chrome element so the HUD, toolbar, province panel, sheets, End-turn button
## and the move bar never overlap. Used by CampaignScreen and by tests/ui_layout_check.gd.

const MARGIN := 8.0
const GAP := 6.0
const MODE_COLUMNS := 5
const MODE_COLUMNS_MAX := 8
const MODE_BTN_W := 146.0
const LEGEND_W := 190.0
const SHORT_H := 420.0
const SHORT_TB := 56.0
const TOOL_W_NARROW := 76.0  ## ... and on narrow phone windows (< 1000 virtual px)
const TOOL_W_MIN := 96.0     ## captioned toolbar buttons are wider than tall so the longest caption ("Diplomasi") fits

## Width of one map-mode button: icon + name on roomy screens, icon only (touch size) on phones.
static func mode_button_width(btn: float, compact: bool) -> float:
	return btn if compact else MODE_BTN_W

## Returns {hud, toolbar, toolbar_vertical, end, province, sheet, sheet_hides_province, modes, legend, toast, move, avail, tb, tool_w}.
static func compute(vs: Vector2, ins: Dictionary, banner: float, tool_count: int, tb: float = 52.0, province_open: bool = false, mode_count: int = 15, hud_min_h: float = 0.0) -> Dictionary:
	var a := Rect2(float(ins["left"]), float(ins["top"]), vs.x - float(ins["left"]) - float(ins["right"]),
			vs.y - float(ins["top"]) - float(ins["bottom"]) - banner)
	var compact := Layout.compact(vs)
	if vs.y < SHORT_H:
		tb = minf(tb, SHORT_TB)   # landscape phones: chrome must leave room for the map
	# the real HUD bar is tb + ~12 px tall (measured by ui_layout_check); a large text scale makes its chips taller, so the measured minimum wins
	var hud_h := maxf(maxf(tb + 12.0, 60.0), hud_min_h)
	var hud := Rect2(a.position, Vector2(a.size.x, hud_h))
	var btn := tb + (0.0 if compact else 4.0)
	var bw := maxf(btn * 1.2, TOOL_W_MIN if vs.x >= 1000.0 else TOOL_W_NARROW)
	var end_w := clampf(a.size.x * 0.2, 150.0, 230.0)
	# a horizontal toolbar must end before the End-turn button: shrink the captioned buttons first, then wrap into two rows
	var row_room := a.size.x - 2.0 * MARGIN - end_w - MARGIN
	bw = minf(bw, maxf(TOOL_W_NARROW, (row_room + GAP) / float(tool_count) - GAP))
	var one_row_w := float(tool_count) * (bw + GAP) - GAP
	var rows := 1
	if compact and one_row_w > row_room:
		rows = 2
	var per_row := int(ceil(float(tool_count) / float(rows)))
	var tool_need := float(tool_count) * (btn + GAP)
	var end_size := Vector2(end_w, btn + 6.0)
	var end := Rect2(a.end - end_size - Vector2(MARGIN, MARGIN), end_size)
	var free_h := end.position.y - hud.end.y - 2.0 * MARGIN
	var vertical := (tool_need <= free_h) and not compact
	if vertical:
		bw = minf(bw, TOOL_W_NARROW + 4.0)   # a column of captioned buttons gives the width back to the map and the sheets
	var tool_h := float(rows) * btn + float(rows - 1) * GAP
	var tool_size := Vector2(bw, tool_need - GAP + 6.0) if vertical else Vector2(float(per_row) * (bw + GAP) - GAP, tool_h)
	var tool_pos := Vector2(a.position.x + MARGIN, hud.end.y + MARGIN) if vertical else Vector2(a.position.x + MARGIN, a.end.y - MARGIN - tool_h)
	var toolbar := Rect2(tool_pos, tool_size)
	# right-hand province panel
	var pw := Layout.panel_width(a.size.x * 0.34, 400.0, 300.0)
	var pbottom := end.position.y - MARGIN
	var pmin := 90.0 if vs.y < SHORT_H else 120.0
	var province := Rect2(a.end.x - pw - MARGIN, hud.end.y + MARGIN, pw, maxf(pmin, pbottom - hud.end.y - MARGIN))
	if not vertical and province.position.x < toolbar.end.x + MARGIN:
		pbottom = minf(pbottom, tool_pos.y - MARGIN)   # the panel would sit above the toolbar: stop before it
		province.size.y = maxf(pmin, pbottom - hud.end.y - MARGIN)
	# sheets
	var sx := toolbar.end.x + MARGIN if vertical else a.position.x + MARGIN
	var sheet_bottom := toolbar.position.y - MARGIN if not vertical else a.end.y - MARGIN
	var sheet_w := minf(800.0, a.end.x - MARGIN - sx)
	var hides := false
	if compact:
		# phone: the sheet takes the whole area below the HUD; toolbar and End-turn hide while it is open
		sheet_bottom = a.end.y - MARGIN
		sx = a.position.x + MARGIN
		sheet_w = a.size.x - 2.0 * MARGIN
		hides = true
	elif sx + sheet_w + MARGIN > province.position.x:
		var fit := province.position.x - MARGIN - sx
		if fit >= 560.0:
			sheet_w = fit
		else:
			hides = true
			sheet_w = minf(800.0, a.end.x - MARGIN - sx)
	var sheet := Rect2(sx, hud.end.y + MARGIN, maxf(300.0, sheet_w), maxf(160.0, sheet_bottom - hud.end.y - MARGIN))
	# map-mode strip (horizontal pill next to / above the toolbar)
	var mode_btn := mode_button_width(btn, compact)
	var mode_room := ((toolbar.end.y if vertical else toolbar.position.y - GAP) - hud.end.y - MARGIN)
	var mode_cols := mini(mode_count, MODE_COLUMNS)
	while mode_cols < mini(mode_count, MODE_COLUMNS_MAX) and float(int(ceil(float(mode_count) / float(mode_cols)))) * (btn + 4.0) + 12.0 > mode_room:
		mode_cols += 1   # short screens: more columns instead of more rows
	# the province panel can be open while the strip is: shrink the (text-clipped) buttons instead of running under it
	var mode_x := toolbar.end.x + MARGIN if vertical else toolbar.position.x
	var mode_room_w := province.position.x - MARGIN - mode_x
	if not compact and float(mode_cols) * (mode_btn + 4.0) + 20.0 > mode_room_w:
		mode_btn = maxf(btn, (mode_room_w - 20.0) / float(mode_cols) - 4.0)
	var mode_rows := int(ceil(float(mode_count) / float(mode_cols)))
	var mode_w := float(mode_cols) * (mode_btn + 4.0) + 20.0
	var mode_h := float(mode_rows) * (btn + 4.0) + 12.0
	var modes := Rect2(Vector2(toolbar.end.x + MARGIN, toolbar.end.y - mode_h), Vector2(mode_w, mode_h)) if vertical \
			else Rect2(Vector2(toolbar.position.x, toolbar.position.y - mode_h - GAP), Vector2(mode_w, mode_h))
	modes.position.x = minf(modes.position.x, a.end.x - mode_w - MARGIN)
	# map legend: top-left under the HUD, right of the vertical toolbar
	var legend_x := (toolbar.end.x + MARGIN) if vertical else a.position.x + MARGIN
	var legend := Rect2(Vector2(legend_x, hud.end.y + MARGIN), Vector2(LEGEND_W, 40.0))
	# advisor chip: the free strip under the HUD between the map legend and the province panel
	var adv_x := legend_x + LEGEND_W + GAP
	var adv_w := clampf(province.position.x - MARGIN - adv_x, 200.0, 520.0)
	var advisor := Rect2(Vector2(adv_x, hud.end.y + MARGIN), Vector2(adv_w, 52.0))
	var toast_w := minf(600.0, a.size.x - 2.0 * MARGIN)
	var toast := Rect2(Vector2(a.position.x + (a.size.x - toast_w) * 0.5, hud.end.y + 10.0), Vector2(toast_w, 10.0))
	# move bar: between the toolbar and the End-turn button, above them when there is no room
	var left_edge := (toolbar.end.x + MARGIN) if vertical else a.position.x + MARGIN
	var move_w := minf(720.0, a.end.x - MARGIN - left_edge - (end.size.x + 2.0 * MARGIN if end.position.y > a.end.y - 160.0 else 0.0))
	var move := Rect2(Vector2(left_edge, a.end.y - MARGIN - (btn + 14.0)), Vector2(maxf(280.0, move_w), btn + 14.0))
	if not vertical:
		move.position.y = toolbar.position.y - GAP - move.size.y
		if end.intersects(move):
			move.size.x = maxf(280.0, end.position.x - MARGIN - move.position.x)
	if move.end.x > end.position.x - MARGIN and move.end.y > end.position.y:
		move.size.x = maxf(240.0, end.position.x - MARGIN - move.position.x)
	if move.end.x > province.position.x - GAP and move.end.y > province.position.y:
		move.size.x = maxf(280.0, province.position.x - GAP - move.position.x)   # an open province panel must not run under the move bar
	if province.intersects(end):   # tiny landscape phones: the province panel yields to the End-turn button
		province.size.y = maxf(60.0, end.position.y - MARGIN - province.position.y)
	return {"avail": a, "hud": hud, "toolbar": toolbar, "toolbar_vertical": vertical, "end": end, "province": province, "sheet": sheet,
		"sheet_hides_province": hides, "modes": modes, "mode_cols": mode_cols, "mode_btn_w": mode_btn, "legend": legend, "advisor": advisor, "toast": toast, "move": move, "tb": btn, "tool_w": bw, "tool_rows": rows, "compact": compact, "province_open": province_open}
