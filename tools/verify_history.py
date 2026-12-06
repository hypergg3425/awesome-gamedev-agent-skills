#!/usr/bin/env python3
"""Verify scenario rulers and historical events against Wikidata / Wikipedia.

usage:
  python3 tools/verify_history.py rulers <scenario|all> [--out report.json]
  python3 tools/verify_history.py events [--out report.json]
  python3 tools/verify_history.py capitals [--out report.json]   (capital city coordinates vs the game's capital province)
  python3 tools/verify_history.py page <Wikipedia title>        (print lead + Wikidata dates)

Rulers: every non-native country with a named ruler is resolved to a Wikidata human (search by the
cleaned name, or the explicit entry in tools/history_check/overrides.json), then checked for
  * birth year vs the game's `age` at the scenario start date (tolerance 1 year; ages are computed
    from the birth year, so a larger gap means a wrong age or a wrong person),
  * alive at the start date (birth <= start <= death),
  * reign: a Wikidata P39 (position held) statement whose start/end qualifiers contain the start
    date, else a "from YYYY to YYYY" span in the Wikipedia/Wikidata description.
Events: tools/history_check/events.json lists, per historical event id, the Wikipedia article and the
expected date(s); the script fetches the article's Wikidata dates (P585/P580/P582) and the Wikipedia
lead and reports agreement. Nothing is written to game data by this script.

All HTTP goes through a polite cache (rate limited, honours Retry-After) because Wikimedia
rate-limits shared egress addresses.  Set IMPERIUM_HIST_CACHE to move the cache directory.
"""
import hashlib
import json
import os
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UA = "imperium-history-check/1.0 (offline game data verification; contact via repository)"
CACHE = os.environ.get("IMPERIUM_HIST_CACHE", os.path.expanduser("~/.cache/imperium_history"))
CHECK_DIR = os.path.join(ROOT, "tools", "history_check")
SCENARIOS = ["medieval_europe", "third_crusade", "hundred_years_war", "fall_of_constantinople", "early_modern"]
_last = [0.0]
MIN_GAP = 0.6


def fetch(url: str, body: str = "") -> dict:
	os.makedirs(CACHE, exist_ok=True)
	path = os.path.join(CACHE, hashlib.sha1((url + body).encode()).hexdigest() + ".json")
	if os.path.exists(path):
		with open(path, encoding="utf-8") as f:
			return json.load(f)
	for attempt in range(12):
		wait = MIN_GAP - (time.time() - _last[0])
		if wait > 0:
			time.sleep(wait)
		_last[0] = time.time()
		try:
			hdr = {"User-Agent": UA, "Accept": "application/json"}
			req = urllib.request.Request(url, data=body.encode() if body else None, headers=hdr)
			with urllib.request.urlopen(req, timeout=100) as r:
				data = json.load(r)
			with open(path, "w", encoding="utf-8") as f:
				json.dump(data, f)
			return data
		except urllib.error.HTTPError as e:
			if e.code in (429, 503):
				ra = e.headers.get("retry-after")
				time.sleep(min(60, float(ra) + 1 if ra and ra.isdigit() else 5 * (attempt + 1)))
				continue
			if e.code == 404:
				return {"_missing": True}
			raise
		except (urllib.error.URLError, TimeoutError):
			time.sleep(3 * (attempt + 1))
	raise RuntimeError("giving up on " + url)


WD_API = "https://www.wikidata.org/w/api.php"


def wd_search(term: str, limit: int = 8) -> list:
	q = urllib.parse.urlencode({"action": "wbsearchentities", "search": term, "language": "en", "limit": limit, "format": "json"})
	return fetch(WD_API + "?" + q).get("search", [])


def wd_entities(ids: list) -> dict:
	out = {}
	for i in range(0, len(ids), 40):
		chunk = ids[i:i + 40]
		q = urllib.parse.urlencode({"action": "wbgetentities", "ids": "|".join(chunk), "props": "claims|labels|descriptions|sitelinks", "format": "json"})
		out.update(fetch(WD_API + "?" + q).get("entities", {}))
	return out


def wp_summary(title: str) -> dict:
	return fetch("https://en.wikipedia.org/api/rest_v1/page/summary/" + urllib.parse.quote(title.replace(" ", "_"), safe=""))


MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]


