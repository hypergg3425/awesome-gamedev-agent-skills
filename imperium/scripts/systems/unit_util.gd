class_name UnitUtil
extends RefCounted
## Unit availability and army statistics helpers.

static func is_available(s: Dictionary, cid: String, uid: String) -> bool:
	var u: Dictionary = Defs.units.get(uid, {})
	if u.is_empty():
		return false
	var c: Dictionary = s["countries"][cid]
	var t: Variant = u.get("tech")
	if t is Array and (t as Array).size() == 2:
		if TechSystem.level(c, t[0]) < int(t[1]):
			return false
	var t2: Variant = u.get("tech_also")
	if t2 is Array and (t2 as Array).size() == 2:
		if TechSystem.level(c, t2[0]) < int(t2[1]):
			return false
	var year := int(GS.date_of(s)["year"])
	if year < int(u.get("year_min", -9999)) or year > int(u.get("year_max", 9999)):
		return false
	if year < tech_era_year(uid) - EARLY_SLACK:
		return false
	var cults: Array = u.get("cultures", [])
	var ctrs: Array = u.get("countries", [])
	if not ctrs.is_empty():
		return uid in c.get("special_units", [])
	if not cults.is_empty():
		return str(c.get("culture", "")) in cults or uid in c.get("special_units", [])
	return true

## A unit may be fielded at most this many years before the era of the technology that unlocks it
## (same lead as TechSystem.BASE_LEAD), so start-of-scenario tech levels cannot hand out musket armies in 1337.
const EARLY_SLACK := 50

static var _tech_era: Dictionary = {}

## Era year of the latest technology the unit needs (0 = no technology).
static func tech_era_year(uid: String) -> int:
	if _tech_era.has(uid):
		return _tech_era[uid]
	var u: Dictionary = Defs.units.get(uid, {})
	var y := 0
	for key in ["tech", "tech_also"]:
		var t: Variant = u.get(key)
		if t is Array and (t as Array).size() == 2:
			var td: Dictionary = Defs.techs.get("%s_%d" % [t[0], int(t[1])], {})
			y = maxi(y, int(td.get("era_year", 0)))
	_tech_era[uid] = y
	return y

## Year from which the unit exists: its explicit year_min or the era year of the technologies it needs (0 = always).
static func intro_year(uid: String) -> int:
	return maxi(int(Defs.units.get(uid, {}).get("year_min", 0)), tech_era_year(uid))

## First unit further along the upgrade chain that the country can field now ("" if the unit is not obsolete).
static func superseded_by(s: Dictionary, cid: String, uid: String) -> String:
	var nxt: String = str(Defs.units.get(uid, {}).get("upgrades_to", ""))
	var guard := 0
	while nxt != "" and guard < 8:
		if is_available(s, cid, nxt):
			return nxt
		nxt = str(Defs.units.get(nxt, {}).get("upgrades_to", ""))
		guard += 1
	return ""

## What the recruit screens list: available units without those a better unit of the same chain has replaced.
static func recruit_list(s: Dictionary, cid: String) -> Array:
	var out: Array = []
	for uid in available_units(s, cid):
		if superseded_by(s, cid, uid) == "":
			out.append(uid)
	out.sort_custom(func(a: String, b: String) -> bool:
		var ya := intro_year(a)
		var yb := intro_year(b)
		return a < b if ya == yb else ya < yb)
	return out

static func available_units(s: Dictionary, cid: String) -> Array:
	var out: Array = []
	for uid in Defs.units:
		if is_available(s, cid, uid):
			out.append(uid)
	out.sort()
	return out

static func power(uid: String) -> float:
	var u: Dictionary = Defs.units[uid]
	return float(u["fire"]) + float(u["shock"]) + float(u["defense"]) + float(u["morale"]) * 0.5

## best available unit in a class by power per gold
static func best_of(s: Dictionary, cid: String, cls: String) -> String:
	# answers depend on the date, the country's tech levels, special units and culture only: cached per country under that signature
	var c: Dictionary = s["countries"][cid]
	var sig: Array = [int(s["turn"]), (c["tech_level"] as Dictionary).hash(), (c.get("special_units", []) as Array).hash(), str(c.get("culture", ""))]
	var cache: Dictionary = s["_c"].get("best_of", {})
	var hit: Variant = cache.get(cid)
	if hit == null or hit["sig"] != sig:
		hit = {"sig": sig, "by_cls": {}}
		cache[cid] = hit
		s["_c"]["best_of"] = cache
	var by_cls: Dictionary = hit["by_cls"]
	if by_cls.has(cls):
		return by_cls[cls]
	var best := ""
	var bp := -1.0
	for uid in Defs.units:
		var u: Dictionary = Defs.units[uid]
		if u["cls"] != cls or not is_available(s, cid, uid):
			continue
		var pw := power(uid)
		# regional specials are preferred when available (they are stronger)
		if pw > bp:
			bp = pw
			best = uid
	by_cls[cls] = best
	return best

static func army_size(a: Dictionary) -> float:
	var n := 0.0
	for uid in a["units"]:
		n += float(a["units"][uid])
	return n

static func army_upkeep(s: Dictionary, a: Dictionary) -> float:
	var up := 0.0
	for uid in a["units"]:
		up += float(Defs.units[uid]["upkeep"]) * float(a["units"][uid])
	return up

static func army_strength_points(a: Dictionary) -> float:
	var v := 0.0
	for uid in a["units"]:
		v += power(uid) * float(a["units"][uid])
	return v

static func has_naval(a: Dictionary) -> bool:
	for uid in a["units"]:
		if Defs.units[uid]["naval"]:
			return true
	return false

static func has_tag(uid: String, tag: String) -> bool:
	return tag in Defs.units.get(uid, {}).get("tags", [])

## Best next unit of the improvement chain that the country can field now (skips steps it has outgrown) ("" if none).
static func upgrade_of(s: Dictionary, cid: String, uid: String) -> String:
	return superseded_by(s, cid, uid)

static func is_naval_army(a: Dictionary) -> bool:
	return bool(a.get("naval", false))

static func transport_capacity(a: Dictionary) -> float:
	var cap := 0.0
	for uid in a["units"]:
		cap += float(Defs.units[uid]["transport"]) * float(a["units"][uid])
	return cap

static func country_military_strength(s: Dictionary, cid: String) -> float:
	var v := 0.0
	for aid in GS.armies_by_owner(s).get(cid, []):
		v += army_strength_points(s["armies"][aid])
	return v

static func country_regiments(s: Dictionary, cid: String, naval: bool = false) -> float:
	var n := 0.0
	for aid in GS.armies_by_owner(s).get(cid, []):
		var a: Dictionary = s["armies"][aid]
		if bool(a.get("naval", false)) == naval:
			n += army_size(a)
	return n
