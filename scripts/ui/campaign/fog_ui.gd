class_name FogUI
extends RefCounted
## UI-side glue for the fog of war: reads the setting and the active player, then asks VisionSystem. Panels use this so
## hidden foreign armies are never instantiated, listed or animated.

static func on(s: Dictionary) -> bool:
	return VisionSystem.fog_active(s, Game.active_player, bool(Settings.get_value("fog_of_war")))

## Armies at a province that the active player may see (everything when fog is off).
static func armies_at(s: Dictionary, pid: String) -> Array:
	return VisionSystem.armies_seen_at(s, Game.active_player, pid, on(s))

static func army_visible(s: Dictionary, a: Dictionary) -> bool:
	return not on(s) or VisionSystem.army_visible(s, Game.active_player, a)

## Battle report visible to the active player: a party, or fought in sight.
static func battle_visible(s: Dictionary, r: Dictionary) -> bool:
	var me := Game.active_player
	if not on(s) or me in r["attackers"]["owners"] or me in r["defenders"]["owners"]:
		return true
	return VisionSystem.is_visible(s, me, str(r["pid"]), bool(r.get("naval", false)))

## "lo-hi" text for a regiment count the player may only estimate.
static func approx_text(v: float) -> String:
	var r := VisionSystem.approx_range(v)
	return Loc.tf("FOG_APPROX", {"lo": r[0], "hi": r[1]})
