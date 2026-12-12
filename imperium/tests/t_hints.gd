extends TestCase
## Contextual hint toasts: pure selection logic, one-shot memory, settings defaults and localisation.

func _fresh() -> Dictionary:
	var r: Dictionary = Game.new_game("early_modern", "FRA", "normal", 5)
	ok(r["ok"], "new game")
	Game.state["turn"] = 3
	var c: Dictionary = Game.state["countries"]["FRA"]
	c["gold"] = 500.0
	return c

func test_every_hint_is_localised() -> void:
	for id in Hints.IDS:
		ok(Loc.has_key("HINT_" + id), "string exists: HINT_" + id)
	ok(Loc.has_key("SET_HINTS"), "settings toggle label")

func test_settings_defaults_exist() -> void:
	ok(Settings.DEFAULTS.has("hints_on") and Settings.DEFAULTS.has("hints_seen"), "defaults present so old settings files load")

func test_low_gold_hint_then_one_shot() -> void:
	var c := _fresh()
	c["gold"] = -5.0
	eq(Hints.next_hint(Game.state, "FRA", []), "LOW_GOLD", "negative treasury is the first hint")
	ok(Hints.next_hint(Game.state, "FRA", ["LOW_GOLD"]) != "LOW_GOLD", "a shown hint is not repeated")
	Game.quit_to_menu()

func test_no_hints_on_turn_one() -> void:
	var c := _fresh()
	c["gold"] = -5.0
	Game.state["turn"] = 1
	eq(Hints.next_hint(Game.state, "FRA", []), "", "turn 1 is the tutorial's job")
	Game.quit_to_menu()

func test_war_and_unrest_and_research_conditions() -> void:
	var c := _fresh()
	for pid in GS.owned(Game.state, "FRA"):
		Game.state["provinces"][pid]["unrest"] = 0.0
	ok(not Hints.applies(Game.state, "FRA", c, "UNREST"), "calm provinces: no unrest hint")
	Game.state["provinces"][GS.owned(Game.state, "FRA")[0]]["unrest"] = 60.0
	ok(Hints.applies(Game.state, "FRA", c, "UNREST"), "restless province detected")
	for b in ["military", "economic", "administration", "society"]:
		c["research"]["current"][b] = "x"
	ok(not Hints.applies(Game.state, "FRA", c, "RESEARCH"), "all branches busy")
	c["research"]["current"]["society"] = ""
	ok(Hints.applies(Game.state, "FRA", c, "RESEARCH"), "an idle branch is detected")
	Game.quit_to_menu()

func test_disabled_while_tutorial_pending_or_off() -> void:
	_fresh()
	var old_t: Variant = Settings.get_value("tutorial_done")
	var old_h: Variant = Settings.get_value("hints_on")
	Settings.set_value("hints_on", true, false)
	Settings.set_value("tutorial_done", false, false)
	ok(not Hints.enabled(Game.state), "tutorial still pending")
	Settings.set_value("tutorial_done", true, false)
	ok(Hints.enabled(Game.state), "enabled after the tutorial")
	Settings.set_value("hints_on", false, false)
	ok(not Hints.enabled(Game.state), "player turned hints off")
	Settings.set_value("tutorial_done", old_t, false)
	Settings.set_value("hints_on", old_h, false)
	Game.quit_to_menu()
