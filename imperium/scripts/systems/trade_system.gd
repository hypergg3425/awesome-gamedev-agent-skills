class_name TradeSystem
extends RefCounted
## Trade flows over real map connectivity. Each province's commerce flows to the cheapest reachable
## trade hub (market / port / trading centre / capital) along land borders and sea lanes. Wars,
## embargoes, sanctions and blockades cut edges. Transit countries collect tariffs, hub owners
## collect handling fees, trade agreements halve tariffs and add a bonus.

const LOSS_PER_HOP := 0.03
const BASE_TARIFF := 0.02

class MinHeap:
	var keys := PackedFloat64Array()
	var vals := PackedInt32Array()
	var top_key := 0.0
	var top_val := 0
	func push(k: float, v: int) -> void:
		keys.append(k)
		vals.append(v)
		var i := keys.size() - 1
		while i > 0:
			var par := (i - 1) / 2
			if keys[par] <= keys[i]:
				break
			var tk := keys[par]
			keys[par] = keys[i]
			keys[i] = tk
			var tv := vals[par]
			vals[par] = vals[i]
			vals[i] = tv
			i = par
	## Removes the smallest entry; read it from top_key / top_val.
	func pop() -> void:
		top_key = keys[0]
		top_val = vals[0]
		var last := keys.size() - 1
		var lk := keys[last]
		var lv := vals[last]
		keys.resize(last)
		vals.resize(last)
		if last > 0:
			keys[0] = lk
			vals[0] = lv
			var i := 0
			while true:
				var l := 2 * i + 1
				var r := l + 1
				var m := i
				if l < last and keys[l] < keys[m]:
					m = l
				if r < last and keys[r] < keys[m]:
					m = r
				if m == i:
					break
				var tk := keys[m]
				keys[m] = keys[i]
				keys[i] = tk
				var tv := vals[m]
				vals[m] = vals[i]
				vals[i] = tv
				i = m
	func is_empty() -> bool:
		return keys.is_empty()

static func edge_ok(s: Dictionary, pa: String, pb: String, link: String) -> bool:
	var a: Dictionary = s["provinces"][pa]
	var b: Dictionary = s["provinces"][pb]
	var ca: String = a["controller"]
	var cb: String = b["controller"]
	if ca == "" or cb == "":
		return ca == cb or ca == "" or cb == ""
	if ca == cb and link == "land" and a["owner"] == b["owner"]:
		return true   # inside one country: no war, embargo or blockade can apply
	if not _pair_ok(s, ca, cb, a["owner"], b["owner"]):
		return false
	return link == "land" or _link_ok(s, a, b, pa, pb, link)

## Sea-link part of `edge_ok`: ports on lanes, blockades.
static func _link_ok(s: Dictionary, a: Dictionary, b: Dictionary, pa: String, pb: String, link: String) -> bool:
	if link == "lane":
		if int(a["buildings"].get("port", 0)) < 1 or int(b["buildings"].get("port", 0)) < 1:
			return false
	return not (_blockaded_province(s, pa) or _blockaded_province(s, pb))

## War / embargo / sanction part of `edge_ok`: depends only on the two controllers and owners (`compute` remembers the answer per country combination).
static func _pair_ok(s: Dictionary, ca: String, cb: String, oa: String, ob: String) -> bool:
	if GS.at_war(s, ca, cb) or GS.at_war(s, oa, ob):
		return false
	if ca != cb:
		var r := GS.rel(s, ca, cb)
		if r["embargo"].get(ca, false) or r["embargo"].get(cb, false) or r["sanction"].get(ca, false) or r["sanction"].get(cb, false):
			return false
	return true

static func _blockaded_province(s: Dictionary, pid: String) -> bool:
	return NavalSystem.is_blockaded(s, pid)

## Static graph edges of a province ([neighbour, kind, cost]); the graph only depends on the active map set.
static var _edge_cache: Dictionary = {}
static var _edge_cache_set := ""

