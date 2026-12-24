class_name UnitEraAudit
extends RefCounted
## Enumerates what each country of a built scenario state can recruit and flags era anomalies (used by t_unit_eras).
## Kinds: early (introduced decades after the scenario year), late (past its year_max), region (culture or country
## gated unit offered without the entitlement), hidden_obsolete (information: a better unit of its upgrade chain is
## available, so the recruit list hides it).

static func audit_state(s: Dictionary) -> Array:
	var out: Array = []
	var year := int(GS.date_of(s)["year"])
	for cid in s["countries"]:
		var c: Dictionary = s["countries"][cid]
		if not c.get("alive", false):
			continue
		var listed := UnitUtil.recruit_list(s, cid)
		for uid in UnitUtil.available_units(s, cid):
			var u: Dictionary = Defs.units[uid]
			var intro := UnitUtil.intro_year(uid)
			if intro > year + UnitUtil.EARLY_SLACK:
				out.append({"kind": "early", "cid": cid, "uid": uid, "detail": "intro %d, year %d" % [intro, year]})
			if u.has("year_max") and year > int(u["year_max"]):
				out.append({"kind": "late", "cid": cid, "uid": uid, "detail": "year_max %d, year %d" % [int(u["year_max"]), year]})
			if not (uid in listed):
				out.append({"kind": "hidden_obsolete", "cid": cid, "uid": uid, "detail": UnitUtil.superseded_by(s, cid, uid)})
				continue
			var cults: Array = u.get("cultures", [])
			var ctrs: Array = u.get("countries", [])
			if (not ctrs.is_empty() and not (uid in c.get("special_units", []))) or (not cults.is_empty() and not (str(c.get("culture", "")) in cults) and not (uid in c.get("special_units", []))):
				out.append({"kind": "region", "cid": cid, "uid": uid, "detail": "culture %s" % c.get("culture", "")})
	return out

## Research anomalies of a built state: obsolete specialisations or finished-long-ago main tiers still on offer, and archaic
## doctrines still adoptable. Kinds: obsolete_spec, obsolete_tier, obsolete_doctrine.
static func audit_research(s: Dictionary) -> Array:
	var out: Array = []
	var year := TechEra.year_of(s)
	for cid in s["countries"]:
		var c: Dictionary = s["countries"][cid]
		if not c.get("alive", false) or bool(c.get("native", false)) or cid == "REB":
			continue
		for tid in TechSystem.available(s, cid):
			var t: Dictionary = Defs.techs[tid]
			if TechEra.is_obsolete(year, tid):
				out.append({"kind": "obsolete_spec", "cid": cid, "uid": tid, "detail": "era_year %d, year %d" % [int(t["era_year"]), year]})
			elif year >= TechEra.FLOOR_FROM_YEAR and not bool(t.get("spec", false)) and int(t["level"]) <= TechEra.BASE_TIERS and int(t["era_year"]) < year - TechEra.FLOOR_LAG:
				out.append({"kind": "obsolete_tier", "cid": cid, "uid": tid, "detail": "era_year %d, year %d" % [int(t["era_year"]), year]})
		for slot in DoctrineSystem.SLOTS:
			for did in DoctrineSystem.available(s, cid, slot):
				if DoctrineSystem.is_obsolete(s, did):
					out.append({"kind": "obsolete_doctrine", "cid": cid, "uid": did, "detail": "year %d" % year})
	return out

## Counts per kind and per (kind, unit) for a list of anomalies.
static func summarize(anoms: Array) -> Dictionary:
	var by: Dictionary = {}
	for a in anoms:
		var k := "%s:%s" % [a["kind"], a["uid"]]
		by[k] = int(by.get(k, 0)) + 1
	return by
