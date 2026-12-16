extends Node
## Audit player-command fuzzer. Drives random but valid Game.cmd_* calls for the human player, validates the state after every turn,
## round-trips save/load at random points with continue-and-compare, and toggles SimLod / fog / map scope mid-game.
## godot --headless --path . res://tests/au_fuzz.tscn -- <scenario> <turns> <seed> [mapset] [fog] [scope] [lod]
const V := preload("res://tests/au_validate.gd")
const DIPLO := ["alliance", "defensive", "nap", "trade", "access", "guarantee", "gift", "improve", "assist", "vassalize", "transfer", "break_alliance", "embargo", "sanction", "coalition"]
const OPS := ["survey", "influence", "incite_unrest", "sabotage_supply", "sabotage_buildings", "steal_tech"]
var rng := RandomNumberGenerator.new()
var calls := 0
var fails := 0
var problems: Array = []
var cmd_hist: Array = []
var toggles: Array = []

func _pick(a: Array) -> Variant:
	return a[rng.randi() % a.size()] if not a.is_empty() else null

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sc := a[0] if a.size() > 0 else "early_modern"
	var turns := int(a[1]) if a.size() > 1 else 50
	var seed_v := int(a[2]) if a.size() > 2 else 1
	var ms := a[3] if a.size() > 3 else "extended"
	var fog := a[4] if a.size() > 4 else "standard"
	var scope := a[5] if a.size() > 5 else "world"
	var lod := a[6] if a.size() > 6 else "off"
	rng.seed = seed_v * 7919 + 13
	Settings.set_value("autosave", false, false)
	if Defs.has_map_set(ms):
		Defs.use_map_set(ms)
	VisionSystem.mode = fog
	var def: Dictionary = Defs.all_scenarios()[sc]
	var r: Dictionary = Game.new_game(sc, def["default_player"], "normal", seed_v, [], scope)
	if not r["ok"]:
		print("FUZZ new_game failed ", r)
		get_tree().quit(1)
		return
	Game.state["sim_lod"] = lod
	var t0 := Time.get_ticks_msec()
	var rt_done := 0
	for t in turns:
		var s: Dictionary = Game.state
		var n := rng.randi_range(2, 14)
		for i in n:
			_random_cmd()
		_check("after cmds t%d" % t)
		# resolve events
		for e in Game.pending_events():
			var e_def: Dictionary = Defs.events.get(e["id"], {})
			var opts: Array = e_def.get("options", [])
			if not opts.is_empty():
				Game.cmd_event_choice(e["uid"], str(_pick(opts)["id"]))
		var pend := Game.pending_events()
		for e in pend:
			var e_def2: Dictionary = Defs.events.get(e["id"], {})
			for o in e_def2.get("options", []):
				if Game.cmd_event_choice(e["uid"], str(o["id"]))["ok"]:
					break
		var er: Dictionary = Game.end_turn()
		if not er.get("ok", true) and er.get("reason", "") != "TURN_ERR_EVENTS":
			print("  end_turn failed ", er)
		if bool(Game.state.get("game_over", false)):
			print("  game over t%d %s" % [t, str(Game.state.get("victory_type", ""))])
			break
		_check("after end_turn %d" % int(Game.state["turn"]))
		# mid-game toggles
		if rng.randf() < 0.08:
			Game.state["sim_lod"] = str(_pick(["off", "on", "auto"]))
			if rng.randf() < 0.5:
				Game.state["sim_lod_lvl"] = 2
			else:
				Game.state.erase("sim_lod_lvl")
		if rng.randf() < 0.08:
			VisionSystem.mode = str(_pick(["off", "standard", "strict"]))
		if rng.randf() < 0.05 and RegionScope.offered(Game.state["countries"].size()):
			var sm := str(_pick(["world", "regional"]))
			RegionScope.apply(Game.state, sm)
			toggles.append([int(Game.state["turn"]), sm])
			_check("after scope change")
		if rng.randf() < 0.12:
			_roundtrip()
			rt_done += 1
	print("AUDFUZZ %s seed=%d fog=%s scope=%s lod=%s map=%s turns=%d calls=%d cmd_fail=%d roundtrips=%d problems=%d %d ms" % [sc, seed_v, fog, scope, lod, ms, int(Game.state["turn"]), calls, fails, rt_done, problems.size(), Time.get_ticks_msec() - t0])
	for p in problems.slice(0, 15):
		print("  PROBLEM: ", p)
	get_tree().quit(1 if not problems.is_empty() else 0)

