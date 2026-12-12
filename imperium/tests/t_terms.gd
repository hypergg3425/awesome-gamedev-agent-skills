extends TestCase
## Terminology workstream: Turkish case-suffix helper, glossary consistency (banned synonyms), demonyms and war names,
## generated-character name localisation, locale-aware numbers / percent / dates, and an English-leak scan over every
## string a 12-turn scenario run really produces in Turkish (Loc.trace hook).

const GLOSSARY := "res://data/glossary.json"
const AUDIT_LISTS := "res://data/names/turkish_audit.json"
const CASE_ORDER: Array[String] = ["gen", "dat", "acc", "loc", "abl"]

## name -> [genitive, dative, accusative, locative, ablative]
const SUFFIX_TABLE := {
	"Fransa": ["Fransa'nın", "Fransa'ya", "Fransa'yı", "Fransa'da", "Fransa'dan"],
	"İngiltere": ["İngiltere'nin", "İngiltere'ye", "İngiltere'yi", "İngiltere'de", "İngiltere'den"],
	"Almanya": ["Almanya'nın", "Almanya'ya", "Almanya'yı", "Almanya'da", "Almanya'dan"],
	"İspanya": ["İspanya'nın", "İspanya'ya", "İspanya'yı", "İspanya'da", "İspanya'dan"],
	"İtalya": ["İtalya'nın", "İtalya'ya", "İtalya'yı", "İtalya'da", "İtalya'dan"],
	"Rusya": ["Rusya'nın", "Rusya'ya", "Rusya'yı", "Rusya'da", "Rusya'dan"],
	"Yunanistan": ["Yunanistan'ın", "Yunanistan'a", "Yunanistan'ı", "Yunanistan'da", "Yunanistan'dan"],
	"Bulgaristan": ["Bulgaristan'ın", "Bulgaristan'a", "Bulgaristan'ı", "Bulgaristan'da", "Bulgaristan'dan"],
	"Sırbistan": ["Sırbistan'ın", "Sırbistan'a", "Sırbistan'ı", "Sırbistan'da", "Sırbistan'dan"],
	"Macaristan": ["Macaristan'ın", "Macaristan'a", "Macaristan'ı", "Macaristan'da", "Macaristan'dan"],
	"Polonya": ["Polonya'nın", "Polonya'ya", "Polonya'yı", "Polonya'da", "Polonya'dan"],
	"Avusturya": ["Avusturya'nın", "Avusturya'ya", "Avusturya'yı", "Avusturya'da", "Avusturya'dan"],
	"İsveç": ["İsveç'in", "İsveç'e", "İsveç'i", "İsveç'te", "İsveç'ten"],
	"Norveç": ["Norveç'in", "Norveç'e", "Norveç'i", "Norveç'te", "Norveç'ten"],
	"Danimarka": ["Danimarka'nın", "Danimarka'ya", "Danimarka'yı", "Danimarka'da", "Danimarka'dan"],
	"Hollanda": ["Hollanda'nın", "Hollanda'ya", "Hollanda'yı", "Hollanda'da", "Hollanda'dan"],
	"Belçika": ["Belçika'nın", "Belçika'ya", "Belçika'yı", "Belçika'da", "Belçika'dan"],
	"Portekiz": ["Portekiz'in", "Portekiz'e", "Portekiz'i", "Portekiz'de", "Portekiz'den"],
	"Türkiye": ["Türkiye'nin", "Türkiye'ye", "Türkiye'yi", "Türkiye'de", "Türkiye'den"],
	"Gürcistan": ["Gürcistan'ın", "Gürcistan'a", "Gürcistan'ı", "Gürcistan'da", "Gürcistan'dan"],
	"Ermenistan": ["Ermenistan'ın", "Ermenistan'a", "Ermenistan'ı", "Ermenistan'da", "Ermenistan'dan"],
	"Azerbaycan": ["Azerbaycan'ın", "Azerbaycan'a", "Azerbaycan'ı", "Azerbaycan'da", "Azerbaycan'dan"],
	"Çin": ["Çin'in", "Çin'e", "Çin'i", "Çin'de", "Çin'den"],
	"Japonya": ["Japonya'nın", "Japonya'ya", "Japonya'yı", "Japonya'da", "Japonya'dan"],
	"Hindistan": ["Hindistan'ın", "Hindistan'a", "Hindistan'ı", "Hindistan'da", "Hindistan'dan"],
	"Mısır": ["Mısır'ın", "Mısır'a", "Mısır'ı", "Mısır'da", "Mısır'dan"],
	"Irak": ["Irak'ın", "Irak'a", "Irak'ı", "Irak'ta", "Irak'tan"],
	"İran": ["İran'ın", "İran'a", "İran'ı", "İran'da", "İran'dan"],
	"Suriye": ["Suriye'nin", "Suriye'ye", "Suriye'yi", "Suriye'de", "Suriye'den"],
	"Brezilya": ["Brezilya'nın", "Brezilya'ya", "Brezilya'yı", "Brezilya'da", "Brezilya'dan"],
	"Arjantin": ["Arjantin'in", "Arjantin'e", "Arjantin'i", "Arjantin'de", "Arjantin'den"],
	"Meksika": ["Meksika'nın", "Meksika'ya", "Meksika'yı", "Meksika'da", "Meksika'dan"],
	"Kanada": ["Kanada'nın", "Kanada'ya", "Kanada'yı", "Kanada'da", "Kanada'dan"],
	"Peru": ["Peru'nun", "Peru'ya", "Peru'yu", "Peru'da", "Peru'dan"],
	"Şili": ["Şili'nin", "Şili'ye", "Şili'yi", "Şili'de", "Şili'den"],
	"Küba": ["Küba'nın", "Küba'ya", "Küba'yı", "Küba'da", "Küba'dan"],
	"Haiti": ["Haiti'nin", "Haiti'ye", "Haiti'yi", "Haiti'de", "Haiti'den"],
	"Etiyopya": ["Etiyopya'nın", "Etiyopya'ya", "Etiyopya'yı", "Etiyopya'da", "Etiyopya'dan"],
	"Kenya": ["Kenya'nın", "Kenya'ya", "Kenya'yı", "Kenya'da", "Kenya'dan"],
	"İstanbul": ["İstanbul'un", "İstanbul'a", "İstanbul'u", "İstanbul'da", "İstanbul'dan"],
	"Ankara": ["Ankara'nın", "Ankara'ya", "Ankara'yı", "Ankara'da", "Ankara'dan"],
	"İzmir": ["İzmir'in", "İzmir'e", "İzmir'i", "İzmir'de", "İzmir'den"],
	"Bursa": ["Bursa'nın", "Bursa'ya", "Bursa'yı", "Bursa'da", "Bursa'dan"],
	"Konya": ["Konya'nın", "Konya'ya", "Konya'yı", "Konya'da", "Konya'dan"],
	"Trabzon": ["Trabzon'un", "Trabzon'a", "Trabzon'u", "Trabzon'da", "Trabzon'dan"],
	"Edirne": ["Edirne'nin", "Edirne'ye", "Edirne'yi", "Edirne'de", "Edirne'den"],
	"Paris": ["Paris'in", "Paris'e", "Paris'i", "Paris'te", "Paris'ten"],
	"Londra": ["Londra'nın", "Londra'ya", "Londra'yı", "Londra'da", "Londra'dan"],
	"Roma": ["Roma'nın", "Roma'ya", "Roma'yı", "Roma'da", "Roma'dan"],
	"Berlin": ["Berlin'in", "Berlin'e", "Berlin'i", "Berlin'de", "Berlin'den"],
	"Madrid": ["Madrid'in", "Madrid'e", "Madrid'i", "Madrid'de", "Madrid'den"],
	"Viyana": ["Viyana'nın", "Viyana'ya", "Viyana'yı", "Viyana'da", "Viyana'dan"],
	"Moskova": ["Moskova'nın", "Moskova'ya", "Moskova'yı", "Moskova'da", "Moskova'dan"],
	"Atina": ["Atina'nın", "Atina'ya", "Atina'yı", "Atina'da", "Atina'dan"],
	"Sofya": ["Sofya'nın", "Sofya'ya", "Sofya'yı", "Sofya'da", "Sofya'dan"],
	"Belgrad": ["Belgrad'ın", "Belgrad'a", "Belgrad'ı", "Belgrad'da", "Belgrad'dan"],
	"Budapeşte": ["Budapeşte'nin", "Budapeşte'ye", "Budapeşte'yi", "Budapeşte'de", "Budapeşte'den"],
	"Prag": ["Prag'ın", "Prag'a", "Prag'ı", "Prag'da", "Prag'dan"],
	"Varşova": ["Varşova'nın", "Varşova'ya", "Varşova'yı", "Varşova'da", "Varşova'dan"],
	"Kudüs": ["Kudüs'ün", "Kudüs'e", "Kudüs'ü", "Kudüs'te", "Kudüs'ten"],
	"Şam": ["Şam'ın", "Şam'a", "Şam'ı", "Şam'da", "Şam'dan"],
	"Halep": ["Halep'in", "Halep'e", "Halep'i", "Halep'te", "Halep'ten"],
	"Bağdat": ["Bağdat'ın", "Bağdat'a", "Bağdat'ı", "Bağdat'ta", "Bağdat'tan"],
	"Kahire": ["Kahire'nin", "Kahire'ye", "Kahire'yi", "Kahire'de", "Kahire'den"],
	"Tahran": ["Tahran'ın", "Tahran'a", "Tahran'ı", "Tahran'da", "Tahran'dan"],
	"Tebriz": ["Tebriz'in", "Tebriz'e", "Tebriz'i", "Tebriz'de", "Tebriz'den"],
	"Kabil": ["Kabil'in", "Kabil'e", "Kabil'i", "Kabil'de", "Kabil'den"],
	"Pekin": ["Pekin'in", "Pekin'e", "Pekin'i", "Pekin'de", "Pekin'den"],
	"Tokyo": ["Tokyo'nun", "Tokyo'ya", "Tokyo'yu", "Tokyo'da", "Tokyo'dan"],
	"Oslo": ["Oslo'nun", "Oslo'ya", "Oslo'yu", "Oslo'da", "Oslo'dan"],
	"Lizbon": ["Lizbon'un", "Lizbon'a", "Lizbon'u", "Lizbon'da", "Lizbon'dan"],
	"Venedik": ["Venedik'in", "Venedik'e", "Venedik'i", "Venedik'te", "Venedik'ten"],
	"Cenova": ["Cenova'nın", "Cenova'ya", "Cenova'yı", "Cenova'da", "Cenova'dan"],
	"Floransa": ["Floransa'nın", "Floransa'ya", "Floransa'yı", "Floransa'da", "Floransa'dan"],
	"Milano": ["Milano'nun", "Milano'ya", "Milano'yu", "Milano'da", "Milano'dan"],
	"Napoli": ["Napoli'nin", "Napoli'ye", "Napoli'yi", "Napoli'de", "Napoli'den"],
	"Bükreş": ["Bükreş'in", "Bükreş'e", "Bükreş'i", "Bükreş'te", "Bükreş'ten"],
	"Osmanlı": ["Osmanlı'nın", "Osmanlı'ya", "Osmanlı'yı", "Osmanlı'da", "Osmanlı'dan"],
	"Bizans": ["Bizans'ın", "Bizans'a", "Bizans'ı", "Bizans'ta", "Bizans'tan"],
	"Osmanlı İmparatorluğu": ["Osmanlı İmparatorluğu'nun", "Osmanlı İmparatorluğu'na", "Osmanlı İmparatorluğu'nu", "Osmanlı İmparatorluğu'nda", "Osmanlı İmparatorluğu'ndan"],
	"Fransa Krallığı": ["Fransa Krallığı'nın", "Fransa Krallığı'na", "Fransa Krallığı'nı", "Fransa Krallığı'nda", "Fransa Krallığı'ndan"],
	"Memlük Sultanlığı": ["Memlük Sultanlığı'nın", "Memlük Sultanlığı'na", "Memlük Sultanlığı'nı", "Memlük Sultanlığı'nda", "Memlük Sultanlığı'ndan"],
	"Venedik Cumhuriyeti": ["Venedik Cumhuriyeti'nin", "Venedik Cumhuriyeti'ne", "Venedik Cumhuriyeti'ni", "Venedik Cumhuriyeti'nde", "Venedik Cumhuriyeti'nden"],
	"Altın Orda": ["Altın Orda'nın", "Altın Orda'ya", "Altın Orda'yı", "Altın Orda'da", "Altın Orda'dan"],
	"Selçuklu Devleti": ["Selçuklu Devleti'nin", "Selçuklu Devleti'ne", "Selçuklu Devleti'ni", "Selçuklu Devleti'nde", "Selçuklu Devleti'nden"],
	"Louis": ["Louis'nin", "Louis'ye", "Louis'yi", "Louis'de", "Louis'den"],
	"Sert Murad": ["Sert Murad'ın", "Sert Murad'a", "Sert Murad'ı", "Sert Murad'da", "Sert Murad'dan"],
	"Mehmed": ["Mehmed'in", "Mehmed'e", "Mehmed'i", "Mehmed'de", "Mehmed'den"],
	"Süleyman": ["Süleyman'ın", "Süleyman'a", "Süleyman'ı", "Süleyman'da", "Süleyman'dan"],
	"Ayşe": ["Ayşe'nin", "Ayşe'ye", "Ayşe'yi", "Ayşe'de", "Ayşe'den"],
	"NATO": ["NATO'nun", "NATO'ya", "NATO'yu", "NATO'da", "NATO'dan"],
	"ABD": ["ABD'nin", "ABD'ye", "ABD'yi", "ABD'de", "ABD'den"],
	"BM": ["BM'nin", "BM'ye", "BM'yi", "BM'de", "BM'den"],
}

