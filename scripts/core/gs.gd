class_name GS
extends RefCounted
## Game-state helpers. The state is a plain Dictionary (JSON-serialisable) so saving, AI cloning
## and tests are trivial. Derived caches live under state["_c"] and are never saved.

static func new_state() -> Dictionary:
	return {
		"version": Const.SAVE_VERSION, "scenario": "", "turn": 0, "start_year": 1066, "start_month": 1,
		"turn_limit": 0, "player": "", "players": [], "difficulty": "normal", "seed": 1, "rng": {},
		"countries": {}, "provinces": {}, "armies": {}, "next_army_id": 1, "wars": {}, "next_war_id": 1,
		"relations": {}, "coalitions": {}, "next_coalition_id": 1, "market": {}, "events": {"pending": [], "fired": {}, "queue": []},
		"history": [], "notes": [], "objectives": [], "winner": "", "victory_type": "", "game_over": false, "stats": {},
		"flags": {}, "ai": {}, "custom": false, "approximate": true, "pending_requests": [], "battle_log": [], "_c": {},
	}

static func country(s: Dictionary, cid: String) -> Dictionary:
	return s["countries"].get(cid, {})

static func prov(s: Dictionary, pid: String) -> Dictionary:
	return s["provinces"].get(pid, {})

static func alive_countries(s: Dictionary) -> Array:
	var out: Array = []
	for cid in s["countries"]:
		var c: Dictionary = s["countries"][cid]
		if c.get("alive", false) and cid != "REB" and not c.get("outer", false):   # outer world (map scope) is frozen
			out.append(cid)
	out.sort()
	return out

## --- derived caches ------------------------------------------------------------------------
static func rebuild_caches(s: Dictionary) -> void:
	var owned := {}
	var ctrl := {}
	for cid in s["countries"]:
		owned[cid] = []
		ctrl[cid] = []
	var sig := 0   # digest of everything the diplomacy index reads from provinces: owners, claims, cores
	for pid in s["provinces"]:
		var p: Dictionary = s["provinces"][pid]
		var o: String = p.get("owner", "")
		sig = sig * 31 + o.hash()
		var cl: Variant = p.get("claims")
		if cl != null and not (cl as Array).is_empty():
			sig = sig * 31 + (cl as Array).hash()
		var co: Variant = p.get("cores")
		if co != null and not (co as Array).is_empty():
			sig = sig * 31 + (co as Array).hash()
		if o != "" and owned.has(o):
			owned[o].append(pid)
		var c: String = p.get("controller", o)
		if c != "" and ctrl.has(c):
			ctrl[c].append(pid)
	for cid in owned:
		(owned[cid] as Array).sort()
		(ctrl[cid] as Array).sort()
	var armies_at := {}
	for aid in s["armies"]:
		var a: Dictionary = s["armies"][aid]
		var loc: String = a.get("loc", "")
		if not armies_at.has(loc):
			armies_at[loc] = []
		armies_at[loc].append(aid)
	var old: Dictionary = s["_c"] if s.has("_c") else {}
	s["_c"] = {"owned": owned, "controlled": ctrl, "armies_at": armies_at, "mods": {}, "mods_turn": -1}
	# caches that only depend on data which never changes during a game session survive a rebuild
	for keep in ["rng", "rel_keys", "rel_pairs", "pmods", "mods_static", "tech_avail", "rel_dirty", "scope_pids", "bscan"]:
		if old.has(keep):
			s["_c"][keep] = old[keep]
	s["_c"]["prov_sig"] = sig
	# Simulation LOD: a country whose provinces (owned and controlled) did not change keeps its modifier entry of this turn across the rebuild
	# (the entry reads that province list, the country's own state and nothing else); with LOD off every rebuild still starts from an empty cache.
	if old.has("mods") and int(old.get("mods_turn", -2)) == int(s["turn"]) and SimLod.active(s):
		var om: Dictionary = old["mods"]
		var oo: Dictionary = old.get("owned", {})
		var oc: Dictionary = old.get("controlled", {})
		var kept := {}
		for kc in om:
			if oo.get(kc) == owned.get(kc) and oc.get(kc) == ctrl.get(kc):
				kept[kc] = om[kc]
		s["_c"]["mods"] = kept
		s["_c"]["mods_turn"] = s["turn"]
	# the diplomacy index depends only on that digest and the (static) map links
	if old.get("prov_sig", -1) == sig:
		for same in ["dipl_idx", "near"]:   # `near` (provinces within two steps of a country's land) also depends only on ownership
			if old.has(same):
				s["_c"][same] = old[same]

