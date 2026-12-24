extends Control
## Nation selection on a live map preview, with difficulty and hot-seat options.

var state: Dictionary
var mapview: MapView
var cmap: CampaignMap
var info: VBoxContainer
var list: CountryList
var search: LineEdit
var chosen := ""
var difficulty := "normal"
var hotseat: Array = []
var def: Dictionary
var start_btn: Button
var hot_label: Label
var scope_mode := RegionScope.MODE_WORLD   ## chosen map scope (see RegionScope)
const PINNED_OPTIONS_BELOW_H := 640.0   ## viewport height (virtual px) under which scope / difficulty are pinned above the start button
var title_label: Label   ## the chosen country's name (at most two lines; longer names continue in a small line below)
var scope_box: HBoxContainer
var scope_info: Label
var size_box: HBoxContainer   ## theatre size (small / medium / large), visible in Regional mode
const RECOMMENDED_COUNT := 4

func _ready() -> void:
	Layout.install(get_window())
	theme = UI.theme()
	def = Defs.all_scenarios().get(Nav.scenario_id, {})
	if def.is_empty():
		Nav.go(get_tree(), "scenarios")
		return
	var def_player := str(def.get("default_player", def["countries"].keys()[0]))
	state = ScenarioLoader.build(def, def_player, "normal", 1)
	scope_mode = RegionScope.resolve(str(Settings.get_value("map_scope")), (def["countries"] as Dictionary).size(), PerfProfile.tier())
	Game.state = state
	Game.active_player = def_player
	mapview = MapView.new()
	mapview.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(mapview)
	mapview.setup(Defs.load_geometry(), Defs.map_meta)
	cmap = CampaignMap.new()
	cmap.attach(mapview, Defs.load_geometry())
	cmap.show_armies = false
	var gest := GestureLayer.attach(mapview, self)
	gest.province_tapped.connect(func(pid: String) -> void:
		var o: String = state["provinces"][pid]["owner"]
		if state["countries"].has(o) and state["countries"][o]["playable"]:
			choose(o))
	_build_ui()
	cmap.refresh()
	choose(def_player)
	await get_tree().process_frame
	mapview.fit_world()
	list.ensure_visible(chosen)

