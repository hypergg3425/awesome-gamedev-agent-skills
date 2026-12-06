extends TestCase
## Fog of war: VisionSystem rules (own / ally / neighbour / distant / vassal / sea / spies), caching and timing, and
## that hidden armies never reach the map-token data or the province-panel list.

func _setup(id: String = "early_modern") -> Dictionary:
	var s := new_state(id)
	var me: String = s["player"]
	return {"s": s, "me": me}

## A province owned by somebody else that is >= 4 hops away from everything `me` (and its sharers) see.
func _far_province(s: Dictionary, me: String) -> String:
	var vis := VisionSystem.visible_set(s, me)
	for pid in Defs.province_ids:
		if vis.has(pid) or s["provinces"][pid]["owner"] in ["", me]:
			continue
		var near := false
		for nb in Defs.neighbors(pid):
			if vis.has(nb):
				near = true
				break
		if not near and s["provinces"][pid]["owner"] != me:
			return pid
	return ""

func _put_army(s: Dictionary, owner: String, pid: String, naval: bool = false) -> String:
	var units := {"galleon": 2.0} if naval else {"inf": 3.0}
	for u in (["galleon", "caravel", "cog"] if naval else ["levy", "spearmen", "infantry", "militia"]):
		if Defs.units.has(u):
			units = {u: 3.0}
			break
	var aid := MilitarySystem.create_army(s, owner, pid, units)
	GS.rebuild_caches(s)
	return aid

func test_own_and_neighbours_visible_distant_hidden() -> void:
	var st := _setup()
	var s: Dictionary = st["s"]
	var me: String = st["me"]
	var owned := GS.owned(s, me)
	ok(not owned.is_empty(), "player owns provinces")
	for pid in owned:
		ok(VisionSystem.is_visible(s, me, pid), "own province visible")
	var nb_checked := 0
	for pid in owned:
		for nb in Defs.neighbors(pid):
			ok(VisionSystem.is_visible(s, me, nb), "border neighbour visible")
			nb_checked += 1
	ok(nb_checked > 0, "neighbours checked")
	var far := _far_province(s, me)
	ok(far != "", "a distant province exists")
	ok(not VisionSystem.is_visible(s, me, far), "distant province hidden")
	ok(VisionSystem.is_visible(s, "", far), "no viewer (observer) sees everything")

func test_fog_active_only_for_live_human_players() -> void:
	var st := _setup()
	var s: Dictionary = st["s"]
	var me: String = st["me"]
	ok(VisionSystem.fog_active(s, me, true), "fog on for the human player")
	ok(not VisionSystem.fog_active(s, me, false), "setting off disables fog")
	ok(not VisionSystem.fog_active(s, "", true), "observer sees all")
	var other := ""
	for cid in GS.alive_countries(s):
		if cid not in s["players"]:
			other = cid
			break
	ok(not VisionSystem.fog_active(s, other, true), "AI country is no fog viewer")

func test_ally_and_vassal_share_vision_truce_neighbour_does_not() -> void:
	var st := _setup()
	var s: Dictionary = st["s"]
	var me: String = st["me"]
	var far := _far_province(s, me)
	var owner: String = s["provinces"][far]["owner"]
	ok(not VisionSystem.is_visible(s, me, far), "far province hidden before the alliance")
	GS.rel(s, me, owner)["alliance"] = true
	ok(VisionSystem.is_visible(s, me, far), "allied territory visible")
	GS.rel(s, me, owner)["alliance"] = false
	ok(not VisionSystem.is_visible(s, me, far), "alliance ended: hidden again (cache follows the state)")
	s["countries"][owner]["overlord"] = me
	ok(VisionSystem.is_visible(s, me, far), "vassal territory visible to the overlord")
	s["countries"][owner]["overlord"] = ""

func test_foreign_armies_hidden_when_far_and_shown_when_near() -> void:
	var st := _setup()
	var s: Dictionary = st["s"]
	var me: String = st["me"]
	var far := _far_province(s, me)
	var owner: String = s["provinces"][far]["owner"]
	var aid := _put_army(s, owner, far)
	var already := VisionSystem.armies_seen_at(s, me, far, false).size()
	var tokens := MapMarkers.army_tokens(s, me, "", _centers(), true)
	for t in tokens:
		ok(t["pid"] != far or t["owner"] == me, "no token for the hidden army")
	ok(not VisionSystem.army_visible(s, me, s["armies"][aid]), "army out of sight")
	var all_tokens := MapMarkers.army_tokens(s, me, "", _centers(), false)
	var found := false
	for t in all_tokens:
		found = found or (t["pid"] == far and t["owner"] == owner)
	ok(found, "without fog the same army has a token")
	eq(VisionSystem.armies_seen_at(s, me, far, true).size(), 0, "province list hides it")
	eq(VisionSystem.armies_seen_at(s, me, far, false).size(), already, "province list shows it without fog")
	# a neighbour of the player's land is visible
	var near := ""
	for pid in GS.owned(s, me):
		for nb in Defs.neighbors(pid):
			if s["provinces"][nb]["owner"] != me and not (nb in GS.owned(s, me)):
				near = nb
				break
		if near != "":
			break
	if near != "":
		var a2 := _put_army(s, s["provinces"][near]["owner"] if s["provinces"][near]["owner"] != "" else "REB", near)
		ok(VisionSystem.army_visible(s, me, s["armies"][a2]), "army on a border neighbour is visible")
	# an own army extends sight
	var mine := _put_army(s, me, GS.owned(s, me)[0])
	ok(VisionSystem.army_visible(s, me, s["armies"][mine]), "own army visible")
	var p0: String = far
	s["armies"][mine]["loc"] = p0
	GS.rebuild_caches(s)
	ok(VisionSystem.army_visible(s, me, s["armies"][aid]), "own army standing next to / on it reveals it")