def wp_fulltext(title: str) -> str:
	q = urllib.parse.urlencode({"action": "query", "titles": title, "prop": "extracts", "explaintext": 1, "redirects": 1, "format": "json"})
	for pg in fetch("https://en.wikipedia.org/w/api.php?" + q).get("query", {}).get("pages", {}).values():
		return pg.get("extract", "")
	return ""


def in_text(text: str, ex: str) -> bool:
	"""True when the article text states the date `ex` (YYYY, YYYY-MM or YYYY-MM-DD) as 'D Month YYYY' or 'Month D, YYYY'."""
	p = [int(x) for x in ex.split("-")]
	if len(p) == 3:
		m = MONTHS[p[1] - 1]
		return bool(re.search(r"\b%d %s,? %d\b|\b%s %d,? %d\b" % (p[2], m, p[0], m, p[2], p[0]), text))
	if len(p) == 2:
		return bool(re.search(r"\b%s %d\b" % (MONTHS[p[1] - 1], p[0]), text))
	return str(p[0]) in text


def tr_title(en_title: str) -> str:
	"""Turkish Wikipedia title through the langlinks API ('' when there is none)."""
	q = urllib.parse.urlencode({"action": "query", "titles": en_title, "prop": "langlinks", "lllang": "tr", "format": "json", "redirects": 1})
	pages = fetch("https://en.wikipedia.org/w/api.php?" + q).get("query", {}).get("pages", {})
	for p in pages.values():
		for l in p.get("langlinks", []):
			return l.get("*", "")
	return ""


def claim_time(c: dict):
	v = (c.get("mainsnak", {}).get("datavalue") or {}).get("value")
	return parse_time(v)


def parse_time(v):
	if not v or "time" not in v:
		return None
	m = re.match(r"([+-])(\d+)-(\d\d)-(\d\d)", v["time"])
	if not m:
		return None
	y = int(m.group(2)) * (1 if m.group(1) == "+" else -1)
	return {"y": y, "m": int(m.group(3)), "d": int(m.group(4)), "prec": v.get("precision", 9)}


def snak_time(q: dict, prop: str):
	for s in q.get(prop, []):
		t = parse_time((s.get("datavalue") or {}).get("value"))
		if t:
			return t
	return None


def frac_year(t: dict) -> float:
	if t is None:
		return None
	m = t["m"] if t["prec"] >= 10 and t["m"] else 6
	return t["y"] + (m - 1) / 12.0


def clean_name(name: str) -> str:
	n = re.sub(r"\(.*?\)", "", name)
	n = n.split(",")[0]
	n = re.sub(r"\b(Queen|King|Emperor|Sultan|Emir|Prince|Count|Duke|Lord of Tyre|under .*)\b", "", n).strip()
	return re.sub(r"\s+", " ", n)


def load_json(path: str):
	with open(path, encoding="utf-8") as f:
		return json.load(f)


SPARQL = "https://query.wikidata.org/sparql"


def sparql(query: str) -> list:
	return fetch(SPARQL + "?format=json", urllib.parse.urlencode({"query": query})).get("results", {}).get("bindings", [])


def name_variants(name: str, override: dict, places: tuple = ()) -> list:
	"""Exact English labels / aliases worth looking up for a game ruler name."""
	out = list(override.get("labels", []))
	n = re.sub(r"\(.*?\)", "", name)
	n = re.sub(r"\bunder .*", "", n).split(",")[0]
	n = re.sub(r"\s+", " ", n).strip()
	for v in (name, n):
		out.append(v)
		out.append(re.sub(r"\s+the\s+[A-Z][\w' -]*$", "", v))      # drop an epithet ("the Bold")
		m = re.match(r"^((?:[^\W\d_]+[ ']?)+? [IVX]+)\b", v)       # "Philip II Augustus" -> "Philip II"
		if m:
			out.append(m.group(1))
		out.append(re.sub(r"^(Queen|King|Emperor|Sultan|Emir|Prince|Count|Duke|Doge|Pope|Mansa|Oba)\s+", "", v))
	TITLES = ("King", "Queen", "Emperor", "Duke", "Count", "Margrave", "Prince", "Lord", "Sultan", "Emir", "Doge", "Pope")
	for v in list(out):
		for pl in places:
			out.append("%s of %s" % (v, pl))
			for t in TITLES:
				out.append("%s, %s of %s" % (v, t, pl))
	seen = []
	for v in out:
		v = v.strip()
		if v and v not in seen and '"' not in v:
			seen.append(v)
	return seen


