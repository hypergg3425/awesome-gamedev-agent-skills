class_name Util
extends RefCounted
## Small static helpers (no state).

static func clampf_(v: float, lo: float, hi: float) -> float:
	return maxf(lo, minf(hi, v))

static func pair_key(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a

static func glob_match(pattern: String, s: String) -> bool:
	if pattern.find("*") == -1:
		return pattern == s
	return s.matchn(pattern)

static func color_from(v: Variant, fallback: Color = Color.GRAY) -> Color:
	if v is Color:
		return v
	if v is String and (v as String).begins_with("#"):
		return Color.html(v)
	return fallback

## Locale-aware number text: thousands separator "," (en) / "." (tr), decimal "." / ",", and the abbreviations
## M / k (en) and Mn / B (tr: milyon / bin). Display only; never feed the result back into the simulation.
static func fmt_num(v: float, decimals: int = 0) -> String:
	var tr := Loc.lang == "tr"
	var neg := v < 0.0
	var a := absf(v)
	var s := ""
	if a >= 1_000_000.0:
		s = _decimal("%.2f" % (a / 1_000_000.0), tr) + (" Mn" if tr else "M")
	elif a >= 10_000.0:
		s = _decimal("%.1f" % (a / 1000.0), tr) + (" B" if tr else "k")
	elif decimals > 0:
		s = _decimal(("%." + str(decimals) + "f") % a, tr)
	else:
		s = _group(int(round(a)), tr)
	return ("-" + s) if neg else s

## Plain decimal text in the active locale ("1.5" en, "1,5" tr), no grouping or abbreviation.
static func dec(v: float, decimals: int = 1) -> String:
	return _decimal(("%." + str(decimals) + "f") % v, Loc.lang == "tr")

static func _decimal(txt: String, tr: bool) -> String:
	return txt.replace(".", ",") if tr else txt

static func _group(n: int, tr: bool) -> String:
	var t := str(n)
	if t.length() <= 3:
		return t
	var out := ""
	for i in t.length():
		if i > 0 and (t.length() - i) % 3 == 0:
			out += "." if tr else ","
		out += t[i]
	return out

static func fmt_signed(v: float, decimals: int = 1) -> String:
	var s := _decimal(("%." + str(decimals) + "f") % v, Loc.lang == "tr")
	return ("+" + s) if v > 0.0 else s

## Percent text with the sign where the language puts it: "12%" (en), "%12" (tr). [v] is already in percent units.
static func pct_n(v: float, decimals: int = 0, signed: bool = false) -> String:
	var n := fmt_signed(v, decimals) if signed else _decimal(("%." + str(decimals) + "f") % v, Loc.lang == "tr")
	if decimals == 0 and not signed:
		n = str(int(v))
	if Loc.lang == "tr":
		if signed and (n.begins_with("+") or n.begins_with("-")):
			return n.substr(0, 1) + "%" + n.substr(1)
		return "%" + n
	return n + "%"

static func dict_add(d: Dictionary, key: String, v: float) -> void:
	d[key] = float(d.get(key, 0.0)) + v

static func deep_copy(v: Variant) -> Variant:
	if v is Dictionary:
		return (v as Dictionary).duplicate(true)
	if v is Array:
		return (v as Array).duplicate(true)
	return v

static func sorted_keys(d: Dictionary) -> Array:
	var k := d.keys()
	k.sort()
	return k

static func weighted_pick(rng: GameRng, items: Array, weights: Array) -> Variant:
	var total := 0.0
	for w in weights:
		total += maxf(0.0, float(w))
	if total <= 0.0 or items.is_empty():
		return null
	var r := rng.randf() * total
	for i in items.size():
		r -= maxf(0.0, float(weights[i]))
		if r <= 0.0:
			return items[i]
	return items[items.size() - 1]
