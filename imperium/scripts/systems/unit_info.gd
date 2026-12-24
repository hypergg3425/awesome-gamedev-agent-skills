class_name UnitInfo
extends RefCounted
## What a unit is good and bad at, derived from the real combat tables: the class counter matrix (BattleFactors.COUNTER),
## ship roles (NavalCombat.ROLE_COUNTER), terrain multipliers (Const.TERRAIN_*), tags and the unit's statistics against the
## average of its class. Entries are {"k": kind, "id": ..., "v": number} so tests can check every claim against the tables.

const COUNTER_MIN := 0.15    # damage bonus from which "strong against" is claimed
const OWN_MALUS := 0.1       # own damage malus from which "weak against" is claimed
const TERRAIN_GOOD := 1.0    # terrain multiplier above this is an advantage
const TERRAIN_BAD := 0.8     # below this a disadvantage
const STAT_KEYS: Array[String] = ["fire", "shock", "defense", "morale", "move"]
const TRAIT_STRONG := 1.1    # statistic / class average
const TRAIT_WEAK := 0.9

static var _class_means: Dictionary = {}

## Counter-matrix group: infantry kind for land units, ship role for ships.
static func group_of(uid: String) -> String:
	var u: Dictionary = Defs.units[uid]
	if bool(u.get("naval", false)):
		return str(u.get("role", "line"))
	return BattleFactors.counter_class(uid)

static func _matrix(uid: String) -> Dictionary:
	return NavalCombat.ROLE_COUNTER if bool(Defs.units[uid].get("naval", false)) else BattleFactors.COUNTER

static func _terrain_table(uid: String) -> Dictionary:
	match str(Defs.units[uid]["cls"]):
		"cavalry", "heavy_cavalry": return Const.TERRAIN_CAV
		"artillery": return Const.TERRAIN_ART
	return {}

## Mean of a statistic over all units of the same class.
static func class_mean(uid: String, stat: String) -> float:
	var cls: String = Defs.units[uid]["cls"]
	var key := "%s|%s" % [cls, stat]
	if _class_means.has(key):
		return _class_means[key]
	var tot := 0.0
	var n := 0.0
	for oid in Defs.units:
		if Defs.units[oid]["cls"] == cls:
			tot += float(Defs.units[oid].get(stat, 0.0))
			n += 1.0
	var m := tot / maxf(n, 1.0)
	_class_means[key] = m
	return m

static func stat_ratio(uid: String, stat: String) -> float:
	return float(Defs.units[uid].get(stat, 0.0)) / maxf(class_mean(uid, stat), 0.001)

static func _foe_groups(uid: String) -> Array:
	var seen := {}
	var m := _matrix(uid)
	for g in m:
		seen[g] = true
		for h in m[g]:
			seen[h] = true
	var out := seen.keys()
	out.sort()
	return out

static func strengths(uid: String) -> Array:
	var u: Dictionary = Defs.units[uid]
	var g := group_of(uid)
	var m := _matrix(uid)
	var out: Array = []
	for foe in _foe_groups(uid):
		var v := float(m.get(g, {}).get(foe, 0.0))
		if v >= COUNTER_MIN:
			out.append({"k": "vs", "id": foe, "v": v})
	var tt := _terrain_table(uid)
	for t in tt:
		if float(tt[t]) > TERRAIN_GOOD:
			out.append({"k": "terrain", "id": t, "v": float(tt[t])})
	for stat in STAT_KEYS:
		if stat_ratio(uid, stat) >= TRAIT_STRONG:
			out.append({"k": "trait", "id": stat, "v": stat_ratio(uid, stat)})
	if float(u["upkeep"]) <= class_mean(uid, "upkeep") * TRAIT_WEAK:
		out.append({"k": "trait", "id": "upkeep", "v": float(u["upkeep"]) / maxf(class_mean(uid, "upkeep"), 0.001)})
	if UnitUtil.has_tag(uid, "mountain"):
		out.append({"k": "tag", "id": "mountain", "v": BattleFactors.MOUNTAIN_BONUS})
	if UnitUtil.has_tag(uid, "bridging"):
		out.append({"k": "tag", "id": "bridging", "v": BattleFactors.BRIDGING_RIVER_CUT})
	if str(u["cls"]) == "engineer":
		out.append({"k": "tag", "id": "engineer", "v": BattleFactors.ENGINEER_FORT_CUT})
	if str(u["cls"]) in ["cavalry", "heavy_cavalry"]:
		out.append({"k": "tag", "id": "pursuit", "v": Combat.PURSUIT_CAV})
	if int(u.get("transport", 0)) > 0:
		out.append({"k": "tag", "id": "transport", "v": float(u["transport"])})
	if out.is_empty():
		out.append(_extreme(uid, true))
	return out