func _check(tag: String) -> void:
	var errs := V.check(Game.state)
	if not errs.is_empty():
		problems.append("%s: %s | last cmds %s" % [tag, "; ".join(errs.slice(0, 4)), str(cmd_hist.slice(-6))])
		for aid in Game.state["armies"]:
			var a: Dictionary = Game.state["armies"][aid]
			if RegionScope.is_outer_province(Game.state, str(a["loc"])) and str(a["loc"]) != "":
				problems.append("   army %s owner %s loc %s prev %s naval %s transit %s path %s mode %s toggles %s" % [aid, a["owner"], a["loc"], a.get("prev_loc"), a.get("naval"), str(a.get("transit")), str(a.get("path")), RegionScope.mode_of(Game.state), str(toggles)])
				break

func _roundtrip() -> void:
	var s: Dictionary = Game.state
	var sv: Dictionary = Saves.save_slot("au_fuzz", Game.state)
	if not sv.get("ok", false):
		problems.append("save failed " + str(sv))
		return
	var live_copy: Dictionary = _clone_live(s)
	var ld: Dictionary = Saves.load_slot("au_fuzz")
	if not ld.get("ok", false):
		problems.append("load failed " + str(ld))
		return
	var loaded: Dictionary = ld["state"]
	var errs := V.check(loaded)
	if not errs.is_empty():
		problems.append("loaded state invalid: " + "; ".join(errs.slice(0, 3)))
	var d0: Array = []
	_diff(JSON.parse_string(JSON.stringify(Saves.export_state(live_copy), "", false, true)), JSON.parse_string(JSON.stringify(Saves.export_state(loaded), "", false, true)), "", d0)
	if not d0.is_empty():
		problems.append("loaded state differs from the saved one at turn %d: %s" % [int(s["turn"]), "; ".join(d0.slice(0, 4))])
	for i in 3:
		TurnManager.end_turn(live_copy)
		TurnManager.end_turn(loaded)
		var n1: Variant = JSON.parse_string(JSON.stringify(Saves.export_state(live_copy), "", false, true))
		var n2: Variant = JSON.parse_string(JSON.stringify(Saves.export_state(loaded), "", false, true))
		if JSON.stringify(n1, "", false, true).hash() != JSON.stringify(n2, "", false, true).hash():
			var where: Array = []
			_diff(n1, n2, "", where, 40)
			where = where.filter(func(w): return not str(w).begins_with("/rng"))
			problems.append("save/load continuation diverged at turn %d (after %d more): %s" % [int(s["turn"]), i + 1, "; ".join(where.slice(0, 6))])
			if i == 0:
				_bisect_caches(s, loaded_after_one_turn_hash(loaded))
			break
	Saves.delete_slot("au_fuzz")

func loaded_after_one_turn_hash(l: Dictionary) -> int:
	return JSON.stringify(JSON.parse_string(JSON.stringify(Saves.export_state(l), "", false, true)), "", false, true).hash()

## A copy of the live state that shares no object with it (the RNG object would otherwise be advanced by both).
func _clone_live(s: Dictionary) -> Dictionary:
	var c: Dictionary = s.duplicate(true)
	if s["_c"].has("rng"):
		var r := GameRng.new(int(s["seed"]))
		r.set_state((s["_c"]["rng"] as GameRng).get_state())
		c["_c"]["rng"] = r
	return c

## Which cached value of the live state makes the next turn differ from the loaded game? Removes one `_c` key at a time.
func _bisect_caches(pre: Dictionary, target: int) -> void:
	var culprits: Array = []
	for k in pre["_c"].keys():
		if k == "rng":
			continue
		var c := _clone_live(pre)
		(c["_c"] as Dictionary).erase(k)
		TurnManager.end_turn(c)
		if loaded_after_one_turn_hash(c) == target:
			culprits.append(k)
	problems.append("   removing cache key(s) %s makes the turn equal to the loaded game (all keys: %s)" % [str(culprits), str(pre["_c"].keys())])