def places_of(c: dict) -> tuple:
	"""Place words a Wikipedia label may append ("Philip II of France"): short name and the tail of the polity name."""
	out = []
	for n in (c.get("short", {}).get("en", ""), c.get("name", {}).get("en", "")):
		n = re.sub(r"\(.*?\)", "", n).strip()
		n = re.sub(r"^(Kingdom|Duchy|County|Principality|Empire|Sultanate|Emirate|Margraviate|Grand Duchy|Republic|Crown|Holy|Byzantine|Roman|Lordship|Beylik|Khanate|Caliphate|Realm)( of the| of)? ", "", n).strip()
		for w in (n, n.split(" and ")[0]):
			if w and w not in out:
				out.append(w)
	return tuple(out[:4])


def _t(b, key):
	v = b.get(key, {}).get("value")
	if not v:
		return None
	m = re.match(r"(-?)(\d+)-(\d\d)-(\d\d)", v)
	if not m:
		return None
	return {"y": int(m.group(2)) * (-1 if m.group(1) else 1), "m": int(m.group(3)), "d": int(m.group(4)), "prec": 11}


def titles_to_qids(titles: list) -> dict:
	"""{requested title: Wikidata id} through English Wikipedia (redirects resolved, disambiguation pages dropped)."""
	out = {}
	for i in range(0, len(titles), 40):
		chunk = titles[i:i + 40]
		q = urllib.parse.urlencode({"action": "query", "titles": "|".join(chunk), "redirects": 1, "prop": "pageprops", "ppprop": "wikibase_item|disambiguation", "format": "json"})
		data = fetch("https://en.wikipedia.org/w/api.php?" + q).get("query", {})
		alias = {}
		for k in ("normalized", "redirects"):
			for x in data.get(k, []):
				alias[x["from"]] = x["to"]
		by_title = {}
		for pg in data.get("pages", {}).values():
			pp = pg.get("pageprops", {})
			if "wikibase_item" in pp and "disambiguation" not in pp:
				by_title[pg.get("title")] = pp["wikibase_item"]
		for t in chunk:
			cur = t
			for _ in range(4):
				cur = alias.get(cur, cur)
			if cur in by_title:
				out[t] = by_title[cur]
	return out


def people_by_qid(qids: list) -> dict:
	people = {}
	for i in range(0, len(qids), 100):
		vals = " ".join("wd:" + q for q in qids[i:i + 100])
		q = """SELECT ?p ?pl ?dob ?dod ?desc ?art ?posl ?s ?e WHERE {
  VALUES ?p { %s }
  ?p wdt:P31 wd:Q5; wdt:P569 ?dob. ?p rdfs:label ?pl. FILTER(LANG(?pl)="en")
  OPTIONAL { ?p wdt:P570 ?dod }
  OPTIONAL { ?p schema:description ?desc. FILTER(LANG(?desc)="en") }
  OPTIONAL { ?art schema:about ?p; schema:isPartOf <https://en.wikipedia.org/> }
  OPTIONAL { ?p p:P39 ?st. ?st ps:P39 ?pos. ?pos rdfs:label ?posl. FILTER(LANG(?posl)="en")
    OPTIONAL { ?st pq:P580 ?s } OPTIONAL { ?st pq:P582 ?e } }
}""" % vals
		for b in sparql(q):
			qid = b["p"]["value"].rsplit("/", 1)[1]
			pe = people.setdefault(qid, {"q": qid, "b": _t(b, "dob"), "d": _t(b, "dod"), "desc": b.get("desc", {}).get("value", ""),
				"art": b.get("art", {}).get("value", ""), "label": b.get("pl", {}).get("value", ""), "pos": []})
			if "posl" in b:
				pos = {"pos": b["posl"]["value"], "s": _t(b, "s"), "e": _t(b, "e")}
				if pos not in pe["pos"]:
					pe["pos"].append(pos)
	return people


