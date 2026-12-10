class_name ObjectivesSystem
extends RefCounted
## Per-country scenario objectives: loading (data/scenarios/objectives/<scenario>.json merged into the scenario def),
## per-country filtering ("for"), adoption into the game state, evaluation of every objective type, progress for the UI, rewards.
##
## State layout: state["objectives"] is a flat Array of objective dictionaries. An objective without "for" (or "for": "*") is
## global; otherwise "for" is an Array of country tags. Only the objectives of countries that are human players are kept in the state
## (state["obj_adopted"] lists the tags already adopted), so a 177-polity scenario does not bloat every save.

const FILE_DIR := "res://data/scenarios/objectives/"
const DEFAULT_REWARD_PRESTIGE := 20.0

## Every objective type condition() understands (tools/validate_content.py keeps the same list).
const TYPES := ["own_provinces", "own_all", "provinces_count", "tech_avg", "treasury", "survive_until", "alliance_with", "vassalize", "destroy",
	"capital_of", "wars_won", "income", "income_rank", "tech_rank", "army_rank", "population_rank", "control_provinces", "province_development",
	"development_gain", "stability_at_least", "prestige_at_least", "no_war_for_turns", "trade_deals_count", "alliances_count", "vassals_count",
	"population_at_least", "join_alliance_bloc", "reduce_debt", "build_building_count", "culture_unity", "army_size", "navy_size"]

## Types whose value is a rank among the major powers (smaller is better).
const RANK_TYPES := {"income_rank": "income", "tech_rank": "tech", "army_rank": "army", "population_rank": "pop"}

# --- file merge -------------------------------------------------------------------------------------------------------------

## Merges data/scenarios/objectives/<id>.json into every loaded scenario def: per-country entries get "for": [TAG],
## "*" entries stay global, and "_replace_global": true drops the scenario's own (global) objectives first.
static func merge_files(scenarios: Dictionary) -> Array:
	var errs: Array = []
	for sid in scenarios:
		var path := FILE_DIR + str(sid) + ".json"
		if not FileAccess.file_exists(path):
			continue
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(path)) != OK or not (parser.data is Dictionary):
			errs.append("objectives parse error: " + path)
			continue
		var def: Dictionary = scenarios[sid]
		def["objectives"] = merged_list(def.get("objectives", []), parser.data)
	return errs

static func merged_list(base: Array, file: Dictionary) -> Array:
	var out: Array = [] if bool(file.get("_replace_global", false)) else base.duplicate(true)
	for o in file.get("*", []):
		out.append((o as Dictionary).duplicate(true))
	var tags: Array = []
	for k in file:
		if str(k) != "*" and not str(k).begins_with("_"):
			tags.append(str(k))
	tags.sort()
	for tag in tags:
		for o in file[tag]:
			var ob: Dictionary = (o as Dictionary).duplicate(true)
			ob["for"] = [tag]
			out.append(ob)
	return out

# --- filtering / adoption ---------------------------------------------------------------------------------------------------

static func applies(ob: Dictionary, cid: String) -> bool:
	var f: Variant = ob.get("for", "*")
	if f is Array:
		return cid in f
	return str(f) == "*" or str(f) == cid or str(f) == ""

static func is_global(ob: Dictionary) -> bool:
	var f: Variant = ob.get("for", "*")
	return not (f is Array) and (str(f) == "*" or str(f) == "")

## The objectives of one country (global ones included), in state order.
static func objectives_of(s: Dictionary, cid: String) -> Array:
	var out: Array = []
	for ob in s["objectives"]:
		if applies(ob, cid):
			out.append(ob)
	return out

## Objectives of a scenario def that apply to a country: global ones (if asked) plus those whose "for" names it.
static func def_objectives_for(def: Dictionary, cid: String, include_global: bool) -> Array:
	var out: Array = []
	for o in def.get("objectives", []):
		var ob: Dictionary = o
		if is_global(ob):
			if include_global:
				out.append(ob)
		elif applies(ob, cid):
			out.append(ob)
	return out

