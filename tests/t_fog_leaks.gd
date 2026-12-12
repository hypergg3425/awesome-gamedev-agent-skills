extends TestCase
## Fog-of-war leak audit on the heavy scenarios. Differential: every UI-facing data provider is snapshotted, then the forces of
## all countries the viewer cannot see are tripled, relocated and reinforced; no provider may notice. Plus rule checks: what is
## shown is always inside the allowed radius of own / shared sight.

const SCENARIOS := ["modern_world", "medieval_europe", "world_conquest"]

func _centers() -> Array:
	var out: Array = []
	for pid in Defs.province_ids:
		var l: Array = Defs.provinces[pid]["label"]
		out.append(Vector2(l[0], l[1]))
	return out

## Everything the UI reads about foreign forces for `me`, as one comparable string.
func _snapshot(s: Dictionary, me: String) -> Dictionary:
	var out := {}
	var centers := _centers()
	out["tokens"] = MapMarkers.army_tokens(s, me, "", centers, true)
	out["battles"] = MapMarkers.battles(s, centers, me)
	var seen_at := {}
	for pid in Defs.province_ids:
		var ids := VisionSystem.armies_seen_at(s, me, pid, true)
		if not ids.is_empty():
			seen_at[pid] = ids
	out["seen_at"] = seen_at
	var strength := {}
	var power: Array = []
	for cid in GS.alive_countries(s):
		strength[cid] = [FogIntel.strength(s, me, cid, true), FogIntel.strength(s, me, cid, true, true)]
		power.append([snappedf(FogIntel.safe_power(s, me, cid, true), 0.001), cid])
	power.sort()
	out["strength"] = strength
	out["power_order"] = power
	out["ghosts"] = FogIntel.ghosts(s, me, true)
	var colors := {}
	for mode in ["military", "naval"]:
		var ctx := MapModes.context(s, me, mode, true)
		var cols: Array = []
		for pid in Defs.province_ids:
			cols.append(MapModes.color(mode, s, pid, ctx).to_html())
		colors[mode] = cols
		colors[mode + "_legend"] = MapModes.legend(mode, s, me)
		if mode == "naval":
			colors["sea_tint"] = MapMarkers.sea_tint(s, ctx)
	out["modes"] = colors
	return JSON.parse_string(JSON.stringify(out, "", true))

func _hidden_provinces(s: Dictionary, me: String) -> Array:
	var vis := VisionSystem.visible_set(s, me, true)
	var out: Array = []
	for pid in Defs.province_ids:
		if not vis.has(pid):
			out.append(pid)
	return out

## Triples and relocates every foreign army the viewer cannot see, and adds a fresh one per foreign country in a hidden province.
func _mutate_hidden(s: Dictionary, me: String) -> int:
	var hidden := _hidden_provinces(s, me)
	var n := 0
	for aid in s["armies"].keys():
		var a: Dictionary = s["armies"][aid]
		if FogIntel.shares_sight(s, me, str(a["owner"])) or VisionSystem.army_visible(s, me, a):
			continue
		for uid in a["units"]:
			a["units"][uid] = float(a["units"][uid]) * 3.0
		if not bool(a.get("naval", false)) and not hidden.is_empty():
			var to: String = hidden[absi(hash(aid)) % hidden.size()]
			if not Defs.provinces[to]["coastal"] or true:
				a["loc"] = to
				a["path"] = []
		n += 1
	var land_unit := ""
	for u in ["infantry", "levy", "spearmen", "militia"]:
		if Defs.units.has(u):
			land_unit = u
			break
	for cid in GS.alive_countries(s):
		if FogIntel.shares_sight(s, me, cid) or hidden.is_empty():
			continue
		var owned := GS.owned(s, cid)
		for pid in owned:
			if hidden.has(pid):
				MilitarySystem.create_army(s, cid, pid, {land_unit: 7.0})
				n += 1
				break
	GS.armies_dirty(s)
	GS.rebuild_caches(s)
	return n

func test_hidden_forces_change_nothing_the_ui_can_see() -> void:
	for id in SCENARIOS:
		var a := new_state(id)
		var me: String = a["player"]
		eq(run_turns(a, 3).size(), 0, "%s: 3 turns" % id)
		FogIntel.record_all(a)
		eq(run_turns(a, 1).size(), 0, "%s: turn 4" % id)
		FogIntel.record_all(a)
		var hidden_armies := 0
		var total_foreign := 0
		for aid in a["armies"]:
			var ar: Dictionary = a["armies"][aid]
			if not FogIntel.shares_sight(a, me, str(ar["owner"])):
				total_foreign += 1
				if not VisionSystem.army_visible(a, me, ar):
					hidden_armies += 1
		print("fog %s: foreign armies %d, hidden %d" % [id, total_foreign, hidden_armies])
		ok(total_foreign > 0 and hidden_armies * 2 > total_foreign, "%s: most foreign armies are hidden" % id)
		var b: Dictionary = a.duplicate(true)
		GS.rebuild_caches(b)
		var base := _snapshot(a, me)
		var changed := _mutate_hidden(b, me)
		ok(changed > 0, "%s: forces were mutated" % id)
		FogIntel.record(b, me)
		var after := _snapshot(b, me)
		for k in base:
			if k == "modes":
				for mk in base[k]:
					eq(JSON.stringify(after[k][mk]) == JSON.stringify(base[k][mk]), true, "%s: provider modes/%s does not reveal hidden forces" % [id, mk])
			else:
				eq(JSON.stringify(after[k]) == JSON.stringify(base[k]), true, "%s: provider %s does not reveal hidden forces" % [id, k])
		# the mutation is real: the true numbers differ
		var diff := 0
		for cid in GS.alive_countries(a):
			if absf(UnitUtil.country_regiments(a, cid) - UnitUtil.country_regiments(b, cid)) > 0.01:
				diff += 1
		ok(diff > 0, "%s: true strengths differ between the two worlds" % id)