static func _edges_of(pid: String) -> Array:
	if _edge_cache_set != Defs.map_set:
		_edge_cache.clear()
		_edge_cache_set = Defs.map_set
	var cached: Variant = _edge_cache.get(pid)
	if cached != null:
		return cached
	var edges: Array = []
	for nb in Defs.neighbors(pid):
		edges.append([Defs.province_index[nb], "land", 1.0, nb])
	for sl in Defs.sea_links(pid):
		var cost := 1.0 + float(sl[2]) / 900.0 if sl[1] == "lane" else 1.6
		edges.append([Defs.province_index[sl[0]], str(sl[1]), cost, sl[0]])
	_edge_cache[pid] = edges
	return edges

## The same edges as `_edges_of`, flattened per province index for the inner Dijkstra loop: [targets, costs, link names, target province ids].
static var _adj: Array = []
static var _adj_set := ""

static func _adj_of(u: int, pid: String) -> Array:
	if _adj_set != Defs.map_set or _adj.size() != Defs.province_ids.size():
		_adj = []
		_adj.resize(Defs.province_ids.size())
		_adj_set = Defs.map_set
	var hit: Variant = _adj[u]
	if hit != null:
		return hit
	var to := PackedInt32Array()
	var cost := PackedFloat64Array()
	var links: Array = []
	var pids: Array = []
	for e in _edges_of(pid):
		to.append(int(e[0]))
		cost.append(float(e[2]))
		links.append(e[1])
		pids.append(e[3])
	var adj := [to, cost, links, pids]
	_adj[u] = adj
	return adj

static func _num(num: Dictionary, cid: String) -> int:
	var n: Variant = num.get(cid)
	if n == null:
		n = num.size()
		num[cid] = n
	return n

