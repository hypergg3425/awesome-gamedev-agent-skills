#!/usr/bin/env python3
"""Historical verification helper (workstream L2).

Checks scenario rulers/heirs against Wikidata (birth/death dates, offices held with date
qualifiers) and Wikipedia (infobox reign / term text), and the modern_world scenario against
Wikidata office holders (P35 head of state, P6 head of government, P36 capital, P463 membership).

  python3 tools/verify_history2.py persons <scenario> [--cache DIR] [--out report.json]
  python3 tools/verify_history2.py modern [--date 2026-01-01] [--cache DIR] [--out report.json]
  python3 tools/verify_history2.py membership [--date 2026-01-01]

Persons are listed in tools/history2_persons.py (scenario -> [(tag, role, wikipedia title)]).
Network: en.wikipedia.org, www.wikidata.org, query.wikidata.org. Results are cached on disk so a rerun is cheap.
"""
import urllib.error, argparse, hashlib, json, os, re, sys, time, urllib.parse, urllib.request

UA = "imperium-history-check/1.0 (game data verification; non-commercial)"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CACHE = os.environ.get("HIST_CACHE", os.path.join(ROOT, ".hist_cache"))
_last = [0.0]


def get(url, accept="application/json", delay=1.0):
	os.makedirs(CACHE, exist_ok=True)
	path = os.path.join(CACHE, hashlib.sha1(url.encode()).hexdigest())
	if os.path.exists(path):
		return open(path, encoding="utf-8").read()
	for attempt in range(8):
		wait = delay - (time.time() - _last[0])
		if wait > 0:
			time.sleep(wait)
		_last[0] = time.time()
		req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": accept})
		try:
			with urllib.request.urlopen(req, timeout=60) as r:
				txt = r.read().decode("utf-8")
			open(path, "w", encoding="utf-8").write(txt)
			return txt
		except urllib.error.HTTPError as e:  # 429: honour Retry-After (shared egress IP)
			err = e
			ra = e.headers.get("Retry-After", "") if e.headers else ""
			time.sleep(min(120, int(ra) + 3 if ra.isdigit() else 10 + attempt * 10))
		except Exception as e:  # network hiccups
			time.sleep(5 + attempt * 10)
			err = e
	raise RuntimeError(f"fetch failed {url}: {err}")


def jget(url):
	return json.loads(get(url))


def load_scn(sid):
	return json.load(open(os.path.join(ROOT, "data", "scenarios", sid + ".json"), encoding="utf-8"))


# ---------- Wikipedia / Wikidata helpers ----------
def wp_qids(titles):
	"""title -> (resolved title, QID, missing?) via redirects + pageprops, 40 per request."""
	out = {}
	for i in range(0, len(titles), 40):
		chunk = titles[i:i + 40]
		url = ("https://en.wikipedia.org/w/api.php?action=query&format=json&redirects=1&prop=pageprops&ppprop=wikibase_item&titles="
			   + urllib.parse.quote("|".join(chunk)))
		d = jget(url)["query"]
		norm = {n["from"]: n["to"] for n in d.get("normalized", [])}
		red = {r["from"]: r["to"] for r in d.get("redirects", [])}
		pages = {p["title"]: p for p in d["pages"].values()}
		for t in chunk:
			t2 = red.get(norm.get(t, t), norm.get(t, t))
			p = pages.get(t2)
			out[t] = (t2, (p or {}).get("pageprops", {}).get("wikibase_item"), p is None or "missing" in p)
	return out


def wd_entities(qids, props="claims|sitelinks|labels"):
	out = {}
	qids = [q for q in qids if q]
	for i in range(0, len(qids), 20):
		chunk = qids[i:i + 20]
		url = ("https://www.wikidata.org/w/api.php?action=wbgetentities&format=json&props=" + props
			   + "&languages=en|tr&sitefilter=trwiki|enwiki&ids=" + "|".join(chunk))
		out.update(jget(url).get("entities", {}))
	return out


