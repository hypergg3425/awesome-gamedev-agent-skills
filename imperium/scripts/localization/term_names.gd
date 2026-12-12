class_name TermNames
extends RefCounted
## Display names assembled from Loc templates: demonyms and war names ("Greek–Turkish War" / "Yunan–Türk Savaşı").
## Data: data/names/terms_tr.json (tools/names/terms_ab.py). Simulation state keeps ids and English strings;
## everything here runs at display time only.

const TITLE_PREFIXES: Array[String] = ["Kingdom of ", "Republic of ", "Empire of ", "Principality of ", "Duchy of ", "Grand Duchy of ",
	"Sultanate of ", "Emirate of ", "Khanate of ", "Beylik of ", "County of ", "Archduchy of ", "Electorate of ", "Free City of ",
	"Confederation of ", "Federation of ", "Commonwealth of ", "State of ", "Caliphate of ", "The ", "the "]
const TERMS_PATH := "res://data/names/terms_tr.json"
static var _terms: Dictionary = {}

static func terms() -> Dictionary:
	if _terms.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TERMS_PATH))
		_terms = parsed if parsed is Dictionary else {"given": {}, "demonyms": {}}
	return _terms

## Normalised key of an English polity name: parenthesis and leading title removed.
static func base_key(en: String) -> String:
	var t := en
	var p := t.find(" (")
	if p > 0:
		t = t.substr(0, p)
	for pre in TITLE_PREFIXES:
		if t.begins_with(pre):
			t = t.substr(pre.length())
			break
	return t.strip_edges()

## Adjective form of a country for the current language; falls back to its (short) display name.
static func demonym(s: Dictionary, cid: String) -> String:
	var c: Dictionary = s["countries"].get(cid, {})
	var dem: Dictionary = terms().get("demonyms", {})
	for field in ["short", "name"]:
		var nm: Variant = c.get(field)
		if nm is Dictionary:
			var hit: Variant = dem.get(base_key(str((nm as Dictionary).get("en", ""))))
			if hit is Array:
				return str((hit as Array)[1 if Loc.lang == "tr" else 0])
	return GS.country_name(s, cid)

static func war_name(s: Dictionary, a: String, d: String) -> String:
	return Loc.tf("WAR_NAME_FMT", {"a": demonym(s, a), "b": demonym(s, d)})
