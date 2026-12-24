class_name ProvincePanel
extends PanelContainer
## Right-hand province inspector: info, construction, military. Shown when a province is selected.

var screen: CampaignScreen
var pid := ""
var tab := "info"
var root: VBoxContainer
var head: HBoxContainer
var tabs_row: HBoxContainer
var head_gap: Control   ## fills the header while the name sits on its own row (narrow panels)
var body: VBoxContainer
var title: Label
var flag: FlagView
var wanted := false         ## a province is selected (the panel may still be hidden while a sheet covers it)
var suppressed := false
var highlight_bid := ""     ## the advisor's suggested building: its row is tinted and scrolled into view
var _hl_row: Control
var _was_tight := false
var _open_info := {}        ## tight panels hide each building's effect line until its name is tapped (bid -> true)

func _init(p_screen: CampaignScreen) -> void:
	screen = p_screen
	theme_type_variation = "Sheet"
	root = VBoxContainer.new()
	root.add_theme_constant_override("separation", 3)
	add_child(root)
	head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	root.add_child(head)
	flag = FlagView.make({}, Color.GRAY, Vector2(46, 31))
	head.add_child(flag)
	title = UI.label("", "Sub")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head_gap = Control.new()
	head_gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_gap.visible = false
	head.add_child(head_gap)
	head.add_child(UI.icon_button("zoom_in", func() -> void: screen.mapview.focus_province(pid, 4.5), Loc.t("UI_FOCUS"), Layout.tab_px()))
	head.add_child(UI.icon_button("close", func() -> void:
		dismiss()
		screen.cmap.select(""), Loc.t("UI_CLOSE"), Layout.tab_px()))
	tabs_row = HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 4)
	root.add_child(tabs_row)
	for t in [["info", "PTAB_INFO"], ["build", "PTAB_BUILD"], ["army", "PTAB_ARMY"]]:
		var id: String = t[0]
		var b := UI.button(Loc.t(t[1]), func() -> void:
			tab = id
			refresh(), "Tab")
		b.custom_minimum_size = Vector2(0, Layout.tab_px())
		b.clip_text = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_meta("tab", id)
		b.set_meta("key", t[1])
		tabs_row.add_child(b)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 4)
	root.add_child(UI.scroll(body))
	Loc.language_changed.connect(func(_l: String) -> void:
		for b in tabs_row.get_children():
			(b as Button).text = Loc.t(str(b.get_meta("key")))
		refresh())

func place(r: Rect2) -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	custom_minimum_size = Vector2(r.size.x, 0)
	position = r.position
	size = r.size
	clip_contents = true
	if _tight() != _was_tight:
		refresh()

## A landscape phone: the panel is both narrow and short, so every row of chrome counts. Tight panels merge name and buttons into one
## header row (no flag: the Info tab names the owner) and show building rows in a condensed form, so several fit without scrolling.
func _tight() -> bool:
	return size.x < 420.0 and size.y < 330.0

func show_province(p_pid: String) -> void:
	pid = p_pid
	wanted = true
	apply_visibility()
	refresh()

func dismiss() -> void:
	wanted = false
	visible = false

func apply_visibility() -> void:
	var v := wanted and not suppressed
	if v and not visible:
		visible = true
		Anim.pop_in(self)
	else:
		visible = v

func refresh() -> void:
	if not wanted or not visible or pid == "" or not Game.has_state():
		return
	var s: Dictionary = Game.state
	var p: Dictionary = s["provinces"][pid]
	var owner: String = p["owner"]
	_was_tight = _tight()
	flag.visible = not _was_tight
	title.text = Defs.province_name(pid)
	_fit_title.call_deferred()
	flag.setup(s["countries"][owner].get("flag", {}), Util.color_from(s["countries"][owner].get("color", "#888")))
	for b in tabs_row.get_children():
		(b as Button).theme_type_variation = "Primary" if b.get_meta("tab") == tab else "Tab"
	UI.clear(body)
	_hl_row = null
	match tab:
		"info":
			_info(s, p)
		"build":
			_build(s, p)
		"army":
			_army(s, p)
	_shrinkable(body)
	_shrinkable(head)
	if _hl_row != null:
		_scroll_to.call_deferred(_hl_row)