## Appends a country's scenario objectives to the state (idempotent). Global objectives are added by the loader (`include_global`).
static func adopt(s: Dictionary, def: Dictionary, cid: String, include_global: bool = false) -> void:
	var adopted: Array = s.get("obj_adopted", [])
	if cid in adopted and not include_global:
		return
	var have := {}
	for ob in s["objectives"]:
		have[_key(ob, cid)] = true
	for o in def_objectives_for(def, cid, include_global):
		var ob: Dictionary = (o as Dictionary).duplicate(true)
		if not is_global(ob):
			ob["for"] = [cid]
		if have.has(_key(ob, cid)) or out_of_scope(s, ob):
			continue
		ob["done"] = false
		_capture_base(s, cid, ob)
		s["objectives"].append(ob)
	if cid not in adopted:
		adopted.append(cid)
	s["obj_adopted"] = adopted

## Adopts from the scenario the state was built from (hotseat players, objective-less saves).
static func adopt_for_players(s: Dictionary) -> void:
	var adopted: Array = s.get("obj_adopted", [])
	var todo: Array = []
	for pl in s["players"]:
		if pl not in adopted:
			todo.append(pl)
	if todo.is_empty():
		return
	var def: Dictionary = Defs.all_scenarios().get(str(s.get("scenario", "")), {})
	if def.is_empty():
		s["obj_adopted"] = adopted + todo
		return
	def = MapUpgrade.prepare(def)
	for pl in todo:
		adopt(s, def, pl)

static func _key(ob: Dictionary, cid: String) -> String:
	return "%s|%s" % [ob.get("id", ""), "*" if is_global(ob) else cid]

## Types measured as a gain over the value when the objective was adopted.
static func _capture_base(s: Dictionary, cid: String, ob: Dictionary) -> void:
	match str(ob.get("type", "")):
		"build_building_count": ob["base"] = building_count(s, cid, ob)
		"development_gain": ob["base"] = total_dev(s, cid)

# --- measurements -------------------------------------------------------------------------------------------------------------

static func building_count(s: Dictionary, cid: String, ob: Dictionary) -> int:
	var bid := str(ob.get("building", ""))
	var cat := str(ob.get("category", ""))
	var n := 0
	for pid in GS.owned(s, cid):
		var bl: Dictionary = s["provinces"][pid].get("buildings", {})
		for b in bl:
			if bid != "" and str(b) != bid:
				continue
			if cat != "" and str(Defs.buildings.get(b, {}).get("category", "")) != cat:
				continue
			n += int(bl[b])
	return n

static func total_dev(s: Dictionary, cid: String) -> float:
	var t := 0.0
	for pid in GS.owned(s, cid):
		t += float(s["provinces"][pid]["dev"])
	return t

static func avg_dev(s: Dictionary, cid: String) -> float:
	return total_dev(s, cid) / float(maxi(GS.owned(s, cid).size(), 1))

static func trade_deals(s: Dictionary, cid: String) -> int:
	var n := 0
	var rels: Dictionary = s["relations"]
	for k in rels:
		if not bool(rels[k].get("trade", false)):
			continue
		var p: PackedStringArray = str(k).split("|")
		if p.size() != 2 or (p[0] != cid and p[1] != cid):
			continue
		var other := p[1] if p[0] == cid else p[0]
		if s["countries"].get(other, {}).get("alive", false):
			n += 1
	return n

static func alliance_count(s: Dictionary, cid: String) -> int:
	var n := 0
	for oid in GS.alive_countries(s):
		if GS.allied(s, cid, oid):
			n += 1
	return n

