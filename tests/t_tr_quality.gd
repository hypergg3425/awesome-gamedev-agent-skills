extends TestCase
## Turkish / English quality gate (workstream AG). Complements t_turkish / t_terms:
## * every UI string key: Turkish differs from English (proper-noun allowlist), no English stop-words, no raw keys,
##   no printf leaks, no double spaces, balanced placeholders, "%" placed per locale;
## * every {"en","tr"} pair under data/: same hygiene (prose must not equal English);
## * every literal Loc key used by scripts exists in both languages;
## * strings produced by a 15-turn run of three scenarios, in Turkish and English;
## * extra Turkish suffix-harmony, casing and plural/number cases.

const AUDIT_LISTS := "res://data/names/turkish_audit.json"
const DATA_DIRS: Array[String] = ["res://data", "res://data/scenarios", "res://data/scenarios/objectives", "res://data/events", "res://data/map", "res://data/map600"]
## Keys whose Turkish text legitimately equals the English one (loan words / proper nouns).
const SAME_OK := {"CULT_LATIN": true, "DIFF_NORMAL": true, "REL_ANIMIST": true, "REL_HINDU": true, "REL_PAGAN": true}
## English function words that never occur in Turkish prose ("her" = every, "and"/"And" = the Andes, "of" in file names are excluded).
const STOP: Array[String] = ["the", "of", "with", "for", "from", "your", "you", "will", "have", "are", "was", "were", "this", "that", "which",
	"their", "its", "been", "should", "would", "could", "into", "than", "when", "where", "while", "our", "his", "they", "them", "is", "to"]

var _rx_ph := RegEx.new()
var _rx_word := RegEx.new()
var _rx_leak := RegEx.new()
var _stop := {}

func _init() -> void:
	_rx_ph.compile("\\{[^}]*\\}|[\\w/.]+\\.(md|json|gd)")
	_rx_word.compile("[A-Za-zÇĞİÖŞÜçğıöşüâîû]+")   # compared case-sensitively: capitalised words are proper nouns ("And dağları", "Ito")
	_rx_leak.compile("%[sdf]|%\\d*\\.?\\d*[sdf]|\\bKEY_[A-Z]|\\b[A-Z][A-Z0-9]+_[A-Z0-9_]{2,}\\b|\\bnull\\b|\\{\\}")
	for w in STOP:
		_stop[w] = true

## Problems of one text: [] when clean.
func _problems(text: String, lang: String, allow_double_space: bool = false) -> Array:
	var out: Array = []
	if text.contains("  ") and not allow_double_space:
		out.append("double space")
	if text != text.strip_edges():
		out.append("leading/trailing space")
	var clean := _rx_ph.sub(text, "", true)
	if _rx_leak.search(clean) != null:
		out.append("placeholder-looking text '%s'" % _rx_leak.search(clean).get_string())
	var depth := 0
	for ch in text:
		depth += 1 if ch == "{" else (-1 if ch == "}" else 0)
		if depth < 0 or depth > 1:
			out.append("unbalanced braces")
			break
	if depth != 0 and not out.has("unbalanced braces"):
		out.append("unbalanced braces")
	if lang == "tr":
		for m in _rx_word.search_all(clean):
			if _stop.has(m.get_string()):
				out.append("English word '%s'" % m.get_string())
				break
		if text.contains("%") and RegEx.create_from_string("[\\w}]%").search(text) != null:
			out.append("percent sign after the number (Turkish writes %12)")
	return out

func test_string_table_hygiene() -> void:
	var bad: Array = []
	var same: Array = []
	for k in Loc.strings:
		var e: Dictionary = Loc.strings[k]
		var en := str(e.get("en", ""))
		var tr_s := str(e.get("tr", ""))
		for p in _problems(en, "en"):
			bad.append("%s[en]: %s" % [k, p])
		for p in _problems(tr_s, "tr"):
			bad.append("%s[tr]: %s" % [k, p])
		var en_words := _rx_word.search_all(_rx_ph.sub(en, "", true)).size()
		if en == tr_s and not SAME_OK.has(k) and en_words > 0 and not _is_proper_noun_key(k, en):
			same.append(k)
	ok(Loc.strings.size() > 1500, "string table has %d keys" % Loc.strings.size())
	ok(bad.is_empty(), "string hygiene (%d): %s" % [bad.size(), str(bad.slice(0, 8))])
	ok(same.is_empty(), "Turkish equals English (%d): %s" % [same.size(), str(same.slice(0, 8))])