def claim_time(ent, pid):
	for c in ent.get("claims", {}).get(pid, []):
		v = c.get("mainsnak", {}).get("datavalue", {}).get("value")
		if v and "time" in v:
			m = re.match(r"([+-])(\d+)-(\d\d)-(\d\d)", v["time"])
			prec = v.get("precision", 11)
			y = int(m.group(2)) * (-1 if m.group(1) == "-" else 1)
			mo, dd = int(m.group(3)), int(m.group(4))
			return (y, mo if prec >= 10 else 0, dd if prec >= 11 else 0, prec)
	return None


def fmt_date(t):
	if not t:
		return "?"
	y, m, d, _ = t
	return f"{y:04d}" + (f"-{m:02d}" if m else "") + (f"-{d:02d}" if d else "")


def age_at(birth, y, m):
	if not birth:
		return None
	by, bm = birth[0], birth[1] or 6
	return y - by - (1 if m < bm else 0)


def infobox_reign(title):
	"""Raw text of the infobox reign / term fields (best effort)."""
	url = ("https://en.wikipedia.org/w/api.php?action=query&format=json&prop=revisions&rvprop=content&rvslots=main&redirects=1&titles="
		   + urllib.parse.quote(title))
	d = jget(url)["query"]["pages"]
	txt = ""
	for p in d.values():
		for r in p.get("revisions", []):
			txt = r["slots"]["main"].get("*", "") or r["slots"]["main"].get("content", "")
	found = []
	for key in ("reign", "term_start", "term_end", "reign-type", "succession", "title", "birth_date", "death_date"):
		for m in re.finditer(r"\|\s*" + key + r"\s*=\s*([^\n|]*(?:\{\{[^}]*\}\}[^\n|]*)*)", txt[:30000]):
			s = re.sub(r"\{\{(?:nowrap|nobr)\|([^}]*)\}\}", r"\1", m.group(1))
			s = re.sub(r"<[^>]+>|\[\[(?:[^|\]]*\|)?([^\]]*)\]\]", r"\1", s).strip()
			if s and key in ("reign", "term_start", "term_end"):
				found.append(f"{key}: {s[:120]}")
	return found[:6]


def office_spans(ent):
	"""P39 (position held) / P35.. spans with qualifiers: [(office qid, start, end)]."""
	spans = []
	for c in ent.get("claims", {}).get("P39", []):
		v = c.get("mainsnak", {}).get("datavalue", {}).get("value", {})
		q = c.get("qualifiers", {})

		def qt(p):
			for s in q.get(p, []):
				vv = s.get("datavalue", {}).get("value")
				if vv and "time" in vv:
					return vv["time"][1:11]
			return None
		spans.append((v.get("id"), qt("P580"), qt("P582")))
	return spans


# ---------- persons mode ----------
def persons(sid):
	sys.path.insert(0, os.path.join(ROOT, "tools"))
	from history2_persons import PERSONS
	scn = load_scn(sid)
	sy, sm = scn["start"]["year"], scn["start"]["month"]
	rows = PERSONS[sid]
	res = wp_qids(sorted({r[2] for r in rows}))
	ents = wd_entities([v[1] for v in res.values()])
	report = []
	for tag, role, title, *rest in rows:
		c = scn["countries"].get(tag)
		if not c:
			report.append({"tag": tag, "role": role, "wp": title, "error": "no such tag"})
			continue
		g = c["ruler"] if role == "ruler" else c.get("heir")
		rt, qid, missing = res[title]
		ent = ents.get(qid, {}) if qid else {}
		b, dth = claim_time(ent, "P569"), claim_time(ent, "P570")
		age = age_at(b, sy, sm)
		tr = ent.get("sitelinks", {}).get("trwiki", {}).get("title")
		reign = infobox_reign(rt) if not missing else []
		alive = (dth is None) or (dth[0], dth[1] or 12) >= (sy, sm)
		row = {"tag": tag, "role": role, "game_name": g["name"] if g else None, "game_age": g["age"] if g else None,
			   "wp": rt, "qid": qid, "birth": fmt_date(b), "death": fmt_date(dth), "age_at_start": age,
			   "alive_at_start": alive, "trwiki": tr, "reign": reign,
			   "age_ok": (age is not None and g is not None and abs(age - g["age"]) <= 1),
			   "missing": missing, "note": rest[0] if rest else ""}
		report.append(row)
	return report