static func culture_share(s: Dictionary, cid: String) -> float:
	var own := GS.owned(s, cid)
	if own.is_empty():
		return 0.0
	var cul := str(s["countries"][cid].get("culture", ""))
	var n := 0
	for pid in own:
		if str(s["provinces"][pid].get("culture", "")) == cul:
			n += 1
	return float(n) / float(own.size())

## Regional map scope: an objective whose targets lie (partly) in the frozen outer world can never be met, so it is not offered.
static func out_of_scope(s: Dictionary, ob: Dictionary) -> bool:
	if not RegionScope.is_regional(s):
		return false
	match str(ob.get("type", "")):
		"own_all":
			for pid in matched_provinces(ob):
				if RegionScope.is_outer_province(s, pid):
					return true
		"own_provinces", "control_provinces":
			var n := 0
			for pid in matched_provinces(ob):
				if not RegionScope.is_outer_province(s, pid):
					n += 1
			return n < int(ob.get("count", 1))
		"capital_of":
			return RegionScope.is_outer_province(s, str(ob.get("province", "")))
		"alliance_with", "vassalize", "destroy":
			return RegionScope.is_outer_country(s, str(ob.get("target", "")))
	return false

## Drops the adopted objectives that became unreachable when the scope was applied.
static func filter_scope(s: Dictionary) -> void:
	s["objectives"] = (s["objectives"] as Array).filter(func(o: Variant) -> bool: return not out_of_scope(s, o as Dictionary))

static func matched_provinces(ob: Dictionary) -> Array:
	var out: Array = []
	var pats: Array = ob.get("provinces", [])
	for pid in Defs.province_ids:
		for pat in pats:
			if Util.glob_match(str(pat), pid):
				out.append(pid)
				break
	return out

## Per-metric value of a country (for the rank types).
static func metric_value(s: Dictionary, cid: String, metric: String) -> float:
	match metric:
		"income": return VictorySystem.income_of(s, cid)
		"tech": return TechSystem.avg_level(s["countries"][cid])
		"army": return UnitUtil.country_military_strength(s, cid)
		"pop": return DiplomacySystem.total_pop(s, cid)
	return 0.0

## Shared context so several objectives of one evaluation pass share the rank tables and the victory aggregate.
static func make_ctx(s: Dictionary) -> Dictionary:
	return {"ranks": {}, "agg": VictorySystem.aggregate(s)}

## 1-based rank among the major powers by a metric (ties broken by tag); countries outside the table rank last.
static func rank_of(s: Dictionary, cid: String, metric: String, ctx: Dictionary = {}) -> int:
	var ranks: Dictionary = ctx.get("ranks", {})
	var table: Dictionary = ranks.get(metric, {})
	if table.is_empty():
		var vals: Array = []
		for oid in GS.alive_countries(s):
			if VictorySystem.major(s, oid):
				vals.append([metric_value(s, oid, metric), oid])
		vals.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0] or (a[0] == b[0] and str(a[1]) < str(b[1])))
		table = {"_n": vals.size()}
		for i in vals.size():
			table[vals[i][1]] = i + 1
		if ctx.has("ranks"):
			ranks[metric] = table
	return int(table.get(cid, int(table["_n"]) + 1))

static func major_count(s: Dictionary, ctx: Dictionary = {}) -> int:
	var n := 0
	for oid in GS.alive_countries(s):
		if VictorySystem.major(s, oid):
			n += 1
	return n

# --- evaluation ----------------------------------------------------------------------------------------------------------------

## Number of consecutive turns the condition must hold (0 = instant).
static func hold_of(ob: Dictionary) -> int:
	if str(ob.get("type", "")) == "no_war_for_turns":
		return int(ob.get("turns", 1))
	return int(ob.get("hold", 0))