static func compute(s: Dictionary) -> Dictionary:
	var ids: Array = Defs.province_ids
	var n := ids.size()
	var idx: Dictionary = Defs.province_index
	var dist := PackedFloat64Array()
	dist.resize(n)
	dist.fill(1e18)
	var pred := PackedInt32Array()
	pred.resize(n)
	pred.fill(-1)
	var hub_of := PackedInt32Array()
	hub_of.resize(n)
	hub_of.fill(-1)
	var heap := MinHeap.new()
	var step_of := PackedFloat64Array()   # per-hop cost factor of an owned province (its infrastructure)
	step_of.resize(n)
	step_of.fill(1.0)
	var power := {}
	var own: Array = []
	var ctl: Array = []
	own.resize(n)
	ctl.resize(n)
	var own_i := PackedInt32Array()   # country numbers (0 = nobody) for the inner loop; strings stay for the rare checks
	var ctl_i := PackedInt32Array()
	own_i.resize(n)
	ctl_i.resize(n)
	var num := {"": 0}
	var pair_memo := {}
	for i in n:
		var pid: String = ids[i]
		var p: Dictionary = s["provinces"][pid]
		if p.get("outer", false):   # frozen outer world: no hubs, no routes, no payouts
			own[i] = ""
			ctl[i] = ""
			continue
		own[i] = p["owner"]
		ctl[i] = p["controller"]
		own_i[i] = _num(num, own[i])
		ctl_i[i] = _num(num, ctl[i])
		if p["owner"] == "":
			continue
		var pm := Mods.province(s, pid)
		step_of[i] = 1.0 - clampf(float(pm.get("infra", 0.0)) * 0.05, 0.0, 0.3)
		var pw := float(pm.get("trade_power", 0.0))
		var cc: Dictionary = s["countries"].get(p["owner"], {})
		if cc.get("capital", "") == pid:
			pw += 1.0
		power[i] = pw
		if pw >= 1.0 and p["controller"] != "":
			var d0 := 2.0 - 0.5 * minf(pw, 3.0)
			dist[i] = d0
			hub_of[i] = i
			heap.push(d0, i)
	while not heap.is_empty():
		heap.pop()
		var du := heap.top_key
		var u := heap.top_val
		if du > dist[u]:
			continue
		var upid: String = ids[u]
		var step := step_of[u]
		var cu := ctl_i[u]
		var ou := own_i[u]
		var adj := _adj_of(u, upid)
		var to: PackedInt32Array = adj[0]
		var cost: PackedFloat64Array = adj[1]
		var links: Array = adj[2]
		for k in to.size():
			var v := to[k]
			if own_i[v] == 0:
				continue
			var cv := ctl_i[v]
			if not (cu == 0 or cv == 0 or (cu == cv and ou == own_i[v] and links[k] == "land")):
				var key := ((cu * 4096 + cv) * 4096 + ou) * 4096 + own_i[v]
				var ok: Variant = pair_memo.get(key)
				if ok == null:
					ok = _pair_ok(s, ctl[u], ctl[v], own[u], own[v])
					pair_memo[key] = ok
				if not ok:
					continue
				if links[k] != "land" and not _link_ok(s, s["provinces"][upid], s["provinces"][adj[3][k]], upid, adj[3][k], links[k]):
					continue
			var nd := du + cost[k] * step
			if nd < dist[v]:
				dist[v] = nd
				pred[v] = u
				hub_of[v] = hub_of[u]
				heap.push(nd, v)
	# payouts
	var income := {}
	var by_province := {}
	var flows: Array = []
	var foreign_goods := {}
	var commerce_total := 0.0
	for i in n:
		var pid: String = ids[i]
		var p: Dictionary = s["provinces"][pid]
		var owner: String = p["owner"]
		if owner == "" or owner == "REB" or p.get("outer", false):
			continue
		var cv := float(EconomySystem.province_calc(s, pid)["commerce"])
		commerce_total += cv
		var payee: String = p["controller"]
		if payee != owner:
			# occupation: the occupier takes a share, the owner loses it
			if payee != "" and payee != "REB":
				income[payee] = float(income.get(payee, 0.0)) + cv * 0.35
			continue
		if hub_of[i] < 0:
			income[owner] = float(income.get(owner, 0.0)) + cv * 0.4
			by_province[pid] = {"hub": "", "value": cv * 0.4, "hops": 0}
			continue
		var h: int = hub_of[i]
		var hpid: String = ids[h]
		var hops := 0
		var cur := i
		var tariffs := 0.0
		var tariff_payees: Array = []
		var hub_owner: String = s["provinces"][hpid]["controller"]
		while cur != h and cur != -1:
			var cpid: String = ids[cur]
			var cown: String = s["provinces"][cpid]["controller"]
			if cur != i and cown != owner and cown != "" and cown != hub_owner:
				var rr := GS.rel(s, owner, cown)
				var tf := (BASE_TARIFF + Mods.get_mod(s, cown, "tariff")) * (0.5 if rr["trade"] else 1.0)
				tf = clampf(tf, 0.0, 0.1)
				tariffs += tf
				tariff_payees.append([cown, tf])
			hops += 1
			cur = pred[cur]
		var gross := cv * maxf(0.0, 1.0 - LOSS_PER_HOP * float(hops))
		var fee := 0.0
		if hub_owner != owner and hub_owner != "":
			fee = 0.06 + 0.02 * minf(float(power.get(h, 1.0)), 4.0)
			var rr2 := GS.rel(s, owner, hub_owner)
			if rr2["trade"]:
				fee *= 0.75   # a trade agreement lowers the hub's fee; it never creates money
			income[hub_owner] = float(income.get(hub_owner, 0.0)) + gross * fee
			foreign_goods[hub_owner] = float(foreign_goods.get(hub_owner, 0.0)) + gross
		for tp in tariff_payees:
			income[tp[0]] = float(income.get(tp[0], 0.0)) + gross * float(tp[1])
		income[owner] = float(income.get(owner, 0.0)) + gross * maxf(0.0, 1.0 - fee - tariffs)
		by_province[pid] = {"hub": hpid, "value": gross, "hops": hops}
		if hops >= 1 and hops <= 12:
			flows.append([pid, hpid, gross])
	var res := {"turn": s["turn"], "paid": 0.0, "commerce": commerce_total, "income": income, "by_province": by_province, "flows": flows, "power": power}
	NavalSystem.adjust_trade(s, res)   # blockades / raiding change the incomes
	var paid := 0.0
	for k in res["income"]:
		paid += float(res["income"][k])
	# invariant: trade only redistributes money. Merchant-fleet bonuses must not make payouts exceed the commerce generated.
	if paid > commerce_total and paid > 0.0:
		var k := commerce_total / paid
		for cid2 in res["income"]:
			res["income"][cid2] = float(res["income"][cid2]) * k
		paid = commerce_total
	res["paid"] = paid
	s["_c"]["trade"] = res
	if SimLod.active(s):
		s["trade_lod"] = res   # kept in the saved state: SimLod reuses it on the next turn (see SimLod.trade_skips)
	return res

