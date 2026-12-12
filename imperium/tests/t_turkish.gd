extends TestCase
## Turkish quality gate: no ASCII-fied Turkish, no English titles/words in tr text, localized ruler titles,
## correct Turkish upper/lower casing and complete Turkish glyph coverage in the bundled fonts.
## Lists live in data/names/turkish_audit.json (written by tools/audit_turkish.py --write-lists).

const AUDIT_LISTS := "res://data/names/turkish_audit.json"
const TITLE_WORDS: Array[String] = ["President", "PM", "Prime", "Minister", "King", "Queen", "Chancellor", "Emperor", "Empress", "Prince",
	"Princess", "Crown", "Duke", "Grand", "Secretary", "Premier", "Taoiseach", "Supreme", "Leader", "Interim", "Acting",
	"unnamed", "uncertain", "approximate", "caretaker", "regent", "office", "Council", "elders", "chiefs", "Chiefs", "tribal", "Tribal"]
const DATA_DIRS: Array[String] = ["res://data", "res://data/scenarios", "res://data/scenarios/objectives", "res://data/events", "res://data/map", "res://data/map600"]

var _lists: Dictionary = {}

func _load_lists() -> void:
	if _lists.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(AUDIT_LISTS))
		_lists = parsed if parsed is Dictionary else {}

## Collects every Turkish text in the data tree: [source, text] for {"en","tr"} pairs and "*_tr" fields.
func _collect(node: Variant, src: String, out: Array) -> void:
	if node is Dictionary:
		var d: Dictionary = node
		if d.has("tr") and d.has("en") and d["tr"] is String:
			out.append([src, str(d["tr"])])
		for k in d:
			if str(k).ends_with("_tr") and d[k] is String:
				out.append([src + "/" + str(k), str(d[k])])
			_collect(d[k], src + "/" + str(k), out)
	elif node is Array:
		for v in node:
			_collect(v, src, out)

func _all_turkish() -> Array:
	var out: Array = []
	for dir in DATA_DIRS:
		var da := DirAccess.open(dir)
		for f in da.get_files():
			if f.ends_with(".json"):
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + f))
				if parsed != null:
					_collect(parsed, dir.trim_prefix("res://") + "/" + f, out)
	return out

func _words(s: String) -> PackedStringArray:
	var rx := RegEx.new()
	rx.compile("[A-Za-zÇĞİÖŞÜÂÎÛçğıöşüâîû]+")
	var res := PackedStringArray()
	for m in rx.search_all(s):
		res.append(m.get_string())
	return res

func _has_turkish_letter(w: String) -> bool:
	for ch in "çğıİöşüÇĞÖŞÜÂÎÛâîû":
		if w.contains(ch):
			return true
	return false

func _tr_lower(s: String) -> String:
	return s.replace("I", "ı").replace("İ", "i").to_lower()

func test_no_known_ascii_fied_turkish() -> void:
	_load_lists()
	var bad: Dictionary = _lists.get("bad_tokens", {})
	ok(bad.size() > 20, "bad-token list loaded (%d)" % bad.size())
	var texts := _all_turkish()
	ok(texts.size() > 10000, "scanned %d Turkish fields" % texts.size())
	var hits: Array = []
	for t in texts:
		for w in _words(str(t[1])):
			var lw := _tr_lower(w)
			if bad.has(lw) and not _has_turkish_letter(w):
				hits.append("%s: %s in '%s'" % [t[0], w, str(t[1]).substr(0, 60)])
	ok(hits.is_empty(), "ASCII-fied Turkish tokens: %s" % str(hits.slice(0, 6)))
	for k in Loc.strings:
		for w in _words(str(Loc.strings[k].get("tr", ""))):
			ok(_has_turkish_letter(w) or not bad.has(_tr_lower(w)), "strings.json %s has ASCII-fied '%s'" % [k, w])

func test_no_english_words_in_turkish_text() -> void:
	_load_lists()
	var stop: Array = _lists.get("english_stoplist", [])
	ok(stop.size() > 10, "stoplist loaded")
	var strong := {}
	for w in stop:
		strong[str(w).to_lower()] = true
	var rx_ph := RegEx.new()
	rx_ph.compile("\\{[^}]*\\}|[\\w/.]+\\.md")
	var hits: Array = []
	var texts := _all_turkish()
	for k in Loc.strings:
		texts.append(["strings/" + str(k), str(Loc.strings[k].get("tr", ""))])
	for t in texts:
		var clean := rx_ph.sub(str(t[1]), "", true)
		for w in _words(clean):
			if strong.has(w.to_lower()):
				hits.append("%s: '%s' in '%s'" % [t[0], w, str(t[1]).substr(0, 60)])
	ok(hits.is_empty(), "English words in Turkish text: %s" % str(hits.slice(0, 6)))