## The instantaneous condition, ignoring "hold".
static func condition(s: Dictionary, cid: String, ob: Dictionary, ctx: Dictionary = {}) -> bool:
	var c: Dictionary = s["countries"][cid]
	var t := str(ob.get("type", ""))
	if RANK_TYPES.has(t):
		return rank_of(s, cid, RANK_TYPES[t], ctx) <= int(ob.get("rank", 1))
	match t:
		"own_provinces":
			var n := 0
			for pid in GS.owned(s, cid):
				for pat in ob.get("provinces", []):
					if Util.glob_match(str(pat), pid):
						n += 1
						break
			return n >= int(ob.get("count", 1))
		"control_provinces":
			var k := 0
			for pid in matched_provinces(ob):
				var p: Dictionary = s["provinces"][pid]
				if p["owner"] == cid or p.get("controller", "") == cid:
					k += 1
			return k >= int(ob.get("count", 1))
		"own_all":
			for pat in ob.get("provinces", []):
				for pid in Defs.province_ids:
					if Util.glob_match(str(pat), pid) and s["provinces"][pid]["owner"] != cid:
						return false
			return true
		"provinces_count": return GS.owned(s, cid).size() >= int(ob.get("count", 1))
		"tech_avg": return TechSystem.avg_level(c) >= float(ob.get("level", 1))
		"treasury": return float(c["gold"]) >= float(ob.get("amount", 0))
		"survive_until": return int(s["turn"]) >= int(ob.get("turn", 0)) and c["alive"]
		"alliance_with": return GS.allied(s, cid, str(ob.get("target", "")))
		"vassalize": return s["countries"].get(str(ob.get("target", "")), {}).get("overlord", "") == cid
		"destroy": return not s["countries"].get(str(ob.get("target", "")), {"alive": true})["alive"]
		"capital_of": return s["provinces"].get(str(ob.get("province", "")), {}).get("owner", "") == cid
		"wars_won": return float(c["stats"].get("wars_won", 0.0)) >= float(ob.get("count", 1))
		"income": return VictorySystem.income_of(s, cid) >= float(ob.get("amount", 0))
		"province_development": return avg_dev(s, cid) >= float(ob.get("level", 1))
		"development_gain": return total_dev(s, cid) - float(ob.get("base", 0.0)) >= float(ob.get("amount", 1))
		"stability_at_least": return float(c["stability"]) >= float(ob.get("amount", 0))
		"prestige_at_least": return float(c["prestige"]) >= float(ob.get("amount", 0))
		"no_war_for_turns": return GS.wars_of(s, cid).is_empty()
		"trade_deals_count": return trade_deals(s, cid) >= int(ob.get("count", 1))
		"alliances_count": return alliance_count(s, cid) >= int(ob.get("count", 1))
		"vassals_count": return GS.vassals_of(s, cid).size() >= int(ob.get("count", 1))
		"population_at_least": return DiplomacySystem.total_pop(s, cid) >= float(ob.get("amount", 0))
		"join_alliance_bloc": return VictorySystem.bloc_share(s, cid, ctx.get("agg", {})) >= float(ob.get("share", 0.1))
		"reduce_debt": return float(c["debt"]) <= float(ob.get("amount", 0))
		"build_building_count": return building_count(s, cid, ob) - int(ob.get("base", 0)) >= int(ob.get("count", 1))
		"culture_unity": return culture_share(s, cid) >= float(ob.get("share", 0.5))
		"army_size": return UnitUtil.country_regiments(s, cid) >= float(ob.get("count", 1))
		"navy_size": return UnitUtil.country_regiments(s, cid, true) >= float(ob.get("count", 1))
	return false

## Condition including the hold requirement (reads ob["streak"], which tick() maintains).
static func check(s: Dictionary, cid: String, ob: Dictionary, ctx: Dictionary = {}) -> bool:
	var hold := hold_of(ob)
	if hold > 0:
		return int(ob.get("streak", 0)) >= hold
	return condition(s, cid, ob, ctx)

