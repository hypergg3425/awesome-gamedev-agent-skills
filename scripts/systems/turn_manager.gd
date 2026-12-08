class_name TurnManager
extends RefCounted
## Orchestrates one full turn (one season). Order matters and is documented in
## docs/TECHNICAL_ARCHITECTURE.md: orders -> AI -> movement/combat -> economy -> population -> diplomacy -> events -> victory.

static func end_turn(s: Dictionary) -> Dictionary:
	var run := TurnRun.new(s)
	while not run.advance(1.0e9):
		pass
	return run.summary

## Starts a turn that a front end advances slice by slice (see TurnRun.advance); the result is identical to end_turn.
static func begin_turn(s: Dictionary) -> TurnRun:
	return TurnRun.new(s)

static func UnitUtil_total_regiments(s: Dictionary) -> float:
	var n := 0.0
	for aid in s["armies"]:
		n += UnitUtil.army_size(s["armies"][aid])
	return n
