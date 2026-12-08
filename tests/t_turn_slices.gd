extends TestCase
## The frame-sliced turn (TurnRun) must give exactly the monolithic result, and no single slice may be long (phone responsiveness).

func test_sliced_equals_monolithic() -> void:
	var a := new_state("early_modern", "", "normal", 21)
	var b := new_state("early_modern", "", "normal", 21)
	a["players"] = []
	b["players"] = []
	for t in 3:
		TurnManager.end_turn(a)
		var run := TurnManager.begin_turn(b)
		var slices := 0
		while not run.advance(0.0):   # budget 0: one step per slice (finest grouping)
			slices += 1
		ok(slices > 12, "turn is split into many slices (%d)" % slices)
		ok(run.summary.get("ok", false), "sliced turn reports ok")
	eq(state_hash(a), state_hash(b), "3 sliced turns == 3 monolithic turns")

func test_slice_length_bound() -> void:
	var s := new_state("early_modern", "", "normal", 22)
	s["players"] = []
	TurnManager.end_turn(s)
	var worst := 0.0
	var total := 0.0
	for t in 2:
		var run := TurnManager.begin_turn(s)
		while not run.done:
			var t0 := Time.get_ticks_usec()
			run.advance(0.0)
			var dt := float(Time.get_ticks_usec() - t0) / 1000.0
			worst = maxf(worst, dt)
			total += dt
	print("  [turn_slices] early_modern %s: worst slice %.0f ms, mean turn %.0f ms" % [Defs.map_set, worst, total / 2.0])
	ok(worst < 350.0, "no slice above 350 ms desktop (about 1.5 s on a slow phone is the hard ceiling): %.0f" % worst)

func test_progress_monotonic() -> void:
	var s := new_state("world_conquest", "", "normal", 23)
	s["players"] = []
	var run := TurnManager.begin_turn(s)
	var last := -1.0
	while not run.advance(0.0):
		ok(run.progress() >= last, "progress never goes back")
		last = run.progress()
	eq(run.progress(), 1.0, "progress ends at 1")
