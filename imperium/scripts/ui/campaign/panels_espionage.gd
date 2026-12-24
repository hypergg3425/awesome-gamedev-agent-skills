class_name PanelsEspionage
extends RefCounted
## Espionage sheet: spy networks, covert operations (with live success chances), intelligence reports and the results log.

static var _target := ""
static var _pick := ""
static var _pick_ui := {"q": "", "all": false}

static func build(sheet: Sheet, _screen: CampaignScreen) -> void:
	sheet.add_tab("networks", "ESP_TAB_NETWORKS", func(b: VBoxContainer) -> void: _networks(b, sheet))
	sheet.add_tab("ops", "ESP_TAB_OPS", func(b: VBoxContainer) -> void: _ops(b, sheet))
	sheet.add_tab("intel", "ESP_TAB_INTEL", func(b: VBoxContainer) -> void: _intel(b))
	sheet.add_tab("log", "ESP_TAB_LOG", func(b: VBoxContainer) -> void: _log(b))

## Every country the spy service may deal with, as picker entries. Own vassals are listed but greyed with their reason.
static func _entries(s: Dictionary, me: String) -> Array:
	var out: Array = []
	for oid in GS.alive_countries(s):
		if oid == me or oid == "REB":
			continue
		var chk := EspionageSystem.can_target(s, me, oid)
		if not chk["ok"] and str(chk["reason"]) != "ESP_ERR_VASSAL":
			continue
		var g := "other"
		if GS.allied(s, me, oid):
			g = "ally"
		elif GS.at_war(s, me, oid) or DiplomacySystem.target_opinion(s, me, oid) <= -25.0:
			g = "rival"
		elif DiplomacySystem.borders(s, me, oid):
			g = "neigh"
		var lvl := EspionageSystem.level(s, me, oid)
		var stars := ("   %d/%d" % [lvl, EspionageSystem.MAX_LEVEL]) if lvl > 0 else ""
		out.append({"id": oid, "label": GS.country_name(s, oid) + stars, "group": g, "ok": EspionageSystem.can_build(s, me, oid)["ok"]})
	return out

## The strongest country that can be given a first network right now: the shortcut at the top of the picker.
static func _recommended(s: Dictionary, me: String) -> String:
	var best := ""
	var bp := -1.0
	for oid in GS.alive_countries(s):
		if oid == me or oid == "REB" or EspionageSystem.level(s, me, oid) > 0 or not EspionageSystem.can_build(s, me, oid)["ok"]:
			continue
		var p := FogIntel.safe_power(s, me, oid, FogUI.on(s))
		if p > bp:
			bp = p
			best = oid
	return best

static func _networks(b: VBoxContainer, sheet: Sheet) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var e := EspionageSystem.st(s, me)
	var top := Sheet.card(b)
	top.add_child(UI.label(Loc.t("ESP_INTRO"), "Small", -1, true))
	Sheet.kv(top, Loc.t("ESP_UPKEEP"), "%s %s" % [Util.dec(EspionageSystem.upkeep(s, me), 1), Loc.t("UI_PER_TURN")])
	Sheet.kv(top, Loc.t("ESP_CAPACITY"), "%d / %d" % [(e["net"] as Dictionary).size(), EspionageSystem.max_networks(s, me)])
	var nets := Sheet.card(b)
	Sheet.header(nets, Loc.t("ESP_NETWORKS"))
	for tid in Util.sorted_keys(e["net"]):
		_network_row(nets, s, me, tid)
	var add := Sheet.card(b)
	Sheet.header(add, Loc.t("ESP_NEW_NETWORK"))
	add.add_child(UI.label(Loc.t("ESP_PICK_HINT"), "Tiny", -1, true))
	var rec := _recommended(s, me)
	if rec != "":
		add.add_child(UI.button(Loc.tf("ESP_REC", {"name": GS.country_name(s, rec)}), func() -> void:
			_pick = rec
			sheet.refresh()
			_reveal_detail.call_deferred(sheet), "Tab"))
	var entries := _entries(s, me)
	var ids: Array = []
	for it in entries:
		ids.append(it["id"])
	if _pick not in ids:
		_pick = ""
	if _pick != "":
		_pick_detail(add, s, me, _pick)
	TargetPicker.build(add, entries, _pick, func(id: String) -> void:
		_pick = id
		sheet.refresh()
		_reveal_detail.call_deferred(sheet), _pick_ui)
	var ci := Sheet.card(b)
	Sheet.header(ci, Loc.t("ESP_CI"))
	ci.add_child(UI.progress(EspionageSystem.ci_strength(s, me), 8.0, UI.VERDIGRIS, "%s %s" % [Loc.t("ESP_CI_LEVEL"), Util.dec(EspionageSystem.ci_strength(s, me), 1)]))
	var cb := UI.button(Loc.tf("ESP_RAISE_CI", {"cost": int(EspionageSystem.ci_cost(s, me))}), func() -> void:
		Game.cmd_counter_intel(), "Primary")
	cb.disabled = int(e["ci"]) >= EspionageSystem.MAX_LEVEL
	ci.add_child(cb)