## Advances the consecutive-turn counter of hold objectives (call once per turn before check()).
static func tick(s: Dictionary, cid: String, ob: Dictionary, ctx: Dictionary = {}) -> void:
	if hold_of(ob) <= 0:
		return
	ob["streak"] = int(ob.get("streak", 0)) + 1 if condition(s, cid, ob, ctx) else 0

## {value, target, kind} for the progress bar; kind picks the number format: int | float | pct | rank | turn | streak | flag.
static func progress(s: Dictionary, cid: String, ob: Dictionary, ctx: Dictionary = {}) -> Dictionary:
	var c: Dictionary = s["countries"][cid]
	var t := str(ob.get("type", ""))
	var hold := hold_of(ob)
	if hold > 0:
		return {"value": float(mini(int(ob.get("streak", 0)), hold)), "target": float(hold), "kind": "streak"}
	if RANK_TYPES.has(t):
		var goal := int(ob.get("rank", 1))
		var now := rank_of(s, cid, RANK_TYPES[t], ctx)
		var n := major_count(s, ctx)
		var frac := clampf(float(n - now) / float(maxi(n - goal, 1)), 0.0, 1.0)
		return {"value": frac, "target": 1.0, "kind": "rank", "now": now, "goal": goal}
	match t:
		"own_provinces", "control_provinces":
			var k := 0
			var pats: Array = ob.get("provinces", [])
			for pid in (matched_provinces(ob) if t == "control_provinces" else GS.owned(s, cid)):
				var p: Dictionary = s["provinces"][pid]
				if t == "control_provinces" and p["owner"] != cid and p.get("controller", "") != cid:
					continue
				for pat in pats:
					if Util.glob_match(str(pat), pid):
						k += 1
						break
			return _num(k, int(ob.get("count", 1)))
		"own_all":
			var all := matched_provinces(ob)
			var have := 0
			for pid in all:
				if s["provinces"][pid]["owner"] == cid:
					have += 1
			return _num(have, all.size())
		"provinces_count": return _num(GS.owned(s, cid).size(), int(ob.get("count", 1)))
		"tech_avg": return _numf(TechSystem.avg_level(c), float(ob.get("level", 1)), "float")
		"treasury": return _numf(float(c["gold"]), float(ob.get("amount", 0)), "int")
		"survive_until": return _numf(float(s["turn"]), float(ob.get("turn", 1)), "turn")
		"alliance_with": return _flag(GS.allied(s, cid, str(ob.get("target", ""))))
		"vassalize": return _flag(s["countries"].get(str(ob.get("target", "")), {}).get("overlord", "") == cid)
		"destroy": return _flag(not s["countries"].get(str(ob.get("target", "")), {"alive": true})["alive"])
		"capital_of": return _flag(condition(s, cid, ob, ctx))
		"wars_won": return _num(int(c["stats"].get("wars_won", 0.0)), int(ob.get("count", 1)))
		"income": return _numf(VictorySystem.income_of(s, cid), float(ob.get("amount", 0)), "int")
		"province_development": return _numf(avg_dev(s, cid), float(ob.get("level", 1)), "float")
		"development_gain": return _numf(maxf(0.0, total_dev(s, cid) - float(ob.get("base", 0.0))), float(ob.get("amount", 1)), "int")
		"stability_at_least": return _numf(float(c["stability"]), float(ob.get("amount", 0)), "int")
		"prestige_at_least": return _numf(float(c["prestige"]), float(ob.get("amount", 0)), "int")
		"trade_deals_count": return _num(trade_deals(s, cid), int(ob.get("count", 1)))
		"alliances_count": return _num(alliance_count(s, cid), int(ob.get("count", 1)))
		"vassals_count": return _num(GS.vassals_of(s, cid).size(), int(ob.get("count", 1)))
		"population_at_least": return _numf(DiplomacySystem.total_pop(s, cid), float(ob.get("amount", 0)), "int")
		"join_alliance_bloc": return _numf(VictorySystem.bloc_share(s, cid, ctx.get("agg", {})), float(ob.get("share", 0.1)), "pct")
		"reduce_debt":
			var debt := float(c["debt"])
			var lim := float(ob.get("amount", 0))
			return {"value": 1.0 if debt <= lim else clampf(lim / maxf(debt, 1.0), 0.0, 1.0), "target": 1.0, "kind": "flag"}
		"build_building_count": return _num(maxi(0, building_count(s, cid, ob) - int(ob.get("base", 0))), int(ob.get("count", 1)))
		"culture_unity": return _numf(culture_share(s, cid), float(ob.get("share", 0.5)), "pct")
		"army_size": return _numf(UnitUtil.country_regiments(s, cid), float(ob.get("count", 1)), "int")
		"navy_size": return _numf(UnitUtil.country_regiments(s, cid, true), float(ob.get("count", 1)), "int")
	return {"value": 0.0, "target": 1.0, "kind": "flag"}

