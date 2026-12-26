class_name SplitDialog
extends RefCounted
## Allocation dialog for splitting an army: one row per unit type with - / + buttons (whole regiments), shortcuts for half /
## nothing, a live "moves / stays" summary and a confirm that is only enabled when the rules (MilitarySystem.can_split) accept
## the allocation. The command itself is Game.cmd_split.

## Half of every unit type, rounded down (a single-regiment type stays), the default suggestion.
static func half_of(a: Dictionary) -> Dictionary:
	var take := {}
	for uid in a["units"]:
		var n := floorf(float(a["units"][uid]) * 0.5)
		if n >= 1.0:
			take[uid] = n
	if take.is_empty() and not (a["units"] as Dictionary).is_empty() and UnitUtil.army_size(a) >= 2.0:
		take[(a["units"] as Dictionary).keys()[0]] = 1.0
	return take

static func open(screen: CampaignScreen, aid: String) -> void:
	var a: Dictionary = Game.state["armies"].get(aid, {})
	if a.is_empty():
		return
	var d := Dialogs.custom(screen.overlay_layer, Loc.t("MIL_SPLIT"), 640.0)
	var box: VBoxContainer = d["box"]
	box.add_child(UI.label(Loc.t("SPLIT_HINT"), "Small", -1, true))
	var take := half_of(a)
	var summary := UI.label("", "Small", -1, true)
	var confirm: Button
	var counts := {}
	var refresh := func() -> void:
		var chk := MilitarySystem.can_split(Game.state, Game.active_player, aid, take)
		var moved := 0.0
		for uid in take:
			moved += float(take[uid])
		summary.text = Loc.tf("SPLIT_SUMMARY", {"a": int(moved), "b": int(floorf(UnitUtil.army_size(a) - moved))})
		confirm.disabled = not bool(chk["ok"])
		for uid in counts:
			(counts[uid] as Label).text = "%d / %d" % [int(take.get(uid, 0.0)), int(floorf(float(a["units"][uid])))]
	confirm = UI.button(Loc.t("UI_CONFIRM"), func() -> void:
		(d["close"] as Callable).call()
		Game.cmd_split(aid, take), "Primary")
	var keys: Array = (a["units"] as Dictionary).keys()
	keys.sort()
	for uid in keys:
		var have := floorf(float(a["units"][uid]))
		if have < 1.0:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var nm := UI.label(Defs.unit_name(uid), "Small")
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.clip_text = true
		row.add_child(nm)
		var minus := UI.button("-", func() -> void:
			take[uid] = maxf(0.0, float(take.get(uid, 0.0)) - 1.0)
			refresh.call())
		minus.custom_minimum_size.x = Layout.ctl_px()
		var cnt := UI.label("", "Value", HORIZONTAL_ALIGNMENT_CENTER)
		cnt.custom_minimum_size.x = 80.0
		counts[uid] = cnt
		var plus := UI.button("+", func() -> void:
			take[uid] = minf(have, float(take.get(uid, 0.0)) + 1.0)
			refresh.call())
		plus.custom_minimum_size.x = Layout.ctl_px()
		row.add_child(minus)
		row.add_child(cnt)
		row.add_child(plus)
		box.add_child(row)
	box.add_child(summary)
	var sc := HBoxContainer.new()
	sc.add_theme_constant_override("separation", 8)
	var half := UI.button(Loc.t("SPLIT_HALF"), func() -> void:
		take = half_of(a)
		refresh.call(), "Tab")
	half.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var none := UI.button(Loc.t("SPLIT_CLEAR"), func() -> void:
		take = {}
		refresh.call(), "Tab")
	none.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(half)
	sc.add_child(none)
	box.add_child(sc)
	var foot: VBoxContainer = d["foot"]
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var no := UI.button(Loc.t("UI_CANCEL"), d["close"])
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(no)
	h.add_child(confirm)
	foot.add_child(h)
	refresh.call()