static func weaknesses(uid: String) -> Array:
	var u: Dictionary = Defs.units[uid]
	var g := group_of(uid)
	var m := _matrix(uid)
	var out: Array = []
	for foe in _foe_groups(uid):
		var own := float(m.get(g, {}).get(foe, 0.0))
		var theirs := float(m.get(foe, {}).get(g, 0.0))
		if own <= -OWN_MALUS or theirs >= COUNTER_MIN:
			out.append({"k": "vs", "id": foe, "v": maxf(theirs, -own)})
	var tt := _terrain_table(uid)
	for t in tt:
		if float(tt[t]) < TERRAIN_BAD:
			out.append({"k": "terrain", "id": t, "v": float(tt[t])})
	for stat in STAT_KEYS:
		if stat_ratio(uid, stat) <= TRAIT_WEAK:
			out.append({"k": "trait", "id": stat, "v": stat_ratio(uid, stat)})
	if float(u["upkeep"]) >= class_mean(uid, "upkeep") * TRAIT_STRONG:
		out.append({"k": "trait", "id": "upkeep", "v": float(u["upkeep"]) / maxf(class_mean(uid, "upkeep"), 0.001)})
	if out.is_empty():
		out.append(_extreme(uid, false))
	return out

## Best (or worst) statistic against the class average, so a card is never empty.
static func _extreme(uid: String, best: bool) -> Dictionary:
	var pick := ""
	var pv := -1.0 if best else 1000000000.0
	for stat in STAT_KEYS:
		var r := stat_ratio(uid, stat)
		if (best and r > pv) or (not best and r < pv):
			pv = r
			pick = stat
	return {"k": "trait", "id": pick, "v": pv}

static func _group_name(g: String) -> String:
	return Loc.t("UNIT_GRP_" + g.to_upper())

## Display lines of strengths / weaknesses: one grouped line per kind of opponent and terrain, then traits and tags.
static func lines(entries: Array, strong: bool) -> Array:
	var vs: Array = []
	var terr: Array = []
	var out: Array = []
	for e in entries:
		match str(e["k"]):
			"vs": vs.append(_group_name(str(e["id"])))
			"terrain": terr.append(Loc.t("TERRAIN_" + str(e["id"]).to_upper()))
			"trait": out.append(Loc.t("UNIT_TRAIT_%s_%s" % ["S" if strong else "W", str(e["id"]).to_upper()]))
			"tag":
				var key := "UNIT_TAG_" + str(e["id"]).to_upper()
				out.append(Loc.tf(key, {"n": int(e["v"])}) if str(e["id"]) == "transport" else Loc.t(key))
	var head: Array = []
	if not vs.is_empty():
		head.append(Loc.tf("UNIT_STRONG_VS" if strong else "UNIT_WEAK_VS", {"list": ", ".join(vs)}))
	if not terr.is_empty():
		head.append(Loc.tf("UNIT_STRONG_TERRAIN" if strong else "UNIT_WEAK_TERRAIN", {"list": ", ".join(terr)}))
	return head + out

static func strengths_text(uid: String) -> String:
	return "; ".join(PackedStringArray(lines(strengths(uid), true)))

static func weaknesses_text(uid: String) -> String:
	return "; ".join(PackedStringArray(lines(weaknesses(uid), false)))

static func role_text(uid: String) -> String:
	if UnitUtil.has_tag(uid, "air"):
		return Loc.t("UNIT_ROLE_AIR")
	return Loc.t("UNIT_ROLE_" + group_of(uid).to_upper())

## "from 1850 · until 1900" (empty when the unit has neither bound).
static func era_text(uid: String) -> String:
	var u: Dictionary = Defs.units[uid]
	var a := UnitUtil.intro_year(uid)
	var parts: Array = []
	if a > 0:
		parts.append(Loc.tf("UNIT_FROM", {"year": a}))
	if u.has("year_max"):
		parts.append(Loc.tf("UNIT_UNTIL", {"year": int(u["year_max"])}))
	return "  ·  ".join(PackedStringArray(parts))

static func card_text(uid: String) -> String:
	var u: Dictionary = Defs.units[uid]
	var l: Array = [role_text(uid), Loc.tf("UNIT_STATS", {"f": u["fire"], "s": u["shock"], "d": u["defense"], "m": u["morale"], "mv": u["move"], "up": u["upkeep"]})]
	l.append(Loc.t("UNIT_STRENGTHS") + ": " + strengths_text(uid))
	l.append(Loc.t("UNIT_WEAKNESSES") + ": " + weaknesses_text(uid))
	var era := era_text(uid)
	if era != "":
		l.append(era)
	return "\n".join(PackedStringArray(l))
