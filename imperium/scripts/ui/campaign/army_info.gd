class_name ArmyInfo
extends RefCounted
## Short display facts of one army / fleet for the selection panel and the stack selector (pure text, no nodes).

static func title(a: Dictionary) -> String:
	var n := str(a.get("name", ""))
	if n != "" and n != "rebels":
		return n
	return Loc.tf("SEL_FLEET_N" if bool(a.get("naval", false)) else "SEL_ARMY_N", {"id": str(a["id"])})

## "Commander | Morale | Supply" line.
static func detail_line(a: Dictionary) -> String:
	var g: Variant = a.get("general")
	var who: String = Loc.t("MIL_NO_GENERAL") if g == null else Loc.person(str((g as Dictionary)["name"]))
	return Loc.tf("SEL_LINE", {"commander": who, "m": Util.pct_n(float(a["morale"])), "s": Util.pct_n(float(a.get("supply", 1.0)) * 100.0)})

## "Soldiers | composition" line.
static func strength_line(a: Dictionary) -> String:
	return "%s  %s" % [UI.fmt(UnitUtil.army_size(a)), Fmt.unit_comp(a)]

## Orders text: idle / marching.
static func orders(a: Dictionary) -> String:
	if not (a["path"] as Array).is_empty() or a["transit"] != null:
		return Loc.t("SEL_MARCHING")
	return Loc.t("SEL_READY")
