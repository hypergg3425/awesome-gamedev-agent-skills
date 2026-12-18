class_name GoalCards
extends RefCounted
## Renders a country's scenario goals (objective cards with progress bars, deadlines, kind, reward, done/failed state).

static func progress_text(p: Dictionary) -> String:
	var v := float(p["value"])
	var t := float(p["target"])
	match str(p["kind"]):
		"float": return "%s / %s" % [Util.dec(v, 2), Util.dec(t, 1)]
		"pct": return "%s / %s" % [Fmt.pct(v), Fmt.pct(t)]
		"rank": return Loc.tf("OBJ_RANK", {"now": int(p["now"]), "goal": int(p["goal"])})
		"turn": return Loc.tf("OBJ_TURN_FMT", {"a": int(v), "b": int(t)})
		"streak": return Loc.tf("OBJ_STREAK", {"a": int(v), "b": int(t)})
		"flag": return Loc.t("OBJ_FLAG_YES") if v >= t else Loc.t("OBJ_FLAG_NO")
	return "%s / %s" % [UI.fmt(v), UI.fmt(t)]

static func reward_text(ob: Dictionary) -> String:
	var r: Dictionary = ob.get("reward", {})
	var parts: Array = []
	if r.is_empty():
		parts.append(Loc.tf("OBJ_R_PRESTIGE", {"n": int(ObjectivesSystem.DEFAULT_REWARD_PRESTIGE)}))
	else:
		if float(r.get("prestige", 0.0)) != 0.0:
			parts.append(Loc.tf("OBJ_R_PRESTIGE", {"n": int(r["prestige"])}))
		if float(r.get("gold", 0.0)) != 0.0:
			parts.append(Loc.tf("OBJ_R_GOLD", {"n": int(r["gold"])}))
		if float(r.get("legitimacy", 0.0)) != 0.0:
			parts.append(Loc.tf("OBJ_R_LEG", {"n": int(r["legitimacy"])}))
		if r.has("temp_mod"):
			parts.append(Loc.t("OBJ_R_MOD"))
	return Loc.tf("OBJ_REWARD", {"r": ", ".join(parts)})

## One goal card. `ctx` is the shared ObjectivesSystem context (rank tables).
static func add_goal(parent: Control, s: Dictionary, cid: String, ob: Dictionary, ctx: Dictionary, compact: bool = false) -> void:
	var done: bool = ob.get("done", false)
	var failed: bool = ob.get("failed", false) and not done
	var box := Sheet.card(parent)
	var h := HBoxContainer.new()
	h.add_child(UI.icon_rect("check" if done else ("cross" if failed else "objectives"), 28, UI.GOOD if done else (UI.BAD if failed else UI.GOLD_LIGHT)))
	var nm := UI.label(Loc.tx(ob.get("name", ob.get("id", ""))), "Value")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(nm)
	box.add_child(h)
	var detail: Control = UiDetail.group_box(box, "goals") if not compact else box
	detail.add_child(UI.label(Loc.tx(ob.get("desc", {})), "Tiny", -1, true))
	if not compact and not done and not failed and s["countries"].has(cid):
		var p := ObjectivesSystem.progress(s, cid, ob, ctx)
		var tg := float(p["target"])
		box.add_child(UI.progress(minf(float(p["value"]), tg), tg, UI.GOLD, progress_text(p)))
	var meta: Array = []
	if ob.has("kind"):
		meta.append(Loc.t("OBJ_KIND_" + str(ob["kind"]).to_upper()))
	if done:
		meta.append(Loc.tf("OBJ_DONE_TURN", {"n": int(ob.get("done_turn", 0)) + 1}))
	elif failed:
		meta.append(Loc.t("OBJ_FAILED"))
	elif ob.has("by_turn"):
		meta.append(Loc.tf("OBJ_BY_TURN", {"n": int(ob["by_turn"]) + 1}))
	meta.append(Loc.tf("OBJ_SCORE", {"n": int(ob.get("score", 100))}))
	if ob.get("victory", false):
		meta.append(Loc.t("OBJ_VICTORY"))
	box.add_child(UI.label(" · ".join(meta), "Tiny", -1, true))
	if not compact and not done and not failed:
		detail.add_child(UI.label(reward_text(ob), "Tiny", -1, true))

## The country's goals: active first, then completed, then missed.
static func add_list(parent: Control, s: Dictionary, cid: String) -> void:
	var obs := ObjectivesSystem.objectives_of(s, cid)
	if obs.is_empty():
		parent.add_child(UI.label(Loc.t("OBJ_NONE_FOR_YOU"), "Small", -1, true))
		return
	var ctx := ObjectivesSystem.make_ctx(s)
	UiDetail.group_toggle(parent, "goals")
	for phase in 3:
		for ob in obs:
			var done: bool = ob.get("done", false)
			var failed: bool = ob.get("failed", false) and not done
			if (phase == 0 and not done and not failed) or (phase == 1 and done) or (phase == 2 and failed):
				add_goal(parent, s, cid, ob, ctx)

## Compact title list for the country-select screen (no progress; the campaign has not started).
static func add_preview(parent: Control, s: Dictionary, cid: String, limit: int = 5) -> void:
	var obs := ObjectivesSystem.objectives_of(s, cid)
	if obs.is_empty():
		return
	var box := Sheet.card(parent)
	box.add_child(UI.label(Loc.t("CS_GOALS"), "Sub"))
	for ob in obs.slice(0, limit):
		var tag := ""
		if ob.has("kind"):
			tag = " (%s)" % Loc.t("OBJ_KIND_" + str(ob["kind"]).to_upper())
		box.add_child(UI.label("• " + Loc.tx(ob.get("name", "")) + tag, "Tiny", -1, true))
		box.add_child(UI.label(Loc.tx(ob.get("desc", {})), "Tiny", -1, true))
	if obs.size() > limit:
		box.add_child(UI.label(Loc.tf("CS_GOALS_MORE", {"n": obs.size() - limit}), "Tiny"))
