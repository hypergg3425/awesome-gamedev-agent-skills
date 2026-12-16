extends RefCounted
## Deep state validator used by the audit soak / fuzz scenes (tests/au_soak, tests/au_fuzz) and t_audit. Returns human readable problems.
## Goes well beyond Saves.validate_state: finite numbers everywhere, ranges, dangling references, impossible placements.

static func check(s: Dictionary) -> Array:
	var errs: Array = []
	errs.append_array(Saves.validate_state(s))
	_finite(s, "", errs, 0)
	var cs: Dictionary = s["countries"]
	for cid in cs:
		var c: Dictionary = cs[cid]
		if not bool(c.get("alive", false)):
			continue
		if bool(c.get("outer", false)):
			continue
		for k in ["manpower", "debt", "inflation"]:
			if float(c.get(k, 0.0)) < -0.001:
				errs.append("%s %s negative %f" % [cid, k, float(c[k])])
		for k in ["stability", "legitimacy"]:
			var v := float(c.get(k, 50.0))
			if v < -0.001 or v > 100.001:
				errs.append("%s %s out of 0..100: %f" % [cid, k, v])
		for g in c.get("stock", {}):
			if float(c["stock"][g]) < -0.001:
				errs.append("%s stock %s negative %f" % [cid, g, float(c["stock"][g])])
		if float(c.get("gold", 0.0)) < -1.0e7:
			errs.append("%s gold absurd %f" % [cid, float(c["gold"])])
		var tr := float(c.get("tax_rate", 0.25))
		if tr < 0.0499 or tr > 0.6001:
			errs.append("%s tax_rate %f" % [cid, tr])
		var ov: String = str(c.get("overlord", ""))
		if ov != "" and (not cs.has(ov) or not bool(cs[ov].get("alive", false))):
			errs.append("%s overlord %s missing/dead" % [cid, ov])
		if cid != "REB" and GS.owned(s, cid).is_empty() and not bool(c.get("native", false)):
			errs.append("%s alive with no provinces" % cid)
		for q in c.get("recruit_queue", []):
			if not s["provinces"].has(q.get("pid", "")) or not Defs.units.has(q.get("uid", "")) or float(q.get("left", 0)) < 0:
				errs.append("%s bad recruit queue entry %s" % [cid, str(q)])
	for pid in s["provinces"]:
		var p: Dictionary = s["provinces"][pid]
		for bid in p.get("buildings", {}):
			if not Defs.buildings.has(bid):
				errs.append("%s unknown building %s" % [pid, bid])
			elif int(p["buildings"][bid]) <= 0:
				errs.append("%s building %s count %d" % [pid, bid, int(p["buildings"][bid])])
		for q in p.get("queue", []):
			if not Defs.buildings.has(q.get("bid", "")):
				errs.append("%s queue unknown building %s" % [pid, str(q)])
			if float(q.get("left", 0)) < 0:
				errs.append("%s queue negative left" % pid)
		var o: String = p.get("owner", "")
		if o != "" and cs.has(o) and not bool(cs[o].get("alive", false)):
			errs.append("%s owned by dead %s" % [pid, o])
		for k in ["stab", "unrest"]:
			var v := float(p.get(k, 0.0))
			if v < -0.001 or v > 100.001:
				errs.append("%s %s out of 0..100: %f" % [pid, k, v])
		if float(p.get("devastation", 0.0)) < -0.001 or float(p.get("devastation", 0.0)) > 1.001:
			errs.append("%s devastation %f" % [pid, float(p["devastation"])])
	for aid in s["armies"]:
		var a: Dictionary = s["armies"][aid]
		var ow: String = a.get("owner", "")
		if cs.has(ow) and not bool(cs[ow].get("alive", false)):
			errs.append("army %s owned by dead %s" % [aid, ow])
		if str(a.get("id", aid)) != aid:
			errs.append("army %s id field %s" % [aid, str(a.get("id"))])
		var total := 0.0
		for u in a.get("units", {}):
			var n := float(a["units"][u])
			if n < -0.001:
				errs.append("army %s negative units %s" % [aid, u])
			total += n
		if total <= 0.0:
			errs.append("army %s is empty but exists" % aid)
		for pid in a.get("path", []):
			if not s["provinces"].has(pid):
				errs.append("army %s path through unknown %s" % [aid, pid])
		var m := float(a.get("morale", 50.0))
		if m < -0.001 or m > 200.0:
			errs.append("army %s morale %f" % [aid, m])
	for wid in s["wars"]:
		var w: Dictionary = s["wars"][wid]
		for side in ["attackers", "defenders"]:
			for cid in w.get(side, []):
				if not cs.has(cid):
					errs.append("war %s unknown participant %s" % [wid, cid])
				elif not bool(w.get("ended", false)) and not bool(cs[cid].get("alive", false)):
					errs.append("open war %s has dead participant %s" % [wid, cid])
		if not bool(w.get("ended", false)):
			if (w.get("attackers", []) as Array).is_empty() or (w.get("defenders", []) as Array).is_empty():
				errs.append("open war %s has an empty side" % wid)
			for a in w.get("attackers", []):
				if a in w.get("defenders", []):
					errs.append("war %s: %s on both sides" % [wid, a])
	for key in s["relations"]:
		var parts: PackedStringArray = str(key).split("|")
		if parts.size() != 2 or not cs.has(parts[0]) or not cs.has(parts[1]):
			errs.append("relation key %s dangling" % key)
	for e in s["events"].get("pending", []):
		if not cs.has(e.get("cid", "")):
			errs.append("pending event for unknown country %s" % str(e.get("cid")))
	var uids := {}
	for e in s["events"].get("pending", []):
		if uids.has(e.get("uid", "")):
			errs.append("duplicate pending event uid %s" % str(e.get("uid")))
		uids[e.get("uid", "")] = true
	for co in s["coalitions"]:
		for m in (s["coalitions"][co] as Dictionary).get("members", []):
			if not cs.has(m):
				errs.append("coalition %s dangling member %s" % [co, m])
	for k in ["history", "notes", "battle_log"]:
		if (s[k] as Array).size() > 5000:
			errs.append("%s unbounded: %d" % [k, (s[k] as Array).size()])
	for pid in s["players"]:
		if not cs.has(pid):
			errs.append("player %s missing" % pid)
	return errs

static func _finite(v: Variant, path: String, errs: Array, depth: int) -> void:
	if errs.size() > 60 or depth > 8:
		return
	match typeof(v):
		TYPE_FLOAT:
			if is_nan(v) or is_inf(v):
				errs.append("non-finite at " + path)
		TYPE_DICTIONARY:
			for k in v:
				if depth == 0 and k == "_c":
					continue
				_finite(v[k], path + "/" + str(k), errs, depth + 1)
		TYPE_ARRAY:
			for i in (v as Array).size():
				_finite(v[i], path + "[%d]" % i, errs, depth + 1)

## Stuck wars: open for more than `age` turns with no battle/occupation change are reported as counts only.
static func stuck_wars(s: Dictionary, age: int = 80) -> int:
	var n := 0
	for wid in s["wars"]:
		var w: Dictionary = s["wars"][wid]
		if not bool(w.get("ended", false)) and int(s["turn"]) - int(w.get("start_turn", 0)) > age:
			n += 1
	return n