func _prev_lang() -> String:
	return Loc.lang

func test_suffix_table() -> void:
	var prev := _prev_lang()
	Loc.set_language("tr")
	ok(SUFFIX_TABLE.size() >= 80, "suffix table has %d names" % SUFFIX_TABLE.size())
	for name in SUFFIX_TABLE:
		var want: Array = SUFFIX_TABLE[name]
		for i in CASE_ORDER.size():
			eq(Loc.tr_suffix(name, CASE_ORDER[i]), want[i], "%s %s" % [name, CASE_ORDER[i]])
	eq(Loc.tr_suffix("Fransa", "ablative"), "Fransa'dan", "long case names are accepted")
	eq(TrGrammar.apply("konsey", "gen", false), "konseyin", "common noun without apostrophe")
	Loc.set_language("en")
	eq(Loc.tr_suffix("France", "gen"), "France", "English keeps the bare name")
	Loc.set_language("tr")
	eq(Loc.tf("HIST_WAR_DECLARED", {"other": "Fransa", "cb": "x"}), "Fransa'ya savaş ilan edildi (x).", "template with {other:dat}")
	eq(Loc.tf("HIST_WAR_DECLARED", {"other": "Yunanistan", "cb": "x"}), "Yunanistan'a savaş ilan edildi (x).", "harmony differs per name")
	eq(Loc.tf("NOTE_CIVIL_WAR_ABROAD", {"country": "Paris"}), "Paris'te iç savaş çıktı.", "voiceless consonant -> te")
	Loc.set_language(prev)