def print_persons(rep):
	for r in rep:
		if "error" in r:
			print(r)
			continue
		flag = "OK " if r["age_ok"] and r["alive_at_start"] else "XX "
		print(f"{flag}{r['tag']:5} {r['role']:5} game={r['game_age']!s:>4} {str(r['game_name'])[:38]:38} | wp={r['wp'][:34]:34} b={r['birth']:10} d={r['death']:10} age={r['age_at_start']} tr={r['trwiki']}")
		for x in r["reign"][:3]:
			print("        ", x)


# ---------- events mode ----------
def infobox_fields(title, keys=("date", "place", "location", "result", "territory", "signed", "location_signed", "participants")):
	url = ("https://en.wikipedia.org/w/api.php?action=query&format=json&prop=revisions&rvprop=content&rvslots=main&redirects=1&titles="
		   + urllib.parse.quote(title))
	pages = jget(url)["query"]["pages"]
	txt, real = "", title
	for p in pages.values():
		real = p.get("title", title)
		for r in p.get("revisions", []):
			txt = r["slots"]["main"].get("*", "") or r["slots"]["main"].get("content", "")
	out = []
	for k in keys:
		m = re.search(r"\|\s*" + k + r"\s*=\s*(.*?)(?=\n\s*\||\n\}\})", txt[:40000], re.S)
		if m:
			v = re.sub(r"\{\{(?:nowrap|nobr|start date|end date|dts|Start date and end date)\|?([^}]*)\}\}", r"\1", m.group(1))
			v = re.sub(r"<ref.*?(?:</ref>|/>)|<[^>]+>|\[\[(?:[^|\]]*\|)?([^\]]*)\]\]|\{\{[^}]*\}\}", lambda x: x.group(1) or "", v, flags=re.S)
			out.append(f"{k}: {' '.join(v.split())[:150]}")
	return real, out


def wp_extracts(titles):
	"""title -> intro extract (plain text), 20 per request."""
	out = {}
	for i in range(0, len(titles), 20):
		chunk = titles[i:i + 20]
		url = ("https://en.wikipedia.org/w/api.php?action=query&format=json&prop=extracts&exintro=1&explaintext=1&exlimit=20&redirects=1&titles="
			   + urllib.parse.quote("|".join(chunk)))
		d = jget(url)["query"]
		norm = {n["from"]: n["to"] for n in d.get("normalized", [])}
		red = {r["from"]: r["to"] for r in d.get("redirects", [])}
		pages = {p["title"]: p.get("extract", "") for p in d["pages"].values()}
		for t in chunk:
			out[t] = pages.get(red.get(norm.get(t, t), norm.get(t, t)), "")
	return out


def event_dates(ent):
	"""Wikidata point in time (P585), start (P580), end (P582) of an event item."""
	return {k: fmt_date(claim_time(ent, p)) for k, p in (("point", "P585"), ("start", "P580"), ("end", "P582")) if claim_time(ent, p)}


def events():
	sys.path.insert(0, os.path.join(ROOT, "tools"))
	from history2_events import EVENTS
	import glob
	allev = {}
	for f in glob.glob(os.path.join(ROOT, "data", "events", "hist_*.json")):
		for e in json.load(open(f, encoding="utf-8")):
			allev[e["id"]] = e
	titles = sorted(set(EVENTS.values()))
	res = wp_qids(titles)
	ents = wd_entities([v[1] for v in res.values()], props="claims")
	ext = wp_extracts(titles)
	rows = []
	for eid, title in EVENTS.items():
		e = allev.get(eid)
		rt, qid, missing = res[title]
		rows.append({"id": eid, "source": e.get("source") if e else None, "wp": rt, "missing": missing, "qid": qid,
					 "wikidata": event_dates(ents.get(qid, {})), "extract": " ".join(ext.get(title, "").split())[:420]})
	return rows


# ---------- modern mode ----------
SPARQL = "https://query.wikidata.org/sparql?format=json&query="


def sparql(q):
	d = json.loads(get(SPARQL + urllib.parse.quote(q), delay=1.0))
	return d["results"]["bindings"]


