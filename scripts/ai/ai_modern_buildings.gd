class_name AiModernBuildings
extends RefCounted
## AI desirability of the industrial / modern buildings (data/buildings_modern.json). Called from AiSystem._building_score for every
## building id it has no entry for. Scores are on the same scale as the base buildings; the caller divides by cost and level.

static func score(s: Dictionary, cid: String, pid: String, bid: String, W: Dictionary, at_war: bool, frontier: Array) -> float:
	var c: Dictionary = s["countries"][cid]
	var p: Dictionary = s["provinces"][pid]
	var pd: Dictionary = Defs.provinces[pid]
	var pop := float(p["pop"])
	var econ := float(W["econ"])
	var army := float(W["army"])
	var coal := float(c["stock"].get("coal", 0.0))
	var coal_short := coal < 10.0
	var poor_coal := float(pd["coal"]) < 0.2
	match bid:
		"power_plant":
			return (6.0 + pop / 150.0 + float(p["urban"]) * 8.0) * econ * (0.4 if (coal_short and poor_coal) else 1.0)
		"oil_refinery":
			return (5.0 + pop / 200.0 + (12.0 if coal_short else 0.0)) * econ
		"highway": return 5.0 * econ + (3.0 if pid in frontier else 0.0)
		"airport": return 4.0 * econ + 2.0 * army
		"container_port": return (8.0 + pop / 100.0) * econ * float(W.get("trade", 1.0))
		"telecom_hub": return 4.0 + 6.0 * econ + (6.0 if float(EconomySystem.admin_capacity(s, cid)["overextension"]) > 0.0 else 0.0)
		"internet_exchange": return 5.0 + 5.0 * econ
		"financial_district": return (8.0 + pop / 120.0) * econ * float(W.get("trade", 1.0))
		"research_lab": return 6.0 + float(p["literacy"]) * 12.0
		"tech_park": return (6.0 + pop / 150.0) * econ + float(p["literacy"]) * 8.0
		"mechanised_base": return (4.0 + (6.0 if at_war else 0.0)) * army
		"air_base": return (3.0 + (6.0 if at_war else 0.0)) * army
		"missile_defense": return (3.0 + (8.0 if (at_war and pid in frontier) else 0.0)) * army
		"nuclear_plant": return (8.0 + pop / 150.0) * econ * (1.5 if coal_short else 1.0)
		"modern_hospital": return 4.0 + float(p["disease"]) * 0.4
		"university_campus": return 6.0 + float(p["literacy"]) * 10.0
		"industrial_park": return (8.0 + pop / 120.0 + float(p["urban"]) * 10.0) * econ * (0.4 if (coal_short and poor_coal) else 1.0)
		"renewable_park": return (4.0 + (10.0 if coal_short else 0.0) + pop / 250.0) * econ
	return 0.0