func test_event_text_has_no_fixed_suffix_after_placeholder() -> void:
	var rx := RegEx.new()
	rx.compile("\\{(country|other|ruler|province)\\}'[a-zçğıöşü]+")
	var bad: Array = []
	for k in Loc.strings:
		if rx.search(str(Loc.strings[k].get("tr", ""))) != null:
			bad.append(k)
	for id in Defs.events:
		var m := rx.search(_event_turkish(id))
		if m != null:
			bad.append("%s: %s" % [id, m.get_string()])
	ok(bad.is_empty(), "fixed-harmony suffix glued to a name placeholder (use {name:case}): %s" % str(bad.slice(0, 5)))

## All Turkish strings of one event definition joined together (the English side is free prose).
func _event_turkish(id: String) -> String:
	var out: Array = []
	_collect_tr(Defs.events[id], out)
	return "\n".join(out)

func _collect_tr(node: Variant, out: Array) -> void:
	if node is Dictionary:
		var d: Dictionary = node
		if d.has("tr") and d["tr"] is String:
			out.append(d["tr"])
		for k in d:
			if str(k).ends_with("_tr") and d[k] is String:
				out.append(d[k])
			_collect_tr(d[k], out)
	elif node is Array:
		for v in node:
			_collect_tr(v, out)

