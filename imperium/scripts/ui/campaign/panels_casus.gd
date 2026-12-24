class_name PanelsCasus
extends RefCounted
## War-reason UI: the "War reasons" card of a country sheet (what we hold, how to create one), the declaration dialog with its honest
## price list, the "Your war reasons" card of the Offers tab, and the shared "disabled button + one line saying why" cell.

## A button with, when it cannot be used, one short line under it that says why. Returns the button.
static func action_cell(parent: Control, text: String, reason: String, on_press: Callable, icon_id: String = "", variation: String = "") -> Button:
	var cell := VBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.add_theme_constant_override("separation", 1)
	var btn := UI.button(text, on_press, variation, icon_id)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.disabled = reason != ""
	cell.add_child(btn)
	if reason != "":
		var l := UI.label(reason, "Tiny", -1, true)
		l.name = "WhyNot"
		cell.add_child(l)
	parent.add_child(cell)
	return btn

## "" when the check passed, otherwise the player-facing reason.
static func reason_text(chk: Dictionary) -> String:
	return "" if bool(chk.get("ok", false)) else NoteFmt.error_text(str(chk["reason"]), chk.get("params", {}))

static func type_name(type: String) -> String:
	return Loc.t("CB_" + type.to_upper())

static func source_text(s: Dictionary, it: Dictionary) -> String:
	var other := str(it["other"])
	var params := {"province": Defs.province_name_in(s, str(it["pid"])) if str(it["pid"]) != "" else "", "other": GS.country_name(s, other) if other != "" and s["countries"].has(other) else ""}
	return Loc.tf("CBSRC_" + str(it["type"]).to_upper() + ("_SPY" if other == "spy" else ""), params)

static func expiry_text(s: Dictionary, it: Dictionary) -> String:
	if int(it["expires"]) < 0:
		return Loc.t("CB_STANDING")
	return Loc.tf("CB_EXPIRES", {"n": maxi(0, int(it["expires"]) - int(s["turn"]))})

static func effect_text(type: String) -> String:
	var c := CasusBelli.war_cost(type)
	return Loc.tf("CB_EFFECT", {"infamy": Util.dec(float(c["infamy"]), 0), "op": Util.dec(float(c["opinion_others"]), 1), "mult": "%d%%" % int(round(float(c["mult"]) * 100.0))})

## What a war without a reason costs: prestige, stability, infamy and the opinion of the other countries.
static func warning_text(type: String) -> String:
	var c := CasusBelli.war_cost(type)
	return Loc.tf("CB_NO_REASON_WARN", {"prestige": Util.dec(float(c["prestige"]), 0), "stab": Util.dec(float(c["stab"]), 0), "op": Util.dec(float(c["opinion_others"]), 1), "infamy": Util.dec(float(c["infamy"]), 0)})

static func declare_button_text(s: Dictionary, me: String, oid: String) -> String:
	var b := CasusBelli.best(s, me, oid)
	if b == "conquest":
		return Loc.t("ACT_DECLARE_WAR_NOREASON")
	return Loc.tf("ACT_DECLARE_WAR_REASON", {"cb": type_name(b)})

