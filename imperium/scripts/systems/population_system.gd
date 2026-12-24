class_name PopulationSystem
extends RefCounted
## Population growth, hunger, migration, urbanisation, literacy, class structure and local unrest.
## Population drives manpower, taxes, production, recruitment, stability and development.

const BASE_GROWTH := 0.0045      # per turn (season) at zero pressure
const MIGRATION_RATE := 0.006
## Each province is simulated every STEP turns and moves STEP turns' worth (provinces alternate by index parity), halving the cost of the
## population pass; migration runs on even turns with double amounts.
const STEP := 2
const STEP_FAR := 8
const MIGRATE_FAR := 4   ## far countries migrate every 4th turn with 4x the amount

static func pop_cap(s: Dictionary, pid: String) -> float:
	var p: Dictionary = s["provinces"][pid]
	if not p.has("cap"):
		p["cap"] = float(p["pop"]) * 1.9
	var owner: String = p["owner"]
	var m: Dictionary = Mods.country(s, owner) if owner != "" else {}
	var pm := Mods.province(s, pid)
	var cap := float(p["cap"]) * (1.0 + float(m.get("food", 0.0)) * 0.8 + float(pm.get("pop_cap", 0.0)) + float(p["dev"]) * 0.02)
	return cap

const CLASS_WEIGHT := {"nobility": 8.0, "clergy": 5.0, "merchants": 5.0, "military": 4.0, "artisans": 2.0, "peasants": 0.7}

## Country-wide inputs of the unrest target (identical for every province of the owner). `unrest_target` computes them on demand;
## the population turn passes one cached copy per owner.
static func unrest_base(s: Dictionary, owner: String) -> Dictionary:
	var c: Dictionary = s["countries"].get(owner, {})
	if c.is_empty():
		return {}
	var m := Mods.country(s, owner)
	var hunger := (1.0 - float(c.get("food_ratio", 1.0))) * 60.0
	var sat := {}
	for cls in Const.CLASSES:
		sat[cls] = 50.0 - float(c["classes"][cls]["sat"])
	return {"c": c, "m": m, "tax": (float(c["tax_rate"]) - 0.25) * 150.0, "stab": (50.0 - float(c["stability"])) * 0.35,
		"over": float(EconomySystem.admin_capacity(s, owner)["overextension"]) * 30.0,
		"rel_mult": 6.0 * (1.0 + float(m.get("unrest_minority", 0.0)) * 5.0) * clampf(1.0 - float(m.get("religion_unity", 0.0)), 0.3, 1.0),
		"hunger": hunger, "war": float(c.get("war_exhaustion", 0.0)) * 0.3, "sat": sat, "gov": float(m.get("unrest", 0.0)) * 100.0}

## Target unrest of a province and the breakdown (for the UI).
static func unrest_target(s: Dictionary, pid: String, base: Dictionary = {}) -> Dictionary:
	var p: Dictionary = s["provinces"][pid]
	var owner: String = p["owner"]
	var parts := {}
	if base.is_empty():
		base = unrest_base(s, owner)
		if base.is_empty():
			return {"total": 0.0, "parts": parts}
	var c: Dictionary = base["c"]
	var pm := Mods.province(s, pid)
	parts["UNREST_TAX"] = base["tax"]
	parts["UNREST_STABILITY"] = base["stab"]
	parts["UNREST_OVEREXT"] = base["over"]
	if p["culture"] != c["culture"]:
		parts["UNREST_CULTURE"] = 8.0
	if p["religion"] != c["religion"]:
		parts["UNREST_RELIGION"] = base["rel_mult"]
	var conq := int(s["turn"]) - int(p.get("conquered_turn", -999))
	if conq < 24:
		parts["UNREST_CONQUEST"] = 10.0 * (1.0 - float(conq) / 24.0)
	if float(base["hunger"]) > 0.0:
		parts["UNREST_HUNGER"] = base["hunger"]
	parts["UNREST_WAR"] = base["war"]
	var cs := 0.0
	var wsum := 0.0
	var pcl: Dictionary = p["classes"]
	var sat: Dictionary = base["sat"]
	for cls in Const.CLASSES:
		var pw := float(pcl.get(cls, 0.0)) * float(CLASS_WEIGHT.get(cls, 1.0))
		cs += pw * float(sat[cls])
		wsum += pw
	parts["UNREST_CLASSES"] = cs / maxf(wsum, 0.001) * 0.45
	parts["UNREST_BUILDINGS"] = -float(pm.get("stability_local", 0.0)) * 2.0 - float(pm.get("happiness_local", 0.0)) * 1.5
	var emp := float(EconomySystem.province_calc(s, pid).get("emp", 1.0))
	if emp < 0.85:
		parts["UNREST_EMPLOYMENT"] = (0.85 - emp) * 25.0
	var garrison := 0.0
	for aid in GS.armies_at(s, pid):
		var a: Dictionary = s["armies"][aid]
		if a["owner"] == owner and not a.get("naval", false):
			garrison += UnitUtil.army_size(a)
	parts["UNREST_GARRISON"] = -minf(garrison * 1.6, 8.0)
	parts["UNREST_GOV"] = base["gov"]
	if p["controller"] != owner:
		parts["UNREST_OCCUPIED"] = 15.0
	var total := 0.0
	for k in parts:
		total += float(parts[k])
	return {"total": clampf(total, 0.0, 100.0), "parts": parts}

