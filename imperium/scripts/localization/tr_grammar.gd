class_name TrGrammar
extends RefCounted
## Turkish case suffixes for inserted proper nouns: vowel harmony (last vowel), consonant assimilation (d/t),
## buffer consonants (n/y) and the apostrophe rule for proper nouns ("Fransa'nın", "Paris'te", "Çin'den").
## Pure functions; Loc.tr_suffix() and the {name:case} placeholders of Loc.tf() call into here.

const VOWELS := "aeıioöuüâîû"
const BACK := "aıouâû"
const ROUND := "oöuüû"
const VOICELESS := "fstkçşhp"
const CASES := {"gen": "genitive", "dat": "dative", "acc": "accusative", "loc": "locative", "abl": "ablative", "pl": "plural"}
## Names whose spelling hides the pronunciation: lower-case spelling -> respelling used only for harmony.
const RESPELL := {"louis": "lui", "bordeaux": "bordo", "calais": "kale", "versailles": "versay", "mainz": "maynts",
	"edinburgh": "edinbıri", "strasbourg": "strazburg", "rouen": "ruan", "reims": "rans", "bourbon": "burbon", "brandenburg": "brandenburg",
	"hamburg": "hamburg", "salzburg": "salzburg", "luxembourg": "lüksemburg", "pittsburgh": "pitsburg", "marseille": "marsey", "nancy": "nansi",
	"nantes": "nant", "toulouse": "tuluz", "lens": "lans", "aachen": "aşen", "bach": "bah", "walt": "volt", "william": "vilyam", "john": "con",
	"james": "ceyms", "charles": "şarl", "henri": "anri", "jean": "jan", "philippe": "filip", "george": "corc", "joseph": "cozef",
	"seoul": "sel", "kabul": "kabil", "brasil": "brazil"}
## Letter-name vowels for acronyms ("ABD'nin", "NATO'nun", "BM'nin").
const LETTER_END := {"a": "a", "b": "e", "c": "e", "ç": "e", "d": "e", "e": "e", "f": "e", "g": "e", "ğ": "e", "h": "e", "ı": "ı", "i": "i",
	"j": "e", "k": "e", "l": "e", "m": "e", "n": "e", "o": "o", "ö": "ö", "p": "e", "r": "e", "s": "e", "ş": "e", "t": "e", "u": "u", "ü": "ü",
	"v": "e", "y": "e", "z": "e", "w": "e", "x": "s", "q": "ü"}

static func _lower(s: String) -> String:
	return s.replace("I", "ı").replace("İ", "i").to_lower()

## The word whose pronunciation decides the suffix: the last whitespace-separated token without trailing punctuation.
static func _last_word(name: String) -> String:
	var t := name.strip_edges()
	while t != "" and not (t[t.length() - 1].to_lower() in "abcçdefgğhıijklmnoöprsştuüvwxyzâîû0123456789"):
		t = t.substr(0, t.length() - 1)
	var i := maxi(t.rfind(" "), t.rfind("-"))
	return t.substr(i + 1) if i >= 0 else t

## Lower-case pronunciation proxy of a word; "" for an empty one.
static func _sound(word: String) -> String:
	if word == "":
		return ""
	var acronym := word.length() >= 2
	for ch in word:
		if ch != ch.to_upper() or ch.is_valid_int():
			acronym = false
	var lw := _lower(word)
	if acronym:
		var last := lw[lw.length() - 1]
		return lw if last in VOWELS else lw + str(LETTER_END.get(last, "e"))
	return str(RESPELL.get(lw, lw))

## Heads of Turkish genitive-possessive compounds ("Osmanlı İmparatorluğu", "Fransa Krallığı"): the name already ends in a
## possessive -ı/-i/-u/-ü, so dative / accusative / locative / ablative take the buffer "n" (…'na, …'nı, …'nda, …'ndan).
const POSSESSIVE_HEADS := ["imparatorluğu", "krallığı", "sultanlığı", "cumhuriyeti", "devleti", "hanedanı", "beyliği", "emirliği", "hanlığı",
	"konfederasyonu", "birliği", "prensliği", "dükalığı", "dukalığı", "kontluğu", "voyvodalığı", "despotluğu", "patrikliği", "imamlığı",
	"halifeliği", "federasyonu", "seçmenliği", "eyaleti", "ordusu", "yönetimi", "konseyi", "meclisi", "ligi", "cumhuriyetleri", "hükûmeti",
	"topluluğu", "kralı", "hanı", "sultanı", "şehri", "kenti", "adası", "limanı", "boğazı", "denizi", "gölü", "nehri", "dağı", "kalesi"]

static func _is_possessive_compound(name: String) -> bool:
	var t := name.strip_edges()
	if t.find(" ") < 0:
		return false
	return _lower(_last_word(t)) in POSSESSIVE_HEADS

## Suffix (without apostrophe) for [word]; case = gen|dat|acc|loc|abl|pl.
static func ending(name: String, case_id: String) -> String:
	var w := _sound(_last_word(name))
	if w == "":
		w = "e"
	var last_vowel := ""
	for i in range(w.length() - 1, -1, -1):
		if w[i] in VOWELS:
			last_vowel = w[i]
			break
	if last_vowel == "":
		last_vowel = "e"
	var ends_vowel: bool = w[w.length() - 1] in VOWELS
	var poss := _is_possessive_compound(name) and case_id != "pl"
	var back: bool = last_vowel in BACK
	var rnd: bool = last_vowel in ROUND
	var a := "a" if back else "e"
	var i4 := ("u" if back else "ü") if rnd else ("ı" if back else "i")
	var buf := "n" if poss else "y"
	var unvoiced: bool = not ends_vowel and not poss and w[w.length() - 1] in VOICELESS
	match case_id:
		"gen":
			return ("n" if ends_vowel or poss else "") + i4 + "n"
		"dat":
			return (buf if ends_vowel or poss else "") + a
		"acc":
			return (buf if ends_vowel or poss else "") + i4
		"loc":
			return ("n" if poss else "") + ("t" if unvoiced else "d") + a
		"abl":
			return ("n" if poss else "") + ("t" if unvoiced else "d") + a + "n"
		"pl":
			return "l" + a + "r"
	return ""

## [name] + apostrophe + case suffix. 
static func apply(name: String, case_id: String, proper: bool = true) -> String:
	var n := name.strip_edges()
	if n == "":
		return n
	# a trailing parenthesis group ("Osmanlı İmparatorluğu (İbrahim)") stays at the end
	var tail := ""
	var p := n.find(" (")
	if p > 0 and n.ends_with(")"):
		tail = n.substr(p)
		n = n.substr(0, p)
	var suf := ending(n, case_id)
	if suf == "":
		return n + tail
	return n + ("'" if proper else "") + suf + tail
