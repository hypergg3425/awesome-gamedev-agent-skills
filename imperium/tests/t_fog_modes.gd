extends TestCase
## Fog modes (Off / Standard / Strict): exactly which provinces a hand-built case reveals, the legacy setting migration,
## and that the fog mode never changes the simulation.

var _prev_mode := VisionSystem.mode

func _unit(n: float) -> Dictionary:
	for u in ["levy", "spearmen", "infantry", "militia"]:
		if Defs.units.has(u):
			return {u: n}
	return {}

## Hops from `src` over land neighbours (no straits), up to `max_hops`.
func _hops(src: String, max_hops: int) -> Dictionary:
	var d := {src: 0}
	var frontier: Array = [src]
	for h in max_hops:
		var nxt: Array = []
		for pid in frontier:
			for nb in Defs.neighbors(pid):
				if not d.has(nb):
					d[nb] = h + 1
					nxt.append(nb)
		frontier = nxt
	return d

func _strait_free(pid: String) -> bool:
	for l in Defs.sea_links(pid):
		if l[1] == "strait":
			return false
	return true

## Hand-built case on the real map: `me` owns only A; ally owns E (far away) and has an army on G (also far away).
## Returns {"s", "me", "ally", "A", "E", "F", "G", "H", "d"} or {} when the map has no suitable spot.
func _build() -> Dictionary:
	var s := new_state("early_modern")
	var me: String = s["player"]
	var others: Array = []
	for cid in GS.alive_countries(s):
		if cid != me and cid != "REB":
			others.append(cid)
	var ally: String = others[0]
	var third: String = others[1]
	for aid in s["armies"].keys():
		s["armies"].erase(aid)
	for cid in s["countries"]:
		for oid in s["countries"]:
			if cid != oid and cid != "REB" and oid != "REB":
				GS.rel(s, cid, oid)["alliance"] = false
		s["countries"][cid]["overlord"] = ""
	for pid in s["provinces"]:
		s["provinces"][pid]["owner"] = third
		s["provinces"][pid]["controller"] = third
		(s["provinces"][pid].get("buildings", {}) as Dictionary).erase("fort")
	for pid in Defs.province_ids:
		var d := _hops(pid, 5)
		var near := d.keys().filter(func(q: String) -> bool: return int(d[q]) <= 1)
		if not near.all(func(q: String) -> bool: return _strait_free(q)):
			continue
		s["provinces"][pid]["owner"] = me
		s["provinces"][pid]["controller"] = me
		if Mods.fort_level(s, pid) >= float(VisionSystem.FORT_RANGE_LEVEL):
			s["provinces"][pid]["owner"] = third
			s["provinces"][pid]["controller"] = third
			continue
		var far: Array = Defs.province_ids.filter(func(q: String) -> bool: return not d.has(q))
		if far.size() < 4:
			continue
		var e: String = far[0]
		var f := ""
		for nb in Defs.neighbors(e):
			if not d.has(nb):
				f = nb
				break
		var g := ""
		var h := ""
		for q in far:
			if q != e and q != f and not (q in Defs.neighbors(e)) and not (q in Defs.neighbors(f)):
				for nb in Defs.neighbors(q):
					if not d.has(nb) and nb != e and nb != f and not (nb in Defs.neighbors(e)):
						g = q
						h = nb
						break
			if g != "":
				break
		if f == "" or g == "" or f == g or h == e:
			s["provinces"][pid]["owner"] = third
			continue
		GS.rel(s, me, ally)["alliance"] = true
		s["provinces"][e]["owner"] = ally
		s["provinces"][e]["controller"] = ally
		GS.rebuild_caches(s)
		MilitarySystem.create_army(s, ally, g, _unit(2.0))
		GS.armies_dirty(s)
		GS.rebuild_caches(s)
		return {"s": s, "me": me, "ally": ally, "A": pid, "E": e, "F": f, "G": g, "H": h, "d": d}
	return {}

func test_standard_mode_exact_visible_set() -> void:
	VisionSystem.mode = VisionSystem.STANDARD
	var c := _build()
	ok(not c.is_empty(), "hand-built case found")
	if c.is_empty():
		return
	var s: Dictionary = c["s"]
	var me: String = c["me"]
	var d: Dictionary = c["d"]
	var vis := VisionSystem.visible_set(s, me)
	var expect := {}
	for pid in d:
		if int(d[pid]) <= 2:
			expect[pid] = true
	expect[c["E"]] = true
	expect[c["G"]] = true
	eq(vis.size(), expect.size(), "standard: exactly own + 2 hops + ally province + ally army province")
	for pid in expect:
		ok(vis.has(pid), "visible: %s" % pid)
	for pid in vis:
		ok(expect.has(pid), "no extra province visible: %s" % pid)
	var d3 := ""
	for pid in d:
		if int(d[pid]) == 3 and not expect.has(pid):
			d3 = pid
			break
	ok(d3 != "" and not vis.has(d3), "3 hops away stays fogged")
	ok(not vis.has(c["F"]), "ally's neighbour stays fogged")
	ok(not vis.has(c["H"]), "neighbour of the ally's army stays fogged")
	var a1 := ""
	for nb in Defs.neighbors(c["A"]):
		a1 = nb
		break
	ok(vis.has(a1) and vis.has(c["A"]), "own province and 1-hop neighbour visible")

