class_name Mods
extends RefCounted
## Aggregated modifiers. National modifiers come from government, technology, reforms, ruler,
## traditions, stability and temporary event effects. Province modifiers come from buildings.

## Building effects that also act nationally, with a soft cap on the summed value (diminishing returns).
const NATIONAL := {"general_skill": 2.0, "morale": 0.10, "legit": 0.5, "overextension": -0.20, "prestige": 0.8, "recruit_cost": -0.20,
	"religion_unity": 0.30, "naval_transport": 0.20, "credit": 0.5, "interest": -0.25, "spy_net": 0.5, "counter_intel": 0.5, "coup_guard": 0.5, "naval_slots": 10.0,
	"cav_atk": 0.15, "move": 0.08, "art_atk": 0.20, "naval_atk": 0.10, "fort_def": 0.15, "siege_def": 0.15}

static func _add(into: Dictionary, src: Dictionary, mult: float = 1.0) -> void:
	for k in src:
		var v: Variant = src[k]
		if v is float or v is int:
			into[k] = float(into.get(k, 0.0)) + float(v) * mult

static func country(s: Dictionary, cid: String) -> Dictionary:
	var cache: Dictionary = s["_c"].get("mods", {})
	if int(s["_c"].get("mods_turn", -1)) != int(s["turn"]):
		cache = {}
		s["_c"]["mods"] = cache
		s["_c"]["mods_turn"] = s["turn"]
	if cache.has(cid):
		return cache[cid]
	var c: Dictionary = s["countries"].get(cid, {})
	var m := {}
	if c.is_empty():
		return m
	var gov: Dictionary = Defs.governments.get(c.get("gov", ""), {})
	m = _static_part(s, cid, c, gov).duplicate()
	_add(m, c.get("mods", {}))
	_add(m, DoctrineSystem.mods_of(s, c))
	for tm in c.get("temp_mods", []):
		if int(tm.get("until", 0)) >= int(s["turn"]):
			_add(m, tm.get("mods", {}))
	_add_national_buildings(s, cid, m)
	# ruler (a regent governs for minors and incapacitated rulers)
	var ru: Dictionary = DynastySystem.effective_ruler(c)
	var adm := float(ru.get("adm", 5)) - 5.0
	var dip := float(ru.get("dip", 5)) - 5.0
	var mil := float(ru.get("mil", 5)) - 5.0
	var sk_w := 1.0
	if "ruler_skill_matters" in gov.get("features", []):
		sk_w = 1.6
	m["tax"] = float(m.get("tax", 0.0)) + adm * 0.01 * sk_w
	m["admin_cap"] = float(m.get("admin_cap", 0.0)) + adm * 0.015 * sk_w
	m["diplo"] = float(m.get("diplo", 0.0)) + dip * 0.03 * sk_w
	m["general_skill"] = float(m.get("general_skill", 0.0)) + mil * 0.25 * sk_w
	m["morale"] = float(m.get("morale", 0.0)) + mil * 0.01 * sk_w
	# stability effects
	var stab := float(c.get("stability", 50.0))
	if stab < 30.0:
		m["tax"] = float(m.get("tax", 0.0)) - (30.0 - stab) * 0.006
		m["prod"] = float(m.get("prod", 0.0)) - (30.0 - stab) * 0.004
		m["morale"] = float(m.get("morale", 0.0)) - (30.0 - stab) * 0.003
	elif stab > 70.0:
		m["tax"] = float(m.get("tax", 0.0)) + (stab - 70.0) * 0.002
		m["research"] = float(m.get("research", 0.0)) + (stab - 70.0) * 0.002
	# inflation hurts purchasing power
	m["cost_inflation"] = float(c.get("inflation", 0.0))
	# overlord relation: vassals pay tribute handled in economy
	cache[cid] = m
	return m

## Government + technology + reform sums of a country, in the order Mods.country accumulates them. Researched techs only ever grow, so the
## entry is validated by government, tech count and reform list (a state's `_c` dies with the state, so ids cannot clash across games).
static func _static_part(s: Dictionary, cid: String, c: Dictionary, gov: Dictionary) -> Dictionary:
	var cache: Dictionary = s["_c"].get("mods_static", {})
	var researched: Dictionary = c.get("researched", {})
	var reforms: Array = c.get("reforms", [])
	var sig: Array = [c.get("gov", ""), researched.size(), reforms.hash()]
	var hit: Variant = cache.get(cid)
	if hit != null and hit["sig"] == sig:
		return hit["m"]
	var m := {}
	_add(m, gov.get("mods", {}))
	for tid in researched:
		var t: Dictionary = Defs.techs.get(tid, {})
		_add(m, t.get("effects", {}))
	for rid in reforms:
		var r: Dictionary = Defs.reforms.get(rid, {})
		_add(m, r.get("advantages", {}))
		_add(m, r.get("disadvantages", {}))
	cache[cid] = {"sig": sig, "m": m}
	s["_c"]["mods_static"] = cache
	return m

