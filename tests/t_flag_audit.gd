extends TestCase
## Renders the flag of every country tag of every scenario headless and detects flat single-colour results.
## Set FLAG_AUDIT_OUT=/path/report.json to dump the per-tag measurements (see tools/audit_flags.py for the static audit).

const W := 96
const H := 64

## Returns {sig: colours holding >= 3% of the flag, dom: share of the dominant colour, charge: spec has an emblem}.
func _measure(spec: Dictionary) -> Dictionary:
	var img := FlagPaint.render(spec, W, H)
	var ar := float(spec.get("ar", 1.5))
	var fw := mini(W, int(round(H * ar)))
	var fh := mini(H, int(round(W / ar)))
	var x0 := (W - fw) / 2 + 3
	var y0 := (H - fh) / 2 + 3
	var counts := {}
	var n := 0
	for y in range(y0, y0 + fh - 6):
		for x in range(x0, x0 + fw - 6):
			var c := img.get_pixel(x, y)
			var key := "%d,%d,%d" % [int(c.r * 7.0), int(c.g * 7.0), int(c.b * 7.0)]   # coarse bins absorb the cloth shading
			counts[key] = int(counts.get(key, 0)) + 1
			n += 1
	var sig := 0
	var dom := 0.0
	for k in counts:
		var share := float(counts[k]) / float(maxi(n, 1))
		dom = maxf(dom, share)
		if share >= 0.03:
			sig += 1
	var has_charge := false
	for op in spec.get("ops", []):
		if str((op as Array)[0]) == "ch":
			has_charge = true
	return {"sig": sig, "dom": dom, "charge": has_charge}

func test_no_scenario_flag_is_flat() -> void:
	var rows: Array = []
	var flat := 0
	var total := 0
	var measured := {}
	for sid in Defs.all_scenarios():
		var def: Dictionary = Defs.all_scenarios()[sid]
		for tag in def["countries"]:
			var c: Dictionary = def["countries"][tag]
			var ref := str(c["flag"].get("ref", ""))
			if not measured.has(ref):
				measured[ref] = _measure(FlagLib.resolve(c["flag"]))
			var m: Dictionary = measured[ref]
			total += 1
			var is_flat: bool = float(m["dom"]) > 0.95 and not FlagLib.resolve(c["flag"]).has("image")   # verified real pictures (plain Abbasid black, black Khiva banner with a small crescent) are not defects
			if is_flat:
				flat += 1
			ok(not is_flat, "%s/%s (%s) renders flat (dom %.2f)" % [sid, tag, ref, float(m["dom"])])
			ok(str(c.get("flag_kind", "")) != "generic" or bool(m["charge"]), "%s/%s generated flag carries an emblem" % [sid, tag])
			rows.append({"scenario": sid, "tag": tag, "ref": ref, "kind": str(c.get("flag_kind", "")), "sig": m["sig"], "dom": snappedf(float(m["dom"]), 0.01), "flat": is_flat})
	ok(total >= 1100, "audited %d country entries" % total)
	var out_path := OS.get_environment("FLAG_AUDIT_OUT")
	if out_path != "":
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string(JSON.stringify({"total": total, "flat": flat, "rows": rows}, " "))

func test_fallback_flag_is_not_blank() -> void:
	var m := _measure(FlagLib.resolve({}, Color("#8a7f5f")))
	ok(float(m["dom"]) < 0.95 and bool(m["charge"]), "unflagged (native) countries get an emblem banner")

func test_cloth_shading_applied_and_toggleable() -> void:
	var spec := {"ar": 1.5, "ops": [["f", "#3366cc"]]}
	var shaded := FlagPaint.render(spec, 60, 40)
	var plain := FlagPaint.render({"ar": 1.5, "shade": false, "ops": [["f", "#3366cc"]]}, 60, 40)
	ok(shaded.get_pixel(30, 20) != plain.get_pixel(30, 20) or shaded.get_pixel(15, 20) != plain.get_pixel(15, 20), "cloth shading changes pixels")
	ok(plain.get_pixel(30, 20) == plain.get_pixel(15, 20), "shade:false stays uniform")