## After a pick the sheet is rebuilt; bring the "Chosen: ..." line and its build button back into view.
static func _reveal_detail(sheet: Sheet) -> void:
	await sheet.get_tree().process_frame
	var d := sheet.body.find_child("SpyDetail", true, false) as Control
	if d != null:
		sheet.scroller.ensure_control_visible(d)

## "Max." (no price) on a network that cannot grow any more; otherwise the verb and the price.
static func _build_text(s: Dictionary, me: String, tid: String) -> String:
	var lvl := EspionageSystem.level(s, me, tid)
	if lvl >= EspionageSystem.MAX_LEVEL:
		return Loc.t("ESP_MAXED")
	return "%s (%d)" % [Loc.t("ESP_BUILD") if lvl == 0 else Loc.t("ESP_GROW"), int(EspionageSystem.build_cost(s, me, tid))]

## What the chosen country is and, if a network cannot be built there, one line saying why.
static func _pick_detail(parent: Control, s: Dictionary, me: String, tid: String) -> void:
	var head := UI.label(Loc.tf("ESP_SELECTED", {"name": GS.country_name(s, tid)}), "Value")
	head.name = "SpyDetail"
	parent.add_child(head)
	var chk := EspionageSystem.can_build(s, me, tid)
	if not chk["ok"] and str(chk["reason"]) != "ESP_ERR_MAX":
		parent.add_child(UI.label(NoteFmt.error_text(str(chk["reason"]), chk.get("params", {})), "Tiny", -1, true))
	var lvl := EspionageSystem.level(s, me, tid)
	parent.add_child(UI.label("%s %d / %d" % [Loc.t("ESP_NET_LEVEL"), lvl, EspionageSystem.MAX_LEVEL], "Small"))
	var bt := UI.button(_build_text(s, me, tid), func() -> void:
		_target = tid
		Game.cmd_spy_build(tid), "Primary" if chk["ok"] else "")
	bt.disabled = not chk["ok"]
	parent.add_child(bt)

static func _network_row(parent: Control, s: Dictionary, me: String, tid: String) -> void:
	var lvl := EspionageSystem.level(s, me, tid)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var l := UI.label(GS.country_name(s, tid), "Small", -1, true)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	h.add_child(PipBar.make(lvl, EspionageSystem.MAX_LEVEL))
	var chk := EspionageSystem.can_build(s, me, tid)
	var bt := UI.button(_build_text(s, me, tid), func() -> void:
		Game.cmd_spy_build(tid), "Primary" if chk["ok"] else "")
	bt.disabled = not chk["ok"]
	bt.custom_minimum_size = Vector2(150, 44)
	if not chk["ok"]:
		bt.tooltip_text = NoteFmt.error_text(str(chk["reason"]), chk.get("params", {}))
	h.add_child(bt)
	parent.add_child(h)