func test_strength_kinds() -> void:
	var s := new_state("modern_world")
	var me: String = s["player"]
	for cid in GS.alive_countries(s):
		var info := FogIntel.strength(s, me, cid, true)
		var shared := FogIntel.shares_sight(s, me, cid)
		if shared:
			eq(info["kind"], FogIntel.EXACT, "%s: shared sight gives the exact figure" % cid)
		else:
			ok(info["kind"] != FogIntel.EXACT, "%s: a stranger is never exact (%s)" % [cid, info["kind"]])
		if info["kind"] == FogIntel.UNKNOWN:
			eq(float(info["lo"]) + float(info["hi"]), 0.0, "%s: unknown carries no number" % cid)
		eq(FogIntel.strength(s, me, cid, false)["kind"], FogIntel.EXACT, "fog off: exact")
	GS.rel(s, me, GS.alive_countries(s)[0] if GS.alive_countries(s)[0] != me else GS.alive_countries(s)[1])

func test_last_known_memory() -> void:
	var s := new_state("modern_world")
	var me: String = s["player"]
	var hidden := _hidden_provinces(s, me)
	# a scout of the player stands deep in foreign land and sees a foreign army next to it
	var spot := ""
	var foe := ""
	for pid in hidden:
		var o: String = s["provinces"][pid]["owner"]
		if o != "" and o != me and not FogIntel.shares_sight(s, me, o) and not Defs.neighbors(pid).is_empty():
			spot = pid
			foe = o
			break
	ok(spot != "", "a hidden foreign province exists")
	for other in GS.armies_at(s, spot).duplicate():
		s["armies"].erase(other)
	var unit := "infantry" if Defs.units.has("infantry") else str(Defs.units.keys()[0])
	var scout := MilitarySystem.create_army(s, me, spot, {unit: 1.0})
	var aid := MilitarySystem.create_army(s, foe, spot, {unit: 6.0})
	GS.armies_dirty(s)
	GS.rebuild_caches(s)
	FogIntel.record(s, me)
	eq(FogIntel.strength(s, me, foe, true)["kind"], FogIntel.SEEN, "army in sight is 'seen'")
	# the scout leaves: the foreign army is out of sight but remembered at the same place
	s["armies"].erase(scout)
	GS.armies_dirty(s)
	GS.rebuild_caches(s)
	FogIntel.record(s, me)
	ok(not VisionSystem.is_visible(s, me, spot), "the spot is out of sight again")
	var info := FogIntel.strength(s, me, foe, true)
	eq(info["kind"], FogIntel.LAST, "strength falls back to the last sighting")
	eq(int(info["turn"]), int(s["turn"]), "with the turn it was seen")
	var found := false
	for g in FogIntel.ghosts(s, me, true):
		found = found or (g["pid"] == spot and g["owner"] == foe)
	ok(found, "a ghost marks the last known position")
	# the army marches away unseen: the ghost does not follow it
	var elsewhere := ""
	for pid in hidden:
		if pid != spot and VisionSystem.armies_seen_at(s, me, pid, true).is_empty():
			elsewhere = pid
			break
	s["armies"][aid]["loc"] = elsewhere
	GS.armies_dirty(s)
	GS.rebuild_caches(s)
	FogIntel.record(s, me)
	var ghost_tokens := 0
	for t in MapMarkers.army_tokens(s, me, "", _centers(), true):
		if t["owner"] == foe:
			ok(t["pid"] != elsewhere, "no token at the real (hidden) position")
			if t.get("ghost", false):
				ghost_tokens += 1
				eq(t["pid"], spot, "ghost token at the last known spot")
	ok(ghost_tokens > 0, "ghost token drawn")
	# someone sees the spot again and finds it empty: the memory is dropped
	var scout2 := MilitarySystem.create_army(s, me, spot, {unit: 1.0})
	GS.armies_dirty(s)
	GS.rebuild_caches(s)
	FogIntel.record(s, me)
	var still := false
	for g in FogIntel.ghosts(s, me, true):
		still = still or (g["pid"] == spot and g["owner"] == foe)
	ok(not still, "stale memory removed when the spot is seen empty")
	s["armies"].erase(scout2)

