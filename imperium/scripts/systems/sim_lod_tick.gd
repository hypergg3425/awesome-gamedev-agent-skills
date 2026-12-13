class_name SimLodTick
extends RefCounted
## The cheap per-turn update a country gets between its full updates under SimLod: it integrates the rates the last full update cached in
## the country itself (budget, stability / legitimacy targets, research points), so gold, stockpiles, stability and research keep moving
## smoothly and sum to what full detail produces. Everything it reads is saved state, so it is identical after save -> load.

static func can_light_economy(c: Dictionary) -> bool:
	var b: Variant = c.get("budget")
	return b is Dictionary and (b as Dictionary).has("lod_adm") and not (b as Dictionary).is_empty()

static func can_light_politics(c: Dictionary) -> bool:
	return c.has("lod_stab_tgt") and c.has("lod_leg_tgt")

## unspent research points keep accumulating in the bank; the due turn distributes them exactly like the sum of the skipped turns would have
static func research(c: Dictionary) -> void:
	var r: Dictionary = c["research"]
	r["bank"] = minf(float(r.get("bank", 0.0)) + float(r.get("last_points", 0.0)), 600.0)

## the smooth part of PoliticsSystem.process_turn (war exhaustion, stability step, legitimacy and prestige relaxation)
static func politics(s: Dictionary, cid: String) -> void:
	var c: Dictionary = s["countries"][cid]
	if GS.wars_of(s, cid).is_empty():
		c["war_exhaustion"] = maxf(0.0, float(c["war_exhaustion"]) - 2.5)
	else:
		c["war_exhaustion"] = minf(100.0, float(c["war_exhaustion"]) + 0.7)
	var step := clampf((float(c["lod_stab_tgt"]) - float(c["stability"])) * 0.12, -3.0, 3.0)
	c["stability"] = clampf(float(c["stability"]) + step, 0.0, 100.0)
	if float(c["gold"]) > 0.0:
		c["bankrupt_turns"] = maxi(0, int(c["bankrupt_turns"]) - 1)
	c["legitimacy"] = clampf(lerpf(float(c["legitimacy"]), float(c["lod_leg_tgt"]), 0.08), 0.0, 100.0)
	c["prestige"] = float(c["prestige"]) * 0.992