## Keys that hold a single capitalised proper noun may legitimately equal the English text.
func _is_proper_noun_key(k: String, en: String) -> bool:
	return k.begins_with("NAME_") and en == en.capitalize()

func _walk_pairs(node: Variant, src: String, out: Array) -> void:
	if node is Dictionary:
		var d: Dictionary = node
		if d.has("tr") and d.has("en") and d["tr"] is String and d["en"] is String:
			out.append([src, str(d["en"]), str(d["tr"])])
		for k in d:
			if str(k).ends_with("_tr") and d[k] is String:
				var en_v: Variant = d.get(str(k).trim_suffix("_tr"))
				out.append([src + "/" + str(k), str(en_v) if en_v is String else "", str(d[k])])
			_walk_pairs(d[k], src + "/" + str(k), out)
	elif node is Array:
		for v in node:
			_walk_pairs(v, src, out)

func test_data_text_hygiene() -> void:
	var pairs: Array = []
	for dir in DATA_DIRS:
		var da := DirAccess.open(dir)
		for f in da.get_files():
			if f.ends_with(".json"):
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + f))
				if parsed != null:
					_walk_pairs(parsed, dir.trim_prefix("res://") + "/" + f, pairs)
	ok(pairs.size() > 10000, "scanned %d bilingual data texts" % pairs.size())
	var bad: Array = []
	var same: Array = []
	for p in pairs:
		var src := str(p[0])
		for q in _problems(str(p[1]), "en") + _problems(str(p[2]), "tr"):
			bad.append("%s: %s" % [src, q])
		var words := _rx_word.search_all(_rx_ph.sub(str(p[2]), "", true)).size()
		# long prose that is identical in both languages was never translated (place / person names are short or capitalised)
		if str(p[1]) == str(p[2]) and words >= 5 and not src.contains("province_names") and not src.contains("/name"):
			same.append(src)
	ok(bad.is_empty(), "data text hygiene (%d): %s" % [bad.size(), str(bad.slice(0, 8))])
	ok(same.is_empty(), "untranslated prose (%d): %s" % [same.size(), str(same.slice(0, 8))])

## Every literal key passed to Loc.t / Loc.tf in scripts, and every "reason" key, exists in both languages.
func test_literal_keys_exist_in_both_languages() -> void:
	var files: Array = []
	_walk_scripts("res://scripts", files)
	var rx := RegEx.new()
	rx.compile("Loc\\.(?:t|tf|has_key)\\(\\s*\"([A-Z][A-Z0-9_]*[A-Z0-9])\"|\"reason\"\\s*:\\s*\"([A-Z][A-Z0-9_]+)\"")
	var missing: Array = []
	var n := 0
	for f in files:
		for m in rx.search_all(FileAccess.get_file_as_string(f)):
			var key := m.get_string(1) if m.get_string(1) != "" else m.get_string(2)
			n += 1
			if not (Loc.has_lang(key, "en") and Loc.has_lang(key, "tr")):
				missing.append("%s (%s)" % [key, str(f).get_file()])
	ok(n > 800, "checked %d literal keys" % n)
	ok(missing.is_empty(), "literal keys missing in a language (%d): %s" % [missing.size(), str(missing.slice(0, 8))])

func _walk_scripts(dir: String, out: Array) -> void:
	var d := DirAccess.open(dir)
	for f in d.get_files():
		if f.ends_with(".gd"):
			out.append(dir + "/" + f)
	for sub in d.get_directories():
		_walk_scripts(dir + "/" + sub, out)

## Everything a 15-turn run shows the player, in both languages.
func _collect_run_texts(s: Dictionary) -> Array:
	var texts: Array = []
	for n in s["notes"]:
		texts.append(NoteFmt.text(s, n))
	for h in s["history"]:
		texts.append(NoteFmt.history_text(s, h))
	for wid in s["wars"]:
		texts.append(Fmt.war_name(s, s["wars"][wid]))
	for aid in s["armies"]:
		texts.append(Fmt.general_text(s["armies"][aid].get("general")))
	for cid in GS.alive_countries(s):
		var c: Dictionary = s["countries"][cid]
		texts.append(Loc.person(str(c["ruler"]["name"])))
		texts.append(GS.country_name(s, cid))
		var dyn: Variant = c.get("dyn")
		if dyn is Dictionary:
			texts.append(Loc.person(str((dyn as Dictionary).get("name", ""))))
			for r in (dyn as Dictionary).get("royals", []):
				texts.append(Loc.person(str(r["name"])))
	for ob in s["objectives"]:
		texts.append(Loc.tx(ob.get("name", "")))
		texts.append(Loc.tx(ob.get("desc", "")))
	texts.append(GS.date_string(s))
	return texts