func _build_ui() -> void:
	var ui := Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	var root := Nav.safe_root(ui)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(v)
	var bar := PanelContainer.new()
	bar.theme_type_variation = "Hud"
	var bh := HBoxContainer.new()
	bar.add_child(bh)
	var compact := Layout.compact(get_viewport_rect().size)
	bh.add_child(UI.icon_button("back", func() -> void: Nav.go(get_tree(), "scenarios"), Loc.t("UI_BACK")))
	var ttl := UI.label("%s – %s" % [Loc.tx(def["name"]), Loc.t("CS_TITLE")], "Sub" if compact else "Heading")
	ttl.clip_text = true
	ttl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ttl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bh.add_child(ttl)
	_fit_title.call_deferred(ttl)
	v.add_child(bar)
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(h)
	var left := PanelContainer.new()
	left.theme_type_variation = "Sheet"
	var vw := get_viewport_rect().size.x
	left.custom_minimum_size = Vector2(clampf(vw * 0.28, 230.0, 360.0), 0)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 6)
	left.add_child(lv)
	search = LineEdit.new()
	search.placeholder_text = Loc.t("CS_SEARCH")
	search.clear_button_enabled = true
	search.custom_minimum_size = Vector2(0, Layout.ctl_px())
	search.text_changed.connect(func(t: String) -> void: list.set_filter(t))
	lv.add_child(search)
	list = CountryList.new()
	list.row_h = clampf(Layout.touch_min(get_window()), 50.0, 58.0)
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.picked.connect(func(cid: String) -> void:
		choose(cid)
		mapview.focus_province(state["countries"][cid]["capital"], 2.2))
	lv.add_child(list)
	h.add_child(left)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(sp)
	var right := PanelContainer.new()
	right.theme_type_variation = "Sheet"
	right.custom_minimum_size = Vector2(clampf(vw * 0.33, 290.0, 440.0), 0)
	var rv := VBoxContainer.new()
	right.add_child(rv)
	var rbody := VBoxContainer.new()
	rbody.add_theme_constant_override("separation", 8)
	rv.add_child(UI.scroll(rbody))
	info = VBoxContainer.new()
	rbody.add_child(info)
	# Phones in landscape (~393 px high): the scope and difficulty choice sits in a fixed block above "Begin campaign" instead of far down the
	# scrolling body, so it is visible without scrolling; their descriptions stay in the body.
	var pinned: VBoxContainer = null
	if get_viewport_rect().size.y < PINNED_OPTIONS_BELOW_H:
		pinned = VBoxContainer.new()
		pinned.add_theme_constant_override("separation", 4)
		rv.add_child(pinned)
	var opt_row: Control = pinned if pinned != null else rbody
	# difficulty
	if pinned == null:
		rbody.add_child(UI.label(Loc.t("CS_DIFFICULTY"), "Sub"))
	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 4)
	var diff_desc := UI.label(Loc.t("DIFFD_NORMAL"), "Tiny", -1, true)
	for dname in Const.DIFFICULTIES:
		var dn: String = dname
		var db := UI.button(Loc.t("DIFF_" + dn.to_upper()), func() -> void:
			difficulty = dn
			diff_desc.text = Loc.t("DIFFD_" + dn.to_upper())
			_refresh_diff(dh), "Primary" if dn == difficulty else "Tab")
		db.custom_minimum_size = Vector2(0, Layout.ctl_px())
		db.clip_text = pinned == null
		if pinned != null:
			db.add_theme_font_size_override("font_size", 15)   # "Normal" / "Expert" in four buttons of a ~300 px panel: sized by their text, never cut
		db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		db.set_meta("d", dn)
		dh.add_child(db)
	if pinned != null:
		dh.tooltip_text = Loc.t("CS_DIFFICULTY")
	opt_row.add_child(dh)
	rbody.add_child(diff_desc)
	if RegionScope.offered((def["countries"] as Dictionary).size()):
		if pinned == null:
			rbody.add_child(UI.label(Loc.t("SCOPE_TITLE"), "Sub"))
		scope_box = HBoxContainer.new()
		scope_box.add_theme_constant_override("separation", 4)
		for sm in [RegionScope.MODE_REGIONAL, RegionScope.MODE_WORLD]:
			var smode: String = sm
			var sb := UI.button(Loc.t("SCOPE_" + smode.to_upper()), func() -> void:
				scope_mode = smode
				_apply_scope_preview(), "Tab")
			sb.custom_minimum_size = Vector2(0, Layout.ctl_px())
			sb.clip_text = pinned == null
			if pinned != null:
				sb.add_theme_font_size_override("font_size", 15)   # "Whole world" was cut to "Whole worl" in the pinned phone panel
			sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sb.set_meta("m", smode)
			scope_box.add_child(sb)
		if pinned != null:
			scope_box.tooltip_text = Loc.t("SCOPE_TITLE")
			pinned.add_child(scope_box)
			pinned.move_child(scope_box, 0)   # scope first: the bigger decision
		else:
			rbody.add_child(scope_box)
		size_box = HBoxContainer.new()
		size_box.add_theme_constant_override("separation", 4)
		size_box.tooltip_text = Loc.t("RSIZE_TITLE")
		for sz in RegionScope.SIZES:
			var size_id: String = sz
			var zb := UI.button(Loc.t("RSIZE_" + size_id.to_upper()), func() -> void:
				Settings.set_value("region_size", size_id)
				_apply_scope_preview(), "Tab")
			zb.custom_minimum_size = Vector2(0, Layout.ctl_px())
			zb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if pinned != null:
				zb.add_theme_font_size_override("font_size", 15)
			zb.set_meta("z", size_id)
			size_box.add_child(zb)
		if pinned != null:
			pinned.add_child(size_box)
			pinned.move_child(size_box, 1)
		else:
			rbody.add_child(UI.label(Loc.t("RSIZE_TITLE"), "Sub"))
			rbody.add_child(size_box)
		scope_info = UI.label("", "Tiny", -1, true)
		rbody.add_child(scope_info)
	hot_label = UI.label("", "Tiny", -1, true)
	rbody.add_child(hot_label)
	var hot := UI.button(Loc.t("CS_ADD_HOTSEAT"), func() -> void: _add_hotseat(), "", "country")
	hot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # a long translation wraps instead of widening the panel past the screen
	rbody.add_child(hot)
	start_btn = UI.button(Loc.t("CS_START"), func() -> void: _start(), "Primary", "next")
	start_btn.custom_minimum_size = Vector2(0, Layout.ctl_px() + 6.0)
	rv.add_child(start_btn)
	h.add_child(right)
	_fill_list()