static func _num(v: int, target: int) -> Dictionary:
	return {"value": float(v), "target": float(maxi(target, 1)), "kind": "int"}

static func _numf(v: float, target: float, kind: String) -> Dictionary:
	return {"value": v, "target": maxf(target, 0.0001), "kind": kind}

static func _flag(done: bool) -> Dictionary:
	return {"value": 1.0 if done else 0.0, "target": 1.0, "kind": "flag"}

# --- per-turn processing --------------------------------------------------------------------------------------------------------

## Evaluates the open objectives of every human player; applies rewards. Called from VictorySystem.process_turn.
static func process_turn(s: Dictionary) -> void:
	adopt_for_players(s)
	var ctx := make_ctx(s)
	for pl in s["players"]:
		if not s["countries"].get(pl, {}).get("alive", false):
			continue
		for ob in objectives_of(s, pl):
			if ob.get("done", false) or ob.get("failed", false):
				continue
			tick(s, pl, ob, ctx)
			if check(s, pl, ob, ctx):
				ob["done"] = true
				ob["done_turn"] = s["turn"]
				GS.note(s, pl, "objective", "NOTE_OBJECTIVE_DONE", {"obj": ob.get("id", "")})
				GS.history(s, pl, "objective", "HIST_OBJECTIVE", {"obj": ob.get("id", "")})
				apply_reward(s, pl, ob)
			elif ob.has("by_turn") and int(s["turn"]) > int(ob["by_turn"]):
				ob["failed"] = true

## Reward of a completed objective: {prestige, gold, legitimacy, temp_mod:{mods, turns}}; prestige +20 when none is given.
static func apply_reward(s: Dictionary, cid: String, ob: Dictionary) -> void:
	var c: Dictionary = s["countries"][cid]
	var r: Dictionary = ob.get("reward", {})
	if r.is_empty():
		c["prestige"] = float(c["prestige"]) + DEFAULT_REWARD_PRESTIGE
		return
	c["prestige"] = float(c["prestige"]) + float(r.get("prestige", 0.0))
	c["gold"] = float(c["gold"]) + float(r.get("gold", 0.0))
	c["legitimacy"] = clampf(float(c["legitimacy"]) + float(r.get("legitimacy", 0.0)), 0.0, 100.0)
	if r.has("temp_mod"):
		var tm: Dictionary = r["temp_mod"]
		c["temp_mods"].append({"mods": (tm.get("mods", {}) as Dictionary).duplicate(), "until": int(s["turn"]) + int(tm.get("turns", 8)), "key": "obj_" + str(ob.get("id", ""))})

## Victory override: the first player whose applicable "victory" objectives are all done wins ("" when none).
static func scenario_winner(s: Dictionary) -> String:
	for pl in s["players"]:
		var any := false
		var all_done := true
		for ob in objectives_of(s, pl):
			if ob.get("victory", false):
				any = true
				if not ob.get("done", false):
					all_done = false
		if any and all_done:
			return pl
	return ""
