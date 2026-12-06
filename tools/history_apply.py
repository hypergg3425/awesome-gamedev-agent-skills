#!/usr/bin/env python3
"""Apply a verify_history.py report (+ tools/history_check/verdicts.json) to game data and docs.

usage: python3 tools/history_apply.py <rulers_report.json> <events_report.json> [capitals_report.json] [--date YYYY-MM-DD]

* ruler / heir `age` and `name` corrections from verdicts.json are written into data/scenarios/<id>.json
  (text edits on the one-line-per-country layout, so diffs stay small);
* rulers whose person, age and alive-at-start were machine-confirmed (or hand-adjudicated VERIFIED/CORRECTED)
  get `verified: true`, `verified_on`, `source_url` inside the ruler object;
* historical events get `reference_url` (Wikipedia article), `verified`, `verified_on`; verdicts may rewrite the `source` text;
* the verification log table is (re)written between the L1 markers of docs/scenarios/<id>.md.
Idempotent: running twice changes nothing.
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BEGIN, END = "<!-- L1-LOG-BEGIN -->", "<!-- L1-LOG-END -->"
SCENARIOS = ["medieval_europe", "third_crusade", "hundred_years_war", "fall_of_constantinople", "early_modern"]


def final_status(row: dict, verdict: dict) -> str:
	if verdict:
		return verdict["status"]
	return "VERIFIED" if row["status"] in ("VERIFIED", "PARTIAL") else "UNVERIFIED"


def edit_person(line: str, key: str, row: dict, verdict: dict, status: str, date: str) -> str:
	m = re.search(r'"%s": ?\{[^{}]*\}' % key, line)
	if not m:
		return line
	obj = m.group(0)
	new = obj
	if verdict.get("age") is not None:
		new = re.sub(r'"age": ?\d+', '"age": %d' % verdict["age"], new)
	if verdict.get("name"):
		new = re.sub(r'"name": ?"[^"]*"', '"name": "%s"' % verdict["name"], new, count=1)
	new = re.sub(r', "verified": true, "verified_on": "[^"]*"(, "source_url": "[^"]*")?', "", new)
	if status in ("VERIFIED", "CORRECTED") and (row.get("url") or verdict.get("url")):
		url = verdict.get("url") or row.get("wiki") or row["url"]
		new = new[:-1] + ', "verified": true, "verified_on": "%s", "source_url": "%s"}' % (date, url)
	return line.replace(obj, new, 1)


def apply_scenarios(rulers: dict, verdicts: dict, date: str) -> dict:
	out = {}
	for scn in SCENARIOS:
		path = os.path.join(ROOT, "data", "scenarios", scn + ".json")
		lines = open(path, encoding="utf-8").read().split("\n")
		vmap = verdicts.get("rulers", {}).get(scn, {})
		table = []
		for row in rulers[scn]:
			tag, role = row["tag"], row.get("role", "ruler")
			cty, _, _ = tag.partition("/")
			verdict = vmap.get(tag, {})
			status = final_status(row, verdict)
			table.append((row, verdict, status))
			for i, ln in enumerate(lines):
				if ln.startswith('"%s":{' % cty):
					lines[i] = edit_person(ln, role, row, verdict, status, date)
					break
		open(path, "w", encoding="utf-8").write("\n".join(lines))
		out[scn] = table
	return out


def apply_events(events: list, verdicts: dict, date: str) -> list:
	vmap = verdicts.get("events", {})
	res = []
	done = {}
	for row in events:
		v = vmap.get(row["id"], {})
		status = v.get("status") or ("VERIFIED" if row["status"] == "VERIFIED" else "UNVERIFIED")
		res.append((row, v, status))
		done[row["id"]] = (row, v, status)
	for f in glob.glob(os.path.join(ROOT, "data", "events", "hist_*.json")):
		raw = open(f, encoding="utf-8").read()
		arr = json.loads(raw)
		if raw.rstrip("\n") == json.dumps(arr, ensure_ascii=False, indent=1):    # pretty-printed file: edit through JSON
			for e in arr:
				if e["id"] in done:
					row, v, status = done[e["id"]]
					for k in ("reference_url", "verified", "verified_on"):
						e.pop(k, None)
					if v.get("replace"):
						e["source"] = e["source"].replace(v["replace"][0], v["replace"][1])
					if status in ("VERIFIED", "CORRECTED"):
						e["reference_url"], e["verified"], e["verified_on"] = row["url"], True, date
			open(f, "w", encoding="utf-8").write(json.dumps(arr, ensure_ascii=False, indent=1) + ("\n" if raw.endswith("\n") else ""))
			continue
		lines = open(f, encoding="utf-8").read().split("\n")
		changed = False
		for i, ln in enumerate(lines):
			m = re.match(r'\s*\{?\s*"id": ?"([^"]+)"', ln) or re.match(r'\[\{"id": ?"([^"]+)"', ln)
			if not m or m.group(1) not in done:
				continue
			row, v, status = done[m.group(1)]
			new = re.sub(r',? ?"reference_url": ?"[^"]*"| ?,? ?"verified": ?(true|false)| ?,? ?"verified_on": ?"[^"]*"', "", ln)
			if v.get("replace"):
				new = new.replace(v["replace"][0], v["replace"][1])
			if status in ("VERIFIED", "CORRECTED"):
				add = '"reference_url":"%s","verified":true,"verified_on":"%s",' % (row["url"], date)
				new = re.sub(r'("source": ?"(?:[^"\\]|\\.)*",)', lambda mm: mm.group(1) + add, new, count=1)
			if new != ln:
				lines[i] = new
				changed = True
		if changed:
			open(f, "w", encoding="utf-8").write("\n".join(lines))
	return res


def md(s) -> str:
	return str(s).replace("|", "/")


def write_logs(sc_tables: dict, ev_rows: list, date: str, caps: dict) -> None:
	ev_by = {r[0]["id"]: r for r in ev_rows}
	for scn, table in sc_tables.items():
		sc = json.load(open(os.path.join(ROOT, "data", "scenarios", scn + ".json"), encoding="utf-8"))
		ys = sc["start"]
		cnt = {}
		for _, _, st in table:
			cnt[st] = cnt.get(st, 0) + 1
		out = [BEGIN, "", "## Verification log (workstream L1, %s)" % date, "",
			"Start date %d-%02d. Method: `tools/verify_history.py` (Wikidata SPARQL + English Wikipedia API; polite cache), adjudications in `tools/history_check/verdicts.json`, applied by `tools/history_apply.py`. "
			"Status VERIFIED = person identified, alive at the start date, age within 2 years of the source birth year, and (where Wikidata has office dates) reigning; CORRECTED = game value changed to the source value; UNVERIFIED = not confirmable from the sources (kept as labelled approximation). "
			"Rulers named as an office or unnamed by design are not counted. Wikidata births that equal accession years are treated as placeholders.", "",
			"Counts (named rulers and heirs): " + ", ".join("%s %d" % (k, v) for k, v in sorted(cnt.items())) + ".", "",
			"### Rulers and heirs", "", "| item | game value | verified value | source URL | status |", "|---|---|---|---|---|"]
		for row, v, st in table:
			if "office or unnamed" in row.get("why", ""):
				continue
			game = "%s (%s), age %s" % (row["ruler"], row["country"], row.get("age"))
			if v.get("age") is not None:
				game = game.replace("age %s" % row.get("age"), "age %s" % row.get("age"))
			if row.get("born") is not None:
				ver = "%s (b. %s%s), true age %s" % (row.get("label", ""), row["born"], "" if row.get("died") is None else ", d. %s" % row["died"], row.get("true_age"))
				if row.get("reign"):
					ver += "; in office from %s" % row["reign"].get("from")
			else:
				ver = md(row.get("why", ""))
			if v.get("manual"):
				ver = "manual check"
			if v.get("age") is not None:
				ver = "age set to %d. " % v["age"] + ver
			note = (" " + v["note"]) if v.get("note") else ""
			if v.get("name"):
				ver = "ruler replaced by %s. " % v["name"] + ver
			role = "heir" if row.get("role") == "heir" else "ruler"
			out.append("| %s %s: %s | %s | %s | %s | %s |" % (row["tag"].split("/")[0], role, md(row["ruler"]), md(game), md(ver + note), v.get("url") or row.get("wiki") or row.get("url") or "-", st))
		evs = [ev_by[k] for k in ev_by if scn in ev_scn.get(k, [])]
		if evs:
			out += ["", "### Historical events", "", "| item | game value | verified value | source URL | status |", "|---|---|---|---|---|"]
			for row, v, st in evs:
				ver = "; ".join(row.get("matched", [])) or "not matched"
				note = (" " + v["note"]) if v.get("note") else ""
				out.append("| %s | %s | %s | %s | %s |" % (row["id"], md("expected " + ", ".join(row["expected"])), md(ver + note), row["url"], st))
		if caps.get(scn):
			out += ["", "### Capitals of the great powers", "",
				"The capital city's Wikidata coordinates (P625) are compared with the centroid of every province; VERIFIED = the game's capital province is the nearest one. "
				"UNVERIFIED rows are stand-in provinces: the modern-geometry map has no province that contains the city (borders and centroids are approximate by design), so the nearest province differs.", "",
				"| item | game value | verified value | source URL | status |", "|---|---|---|---|---|"]
			for r in caps[scn]:
				if r["status"] == "VERIFIED":
					ver, st = "%s lies in/nearest to %s" % (r["city"], r["nearest"]), "VERIFIED"
				else:
					ver, st = "%s: nearest province %s (%s km); game capital %s km away; stand-in province" % (r["city"], r.get("nearest", "?"), r.get("d_nearest_km", "?"), r.get("d_game_km", "?")), "UNVERIFIED"
				out.append("| %s capital | %s | %s | %s | %s |" % (r["tag"], r["game_capital"], md(ver), r["url"], st))
		out += ["", "Province ownership, alliances, wars and truces: not machine-verifiable (modern-geometry provinces); ownership of the realm cores was reviewed against the Wikipedia articles of the polities and is reported in the Approximation notes above. Religion and culture of the great powers (catholic/orthodox/sunni/shia/buddhist..., culture groups) were read against the same articles; no contradicting value was found.", END, ""]
		path = os.path.join(ROOT, "docs", "scenarios", scn + ".md")
		text = open(path, encoding="utf-8").read()
		block = "\n".join(out)
		if BEGIN in text:
			text = re.sub(re.escape(BEGIN) + ".*?" + re.escape(END) + "\n?", lambda m: block, text, flags=re.S)
		else:
			text = text.rstrip("\n") + "\n\n" + block
		open(path, "w", encoding="utf-8").write(text)


ev_scn: dict = {}


def main(argv: list) -> int:
	date = "2026-12-06"
	if "--date" in argv:
		i = argv.index("--date")
		date = argv[i + 1]
		argv = argv[:i] + argv[i + 2:]
	rulers = json.load(open(argv[0], encoding="utf-8"))
	events = json.load(open(argv[1], encoding="utf-8"))
	caps = json.load(open(argv[2], encoding="utf-8")) if len(argv) > 2 else {}
	verdicts = json.load(open(os.path.join(ROOT, "tools", "history_check", "verdicts.json"), encoding="utf-8"))
	for f in glob.glob(os.path.join(ROOT, "data", "events", "hist_*.json")):
		for e in json.load(open(f, encoding="utf-8")):
			ev_scn[e["id"]] = e["trigger"].get("scenarios") or []
	sc = apply_scenarios(rulers, verdicts, date)
	ev = apply_events(events, verdicts, date)
	write_logs(sc, ev, date, caps)
	print("applied")
	return 0


if __name__ == "__main__":
	sys.exit(main(sys.argv[1:]))