## Playable nations ordered by power; the default player and the strongest few are flagged "recommended" (forgiving starts).
func _fill_list() -> void:
	var arr: Array = []
	for cid in state["countries"]:
		var c: Dictionary = state["countries"][cid]
		if c.get("playable", false) and c["alive"]:
			arr.append([-DiplomacySystem.power_score(state, cid), cid])
	arr.sort()
	var def_player := str(def.get("default_player", ""))
	var entries: Array = []
	var rank := 0
	for it in arr:
		rank += 1
		var cid: String = it[1]
		var c: Dictionary = state["countries"][cid]
		var nm := GS.country_name(state, cid)
		var gov := Defs.gov_name(c["gov"])
		entries.append({"id": cid, "name": nm, "flag": c["flag"], "color": Util.color_from(c["color"]),
			"sub": Loc.tf("CS_GOV_RANK", {"gov": gov, "rank": Loc.tf("CS_RANK_N", {"n": rank})}),
			"fold": CountryList.fold(nm + " " + str(c.get("short", {}).get("en", "") if c.get("short", {}) is Dictionary else "") + " " + cid),
			"recommended": rank <= RECOMMENDED_COUNT or cid == def_player})
	list.setup(entries)
	list.selected = chosen
	list.ensure_visible(chosen)

## A "<scenario> – Country selection" title that does not fit the bar falls back to the short "Country selection".
func _fit_title(ttl: Label) -> void:
	await get_tree().process_frame
	if not is_instance_valid(ttl) or ttl.size.x < 1.0:
		return
	var f := ttl.get_theme_font("font")
	var fs := ttl.get_theme_font_size("font_size")
	if f.get_string_size(ttl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > ttl.size.x:
		var short := Loc.t("CS_TITLE")
		ttl.text = Loc.upper(short) if Loc.lang == "tr" and ttl.theme_type_variation in UI.CAPS_VARIATIONS else short

func _refresh_diff(dh: HBoxContainer) -> void:
	for b in dh.get_children():
		(b as Button).theme_type_variation = "Primary" if b.get_meta("d") == difficulty else "Tab"

func choose(cid: String) -> void:
	chosen = cid
	if list != null:
		list.selected = cid
		list.queue_redraw()
	Game.active_player = cid
	state["player"] = cid
	var c: Dictionary = state["countries"][cid]
	UI.clear(info)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var fv := FlagView.make(c["flag"], Util.color_from(c["color"]), Vector2(72, 48))
	fv.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(fv)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 2)
	# the name is a two-line title; a parenthetical or any further text ("Swahili city-states (Kilwa, ...) and ... chiefdoms") goes below it
	var full := GS.country_name(state, cid)
	var main := full.get_slice(" (", 0)
	title_label = UI.label(main, "Sub", -1, true)
	title_label.max_lines_visible = 2
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_label.tooltip_text = full
	vb.add_child(title_label)
	if main != full:
		vb.add_child(UI.label(full.substr(main.length()).strip_edges(), "Tiny", -1, true))
	else:
		_title_overflow.call_deferred(vb, title_label, full)
	vb.add_child(UI.label(Defs.gov_name(c["gov"]), "Small", -1, true))
	h.add_child(vb)
	info.add_child(h)
	info.add_child(UI.hsep())
	var bud := EconomySystem.budget(state, cid)
	Sheet.kv(info, Loc.t("C_RULER"), "%s (%d)" % [Loc.person(str(c["ruler"]["name"])), int(float(c["ruler"]["age"]))])
	Sheet.kv(info, Loc.t("C_PROVINCES"), str(GS.owned(state, cid).size()))
	Sheet.kv(info, Loc.t("C_POPULATION"), UI.fmt(DiplomacySystem.total_pop(state, cid) * 1000.0))
	Sheet.kv(info, Loc.t("C_INCOME"), Util.dec(float(bud["income"]), 0))
	Sheet.kv(info, Loc.t("C_MILITARY"), "%s %s" % [UI.fmt(UnitUtil.country_regiments(state, cid)), Loc.t("UI_REGIMENTS")])
	Sheet.kv(info, Loc.t("C_RELIGION"), Fmt.religion_name(c["religion"]))
	Sheet.kv(info, Loc.t("C_TECH"), "%s / 4" % Util.dec(TechSystem.avg_level(c), 1))
	# difficulty hint from relative power
	var rank := 0
	var me := DiplomacySystem.power_score(state, cid)
	var total := 0
	for oid in GS.alive_countries(state):
		if not str(oid).begins_with("NAT_"):
			total += 1
			if DiplomacySystem.power_score(state, oid) > me:
				rank += 1
	var rating := "easy" if rank <= total * 0.2 else ("medium" if rank <= total * 0.55 else "hard")
	Sheet.kv(info, Loc.t("CS_RATING"), Loc.t("CS_RATING_" + rating.to_upper()), "", UI.GOOD if rating == "easy" else (UI.WARN if rating == "medium" else UI.BAD))
	if not c.get("traditions", []).is_empty():
		for t in c["traditions"]:
			info.add_child(UI.label("• " + Loc.tx(t), "Tiny", -1, true))
	ObjectivesSystem.adopt(state, MapUpgrade.prepare(def), cid)
	GoalCards.add_preview(info, state, cid)
	var nb := Sheet.card(info)
	nb.add_child(UI.label(Loc.t("CS_NEIGHBOURS"), "Sub"))
	var names: Array = []
	for pid in GS.owned(state, cid):
		for nbp in Defs.neighbors(pid):
			var o: String = state["provinces"][nbp]["owner"]
			if o != cid and o != "" and GS.country_name(state, o) not in names and not str(o).begins_with("NAT_"):
				names.append(GS.country_name(state, o))
	nb.add_child(UI.label(", ".join(names.slice(0, 10)), "Tiny", -1, true))
	cmap.select(c["capital"])
	_apply_scope_preview()
	mapview.focus_province(c["capital"], 2.0)

