extends Control
## Scenario editor over the built-in world map: countries, province ownership, starting resources,
## armies, relations, dates and victory settings, with validation and save/load of custom scenarios.
## Architecture note: the scenario format (docs/SCENARIO_SCHEMA.md) is geometry-agnostic, so custom map
## imports can later plug in a different province table without changing the editor model.

const CUSTOM_DIR := "user://custom_scenarios"

var model: ScenarioModel
var def: Dictionary = {}
var owners: Dictionary = {}          # province id -> country tag (explicit, editor model)
var brush := ""
var selected_province := ""
var mapview: MapView
var gestures: GestureLayer
var cmap: CampaignMap
var preview_state: Dictionary = {}
var side: VBoxContainer
var sheet: Sheet
var tab := "info"
var status: Label

func _ready() -> void:
	theme = UI.theme()
	Ads.show_banner()
	_load_model()
	mapview = MapView.new()
	mapview.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(mapview)
	mapview.setup(Defs.load_geometry(), Defs.map_meta)
	cmap = CampaignMap.new()
	cmap.attach(mapview, Defs.load_geometry())
	gestures = GestureLayer.attach(mapview, self)   # pan / pinch / long-press, same input layer as the campaign map
	gestures.province_tapped.connect(_on_province)
	gestures.long_pressed.connect(_on_long_press)
	_build_ui()
	_refresh_map()
	await get_tree().process_frame
	mapview.fit_world()

func _load_model() -> void:
	if not EditorState.new_scenario and EditorState.edit_id != "" and Defs.all_scenarios().has(EditorState.edit_id):
		model = ScenarioModel.from_def(Defs.all_scenarios()[EditorState.edit_id])
	else:
		model = ScenarioModel.blank()
	def = model.def
	owners = model.owners
	brush = model.default_brush()

func _add_country(en: String, tr: String, col: Color, provs: Array, capital: String) -> String:
	return model.add_country(en, tr, col, provs, capital)

## --- UI ----------------------------------------------------------------------------------------------------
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
	bh.add_child(UI.icon_button("back", func() -> void: on_back_requested(), Loc.t("UI_BACK"), 52.0))
	var title := UI.label(Loc.t("MENU_EDITOR"), "Heading")
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	bh.add_child(title)
	status = UI.label("", "Small")
	status.clip_text = true
	status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bh.add_child(status)
	var small := Layout.compact(get_viewport_rect().size)
	for act in [["ED_VALIDATE", "check", "", _validate_dialog], ["UI_SAVE_GAME", "save", "Primary", _save], ["ED_TEST", "next", "", _test_play]]:
		var cb: Callable = act[3]
		if small:
			bh.add_child(UI.icon_button(act[1], cb, Loc.t(act[0]), 52.0, act[2]))
		else:
			bh.add_child(UI.button(Loc.t(act[0]), cb, act[2], act[1]))
	v.add_child(bar)
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(h)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(sp)
	sheet = Sheet.new("MENU_EDITOR", "editor")
	sheet.custom_minimum_size = Vector2(clampf(get_viewport_rect().size.x * 0.42, 340.0, 560.0), 0)
	sheet.find_child("CloseButton", true, false).visible = false
	for t in [["info", "ED_TAB_INFO", _tab_info], ["countries", "ED_TAB_COUNTRIES", _tab_countries], ["map", "ED_TAB_MAP", _tab_map], ["relations", "ED_TAB_RELATIONS", _tab_relations], ["extras", "ED_TAB_EXTRAS", _tab_extras]]:
		sheet.add_tab(t[0], t[1], t[2])
	h.add_child(sheet)
	sheet.refresh()

func _set_status(txt: String, good: bool = true) -> void:
	status.text = txt
	status.add_theme_color_override("font_color", UI.GOOD if good else UI.BAD)

func _line(parent: Control, label_key: String, value: String, on_change: Callable) -> LineEdit:
	var l := UI.label(Loc.t(label_key), "Tiny")
	parent.add_child(l)
	var e := LineEdit.new()
	e.text = value
	e.custom_minimum_size = Vector2(0, 46)
	e.text_changed.connect(on_change)
	parent.add_child(e)
	return e