static func owned(s: Dictionary, cid: String) -> Array:
	var c: Dictionary = s["_c"]
	if c.is_empty():
		rebuild_caches(s)
		c = s["_c"]
	return c["owned"].get(cid, [])

static func controlled(s: Dictionary, cid: String) -> Array:
	if s["_c"].is_empty():
		rebuild_caches(s)
	return s["_c"]["controlled"].get(cid, [])

static func armies_at(s: Dictionary, pid: String) -> Array:
	if s["_c"].is_empty():
		rebuild_caches(s)
	return s["_c"]["armies_at"].get(pid, [])

## Army ids per owner in dict-insertion order (cached in `_c`; call `armies_dirty` after creating, removing or re-owning armies).
static func armies_by_owner(s: Dictionary) -> Dictionary:
	var c: Dictionary = s["_c"]
	if c.has("army_idx"):
		return c["army_idx"]
	var idx := {}
	var armies: Dictionary = s["armies"]
	for aid in armies:
		var o: String = armies[aid]["owner"]
		if idx.has(o):
			(idx[o] as Array).append(aid)
		else:
			idx[o] = [aid]
	c["army_idx"] = idx
	return idx

static func armies_dirty(s: Dictionary) -> void:
	(s["_c"] as Dictionary).erase("army_idx")

static func armies_of(s: Dictionary, cid: String) -> Array:
	var out: Array = (armies_by_owner(s).get(cid, []) as Array).duplicate()
	out.sort()
	return out

static func invalidate_mods(s: Dictionary) -> void:
	if not s["_c"].is_empty():
		s["_c"]["mods"] = {}
		s["_c"].erase("pcalc")
		s["_c"].erase("admin_cap")

static func set_owner(s: Dictionary, pid: String, cid: String, also_controller: bool = true) -> void:
	var p: Dictionary = s["provinces"][pid]
	p["owner"] = cid
	if also_controller:
		p["controller"] = cid
	p["siege"] = null
	rebuild_caches(s)

static func move_army_cache(s: Dictionary, aid: String, from: String, to: String) -> void:
	var c: Dictionary = s["_c"]
	if c.is_empty():
		return
	var at: Dictionary = c["armies_at"]
	if at.has(from):
		(at[from] as Array).erase(aid)
	if not at.has(to):
		at[to] = []
	if not (at[to] as Array).has(aid):
		at[to].append(aid)

## --- date ----------------------------------------------------------------------------------
static func date_of(s: Dictionary, turn: int = -1) -> Dictionary:
	var t := int(s["turn"]) if turn < 0 else turn
	var months := (int(s["start_month"]) - 1) + t * Const.MONTHS_PER_TURN
	var year := int(s["start_year"]) + months / 12
	var m := months % 12 + 1
	return {"year": year, "month": m, "season": ((m % 12) / 3)}  # 0 spring? see season_idx()

## 0=spring,1=summer,2=autumn,3=winter for northern hemisphere month m (1..12)
static func season_idx(month: int) -> int:
	if month in [3, 4, 5]:
		return 0
	if month in [6, 7, 8]:
		return 1
	if month in [9, 10, 11]:
		return 2
	return 3

static func date_string(s: Dictionary) -> String:
	var d := date_of(s)
	var months: Array = Loc.t("MONTHS").split(",")
	var mi: int = int(d["month"]) - 1
	var mname: String = months[mi] if months.size() == 12 else str(d["month"])
	var yr := int(d["year"])
	var yrs := str(yr) if yr > 0 else str(-yr) + " " + Loc.t("DATE_BC")
	return "%s %s" % [mname, yrs]

## --- logging -------------------------------------------------------------------------------
static func note(s: Dictionary, cid: String, cat: String, key: String, params: Dictionary = {}, pid: String = "") -> void:
	## Notifications are kept for every country but only trimmed; UI shows the player's.
	var arr: Array = s["notes"]
	arr.append({"turn": s["turn"], "cid": cid, "cat": cat, "key": key, "params": params, "pid": pid})
	if arr.size() > 400:
		arr.pop_front()

static func history(s: Dictionary, cid: String, type: String, key: String, params: Dictionary = {}) -> void:
	var arr: Array = s["history"]
	arr.append({"turn": s["turn"], "cid": cid, "type": type, "key": key, "params": params})
	if arr.size() > 1500:
		arr.pop_front()

static func stat_add(s: Dictionary, cid: String, key: String, v: float = 1.0) -> void:
	var c: Dictionary = s["countries"].get(cid, {})
	if c.is_empty():
		return
	var st: Dictionary = c["stats"]
	st[key] = float(st.get(key, 0.0)) + v