## A name longer than two lines keeps its tail in a small line under the title instead of an ellipsis that hides it.
func _title_overflow(vb: VBoxContainer, tl: Label, full: String) -> void:
	if is_instance_valid(tl) and tl.get_parent() == vb and tl.get_line_count() > 2:
		var extra := UI.label(full, "Tiny", -1, true)
		vb.add_child(extra)
		vb.move_child(extra, tl.get_index() + 1)

## Dims the outer world on the preview map for the chosen country and mode, and updates the selector texts.
func _apply_scope_preview() -> void:
	if scope_mode == RegionScope.MODE_REGIONAL and chosen != "":
		var size_id := RegionScope.size_or_default(str(Settings.get_value("region_size")))
		RegionScope.mark(state, RegionScope.select(state, [chosen], size_id), [chosen], size_id)
	else:
		RegionScope.clear_flags(state)
		state["scope"] = {"mode": RegionScope.MODE_WORLD}
	if scope_box != null:
		for b in scope_box.get_children():
			(b as Button).theme_type_variation = "Primary" if b.get_meta("m") == scope_mode else "Tab"
		var regional := scope_mode == RegionScope.MODE_REGIONAL
		if size_box != null:
			size_box.visible = regional
			for zb in size_box.get_children():
				(zb as Button).theme_type_variation = "Primary" if zb.get_meta("z") == RegionScope.size_or_default(str(Settings.get_value("region_size"))) else "Tab"
		var c := RegionScope.counts(state)
		scope_info.text = Loc.t("SCOPE_FAST" if regional else "SCOPE_SLOW") + ("\n" + Loc.tf("SCOPE_INFO", {"polities": c[0], "provinces": c[2], "all": c[3]}) if regional else "")
	cmap.refresh()

func _add_hotseat() -> void:
	if hotseat.size() >= 3:
		return
	if chosen in hotseat:
		return
	hotseat.append(chosen)
	var names: Array = []
	for h in hotseat:
		names.append(GS.country_name(state, h))
	hot_label.text = Loc.t("CS_HOTSEAT") + ": " + ", ".join(names)

func _start() -> void:
	WebPerf.log_mark("begin_campaign")
	var players: Array = []
	if not hotseat.is_empty():
		players = hotseat.duplicate()
		if chosen not in players:
			players.append(chosen)
		if players.size() < 2:
			players = []
	var r: Dictionary = Game.new_game(Nav.scenario_id, chosen, difficulty, 0, players, scope_mode)
	if not r["ok"]:
		Dialogs.info(self, Loc.t("ERR_GENERIC"), NoteFmt.error_text(str(r["reason"])))
		return
	LoadingScreen.show(get_tree(), int(Game.state.get("seed", 0)) if Game.state is Dictionary else -1)
	Nav.go(get_tree(), "campaign")