func _trl(s: String) -> String:
	return s.replace("I", "ı").replace("İ", "i").to_lower()

func test_glossary_banned_synonyms() -> void:
	var g: Variant = JSON.parse_string(FileAccess.get_file_as_string(GLOSSARY))
	ok(g is Dictionary and (g as Dictionary).get("terms", []).size() >= 90, "glossary loaded")
	var terms: Array = (g as Dictionary).get("terms", [])
	var pl := "[a-zçğıöşüâîûïéèêëáàäôóñ]"
	var checks: Array = []
	for t in terms:
		ok(str(t["en"]) != "" and str(t["tr"]) != "", "glossary %s has en+tr" % str(t["id"]))
		for kind in ["en", "tr"]:
			for frag in t["banned_" + kind]:
				var rx := RegEx.new()
				rx.compile("(?<!%s)(?:%s)(?!%s)" % [pl, str(frag).replace("\\p{L}", pl), pl])
				checks.append([str(t["id"]), kind, rx, bool(t.get("tr_ui_only", false))])
	var hits: Array = []
	for k in Loc.strings:
		var e: Dictionary = Loc.strings[k]
		var en_l := str(e.get("en", "")).to_lower()
		var tr_l := _trl(str(e.get("tr", "")))
		for c in checks:
			var rx: RegEx = c[2]
			if rx.search(en_l if c[1] == "en" else tr_l) != null:
				hits.append("%s [%s/%s]" % [k, c[0], c[1]])
	ok(hits.is_empty(), "banned synonyms in strings.json (%d): %s" % [hits.size(), str(hits.slice(0, 8))])
	# TR bans also hold for events / scenarios / techs (EN narrative is free prose)
	var data_hits: Array = []
	for id in Defs.events:
		var txt := _trl(_event_turkish(id))
		for c in checks:
			if c[1] == "tr" and not c[3] and (c[2] as RegEx).search(txt) != null:
				data_hits.append("%s [%s]" % [id, c[0]])
	ok(data_hits.is_empty(), "banned Turkish synonyms in events (%d): %s" % [data_hits.size(), str(data_hits.slice(0, 8))])

