class_name LogFilter
extends RefCounted
## Category groups and text search of the notification log (Game.state["notes"], capped at 400 entries by GS.note).
## Pure: used by the log tab and by the tests.

const GROUPS := ["all", "war", "diplomacy", "economy", "politics", "crisis"]
const GROUP_OF := {"war": "war", "battle": "war", "military": "war", "diplomacy": "diplomacy", "economy": "economy", "construction": "economy",
	"tech": "economy", "politics": "politics", "event": "politics", "objective": "politics", "game": "politics", "world": "politics",
	"uprising": "crisis", "disaster": "crisis"}
const SHOW_MAX := 120

static func group_of(cat: String) -> String:
	return str(GROUP_OF.get(cat, "politics"))

## Notes of `cid`, newest first, in group `group` ("all" = every group), whose rendered text contains `query` (case / Turkish-letter
## insensitive), at most SHOW_MAX.
static func query(s: Dictionary, cid: String, group: String, text: String) -> Array:
	var out: Array = []
	var q := CountryList.fold(text)
	var notes: Array = s["notes"]
	for i in range(notes.size() - 1, -1, -1):
		var note: Dictionary = notes[i]
		if note["cid"] != cid:
			continue
		if group != "all" and group_of(str(note["cat"])) != group:
			continue
		if q != "" and not CountryList.fold(NoteFmt.text(s, note)).contains(q):
			continue
		out.append(note)
		if out.size() >= SHOW_MAX:
			break
	return out