static func _class_weight(cls: String) -> float:
	return float(CLASS_WEIGHT.get(cls, 1.0))

static func process_turn(s: Dictionary) -> void:
	var rng := GS.rng_of(s)
	var unrest_bases := {}
	var lod: Variant = s.get("lod")
	var ltier: Dictionary = (lod as Dictionary)["tier"] if lod != null else {}
	# first pass: growth, hunger, disease, classes, unrest
	for pid in RegionScope.active_pids(s):
		var p: Dictionary = s["provinces"][pid]
		var owner: String = p["owner"]
		if owner == "" :
			continue
		var st := STEP
		if lod != null and int(ltier.get(owner, 0)) >= 2:
			st = STEP_FAR   # far dormant country (SimLod): an eighth of the passes, each moving 8 turns' worth
		if (int(Defs.province_index[pid]) + int(s["turn"])) % st != 0:
			continue
		var c: Dictionary = s["countries"].get(owner, {})
		if c.is_empty() or not c.get("alive", false):
			continue
		var m := Mods.country(s, owner)
		var pm := Mods.province(s, pid)
		var pop := float(p["pop"])
		var cap := pop_cap(s, pid)
		var happy := clampf(1.1 - float(p["unrest"]) / 120.0, 0.4, 1.1)
		var growth := BASE_GROWTH * (1.0 + float(m.get("pop_growth", 0.0)) + float(pm.get("pop_growth", 0.0))) * happy
		growth *= clampf(1.0 - pop / cap, -0.6, 1.0)
		if growth < 0.0:
			growth *= 0.6
		# hunger
		var fr := float(c.get("food_ratio", 1.0))
		if fr < 1.0:
			growth -= (1.0 - fr) * 0.05
			p["disease"] = minf(100.0, float(p["disease"]) + (1.0 - fr) * 8.0 * st)
		# disease
		var resist := clampf(float(pm.get("disease_resist", 0.0)) - float(m.get("disease", 0.0)), 0.0, 0.9)
		var d := float(p["disease"])
		var chance := 0.0035 * (0.4 + float(p["urban"]) * 4.0) * (1.0 - resist)
		if d < 1.0 and rng.chance(chance * st):
			p["disease"] = 12.0 + rng.randf() * 18.0
			if owner == s["player"]:
				GS.note(s, owner, "disaster", "NOTE_OUTBREAK", {"province": pid}, pid)
		if d > 0.5:
			growth -= d / 100.0 * 0.12 * (1.0 - resist)
			var keep := 0.82 - resist * 0.2
			if st == STEP:
				p["disease"] = maxf(0.0, d * keep * keep - 0.5 * (1.0 + keep))
			else:
				for _n in st:
					d = maxf(0.0, d * keep - 0.5)
				p["disease"] = d
		# war damage recovery
		if st == STEP:
			p["devastation"] = maxf(0.0, float(p["devastation"]) * 0.7744 - 0.0094)
		else:
			var dk := pow(0.88, float(st))
			p["devastation"] = maxf(0.0, float(p["devastation"]) * dk - 0.005 * (1.0 - dk) / 0.12)
		if p["controller"] != owner:
			growth -= 0.004
		pop = maxf(5.0, pop * (1.0 + growth) * (1.0 + growth)) if st == STEP else maxf(5.0, pop * pow(1.0 + growth, float(st)))
		p["pop"] = pop
		# urbanisation & literacy
		var dev := float(p["dev"])
		var urb_cap := 0.1 + 0.04 * dev
		p["urban"] = minf(urb_cap, float(p["urban"]) + st * (0.0006 * (0.5 + float(pm.get("trade_power", 0.0))) + 0.0002 * float(EconomySystem.province_calc(s, pid).get("ind", 0.0))))
		var lit_gain := st * 0.0004 * (1.0 + float(m.get("literacy", 0.0)) * 20.0 + float(pm.get("literacy", 0.0)) * 15.0)
		p["literacy"] = minf(0.95, float(p["literacy"]) + lit_gain)
		# natural development drift
		if float(c["stability"]) > 55.0 and pop > cap * 0.75 and float(p["devastation"]) < 0.05 and float(p["unrest"]) < 30.0:
			p["dev"] = minf(10.0, dev + 0.006 * st)
		# class structure follows development and buildings
		var u := float(p["urban"])
		var cl: Dictionary = p["classes"]
		cl["merchants"] = 0.008 + u * 0.15 + float(pm.get("merchant_share", 0.0))
		cl["artisans"] = 0.02 + u * 0.35 + float(pm.get("artisan_share", 0.0))
		cl["clergy"] = 0.015 + 0.004 * dev + float(pm.get("clergy_share", 0.0))
		cl["nobility"] = 0.02 + (0.01 if "vassals" in Defs.governments.get(c["gov"], {}).get("features", []) else 0.0)
		cl["military"] = 0.01
		var rest := 1.0 - float(cl["merchants"]) - float(cl["artisans"]) - float(cl["clergy"]) - float(cl["nobility"]) - float(cl["military"])
		cl["peasants"] = maxf(0.2, rest)
		# unrest moves towards target
		if not unrest_bases.has(owner):
			unrest_bases[owner] = unrest_base(s, owner)
		var ut := unrest_target(s, pid, unrest_bases[owner])
		p["unrest"] = clampf(lerpf(float(p["unrest"]), float(ut["total"]), 0.4 if st == STEP else SimLod.rate(0.4, st / STEP)), 0.0, 100.0)
		p["stab"] = clampf(100.0 - float(p["unrest"]), 0.0, 100.0)
	# second pass: migration between provinces of the same owner
	_migrate(s)