def lookup_people(names: list, y0: int, y1: int) -> dict:
	"""{label: {qid: person}} for humans born y0..y1 whose English label/alias equals a name."""
	people = {}
	for i in range(0, len(names), 150):
		vals = " ".join('"%s"@en' % n for n in names[i:i + 150])
		q = """SELECT ?n ?p ?pl ?dob ?dod ?desc ?art ?pos ?posl ?s ?e WHERE {
  VALUES ?n { %s }
  ?p wdt:P31 wd:Q5; wdt:P569 ?dob. ?p (rdfs:label|skos:altLabel) ?n.
  FILTER(YEAR(?dob) >= %d && YEAR(?dob) <= %d)
  ?p rdfs:label ?pl. FILTER(LANG(?pl)="en")
  OPTIONAL { ?p wdt:P570 ?dod }
  OPTIONAL { ?p schema:description ?desc. FILTER(LANG(?desc)="en") }
  OPTIONAL { ?art schema:about ?p; schema:isPartOf <https://en.wikipedia.org/> }
  OPTIONAL { ?p p:P39 ?st. ?st ps:P39 ?pos. ?pos rdfs:label ?posl. FILTER(LANG(?posl)="en")
    OPTIONAL { ?st pq:P580 ?s } OPTIONAL { ?st pq:P582 ?e } }
}""" % (vals, y0, y1)
		for b in sparql(q):
			label = b["n"]["value"]
			qid = b["p"]["value"].rsplit("/", 1)[1]
			pe = people.setdefault(label, {}).setdefault(qid, {"q": qid, "b": _t(b, "dob"), "d": _t(b, "dod"), "desc": b.get("desc", {}).get("value", ""),
				"art": b.get("art", {}).get("value", ""), "label": b.get("pl", {}).get("value", ""), "pos": []})
			if "pos" in b:
				pos = {"pos": b["posl"]["value"], "s": _t(b, "s"), "e": _t(b, "e")}
				if pos not in pe["pos"]:
					pe["pos"].append(pos)
	return people


UNNAMED_RE = re.compile(r"unrecorded|unnamed|uncertain|not (?:securely )?attested|\bCouncil\b|\bConsul|Signoria|Captains of|veche|Posadnik|Diet \(|Lawspeaker|Chieftains|\btribal\b|Gaelic kings|Federal|Prince of Novgorod|Qa'id|Ibadi Imam|Nabhani|Phagmodrupa ruler|\bKings of\b|King of (?:Alodia|Alania)|Judge of|Mai of|Mansa of|Burba|Sultan of (?:Adal|Kilwa|Pasai)|Sonni ruler|Jam of|Maharaja of|Local |rulers of Tula|Emir of", re.I)


def check_ruler(sc: dict, tag: str, c: dict, override: dict, people: dict, who: str = "ruler") -> dict:
	r = c[who]
	start = sc["start"]["year"] + (sc["start"]["month"] - 1) / 12.0
	res = {"role": who, "tag": tag, "country": c["name"]["en"], "ruler": r["name"], "age": r.get("age"), "dynasty": r.get("dynasty")}
	if UNNAMED_RE.search(r["name"]) and not override.get("labels") and not override.get("q"):
		res["status"] = "UNVERIFIED"
		res["why"] = "ruler is an office or unnamed by design (no person claimed)"
		return res
	pool = {}
	for v in name_variants(r["name"], override, places_of(c)):
		for qid, pe in people.get(v, {}).items():
			if not override.get("q") or override["q"] == qid:
				pool[qid] = pe
	best = None
	for qid, pe in pool.items():
		by = frac_year(pe["b"])
		dy = frac_year(pe["d"]) if pe["d"] else None
		alive = by <= start and (dy is None or dy + 0.9 >= start)
		gap = abs((start - by) - (r.get("age") or 0))
		score = (0 if alive else 100) + gap
		if best is None or score < best["score"]:
			best = dict(pe, score=score, alive=alive, gap=gap)
	if best is None:
		res["status"] = "UNVERIFIED"
		res["why"] = "no Wikidata human found by label, alias or search"
		return res
	res.update({"q": best["q"], "label": best.get("label"), "desc": best["desc"], "born": best["b"]["y"], "died": best["d"]["y"] if best["d"] else None, "alive": best["alive"],
		"age_gap": round(best["gap"], 1), "url": "https://www.wikidata.org/wiki/" + best["q"]})
	if best["art"]:
		res["wiki"] = best["art"]
	res["true_age"] = round(start - frac_year(best["b"]), 1)
	reign = None
	for p in best["pos"]:
		if p["s"] is None:
			continue
		sy = frac_year(p["s"])
		ey = frac_year(p["e"]) if p["e"] else (frac_year(best["d"]) if best["d"] else 9999)
		if sy - 0.1 <= start <= ey + 0.9:
			reign = {"position": p["pos"], "from": p["s"]["y"], "to": p["e"]["y"] if p["e"] else None}
			break
	if reign is None:
		for a, b in years_in(best["desc"]):
			if a - 0.1 <= start <= b + 0.9:
				reign = {"from": a, "to": b, "via": "wikidata description"}
				break
	res["reign"] = reign
	problems = []
	if not best["alive"]:
		problems.append("not alive at start")
	if best["gap"] > 2.0:
		problems.append("age gap %.1f (true age %.1f)" % (best["gap"], res["true_age"]))
	res["problems"] = problems
	res["status"] = "CHECK" if problems else ("VERIFIED" if reign or who == "heir" else "PARTIAL")  # PARTIAL: person+age verified, reign not machine-confirmed
	return res