func test_glossary_terms_are_used() -> void:
	var want := {"HUD_PRESTIGE": "Prestij", "MOD_FORT_LEVEL": "Kale seviyesi", "DIPLO_OVERLORD": "Egemen", "RES_MANPOWER": "İnsan gücü"}
	var prev := Loc.lang
	Loc.set_language("tr")
	for k in want:
		eq(Loc.t(k), want[k], "TR term for %s" % k)
	Loc.set_language("en")
	eq(Loc.t("MOD_FORT_LEVEL"), "Fort level", "EN fort level")
	Loc.set_language(prev)

func test_demonyms_and_war_names() -> void:
	var terms: Dictionary = TermNames.terms()
	var dem: Dictionary = terms["demonyms"]
	ok(dem.size() >= 200, "demonym table has %d polities" % dem.size())
	for k in dem:
		ok(str(dem[k][0]) != "" and str(dem[k][1]) != "", "demonym %s has en+tr" % k)
	var prev := Loc.lang
	var s := new_state("modern_world")
	var covered := 0
	var total := 0
	for cid in s["countries"]:
		if str(cid).begins_with("NAT_") or cid == "REB":
			continue
		total += 1
		var nm: Dictionary = s["countries"][cid]["name"]
		if dem.has(TermNames.base_key(str(nm["en"]))):
			covered += 1
	ok(float(covered) / float(maxi(total, 1)) > 0.9, "modern_world demonym coverage %d/%d" % [covered, total])
	for sc in ["early_modern", "third_crusade", "world_conquest"]:
		var s2 := new_state(sc)
		var c2 := 0
		var t2 := 0
		for cid in s2["countries"]:
			if str(cid).begins_with("NAT_") or cid == "REB":
				continue
			t2 += 1
			if dem.has(TermNames.base_key(str(s2["countries"][cid]["name"]["en"]))) or dem.has(TermNames.base_key(str(s2["countries"][cid].get("short", {}).get("en", "")))):
				c2 += 1
		ok(float(c2) / float(maxi(t2, 1)) > 0.5, "%s demonym coverage %d/%d" % [sc, c2, t2])
	var gr := ""
	var tk := ""
	for cid in s["countries"]:
		match TermNames.base_key(str(s["countries"][cid]["name"]["en"])):
			"Greece":
				gr = cid
			"Türkiye":
				tk = cid
	if gr != "" and tk != "":
		Loc.set_language("en")
		eq(TermNames.war_name(s, gr, tk), "Greek–Turkish War", "EN war name")
		Loc.set_language("tr")
		eq(TermNames.war_name(s, gr, tk), "Yunan–Türk Savaşı", "TR war name")
	else:
		fail("Greece / Türkiye not found in modern_world")
	Loc.set_language(prev)

