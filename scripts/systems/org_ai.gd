class_name OrgAi
extends RefCounted
## AI use of blocs: every EVAL_EVERY turns (staggered by tag, and only on turns SimLod lets the country plan at all) a country may join one
## bloc it qualifies for, or leave one whose members have turned against it. Same rules as the player (OrgSystem.check_join); no cheating.

const EVAL_EVERY := 6
const JOIN_W := {"diplomatic": 0.12, "economic": 0.09, "opportunistic": 0.06, "aggressive": 0.04, "isolationist": 0.01}
const LEAVE_BELOW := -50.0

static func ai_turn(s: Dictionary, cid: String, pers: String, rng: GameRng) -> void:
	if not s.has("orgs") or (s["orgs"]["o"] as Dictionary).is_empty() or (int(s["turn"]) + hash(cid)) % EVAL_EVERY != 0:
		return
	var mine: Array = OrgSystem.orgs_of(s, cid)
	for id in mine:
		if OrgData.type_of(id) != "world_body" and OrgSystem.mean_opinion(s, id, cid) < LEAVE_BELOW and rng.chance(0.15):
			OrgSystem.leave(s, id, cid)
			return
	var w: float = JOIN_W.get(pers, 0.05)
	for id in OrgSystem.active_ids(s):
		if id in mine or not rng.chance(w):
			continue
		if OrgSystem.check_join(s, id, cid)["ok"]:
			OrgSystem.join(s, id, cid)
			return
