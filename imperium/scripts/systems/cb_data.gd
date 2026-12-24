class_name CbData
extends RefCounted
## Every number of the war-reason (casus belli) system. CasusBelli (rules), the diplomacy panels, the spy operation and the rival
## countries all read these constants, so what the screen promises is exactly what a declaration costs.

## Per reason: infamy added to the aggressor, prestige and stability paid (only a war without a reason pays them) and `mult`, the
## multiplier on what peace terms cost the aggressor. "conquest" is the id of "no reason".
const TYPES := {
	"conquest": {"infamy": 14.0, "prestige": 10.0, "stab": 1.0, "mult": 1.0},
	"claim": {"infamy": 4.0, "prestige": 0.0, "stab": 0.0, "mult": 1.0},
	"core": {"infamy": 2.0, "prestige": 0.0, "stab": 0.0, "mult": 1.0},
	"holy_war": {"infamy": 3.0, "prestige": 0.0, "stab": 0.0, "mult": 1.0},
	"containment": {"infamy": 2.0, "prestige": 0.0, "stab": 0.0, "mult": 1.0},
	"incident": {"infamy": 1.0, "prestige": 0.0, "stab": 0.0, "mult": 0.9},
	"liberation": {"infamy": 0.0, "prestige": 0.0, "stab": 0.0, "mult": 1.0},
	"reconquest": {"infamy": 1.0, "prestige": 0.0, "stab": 0.0, "mult": 1.0},
	"broken_treaty": {"infamy": 1.0, "prestige": 0.0, "stab": 0.0, "mult": 0.9},
	"ally_attacked": {"infamy": 1.0, "prestige": 0.0, "stab": 0.0, "mult": 0.9},
	"org_call": {"infamy": 1.0, "prestige": 0.0, "stab": 0.0, "mult": 0.9},
	"humiliation": {"infamy": 2.0, "prestige": 0.0, "stab": 0.0, "mult": 0.85},
	"fabricated": {"infamy": 3.0, "prestige": 0.0, "stab": 0.0, "mult": 1.0},
	"demand_refused": {"infamy": 2.0, "prestige": 0.0, "stab": 0.0, "mult": 0.9},
}
const FALLBACK := {"infamy": 8.0, "prestige": 0.0, "stab": 0.0, "mult": 1.0}   ## reasons from scenario files that have no entry above

## Reasons kept in state["casus"]["list"] with an expiry; the others follow the situation (provinces, faith, infamy, exposed plots).
const STORED: Array[String] = ["broken_treaty", "ally_attacked", "org_call", "humiliation", "fabricated", "demand_refused"]
const STORED_TURNS := {"broken_treaty": 20, "ally_attacked": 12, "org_call": 12, "humiliation": 24, "fabricated": 24, "demand_refused": 12}
## Cheapest and most specific first; `best` is the first held reason in this order.
const ORDER: Array[String] = ["liberation", "reconquest", "core", "claim", "fabricated", "incident", "broken_treaty", "ally_attacked", "org_call",
	"humiliation", "demand_refused", "holy_war", "containment", "conquest"]

const OPINION_OTHERS := 0.4          ## other countries lose infamy * this opinion of the aggressor
const OPINION_VICTIM := 60.0
const OPINION_ALLY_OF_VICTIM := 20.0
const CONTAINMENT_INFAMY := 40.0     ## a country this infamous may be attacked "to contain it"
const HUMILIATION_MARGIN := 15.0     ## war score a winner needs for the loser to hold a grievance afterwards

const FAB_GOLD := 60.0               ## fabricate a claim: price, time, and the risk of being uncovered when it is ready
const FAB_ADMIN := 15.0
const FAB_TURNS := 6
const FAB_DISCOVER := 0.25
const FAB_DISCOVER_CI := 0.04        ## added per point of the target's counter-intelligence
const FAB_DISCOVER_MAX := 0.6
const FAB_OPINION := 25.0            ## uncovered: the victim's opinion of the plotter falls by this much
const FAB_INFAMY := 2.0
const FAB_MAX_PICKS := 10            ## provinces offered for a fabricated or pressed claim

const PRESS_ADMIN := 20.0            ## press a claim on a province of your own culture
const PRESS_OPINION := 8.0

const DEMAND_RATIO := 1.5            ## the demander needs this much more power than the target for tribute to be paid
const DEMAND_TURNS := 3.0            ## tribute = this many turns of the target's economic power, capped by its treasury
const DEMAND_OPINION := 15.0
const DEMAND_REFUSED_OPINION := 10.0
const DEMAND_COOLDOWN := 12

static func data(cb: String) -> Dictionary:
	return TYPES.get(cb, FALLBACK)