func test_epithets_and_generated_names() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	var want := {"Murad the Stern": "Sert Murad", "Louis the Bold": "Cesur Louis", "Henry the Wise": "Bilge Henry", "Mehmed the Conqueror": "Fatih Mehmed",
		"Selim the Great": "Büyük Selim", "Suleiman the Just": "Adil Süleyman", "Ivan the Builder": "Kurucu İvan", "Henry II": "II. Henry",
		"Louis of Hungary": "Louis (Macaristan)", "Eric the Younger": "Genç Erik"}
	for en in want:
		eq(Loc.person(en), want[en], "person(%s)" % en)
	var bad: Array = []
	var n := 0
	for cult in PoliticsSystem.NAMES:
		for nm in PoliticsSystem.NAMES[cult]:
			for ep in PoliticsSystem.SURN:
				n += 1
				var shown := Loc.person("%s %s" % [nm, ep])
				if shown.contains(" the ") or shown.begins_with("the "):
					bad.append(shown)
	ok(n > 500 and bad.is_empty(), "%d generated names localised, leaks: %s" % [n, str(bad.slice(0, 4))])
	for fem in DynastySystem.FEM_NAMES:
		ok(Loc.person(fem) != "", "feminine name %s" % fem)
	Loc.set_language("en")
	eq(Loc.person("Murad the Stern"), "Murad the Stern", "English unchanged")
	Loc.set_language(prev)

func test_number_percent_and_date_formats() -> void:
	var prev := Loc.lang
	Loc.set_language("en")
	eq(Util.fmt_num(1234.0), "1,234", "en thousands")
	eq(Util.fmt_num(1_190_000.0), "1.19M", "en million")
	eq(Util.fmt_num(12_340.0), "12.3k", "en thousand abbreviation")
	eq(Util.pct_n(12.0), "12%", "en percent")
	eq(Util.pct_n(5.0, 0, true), "+5%", "en signed percent")
	Loc.set_language("tr")
	eq(Util.fmt_num(1234.0), "1.234", "tr thousands dot")
	eq(Util.fmt_num(1_190_000.0), "1,19 Mn", "tr million")
	eq(Util.fmt_num(12_340.0), "12,3 B", "tr thousand abbreviation")
	eq(Util.fmt_num(3.14159, 2), "3,14", "tr decimal comma")
	eq(Util.pct_n(12.0), "%12", "tr percent sign first")
	eq(Util.pct_n(-5.0, 0, true), "-%5", "tr signed percent")
	eq(Util.pct_n(5.0, 0, true), "+%5", "tr signed percent plus")
	var s := new_state("early_modern")
	var d := GS.date_string(s)
	ok(not d.contains("BC") and d.split(" ").size() == 2, "tr date '%s'" % d)
	s["start_year"] = -44
	s["start_month"] = 3
	eq(GS.date_string(s), "Mart 44 M.Ö.", "tr era suffix")
	Loc.set_language("en")
	eq(GS.date_string(s), "March 44 BC", "en era suffix")
	Loc.set_language(prev)

func test_geo_feature_names_localised() -> void:
	var prev := Loc.lang
	Loc.set_language("tr")
	GeoFeatures.ensure_loaded()
	eq(GeoFeatures.display_name("Brenner"), "Brenner Geçidi", "pass name in Turkish")
	eq(GeoFeatures.display_name("Nonexistent River"), "Nonexistent River", "unknown names pass through")
	Loc.set_language("en")
	eq(GeoFeatures.display_name("Brenner"), "Brenner", "English keeps the data name")
	Loc.set_language(prev)

