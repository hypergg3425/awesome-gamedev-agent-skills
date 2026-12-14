class_name TurnRun
extends RefCounted
## One turn resolved as a sequence of small steps, so a front end can run them across frames (a phone must never freeze for a whole turn).
## The steps run in exactly the order of the former monolithic TurnManager.end_turn, on the main thread, so the result is identical
## however the steps are grouped into frames. `advance(budget_ms)` runs steps until the budget is spent; `TurnManager.end_turn` runs them all.

const SLICE_MS := 12.0   ## a per-country phase yields after this long (results never depend on where it yields)

var s: Dictionary
var summary := {"battles": [], "turn": 0, "timing": {}}
var done := false
## Longest single slice per step name (ms), for profiling.
var slice_ms := {}
## Total time per step name (ms), for the profiler and the diagnostics overlay.
var step_total_ms := {}
var _steps: Array[Callable] = []
var _step := 0
var _i := 0   ## position inside a chunked step
var _alive: Array = []
var _production := {}
var _t0 := 0
var _phase := ""

func _init(state: Dictionary) -> void:
	s = state
	if bool(s["game_over"]):
		summary = {"ok": false, "reason": "GAME_OVER"}
		done = true
		return
	summary["turn"] = s["turn"]
	_steps = [_begin, _ai, _recruit, _military_move, _military_fight, _supply, _naval, _military_rest, _pcalc, _trade, _economy, _population, _politics, _market,
		_diplomacy, _events, _victory, _finish_balance, _caches, _quantize]

## Progress 0..1 over the steps (chunked steps count their fraction).
func progress() -> float:
	return 1.0 if done else clampf((float(_step) + _frac()) / float(_steps.size()), 0.0, 1.0)

func _frac() -> float:
	return clampf(float(_i) / float(maxi(_alive.size(), 1)), 0.0, 0.99) if _i > 0 else 0.0

## Runs steps until `budget_ms` has elapsed (at least one step). Returns true when the turn is complete.
func advance(budget_ms: float) -> bool:
	var start := Time.get_ticks_usec()
	while not done:
		_run_step()
		if float(Time.get_ticks_usec() - start) / 1000.0 >= budget_ms:
			break
	return done

func _run_step() -> void:
	var t0 := Time.get_ticks_usec()
	var finished: bool = _steps[_step].call()
	var name := String(_steps[_step].get_method())
	var dt := float(Time.get_ticks_usec() - t0) / 1000.0
	slice_ms[name] = maxf(float(slice_ms.get(name, 0.0)), dt)
	step_total_ms[name] = float(step_total_ms.get(name, 0.0)) + dt
	if finished:
		_step += 1
		_i = 0
		if _step >= _steps.size():
			summary["step_ms"] = step_total_ms
			summary["ok"] = true
			done = true

func _spent(t0: int) -> bool:
	return float(Time.get_ticks_usec() - t0) / 1000.0 >= SLICE_MS

func _lap(key: String) -> void:
	summary["timing"][key] = int(summary["timing"].get(key, 0)) + Time.get_ticks_msec() - _t0
	_t0 = Time.get_ticks_msec()

func _begin() -> bool:
	SimExt.ensure(s)
	_t0 = Time.get_ticks_msec()
	s["_c"]["battles_turn"] = []
	s["_c"]["demand"] = {}
	GS.rebuild_caches(s)
	Mods.invalidate(s)
	SimLod.update(s)
	_alive = GS.alive_countries(s)
	return true

## 1. AI decisions (orders are executed in the movement phase below)
func _ai() -> bool:
	var t0 := Time.get_ticks_usec()
	while _i < _alive.size() and not _spent(t0):
		var cid: String = _alive[_i]
		_i += 1
		if cid not in s["players"] and SimLod.ai_runs(s, cid):
			AISystem.run(s, cid)
	if _i < _alive.size():
		return false
	_lap("ai")
	return true

## 2. recruitment queues, movement, battles, sieges, supply
func _recruit() -> bool:
	var t0 := Time.get_ticks_usec()
	while _i < _alive.size() and not _spent(t0):
		MilitarySystem.process_recruit_queue(s, _alive[_i])
		_i += 1
	return _i >= _alive.size()

