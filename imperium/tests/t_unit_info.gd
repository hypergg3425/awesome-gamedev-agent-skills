extends TestCase
## Unit info: role, strengths and weaknesses are derived from the real combat tables, so every claim is checked against them.

func _all_units() -> Array:
	var ids: Array = Defs.units.keys()
	ids.sort()
	return ids

func test_every_unit_has_role_strengths_weaknesses_in_both_languages() -> void:
	for lang in ["en", "tr"]:
		Loc.set_language(lang)
		for uid in _all_units():
			ok(UnitInfo.role_text(uid) != "" and not UnitInfo.role_text(uid).begins_with("UNIT_"), "%s/%s role" % [lang, uid])
			ok(not UnitInfo.strengths(uid).is_empty() and not UnitInfo.weaknesses(uid).is_empty(), "%s lists are never empty" % uid)
			for txt in [UnitInfo.strengths_text(uid), UnitInfo.weaknesses_text(uid), UnitInfo.card_text(uid)]:
				ok(txt != "" and not ("UNIT_" in txt) and not ("TERRAIN_" in txt), "%s/%s text is localised (%s)" % [lang, uid, txt])
	Loc.set_language("en")

func test_counter_claims_match_the_matrix() -> void:
	for uid in _all_units():
		var m: Dictionary = NavalCombat.ROLE_COUNTER if bool(Defs.units[uid]["naval"]) else BattleFactors.COUNTER
		var g := UnitInfo.group_of(uid)
		ok(m.has(g), "%s group %s is in the matrix" % [uid, g])
		var claimed_strong := {}
		for e in UnitInfo.strengths(uid):
			if e["k"] == "vs":
				claimed_strong[e["id"]] = true
				ok(float(m[g].get(e["id"], 0.0)) >= UnitInfo.COUNTER_MIN and is_equal_approx(float(e["v"]), float(m[g][e["id"]])), "%s strong vs %s matches the matrix" % [uid, e["id"]])
		for foe in m[g]:
			if float(m[g][foe]) >= UnitInfo.COUNTER_MIN:
				ok(claimed_strong.has(foe), "%s: counter bonus against %s is not hidden" % [uid, foe])
		for e in UnitInfo.weaknesses(uid):
			if e["k"] == "vs":
				var own := float(m[g].get(e["id"], 0.0))
				var theirs := float(m.get(e["id"], {}).get(g, 0.0))
				ok(own <= -UnitInfo.OWN_MALUS or theirs >= UnitInfo.COUNTER_MIN, "%s weak vs %s matches the matrix" % [uid, e["id"]])

func test_terrain_claims_match_the_terrain_tables() -> void:
	for uid in _all_units():
		var cls := str(Defs.units[uid]["cls"])
		var tt: Dictionary = Const.TERRAIN_CAV if cls in ["cavalry", "heavy_cavalry"] else (Const.TERRAIN_ART if cls == "artillery" else {})
		for e in UnitInfo.strengths(uid):
			if e["k"] == "terrain":
				ok(float(tt[e["id"]]) > UnitInfo.TERRAIN_GOOD, "%s is claimed strong on %s (x%s)" % [uid, e["id"], tt[e["id"]]])
		for e in UnitInfo.weaknesses(uid):
			if e["k"] == "terrain":
				ok(float(tt[e["id"]]) < UnitInfo.TERRAIN_BAD, "%s is claimed weak on %s (x%s)" % [uid, e["id"], tt[e["id"]]])
		if tt.is_empty():
			for e in UnitInfo.strengths(uid) + UnitInfo.weaknesses(uid):
				ok(e["k"] != "terrain", "%s has no terrain table, so no terrain claim" % uid)

func test_trait_and_tag_claims_match_the_data() -> void:
	for uid in _all_units():
		for e in UnitInfo.strengths(uid):
			if e["k"] == "trait" and e["id"] != "upkeep" and UnitInfo.strengths(uid).size() > 1:
				ok(UnitInfo.stat_ratio(uid, e["id"]) >= UnitInfo.TRAIT_STRONG, "%s strong %s" % [uid, e["id"]])
			if e["k"] == "tag":
				match str(e["id"]):
					"mountain": ok(UnitUtil.has_tag(uid, "mountain") and is_equal_approx(float(e["v"]), BattleFactors.MOUNTAIN_BONUS), "%s mountain bonus" % uid)
					"bridging": ok(UnitUtil.has_tag(uid, "bridging"), "%s bridges" % uid)
					"engineer": ok(Defs.units[uid]["cls"] == "engineer", "%s is an engineer" % uid)
					"pursuit": ok(Defs.units[uid]["cls"] in ["cavalry", "heavy_cavalry"], "%s pursues" % uid)
					"transport": ok(int(Defs.units[uid]["transport"]) == int(e["v"]) and int(e["v"]) > 0, "%s transport capacity" % uid)
		for e in UnitInfo.weaknesses(uid):
			if e["k"] == "trait" and e["id"] != "upkeep" and UnitInfo.weaknesses(uid).size() > 1:
				ok(UnitInfo.stat_ratio(uid, e["id"]) <= UnitInfo.TRAIT_WEAK, "%s weak %s" % [uid, e["id"]])

func test_known_units_say_what_the_tables_say() -> void:
	var pike := "pikemen"
	ok(Defs.units.has(pike) and UnitUtil.has_tag(pike, "pike"), "pikemen exist")
	ok(UnitInfo.strengths_text(pike).to_lower().contains(Loc.t("UNIT_GRP_CAV").to_lower()), "pikes are strong against cavalry (matrix pike->cav %s)" % BattleFactors.COUNTER["pike"]["cav"])
	ok(UnitInfo.weaknesses_text(pike).to_lower().contains(Loc.t("UNIT_GRP_ART").to_lower()), "pikes are weak against guns (matrix pike->art %s)" % BattleFactors.COUNTER["pike"]["art"])
	var knights := "knights"
	ok(UnitInfo.weaknesses_text(knights).to_lower().contains(Loc.t("UNIT_GRP_PIKE").to_lower()), "heavy cavalry are weak against pikes")
	ok(UnitInfo.weaknesses_text(knights).contains(Loc.t("TERRAIN_MOUNTAINS")), "cavalry are weak in mountains (x%s)" % Const.TERRAIN_CAV["mountains"])
	ok(UnitInfo.strengths_text("galley").length() > 0 and UnitInfo.group_of("galley") == "galley", "galleys are a ship role")
	ok(UnitInfo.role_text("fighter_squadron") == Loc.t("UNIT_ROLE_AIR"), "air units are described as abstracted air power")

func test_card_text_and_era() -> void:
	var t := UnitInfo.card_text("musketeers")
	ok(t.contains(Loc.t("UNIT_STRENGTHS")) and t.contains(Loc.t("UNIT_WEAKNESSES")), "card has both sections")
	ok(UnitInfo.era_text("musketeers") != "", "musketeers carry a service period")
	var dragoons := UnitInfo.era_text("dragoons")
	ok(not dragoons.is_empty(), "dragoons have an intro year")