func test_visible_things_lie_inside_the_allowed_radius() -> void:
	for id in SCENARIOS:
		var s := new_state(id)
		var me: String = s["player"]
		run_turns(s, 3)
		var group := VisionSystem.sharers(s, me)
		var extra := int(Mods.get_mod(s, me, "vision_range"))
		var allowed := {}
		var frontier: Array = []
		# only the viewer's own land and armies look outward; allies / vassals / overlord add just their own provinces
		for cid in group:
			for pid in GS.owned(s, cid) + GS.controlled(s, cid):
				allowed[pid] = 0
				if cid == me:
					frontier.append(pid)
			for aid in GS.armies_of(s, cid):
				var loc: String = s["armies"][aid]["loc"]
				if loc != "":
					allowed[loc] = 0
					if cid == me:
						frontier.append(loc)
		var net: Dictionary = (s["countries"][me].get("esp", {}) as Dictionary).get("net", {})
		for tid in net:
			for pid in GS.owned(s, tid):
				allowed[pid] = 0
				frontier.append(pid)
		var maxh := 3 + extra
		var depth := 0
		while depth < maxh and not frontier.is_empty():
			depth += 1
			var nxt: Array = []
			for pid in frontier:
				var reach: Array = Defs.neighbors(pid).duplicate()
				for sl in Defs.sea_links(pid):
					if sl[1] == "strait":
						reach.append(sl[0])
				for nb in reach:
					if not allowed.has(nb):
						allowed[nb] = depth
						nxt.append(nb)
			frontier = nxt
		var zones := {}
		for cid in group:
			for aid in GS.armies_of(s, cid):
				if bool(s["armies"][aid].get("naval", false)):
					zones[SeaZones.zone_of_fleet(s["armies"][aid])] = true
		var bad := 0
		for pid in VisionSystem.visible_set(s, me, false):
			if not allowed.has(pid):
				bad += 1
		eq(bad, 0, "%s: land vision never exceeds the allowed radius" % id)
		for t in MapMarkers.army_tokens(s, me, "", _centers(), true):
			if t.get("own", false) or t.get("shared", false) or t.get("ghost", false):
				continue
			var okp: bool = allowed.has(t["pid"])
			if not okp and t["naval"]:
				okp = zones.has(SeaZones.zone_of(t["pid"]))
			ok(okp, "%s: token of %s at %s is inside the radius" % [id, t["owner"], t["pid"]])

func test_battle_visibility_rule() -> void:
	var s := new_state("modern_world")
	var me: String = s["player"]
	var hidden := _hidden_provinces(s, me)
	var vis_pid := str(GS.owned(s, me)[0])
	var foes: Array = []
	for cid in GS.alive_countries(s):
		if not FogIntel.shares_sight(s, me, cid):
			foes.append(cid)
		if foes.size() == 2:
			break
	(s["battle_log"] as Array).append({"turn": s["turn"], "pid": hidden[0], "winner": "att", "att": [foes[0]], "def": [foes[1]], "la": 1.0, "ld": 1.0, "reasons": [], "naval": false})
	(s["battle_log"] as Array).append({"turn": s["turn"], "pid": vis_pid, "winner": "att", "att": [foes[0]], "def": [foes[1]], "la": 1.0, "ld": 1.0, "reasons": [], "naval": false})
	var shown := MapMarkers.battles(s, _centers(), me)
	eq(shown.size(), 1, "only the battle in sight is flashed on the map")
	Game.state = s
	Game.active_player = me
	var rep := {"pid": hidden[0], "attackers": {"owners": [foes[0]]}, "defenders": {"owners": [foes[1]]}, "naval": false}
	ok(not FogUI.battle_visible(s, rep), "a report of a distant battle between strangers is not shown")
	rep["pid"] = vis_pid
	ok(FogUI.battle_visible(s, rep), "a battle in sight is shown")
	rep["pid"] = hidden[0]
	rep["attackers"] = {"owners": [me]}
	ok(FogUI.battle_visible(s, rep), "a battle the player fought is always shown")
	Game.state = {}

func test_notes_only_for_involved_battles() -> void:
	var s := new_state("modern_world")
	var me: String = s["player"]
	run_turns(s, 12)
	for n in s["notes"]:
		if str(n["cid"]) != me or str(n["key"]) != "NOTE_BATTLE":
			continue
		var party := false
		for b in s["battle_log"]:
			if int(b["turn"]) == int(n["turn"]) and str(b["pid"]) == str(n["pid"]) and (me in b["att"] or me in b["def"]):
				party = true
		ok(party or not (s["battle_log"] as Array).is_empty() and (s["battle_log"] as Array).size() == 80, "battle note only for a battle the player took part in")

func test_vision_across_a_strait() -> void:
	var s := new_state("modern_world")
	var me: String = s["player"]
	var checked := 0
	for pid in GS.owned(s, me):
		for sl in Defs.sea_links(pid):
			if sl[1] == "strait":
				ok(VisionSystem.is_visible(s, me, sl[0]), "the far shore of a strait next to own land is in sight")
				checked += 1
	print("strait shores checked: ", checked)