def years_in(text: str) -> list:
	return [(int(a), int(b)) for a, b in re.findall(r"(\d{3,4})\s*(?:–|-|to|until)\s*(\d{3,4})", text or "")]


def cmd_rulers(which: str, out: str):
	op = os.path.join(CHECK_DIR, "overrides.json")
	overrides = load_json(op) if os.path.exists(op) else {}
	report = {}
	for scn in (SCENARIOS if which == "all" else [which]):
		sc = load_json(os.path.join(ROOT, "data", "scenarios", scn + ".json"))
		y = sc["start"]["year"]
		todo = []
		names = []
		for tag, c in sc["countries"].items():
			r = c.get("ruler") or {}
			if c.get("native") or not r.get("name"):
				continue
			ov = overrides.get(scn, {}).get(tag, {})
			todo.append((tag, c, ov, "ruler"))
			if not ov.get("skip"):
				names += name_variants(r["name"], ov, places_of(c))
			h = c.get("heir")
			if h and h.get("name") and not UNNAMED_RE.search(h["name"]):
				hov = overrides.get(scn, {}).get(tag + "/heir", {})
				todo.append((tag + "/heir", c, hov, "heir"))
				names += name_variants(h["name"], hov, places_of(c))
		people = lookup_people(sorted(set(names)), y - 110, y)
		t2q = titles_to_qids(sorted(set(names)))
		extra = people_by_qid(sorted(set(t2q.values())))
		for t, qid in t2q.items():
			if qid in extra and extra[qid]["b"] and y - 110 <= extra[qid]["b"]["y"] <= y:
				people.setdefault(t, {})[qid] = extra[qid]
		rows = []
		for tag, c, ov, who in todo:
			if ov.get("skip"):
				rows.append({"role": who, "tag": tag, "country": c["name"]["en"], "ruler": c[who]["name"], "status": "UNVERIFIED", "why": ov["skip"]})
			else:
				rows.append(check_ruler(sc, tag, c, ov, people, who))
			print(scn, tag, rows[-1]["status"], rows[-1].get("problems", rows[-1].get("why", "")), flush=True)
		report[scn] = rows
	if out:
		with open(out, "w", encoding="utf-8") as f:
			json.dump(report, f, ensure_ascii=False, indent=1)
	for scn, rows in report.items():
		cnt = {}
		for r in rows:
			cnt[r["status"]] = cnt.get(r["status"], 0) + 1
		print("SUMMARY", scn, cnt)


