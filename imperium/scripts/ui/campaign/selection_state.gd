class_name SelectionState
extends RefCounted
## Explicit selection model of the campaign map: what the player currently has selected and which transitions are legal.
## Pure data + rules (no nodes): `Game.selected_army` stays the one id the rest of the game reads, this class decides whether
## that id is still valid and which `Kind` it represents, and rejects impossible transitions (e.g. previewing a move with nothing
## selected). Stale ids (disbanded, merged away, captured, hidden under fog) are cleared by `sanitize` / `sync`.

enum Kind { NONE, PROVINCE_SELECTED, FRIENDLY_ARMY_SELECTED, FRIENDLY_FLEET_SELECTED, ARMY_STACK_SELECTION, MOVEMENT_PREVIEW, ENEMY_ARMY_INSPECTION }

## Legal transitions: from -> list of reachable kinds (every kind may fall back to NONE).
const ALLOWED := {
	Kind.NONE: [Kind.PROVINCE_SELECTED, Kind.FRIENDLY_ARMY_SELECTED, Kind.FRIENDLY_FLEET_SELECTED, Kind.ARMY_STACK_SELECTION, Kind.ENEMY_ARMY_INSPECTION],
	Kind.PROVINCE_SELECTED: [Kind.NONE, Kind.PROVINCE_SELECTED, Kind.FRIENDLY_ARMY_SELECTED, Kind.FRIENDLY_FLEET_SELECTED, Kind.ARMY_STACK_SELECTION, Kind.ENEMY_ARMY_INSPECTION],
	Kind.FRIENDLY_ARMY_SELECTED: [Kind.NONE, Kind.PROVINCE_SELECTED, Kind.FRIENDLY_ARMY_SELECTED, Kind.FRIENDLY_FLEET_SELECTED, Kind.ARMY_STACK_SELECTION, Kind.MOVEMENT_PREVIEW, Kind.ENEMY_ARMY_INSPECTION],
	Kind.FRIENDLY_FLEET_SELECTED: [Kind.NONE, Kind.PROVINCE_SELECTED, Kind.FRIENDLY_ARMY_SELECTED, Kind.FRIENDLY_FLEET_SELECTED, Kind.ARMY_STACK_SELECTION, Kind.MOVEMENT_PREVIEW, Kind.ENEMY_ARMY_INSPECTION],
	Kind.ARMY_STACK_SELECTION: [Kind.NONE, Kind.PROVINCE_SELECTED, Kind.FRIENDLY_ARMY_SELECTED, Kind.FRIENDLY_FLEET_SELECTED, Kind.ENEMY_ARMY_INSPECTION],
	Kind.MOVEMENT_PREVIEW: [Kind.NONE, Kind.FRIENDLY_ARMY_SELECTED, Kind.FRIENDLY_FLEET_SELECTED, Kind.MOVEMENT_PREVIEW, Kind.ARMY_STACK_SELECTION, Kind.ENEMY_ARMY_INSPECTION, Kind.PROVINCE_SELECTED],
	Kind.ENEMY_ARMY_INSPECTION: [Kind.NONE, Kind.PROVINCE_SELECTED, Kind.FRIENDLY_ARMY_SELECTED, Kind.FRIENDLY_FLEET_SELECTED, Kind.ARMY_STACK_SELECTION, Kind.MOVEMENT_PREVIEW, Kind.ENEMY_ARMY_INSPECTION],
}

var kind: Kind = Kind.NONE
var army := ""                  # primary selected own army / fleet ("" when none)
var group: Array = []           # further own armies selected together with `army` (same type, same province); empty = single selection
var province := ""              # selected / inspected province
var candidates: Array = []      # army ids offered by the open stack selector
var rejected := 0               # number of refused transitions (diagnostics for tests)

## True when `from` may move to `to`.
static func can_transition(from: Kind, to: Kind) -> bool:
	return to == Kind.NONE or to in (ALLOWED[from] as Array)

## Moves to `to`; an illegal transition is refused (state unchanged, `rejected` counts it). Returns whether it happened.
func go(to: Kind) -> bool:
	if not can_transition(kind, to):
		rejected += 1
		return false
	kind = to
	if to == Kind.NONE:
		army = ""
		group = []
		province = ""
		candidates = []
	elif to != Kind.ARMY_STACK_SELECTION:
		candidates = []
	return true

## An own army may be selected when it exists, is the viewer's, stands on a land / sea zone and is not mid-transit.
static func selectable(s: Dictionary, viewer: String, aid: String) -> bool:
	var a: Dictionary = s["armies"].get(aid, {})
	return not a.is_empty() and str(a["owner"]) == viewer and str(a["loc"]) != ""

