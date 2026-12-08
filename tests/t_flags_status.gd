extends TestCase
## Flag provenance audit (WS-Y): every polity has a status, documented flags match the checked-in spec,
## no flat rectangles, distinct documented polities render distinct flags, Seljuk flags are not the old sun design.

const STATUSES := ["documented", "heraldic", "conventional", "generated"]
const FIXTURE := "res://tests/fixtures/flag_documented_spec.json"
## Related polities that intentionally fly the same banner in a scenario: "<scenario>/<ref>".
## Documented flags that really are the same design at small size (Genoa = St George cross, Union Flag variants, tricolours whose arms are omitted).
const TWINS := ["img_emirate_of_nejd", "gen_cross", "par", "slv", "uk_union_1801", "yem", "zaf_1914"]
const SHARED := ["age_of_revolutions/fr_modern", "age_of_revolutions/ott_crescent", "age_of_revolutions/barbary_crescent", "age_of_revolutions/qajar_early",
	"austerlitz/ott_crescent", "austerlitz/barbary_crescent", "early_modern/esp_burgundy", "early_modern/ott_crescent", "fall_of_constantinople/ara_pales",
	"fall_of_constantinople/timurid_rings", "hundred_years_war/fr_ancient", "industrial_era/col_tricolor", "july_crisis_1914/mex_1914", "modern_world/fr_tricolor",
	"modern_world/lby", "third_crusade/pol_eagle", "westphalia/barbary_crescent", "world_conquest/col_tricolor"]

func _countries() -> Array:
	var out: Array = []
	for sid in Defs.all_scenarios():
		var def: Dictionary = Defs.all_scenarios()[sid]
		for tag in def["countries"]:
			out.append([sid, tag, def["countries"][tag]])
	return out

func test_every_polity_has_a_status() -> void:
	var counts := {}
	for e in _countries():
		var c: Dictionary = e[2]
		var st := str(c.get("flag_status", ""))
		ok(st in STATUSES, "%s/%s has flag_status" % [e[0], e[1]])
		eq(FlagLib.status_of(c["flag"]), st, "%s/%s status matches library" % [e[0], e[1]])
		counts[st] = int(counts.get(st, 0)) + 1
		if st == "generated":
			ok(str(c.get("flag_kind", "")) != "historical", "%s/%s generated flag is not labelled historical" % [e[0], e[1]])
	ok(int(counts.get("documented", 0)) > 300 and int(counts.get("generated", 0)) > 100, "status mix %s" % str(counts))

func _strs(op: Array) -> Array:
	var out: Array = [str(op[0])]
	for a in op.slice(1):
		if a is String:
			out.append(a)
	return out

func test_documented_flags_match_checked_in_spec() -> void:
	var fx: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	ok(fx is Dictionary and (fx as Dictionary).size() > 100, "fixture loaded")
	var lib := FlagLib.library()
	var documented := 0
	for id in lib:
		if str(lib[id].get("status", "")) != "documented" or lib[id].has("image"):
			continue
		documented += 1
		ok(fx.has(id), "%s documented flag is in the spec fixture" % id)
		if not fx.has(id):
			continue
		var spec: Dictionary = lib[id]
		var want: Dictionary = fx[id]
		eq(float(spec["ar"]), float(want["ar"]), "%s aspect" % id)
		eq(str(spec["shape"]), str(want["shape"]), "%s shape" % id)
		eq((spec["ops"] as Array).size(), int(want["ops"]), "%s op count" % id)
		eq(_strs(spec["ops"][0]), want["first"], "%s field" % id)
	eq((fx as Dictionary).size(), documented, "fixture has no stale entries")

func _sig(img: Image) -> int:
	return hash(img.get_data())

func test_render_smoke_and_distinct_documented() -> void:
	var lib := FlagLib.library()
	var seen := {}
	for id in lib:
		var img := FlagPaint.render(lib[id], 48, 32)
		ok(img.get_width() == 48 and img.get_height() == 32, "%s renders at 48x32" % id)
		var colours := {}
		for y in range(0, 32, 2):
			for x in range(0, 48, 2):
				colours[img.get_pixel(x, y).to_html(false)] = true
		ok(colours.size() >= 3 or bool(lib[id].get("plain", false)), "%s is not a flat rectangle (%d colours)" % [id, colours.size()])
		if str(lib[id].get("status", "")) == "documented":
			var s := _sig(img)
			ok(not seen.has(s) or id in TWINS, "documented %s renders differently from %s" % [id, seen.get(s, "")])
			seen[s] = id

func test_polities_do_not_share_flags_unintentionally() -> void:
	for sid in Defs.all_scenarios():
		var def: Dictionary = Defs.all_scenarios()[sid]
		var by_ref := {}
		for tag in def["countries"]:
			var ref := str(def["countries"][tag]["flag"]["ref"])
			by_ref[ref] = int(by_ref.get(ref, 0)) + 1
		for ref in by_ref:
			if int(by_ref[ref]) > 1:
				ok("%s/%s" % [sid, ref] in SHARED, "%s: %d polities share %s unintentionally" % [sid, by_ref[ref], ref])

func test_seljuk_flags_are_not_the_old_sun_design() -> void:
	var lib := FlagLib.library()
	for id in ["seljuk_rum", "seljuk_eagle"]:
		eq(str(lib[id]["status"]), "conventional", "%s is labelled conventional (no flag attested)" % id)
		var names: Array = []
		for op in lib[id]["ops"]:
			names.append(str(op[0]) + ":" + (str(op[1]) if str(op[0]) == "ch" else ""))
		ok("ch:eagle2" in names, "%s shows the double-headed eagle" % id)
		ok(not ("ch:sun16" in names), "%s has no sun" % id)
	ok(_sig(FlagPaint.render(lib["seljuk_rum"], 48, 32)) != _sig(FlagPaint.render(lib["seljuk_eagle"], 48, 32)), "Rum and Great Seljuk differ")
	var rum: Dictionary = {}
	var great: Dictionary = {}
	for e in _countries():
		if e[1] == "ROM":
			rum = e[2]
		if e[1] == "SEL" and e[0] == "medieval_europe":
			great = e[2]
	eq(str(rum["flag"]["ref"]), "seljuk_rum", "Rum Seljuk scenario flag")
	eq(str(great["flag"]["ref"]), "seljuk_eagle", "Great Seljuk scenario flag")