func _military_move() -> bool:
	MilitarySystem.move_all(s)
	GS.rebuild_caches(s)
	return true

func _military_fight() -> bool:
	summary["battles"] = MilitarySystem.resolve_battles(s)
	MilitarySystem.process_sieges(s)
	GS.rebuild_caches(s)
	return true

func _supply() -> bool:
	MilitarySystem.process_supply(s)
	return true

func _naval() -> bool:
	NavalSystem.process_turn(s)
	return true

func _military_rest() -> bool:
	MilitarySystem.rebels_upkeep(s)
	GS.rebuild_caches(s)
	_lap("military")
	return true

## Warms the per-province economy cache. `_province_calc` is a pure read of the state, so after the lazily filled caches it reads (country and
## province modifiers) are warmed here on the main thread, the provinces are computed by worker threads in fixed chunks and stored by the
## main thread: the values are exactly those the lazy lookups would produce.
const _CALC_CHUNKS := 8
var _calc_out: Array = []
var _calc_todo: Array = []

func _calc_range(chunk: int) -> void:
	var out: Array = _calc_out[chunk]
	var n := _calc_todo.size()
	for i in range(chunk * n / _CALC_CHUNKS, (chunk + 1) * n / _CALC_CHUNKS):
		out.append(EconomySystem._province_calc(s, _calc_todo[i]))

func _pcalc() -> bool:
	var cache: Dictionary = s["_c"].get("pcalc", {})
	s["_c"]["pcalc"] = cache
	_calc_todo = []
	var reuse_trade := SimLod.trade_skips(s)   # then only the economy of countries that update in full needs province values (computed on demand)
	for pid in RegionScope.active_pids(s):
		var o: String = s["provinces"][pid]["owner"]
		if reuse_trade and SimLod.tier(s, o) >= 2 and not SimLod.due(s, o):
			continue
		if o != "" and o != "REB" and not cache.has(pid):
			Mods.country(s, o)
			Mods.province(s, pid)
			_calc_todo.append(pid)
	_calc_out = []
	for c in _CALC_CHUNKS:
		_calc_out.append([])
	var group := WorkerThreadPool.add_group_task(_calc_range, _CALC_CHUNKS, -1, true)
	WorkerThreadPool.wait_for_group_task_completion(group)
	var n := _calc_todo.size()
	for c in _CALC_CHUNKS:
		var out: Array = _calc_out[c]
		var base := c * n / _CALC_CHUNKS
		for k in out.size():
			cache[_calc_todo[base + k]] = out[k]
	_calc_todo = []
	_calc_out = []
	return true

## 3. economy of every country (trade cache is refreshed after occupation changes)
func _trade() -> bool:
	if not SimLod.trade_skips(s):
		TradeSystem.compute(s)
	_alive = GS.alive_countries(s)
	return true

func _economy() -> bool:
	var t0 := Time.get_ticks_usec()
	while _i < _alive.size() and not _spent(t0):
		var cid: String = _alive[_i]
		_i += 1
		var light := not SimLod.due(s, cid) and SimLodTick.can_light_economy(s["countries"][cid]) and GS.wars_of(s, cid).is_empty()
		var b := EconomySystem.process_turn(s, cid, light)
		if b.is_empty():
			continue
		for k in b["mats"]:
			_production[k] = float(_production.get(k, 0.0)) + float(b["mats"][k])
		_production["food"] = float(_production.get("food", 0.0)) + float(b["food_prod"])
		if light:
			SimLodTick.research(s["countries"][cid])
			continue
		var k := SimLod.elapsed(s, cid)
		ConstructionSystem.process_turn(s, cid, k)
		TechSystem.process_turn(s, cid)
		var rng := GS.rng_of(s)
		rng.haz_k = k
		SimExt.economy_phase(s, cid)
		rng.haz_k = 1
	if _i < _alive.size():
		return false
	_lap("economy")
	return true

## 4. population and politics
func _population() -> bool:
	PopulationSystem.process_turn(s)
	EconomySystem.invalidate_calc(s)
	_alive = GS.alive_countries(s)
	return true