func _spin(parent: Control, label_key: String, v: float, mn: float, mx: float, step: float, on_change: Callable) -> void:
	var h := HBoxContainer.new()
	var l := UI.label(Loc.t(label_key), "Small")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var s := SpinBox.new()
	s.min_value = mn
	s.max_value = mx
	s.step = step
	s.value = v
	s.custom_minimum_size = Vector2(120, 46)
	s.value_changed.connect(on_change)
	h.add_child(s)
	parent.add_child(h)

func _option(parent: Control, label_key: String, items: Array, current: String, on_pick: Callable, display: Callable = Callable()) -> void:
	var h := HBoxContainer.new()
	var l := UI.label(Loc.t(label_key), "Small")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var o := OptionButton.new()
	o.custom_minimum_size = Vector2(150, 46)
	o.clip_text = true
	o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i in items.size():
		o.add_item(str(display.call(items[i])) if display.is_valid() else str(items[i]), i)
		if str(items[i]) == current:
			o.selected = i
	o.item_selected.connect(func(i: int) -> void: on_pick.call(items[i]))
	h.add_child(o)
	parent.add_child(h)

func _tab_info(b: VBoxContainer) -> void:
	MapImportPanel.build(b, self)
	_line(b, "ED_NAME_EN", str(def["name"]["en"]), func(t: String) -> void: def["name"]["en"] = t)
	_line(b, "ED_NAME_TR", str(def["name"]["tr"]), func(t: String) -> void: def["name"]["tr"] = t)
	_line(b, "ED_DESC_EN", str(def["desc"]["en"]), func(t: String) -> void: def["desc"]["en"] = t)
	_line(b, "ED_DESC_TR", str(def["desc"]["tr"]), func(t: String) -> void: def["desc"]["tr"] = t)
	_spin(b, "ED_START_YEAR", float(def["start"]["year"]), 500, 2100, 1, func(v: float) -> void: def["start"]["year"] = int(v))
	_spin(b, "ED_START_MONTH", float(def["start"]["month"]), 1, 12, 1, func(v: float) -> void: def["start"]["month"] = int(v))
	_spin(b, "ED_TURN_LIMIT", float(def["turn_limit"]), 20, 600, 10, func(v: float) -> void: def["turn_limit"] = int(v))
	_spin(b, "ED_ERA", float(def.get("era", 2)), 0, 4, 1, func(v: float) -> void: def["era"] = int(v))
	var vc: Dictionary = def.get("victory", {})
	_spin(b, "ED_TERRITORY_PCT", float(vc.get("territory_pct", 0.22)) * 100.0, 5, 90, 1, func(v: float) -> void:
		if not def.has("victory"):
			def["victory"] = {}
		def["victory"]["territory_pct"] = v / 100.0)
	_option(b, "ED_DEFAULT_PLAYER", def["countries"].keys(), str(def.get("default_player", "")), func(x: Variant) -> void: def["default_player"] = str(x),
		func(x: Variant) -> String: return "%s (%s)" % [x, Loc.tx(def["countries"][x]["name"])])

func _tab_map(b: VBoxContainer) -> void:
	b.add_child(UI.label(Loc.t("ED_MAP_HINT"), "Small", -1, true))
	_option(b, "ED_BRUSH", def["countries"].keys(), brush, func(x: Variant) -> void: brush = str(x),
		func(x: Variant) -> String: return "%s (%s)" % [x, Loc.tx(def["countries"][x]["name"])])
	if selected_province != "":
		var c := Sheet.card(b)
		c.add_child(UI.label(Defs.province_name(selected_province), "Sub"))
		var o: String = owners.get(selected_province, "")
		Sheet.kv(c, Loc.t("P_OWNER"), (Loc.tx(def["countries"][o]["name"]) if o != "" else Loc.t("ED_UNCLAIMED")))
		c.add_child(UI.button(Loc.t("ED_ASSIGN"), func() -> void: _assign(selected_province, brush), "Primary", "check"))
		c.add_child(UI.button(Loc.t("ED_UNASSIGN"), func() -> void: _assign(selected_province, ""), "", "cross"))
		c.add_child(UI.button(Loc.t("ED_ASSIGN_REGION"), func() -> void:
			var adm0: String = Defs.provinces[selected_province]["adm0"]
			for pid in Defs.province_ids:
				if Defs.provinces[pid]["adm0"] == adm0:
					_assign(pid, brush, false)
			_refresh_map()
			sheet.refresh(), "", "map"))
	b.add_child(UI.label(Loc.tf("ED_OWNED_COUNT", {"n": owners.size(), "total": Defs.province_ids.size()}), "Tiny"))

