class_name OrgData
extends RefCounted
## Static definitions of international organisations and blocs (data/organizations.json). Read-only; the per-game
## membership lives in state["orgs"] (see OrgSystem). Names are inline {"en","tr"} dictionaries like every other content file.

const TYPES := ["military_alliance", "economic_union", "world_body", "trade_bloc", "regional_league"]
const DEFENCE := ["none", "consult", "binding"]
const REACH := ["border", "global"]
const BONUS_KEYS := ["trade", "morale", "diplo", "research", "tax"]
const BONUS_MAX := 0.05   ## a bloc bonus never exceeds this (validated)

static var _db: Dictionary = {}
static var _ids: Array = []

static func load_db() -> Dictionary:
	if not _db.is_empty():
		return _db
	var txt := FileAccess.get_file_as_string("res://data/organizations.json")
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary:
		for d in (parsed as Dictionary).get("orgs", []):
			_db[str(d["id"])] = d
	_ids = _db.keys()
	_ids.sort()
	return _db

static func ids() -> Array:
	load_db()
	return _ids

static func def(id: String) -> Dictionary:
	return load_db().get(id, {})

static func rules(id: String) -> Dictionary:
	return def(id).get("rules", {})

static func name_of(id: String) -> String:
	return Loc.tx(def(id).get("name", id))

static func short_of(id: String) -> String:
	return Loc.tx(def(id).get("short", def(id).get("name", id)))

static func type_of(id: String) -> String:
	return str(def(id).get("type", ""))

## Membership listed for a scenario id: {"members": [...], "approximate": bool} (empty when the scenario has none).
static func scenario_entry(id: String, scenario_id: String) -> Dictionary:
	return (def(id).get("scenarios", {}) as Dictionary).get(scenario_id, {})

## Schema problems of the data file (used by tests and tools).
static func problems() -> Array:
	var out: Array = []
	for id in ids():
		var d: Dictionary = def(id)
		if str(d.get("type", "")) not in TYPES:
			out.append("%s: bad type" % id)
		for k in ["name", "short"]:
			var n: Variant = d.get(k)
			if not (n is Dictionary) or str((n as Dictionary).get("en", "")) == "" or str((n as Dictionary).get("tr", "")) == "":
				out.append("%s: %s needs en+tr" % [id, k])
		var r: Dictionary = d.get("rules", {})
		if str(r.get("defence", "none")) not in DEFENCE or str(r.get("reach", "border")) not in REACH:
			out.append("%s: bad rules" % id)
		for k in r.get("bonus", {}):
			if k not in BONUS_KEYS or absf(float(r["bonus"][k])) > BONUS_MAX:
				out.append("%s: bad bonus %s" % [id, k])
		var diss := int(d.get("dissolved", 0))
		if diss != 0 and diss <= int(d.get("founded", 0)):
			out.append("%s: dissolved before founded" % id)
		if not (d.get("scenarios") is Dictionary):
			out.append("%s: scenarios missing" % id)
	return out
