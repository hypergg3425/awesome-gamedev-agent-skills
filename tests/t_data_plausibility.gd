extends TestCase
## Terrain / culture / religion plausibility of settler-state provinces (US, Canada, Australia, Mexico) for the scenario date.

const SETTLER := ["USA", "CAN", "AUS", "MEX"]
const MODERN := ["modern_world", "july_crisis_1914", "industrial_era", "world_conquest"]

func test_no_arctic_terrain_below_58_degrees() -> void:
	for set_id in ["classic", "extended"]:
		Defs.use_map_set(set_id)
		var bad: Array = []
		for pid in Defs.province_ids:
			var p: Dictionary = Defs.provinces[pid]
			if str(p["terrain"]) == "arctic" and absf(float(p["lat"])) < 58.0:
				bad.append("%s (%.1f)" % [pid, float(p["lat"])])
		ok(bad.is_empty(), "%s map: arctic terrain only at high latitude %s" % [set_id, str(bad.slice(0, 5))])
	Defs.use_map_set(Defs.default_map_set)

func test_settler_provinces_have_period_culture_and_faith() -> void:
	var checked := 0
	for sid in MODERN:
		var s := new_state(sid)
		var bad: Array = []
		for pid in s["provinces"]:
			var owner := str(s["provinces"][pid]["owner"])
			if owner == "" or bool(s["countries"].get(owner, {}).get("native", false)):
				continue
			var pd: Dictionary = Defs.provinces[pid]
			if not (str(pd["adm0"]) in SETTLER):
				continue
			var p: Dictionary = s["provinces"][pid]
			checked += 1
			if str(p["religion"]) == "animist" and sid in ["modern_world", "july_crisis_1914", "industrial_era", "world_conquest"] and not (str(p["culture"]) in ["native_american", "oceanian"]):
				bad.append("%s %s/%s" % [pid, p["culture"], p["religion"]])
			if (sid == "modern_world" or sid == "july_crisis_1914") and (str(p["culture"]) in ["native_american", "oceanian"] or str(p["religion"]) == "animist"):
				bad.append("%s %s/%s" % [pid, p["culture"], p["religion"]])
		ok(bad.is_empty(), "%s: no animist settler-state provinces / native culture in the modern states %s" % [sid, str(bad.slice(0, 5))])
	ok(checked > 100, "checked %d provinces" % checked)

func test_michigan_wisconsin_in_modern_world() -> void:
	var s := new_state("modern_world")
	var p: Dictionary = s["provinces"]["usa_michigan"]
	eq(str(p["religion"]), "protestant", "Michigan religion")
	eq(str(p["culture"]), "germanic", "Michigan culture")
	ok(str(Defs.provinces["usa_michigan"]["terrain"]) != "arctic", "Michigan terrain is not arctic")
	eq(str(s["provinces"]["can_south_quebec"]["religion"]), "catholic", "southern Quebec is Catholic")