func _tab_countries(b: VBoxContainer) -> void:
	b.add_child(UI.button(Loc.t("ED_NEW_COUNTRY"), func() -> void:
		var tag := _add_country("New Country", "Yeni Ülke", Color.from_hsv(randf(), 0.6, 0.7), [], "")
		brush = tag
		sheet.refresh(), "Primary", "plus"))
	for tag in def["countries"]:
		var t: String = tag
		var c: Dictionary = def["countries"][t]
		var box := Sheet.card(b)
		var hh := HBoxContainer.new()
		hh.add_child(FlagView.make(c.get("flag", {}), Util.color_from(c["color"]), Vector2(44, 29)))
		var l := UI.label("%s – %s" % [t, Loc.tx(c["name"])], "Value")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hh.add_child(l)
		hh.add_child(UI.button(Loc.t("ED_BRUSH_THIS") if brush != t else Loc.t("ED_BRUSH_ACTIVE"), func() -> void:
			brush = t
			sheet.refresh(), "Primary" if brush == t else "Tab"))
		box.add_child(hh)
		if brush != t:
			continue
		_line(box, "ED_NAME_EN", str(c["name"]["en"]), func(x: String) -> void:
			c["name"]["en"] = x
			c["short"]["en"] = x)
		_line(box, "ED_NAME_TR", str(c["name"]["tr"]), func(x: String) -> void:
			c["name"]["tr"] = x
			c["short"]["tr"] = x)
		var ch := HBoxContainer.new()
		ch.add_child(UI.label(Loc.t("ED_COLOR"), "Small"))
		var cp := ColorPickerButton.new()
		cp.color = Util.color_from(c["color"])
		cp.custom_minimum_size = Vector2(110, 46)
		cp.edit_alpha = false
		cp.color_changed.connect(func(col: Color) -> void:
			c["color"] = "#" + col.to_html(false)
			if c["flag"].has("tpl"):
				c["flag"] = FlagLib.generic(col, str(c["flag"]["tpl"]), str(c["flag"].get("chg", "none")))
			_refresh_map())
		ch.add_child(cp)
		box.add_child(ch)
		if c["flag"].has("tpl") or not c["flag"].has("ref"):
			var fl: Dictionary = c["flag"]
			var col_now := Util.color_from(c["color"])
			_option(box, "ED_FLAG_TPL", FlagLib.TEMPLATES, str(fl.get("tpl", "bordure")), func(x: Variant) -> void:
				c["flag"] = FlagLib.generic(col_now, str(x), str(fl.get("chg", "star5")))
				sheet.refresh(), func(x: Variant) -> String: return Loc.t("FLAG_TPL_" + str(x).to_upper()))
			_option(box, "ED_FLAG_CHG", FlagLib.EDITOR_CHARGES, str(fl.get("chg", "star5")), func(x: Variant) -> void:
				c["flag"] = FlagLib.generic(col_now, str(fl.get("tpl", "bordure")), str(x))
				sheet.refresh(), func(x: Variant) -> String: return Loc.t("FLAG_CHG_" + str(x).to_upper()))
		_option(box, "ED_GOV", Const.GOV_IDS, str(c["gov"]), func(x: Variant) -> void: c["gov"] = str(x), func(x: Variant) -> String: return Defs.gov_name(str(x)))
		_option(box, "C_RELIGION", Const.RELIGIONS, str(c["religion"]), func(x: Variant) -> void: c["religion"] = str(x), func(x: Variant) -> String: return Fmt.religion_name(str(x)))
		_option(box, "ED_AI", Const.PERSONALITIES, str(c.get("ai", "opportunistic")), func(x: Variant) -> void: c["ai"] = str(x), func(x: Variant) -> String: return Loc.t("AI_" + str(x).to_upper()))
		_option(box, "ED_MILITARY", ["low", "medium", "high"], str(c.get("military", "medium")), func(x: Variant) -> void: c["military"] = str(x), func(x: Variant) -> String: return Loc.t("ED_MIL_" + str(x).to_upper()))
		var owned_list: Array = []
		for pid in owners:
			if owners[pid] == t:
				owned_list.append(pid)
		owned_list.sort()
		if not owned_list.is_empty():
			_option(box, "ED_CAPITAL", owned_list, str(c.get("capital", "")), func(x: Variant) -> void: c["capital"] = str(x), func(x: Variant) -> String: return Defs.province_name(str(x)))
			if c.get("capital", "") == "" or c["capital"] not in owned_list:
				c["capital"] = owned_list[0]
		_spin(box, "ED_TREASURY", float(c.get("treasury", 100.0)), 0, 100000, 50, func(x: float) -> void: c["treasury"] = x)
		_line(box, "C_RULER", str(c["ruler"]["name"]), func(x: String) -> void: c["ruler"]["name"] = x)
		for sk in ["adm", "dip", "mil"]:
			var s2: String = sk
			_spin(box, "SKILL_" + s2.to_upper(), float(c["ruler"][s2]), 1, 9, 1, func(x: float) -> void: c["ruler"][s2] = int(x))
		_spin(box, "ED_START_REGIMENTS", float(_sum_regiments(c)), 0, 60, 1, func(x: float) -> void: _set_regiments(c, int(x)))
		box.add_child(UI.button(Loc.t("ED_DELETE_COUNTRY"), func() -> void:
			Dialogs.confirm(self, Loc.t("ED_DELETE_COUNTRY"), Loc.t("ED_DELETE_Q"), func() -> void:
				for pid in owners.keys():
					if owners[pid] == t:
						owners.erase(pid)
				def["countries"].erase(t)
				_drop_relations(t)
				if brush == t:
					brush = def["countries"].keys()[0] if not def["countries"].is_empty() else ""
				if def.get("default_player", "") == t:
					def["default_player"] = brush
				_refresh_map()
				sheet.refresh(), "", true), "", "cross"))

