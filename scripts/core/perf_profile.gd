class_name PerfProfile
extends RefCounted
## Performance tiers (Settings "performance": auto | high | balanced | low) and what each one switches. One place decides
## so the map, the shaders, the overlay and the frame pacing agree. "auto" is High on desktop, Balanced on a phone with
## six or more cores and Low on weaker phones; the thresholds are estimates (no device was available to calibrate them).

const AUTO := "auto"
const HIGH := "high"
const BALANCED := "balanced"
const LOW := "low"
const TIERS: Array[String] = [AUTO, HIGH, BALANCED, LOW]
const MAP_DETAIL: Array[String] = ["auto", "classic", "extended"]
const FPS_CHOICES: Array[int] = [0, 30, 60]

## Province shader: FULL = 3-tap hillshade + fine octave, LITE = one tap + screen-space derivatives, FLAT = base colour only.
const RELIEF_FULL := 2
const RELIEF_LITE := 1
const RELIEF_FLAT := 0

static func is_mobile() -> bool:
	return OS.get_name() in ["Android", "iOS"]

## The concrete tier (never "auto").
static func tier() -> String:
	var t := str(Settings.get_value("performance"))
	if t == HIGH or t == BALANCED or t == LOW:
		return t
	return auto_tier()

static func auto_tier() -> String:
	if OS.get_name() == "Web":
		return BALANCED
	if not is_mobile():
		return HIGH
	return BALANCED if OS.get_processor_count() >= 6 else LOW

static func relief_level() -> int:
	match tier():
		HIGH:
			return RELIEF_FULL
		BALANCED:
			return RELIEF_LITE
	return RELIEF_FLAT

## Animated sea shimmer (the shader reads TIME, so it forces a redraw every frame); only on High with Settings "animations" on.
static func ocean_animated() -> bool:
	return tier() == HIGH and bool(Settings.get_value("animations"))

## Number of shallow-water coast bands drawn under the land (0..2).
static func coast_bands() -> int:
	match tier():
		HIGH:
			return 2
		BALANCED:
			return 1
	return 0

## Terrain relief glyphs (peaks, trees...) kept per 100 candidates at high zoom.
static func relief_marks_percent() -> int:
	match tier():
		HIGH:
			return 100
		BALANCED:
			return 55
	return 0

## Anti-aliased country / front lines (extra feather geometry).
static func border_aa() -> bool:
	return tier() != LOW

## Scale for particle and ember effects (menu embers, map sparks): 1.0 / 0.5 / 0.0.
static func fx_scale() -> float:
	match tier():
		HIGH:
			return 1.0
		BALANCED:
			return 0.5
	return 0.0

## Frame cap: an explicit 30 / 60 wins, otherwise Low plays at 30 and the rest at 60.
static func fps_cap() -> int:
	var f := int(Settings.get_value("fps_cap"))
	if f == 30 or f == 60:
		return f
	return 30 if tier() == LOW else 60

## Map set used for new games without a "map_set" of their own: Low auto-selects the 410-province map.
static func map_set_default() -> String:
	var d := str(Settings.get_value("map_detail"))
	if d == "classic" or d == "extended":
		return d
	return "classic" if tier() == LOW else "extended"

## True when nothing on the map needs a redraw while idle, so the engine may sleep between input events.
static func idle_sleep_allowed() -> bool:
	return not ocean_animated()