func _diff(a: Variant, b: Variant, path: String, out: Array, cap: int = 5) -> void:
	if out.size() > cap:
		return
	if a is Dictionary and b is Dictionary:
		for k in (a as Dictionary).keys() + (b as Dictionary).keys():
			if not (a as Dictionary).has(k) or not (b as Dictionary).has(k):
				out.append("%s/%s only in %s" % [path, str(k), "live" if (a as Dictionary).has(k) else "loaded"])
			else:
				_diff(a[k], b[k], path + "/" + str(k), out, cap)
	elif a is Array and b is Array:
		if (a as Array).size() != (b as Array).size():
			out.append("%s size %d vs %d" % [path, (a as Array).size(), (b as Array).size()])
		else:
			for i in (a as Array).size():
				_diff(a[i], b[i], path + "[%d]" % i, out, cap)
	elif str(a) != str(b):
		out.append("%s: %s vs %s" % [path, str(a).left(30), str(b).left(30)])

func _log(name: String, r: Variant) -> void:
	calls += 1
	cmd_hist.append(name)
	if r is Dictionary and not bool((r as Dictionary).get("ok", true)):
		fails += 1

func _random_cmd() -> void:
	var s: Dictionary = Game.state
	var me: String = Game.player()
	var mine: Array = GS.owned(s, me)
	var alive: Array = GS.alive_countries(s)
	var others: Array = alive.filter(func(c): return c != me and c != "REB")
	var armies: Array = GS.armies_of(s, me)
	var k := rng.randi() % 36
	match k:
		0, 1:
			if not mine.is_empty():
				_log("recruit", Game.cmd_recruit(_pick(mine), str(_pick(Defs.units.keys()))))
		2, 3:
			if not armies.is_empty():
				var aid: String = _pick(armies)
				var a: Dictionary = s["armies"].get(aid, {})
				if not a.is_empty():
					var tgt: Array = Defs.neighbors(a["loc"]) if rng.randf() < 0.7 else Defs.province_ids
					if not tgt.is_empty():
						_log("move", Game.cmd_move(aid, str(_pick(tgt))))
		4, 5, 6:
			if not mine.is_empty():
				_log("build", Game.cmd_build(_pick(mine), str(_pick(Defs.buildings.keys())), rng.randf() < 0.3))
		7:
			if not mine.is_empty():
				var pid: String = _pick(mine)
				var q: Array = s["provinces"][pid]["queue"]
				if not q.is_empty():
					_log("cancel_build", Game.cmd_cancel_build(pid, rng.randi() % q.size()))
		8:
			if not mine.is_empty():
				var pid2: String = _pick(mine)
				var bs: Array = s["provinces"][pid2]["buildings"].keys()
				if not bs.is_empty():
					_log("demolish", Game.cmd_demolish(pid2, str(_pick(bs))))
		9:
			if not mine.is_empty():
				_log("develop", Game.cmd_develop(_pick(mine)))
		10:
			Game.cmd_set_tax(rng.randf_range(0.0, 0.7))
			calls += 1
			cmd_hist.append("tax")
		11:
			Game.cmd_set_funding(rng.randf_range(0.2, 1.2))
			calls += 1
			cmd_hist.append("funding")
		12:
			Game.cmd_set_import_food(rng.randf() < 0.5)
		13, 14:
			_log("research", Game.cmd_research(str(_pick(Defs.techs.keys()))))
		15:
			Game.cmd_cancel_research(str(_pick(["military", "economic", "civic"])))
		16:
			Game.cmd_set_research_alloc(str(_pick(["military", "economic", "civic"])), rng.randf_range(-1.0, 5.0))
		17:
			_log("reform", Game.cmd_adopt_reform(str(_pick(Defs.reforms.keys()))))
		18:
			if rng.randf() < 0.3:
				_log("gov", Game.cmd_change_gov(str(_pick(Defs.governments.keys()))))
		19, 20, 21:
			if not others.is_empty():
				_log("diplo", Game.cmd_diplomacy(str(_pick(DIPLO)), str(_pick(others))))
		22:
			if not others.is_empty() and rng.randf() < 0.35:
				_log("war", Game.cmd_declare_war(str(_pick(others)), str(_pick(["conquest", "claim", "holy_war", "", "border"]))))
		23:
			var ws: Array = GS.wars_of(s, me)
			if not ws.is_empty():
				var wid = _pick(ws)
				if wid is Dictionary:
					wid = wid.get("id", "")
				var w: Dictionary = s["wars"].get(str(wid), {})
				if not w.is_empty():
					var enemies: Array = w["defenders"] if me in w["attackers"] else w["attackers"]
					if not enemies.is_empty():
						var other: String = _pick(enemies)
						var terms := {"white": true} if rng.randf() < 0.5 else {"gold": rng.randf_range(0, 500)}
						if rng.randf() < 0.5:
							_log("peace", Game.cmd_peace(str(wid), other, terms))
						else:
							_log("concede", Game.cmd_concede(str(wid), other, terms))
		24:
			if not others.is_empty():
				_log("coalition", Game.cmd_form_coalition(str(_pick(others))))
		25:
			if not others.is_empty():
				_log("spy_build", Game.cmd_spy_build(str(_pick(others))))
		26:
			if not others.is_empty():
				_log("spy_op", Game.cmd_spy_op(str(_pick(others)), str(_pick(OPS))))
		27:
			_log("ci", Game.cmd_counter_intel())
		28:
			var royals: Array = s["countries"][me].get("dyn", {}).get("royals", [])
			if not royals.is_empty() and not others.is_empty():
				var ry: Dictionary = _pick(royals)
				if rng.randf() < 0.5:
					_log("marry", Game.cmd_propose_marriage(str(_pick(others)), int(ry["id"])))
				else:
					_log("heir", Game.cmd_designate_heir(int(ry["id"])))
		29:
			_log("buyoff", Game.cmd_buy_off_rival())
		30:
			var fs: Array = (s["countries"][me].get("fac", {}).get("f", {}) as Dictionary).keys()
			if not fs.is_empty():
				if rng.randf() < 0.5:
					_log("fconcede", Game.cmd_faction_concede(str(_pick(fs))))
				else:
					_log("fsuppress", Game.cmd_faction_suppress(str(_pick(fs))))
		31:
			if rng.randf() < 0.5:
				_log("corr", Game.cmd_fight_corruption())
			else:
				_log("loan", Game.cmd_take_loan(rng.randf_range(0, 800)))
				_log("repay", Game.cmd_repay_debt(rng.randf_range(0, 800)))
		32:
			if armies.size() >= 2:
				_log("merge", {"ok": Game.cmd_merge(_pick(armies), _pick(armies)).get("ok", false)})
		33:
			if not armies.is_empty():
				var aid3: String = _pick(armies)
				var a3: Dictionary = s["armies"].get(aid3, {})
				if not a3.is_empty() and not a3["units"].is_empty():
					var u: String = _pick(a3["units"].keys())
					_log("split", Game.cmd_split(aid3, {u: float(a3["units"][u]) * rng.randf()}))
		34:
			if not armies.is_empty():
				var aid4: String = _pick(armies)
				match rng.randi() % 5:
					0:
						_log("disband", Game.cmd_disband(aid4))
					1:
						_log("mission", Game.cmd_set_mission(aid4, str(_pick(["patrol", "blockade", "raid", "convoy", "escort"]))))
					2:
						_log("splitfleet", Game.cmd_split_fleet(aid4))
					3:
						_log("upgrade", Game.cmd_upgrade_units(aid4, str(_pick(Defs.units.keys()))))
					4:
						_log("doctrine", Game.cmd_set_doctrine(str(_pick(DoctrineSystem.defs().keys()))))
		35:
			if not armies.is_empty():
				Game.cmd_cancel_move(_pick(armies))
