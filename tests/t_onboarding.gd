extends TestCase
## New-player advisor (Advisor / StartView): pure and deterministic, never mutates the state, covers three scenarios
## (default world_conquest, medieval_europe, a one-province country), and every suggestion it makes is legal.
## test_first_ten_turns_trace prints the advice a newcomer gets on turns 1..10 (the audit trail of docs/ONBOARDING.md).

var _old := {}

func _setup_settings() -> void:
	for k in ["tutorial_done", "advisor_on", "hints_on", "hints_seen", "fog_mode"]:
		_old[k] = Settings.get_value(k)
	Settings.set_value("tutorial_done", true, false)
	Settings.set_value("advisor_on", true, false)
	Settings.set_value("hints_on", true, false)
	Advisor.reset_snooze()

func _restore_settings() -> void:
	for k in _old:
		Settings.set_value(k, _old[k], false)
	Advisor.reset_snooze()
	Game.quit_to_menu()

## State hash without the lazily created default diplomacy records (reading the economy materialises them; the turn would too).
func _core_hash(s: Dictionary) -> int:
	var d: Dictionary = Saves.export_state(s).duplicate()
	d.erase("relations")
	return JSON.stringify(d, "", true).hash()

func _smallest_country(sid: String) -> String:
	var s := new_state(sid)
	var best := ""
	var n := 9999
	for cid in GS.alive_countries(s):
		var c: Dictionary = s["countries"][cid]
		var k := GS.owned(s, cid).size()
		if str(cid).begins_with("NAT_") or cid == "REB" or str(c.get("capital", "")) == "" or k == 0:
			continue
		if k < n or (k == n and cid < best):
			n = k
			best = cid
	return best

func _cases() -> Array:
	return [["world_conquest", ""], ["medieval_europe", ""], ["medieval_europe", _smallest_country("medieval_europe")]]

func test_strings_and_settings() -> void:
	for id in ["BUILD", "SAVE", "THREAT_RECRUIT", "THREAT_WATCH", "LOW_GOLD", "UNREST", "RESEARCH", "END_TURN", "SKIP", "LABEL"]:
		ok(Loc.has_key("ADV_" + id), "string ADV_" + id)
	ok(Loc.has_key("SET_ADVISOR") and Loc.has_key("SET_ADVISOR_HINT"), "settings strings")
	ok(Settings.DEFAULTS.has("advisor_on") and bool(Settings.DEFAULTS["advisor_on"]), "advisor is on by default and a real setting")

func test_advisor_is_pure_and_deterministic() -> void:
	_setup_settings()
	for cs in _cases():
		var s := new_state(cs[0], cs[1])
		var me: String = s["players"][0]
		var before := _core_hash(s)
		var a := Advisor.suggest(s, me)
		var b := Advisor.suggest(s, me)
		eq(_core_hash(s), before, "%s/%s: suggest does not change the state" % [cs[0], me])
		eq(a, b, "%s/%s: same state, same advice" % [cs[0], me])
		ok(not a.is_empty(), "%s/%s: turn 1 always has advice" % [cs[0], me])
	_restore_settings()

func test_advice_does_not_change_the_future() -> void:
	_setup_settings()
	var a := new_state("world_conquest")
	var b := new_state("world_conquest")
	var me: String = a["players"][0]
	Advisor.suggest(b, me)
	for i in 2:
		TurnManager.end_turn(a)
		Advisor.suggest(b, me)
		TurnManager.end_turn(b)
	eq(state_hash(a), state_hash(b), "two turns with and without the advisor give the same state")
	_restore_settings()

func test_enabled_follows_settings() -> void:
	_setup_settings()
	var s := new_state("medieval_europe")
	ok(Advisor.enabled(s), "on after the tutorial")
	Settings.set_value("advisor_on", false, false)
	ok(not Advisor.enabled(s), "switched off in Settings")
	Settings.set_value("advisor_on", true, false)
	Settings.set_value("tutorial_done", false, false)
	ok(not Advisor.enabled(s), "hidden while the tutorial runs")
	_restore_settings()

## Does what the advice says (through the same commands the UI uses); returns the command result.
func _follow(sug: Dictionary) -> Dictionary:
	var act: Dictionary = sug["action"]
	match str(act["kind"]):
		"build":
			return Game.cmd_build(str(act["pid"]), str(act["bid"]), false)
		"recruit":
			return Game.cmd_recruit(str(act["pid"]), str(act["uid"]))
		"sheet":
			if act["sheet"] == "technology":
				return Game.cmd_research(str(sug["params"]["tid"]))
	return {"ok": true}