## Every string a 12-turn run really produces, in Turkish, must be free of English function words and raw keys.
func test_twelve_turn_run_has_no_english_in_turkish() -> void:
	var prev := Loc.lang
	var lists: Variant = JSON.parse_string(FileAccess.get_file_as_string(AUDIT_LISTS))
	var stop := {}
	for w in (lists as Dictionary).get("english_stoplist", []):
		stop[str(w).to_lower()] = true
	for w in (lists as Dictionary).get("english_function_words", []):
		stop[str(w).to_lower()] = true
	ok(stop.size() > 80, "stoplist has %d words" % stop.size())
	var rx_ph := RegEx.new()
	rx_ph.compile("\\{[^}]*\\}")
	var rx_word := RegEx.new()
	rx_word.compile("[A-Za-zÇĞİÖŞÜçğıöşüâîû]+")
	var rx_key := RegEx.new()
	rx_key.compile("\\b[A-Z][A-Z0-9]+_[A-Z0-9_]+\\b")
	var leaks: Array = []
	var produced := 0
	Loc.missing_reported.clear()
	for sid in ["early_modern", "hundred_years_war"]:
		var s := new_state(sid)
		Loc.set_language("tr")
		Loc.trace.clear()
		Loc.trace_enabled = true
		var errs := run_turns(s, 12)
		ok(errs.is_empty(), "%s ran 12 turns" % sid)
		var texts: Array = []
		for n in s["notes"]:
			texts.append(NoteFmt.text(s, n))
		for h in s["history"]:
			texts.append(NoteFmt.history_text(s, h))
		for wid in s["wars"]:
			texts.append(Fmt.war_name(s, s["wars"][wid]))
		for aid in s["armies"]:
			var g: Variant = s["armies"][aid].get("general")
			if g != null:
				texts.append(Fmt.general_text(g))
		for cid in GS.alive_countries(s):
			texts.append(Loc.person(str(s["countries"][cid]["ruler"]["name"])))
		texts.append(GS.date_string(s))
		Loc.trace_enabled = false
		texts.append_array(Loc.trace)
		for t in texts:
			var clean := rx_ph.sub(str(t), "", true)
			produced += 1
			for m in rx_key.search_all(clean):
				leaks.append("raw key '%s' in '%s'" % [m.get_string(), str(t).substr(0, 70)])
			for m in rx_word.search_all(clean):
				if stop.has(m.get_string().to_lower()) and not _tr_homograph(m.get_string(), clean):
					leaks.append("'%s' in '%s'" % [m.get_string(), str(t).substr(0, 70)])
					break
	Loc.trace_enabled = false
	Loc.set_language(prev)
	ok(Loc.missing_reported.is_empty(), "keys shown raw because they are missing: %s" % str(Loc.missing_reported.keys().slice(0, 6)))
	ok(produced > 200, "collected %d produced strings" % produced)
	ok(leaks.is_empty(), "English / raw keys in Turkish output (%d): %s" % [leaks.size(), str(leaks.slice(0, 6))])

func test_event_placeholders_are_known() -> void:
	var rx := RegEx.new()
	rx.compile("\\{([a-z_]+)(?::[a-z]+)?\\}")
	var known := {"country": true, "ruler": true, "province": true, "other": true}
	var bad: Array = []
	for id in Defs.events:
		var tr_txt := _event_turkish(id)
		for m in rx.search_all(tr_txt):
			if not known.has(m.get_string(1)):
				bad.append("%s: %s" % [id, m.get_string()])
		var depth := 0
		for ch in tr_txt:
			depth += 1 if ch == "{" else (-1 if ch == "}" else 0)
			if depth < 0 or depth > 1:
				bad.append("%s: unbalanced braces" % id)
				break
	ok(bad.is_empty(), "unknown / broken placeholders in Turkish event text: %s" % str(bad.slice(0, 5)))


## Turkish proper names that happen to spell an English stop-word ("Has Divan" = the sovereign's own council).
func _tr_homograph(word: String, text: String) -> bool:
	return word == "Has" and text.contains("Has Divan")