## The id when it is a valid selection, otherwise "" (disbanded, merged away, captured, foreign or hidden units).
static func sanitize(s: Dictionary, viewer: String, aid: String) -> String:
	return aid if aid != "" and selectable(s, viewer, aid) else ""

## Selects one own army (or fleet). False (selection cleared) when it is not selectable.
func select_army(s: Dictionary, viewer: String, aid: String) -> bool:
	if not selectable(s, viewer, aid):
		clear()
		return false
	var a: Dictionary = s["armies"][aid]
	if not go(Kind.FRIENDLY_FLEET_SELECTED if bool(a.get("naval", false)) else Kind.FRIENDLY_ARMY_SELECTED):
		return false
	army = aid
	group = []
	province = str(a["loc"])
	return true

## Selects several own armies as one group: allowed only when `can_group_move` accepts them. `ids[0]` becomes the primary one.
func select_group(s: Dictionary, viewer: String, ids: Array) -> Dictionary:
	var chk := can_group_move(s, viewer, ids)
	if not chk["ok"]:
		return chk
	if not select_army(s, viewer, str(ids[0])):
		return {"ok": false, "reason": "ERR_INVALID"}
	group = ids.slice(1)
	return {"ok": true}

func select_province(pid: String) -> void:
	if go(Kind.PROVINCE_SELECTED):
		army = ""
		group = []
		province = pid

func inspect_enemy(pid: String) -> void:
	var keep := army
	var keep_group := group
	if go(Kind.ENEMY_ARMY_INSPECTION):
		army = keep
		group = keep_group
		province = pid

func open_stack(ids: Array) -> void:
	if go(Kind.ARMY_STACK_SELECTION):
		candidates = ids.duplicate()

## A movement preview needs a selected own army; without one the transition is refused.
func start_preview() -> bool:
	return army != "" and go(Kind.MOVEMENT_PREVIEW)

## Leaves a preview: back to the selected army / fleet (the selection survives a cancelled preview).
func end_preview(s: Dictionary) -> void:
	if kind == Kind.MOVEMENT_PREVIEW:
		var a: Dictionary = s["armies"].get(army, {})
		kind = Kind.FRIENDLY_FLEET_SELECTED if bool(a.get("naval", false)) else Kind.FRIENDLY_ARMY_SELECTED

func clear() -> void:
	go(Kind.NONE)

## Re-validates against the real game state (call after every state change, turn resolution, load, hot-seat hand-over).
## Returns the army id that should stay selected ("" when the selection was dropped).
func sync(s: Dictionary, viewer: String, game_army: String) -> String:
	var keep := sanitize(s, viewer, game_army)
	if keep == "":
		if kind in [Kind.FRIENDLY_ARMY_SELECTED, Kind.FRIENDLY_FLEET_SELECTED, Kind.MOVEMENT_PREVIEW]:
			go(Kind.NONE)
		army = ""
		group = []
		return ""
	var live: Array = []
	for g in group:
		if selectable(s, viewer, str(g)) and str(s["armies"][g]["loc"]) == str(s["armies"][keep]["loc"]):
			live.append(g)
	group = live
	if army != keep or kind in [Kind.NONE, Kind.PROVINCE_SELECTED]:
		army = keep
		kind = Kind.FRIENDLY_FLEET_SELECTED if bool(s["armies"][keep].get("naval", false)) else Kind.FRIENDLY_ARMY_SELECTED
		group = []
	if kind == Kind.ARMY_STACK_SELECTION:
		var open: Array = []
		for c in candidates:
			if s["armies"].has(c):
				open.append(c)
		candidates = open
	return keep

## Combined movement rules: land and sea forces never move together, and a group must stand in one province and be the viewer's.
static func can_group_move(s: Dictionary, viewer: String, ids: Array) -> Dictionary:
	if ids.is_empty():
		return {"ok": false, "reason": "ERR_INVALID"}
	var naval := false
	var loc := ""
	for i in ids.size():
		if not selectable(s, viewer, str(ids[i])):
			return {"ok": false, "reason": "ERR_NOT_YOURS"}
		var a: Dictionary = s["armies"][ids[i]]
		if i == 0:
			naval = bool(a.get("naval", false))
			loc = str(a["loc"])
		elif bool(a.get("naval", false)) != naval:
			return {"ok": false, "reason": "SEL_ERR_MIXED"}
		elif str(a["loc"]) != loc:
			return {"ok": false, "reason": "SEL_ERR_SPLIT_LOC"}
	return {"ok": true}
