class_name UiFixtures
extends RefCounted
## Realistic dialog payloads for UI shots / layout checks (long names, many modifiers, commanders with traits, several sides).

static func foe_of(s: Dictionary, me: String) -> String:
	for id in s["countries"]:
		if id != me and (s["countries"][id].get("alive", true) as bool):
			return str(id)
	return me

static func battle_report(s: Dictionary, me: String, naval := false) -> Dictionary:
	var foe := foe_of(s, me)
	var mods: Array = [
		BattleFactors.entry("FACTOR_NUMBERS", "info", 1.0, 1.0, 14.0, 9.0),
		BattleFactors.entry("FACTOR_GENERAL", "power", 1.12, 0.96),
		BattleFactors.entry("FACTOR_TERRAIN", "protect", 1.0, 1.25),
		BattleFactors.entry("FACTOR_FORT", "protect", 1.0, 1.3),
		BattleFactors.entry("FACTOR_WEATHER", "power", 0.95, 1.0),
		BattleFactors.entry("FACTOR_DISCIPLINE", "power", 1.08, 1.0),
		BattleFactors.entry("FACTOR_TECH", "inc", 1.1, 1.0),
		BattleFactors.entry("FACTOR_SUPPLY", "power", 1.0, 0.92),
		BattleFactors.entry("FACTOR_LUCK", "power", 1.03, 0.98),
	]
	var rep := {"attackers": {"owners": [me, foe_of(s, foe)]}, "defenders": {"owners": [foe]}, "winner": "attacker", "terrain": "plains", "weather": 1,
		"width": 20, "fort": 1.5, "start_a": 14.0, "start_d": 9.0, "loss_a": 2.0, "loss_d": 5.0, "end_a": 12.0, "end_d": 4.0,
		"pid": Game.pc().get("capital", ""), "reasons": ["FACTOR_NUMBERS", "FACTOR_GENERAL", "FACTOR_TECH"], "modifiers": mods, "naval": naval,
		"commanders": {"a": {"name": "Murad the Stern", "tac": 6, "traits": ["steadfast", "aggressive"]}, "d": {"name": "Hasan Pasha of the Long Marches", "tac": 4, "traits": []}},
		"events": []}
	return rep

static func proposal(s: Dictionary, me: String) -> Dictionary:
	return {"id": 1, "from": foe_of(s, me), "to": me, "action": "trade", "params": {}}