func test_strict_mode_only_one_hop() -> void:
	VisionSystem.mode = VisionSystem.STRICT
	var c := _build()
	if c.is_empty():
		fail("hand-built case missing")
		return
	var s: Dictionary = c["s"]
	var me: String = c["me"]
	var d: Dictionary = c["d"]
	var vis := VisionSystem.visible_set(s, me)
	for pid in d:
		eq(vis.has(pid), int(d[pid]) <= 1 or pid == c["E"] or pid == c["G"], "strict: %s at %d hops" % [pid, int(d[pid])])
	ok(vis.has(c["E"]) and vis.has(c["G"]) and not vis.has(c["F"]) and not vis.has(c["H"]), "strict: ally land and army only")

func test_ally_army_visible_and_foreign_beyond_not() -> void:
	VisionSystem.mode = VisionSystem.STANDARD
	var c := _build()
	if c.is_empty():
		fail("hand-built case missing")
		return
	var s: Dictionary = c["s"]
	var me: String = c["me"]
	var ally_army: Dictionary = s["armies"][GS.armies_at(s, c["G"])[0]]
	ok(VisionSystem.army_visible(s, me, ally_army), "ally army visible")
	var foe := MilitarySystem.create_army(s, "REB", c["F"], _unit(1.0))
	GS.armies_dirty(s)
	GS.rebuild_caches(s)
	ok(not VisionSystem.army_visible(s, me, s["armies"][foe]), "army next to the ally's land is NOT seen through the ally")
	eq(VisionSystem.armies_seen_at(s, me, c["F"], true).size(), 0, "province list agrees")
	eq(FogIntel.strength(s, me, "REB", true)["kind"], FogIntel.UNKNOWN, "strength estimate agrees")

## Allied fleets reveal only the port they stand in; own fleets still watch their whole sea zone.
func test_allied_fleet_does_not_reveal_zone() -> void:
	VisionSystem.mode = VisionSystem.STANDARD
	var c := _build()
	if c.is_empty():
		fail("hand-built case missing")
		return
	var s: Dictionary = c["s"]
	var me: String = c["me"]
	var ally: String = c["ally"]
	var ship := ""
	for u in Defs.units:
		if bool(Defs.units[u]["naval"]):
			ship = u
			break
	ok(ship != "", "a naval unit exists")
	var pa := ""
	var pb := ""
	var vis0 := VisionSystem.visible_set(s, me, true)
	for zid in SeaZones.zone_ids():
		var free: Array = SeaZones.members(zid).filter(func(q: String) -> bool: return not vis0.has(q))
		if free.size() >= 2:
			pa = free[0]
			pb = free[1]
			break
	ok(pa != "", "an unseen sea zone with two ports exists")
	if pa == "":
		return
	var af := MilitarySystem.create_army(s, ally, pa, {ship: 1.0})
	var ff := MilitarySystem.create_army(s, "REB", pb, {ship: 1.0})
	GS.armies_dirty(s)
	GS.rebuild_caches(s)
	ok(VisionSystem.army_visible(s, me, s["armies"][af]), "allied fleet itself visible")
	ok(not VisionSystem.army_visible(s, me, s["armies"][ff]), "foreign fleet in another port of the ally's zone stays hidden")
	ok(not VisionSystem.visible_set(s, me, true).has(pb), "allied fleet does not reveal the rest of its sea zone")
	var mf := MilitarySystem.create_army(s, me, pa, {ship: 1.0})
	GS.armies_dirty(s)
	GS.rebuild_caches(s)
	ok(VisionSystem.army_visible(s, me, s["armies"][ff]), "own fleet in the zone reveals the foreign fleet")
	s["armies"].erase(mf)

func test_mode_off_and_legacy_migration() -> void:
	eq(VisionSystem.mode_from_legacy(true), VisionSystem.STANDARD, "old on -> standard")
	eq(VisionSystem.mode_from_legacy(false), VisionSystem.OFF, "old off -> off")
	VisionSystem.mode = VisionSystem.OFF
	ok(not VisionSystem.setting_on(), "off: setting not on")
	var s := new_state("early_modern")
	ok(not VisionSystem.fog_active(s, s["player"], VisionSystem.setting_on()), "off: fog inactive")
	VisionSystem.mode = VisionSystem.STANDARD
	ok(VisionSystem.fog_active(s, s["player"], VisionSystem.setting_on()), "standard: fog active")

func test_fog_mode_never_changes_simulation() -> void:
	var hashes: Array = []
	for m in VisionSystem.MODES:
		VisionSystem.mode = m
		var s := new_state("early_modern")
		VisionSystem.visible_set(s, s["player"])
		run_turns(s, 5)
		hashes.append(state_hash(s))
	eq(hashes[0], hashes[1], "off vs standard: identical simulation")
	eq(hashes[1], hashes[2], "standard vs strict: identical simulation")

func test_zz_restore_mode() -> void:
	VisionSystem.mode = _prev_mode
	ok(true, "mode restored")
