extends Node
## Localization (autoload "Loc"). UI strings live in res://data/localization/strings.json as
## { "KEY": {"en": "...", "tr": "..."} }. Content definitions carry inline {"en","tr"} dictionaries.

signal language_changed(lang: String)

const LANGS: Array[String] = ["en", "tr"]
var strings: Dictionary = {}
var lang := "en"
var missing_reported: Dictionary = {}
## Test hook: when enabled every string produced by t()/tf()/tx() is appended to [trace].
var trace_enabled := false
var trace: Array[String] = []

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
		if trace_enabled:
			trace.append(s)
		return s
	missing_reported[key] = true
	return key

## Translate with {name} placeholders.
## "{name:dat}" inserts a proper noun with its Turkish case suffix (gen, dat, acc, loc, abl); English ignores the case.
func tf(key: String, params: Dictionary) -> String:
	var s := t(key)
	if trace_enabled and not trace.is_empty():
		trace.pop_back()
	s = fill(s, params)
	if trace_enabled:
		trace.append(s)
	return s

## Substitute {name} and {name:case} placeholders of [text] from [params].
func fill(text: String, params: Dictionary) -> String:
	var s := text
	for k in params.keys():
		var v := str(params[k])
		if s.contains("{" + str(k) + ":"):
			for cs in TrGrammar.CASES:
				s = s.replace("{%s:%s}" % [k, cs], tr_suffix(v, cs))
		s = s.replace("{" + str(k) + "}", v)
	return s

## Proper noun with the Turkish case suffix and apostrophe in tr ("Fransa'nın"); unchanged in other languages.
## case_id: gen | dat | acc | loc | abl (long forms genitive/dative/... are accepted).
func tr_suffix(name: String, case_id: String) -> String:
	if lang != "tr":
		return name
	var short := case_id
	for k in TrGrammar.CASES:
		if TrGrammar.CASES[k] == case_id:
			short = k
	return TrGrammar.apply(name, short)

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
	var terms: Dictionary = TermNames.terms()
	var named: Variant = (terms.get("persons", {}) as Dictionary).get(en)
	if named != null:
		return str(named)
	for pre in PERSON_PREFIX:
		if en.begins_with(pre):
			return tf(str(PERSON_PREFIX[pre]), {"name": person(en.substr(pre.length()))})
	# "Murad the Stern" -> "Sert Murad": Turkish epithets precede the name.
	var i := en.rfind(" the ")
	if i > 0:
		var ep: Variant = _person.get(en.substr(i + 1))
		if ep != null:
			return "%s %s" % [str(ep), person(en.substr(0, i))]
	# "Duke of Brunswick" -> "Braunschweig Dükü"
	var tsuf: Dictionary = terms.get("title_suffix", {})
	for pre in tsuf:
		if en.begins_with(pre):
			return person(en.substr(pre.length())) + str(tsuf[pre])
	# "Admiral Federico Gravina" -> "Amiral Federico Gravina"
	var titles: Dictionary = terms.get("titles", {})
	for pre in titles:
		if en.begins_with(pre) and str(titles[pre]) != "":
			return str(titles[pre]) + person(en.substr(pre.length()))
	# "Louis of Hungary" -> "Louis (Macaristan)"
	i = en.find(" of ")
	if i > 0:
		return "%s (%s)" % [person(en.substr(0, i)), person(en.substr(i + 4))]
	var given: Dictionary = terms.get("given", {})
	if given.has(en):
		return str(given[en])
	# regnal number: "Henry II" -> "II. Henry"
	i = en.rfind(" ")
	if i > 0 and _is_roman(en.substr(i + 1)):
		return "%s. %s" % [en.substr(i + 1), person(en.substr(0, i))]
	return en

func _is_roman(w: String) -> bool:
	if w == "":
		return false
	for ch in w:
		if not (ch in "IVXLCDM"):
			return false
	return true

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