func _sum_regiments(c: Dictionary) -> int:
	var n := 0
	for a in c.get("armies", []):
		for u in a["units"]:
			n += int(a["units"][u])
	return n if c.has("armies") else {"low": 6, "medium": 10, "high": 18}.get(str(c.get("military", "medium")), 10)

func _set_regiments(c: Dictionary, n: int) -> void:
	model.set_regiments(_tag_of(c), n)

func _tag_of(c: Dictionary) -> String:
	for t in def["countries"]:
		if def["countries"][t] == c:
			return str(t)
	return ""

func _tab_extras(b: VBoxContainer) -> void:
	# historical names of the selected province (province_names layer)
	var nb := Sheet.card(b)
	Sheet.header(nb, Loc.t("ED_HIST_NAMES"))
	if selected_province == "":
		nb.add_child(UI.label(Loc.t("ED_PICK_PROVINCE"), "Small", -1, true))
	else:
		var pn: Dictionary = def.get("province_names", {}).get(selected_province, {})
		nb.add_child(UI.label(Defs.province_name(selected_province), "Sub"))
		var names := [str(pn.get("en", "")), str(pn.get("tr", ""))]
		_line(nb, "ED_NAME_EN", names[0], func(x: String) -> void:
			names[0] = x
			model.set_province_name(selected_province, names[0], names[1]))
		_line(nb, "ED_NAME_TR", names[1], func(x: String) -> void:
			names[1] = x
			model.set_province_name(selected_province, names[0], names[1]))
	# objectives
	var ob := Sheet.card(b)
	Sheet.header(ob, Loc.t("ED_OBJECTIVES"))
	var objs: Array = def["objectives"]
	for i in objs.size():
		var idx := i
		var h := HBoxContainer.new()
		var l := UI.label(Loc.tx(objs[i].get("name", {})), "Small")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.icon_button("cross", func() -> void:
			objs.remove_at(idx)
			sheet.refresh(), "", 40.0))
		ob.add_child(h)
	ob.add_child(UI.button(Loc.t("ED_ADD_OBJECTIVE"), func() -> void:
		if brush == "":
			return
		var n := maxi(2, model.provinces_of(brush).size() + 3)
		model.add_objective({"id": "obj_%d" % (objs.size() + 1), "type": "provinces_count", "count": n, "by_turn": int(def["turn_limit"]) / 2, "score": 200,
			"name": {"en": "Reach %d provinces" % n, "tr": "%d eyalete ulaş" % n}, "desc": {"en": "Hold %d provinces." % n, "tr": "%d eyalete sahip ol." % n}})
		sheet.refresh(), "", "plus"))
	# events of the scenario it was derived from
	var eb := Sheet.card(b)
	Sheet.header(eb, Loc.t("ED_EVENTS"))
	var active: Array = def.get("events", [])
	var shown := 0
	for eid in Util.sorted_keys(Defs.events):
		var e: Dictionary = Defs.events[eid]
		if not e.get("historical", false) or EditorState.edit_id == "" or EditorState.edit_id not in e.get("trigger", {}).get("scenarios", []):
			continue
		var cb := CheckBox.new()
		cb.text = Loc.tx(e["title"])
		cb.button_pressed = eid in active
		var ev_id: String = eid
		cb.toggled.connect(func(on: bool) -> void:
			var cur: Array = def.get("events", [])
			if on and ev_id not in cur:
				cur.append(ev_id)
			elif not on:
				cur.erase(ev_id)
			model.set_events(cur))
		eb.add_child(cb)
		shown += 1
	if shown == 0:
		eb.add_child(UI.label(Loc.t("ED_EVENTS_NONE"), "Small", -1, true))