def office_at(prop, isos, date):
	"""iso3 -> [office holder labels valid at date] for property P35/P6 (+ capital P36)."""
	vals = " ".join(f'"{i}"' for i in isos)
	q = (f"SELECT ?iso ?hLabel ?s ?e WHERE {{ VALUES ?iso {{{vals}}} ?c wdt:P298 ?iso. ?c p:{prop} ?st. ?st ps:{prop} ?h. "
		 f"OPTIONAL{{?st pq:P580 ?s}} OPTIONAL{{?st pq:P582 ?e}} SERVICE wikibase:label {{bd:serviceParam wikibase:language \"en\".}} }}")
	out = {}
	for b in sparql(q):
		s = b.get("s", {}).get("value", "")[:10]
		e = b.get("e", {}).get("value", "")[:10]
		if (not s or s <= date) and (not e or e > date):
			out.setdefault(b["iso"]["value"], []).append(b["hLabel"]["value"])
	return out


def members_of(org_qid, date):
	q = (f"SELECT ?iso ?s ?e WHERE {{ ?c wdt:P298 ?iso. ?c p:P463 ?st. ?st ps:P463 wd:{org_qid}. OPTIONAL{{?st pq:P580 ?s}} OPTIONAL{{?st pq:P582 ?e}} }}")
	out = set()
	for b in sparql(q):
		s = b.get("s", {}).get("value", "")[:10]
		e = b.get("e", {}).get("value", "")[:10]
		if (not s or s <= date) and (not e or e > date):
			out.add(b["iso"]["value"])
	return out


def surname_tokens(label):
	return [t for t in re.split(r"[\s\-']+", re.sub(r"\(.*?\)", "", label)) if len(t) > 2]


def norm(s):
	import unicodedata
	return unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode().lower()


def modern(date):
	scn = load_scn("modern_world")
	isos = [t for t in scn["countries"] if re.fullmatch(r"[A-Z]{3}", t)]
	hos, hog, cap = {}, {}, {}
	for i in range(0, len(isos), 60):
		ch = isos[i:i + 60]
		hos.update(office_at("P35", ch, date))
		hog.update(office_at("P6", ch, date))
		cap.update(office_at("P36", ch, date))
	rows = []
	for t in isos:
		c = scn["countries"][t]
		game = norm(c["ruler"]["name"])
		wd = hos.get(t, []) + hog.get(t, [])
		match = [w for w in wd if any(norm(tok) in game for tok in surname_tokens(w)[-2:])]
		rows.append({"tag": t, "game": c["ruler"]["name"], "age": c["ruler"]["age"], "wd_hos": hos.get(t), "wd_hog": hog.get(t),
					 "wd_capital": cap.get(t), "match": bool(match)})
	return rows


def main():
	ap = argparse.ArgumentParser()
	ap.add_argument("mode", choices=["persons", "modern", "membership", "events"])
	ap.add_argument("scenario", nargs="?")
	ap.add_argument("--date", default="2026-01-01")
	ap.add_argument("--out")
	a = ap.parse_args()
	if a.mode == "persons":
		rep = persons(a.scenario)
		print_persons(rep)
	elif a.mode == "events":
		rep = events()
		for r in rep:
			print(f"== {r['id']} | {r['source']}\n   wp={r['wp']} {r['qid']} wd={r['wikidata']}\n   {r['extract']}")
	elif a.mode == "modern":
		rep = modern(a.date)
		for r in rep:
			print(("OK " if r["match"] else "?? ") + f"{r['tag']} game={r['game'][:60]!r} hos={r['wd_hos']} hog={r['wd_hog']} cap={r['wd_capital']}")
	else:
		orgs = {"NATO": "Q7184", "EU": "Q458", "BRICS": "Q131561", "CSTO": "Q190153", "SCO": "Q485207", "GCC": "Q204656"}
		rep = {k: sorted(members_of(v, a.date)) for k, v in orgs.items()}
		for k, v in rep.items():
			print(k, len(v), " ".join(v))
	if a.out:
		json.dump(rep, open(a.out, "w"), indent=1, ensure_ascii=False)


if __name__ == "__main__":
	main()