static func ensure(s: Dictionary) -> Dictionary:
	var t: Variant = s["_c"].get("trade")
	if t != null and int((t as Dictionary).get("turn", -1)) == int(s["turn"]):
		return t
	if SimLod.trade_reusable(s):
		return _from_state(s)
	return compute(s)

## The previous turn's result, kept in the state by SimLod; JSON turns the integer keys of `power` into strings, so they are restored here.
static func _from_state(s: Dictionary) -> Dictionary:
	var t: Variant = s["_c"].get("trade")
	if t != null and (t as Dictionary).get("lod", false):
		return t
	var res: Dictionary = (s["trade_lod"] as Dictionary).duplicate()
	var pw := {}
	for k in res["power"]:
		pw[int(k)] = res["power"][k]
	res["power"] = pw
	res["lod"] = true
	s["_c"]["trade"] = res
	return res

static func country_trade(s: Dictionary, cid: String) -> Dictionary:
	var t := ensure(s)
	return {"income": float(t["income"].get(cid, 0.0))}

static func has_market_access(s: Dictionary, cid: String) -> bool:
	var ports := 0
	var blocked := 0
	for pid in GS.owned(s, cid):
		if int(s["provinces"][pid]["buildings"].get("port", 0)) > 0:
			ports += 1
			if _blockaded_province(s, pid):
				blocked += 1
	if ports > 0 and blocked * 2 >= ports and blocked > 0:
		# a land route might remain: check an unblockaded neighbouring market
		for pid in GS.owned(s, cid):
			for nb in Defs.neighbors(pid):
				var o: String = s["provinces"][nb]["owner"]
				if o != cid and o != "" and not GS.at_war(s, cid, o) and int(s["provinces"][nb]["buildings"].get("market", 0)) > 0:
					return true
		return false
	return true

static func invalidate(s: Dictionary) -> void:
	s["_c"].erase("trade")   # an LOD state keeps `trade_lod`: odd turns deliberately reuse it (SimLod.trade_skips)

## Record material consumption (construction, recruitment) for market pricing.
static func record_use(s: Dictionary, res: String, amount: float) -> void:
	var d: Dictionary = s["_c"].get("demand", {})
	d[res] = float(d.get(res, 0.0)) + amount
	s["_c"]["demand"] = d

## Update global market prices from this turn's production and demand.
static func update_market(s: Dictionary, production: Dictionary, demand: Dictionary) -> void:
	var extra := EconomyDepth.demand_extra(s)
	for k in ["iron", "wood", "stone", "coal", "lux", "food"]:
		var sup := float(production.get(k, 0.0)) + 60.0
		var dem := float(demand.get(k, 0.0)) + float(extra.get(k, 0.0)) + 60.0
		var base := float(EconomySystem.BASE_PRICE[k])
		var target := base * pow(clampf(dem / sup, 0.55, 1.9), 0.55)
		var m: Dictionary = s["market"][k]
		m["price"] = snappedf(lerpf(float(m["price"]), target, 0.3), 0.001)
		m["supply"] = sup
		m["demand"] = dem
	EconomyDepth.record_history(s)
