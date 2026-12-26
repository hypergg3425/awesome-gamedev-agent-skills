class_name ArmyOverview
extends RefCounted
## Pure data of the army overview sheet: one row per own army / fleet with the facts a player scans (name, place, strength,
## commander, morale, supply, status, type), plus the filter and sort rules. No nodes: used by the sheet and by the tests.
## Filter dictionary: {kind: all|land|naval, status: all|idle|moving|transit|besieging|at_sea, cmd: any|with|none, q: text, desc: bool}.

const KINDS := ["all", "land", "naval"]
const STATUSES := ["all", "idle", "moving", "transit", "besieging", "at_sea"]
const COMMANDERS := ["any", "with", "none"]

static func default_filter() -> Dictionary:
	return {"kind": "all", "status": "all", "cmd": "any", "q": "", "desc": true}

## Status of one force: in_transit (between lands) / besieging / at_sea (fleet) / moving (orders set) / idle.
static func status_of(s: Dictionary, a: Dictionary) -> String:
	if a.get("transit") != null:
		return "transit"
	if not (a["path"] as Array).is_empty():
		return "moving"
	var loc := str(a["loc"])
	var p: Dictionary = s["provinces"].get(loc, {})
	if not p.is_empty() and p.get("siege") != null and str((p["siege"] as Dictionary).get("by", "")) == str(a["owner"]):
		return "besieging"
	if bool(a.get("naval", false)):
		return "at_sea"
	return "idle"

## Place used to focus the map: the current land, or the land a marching force left.
static func focus_pid(a: Dictionary) -> String:
	var loc := str(a["loc"])
	return loc if loc != "" else str(a.get("prev_loc", ""))

static func row_of(s: Dictionary, a: Dictionary) -> Dictionary:
	var g: Variant = a.get("general")
	var loc := str(a["loc"])
	var pid := focus_pid(a)
	var region := str(Defs.provinces.get(pid, {}).get("subregion", ""))
	return {"id": str(a["id"]), "naval": bool(a.get("naval", false)), "name": ArmyInfo.title(a), "loc": loc, "pid": pid,
		"place": Defs.province_name(loc) if loc != "" else (Loc.t("MIL_AT_SEA") if bool(a.get("naval", false)) else Loc.t("OVW_ST_TRANSIT")),
		"region": region, "strength": UnitUtil.army_size(a), "commander": "" if g == null else Loc.person(str((g as Dictionary)["name"])),
		"has_cmd": g != null, "morale": float(a["morale"]), "supply": float(a.get("supply", 1.0)), "status": status_of(s, a)}

static func all_rows(s: Dictionary, cid: String) -> Array:
	var out: Array = []
	for aid in GS.armies_of(s, cid):
		out.append(row_of(s, s["armies"][aid]))
	return out

static func matches(r: Dictionary, f: Dictionary) -> bool:
	var kind := str(f.get("kind", "all"))
	if (kind == "land" and bool(r["naval"])) or (kind == "naval" and not bool(r["naval"])):
		return false
	var st := str(f.get("status", "all"))
	if st != "all" and st != str(r["status"]):
		return false
	var cm := str(f.get("cmd", "any"))
	if (cm == "with" and not bool(r["has_cmd"])) or (cm == "none" and bool(r["has_cmd"])):
		return false
	var q := CountryList.fold(str(f.get("q", "")))
	if q != "":
		var hay := CountryList.fold("%s %s %s %s" % [r["name"], r["place"], r["region"], r["commander"]])
		if not hay.contains(q):
			return false
	return true

## Filtered rows sorted by strength (desc by default); ties break on natural id order so the list is stable.
static func query(s: Dictionary, cid: String, f: Dictionary) -> Array:
	var out: Array = []
	for r in all_rows(s, cid):
		if matches(r, f):
			out.append(r)
	var desc := bool(f.get("desc", true))
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		var sx := float(x["strength"])
		var sy := float(y["strength"])
		if absf(sx - sy) > 0.0001:
			return sx > sy if desc else sx < sy
		return str(x["id"]).naturalnocasecmp_to(str(y["id"])) < 0)
	return out

static func total_strength(rows: Array) -> float:
	var t := 0.0
	for r in rows:
		t += float(r["strength"])
	return t

static func cycle(list: Array, cur: String) -> String:
	return str(list[(list.find(cur) + 1) % list.size()])
