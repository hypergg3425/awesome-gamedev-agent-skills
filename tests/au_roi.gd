extends Node
## Experiment: ROI estimate (what the build list shows) vs the real change of the owner's budget net after the building is finished
## in a live game (control copy without the build, same seed, same turns).
func _ready() -> void:
	for sc in ["early_modern", "medieval_europe"]:
		var s0 := TestCase.new_state(sc, "", "normal", 31)
		var me: String = s0["player"]
		for i in 3:
			TurnManager.end_turn(s0)
		for bid in ["market", "tax_office", "workshop", "port", "bank", "trading_center"]:
			var best := ""
			for pid in GS.owned(s0, me):
				var chk := ConstructionSystem.can_build(s0, me, pid, bid)
				if chk["ok"] and chk["shortage"].is_empty() and int(s0["provinces"][pid]["buildings"].get(bid, 0)) == 0:
					if best == "" or float(s0["provinces"][pid]["pop"]) > float(s0["provinces"][best]["pop"]):
						best = pid
			if best == "":
				continue
			var chk2 := ConstructionSystem.can_build(s0, me, best, bid)
			var est := BuildingEconomy.estimate(s0, me, best, bid, float(chk2["cost"].get("gold", 0.0)))
			var a: Dictionary = JSON.parse_string(JSON.stringify(Saves.export_state(s0)))
			var b: Dictionary = s0.duplicate(true)
			var r := ConstructionSystem.start_build(b, me, best, bid, false)
			var turns := 0
			while int(b["provinces"][best]["buildings"].get(bid, 0)) == 0 and turns < 40:
				TurnManager.end_turn(b)
				turns += 1
			var b2: Dictionary = b.duplicate(true)
			b2["provinces"][best]["buildings"].erase(bid)
			EconomySystem.invalidate_calc(b2)
			EconomySystem.invalidate_calc(b)
			var na := float(EconomySystem.budget(b2, me)["net"])
			var nb := float(EconomySystem.budget(b, me)["net"])
			var est2 := BuildingEconomy.estimate(b2, me, best, bid, 100.0)
			print("ROI %s %s %s pop %.0f est_net %.2f est_at_finish %.2f real_net_delta %.2f (turns %d) payback_est %.1f ok=%s" % [sc, bid, best, float(s0["provinces"][best]["pop"]), float(est["net"]), float(est2["net"]), nb - na, turns, float(est["payback"]), str(r["ok"])])
	get_tree().quit()
