class_name Hints
extends RefCounted
## Contextual one-shot hint toasts for new players. `next_hint` is a pure function of the game state and the list of
## hints already shown; the campaign screen shows at most one per turn and remembers it in Settings.hints_seen.
## Never shown while the tutorial still runs, in hot-seat games, or when the player turned hints off.

const IDS: Array[String] = ["LOW_GOLD", "UNREST", "WAR", "RESEARCH", "BUILD"]
const UNREST_LIMIT := 40.0
const MIN_TURN := 2

## Id of the most useful hint that applies now and was not shown yet ("" = none).
static func next_hint(s: Dictionary, me: String, seen: Array) -> String:
	if int(s["turn"]) < MIN_TURN or not s["countries"].has(me):
		return ""
	var c: Dictionary = s["countries"][me]
	for id in IDS:
		if id not in seen and applies(s, me, c, id):
			return id
	return ""

static func applies(s: Dictionary, me: String, c: Dictionary, id: String) -> bool:
	match id:
		"LOW_GOLD":
			return float(c["gold"]) < 0.0 or float(c.get("budget", {}).get("net", 0.0)) < 0.0
		"UNREST":
			for pid in GS.owned(s, me):
				if float(s["provinces"][pid]["unrest"]) > UNREST_LIMIT:
					return true
			return false
		"WAR":
			return not GS.wars_of(s, me).is_empty()
		"RESEARCH":
			for b in ["military", "economic", "administration", "society"]:
				if str(c["research"]["current"].get(b, "")) == "":
					return true
			return false
		"BUILD":
			if float(c["gold"]) < 100.0:
				return false
			for pid in GS.owned(s, me):
				if not (s["provinces"][pid]["queue"] as Array).is_empty():
					return false
			return true
	return false

static func enabled(s: Dictionary) -> bool:
	return bool(Settings.get_value("hints_on")) and bool(Settings.get_value("tutorial_done")) and (s["players"] as Array).size() == 1

## Shows the next hint (if any) as a toast and records it.
static func show_next(screen: CampaignScreen) -> void:
	var s: Dictionary = Game.state
	if not enabled(s) or Advisor.enabled(s):   # the advisor chip already covers these topics continuously
		return
	var seen: Array = (Settings.get_value("hints_seen") as Array).duplicate()
	var id := next_hint(s, Game.active_player, seen)
	if id == "":
		return
	seen.append(id)
	Settings.set_value("hints_seen", seen)
	screen.toast(Loc.t("HINT_" + id), "info", 6.0)
