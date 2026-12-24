extends TestCase
## No player-visible text may contain "{" or "}" after formatting (a note logged without its params showed
## "{province} eyaletinde salgın çıktı"). Three layers: event templates rendered for a real country, the literal
## GS.note / GS.history call sites (params must cover the template), and a 30-turn run of three scenarios in both languages.

const SCENARIOS: Array[String] = ["early_modern", "medieval_europe", "modern_world"]

func _brace(t: String) -> bool:
	return t.contains("{") or t.contains("}")

func _template_names(key: String, lang: String) -> Array:
	var e: Variant = Loc.strings.get(key)
	var txt := str((e as Dictionary).get(lang, "")) if e is Dictionary else ""
	var rx := RegEx.create_from_string("\\{([a-z_0-9]+)(?::[a-z]+)?\\}")
	var out: Array = []
	for m in rx.search_all(txt):
		out.append(m.get_string(1))
	return out

func test_event_templates_render_clean() -> void:
	var prev := Loc.lang
	var bad: Array = []
	var s := new_state("early_modern")
	var cid := str(s["player"]) if s.has("player") else str(GS.alive_countries(s)[0])
	var entry := {"id": "", "cid": cid, "pid": "", "other": ""}
	for lang in ["en", "tr"]:
		Loc.set_language(lang)
		for id in Defs.events:
			var e: Dictionary = Defs.events[id]
			var fields: Array = [e.get("title", ""), e.get("text", "")]
			for o in e.get("options", []):
				fields.append(o.get("text", ""))
			for f in fields:
				var t := EventSystem.render(s, entry, f)
				if _brace(t):
					bad.append("%s/%s: %s" % [lang, id, t.left(60)])
	Loc.set_language(prev)
	ok(bad.is_empty(), "event text keeps braces after render (%d): %s" % [bad.size(), str(bad.slice(0, 5))])

func test_note_call_sites_pass_every_placeholder() -> void:
	var rx := RegEx.create_from_string("GS\\.(?:note|history)\\([^\\n]*?\"([A-Z][A-Z0-9_]+)\"\\s*,\\s*\\{([^}\\n]*)\\}")
	var bad: Array = []
	var files := 0
	for dir in ["res://scripts/systems", "res://scripts/ai", "res://scripts/managers", "res://scripts/core"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"):
				continue
			files += 1
			for m in rx.search_all(FileAccess.get_file_as_string("%s/%s" % [dir, f])):
				var given := m.get_string(2)
				for lang in ["en", "tr"]:
					for ph in _template_names(m.get_string(1), lang):
						if not given.contains("\"%s\"" % ph):
							bad.append("%s %s misses {%s}" % [f, m.get_string(1), ph])
	ok(files > 10, "scanned %d files" % files)
	ok(bad.is_empty(), "call sites without params for their template: %s" % str(bad.slice(0, 6)))

func test_runs_have_no_braces() -> void:
	var prev := Loc.lang
	var bad: Array = []
	var produced := 0
	for sid in SCENARIOS:
		for lang in ["en", "tr"]:
			Loc.set_language(lang)
			var s := new_state(sid)
			ok(run_turns(s, 30).is_empty(), "%s/%s ran 30 turns" % [sid, lang])
			var texts: Array = []
			for n in s["notes"]:
				texts.append(NoteFmt.text(s, n))
			for h in s["history"]:
				texts.append(NoteFmt.history_text(s, h))
			for wid in s["wars"]:
				texts.append(Fmt.war_name(s, s["wars"][wid]))
			for entry in s["events"]["pending"]:
				var e: Dictionary = Defs.events.get(entry["id"], {})
				texts.append(EventSystem.render(s, entry, e.get("title", "")))
				texts.append(EventSystem.render(s, entry, e.get("text", "")))
			for t in texts:
				produced += 1
				if _brace(str(t)):
					bad.append("%s/%s: %s" % [sid, lang, str(t).left(60)])
	Loc.set_language(prev)
	ok(produced > 300, "formatted %d texts" % produced)
	ok(bad.is_empty(), "braces in produced text (%d): %s" % [bad.size(), str(bad.slice(0, 6))])
