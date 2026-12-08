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
	if u.has("year_min") or u.has("year_max"):
		var year := int(GS.date_of(s)["year"])
		if year < int(u.get("year_min", -9999)) or year > int(u.get("year_max", 9999)):
			return false
	var cults: Array = u.get("cultures", [])
	var ctrs: Array = u.get("countries", [])
	if not ctrs.is_empty():
		return uid in c.get("special_units", [])
	if not cults.is_empty():
		return str(c.get("culture", "")) in cults or uid in c.get("special_units", [])
	return true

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

## Next unit of the improvement chain that the country can field now ("" if none).
static func upgrade_of(s: Dictionary, cid: String, uid: String) -> String:
	var nxt: String = str(Defs.units.get(uid, {}).get("upgrades_to", ""))
	if nxt == "" or not is_available(s, cid, nxt):
		return ""
	return nxt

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