static func _ops(b: VBoxContainer, sheet: Sheet) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var e := EspionageSystem.st(s, me)
	var targets: Array = Util.sorted_keys(e["net"])
	if targets.is_empty():
		b.add_child(UI.label(Loc.t("ESP_NO_NETWORKS"), "Small", -1, true))
		return
	if _target not in targets:
		_target = str(targets[0])
	var pick := Sheet.card(b)
	Sheet.header(pick, Loc.t("ESP_TARGET"))
	var row := HFlowContainer.new()
	for tid in targets:
		var t: String = tid
		row.add_child(UI.button(GS.country_name(s, t), func() -> void:
			_target = t
			sheet.refresh(), "Primary" if t == _target else "Tab"))
	pick.add_child(row)
	Sheet.kv(pick, Loc.t("ESP_NET_LEVEL"), "%d / %d" % [EspionageSystem.level(s, me, _target), EspionageSystem.MAX_LEVEL])
	Sheet.kv(pick, Loc.t("ESP_TARGET_CI"), Util.dec(EspionageSystem.ci_strength(s, _target), 1), Loc.t("ESP_TARGET_CI_TIP"))
	for op in EspionageSystem.OP_ORDER:
		var o: String = op
		var chk := EspionageSystem.can_op(s, me, _target, o)
		var card := Sheet.card(b)
		var h := HBoxContainer.new()
		var nm := UI.label(Loc.t("ESP_OP_" + o.to_upper()), "Value")
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(nm)
		var chance := EspionageSystem.op_chance(s, me, _target, o)
		h.add_child(UI.label("%s  ·  %d" % [Util.pct_n(round(chance * 100.0)), int(EspionageSystem.op_cost(s, me, _target, o))], "Small"))
		card.add_child(h)
		card.add_child(UI.label(Loc.t("ESP_OPD_" + o.to_upper()), "Tiny", -1, true))
		var go := UI.button(Loc.t("ESP_RUN"), func() -> void:
			var r := Game.cmd_spy_op(_target, o)
			if r.get("ok", false):
				Dialogs.info(Game.get_tree().current_scene, Loc.t("ESP_OP_" + o.to_upper()), Loc.t("ESP_RESULT_OK") if r.get("success", false) else (Loc.t("ESP_RESULT_CAUGHT") if r.get("caught", false) else Loc.t("ESP_RESULT_QUIET"))), "Primary" if chk["ok"] else "")
		go.disabled = not chk["ok"]
		if not chk["ok"]:
			card.add_child(UI.label(NoteFmt.error_text(str(chk["reason"]), chk.get("params", {})), "Tiny"))
		card.add_child(go)

static func _intel(b: VBoxContainer) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var e := EspionageSystem.st(s, me)
	b.add_child(UI.label(Loc.t("ESP_INTEL_INTRO"), "Small", -1, true))
	var any := false
	for tid in Util.sorted_keys(e["net"]):
		any = true
		var card := Sheet.card(b)
		Sheet.header(card, GS.country_name(s, tid))
		var acc := EspionageSystem.accuracy(s, me, tid)
		Sheet.kv(card, Loc.t("ESP_ACCURACY"), Fmt.pct(acc))
		var mil := EspionageSystem.military_intel(s, me, tid)
		Sheet.kv(card, Loc.t("ESP_MIL_INTEL"), _range_text(mil, 1))
		var eco := EspionageSystem.economic_intel(s, me, tid)
		for k in ["gold", "income", "debt"]:
			Sheet.kv(card, Loc.t("ESP_ECO_" + str(k).to_upper()), _range_text(eco[k], 0))
	if not any:
		b.add_child(UI.label(Loc.t("ESP_NO_NETWORKS"), "Small", -1, true))

static func _range_text(r: Dictionary, dec: int) -> String:
	if not bool(r["known"]):
		return Loc.t("ESP_UNKNOWN")
	if bool(r["exact"]):
		return Util.fmt_num(float(r["est"]), dec)
	return "~%s  (%s – %s)" % [Util.fmt_num(float(r["est"]), dec), Util.fmt_num(float(r["lo"]), dec), Util.fmt_num(float(r["hi"]), dec)]

static func _log(b: VBoxContainer) -> void:
	var s: Dictionary = Game.state
	var e := EspionageSystem.st(s, Game.active_player)
	var lg: Array = e["log"]
	var card := Sheet.card(b)
	Sheet.kv(card, Loc.t("ESP_OPS_DONE"), str(int(e["ops_done"])))
	Sheet.kv(card, Loc.t("ESP_AGENTS_CAUGHT"), str(int(e["caught"])), "", UI.BAD if int(e["caught"]) > 0 else Color("f4ecd6"))
	if lg.is_empty():
		b.add_child(UI.label(Loc.t("UI_NONE"), "Small"))
	for i in range(lg.size() - 1, -1, -1):
		var it: Dictionary = lg[i]
		var kind := str(it["kind"])
		var nm := Loc.t("ESP_OP_" + kind.to_upper()) if Loc.has_key("ESP_OP_" + kind.to_upper()) else kind
		var txt := "%s  ·  %s  ·  %s" % [Loc.tf("UI_TURN_N", {"n": int(it["turn"]) + 1}), nm, GS.country_name(s, str(it["other"]))]
		var l := UI.label(txt, "Small", -1, true)
		l.add_theme_color_override("font_color", UI.GOOD if bool(it["ok"]) else UI.BAD)
		b.add_child(l)
