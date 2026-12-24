class_name TechEra
extends RefCounted
## Era awareness of the research tree. From 1900 on, specialisations more than SPEC_OBSOLETE_YEARS old are obsolete:
## they cannot be started and are not offered (research already under way may finish, finished ones keep their effects),
## and the research screens archive them together with finished tiers of that age ("N earlier tiers mastered").
## Scenarios starting from FLOOR_FROM_YEAR on grant every main tier (I-IV) older than FLOOR_LAG years to each country.

const OBSOLETE_FROM_YEAR := 1900
const SPEC_OBSOLETE_YEARS := 80
const FLOOR_FROM_YEAR := 1950
const FLOOR_LAG := 140
const BASE_TIERS := 4

static func year_of(s: Dictionary) -> int:
	return int(GS.date_of(s)["year"])

## A specialisation that is too old to research any more (only checked from OBSOLETE_FROM_YEAR on).
static func is_obsolete(year: int, tid: String) -> bool:
	var t: Dictionary = Defs.techs.get(tid, {})
	return year >= OBSOLETE_FROM_YEAR and bool(t.get("spec", false)) and int(t.get("era_year", 0)) < year - SPEC_OBSOLETE_YEARS

## Hidden from the research screens: obsolete specialisations and finished technologies of that age.
static func is_archived(year: int, c: Dictionary, tid: String) -> bool:
	if year < OBSOLETE_FROM_YEAR:
		return false
	var t: Dictionary = Defs.techs.get(tid, {})
	if t.is_empty() or int(t.get("era_year", 0)) >= year - SPEC_OBSOLETE_YEARS:
		return false
	return bool(c["researched"].has(tid)) or is_obsolete(year, tid)

## Grants the missing main tiers older than FLOOR_LAG years (scenarios from FLOOR_FROM_YEAR). Returns how many were granted.
static func apply_floor(s: Dictionary, cid: String) -> int:
	var year := year_of(s)
	var c: Dictionary = s["countries"].get(cid, {})
	if year < FLOOR_FROM_YEAR or c.is_empty() or bool(c.get("native", false)) or cid == "REB":
		return 0
	var n := 0
	for line in Defs.tech_lines:
		for lv in range(1, BASE_TIERS + 1):
			var tid := "%s_%d" % [line, lv]
			var t: Dictionary = Defs.techs.get(tid, {})
			if t.is_empty() or int(t["era_year"]) >= year - FLOOR_LAG:
				break
			if not c["researched"].has(tid):
				TechSystem.grant(s, cid, tid)
				n += 1
	return n

## Save migration: modern saves made before the floor existed get the old tiers. Research in progress is untouched.
static func migrate(s: Dictionary) -> void:
	var had_cache := s.has("_c")
	if not had_cache:
		s["_c"] = {}
	for cid in s.get("countries", {}):
		var c: Variant = s["countries"][cid]
		if c is Dictionary and c.get("researched") is Dictionary and c.get("tech_level") is Dictionary:
			apply_floor(s, cid)
	if not had_cache:
		s.erase("_c")