static func _add_national_buildings(s: Dictionary, cid: String, m: Dictionary) -> void:
	var sums := {}
	var cache: Dictionary = s["_c"].get("pmods", {})
	var provinces: Dictionary = s["provinces"]
	for pid in GS.owned(s, cid):
		var p: Dictionary = provinces[pid]
		if p["controller"] != cid:
			continue
		var nat: Variant = cache.get(pid)   # same validity test as _entry, inlined for this per-country loop
		if nat == null or float(nat["dev"]) != float(p.get("dev", 1.0)) or (nat["b"] as Dictionary) != p.get("buildings", {}):
			nat = _entry(s, pid, p)
		var keys: PackedStringArray = nat["nk"]
		if keys.is_empty():
			continue
		var vals: PackedFloat64Array = nat["nv"]
		for i in keys.size():
			var k := keys[i]
			sums[k] = float(sums.get(k, 0.0)) + vals[i]
	for k in sums:
		var cap: float = NATIONAL[k]
		var v: float = float(sums[k])
		m[k] = float(m.get(k, 0.0)) + cap * (1.0 - exp(-v / cap))

## Total national granary capacity from buildings (food storage).
static func granary_total(s: Dictionary, cid: String) -> float:
	var t := 0.0
	for pid in GS.owned(s, cid):
		var lv := int(s["provinces"][pid]["buildings"].get("granary", 0))
		if lv > 0:
			t += float(Defs.buildings["granary"]["effects"]["granary"]) * float(lv)
	return t

static func get_mod(s: Dictionary, cid: String, key: String) -> float:
	return float(country(s, cid).get(key, 0.0))

## Drops every cached modifier. `cids` = the only countries whose numbers changed: with simulation LOD active just those are dropped (a country's
## modifiers read nothing of another country, so the other entries are still right); with LOD off the old full wipe stays, which keeps results bit-identical.
static func invalidate(s: Dictionary, cids: Array = []) -> void:
	if not cids.is_empty() and SimLod.active(s):
		invalidate_countries(s, cids)
	else:
		GS.invalidate_mods(s)

## Drops the cached modifiers, province calculations and administration capacity of the given countries only. For changes that
## cannot reach another country's numbers (a tech, an event option's effects, a doctrine); anything wider uses `invalidate`.
static func invalidate_countries(s: Dictionary, cids: Array) -> void:
	var c: Dictionary = s["_c"]
	if c.is_empty():
		return
	var mods: Dictionary = c.get("mods", {})
	var pcalc: Dictionary = c.get("pcalc", {})
	var adm: Dictionary = c.get("admin_cap", {})
	for cid in cids:
		if cid == "":
			continue
		mods.erase(cid)
		adm.erase(cid)
		if not pcalc.is_empty():
			for pid in GS.owned(s, cid):
				pcalc.erase(pid)

## --- province-local building modifiers -----------------------------------------------------
## Cached per province and re-validated on every call against the building set and development it was computed from, so direct
## edits to a province (editor, tests, events) can never leave a stale entry. Callers must treat the result as read-only.
static func province(s: Dictionary, pid: String) -> Dictionary:
	return _entry(s, pid, s["provinces"][pid])["m"]

## Cache entry of a province: its local modifier sum "m" and the national-building contributions ("nk"/"nv", in building order) it feeds into Mods.country.
static func _entry(s: Dictionary, pid: String, p: Dictionary) -> Dictionary:
	var cache: Dictionary = s["_c"].get("pmods", {})
	var buildings: Dictionary = p.get("buildings", {})
	var dev := float(p.get("dev", 1.0))
	var hit: Variant = cache.get(pid)
	if hit != null and float(hit["dev"]) == dev and (hit["b"] as Dictionary) == buildings:
		return hit
	var m := {}
	var nk := PackedStringArray()
	var nv := PackedFloat64Array()
	for bid in buildings:
		var lv := int(buildings[bid])
		var eff: Dictionary = Defs.buildings.get(bid, {}).get("effects", {})
		_add(m, eff, float(lv))
		for k in NATIONAL:
			if eff.has(k):
				nk.append(k)
				nv.append(float(eff[k]) * float(buildings[bid]))
	# dev gives a small base
	m["infra"] = float(m.get("infra", 0.0)) + dev * 0.15
	var e := {"b": buildings.duplicate(), "dev": dev, "m": m, "nk": nk, "nv": nv}
	cache[pid] = e
	s["_c"]["pmods"] = cache
	return e

static func building_slots(p: Dictionary) -> int:
	return 2 + int(floor(float(p.get("dev", 1.0))))

static func used_slots(p: Dictionary) -> int:
	var n := (p.get("buildings", {}) as Dictionary).size()
	for q in p.get("queue", []):
		if int(q.get("level", 1)) == 1:
			n += 1
	return n

## Effective fortification level of a province (0..~8).
static func fort_level(s: Dictionary, pid: String) -> float:
	var p: Dictionary = s["provinces"][pid]
	var lv := float(int(p.get("buildings", {}).get("fort", 0)))
	var owner: String = p.get("owner", "")
	lv += get_mod(s, owner, "fort_def") * 4.0
	var t: String = Defs.provinces[pid]["terrain"]
	lv += float(Const.TERRAIN_DEF.get(t, 0.0)) * 4.0
	if Defs.provinces[pid].get("archipelago", false):
		lv += 0.5
	return lv
