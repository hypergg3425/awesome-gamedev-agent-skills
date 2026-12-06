extends TestCase
## Generic placeholder polity/region names are gone: native fallback countries and scenario countries carry specific, period-appropriate names.

const BANNED := ["Peoples of ", "Halkları", "Halklar)", "Tribes of Western Asia", "Southern Cone", "(placeholder)", "Nepal and Bhutan"]

func _bad(n: String) -> bool:
	for b in BANNED:
		if b in n:
			return true
	return false

func test_scenario_country_names() -> void:
	for sid in Defs.all_scenarios():
		var def: Dictionary = Defs.all_scenarios()[sid]
		for tag in def["countries"]:
			var nm: Dictionary = def["countries"][tag]["name"]
			ok(not _bad(str(nm["en"])) and not _bad(str(nm["tr"])), "%s/%s has a generic name: %s" % [sid, tag, nm["en"]])
			ok(str(nm["tr"]) != "", "%s/%s has a Turkish name" % [sid, tag])

func test_native_fallback_countries_are_specific() -> void:
	for sid in ["third_crusade", "westphalia", "austerlitz", "world_conquest"]:
		var s := new_state(sid)
		var n := 0
		for cid in s["countries"]:
			if not str(cid).begins_with("NAT_"):
				continue
			n += 1
			var nm: Dictionary = s["countries"][cid]["name"]
			ok(not _bad(str(nm["en"])) and not _bad(str(nm["tr"])), "%s %s generic native name: %s" % [sid, cid, nm["en"]])
			ok(not str(cid).begins_with("NAT_FB_"), "%s %s uses the neutral subregion fallback" % [sid, cid])
			ok(not (s["countries"][cid]["flag"] as Dictionary).is_empty(), "%s %s has a flag" % [sid, cid])
		if sid == "third_crusade":
			ok(n >= 30, "1187 has many distinct native polities (%d)" % n)

func test_period_names() -> void:
	var s := new_state("third_crusade")
	var names := {}
	for cid in s["countries"]:
		names[str(s["countries"][cid]["name"]["en"])] = true
	ok(names.has("Aotearoa (not yet settled)"), "New Zealand is unsettled in 1187")
	ok(names.has("Mississippian chiefdoms (Cahokia, Moundville)"), "Cahokia era names")
	ok(names.has("Najd tribes (Banu Tamim, Banu Kilab, Banu Uqayl)"), "Najd names")
	var w := new_state("westphalia")
	var wn := {}
	for cid in w["countries"]:
		wn[str(w["countries"][cid]["name"]["en"])] = true
	ok(not wn.has("Aotearoa (not yet settled)"), "Maori present by 1648")
