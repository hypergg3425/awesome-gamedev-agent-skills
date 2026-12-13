extends TestCase
## The optimised trade computation (flattened edges, integer country ids, memoised war/embargo checks) must equal the straightforward version
## (kept below, copied from before the change): same incomes, provinces, flows, power, and the same relation records created in the same order.

static func _ref_edge_ok(s: Dictionary, pa: String, pb: String, link: String) -> bool:
	var a: Dictionary = s["provinces"][pa]
	var b: Dictionary = s["provinces"][pb]
	var ca: String = a["controller"]
	var cb: String = b["controller"]
	if ca == "" or cb == "":
		return ca == cb or ca == "" or cb == ""
	if ca == cb and link == "land" and a["owner"] == b["owner"]:
		return true   # inside one country: no war, embargo or blockade can apply
	if GS.at_war(s, ca, cb) or GS.at_war(s, a["owner"], b["owner"]):
		return false
	if ca != cb:
		var r := GS.rel(s, ca, cb)
		if r["embargo"].get(ca, false) or r["embargo"].get(cb, false) or r["sanction"].get(ca, false) or r["sanction"].get(cb, false):
			return false
	if link != "land":
		if link == "lane":
			if int(a["buildings"].get("port", 0)) < 1 or int(b["buildings"].get("port", 0)) < 1:
				return false
		if TradeSystem._blockaded_province(s, pa) or TradeSystem._blockaded_province(s, pb):
			return false
	return true

static func _ref_compute(s: Dictionary) -> Dictionary:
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
	var heap := TradeSystem.MinHeap.new()
	var power := {}
	var own: Array = []
	var ctl: Array = []
	own.resize(n)
	ctl.resize(n)
	for i in n:
		var pid: String = ids[i]
		var p: Dictionary = s["provinces"][pid]
		if p.get("outer", false):   # frozen outer world: no hubs, no routes, no payouts
			own[i] = ""
			ctl[i] = ""
			continue
		own[i] = p["owner"]
		ctl[i] = p["controller"]
		if p["owner"] == "":
			continue
		var pm := Mods.province(s, pid)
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
		var infra := float(Mods.province(s, upid).get("infra", 0.0))
		var step := 1.0 - clampf(infra * 0.05, 0.0, 0.3)
		var cu: String = ctl[u]
		var ou: String = own[u]
		for e in TradeSystem._edges_of(upid):
			var v: int = e[0]
			if own[v] == "":
				continue
			var cv: String = ctl[v]
			if not (cu == "" or cv == "" or (cu == cv and ou == own[v] and e[1] == "land")):
				if not _ref_edge_ok(s, upid, e[3], e[1]):
					continue
			var nd := du + float(e[2]) * step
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
				var tf := (TradeSystem.BASE_TARIFF + Mods.get_mod(s, cown, "tariff")) * (0.5 if rr["trade"] else 1.0)
				tf = clampf(tf, 0.0, 0.1)
				tariffs += tf
				tariff_payees.append([cown, tf])
			hops += 1
			cur = pred[cur]
		var gross := cv * maxf(0.0, 1.0 - TradeSystem.LOSS_PER_HOP * float(hops))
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
	return res


## Makes the situation awkward on purpose: occupied provinces, embargoes, sanctions and a war between neighbours (the clones are compared, `s` is then dropped).
func _stir(s: Dictionary, salt: int) -> void:
	var ids: Array = Defs.province_ids
	var made_war := false
	for i in ids.size():
		var pid: String = ids[i]
		var p: Dictionary = s["provinces"][pid]
		if p["owner"] == "" or p["owner"] == "REB" or (i + salt) % 7 != 0:
			continue
		for nb in Defs.neighbors(pid):
			var o: String = s["provinces"][nb]["owner"]
			if o != "" and o != "REB" and o != p["owner"]:
				if (i + salt) % 14 == 0:
					p["controller"] = o
				else:
					var r := GS.rel(s, p["owner"], o)
					if (i + salt) % 3 == 0:
						r["embargo"][p["owner"]] = true
					else:
						r["sanction"][o] = true
					if not made_war and salt % 2 == 0:
						made_war = true
						DiplomacySystem.start_war(s, [p["owner"]], [o], "conquest", [], false)
				break

func _check(sc: String, turns: int, seed_: int) -> void:
	var s := new_state(sc, "", "normal", seed_)
	s["players"] = []
	for t in turns:
		TurnManager.end_turn(s)
		_stir(s, t)
		var a: Dictionary = JSON.parse_string(JSON.stringify(s))   # two identical states: the reference creates relation records too
		var b: Dictionary = JSON.parse_string(JSON.stringify(s))
		a["_c"] = {}
		b["_c"] = {}
		GS.rebuild_caches(a)
		GS.rebuild_caches(b)
		var ra := TradeSystem.compute(a)
		var rb := _ref_compute(b)
		eq(JSON.stringify(ra), JSON.stringify(rb), "%s turn %d: trade result identical" % [sc, int(s["turn"])])
		eq(JSON.stringify(a["relations"].keys()), JSON.stringify(b["relations"].keys()), "%s turn %d: relation records created in the same order" % [sc, int(s["turn"])])

func test_modern_world() -> void:
	_check("modern_world", 6, 41)

func test_medieval_europe() -> void:
	_check("medieval_europe", 6, 42)

func test_early_modern_wars() -> void:
	_check("early_modern", 8, 43)