func _tab_relations(b: VBoxContainer) -> void:
	var tags: Array = def["countries"].keys()
	if tags.size() < 2:
		b.add_child(UI.label(Loc.t("ED_NEED_TWO"), "Small"))
		return
	var a_sel := [tags[0]]
	var b_sel := [tags[1]]
	var rd: Dictionary = def["relations"]
	_option(b, "ED_COUNTRY_A", tags, a_sel[0], func(x: Variant) -> void: a_sel[0] = str(x))
	_option(b, "ED_COUNTRY_B", tags, b_sel[0], func(x: Variant) -> void: b_sel[0] = str(x))
	var grid := GridContainer.new()
	grid.columns = 2
	b.add_child(grid)
	for k in [["alliances", "ACT_ALLIANCE"], ["nap", "ACT_NAP"], ["trade", "ACT_TRADE"], ["vassals", "ED_VASSAL"], ["wars", "ED_WAR"]]:
		var key: String = k[0]
		var bt := UI.button(Loc.t(k[1]), func() -> void:
			if a_sel[0] == b_sel[0]:
				_set_status(Loc.t("ED_SAME_COUNTRY"), false)
				return
			if key == "wars":
				if not rd.has("wars"):
					rd["wars"] = []
				rd["wars"].append({"attackers": [a_sel[0]], "defenders": [b_sel[0]], "cb": "conquest"})
			else:
				if not rd.has(key):
					rd[key] = []
				rd[key].append([a_sel[0], b_sel[0]])
			sheet.refresh())
		bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(bt)
	var lst := Sheet.card(b)
	Sheet.header(lst, Loc.t("ED_EXISTING"))
	for key in ["alliances", "nap", "trade", "vassals"]:
		var arr: Array = rd.get(key, [])
		for i in arr.size():
			var idx := i
			var kk: String = key
			var h := HBoxContainer.new()
			var l := UI.label("%s: %s ↔ %s" % [kk, arr[i][0], arr[i][1]], "Small")
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(l)
			h.add_child(UI.icon_button("cross", func() -> void:
				rd[kk].remove_at(idx)
				sheet.refresh(), "", 40.0))
			lst.add_child(h)
	var wars: Array = rd.get("wars", [])
	for i in wars.size():
		var wi := i
		var h2 := HBoxContainer.new()
		var l2 := UI.label("war: %s → %s" % [", ".join(wars[i]["attackers"]), ", ".join(wars[i]["defenders"])], "Small")
		l2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h2.add_child(l2)
		h2.add_child(UI.icon_button("cross", func() -> void:
			rd["wars"].remove_at(wi)
			sheet.refresh(), "", 40.0))
		lst.add_child(h2)

func _drop_relations(tag: String) -> void:
	var rd: Dictionary = def["relations"]
	for key in ["alliances", "defensive", "nap", "access", "trade", "guarantees", "vassals"]:
		if rd.has(key):
			var keep: Array = []
			for p in rd[key]:
				if p[0] != tag and p[1] != tag:
					keep.append(p)
			rd[key] = keep
	if rd.has("wars"):
		var kw: Array = []
		for w in rd["wars"]:
			if tag not in w["attackers"] and tag not in w["defenders"]:
				kw.append(w)
		rd["wars"] = kw

