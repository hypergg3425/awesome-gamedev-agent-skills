class_name TapRecognizer
extends RefCounted
## Central "was this really a tap?" decision for one pointer: a press that stays within a movement slop (10 dp scaled by
## the screen density, in virtual pixels) and, optionally, ends within a maximum duration is a tap. Anything that moved
## further (a pan, a scroll, a swipe across buttons) is never a tap, however short. Used by the map gesture layer, the
## custom list controls and `TapGuard` (which applies it to every button).

const SLOP_DP := 10.0
const SLOP_MIN_PX := 10.0
const SLOP_MAX_PX := 24.0

var active := false
var moved := false
var origin := Vector2.ZERO
var _t0_ms := 0

## Slop in virtual pixels: SLOP_DP converted with the real screen density, clamped so that a tiny and a huge screen both
## tolerate finger jitter without turning a short drag into a tap.
static func slop_px() -> float:
	return clampf(Layout.dp_px(SLOP_DP), SLOP_MIN_PX, SLOP_MAX_PX)

func begin(pos: Vector2) -> void:
	active = true
	moved = false
	origin = pos
	_t0_ms = Time.get_ticks_msec()

## Feeds a pointer position; returns true once the pointer has left the slop circle (and stays "moved" afterwards).
func move(pos: Vector2) -> bool:
	if active and not moved and pos.distance_to(origin) > slop_px():
		moved = true
	return moved

func cancel() -> void:
	moved = true

func held_sec() -> float:
	return float(Time.get_ticks_msec() - _t0_ms) / 1000.0

## Ends the press; true when it was a tap (never moved beyond the slop, shorter than `max_sec` when that is > 0).
func finish(pos: Vector2, max_sec: float = 0.0) -> bool:
	var was_active := active
	move(pos)
	active = false
	return was_active and not moved and (max_sec <= 0.0 or held_sec() <= max_sec)