## Scrolls the build list so the advisor's building is the first row in view (on a phone the panel shows about one row).
func _scroll_to(row: Control) -> void:
	if not is_instance_valid(row) or not row.is_inside_tree() or not (body.get_parent() is ScrollContainer):
		return
	await get_tree().process_frame   # the list has to be laid out first
	if is_instance_valid(row) and row.is_inside_tree():
		(body.get_parent() as ScrollContainer).scroll_vertical = maxi(0, int(row.get_global_rect().position.y - body.get_global_rect().position.y) - 4)

# Make every button/progress label shrinkable so long (e.g. Turkish) text can never
# widen the panel beyond the viewport.
func _shrinkable(n: Node) -> void:
	for ch in n.get_children():
		if ch is Button:
			(ch as Button).clip_text = true
		elif ch is Label and (ch as Label).autowrap_mode == TextServer.AUTOWRAP_OFF and n is VBoxContainer and (ch as Label).horizontal_alignment != HORIZONTAL_ALIGNMENT_CENTER:
			(ch as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		elif ch is Label and (ch as Label).autowrap_mode == TextServer.AUTOWRAP_OFF and not (ch as Label).clip_text and ch.size_flags_horizontal & Control.SIZE_EXPAND:
			(ch as Label).clip_text = true
			(ch as Label).text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_shrinkable(ch)

## The province name is one line when it fits (smaller font if needed), two lines otherwise - never an ellipsis.
func _fit_title() -> void:
	if not is_inside_tree():
		return
	# a phone-width panel has no room for the name beside flag + two buttons: give it a row of its own
	var narrow := size.x < 420.0 and not _tight()
	if narrow != (title.get_parent() == root):
		title.reparent(root if narrow else head, false)
		if narrow:
			root.move_child(title, head.get_index() + 1)
		else:
			head.move_child(title, 1)
		head_gap.visible = narrow
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		await get_tree().process_frame
	if not is_inside_tree() or title.size.x < 20.0:
		return
	# the small-caps title face is wider than the plain text: measure the upper-case form, wrap rather than trim
	var f := title.get_theme_font("font")
	# width the name may take, from the panel itself (the label's own size already contains its minimum, so it can never tell us to shrink)
	var width := custom_minimum_size.x - get_theme_stylebox("panel").get_minimum_size().x   # the placed width, not `size` (which a too wide child inflates)
	if title.get_parent() == head:
		for ch in head.get_children():
			if ch != title and ch is Control and (ch as Control).visible:
				width -= (ch as Control).get_combined_minimum_size().x + float(head.get_theme_constant("separation"))
	var px := UI.fs(21)
	var min_px := 14 if _tight() else 15
	while px > min_px and f.get_string_size(Loc.upper(title.text), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
		px -= 1
	title.add_theme_font_size_override("font_size", px)
	title.clip_text = false
	title.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	var wraps := f.get_string_size(Loc.upper(title.text), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wraps else TextServer.AUTOWRAP_OFF
	# a wrapped label inside a squeezed header otherwise keeps a one-pixel height and the name vanishes
	title.custom_minimum_size.y = f.get_multiline_string_size(Loc.upper(title.text), HORIZONTAL_ALIGNMENT_LEFT, width, px).y if wraps else 0.0

func _info(s: Dictionary, p: Dictionary) -> void:
	var pd: Dictionary = Defs.provinces[pid]
	var owner: String = p["owner"]
	var me: String = Game.active_player
	var c: Dictionary = s["countries"][owner]
	var calc := EconomySystem.province_calc(s, pid)
	var box := Sheet.card(body)
	Sheet.kv(box, Loc.t("P_OWNER"), GS.country_name(s, owner))
	if p["controller"] != owner:
		Sheet.kv(box, Loc.t("P_OCCUPIED_BY"), GS.country_name(s, p["controller"]), "", UI.BAD)
	var terr := UI.stat("terrain_" + str(pd["terrain"]), Fmt.terrain_name(str(pd["terrain"])), Color("d8d0b8"), "", "Small")
	box.add_child(terr)
	Sheet.kv(box, Loc.t("P_POP"), UI.fmt(float(p["pop"]) * 1000.0), Loc.t("TIP_POP"))
	Sheet.kv(box, Loc.t("P_DEV"), Util.dec(float(p["dev"]), 1), Loc.t("TIP_DEV"))
	Sheet.kv(box, Loc.t("P_CULTURE"), Fmt.culture_name(str(p["culture"])) if Loc.has_key("CULT_" + str(p["culture"]).to_upper()) else str(p["culture"]))
	Sheet.kv(box, Loc.t("P_RELIGION"), Fmt.religion_name(str(p["religion"])) if Loc.has_key("REL_" + str(p["religion"]).to_upper()) else str(p["religion"]))
	var ut := PopulationSystem.unrest_target(s, pid)
	var tip: Array = []
	for k in ut["parts"]:
		tip.append("%s: %s" % [Loc.t(k), UI.signed(float(ut["parts"][k]), 1)])
	var ub := UI.progress(float(p["unrest"]), 100.0, UI.BAD if float(p["unrest"]) > 50.0 else UI.GOLD, "%s %d" % [Loc.t("P_UNREST"), int(p["unrest"])])
	ub.tooltip_text = "\n".join(tip)
	box.add_child(ub)
	var eco := Sheet.card(body)
	Sheet.header(eco, Loc.t("P_ECONOMY"))
	Sheet.kv(eco, Loc.t("P_TAX"), Util.dec(float(calc["tax"]), 1))
	Sheet.kv(eco, Loc.t("P_PRODUCTION"), Util.dec(float(calc["production"]), 1))
	Sheet.kv(eco, Loc.t("P_COMMERCE"), Util.dec(float(calc["commerce"]), 1))
	Sheet.kv(eco, Loc.t("P_MANPOWER"), Util.dec(float(calc["manpower"]), 1))
	Sheet.kv(eco, Loc.t("P_FOOD"), UI.signed(float(calc["food_prod"]) - float(calc["food_cons"]), 0), "", UI.color_for(float(calc["food_prod"]) - float(calc["food_cons"])))
	for r in ["iron", "wood", "stone", "coal", "lux"]:
		var amt := float(calc["mats"][r])
		if amt >= 0.05:
			eco.add_child(UI.stat(Fmt.RES_ICON[r], "%s / %s" % [Util.dec(amt, 1), Loc.t("UI_TURN_SHORT")], Fmt.RES_COLOR[r], Loc.t("RES_" + r.to_upper()), "Small"))
	var mil := Sheet.card(body)
	Sheet.header(mil, Loc.t("P_DEFENCE"))
	Sheet.kv(mil, Loc.t("P_FORT"), Util.dec(Mods.fort_level(s, pid), 1))
	if me_can_see_supply():
		Sheet.kv(mil, Loc.t("P_SUPPLY"), Util.dec(MilitarySystem.supply_cap(s, Game.active_player, pid), 1))
	if p.get("siege") != null:
		mil.add_child(UI.progress(float(p["siege"]["progress"]), 1.0, UI.BAD, Loc.t("P_SIEGE")))
	var claims: Array = p["claims"]
	if not claims.is_empty():
		var names: Array = []
		for cl in claims:
			names.append(GS.country_name(s, cl))
		Sheet.kv(mil, Loc.t("P_CLAIMS"), ", ".join(names))
	# actions
	if owner == Game.active_player and p["controller"] == owner:
		var cost := ConstructionSystem.develop_cost(s, owner, pid)
		var b := UI.button(Loc.tf("P_DEVELOP", {"gold": int(cost["gold"]), "admin": int(cost["admin"])}), func() -> void:
			var r := Game.cmd_develop(pid)
			if r.get("ok", false):
				Audio.sfx("coin"), "", "plus")
		body.add_child(b)
	elif owner != Game.active_player and s["countries"][owner].get("alive", false) and owner != "REB":
		body.add_child(UI.button(Loc.tf("P_OPEN_DIPLO", {"country": GS.country_name(s, owner)}), func() -> void:
			screen.open_sheet("diplomacy")
			PanelsDiplomacy.focus_country(owner), "", "diplomacy"))

func me_can_see_supply() -> bool:
	return true

func _build(s: Dictionary, p: Dictionary) -> void:
	var owner: String = p["owner"]
	var me: String = Game.active_player
	if owner != me:
		body.add_child(UI.label(Loc.t("P_NOT_YOURS"), "Small", -1, true))
		return
	var slots := Mods.building_slots(p)
	var used := Mods.used_slots(p)
	var tight := _tight()
	var info := body if tight else Sheet.card(body)   # tight: the list shares one card and the slots become its first line
	if not tight:
		Sheet.kv(info, Loc.t("P_SLOTS"), "%d / %d" % [used, slots])
	for i in (p["queue"] as Array).size():
		var q: Dictionary = p["queue"][i]
		var h := HBoxContainer.new()
		h.add_child(UI.icon_rect("b_" + str(q["bid"]), 26, UI.GOLD_LIGHT))
		var l := UI.label("%s %s  (%d/%d)" % [Defs.building_name(q["bid"]), Fmt.roman(int(q["level"])), int(q["total"]) - int(q["left"]), int(q["total"])], "Small")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var idx := i
		h.add_child(UI.icon_button("cross", func() -> void:
			Dialogs.confirm(screen.overlay_layer, Loc.t("UI_CANCEL_BUILD"), Loc.t("CONFIRM_CANCEL_BUILD"), func() -> void: Game.cmd_cancel_build(pid, idx), "", false), Loc.t("UI_CANCEL"), 38.0))
		info.add_child(h)
	var cats := {}
	for bid in Defs.buildings:
		var cat: String = Defs.buildings[bid]["category"]
		if not cats.has(cat):
			cats[cat] = []
		cats[cat].append(bid)
	var shared := Sheet.card(body) if tight else null
	for cat in ["economic", "military", "administrative", "infrastructure", "social"]:
		var box := shared if tight else Sheet.card(body)
		if tight:
			var hl := UI.label(Loc.t("BCAT_" + cat.to_upper()), "Value")
			hl.add_theme_color_override("font_color", UI.GOLD_LIGHT)
			hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if cat == "economic":   # the slot count shares the first category line
				var hh := HBoxContainer.new()
				hh.add_child(hl)
				hh.add_child(UI.label("%d / %d" % [used, slots], "Small"))
				hh.tooltip_text = Loc.t("P_SLOTS")
				box.add_child(hh)
			else:
				box.add_child(hl)
		else:
			Sheet.header(box, Loc.t("BCAT_" + cat.to_upper()))
		for bid in cats.get(cat, []):
			_building_row(box, s, p, bid)

func _building_row(box: VBoxContainer, s: Dictionary, p: Dictionary, bid: String) -> void:
	var b: Dictionary = Defs.buildings[bid]
	var lv := int(p["buildings"].get(bid, 0))
	var chk := ConstructionSystem.can_build(s, Game.active_player, pid, bid)
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	var h := HBoxContainer.new()
	h.add_child(UI.icon_rect("b_" + bid, 30, UI.GOLD_LIGHT if lv > 0 else Color(0.6, 0.6, 0.6)))
	var nm := UI.label("%s  %s/%d" % [Defs.building_name(bid), str(lv), int(b["max_level"])], "Value")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # a long name wraps; it used to be cut to "Administrative Ce" / "Verg"
	nm.custom_minimum_size.x = 60.0
	if bid == highlight_bid:
		nm.add_theme_color_override("font_color", UI.GOLD_LIGHT)
		_hl_row = row
	nm.tooltip_text = Fmt.effects_text(b["effects"])
	if Loc.has_key("BDESC_" + bid.to_upper()):
		nm.tooltip_text = Loc.t("BDESC_" + bid.to_upper()) + "\n" + nm.tooltip_text
	h.add_child(nm)
	var btn: Button
	if chk["ok"]:
		btn = UI.button(Loc.t("UI_BUILD") if lv == 0 else Loc.t("UI_UPGRADE"), func() -> void: _try_build(bid, chk), "Primary")
	else:
		btn = UI.button(Loc.t("UI_BUILD") if lv == 0 else Loc.t("UI_UPGRADE"), func() -> void:
			screen.toast(NoteFmt.error_text(chk["reason"], chk.get("params", {})), "warning"))
		btn.disabled = lv >= int(b["max_level"]) or (chk["reason"] in ["BUILD_ERR_MAX"])
		btn.modulate = Color(1, 1, 1, 0.6)
	btn.custom_minimum_size = Vector2(140 if size.x >= 420.0 else 104, 44)   # a phone-width panel leaves the name more room
	var tight := _tight()
	if tight:
		btn.custom_minimum_size = Vector2(100, 40)
		btn.add_theme_font_size_override("font_size", UI.fs(17))
	btn.clip_text = true
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # a name wrapped to three lines must not stretch the button
	h.add_child(btn)
	row.add_child(h)
	var sub := UI.label(Fmt.effects_text(b["effects"]), "Tiny", -1, true)
	row.add_child(sub)
	if tight:
		# the effect line costs a row of height: it is shown for the advisor's pick and for any building whose name was tapped
		sub.visible = bid == highlight_bid or _open_info.has(bid)
		nm.mouse_filter = Control.MOUSE_FILTER_STOP
		nm.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				sub.visible = not sub.visible
				if sub.visible:
					_open_info[bid] = true
				else:
					_open_info.erase(bid))
	if chk.has("cost"):
		var costs := Fmt.cost_row(chk["cost"], _have())
		if tight:
			costs.add_child(UI.label(Loc.tf("UI_BUILD_TIME", {"n": int(chk["time"])}), "Tiny"))
		row.add_child(costs)
		if not tight:
			row.add_child(UI.label(Loc.tf("UI_BUILD_TIME", {"n": int(chk["time"])}), "Tiny"))
		var roi := Fmt.building_roi_line(s, Game.active_player, pid, bid, float(chk["cost"].get("gold", 0.0)), tight)
		if roi != "":
			var rl := UI.label(roi, "Tiny", -1, true)
			rl.add_theme_color_override("font_color", UI.GOOD)
			if tight:
				rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				costs.add_child(rl)   # one wrapping line of cost, time and return instead of three rows
			else:
				row.add_child(rl)
	elif not chk["ok"] and chk["reason"] != "BUILD_ERR_MAX":
		var rl := UI.label(NoteFmt.error_text(chk["reason"], chk.get("params", {})), "Tiny")
		rl.add_theme_color_override("font_color", UI.BAD)
		row.add_child(rl)
	box.add_child(row)
	box.add_child(UI.hsep())

func _have() -> Dictionary:
	var c := Game.pc()
	var d := {"gold": c["gold"]}
	for k in c["stock"]:
		d[k] = c["stock"][k]
	return d

func _try_build(bid: String, chk: Dictionary) -> void:
	if not (chk["shortage"] as Dictionary).is_empty():
		var gold := ConstructionSystem.buy_cost(Game.state, chk["shortage"])
		Dialogs.confirm(screen.overlay_layer, Loc.t("BUILD_BUY_TITLE"), Loc.tf("BUILD_BUY_TEXT", {"gold": int(gold)}), func() -> void:
			if Game.cmd_build(pid, bid, true).get("ok", false):
				Audio.sfx("coin"), Loc.t("UI_BUY_AND_BUILD"))
		return
	var r := Game.cmd_build(pid, bid, false)
	if r.get("ok", false):
		Audio.sfx("coin")

func _army(s: Dictionary, p: Dictionary) -> void:
	var me: String = Game.active_player
	var present := FogUI.armies_at(s, pid)
	if present.is_empty():
		var blind: bool = FogUI.on(s) and not VisionSystem.is_visible(s, me, pid)
		body.add_child(UI.label(Loc.t("FOG_NO_REPORTS") if blind else Loc.t("P_NO_ARMIES"), "Small", -1, true))
	for aid in present:
		var a: Dictionary = s["armies"][aid]
		var box := Sheet.card(body)
		var h := HBoxContainer.new()
		var own: bool = a["owner"] == me
		h.add_child(FlagView.make(s["countries"][a["owner"]].get("flag", {}), Util.color_from(s["countries"][a["owner"]].get("color", "#888")), Vector2(38, 25)))
		var tl := UI.label(GS.country_name(s, a["owner"]), "Value")
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(tl)
		if a.get("naval", false):
			h.add_child(UI.icon_rect("unit_naval", 26.0))
		h.add_child(UI.label("%s" % UI.fmt(UnitUtil.army_size(a)), "Num"))
		box.add_child(h)
		box.add_child(UI.label(Fmt.unit_comp(a), "Tiny", -1, true))
		Sheet.kv(box, Loc.t("MIL_MORALE"), Util.pct_n(float(a["morale"])))
		Sheet.kv(box, Loc.t("MIL_GENERAL"), Fmt.general_text(a["general"]))
		if own:
			var bh := HBoxContainer.new()
			var sel := UI.button(Loc.t("MIL_SELECT") if Game.selected_army != aid else Loc.t("MIL_SELECTED"), func() -> void: screen.select_army(aid), "Primary" if Game.selected_army == aid else "", "move")
			sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bh.add_child(sel)
			if not (a["path"] as Array).is_empty():
				bh.add_child(UI.button(Loc.t("MIL_STOP"), func() -> void: Game.cmd_cancel_move(aid)))
			box.add_child(bh)
	if p["owner"] == me and p["controller"] == me:
		var rec := Sheet.card(body)
		Sheet.header(rec, Loc.t("MIL_RECRUIT_HERE"))
		var shown := 0
		for uid in UnitUtil.recruit_list(s, me):
			var u: Dictionary = Defs.units[uid]
			var chk := MilitarySystem.can_recruit(s, me, pid, uid)
			if not chk["ok"] and chk["reason"] in ["RECRUIT_ERR_PORT", "RECRUIT_ERR_TECH"]:
				continue
			# show only the best unit per class plus specials, to keep the list short
			if uid != UnitUtil.best_of(s, me, u["cls"]) and not (uid in s["countries"][me]["special_units"]):
				continue
			var rh := HBoxContainer.new()
			rh.add_child(UnitArt.rect(uid, 40.0) if UnitArt.texture(uid) != null else UI.icon_rect("unit_" + str(u["cls"]), 28, UI.GOLD_LIGHT))
			var ul := UI.label(Defs.unit_name(uid), "Value")
			ul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rh.add_child(ul)
			var rb := UI.button(Loc.t("UI_RECRUIT"), func() -> void:
				var r := Game.cmd_recruit(pid, uid)
				if r.get("ok", false):
					Audio.sfx("recruit"), "Primary" if chk["ok"] else "")
			rb.disabled = not chk["ok"]
			rb.custom_minimum_size = Vector2(110, 44)
			rh.add_child(rb)
			rec.add_child(rh)
			var cost := MilitarySystem.recruit_cost(s, me, uid)
			rec.add_child(Fmt.cost_row(cost, _have()))
			if not chk["ok"]:
				rec.add_child(UI.label(NoteFmt.error_text(chk["reason"], chk.get("params", {})), "Tiny"))
			shown += 1