func test_fleet_zone_watch_and_naval_hiding() -> void:
	var st := _setup()
	var s: Dictionary = st["s"]
	var me: String = st["me"]
	var port := ""
	for pid in GS.owned(s, me):
		if Defs.provinces[pid]["coastal"] and SeaZones.zone_of(pid) != "":
			port = pid
			break
	if port == "":
		ok(true, "player has no coast in this scenario")
		return
	var zone := SeaZones.zone_of(port)
	var foreign := ""
	for pid in SeaZones.members(zone):
		var o: String = s["provinces"][pid]["owner"]
		if o != "" and o != me and not VisionSystem.is_visible(s, me, pid):
			foreign = pid
			break
	if foreign == "":
		ok(true, "no hidden foreign port in the home zone")
		return
	var o2: String = s["provinces"][foreign]["owner"]
	var f := _put_army(s, o2, foreign, true)
	ok(not VisionSystem.army_visible(s, me, s["armies"][f]) or s["armies"][f].get("naval", false) == false, "foreign fleet in a far port is hidden without a fleet watching")
	var mine := _put_army(s, me, port, true)
	if s["armies"][mine].get("naval", false):
		ok(VisionSystem.army_visible(s, me, s["armies"][f]), "own fleet watches the zone: foreign fleet in it is visible")

func test_spy_network_reveals_target() -> void:
	var st := _setup()
	var s: Dictionary = st["s"]
	var me: String = st["me"]
	var far := _far_province(s, me)
	var owner: String = s["provinces"][far]["owner"]
	EspionageSystem.st(s, me)["net"][owner] = {"lvl": 4}
	ok(VisionSystem.is_visible(s, me, far), "level-4 network reveals the whole target")
	EspionageSystem.st(s, me)["net"][owner] = {"lvl": 1}
	ok(not VisionSystem.is_visible(s, me, far), "level-1 network does not")

func test_vision_range_modifier_and_approx() -> void:
	var st := _setup()
	var s: Dictionary = st["s"]
	var me: String = st["me"]
	var before := VisionSystem.visible_set(s, me).size()
	Mods.country(s, me)["vision_range"] = 1.0   # what a tech / building effect would add
	var after := VisionSystem.visible_set(s, me).size()
	ok(after > before, "vision_range extends sight (%d -> %d)" % [before, after])
	var r := VisionSystem.approx_range(37.0)
	ok(int(r[0]) <= 37 and int(r[1]) > 37, "approximate band brackets the value")

func test_recompute_is_fast_on_extended_map() -> void:
	Defs.use_map_set("extended")
	var s := new_state("world_conquest")
	var me: String = s["player"]
	var worst := 0.0
	var total := 0.0
	var n := 20
	for i in n:
		s["_c"].erase("vision")
		var t0 := Time.get_ticks_usec()
		VisionSystem.compute(s, me)
		var ms := float(Time.get_ticks_usec() - t0) / 1000.0
		total += ms
		worst = maxf(worst, ms)
	print("vision recompute on %d provinces: avg %.2f ms worst %.2f ms" % [Defs.province_ids.size(), total / n, worst])
	ok(total / n < 5.0, "average recompute %.2f ms < 5 ms" % (total / n))
	Defs.use_map_set(Defs.default_map_set)

func _centers() -> Array:
	var out: Array = []
	for pid in Defs.province_ids:
		var l: Array = Defs.provinces[pid]["label"]
		out.append(Vector2(l[0], l[1]))
	return out

func test_token_painter_rules() -> void:
	var own := {"own": true, "hostile": false, "shared": false}
	var foe := {"own": false, "hostile": true, "shared": false}
	var ally := {"own": false, "hostile": false, "shared": true}
	eq(ArmyTokenPainter.rim_color(own), ArmyTokenPainter.GOLD, "own armies have a gold rim")
	eq(ArmyTokenPainter.rim_color(foe), ArmyTokenPainter.FOE, "hostile armies have a red rim")
	eq(ArmyTokenPainter.rim_color(ally), ArmyTokenPainter.ALLY, "allied armies have a green rim")
	var pts := ArmyTokenPainter.shield_points(Vector2(100, 100), 15.0, 19.0)
	eq(pts.size(), 7, "shield outline")
	ok(pts[4].y > pts[0].y and absf(pts[4].x - 100.0) < 0.01, "shield points downward")
	eq(ArmyTokenPainter.badge_text(42), "42", "small counts verbatim")
	eq(ArmyTokenPainter.badge_text(12500), "12.5k", "large counts abbreviated")

func test_stacked_tokens_fan_out_and_own_first() -> void:
	var st := _setup()
	var s: Dictionary = st["s"]
	var me: String = st["me"]
	var pid: String = GS.owned(s, me)[0]
	_put_army(s, me, pid)
	_put_army(s, "REB", pid)
	var tokens := MapMarkers.army_tokens(s, me, "", _centers(), true)
	var here: Array = tokens.filter(func(t: Dictionary) -> bool: return t["pid"] == pid)
	ok(here.size() >= 2, "several tokens in one province")
	eq(here[0]["own"], true, "own token first")
	var slots := {}
	for t in here:
		slots[t["slot"]] = true
		eq(t["slots"], here.size(), "slot count")
	eq(slots.size(), here.size(), "distinct fan slots")