func test_generated_text_both_languages() -> void:
	var prev := Loc.lang
	var leaks: Array = []
	var total := 0
	for sid in ["modern_world", "medieval_europe", "age_of_revolutions"]:
		if scenario(sid).is_empty():
			fail("scenario %s missing" % sid)
			continue
		for lang in ["tr", "en"]:
			Loc.set_language(lang)
			var s := new_state(sid)
			Loc.trace.clear()
			Loc.trace_enabled = true
			var errs := run_turns(s, 15)
			ok(errs.is_empty(), "%s/%s ran 15 turns" % [sid, lang])
			Loc.trace_enabled = false
			var texts := _collect_run_texts(s)
			texts.append_array(Loc.trace)
			for t in texts:
				total += 1
				for q in _problems(str(t), lang, true):
					# a quoted English name inside Turkish text is fine; only report stop-word / printf / key leaks
					leaks.append("%s/%s: %s in '%s'" % [sid, lang, q, str(t).substr(0, 60)])
	Loc.trace_enabled = false
	Loc.set_language(prev)
	ok(total > 1000, "collected %d generated texts" % total)
	ok(leaks.is_empty(), "generated text problems (%d): %s" % [leaks.size(), str(leaks.slice(0, 6))])

func test_all_events_render_in_turkish() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	var leaks: Array = []
	var n := 0
	for id in Defs.events:
		var ev: Dictionary = Defs.events[id]
		var parts: Array = [Loc.tx(ev.get("title", "")), Loc.tx(ev.get("text", ev.get("desc", "")))]
		for o in ev.get("options", []):
			parts.append(Loc.tx(o.get("name", "")))
			for fx in o.get("effects", []):
				if fx is Dictionary:
					parts.append(EventExt.describe(fx))
		for t in parts:
			n += 1
			for q in _problems(str(t), "tr"):
				leaks.append("%s: %s in '%s'" % [id, q, str(t).substr(0, 50)])
	Loc.set_language(prev)
	ok(n > 1000, "rendered %d event texts" % n)
	ok(leaks.is_empty(), "event text problems (%d): %s" % [leaks.size(), str(leaks.slice(0, 6))])

func test_event_effect_percent_is_locale_formatted() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	eq(EventExt.describe({"type": "pop_pct", "value": -5}), "Nüfus -%5", "tr population change")
	eq(EventExt.describe({"type": "province_pop_pct", "value": 10}), "Eyalet nüfusu +%10", "tr province population change")
	Loc.set_language("en")
	eq(EventExt.describe({"type": "pop_pct", "value": -5}), "Population -5%", "en population change")
	Loc.set_language(prev)