## --- map interaction -----------------------------------------------------------------------------------------
func _on_province(pid: String) -> void:
	selected_province = pid
	if tab == "map" or sheet.current == "map":
		pass
	if sheet.current == "map" and Input.is_key_pressed(KEY_SHIFT) == false and brush != "":
		# quick paint: tapping assigns immediately while the Map tab is open
		_assign(pid, brush)
	cmap.select(pid)
	sheet.refresh()

## Long press: inspect the province without painting it (name, current owner) in the status line.
func _on_long_press(_kind: String, pid: String, _pos: Vector2) -> void:
	selected_province = pid
	cmap.select(pid)
	var owner_tag: String = str(owners.get(pid, ""))
	_set_status("%s: %s" % [Defs.province_name(pid), owner_tag if owner_tag != "" else Loc.t("ED_UNOWNED")])
	sheet.refresh()

func _assign(pid: String, tag: String, refresh: bool = true) -> void:
	model.assign(pid, tag)
	if refresh:
		_refresh_map()

func _sync_def() -> void:
	model.sync()

func _refresh_map() -> void:
	_sync_def()
	# build a lightweight state just for colours
	var errs := ScenarioLoader.validate(def)
	if def["countries"].is_empty():
		return
	var tmp: Dictionary = def.duplicate(true)
	for t in tmp["countries"]:
		if (tmp["countries"][t]["provinces"] as Array).is_empty():
			tmp["countries"][t]["provinces"] = []
	var good := {}
	for t in tmp["countries"]:
		if not (tmp["countries"][t]["provinces"] as Array).is_empty():
			good[t] = tmp["countries"][t]
	tmp["countries"] = good
	tmp["relations"] = {}
	if good.is_empty():
		return
	tmp["default_player"] = good.keys()[0]
	preview_state = ScenarioLoader.build(tmp, good.keys()[0], "normal", 1)
	Game.state = preview_state
	Game.active_player = good.keys()[0]
	cmap.refresh()
	_set_status(Loc.tf("ED_STATUS", {"n": errs.size()}), errs.is_empty())

func _validate_dialog() -> void:
	_sync_def()
	var errs := _full_validate()
	var dlg := Dialogs.custom(self, Loc.t("ED_VALIDATE"), 640.0)
	var box: VBoxContainer = dlg["box"]
	if errs.is_empty():
		box.add_child(UI.label(Loc.t("ED_VALID_OK"), "Good", -1, true))
	for e in errs:
		var parts := str(e).split(":")
		var key := parts[0]
		var txt := Loc.tf(key, {"a": parts[1] if parts.size() > 1 else "", "b": parts[2] if parts.size() > 2 else ""}) if Loc.has_key(key) else str(e)
		var l := UI.label("• " + txt, "Small", -1, true)
		l.add_theme_color_override("font_color", UI.BAD)
		box.add_child(l)

func _full_validate() -> Array:
	return model.validate()

func _save() -> void:
	_sync_def()
	var r := model.save()
	if not r["ok"]:
		if (r["errors"] as Array).has("SAVE_ERR_WRITE"):
			Dialogs.info(self, Loc.t("ERR_GENERIC"), Loc.t("SAVE_ERR_WRITE"))
		else:
			_validate_dialog()
		return
	def["id"] = str(r["id"])
	_set_status(Loc.t("ED_SAVED"))
	Audio.sfx("ui_confirm")

func _test_play() -> void:
	_sync_def()
	if not _full_validate().is_empty():
		_validate_dialog()
		return
	_save()
	var out := model.export()
	out["custom"] = true
	Defs.scenarios[str(def["id"])] = out
	var r: Dictionary = Game.new_game(str(def["id"]), str(def["default_player"]), "normal", 0)
	if r.get("ok", false):
		Nav.go(get_tree(), "campaign")
	else:
		Dialogs.info(self, Loc.t("ERR_GENERIC"), NoteFmt.error_text(str(r.get("reason", ""))))

func on_back_requested() -> void:
	Dialogs.confirm(self, Loc.t("ED_LEAVE"), Loc.t("ED_LEAVE_Q"), func() -> void: Nav.go(get_tree(), "menu"), "", true)
