extends TestCase
## Owner rule: no player-facing text may mention "AI" / "yapay zeka" (rivals, "automated command systems" ... instead).
## Scans the string table, every JSON value under data/ (events, techs, units, scenarios ...), and the metadata
## players see outside the game (project description, export preset labels, README).

const DATA_DIRS: Array[String] = ["res://data", "res://data/scenarios", "res://data/scenarios/objectives", "res://data/events", "res://data/map", "res://data/map600"]
const TEXT_FILES: Array[String] = ["res://project.godot", "res://export_presets.cfg", "res://README.md"]

var _rx := RegEx.new()

func _init() -> void:
	# standalone "AI" (any case in prose is caught by the capitals form) and the Turkish phrase in any spelling (zeka/zekâ/ZEKA)
	_rx.compile("(?<![A-Za-z0-9_])AI(?![A-Za-z0-9_])|[Yy][Aa][Pp][Aa][Yy]\\s+[Zz][Ee][Kk]|YAPAY\\s+ZEK|[Aa]rtificial [Ii]ntelligence|[Mm]achine [Ll]earning")

func _hit(text: String) -> String:
	var m := _rx.search(text)
	return "" if m == null else m.get_string()

func _walk(v: Variant, path: String, bad: Array) -> void:
	if v is String:
		var h := _hit(v)
		if h != "":
			bad.append("%s: '%s'" % [path, (v as String).left(70)])
	elif v is Dictionary:
		for k in (v as Dictionary):
			_walk((v as Dictionary)[k], path + "/" + str(k), bad)
	elif v is Array:
		var i := 0
		for e in (v as Array):
			_walk(e, path + "[%d]" % i, bad)
			i += 1

func test_string_table() -> void:
	var bad: Array = []
	for k in Loc.strings:
		var e: Variant = Loc.strings[k]
		if e is Dictionary:
			for lang in (e as Dictionary):
				_walk((e as Dictionary)[lang], "%s.%s" % [k, lang], bad)
	ok(bad.is_empty(), "string table mentions AI: %s" % str(bad.slice(0, 8)))

func test_data_files() -> void:
	var bad: Array = []
	var seen := {}
	for d in DATA_DIRS:
		for f in DirAccess.get_files_at(d):
			var p := "%s/%s" % [d, f]
			if not f.ends_with(".json") or seen.has(p) or p.ends_with("localization/strings.json"):
				continue
			seen[p] = true
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
			ok(parsed != null, "%s parses" % p)
			_walk(parsed, p.get_file(), bad)
	ok(seen.size() > 20, "data files found (%d)" % seen.size())
	ok(bad.is_empty(), "data mentions AI: %s" % str(bad.slice(0, 8)))

func test_player_visible_metadata() -> void:
	var bad: Array = []
	for p in TEXT_FILES:
		if not FileAccess.file_exists(p):
			continue
		var n := 0
		for line in FileAccess.get_file_as_string(p).split("\n"):
			n += 1
			var l := (line as String).strip_edges()
			if l.begins_with(";") or l.begins_with("#"):
				continue
			if _hit(l) != "":
				bad.append("%s:%d" % [p, n])
	ok(bad.is_empty(), "metadata mentions AI: %s" % str(bad))