## The "War reasons" card on a country's diplomacy sheet.
static func section(b: VBoxContainer, screen: CampaignScreen, oid: String, sheet: Sheet) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var card := Sheet.card(b)
	card.name = "WarReasons"
	Sheet.header(card, Loc.t("CB_SECTION"))
	var shown := 0
	for it in CasusBelli.list_for(s, me, oid):
		if it["type"] == "conquest":
			continue
		shown += 1
		card.add_child(UI.label("%s  ·  %s" % [type_name(str(it["type"])), expiry_text(s, it)], "Value", -1, true))
		card.add_child(UI.label(source_text(s, it), "Tiny", -1, true))
		card.add_child(UI.label(effect_text(str(it["type"])), "Tiny", -1, true))
	var fab := CasusBelli.pending_fab(s, me, oid)
	if not fab.is_empty():
		shown += 1
		card.add_child(UI.label(Loc.tf("CB_FAB_PENDING", {"province": Defs.province_name_in(s, str(fab["pid"])), "n": maxi(0, int(fab["ready"]) - int(s["turn"]))}), "Small", -1, true))
	if shown == 0:
		card.add_child(UI.label(Loc.t("CB_NONE"), "Small", -1, true))
		card.add_child(UI.label(warning_text("conquest"), "Tiny", -1, true))
	if GS.at_war(s, me, oid):
		return
	card.add_child(UI.label(Loc.t("CB_CREATE"), "Sub"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	card.add_child(grid)
	action_cell(grid, Loc.tf("CB_FABRICATE", {"cost": int(CasusBelli.fab_cost(s, me))}), reason_text(CasusBelli.can_fabricate(s, me, oid)), func() -> void: _pick_province(screen, oid, "fabricate", sheet))
	action_cell(grid, Loc.tf("CB_PRESS", {"cost": int(CbData.PRESS_ADMIN)}), reason_text(CasusBelli.can_press(s, me, oid)), func() -> void: _pick_province(screen, oid, "press", sheet))
	action_cell(grid, Loc.t("CB_DEMAND"), reason_text(CasusBelli.can_demand(s, me, oid)), func() -> void: _demand_dialog(screen, oid, sheet))

static func _pick_province(screen: CampaignScreen, oid: String, kind: String, sheet: Sheet) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var fab := kind == "fabricate"
	var cands: Array = CasusBelli.fab_candidates(s, me, oid) if fab else CasusBelli.press_candidates(s, me, oid)
	var dlg := Dialogs.custom(screen.overlay_layer, Loc.t("CB_FABRICATE_T" if fab else "CB_PRESS_T"), 640.0)
	var box: VBoxContainer = dlg["box"]
	var hint := Loc.tf("CB_FAB_HINT", {"n": CbData.FAB_TURNS, "gold": int(CasusBelli.fab_cost(s, me)), "admin": int(CbData.FAB_ADMIN), "risk": int(round(CasusBelli.discover_chance(s, oid) * 100.0))}) \
		if fab else Loc.tf("CB_PRESS_HINT", {"admin": int(CbData.PRESS_ADMIN), "op": int(CbData.PRESS_OPINION)})
	box.add_child(UI.label(hint, "Small", -1, true))
	var list := VBoxContainer.new()
	for pid in cands:
		var p: String = pid
		list.add_child(UI.button("%s  (%d)" % [Defs.province_name_in(s, p), int(DiplomacySystem.prov_value(s, p))], func() -> void:
			dlg["close"].call()
			var r := Game.cmd_fabricate_claim(oid, p) if fab else Game.cmd_press_claim(oid, p)
			if r.get("ok", false):
				screen.toast(Loc.t("CB_FAB_STARTED" if fab else "CB_PRESSED"), "diplomacy")
			sheet.refresh(), "Tab"))
	box.add_child(UI.scroll(list, 220))

static func _demand_dialog(screen: CampaignScreen, oid: String, sheet: Sheet) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var dlg := Dialogs.custom(screen.overlay_layer, Loc.t("CB_DEMAND"), 640.0)
	var box: VBoxContainer = dlg["box"]
	var likely := CasusBelli.demand_accepts(s, me, oid)
	box.add_child(UI.label(Loc.tf("CB_DEMAND_HINT", {"gold": int(CasusBelli.demand_amount(s, oid)), "n": CbData.DEMAND_COOLDOWN}), "Small", -1, true))
	box.add_child(UI.label(Loc.t("DIPLO_LIKELY_ACCEPT") if likely else Loc.t("CB_DEMAND_REFUSE"), "Good" if likely else "Bad", -1, true))
	var h := HBoxContainer.new()
	var no := UI.button(Loc.t("UI_CANCEL"), func() -> void: dlg["close"].call())
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var yes := UI.button(Loc.t("CB_DEMAND_SEND"), func() -> void:
		dlg["close"].call()
		var r := Game.cmd_demand(oid)
		if r.get("ok", false):
			if r.get("accepted", false):
				screen.toast(Loc.tf("CB_DEMAND_PAID", {"gold": int(r["gold"])}), "diplomacy")
			else:
				screen.toast(Loc.t("CB_DEMAND_REFUSED"), "cross")
		sheet.refresh(), "Primary")
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(no)
	h.add_child(yes)
	box.add_child(h)

## Choose a reason; a war without one lists its full price and always asks to confirm.
static func declare_dialog(screen: CampaignScreen, oid: String, sheet: Sheet) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var chk := DiplomacySystem.can_declare(s, me, oid, "conquest")
	if not chk["ok"]:
		screen.toast(NoteFmt.error_text(str(chk["reason"]), chk.get("params", {})), "warning")
		return
	var dlg := Dialogs.custom(screen.overlay_layer, Loc.tf("WAR_DECLARE_TITLE", {"country": GS.country_name(s, oid)}), 640.0)
	var box: VBoxContainer = dlg["box"]
	UiDetail.note(box, "WAR_CB_HINT", "Small")
	for it in CasusBelli.list_for(s, me, oid):
		var cb_s: String = it["type"]
		var noreason := cb_s == "conquest"
		var name := type_name(cb_s)
		var label := Loc.t("ACT_DECLARE_WAR_NOREASON") if noreason else Loc.tf("ACT_DECLARE_WAR_REASON", {"cb": name})
		var bt := UI.button(label, func() -> void:
			dlg["close"].call()
			var text := Loc.tf("WAR_CONFIRM", {"country": GS.country_name(s, oid), "cb": name}) if not noreason else Loc.tf("WAR_CONFIRM_NOREASON", {"country": GS.country_name(s, oid), "warn": warning_text(cb_s)})
			Dialogs.confirm(screen.overlay_layer, Loc.t("ACT_DECLARE_WAR"), text, func() -> void:
				var r := Game.cmd_declare_war(oid, cb_s)
				if r.get("ok", false):
					Audio.sfx("war_declared")
					sheet.refresh(), Loc.t("ACT_DECLARE_WAR"), true), "" if noreason else "Primary")
		box.add_child(bt)
		if noreason:
			box.add_child(UI.label(warning_text(cb_s), "Tiny", -1, true))
		else:
			box.add_child(UI.label("%s  ·  %s\n%s" % [source_text(s, it), expiry_text(s, it), effect_text(cb_s)], "Tiny", -1, true))

## "Your war reasons" on the Offers tab: stored reasons and plots under way. Draws nothing when there are none.
static func overview(b: VBoxContainer) -> void:
	var s: Dictionary = Game.state
	var me: String = Game.active_player
	var held := CasusBelli.held_by(s, me)
	var pend: Array = []
	for f in CasusBelli.tab(s)["fab"]:
		if f["holder"] == me:
			pend.append(f)
	if held.is_empty() and pend.is_empty():
		return
	var card := Sheet.card(b)
	card.name = "YourReasons"
	Sheet.header(card, Loc.t("CB_YOURS"))
	for f in pend:
		card.add_child(UI.label(Loc.tf("CB_FAB_PENDING_OVERVIEW", {"country": GS.country_name(s, str(f["target"])), "province": Defs.province_name_in(s, str(f["pid"])), "n": maxi(0, int(f["ready"]) - int(s["turn"]))}), "Small", -1, true))
	for it in held:
		card.add_child(UI.label("%s: %s  ·  %s" % [GS.country_name(s, str(it["target"])), type_name(str(it["type"])), expiry_text(s, it)], "Small", -1, true))