static func _attract(s: Dictionary, pid: String) -> float:
	var p: Dictionary = s["provinces"][pid]
	var cap := pop_cap(s, pid)
	return (100.0 - float(p["unrest"])) / 100.0 * 0.5 + float(p["dev"]) * 0.04 - float(p["pop"]) / cap * 0.6 - float(p["devastation"]) * 0.8

static func _migrate(s: Dictionary) -> void:
	if int(s["turn"]) % 2 != 0:
		return
	var moves: Array = []
	var lod: Variant = s.get("lod")
	var att := {}
	for pid in RegionScope.active_pids(s):
		att[pid] = _attract(s, pid)
	for pid in RegionScope.active_pids(s):
		var p: Dictionary = s["provinces"][pid]
		var owner: String = p["owner"]
		if owner == "" or p["controller"] != owner:
			continue
		if lod != null and int((lod as Dictionary)["tier"].get(owner, 0)) >= 2 and int(s["turn"]) % MIGRATE_FAR != 0:
			continue   # far dormant country: migrates every 4th turn (amounts below scale with it)
		var best := ""
		var ba: float = float(att[pid]) + 0.18
		for nb in Defs.neighbors(pid):
			var q: Dictionary = s["provinces"][nb]
			if q["owner"] == owner and q["controller"] == owner:
				var a: float = float(att[nb])
				if a > ba:
					ba = a
					best = nb
		if best != "":
			moves.append([pid, best, float(p["pop"]) * MIGRATION_RATE * minf(1.0, (ba - float(att[pid]) - 0.18) * 3.0 + 0.4)])
	for mv in moves:
		var src: Dictionary = s["provinces"][mv[0]]
		var dst: Dictionary = s["provinces"][mv[1]]
		var far_mult := 2.0 if lod == null or int((lod as Dictionary)["tier"].get(src["owner"], 0)) < 2 else float(MIGRATE_FAR)
		var amt := minf(float(mv[2]) * far_mult, float(src["pop"]) * 0.06)
		if float(src["pop"]) - amt < 10.0:
			continue
		src["pop"] = float(src["pop"]) - amt
		dst["pop"] = float(dst["pop"]) + amt