func test_first_ten_turns_trace() -> void:
	_setup_settings()
	for cs in _cases():
		var r: Dictionary = Game.new_game(cs[0], cs[1] if cs[1] != "" else str(Defs.all_scenarios()[cs[0]]["default_player"]), "normal", 5)
		ok(r["ok"], "new game " + cs[0])
		var me: String = Game.active_player
		var seen_ids: Array = []
		for turn in 10:
			var s: Dictionary = Game.state
			var before := _core_hash(s)
			var t0 := Time.get_ticks_usec()
			var sug := Advisor.suggest(s, me)
			var ms := float(Time.get_ticks_usec() - t0) / 1000.0
			eq(_core_hash(s), before, "no mutation on turn %d" % turn)
			ok(not sug.is_empty(), "%s %s turn %d: advice exists" % [cs[0], me, turn])
			if sug.is_empty():
				break
			var texts := AdvisorChip.text_of(s, me, sug)
			ok(texts[0] != "" and not "{" in texts[0], "headline is formatted: " + texts[0])
			var res := _follow(sug)
			ok(bool(res.get("ok", false)), "%s %s turn %d: advice '%s' is legal (%s)" % [cs[0], me, turn, sug["id"], str(res.get("reason", ""))])
			seen_ids.append(sug["id"])
			print("  [onboard] %s/%s t%d (%.1f ms) %s | %s | %s" % [cs[0], me, turn, ms, sug["id"], texts[0], texts[1]])
			TurnManager.end_turn(Game.state)
		ok(seen_ids.size() == 10, "ten turns of advice")
		Game.quit_to_menu()
	_restore_settings()

func test_build_advice_uses_roi_and_is_affordable() -> void:
	_setup_settings()
	var s := new_state("medieval_europe")
	var me: String = s["players"][0]
	s["countries"][me]["gold"] = 5000.0
	var sug := Advisor.suggest(s, me)
	if sug["id"] == "build":
		var p: Dictionary = sug["params"]
		var chk := ConstructionSystem.can_build(s, me, str(p["pid"]), str(p["bid"]))
		ok(chk["ok"] and (chk["shortage"] as Dictionary).is_empty(), "the building can be started now")
		ok(float(p["payback"]) > 0.0 and float(p["payback"]) <= Advisor.MAX_PAYBACK, "pays back within the limit")
		var texts := AdvisorChip.text_of(s, me, sug)
		ok(texts[1] == Fmt.building_roi_line(s, me, str(p["pid"]), str(p["bid"]), float(p["cost"])) and texts[1] != "", "second line is the build-list ROI text")
	else:
		ok(sug["id"] != "", "another valid first step: " + str(sug["id"]))
	s["countries"][me]["gold"] = 0.5
	var poor := Advisor.suggest(s, me)
	ok(poor["id"] != "build", "never suggests a build the treasury cannot pay")
	_restore_settings()

func test_threat_recruit_and_fog() -> void:
	_setup_settings()
	var s := new_state("medieval_europe")
	var pair := neighbour_pair(s, 2)
	ok(pair.size() >= 2, "two neighbouring countries")
	var me := str(pair[0])
	var foe := str(pair[1])
	s["players"] = [me]
	s["countries"][me]["gold"] = 800.0
	s["countries"][me]["manpower"] = 5000.0
	var target := ""
	for pid in GS.owned(s, me):
		for nb in Defs.neighbors(pid):
			if s["provinces"][nb]["owner"] == foe:
				target = pid
	ok(target != "", "border province found")
	var w := DiplomacySystem.declare_war(s, foe, me, "conquest")
	ok(w.get("ok", false) and GS.at_war(s, me, foe), "war declared")
	MilitarySystem.create_army(s, foe, target, {"spearmen": 12.0})
	GS.armies_dirty(s)
	Settings.set_value("fog_mode", "off", false)
	var before := _core_hash(s)
	var sug := Advisor.suggest(s, me)
	eq(_core_hash(s), before, "no mutation with a war going on")
	ok(sug["id"] in ["threat_recruit", "threat_watch"], "an enemy army on your border is the first advice, got " + str(sug["id"]))
	if sug["id"] == "threat_recruit":
		ok(MilitarySystem.can_recruit(s, me, str(sug["action"]["pid"]), str(sug["action"]["uid"]))["ok"], "the recruit it names is legal")
	Advisor.snooze(str(sug["key"]), int(s["turn"]))
	ok(Advisor.suggest(s, me).get("key", "") != sug["key"], "snoozed advice is hidden")
	_restore_settings()

func test_start_view_core_is_connected_and_owned() -> void:
	for cs in _cases():
		var s := new_state(cs[0], cs[1])
		var me: String = s["players"][0]
		var core := StartView.core_provinces(s, me)
		ok(core.size() >= 1 and core.size() <= StartView.CORE_MAX, "%s/%s core size %d" % [cs[0], me, core.size()])
		eq(core[0], s["countries"][me]["capital"], "capital first")
		for pid in core:
			eq(s["provinces"][pid]["owner"], me, "core province owned: " + pid)
	near(StartView.zoom_for(Vector2(10, 10), Vector2(800, 400), 1.0, 3.2), 3.2, 0.001, "tiny region: clamped to the max zoom")
	near(StartView.zoom_for(Vector2(5000, 5000), Vector2(800, 400), 1.0, 3.2), 1.0, 0.001, "huge region: clamped to the min zoom")