func _politics() -> bool:
	var t0 := Time.get_ticks_usec()
	var rng := GS.rng_of(s)
	while _i < _alive.size() and not _spent(t0):
		var cid: String = _alive[_i]
		_i += 1
		if not SimLod.due(s, cid) and SimLodTick.can_light_politics(s["countries"][cid]) and GS.wars_of(s, cid).is_empty():
			SimLodTick.politics(s, cid)
			continue
		rng.haz_k = SimLod.elapsed(s, cid)
		PoliticsSystem.process_turn(s, cid)
		rng.haz_k = 1
	return _i >= _alive.size()

func _market() -> bool:
	SimExt.world_phase(s)
	var demand: Dictionary = s["_c"].get("demand", {})
	demand["food"] = float(demand.get("food", 0.0)) + DiplomacySystem.total_pop(s, "") * 0.0
	var tot_pop := 0.0
	for cid in GS.alive_countries(s):
		tot_pop += DiplomacySystem.total_pop(s, cid)
	demand["food"] = tot_pop * 0.97
	demand["iron"] = float(demand.get("iron", 0.0)) + TurnManager.UnitUtil_total_regiments(s) * 0.15
	TradeSystem.update_market(s, _production, demand)
	_lap("population")
	return true

## 5. diplomacy upkeep, events, victory
func _diplomacy() -> bool:
	DiplomacySystem.process_turn(s)
	DiplomacySystem.check_destroyed(s)
	return true

func _events() -> bool:
	EventSystem.process_turn(s)
	var keep: Array = []   # expire stale proposals
	for r in s["pending_requests"]:
		if int(s["turn"]) - int(r["turn"]) <= 8:
			keep.append(r)
	s["pending_requests"] = keep
	return true

func _victory() -> bool:
	VictorySystem.process_turn(s)
	VictorySystem.snapshot(s)
	_lap("end")
	return true

## a country that ended the turn overdrawn (a late-phase expense after its economy ran) takes the shortfall as a loan, like the economy phase does
func _finish_balance() -> bool:
	for cid in GS.alive_countries(s):
		var cc: Dictionary = s["countries"][cid]
		if float(cc["gold"]) < 0.0:
			cc["debt"] = float(cc["debt"]) - float(cc["gold"])
			cc["gold"] = 0.0
	s["turn"] = int(s["turn"]) + 1
	SimLod.finish(s)
	return true

func _caches() -> bool:
	GS.rebuild_caches(s)
	NavalSystem.ensure_fields(s)   # countries created during the turn (civil wars, independence) get the same defaults a loaded save would add
	return true

## Quantising: the big top-level tables are disjoint subtrees of the state, so worker threads snap them in parallel (same result as GS.quantize(s)).
const _CORE := ["countries", "provinces"]
const _Q_CHUNKS := 6
var _q_jobs: Array = []

func _q_run(i: int) -> void:
	var job: Array = _q_jobs[i]
	if job[0] == "ids":
		var tbl: Dictionary = job[1]
		for id in job[2]:
			GS.quantize_entry(tbl, id)
	else:
		for k in job[1]:
			GS.quantize_key(s, k)

func _quantize() -> bool:
	_q_jobs = []
	var regional := str(s.get("scope", {}).get("mode", "")) == "regional"
	for k in _CORE:
		if not s.has(k):
			continue
		var tbl: Dictionary = s[k]
		var ids: Array = tbl.keys()
		for c in _Q_CHUNKS:
			var part: Array = []
			for j in range(c * ids.size() / _Q_CHUNKS, (c + 1) * ids.size() / _Q_CHUNKS):
				var e: Variant = tbl[ids[j]]
				if e is Dictionary and not (regional and bool((e as Dictionary).get("outer", false))):
					part.append(ids[j])
			_q_jobs.append(["ids", tbl, part])
	_q_jobs.append(["keys", ["relations"] if s.has("relations") else []])
	var rest: Array = []
	for k in s:
		if k != "relations" and k not in _CORE:
			rest.append(k)
	_q_jobs.append(["keys", rest])
	var group := WorkerThreadPool.add_group_task(_q_run, _q_jobs.size(), -1, true)
	WorkerThreadPool.wait_for_group_task_completion(group)
	_q_jobs = []
	GS.save_rng(s)
	return true
