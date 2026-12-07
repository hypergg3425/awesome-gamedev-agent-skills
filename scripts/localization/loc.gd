extends Node
## Localization (autoload "Loc"). UI strings live in res://data/localization/strings.json as
## { "KEY": {"en": "...", "tr": "..."} }. Content definitions carry inline {"en","tr"} dictionaries.

signal language_changed(lang: String)

const LANGS: Array[String] = ["en", "tr"]
var strings: Dictionary = {}
var lang := "en"
var missing_reported: Dictionary = {}

func _ready() -> void:
	reload()
	lang = str(Settings.get_value("language"))
	Settings.changed.connect(_on_setting_changed)

func reload() -> void:
	strings.clear()
	var dir := DirAccess.open("res://data/localization")
	if dir == null:
		return
	for f in dir.get_files():
		if f.ends_with(".json"):
			var txt := FileAccess.get_file_as_string("res://data/localization/" + f)
			var parsed: Variant = JSON.parse_string(txt)
			if parsed is Dictionary:
				strings.merge(parsed, true)

func _on_setting_changed(key: String) -> void:
	if key == "language":
		set_language(str(Settings.get_value("language")))

func set_language(l: String) -> void:
	if l not in LANGS:
		l = "en"
	lang = l
	TranslationServer.set_locale(l)
	language_changed.emit(l)

## Translate a UI key. Missing keys return the key itself (and are recorded for tests).
func t(key: String) -> String:
	var e: Variant = strings.get(key)
	if e is Dictionary:
		var s: String = (e as Dictionary).get(lang, "")
		if s == "":
			s = (e as Dictionary).get("en", key)
		return s
	missing_reported[key] = true
	return key

## Translate with {name} placeholders.
func tf(key: String, params: Dictionary) -> String:
	var s := t(key)
	for k in params.keys():
		s = s.replace("{" + str(k) + "}", str(params[k]))
	return s

## Resolve an inline localized value: {"en":..,"tr":..} or plain string or key.
func tx(v: Variant) -> String:
	if v is Dictionary:
		var d: Dictionary = v
		var s: String = d.get(lang, "")
		if s == "":
			s = d.get("en", "")
		return s
	if v is String:
		return t(v) if strings.has(v) else v
	return ""

## --- Turkish-aware helpers -----------------------------------------------------------------------
const PERSON_TABLE := "res://data/names/person_tr.json"
const PERSON_PREFIX := {"Council of ": "NAME_COUNCIL_OF", "House of ": "NAME_HOUSE_OF", "Claimant of ": "NAME_CLAIMANT_OF", "Heir of ": "NAME_HEIR_OF"}
var _person: Dictionary = {}
var _person_loaded := false

## Display form of a person / dynasty / title string that scenario data and the simulation keep in English
## (e.g. "President Donald Trump", "Kilij Arslan II", "Louis the Bold"). English returns the input unchanged.
func person(en: String) -> String:
	if lang != "tr" or en == "":
		return en
	if not _person_loaded:
		_person_loaded = true
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PERSON_TABLE))
		if parsed is Dictionary:
			_person = parsed
	var hit: Variant = _person.get(en)
	if hit != null:
		return str(hit)
	for pre in PERSON_PREFIX:
		if en.begins_with(pre):
			return tf(str(PERSON_PREFIX[pre]), {"name": person(en.substr(pre.length()))})
	var i := en.rfind(" the ")
	if i > 0:
		var ep: Variant = _person.get(en.substr(i + 1))
		if ep != null:
			return "%s (%s)" % [person(en.substr(0, i)), str(ep)]
	return en

## Upper-case with Turkish i/I rules (i -> İ, ı -> I); plain to_upper() elsewhere.
func upper(s: String) -> String:
	if lang == "tr":
		return s.replace("i", "İ").replace("ı", "I").to_upper()
	return s.to_upper()

## Lower-case with Turkish rules (I -> ı, İ -> i).
func lower(s: String) -> String:
	if lang == "tr":
		return s.replace("I", "ı").replace("İ", "i").to_lower()
	return s.to_lower()

func has_key(key: String) -> bool:
	return strings.has(key)

func has_lang(key: String, l: String) -> bool:
	var e: Variant = strings.get(key)
	return e is Dictionary and str((e as Dictionary).get(l, "")) != ""