func test_extra_suffix_harmony_and_casing() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	var want := {
		["Tokyo", "loc"]: "Tokyo'da", ["Kars", "loc"]: "Kars'ta", ["Kars", "abl"]: "Kars'tan", ["Sivas", "dat"]: "Sivas'a",
		["Antep", "abl"]: "Antep'ten", ["Muş", "loc"]: "Muş'ta", ["Tunus", "gen"]: "Tunus'un", ["Hint", "pl"]: "Hint'ler",
		["Bükreş", "dat"]: "Bükreş'e", ["Kıbrıs", "gen"]: "Kıbrıs'ın", ["Roma", "abl"]: "Roma'dan", ["Köln", "abl"]: "Köln'den",
		["Çanakkale", "acc"]: "Çanakkale'yi", ["Kuzey Kore", "gen"]: "Kuzey Kore'nin", ["Birleşik Krallık", "loc"]: "Birleşik Krallık'ta",
		["Selçuklu Sultanlığı", "abl"]: "Selçuklu Sultanlığı'ndan", ["Kudüs Krallığı", "dat"]: "Kudüs Krallığı'na",
		["Bizans İmparatorluğu", "gen"]: "Bizans İmparatorluğu'nun", ["Moğol İmparatorluğu", "loc"]: "Moğol İmparatorluğu'nda",
		["Mısır", "gen"]: "Mısır'ın", ["Hindistan", "abl"]: "Hindistan'dan", ["Ayşe", "dat"]: "Ayşe'ye", ["Mehmed", "gen"]: "Mehmed'in",
		["Kosova", "acc"]: "Kosova'yı", ["Paris", "abl"]: "Paris'ten", ["Lahey", "loc"]: "Lahey'de",
	}
	for k in want:
		eq(Loc.tr_suffix(str(k[0]), str(k[1])), want[k], "%s %s" % [k[0], k[1]])
	eq(Loc.upper("Kıbrıs İmparatorluğu"), "KIBRIS İMPARATORLUĞU", "upper keeps dotted/dotless I")
	eq(Loc.upper("ilişki"), "İLİŞKİ", "i -> İ")
	eq(Loc.lower("DİPLOMASİ"), "diplomasi", "İ -> i")
	eq(Loc.lower("IŞIK"), "ışık", "I -> ı")
	Loc.set_language(prev)

## Every Turkish UI label shown in upper case (headings) must survive Loc.upper without turning i/ı into plain I/İ wrongly.
func test_turkish_headings_upper_roundtrip() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	var bad: Array = []
	for k in Loc.strings:
		var s := str(Loc.strings[k].get("tr", ""))
		if s.length() > 40 or s.contains("{"):
			continue
		var up := Loc.upper(s)
		if up.contains("i") or up.contains("ı") or (s.contains("i") and not up.contains("İ")):
			bad.append(k)
	Loc.set_language(prev)
	ok(bad.is_empty(), "Loc.upper left lower-case i/ı or lost İ (%d): %s" % [bad.size(), str(bad.slice(0, 6))])

func test_numbers_and_plurals_have_no_english_plural_forms() -> void:
	var bad: Array = []
	var rx := RegEx.new()
	rx.compile("\\w\\(s\\)|\\b1 (provinces|armies|turns|units)\\b")
	for k in Loc.strings:
		for lang in ["en", "tr"]:
			if rx.search(str(Loc.strings[k].get(lang, ""))) != null:
				bad.append("%s[%s]" % [k, lang])
	ok(bad.is_empty(), "'(s)' style plurals (%d): %s" % [bad.size(), str(bad.slice(0, 6))])

## No English epithet ("the Bold", "the Long Marches") may reach a Turkish battle report or ruler / general label.
func test_no_english_epithet_in_turkish_names() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	var names: Array = []
	for sn in PoliticsSystem.SURN:
		names.append("Aron " + str(sn))
	var n_real := 0
	for sid in Defs.all_scenarios():
		var s := new_state(str(sid))
		for cid in GS.alive_countries(s):
			if cid == "REB":
				continue
			var c: Dictionary = s["countries"][cid]
			names.append(str(c["ruler"]["name"]))
			var dyn: Variant = c.get("dyn")
			if dyn is Dictionary:
				for r in (dyn as Dictionary).get("royals", []):
					names.append(str((r as Dictionary)["name"]))
			for i in 3:
				names.append(str(Commanders.make(s, cid, 5, i == 2)["name"]))
		for aid in s["armies"]:
			var g: Variant = s["armies"][aid].get("general")
			if g is Dictionary:
				names.append(str((g as Dictionary)["name"]))
				n_real += 1
	var rx := RegEx.create_from_string("(^| )the ")
	var leaks: Array = []
	for nm in names:
		var shown := Loc.person(str(nm))
		if rx.search(shown) != null:
			leaks.append("%s -> %s" % [nm, shown])
	var rep_name := Loc.person(str(Combat.commander_info({"gen": {"name": "Hasan Pasha the Bold", "tac": 4, "traits": []}}).get("name", "")))
	ok(rep_name != "" and rx.search(rep_name) == null, "battle report commander name localised: %s" % rep_name)
	Loc.set_language(prev)
	ok(names.size() > 200, "checked %d names (%d real generals)" % [names.size(), n_real])
	ok(leaks.is_empty(), "English epithets in Turkish names (%d): %s" % [leaks.size(), str(leaks.slice(0, 8))])