## --- naming helpers ------------------------------------------------------------------------
static func country_name(s: Dictionary, cid: String) -> String:
	var c: Dictionary = s["countries"].get(cid, {})
	if c.is_empty():
		return cid
	var nm: Variant = c.get("name", null)
	if nm != null:
		return Loc.tx(nm)
	return cid

static func rng_of(s: Dictionary) -> GameRng:
	if not s["_c"].has("rng"):
		var r := GameRng.new(int(s["seed"]))
		if not (s["rng"] as Dictionary).is_empty():
			r.set_state(s["rng"])
		s["_c"]["rng"] = r
	return s["_c"]["rng"]

static func save_rng(s: Dictionary) -> void:
	if s["_c"].has("rng"):
		s["rng"] = (s["_c"]["rng"] as GameRng).get_state()

## War helpers ------------------------------------------------------------------------------
## Active-war index cached in `_c`: {"foes": {cid: {foe: true}}, "wars": {cid: [wid]}}. Call `wars_dirty` whenever a war is
## created, ended or its sides change (all such sites live in DiplomacySystem).
static func war_index(s: Dictionary) -> Dictionary:
	var c: Dictionary = s["_c"]
	if c.has("war_idx"):
		return c["war_idx"]
	var foes := {}
	var wars_by := {}
	for wid in s["wars"]:
		var w: Dictionary = s["wars"][wid]
		if w.get("ended", false):
			continue
		var att: Array = w["attackers"]
		var dfn: Array = w["defenders"]
		for x in att:
			if not foes.has(x):
				foes[x] = {}
			for y in dfn:
				if not foes.has(y):
					foes[y] = {}
				foes[x][y] = true
				foes[y][x] = true
		for x in att + dfn:
			if not wars_by.has(x):
				wars_by[x] = [wid]
			elif not (wars_by[x] as Array).has(wid):
				(wars_by[x] as Array).append(wid)
	var idx := {"foes": foes, "wars": wars_by}
	c["war_idx"] = idx
	return idx

static func wars_dirty(s: Dictionary) -> void:
	(s["_c"] as Dictionary).erase("war_idx")

static func at_war(s: Dictionary, a: String, b: String) -> bool:
	if a == b:
		return false
	if a == "REB" or b == "REB":
		return true
	var f: Dictionary = war_index(s)["foes"]
	return f.has(a) and (f[a] as Dictionary).has(b)

static func wars_of(s: Dictionary, cid: String) -> Array:
	return (war_index(s)["wars"].get(cid, []) as Array).duplicate()

static func enemies_of(s: Dictionary, cid: String) -> Array:
	var out: Array = []
	for wid in wars_of(s, cid):
		var w: Dictionary = s["wars"][wid]
		var foes: Array = w["defenders"] if cid in w["attackers"] else w["attackers"]
		for f in foes:
			if f not in out and s["countries"].get(f, {}).get("alive", false):
				out.append(f)
	return out

static func rel_key(a: String, b: String) -> String:
	return Util.pair_key(a, b)

static func rel(s: Dictionary, a: String, b: String) -> Dictionary:
	var k := Util.pair_key(a, b)
	var rels: Dictionary = s["relations"]
	if not rels.has(k):
		rels[k] = {"op": {a: 0.0, b: 0.0}, "trust": 50.0, "alliance": false, "defensive": false, "nap_until": -1,
			"access": {a: false, b: false}, "trade": false, "guarantee": {a: false, b: false}, "overlord": "",
			"truce_until": -1, "sanction": {a: false, b: false}, "improving": {a: 0, b: 0}, "wars_fought": 0, "gifted": 0.0,
			"embargo": {a: false, b: false}, "last_action": {}}
	return rels[k]

static func opinion(s: Dictionary, from: String, to: String) -> float:
	return float(rel(s, from, to)["op"].get(from, 0.0))

static func add_opinion(s: Dictionary, from: String, to: String, v: float) -> void:
	var r := rel(s, from, to)
	r["op"][from] = clampf(float(r["op"].get(from, 0.0)) + v, Const.OPINION_MIN, Const.OPINION_MAX)
	rel_touch(s, from, to)

## Every code path that writes a float into a relation record (opinion, trust, gifted) marks the pair here, so the end-of-turn
## quantisation only visits records that can have changed. Absent set = nothing known: the next pass visits all records and starts it.
static func rel_touch(s: Dictionary, a: String, b: String) -> void:
	var d: Variant = s["_c"].get("rel_dirty")
	if d != null:
		(d as Dictionary)[Util.pair_key(a, b)] = true

static func rel_touch_key(s: Dictionary, k: String) -> void:
	var d: Variant = s["_c"].get("rel_dirty")
	if d != null:
		(d as Dictionary)[k] = true

