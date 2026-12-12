class_name AutoQuality
extends RefCounted
## Decides when the running game should drop one performance tier on its own (Settings "performance" = auto, on a phone). Pure functions, tested.
## Frames are only judged while the player is panning / zooming (the engine sleeps when nothing changes, which would look like slow frames).

const SLOW_FRAME_MS := 38.0      ## average above this is under about 26 fps
const MIN_SAMPLES := 40          ## frames per judgement window
const SLOW_WINDOWS := 3          ## consecutive slow windows before a tier is dropped
const MAX_DROP := 2

## Average frame time (ms) of the window, ignoring single stalls above 400 ms (scene loads, turn resolution).
static func window_average(frames_ms: PackedFloat32Array) -> float:
	var sum := 0.0
	var n := 0
	for f in frames_ms:
		if f <= 400.0:
			sum += f
			n += 1
	return sum / float(n) if n > 0 else 0.0

## Returns {"slow": consecutive slow windows after this one, "drop": true when a tier should be dropped now}.
static func judge(frames_ms: PackedFloat32Array, slow_so_far: int, drop_so_far: int) -> Dictionary:
	if frames_ms.size() < MIN_SAMPLES or drop_so_far >= MAX_DROP:
		return {"slow": slow_so_far, "drop": false}
	if window_average(frames_ms) <= SLOW_FRAME_MS:
		return {"slow": 0, "drop": false}
	var n := slow_so_far + 1
	if n >= SLOW_WINDOWS:
		return {"slow": 0, "drop": true}
	return {"slow": n, "drop": false}
