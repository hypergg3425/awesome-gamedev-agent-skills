extends TestCase
## Province / sea names (docs/NAMES_AUDIT.md): structural rules for both map sets, geometry-true samples against Natural Earth
## coordinates, sea names and sea-zone assignment, scenario name layers on the extended map. The full audit is tools/audit_names.py.

const MAX_LABEL := 32
const BAD_FRAGMENTS := [" Rep.", " Is.", "Eq. ", "Herz.", "K.P.", "W. Sahara", "S. Sudan", "_", "  "]
const TR_ENGLISH := [" and ", " the ", " Valley", " Province", " Northern ", " Southern ", " Eastern ", " Western "]

# (id, expected latitude range, expected longitude range): places the province must really contain / be at
const SAMPLES := [
	["chn_hubei", 29.0, 33.0, 109.0, 115.0], ["ita_tuscany", 42.5, 44.5, 10.0, 12.5], ["esp_catalonia", 40.5, 42.5, 0.0, 3.5],
	["rus_northern_taymyr", 72.0, 80.0, 85.0, 115.0], ["can_northern_nunavut", 66.0, 80.0, -120.0, -70.0],
	["aus_queensland", -26.0, -20.0, 140.0, 148.0], ["jpn_east_hokkaido", 42.0, 45.0, 142.0, 146.0], ["tur_cappadocia", 37.5, 39.5, 33.0, 36.0],
	["gbr_wales", 51.5, 53.5, -5.0, -2.5], ["egy_isthmus", 29.5, 31.5, 31.5, 33.0], ["rus_chukotka", 60.0, 72.0, 150.0, 190.0],
]

func _each_set(f: Callable) -> void:
	var prev := Defs.map_set
	for ms in ["classic", "extended"]:
		Defs.use_map_set(ms)
		f.call(ms)
	Defs.use_map_set(prev)

func test_structure_both_sets() -> void:
	_each_set(func(ms: String) -> void:
		var en := {}
		var tr := {}
		var lab_en := {}
		for pid in Defs.province_ids:
			var p: Dictionary = Defs.provinces[pid]
			var n: String = p["name"]
			var t: String = p["name_tr"]
			ok(n != "" and t != "", "%s %s: names present" % [ms, pid])
			ok(not en.has(n), "%s: duplicate English name %s" % [ms, n])
			ok(not tr.has(t), "%s: duplicate Turkish name %s" % [ms, t])
			en[n] = pid
			tr[t] = pid
			var short := n.split(" (")[0]
			ok(not lab_en.has(short), "%s: duplicate map label %s (%s, %s)" % [ms, short, pid, lab_en.get(short, "")])
			lab_en[short] = pid
			ok(short.length() <= MAX_LABEL and t.split(" (")[0].length() <= MAX_LABEL, "%s %s: label too long (%s)" % [ms, pid, n])
			ok(not n.begins_with("(") and not t.begins_with("("), "%s %s: no text before the bracket" % [ms, pid])
			for frag in BAD_FRAGMENTS:
				ok(not (n + "|" + t).contains(frag), "%s %s: leftover code/abbreviation '%s' in %s" % [ms, pid, frag, n])
			for frag in TR_ENGLISH:
				ok(not t.contains(frag), "%s %s: English word '%s' in Turkish name %s" % [ms, pid, frag, t])
			ok(n.length() > 1 and not n.ends_with("."), "%s %s: bad English name %s" % [ms, pid, n]))

func test_samples_are_where_the_name_says() -> void:
	var prev := Defs.map_set
	Defs.use_map_set("extended")
	for s in SAMPLES:
		var p: Dictionary = Defs.provinces.get(s[0], {})
		ok(not p.is_empty(), "sample province %s exists" % s[0])
		if p.is_empty():
			continue
		var lat := float(p["lat"])
		var lon := float(p["lon"])
		if lon < 0.0 and float(s[4]) > 180.0:
			lon += 360.0
		ok(lat >= float(s[1]) and lat <= float(s[2]) and lon >= float(s[3]) and lon <= float(s[4]), "%s (%s) at %.1f,%.1f outside expected box" % [s[0], p["name"], lat, lon])
	Defs.use_map_set(prev)

func test_sea_names_and_zones() -> void:
	var want := {"English Channel": "Manş Denizi", "North Sea": "Kuzey Denizi", "Bay of Biscay": "Biskay Körfezi", "Mediterranean Sea": "Akdeniz",
		"Black Sea": "Karadeniz", "Arctic Ocean": "Arktik Okyanusu", "Baltic Sea": "Baltık Denizi", "Aegean Sea": "Ege Denizi"}
	_each_set(func(ms: String) -> void:
		var seen := {}
		for sea in Defs.seas:
			var nm: String = sea["name"]
			if want.has(nm):
				eq(sea["name_tr"], want[nm], "%s: Turkish name of %s" % [ms, nm])
			if not nm.ends_with("Ocean"):
				ok(not seen.has(nm), "%s: sea label %s duplicated" % [ms, nm])
			seen[nm] = true
		SeaZones.reset()
		var zone_of := {
			"dza_algiers": ["Mediterranean Sea", "Akdeniz"], "esp_catalonia": ["Mediterranean Sea", "Akdeniz", "Balearic Sea", "Balear Denizi"],
			"fra_provence": ["Mediterranean Sea", "Akdeniz"], "geo_georgia": ["Black Sea", "Karadeniz"],
			"irn_khuzestan": ["Persian Gulf", "Basra Körfezi"], "tur_scutari": ["Black Sea", "Karadeniz", "Sea of Marmara", "Marmara Denizi"]}
		for pid in zone_of:
			if Defs.provinces.has(pid) and Defs.provinces[pid]["coastal"]:
				var zn := SeaZones.zone_name(SeaZones.zone_of(pid))
				ok(zn in zone_of[pid], "%s: sea zone of %s is %s" % [ms, pid, zn])
		SeaZones.reset())

func test_name_layers_follow_split_parents() -> void:
	var prev := Defs.map_set
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/map600/name_layers.json"))
	ok(parsed is Dictionary and (parsed as Dictionary).size() >= 8, "name_layers.json lists the scenarios")
	Defs.use_map_set("extended")
	var layers: Dictionary = parsed
	for sid in layers:
		for pid in layers[sid]:
			var kids: Array = Defs.parents.get(pid, [])
			ok(kids.size() > 1, "%s:%s is a split parent" % [sid, pid])
			for k in layers[sid][pid]:
				ok(k in kids, "%s:%s: %s is a child of the parent" % [sid, pid, k])
	var sc := TestCase.scenario("hundred_years_war")
	var up: Dictionary = MapUpgrade.upgrade_def(sc)
	var names: Dictionary = up.get("province_names", {})
	for pid in names:
		ok(Defs.provinces.has(pid), "upgraded name key %s is an extended id" % pid)
	Defs.use_map_set(prev)
