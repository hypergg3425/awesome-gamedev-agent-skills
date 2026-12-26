class_name TapResolver
extends RefCounted
## Decides what a tap on the campaign map means, as pure data (no nodes), so the priority order is testable and identical on every
## device. Order: 1) an own token under the finger selects exactly that force (ahead of any move preview), 2) tokens too close to
## tell apart open the stack selector, 3) a visible foreign token is inspected (and is the move target when a force is selected),
## 4) no token + a selected force + another land previews the move, 5) own forces on the tapped land are selected, 6) otherwise the land.
## Fog-hidden foreign forces never have a token and `armies_of_tokens` filters by vision, so they can never be selected or listed.
## Returned action: {kind, pid, ...}: select_group {naval -1|0|1} | stack_selector {tokens} | inspect {move} | preview_move | select_province.

static func resolve(s: Dictionary, viewer: String, sel_aid: String, pid: String, tok: Dictionary, hits: Array) -> Dictionary:
	var sel_ok := SelectionState.selectable(s, viewer, sel_aid)
	var sel_loc: String = str(s["armies"][sel_aid]["loc"]) if sel_ok else ""
	var real: Array = []
	for h in hits:
		if not bool(h["t"].get("ghost", false)):
			real.append(h["t"])
	if real.size() >= 2 and ArmyTokenPainter.is_ambiguous(hits):
		return {"kind": "stack_selector", "pid": pid, "tokens": real}
	var tk := tok if not bool(tok.get("ghost", false)) else {}
	if not tk.is_empty():
		if bool(tk.get("own", false)):
			return {"kind": "select_group", "pid": pid, "naval": int(bool(tk.get("naval", false)))}
		return {"kind": "inspect", "pid": pid, "move": sel_ok and sel_loc != pid}
	if sel_ok and sel_loc != pid:
		return {"kind": "preview_move", "pid": pid}
	if not own_forces_at(s, viewer, pid).is_empty():
		return {"kind": "select_group", "pid": pid, "naval": -1}
	return {"kind": "select_province", "pid": pid}

## Own armies / fleets on a land in natural id order (A2 before A10), land forces first. `naval`: -1 all, 0 land only, 1 sea only.
static func own_forces_at(s: Dictionary, viewer: String, pid: String, naval: int = -1) -> Array:
	var out: Array = []
	for aid in GS.armies_at(s, pid):
		var a: Dictionary = s["armies"][aid]
		if str(a["owner"]) == viewer and (naval < 0 or int(bool(a.get("naval", false))) == naval):
			out.append(str(aid))
	out.sort_custom(func(x: String, y: String) -> bool:
		var nx := int(bool(s["armies"][x].get("naval", false)))
		var ny := int(bool(s["armies"][y].get("naval", false)))
		if nx != ny:
			return nx < ny
		return x.naturalnocasecmp_to(y) < 0)
	return out

## Which army the next tap selects when the player taps the same own group again: the army after the selected one, the land itself ("")
## after the last one. A selected army outside the group starts the group from its first army.
static func next_in_stack(stack: Array, sel_aid: String) -> String:
	var at := stack.find(sel_aid)
	if at < 0:
		return str(stack[0]) if not stack.is_empty() else ""
	return str(stack[at + 1]) if at + 1 < stack.size() else ""

## Armies behind a set of tokens, the viewer's vision applied (hidden foreign forces never appear), sorted into the selector sections:
## {land: [], fleets: [], allied: [], enemy: []} each in natural id order.
static func armies_of_tokens(s: Dictionary, viewer: String, tokens: Array, fog: bool) -> Dictionary:
	var out := {"land": [], "fleets": [], "allied": [], "enemy": []}
	var seen := {}
	for t: Dictionary in tokens:
		for aid in GS.armies_at(s, str(t["pid"])):
			var a: Dictionary = s["armies"][aid]
			if seen.has(aid) or str(a["owner"]) != str(t["owner"]) or bool(a.get("naval", false)) != bool(t.get("naval", false)):
				continue
			if fog and not VisionSystem.army_visible(s, viewer, a):
				continue
			seen[aid] = true
			var sect := "land"
			if str(a["owner"]) != viewer:
				sect = "allied" if bool(t.get("shared", false)) else "enemy"
			elif bool(a.get("naval", false)):
				sect = "fleets"
			(out[sect] as Array).append(str(aid))
	for k in out:
		(out[k] as Array).sort_custom(func(x: String, y: String) -> bool: return x.naturalnocasecmp_to(y) < 0)
	return out