func test_ruler_titles_are_localized() -> void:
	var prev := Loc.lang
	var titles := {}
	for t in TITLE_WORDS:
		titles[t] = true
	var checked := 0
	var leaks: Array = []
	for id in Defs.all_scenarios():
		var d: Dictionary = Defs.all_scenarios()[id]
		for cid in d["countries"]:
			var c: Dictionary = d["countries"][cid]
			var names: Array = [str(c["ruler"]["name"])]
			if c.get("heir") is Dictionary:
				names.append(str(c["heir"]["name"]))
			for n in names:
				Loc.set_language("en")
				eq(Loc.person(n), n, "English keeps '%s'" % n)
				Loc.set_language("tr")
				var tr_name := Loc.person(n)
				checked += 1
				for w in _words(tr_name):
					if titles.has(w):
						leaks.append("%s/%s: '%s' -> '%s'" % [id, cid, n, tr_name])
						break
	Loc.set_language(prev)
	ok(checked > 1000, "checked %d ruler/heir names" % checked)
	ok(leaks.is_empty(), "English title/descriptor words left in Turkish ruler names (%d): %s" % [leaks.size(), str(leaks.slice(0, 6))])

func test_known_turkish_person_forms() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	var want := {
		"Kilij Arslan II": "II. Kılıç Arslan", "President Donald Trump": "Cumhurbaşkanı Donald Trump",
		"Alp Arslan": "Alp Arslan", "Malik-Shah": "Melikşah", "Mehmed II": "II. Mehmed", "Abdulhamid II": "II. Abdülhamid",
		"President Recep Tayyip Erdoğan": "Cumhurbaşkanı Recep Tayyip Erdoğan", "King Charles III (PM Keir Starmer)": "Kral III. Charles (Başbakan Keir Starmer)",
		"Supreme Leader Hibatullah Akhundzada": "Dini Lider Heybetullah Ahundzade", "Seljuk": "Selçuklu", "Ayyubid": "Eyyubî",
		"Council of Mehmed II": "II. Mehmed Konseyi", "Selim I the Grim": "I. Selim (Yavuz)",
	}
	for en in want:
		eq(Loc.person(en), want[en], "person(%s)" % en)
	eq(Loc.person("Louis the Bold"), "Cesur Louis", "generated commander epithet precedes the name")
	eq(Loc.person("Murad the Stern"), "Sert Murad", "epithet first")
	eq(Loc.person("Unknown Person"), "Unknown Person", "unknown names pass through")
	Loc.set_language("en")
	eq(Loc.person("Kilij Arslan II"), "Kilij Arslan II", "English unchanged")
	Loc.set_language(prev)

func test_turkish_case_conversion() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	eq(Loc.upper("istanbul"), "İSTANBUL", "i -> İ")
	eq(Loc.upper("ışık"), "IŞIK", "ı -> I")
	eq(Loc.upper("Kılıç Arslan"), "KILIÇ ARSLAN", "mixed")
	eq(Loc.upper("öğüşçü"), "ÖĞÜŞÇÜ", "other diacritics")
	eq(Loc.lower("İSTANBUL"), "istanbul", "İ -> i")
	eq(Loc.lower("IŞIK"), "ışık", "I -> ı")
	Loc.set_language("en")
	eq(Loc.upper("istanbul"), "ISTANBUL", "English upper is plain")
	eq(Loc.lower("ISTANBUL"), "istanbul", "English lower is plain")
	Loc.set_language(prev)

func test_fonts_cover_turkish_glyphs() -> void:
	var need := "çğıİöşüÇĞÖŞÜÂÎÛâîû"
	for path in ["Cinzel.ttf", "EBGaramond.ttf", "EBGaramond-Italic.ttf", "NotoSans.ttf"]:
		var f: FontFile = load("res://assets/fonts/" + path)
		ok(f != null, "%s loads" % path)
		if f == null:
			continue
		for ch in need:
			ok(f.has_char(ch.unicode_at(0)), "%s has glyph %s" % [path, ch])

func test_headings_use_turkish_capitals() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	var l := UI.label("Selçuklu İmparatorluğu", "Heading")
	eq(l.text, "SELÇUKLU İMPARATORLUĞU", "Cinzel heading text is upper-cased with Turkish rules")
	var body := UI.label("Selçuklu", "Small")
	eq(body.text, "Selçuklu", "body labels keep their case")
	l.free()
	body.free()
	Loc.set_language(prev)