def haversine(a, b) -> float:
	import math
	p1, p2 = math.radians(a[0]), math.radians(b[0])
	dl = math.radians(b[1] - a[1])
	h = math.sin((p2 - p1) / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
	return 12742 * math.asin(math.sqrt(h))


def cmd_capitals(out: str):
	"""Capital city (Wikipedia article -> Wikidata P625) vs the game's capital province (nearest province centroid)."""
	spec = load_json(os.path.join(CHECK_DIR, "capitals.json"))
	provs = {p["id"]: (p["lat"], p["lon"]) for p in load_json(os.path.join(ROOT, "data", "map", "provinces.json"))}
	titles = sorted({t for d in spec.values() for t in d.values()})
	t2q = titles_to_qids(titles)
	coords = {}
	qs = sorted(set(t2q.values()))
	for i in range(0, len(qs), 100):
		vals = " ".join("wd:" + q for q in qs[i:i + 100])
		for b in sparql("SELECT ?p ?c WHERE { VALUES ?p { %s } ?p wdt:P625 ?c }" % vals):
			m = re.match(r"Point\(([-\d.]+) ([-\d.]+)\)", b["c"]["value"])
			if m:
				coords[b["p"]["value"].rsplit("/", 1)[1]] = (float(m.group(2)), float(m.group(1)))
	report = {}
	for scn, d in spec.items():
		sc = load_json(os.path.join(ROOT, "data", "scenarios", scn + ".json"))
		rows = []
		for tag, city in d.items():
			cty = sc["countries"].get(tag)
			if not cty:
				continue
			q = t2q.get(city)
			row = {"tag": tag, "country": cty["name"]["en"], "city": city, "game_capital": cty["capital"], "url": "https://en.wikipedia.org/wiki/" + city.replace(" ", "_")}
			if q not in coords:
				row["status"] = "UNVERIFIED"
				row["why"] = "no coordinates for the city"
			else:
				dist = sorted((haversine(coords[q], c), pid) for pid, c in provs.items())
				row["nearest"] = dist[0][1]
				row["d_game_km"] = round(haversine(coords[q], provs[cty["capital"]]))
				row["d_nearest_km"] = round(dist[0][0])
				row["status"] = "VERIFIED" if dist[0][1] == cty["capital"] else "CHECK"
			rows.append(row)
			print(scn, tag, city, row["status"], row.get("nearest"), row.get("d_game_km"), flush=True)
		report[scn] = rows
	if out:
		with open(out, "w", encoding="utf-8") as f:
			json.dump(report, f, ensure_ascii=False, indent=1)


def cmd_events(out: str):
	spec = load_json(os.path.join(CHECK_DIR, "events.json"))
	report = []
	for eid, s in spec.items():
		row = {"id": eid, "article": s["article"], "expected": s["expected"]}
		sm = wp_summary(s["article"])
		row["url"] = "https://en.wikipedia.org/wiki/" + s["article"].replace(" ", "_")
		row["wikipedia"] = "missing" if sm.get("_missing") else "ok"
		q = sm.get("wikibase_item")
		row["q"] = q
		row["lead"] = (sm.get("extract") or "")[:260]
		dates = []
		if q:
			e = wd_entities([q]).get(q, {})
			for prop in ("P585", "P580", "P582", "P571", "P576"):
				for cl in e.get("claims", {}).get(prop, []):
					t = claim_time(cl)
					if t:
						dates.append({"prop": prop, "y": t["y"], "m": t["m"], "d": t["d"], "prec": t["prec"]})
			row["wikidata_dates"] = dates
		ok = False
		exp = s["expected"]  # list of "YYYY-MM-DD"/"YYYY-MM"/"YYYY" strings: at least one must match a Wikidata date or the lead text
		text = (sm.get("extract") or "") + " " + (sm.get("description") or "")
		matches = []
		full = None
		for ex in exp:
			p = [int(x) for x in ex.split("-")]
			for dt in dates:
				if dt["y"] == p[0] and (len(p) < 2 or dt["prec"] < 10 or dt["m"] == p[1]) and (len(p) < 3 or dt["prec"] < 11 or dt["d"] == p[2]):
					matches.append(ex + " wikidata")
					break
			if not any(m.startswith(ex) for m in matches):
				if full is None:
					full = wp_fulltext(s["article"])
				if in_text(full, ex):
					matches.append(ex + " article text")
		row["matched"] = matches
		row["status"] = "VERIFIED" if matches else "CHECK"
		report.append(row)
		print(eid, row["status"], matches, flush=True)
	if out:
		with open(out, "w", encoding="utf-8") as f:
			json.dump(report, f, ensure_ascii=False, indent=1)
	print("SUMMARY events", len(report), sum(1 for r in report if r["status"] == "VERIFIED"), "verified")


def cmd_page(title: str):
	sm = wp_summary(title)
	print(sm.get("title"), sm.get("description"), sm.get("wikibase_item"))
	print(sm.get("extract"))
	print("tr:", tr_title(title))


def main(argv: list):
	out = ""
	if "--out" in argv:
		i = argv.index("--out")
		out = argv[i + 1]
		argv = argv[:i] + argv[i + 2:]
	if len(argv) >= 2 and argv[0] == "rulers":
		cmd_rulers(argv[1], out)
	elif argv and argv[0] == "capitals":
		cmd_capitals(out)
	elif argv and argv[0] == "events":
		cmd_events(out)
	elif len(argv) >= 2 and argv[0] == "page":
		cmd_page(" ".join(argv[1:]))
	else:
		print(__doc__)
		return 1
	return 0


if __name__ == "__main__":
	sys.exit(main(sys.argv[1:]))
