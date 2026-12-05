class_name ModernBuildings
extends RefCounted
## Scenario set-up for the industrial / modern buildings. A scenario is a snapshot of an existing world, so a modern building is placed when
## its year gate is met and the country is at most one tech level short of it (the AI and the player must still research to BUILD more).
## Placement is deterministic (hash of province + building), limited to developed provinces and to the slots left free.

const MAX_PER_PROVINCE := 2
const EVICTABLE := ["sawmill", "religious_building"]
const ORDER := ["power_plant", "oil_refinery", "highway", "airport", "research_lab", "mechanised_base", "air_base", "container_port", "nuclear_plant",
	"modern_hospital", "telecom_hub", "university_campus", "industrial_park", "renewable_park", "financial_district", "tech_park", "internet_exchange", "missile_defense"]
## Share of eligible provinces (per cent) that get the building at start.
const CHANCE := {"power_plant": 45, "oil_refinery": 25, "highway": 50, "airport": 25, "research_lab": 40, "mechanised_base": 25, "air_base": 20,
	"container_port": 45, "nuclear_plant": 12, "modern_hospital": 45, "telecom_hub": 50, "university_campus": 35, "industrial_park": 30,
	"renewable_park": 35, "financial_district": 40, "tech_park": 30, "internet_exchange": 40, "missile_defense": 15}

static func auto_place(s: Dictionary, cid: String, pid: String, b: Dictionary, slots: int) -> void:
	var placed := 0
	for bid in ORDER:
		if placed >= MAX_PER_PROVINCE:
			break
		if int(hash(pid + bid) % 100) >= int(CHANCE.get(bid, 20)):
			continue
		var trial := b.duplicate()
		if _place(s, cid, pid, trial, slots, bid, 1, 0):
			b.clear()
			b.merge(trial)
			placed += 1

## Puts `bid` at `level` into `b`, first placing the base buildings it requires (a snapshot world has them) when they are eligible too.
static func _place(s: Dictionary, cid: String, pid: String, b: Dictionary, slots: int, bid: String, level: int, depth: int) -> bool:
	if int(b.get(bid, 0)) >= level:
		return true
	var d: Dictionary = Defs.buildings.get(bid, {})
	if d.is_empty() or depth > 3 or level > int(d["max_level"]):
		return false
	var rq: Dictionary = d["requires"]
	var c: Dictionary = s["countries"][cid]
	var dev := float(s["provinces"][pid]["dev"])
	var pdef: Dictionary = Defs.provinces[pid]
	if int(GS.date_of(s)["year"]) < int(rq.get("year", 0)) or dev < float(rq.get("min_dev", 0.0)) + (0.5 if depth == 0 else 0.0):
		return false
	if rq.has("tech") and int((c["tech_level"] as Dictionary).get(rq["tech"][0], 0)) < int(rq["tech"][1]) - 1:
		return false
	if bool(rq.get("coastal", false)) and not bool(pdef["coastal"]):
		return false
	if rq.has("terrain") and str(pdef["terrain"]) not in rq["terrain"]:
		return false
	if rq.has("building") and not _place(s, cid, pid, b, slots, rq["building"][0], int(rq["building"][1]), depth + 1):
		return false
	if not b.has(bid) and b.size() >= slots:
		var freed := false
		for old in EVICTABLE:   # modern infrastructure replaces low-value base buildings in a crowded province
			if b.has(old):
				b.erase(old)
				freed = true
				break
		if not freed:
			return false
	b[bid] = level
	return true