static func allied(s: Dictionary, a: String, b: String) -> bool:
	return a != b and bool(rel(s, a, b)["alliance"])

static func overlord_of(s: Dictionary, cid: String) -> String:
	return str(s["countries"].get(cid, {}).get("overlord", ""))

## Vassals of `cid` in country-key order. Indexed once per `_c` build (every rebuild_caches creates a new one); code that changes an
## overlord link or a country's `alive` flag calls `vassals_dirty`.
static func vassals_of(s: Dictionary, cid: String) -> Array:
	var c: Dictionary = s["_c"]
	var idx: Dictionary = c.get("vassal_idx", {})
	if idx.is_empty() and not c.has("vassal_idx"):
		for oid in s["countries"]:
			var cc: Dictionary = s["countries"][oid]
			if cc.get("alive", false):
				var ov: String = cc.get("overlord", "")
				if ov != "":
					if idx.has(ov):
						(idx[ov] as Array).append(oid)
					else:
						idx[ov] = [oid]
		c["vassal_idx"] = idx
	return (idx.get(cid, []) as Array).duplicate()

static func vassals_dirty(s: Dictionary) -> void:
	(s["_c"] as Dictionary).erase("vassal_idx")

## Round every float in the state to a 1e-6 grid. Applied at the end of each turn and right after
## loading a save, so that JSON float round-trips (which can differ in the last bit) can never make
## a restored campaign diverge from an uninterrupted one.
## Quantises one top-level table of the state exactly as quantize(s) does for that key (the caches `_c` are skipped).
static func quantize_key(s: Dictionary, k: String) -> void:
	if k == "_c":
		return
	var x: Variant = s[k]
	if x is float:
		var q := snappedf(x, 0.000001)
		if q != x:
			s[k] = q
	elif x is Dictionary or x is Array:
		if k == "relations" and s.has("countries"):
			_quantize_relations_dirty(s, x)
		elif (k == "countries" or k == "provinces") and x is Dictionary and str(s.get("scope", {}).get("mode", "")) == "regional":
			for id in x:   # the frozen outer world is stored quantised already
				var e: Variant = x[id]
				if e is Dictionary and not bool((e as Dictionary).get("outer", false)):
					quantize(e)
		else:
			quantize(x)

## Quantises one entry of a table (a country or province record); thread-safe for distinct entries.
static func quantize_entry(tbl: Dictionary, id: Variant) -> void:
	quantize(tbl[id])

static func quantize(v: Variant) -> Variant:
	if v is float:
		return snappedf(v, 0.000001)
	if v is Dictionary:
		var d: Dictionary = v
		for k in d:
			var x: Variant = d[k]
			if x is float:
				var q := snappedf(x, 0.000001)
				if q != x:
					d[k] = q
			elif x is Dictionary or x is Array:
				if k == "relations" and d.has("countries"):
					_quantize_relations(x)
				elif k != "_c":
					quantize(x)
		return d
	if v is Array:
		var a: Array = v
		for i in a.size():
			var x: Variant = a[i]
			if x is float:
				var q := snappedf(x, 0.000001)
				if q != x:
					a[i] = q
			elif x is Dictionary or x is Array:
				quantize(x)
		return a
	return v

## Relation records are ~9k small dictionaries on the extended map; their layout is fixed (floats only in op/trust/gifted), so
## they get a specialised pass. A record with extra fields falls back to the generic walk.
const _REL_FIELDS := 16

static func _quantize_relations_dirty(s: Dictionary, rels: Dictionary) -> void:
	var d: Variant = s["_c"].get("rel_dirty")
	if d == null:
		_quantize_relations(rels)
		s["_c"]["rel_dirty"] = {}
		return
	var one := {}
	for k in d:
		if rels.has(k):
			one[k] = rels[k]
	_quantize_relations(one)
	(d as Dictionary).clear()

static func _quantize_relations(rels: Dictionary) -> void:
	for k in rels:
		var r: Dictionary = rels[k]
		if r.size() != _REL_FIELDS:
			quantize(r)
			continue
		var op: Dictionary = r["op"]
		for x in op:
			var v: Variant = op[x]
			if v is float:
				var q := snappedf(v, 0.000001)
				if q != v:
					op[x] = q
			else:
				quantize(v)
		var tr: Variant = r["trust"]
		if tr is float:
			var q2 := snappedf(tr, 0.000001)
			if q2 != tr:
				r["trust"] = q2
		var gf: Variant = r["gifted"]
		if gf is float:
			var q3 := snappedf(gf, 0.000001)
			if q3 != gf:
				r["gifted"] = q3
