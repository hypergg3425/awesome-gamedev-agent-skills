#!/usr/bin/env python3
"""Resolve each polity article title to a Wikidata item using only query.wikidata.org (mwapi EntitySearch + sitelink check)
and read P41 (flag), P94 (coat of arms) and P18 (image) values. Output /tmp/y2/wd.json."""
import json, os, re, sys, time, urllib.parse, urllib.request
sys.path.insert(0, os.path.dirname(__file__))
from titles import TITLES

UA = "ImperiumFlagAudit/1.0 (open-source game asset audit)"
OUT = "/tmp/y2/wd.json"


def sparql(q, tries=4):
    for i in range(tries):
        try:
            req = urllib.request.Request("https://query.wikidata.org/sparql?format=json&query=" + urllib.parse.quote(q), headers={"User-Agent": UA})
            return json.loads(urllib.request.urlopen(req, timeout=90).read())["results"]["bindings"]
        except Exception:  # noqa
            time.sleep(3 + 4 * i)
    return None


def main():
    os.makedirs("/tmp/y2", exist_ok=True)
    res = json.load(open(OUT)) if os.path.exists(OUT) else {}
    for t in sorted({t for t in TITLES.values() if t}):
        if t in res and res[t].get("hits"):
            continue
        q = """SELECT ?item ?lab ?desc ?wp ?flag ?coa WHERE { SERVICE wikibase:mwapi {bd:serviceParam wikibase:api "EntitySearch"; wikibase:endpoint "www.wikidata.org";
          mwapi:search "%s"; mwapi:language "en"; mwapi:limit "4". ?item wikibase:apiOutputItem mwapi:item.}
          OPTIONAL{?item rdfs:label ?lab FILTER(lang(?lab)="en")} OPTIONAL{?item schema:description ?desc FILTER(lang(?desc)="en")}
          OPTIONAL{?wp schema:about ?item; schema:isPartOf <https://en.wikipedia.org/>}
          OPTIONAL{?item wdt:P41 ?flag} OPTIONAL{?item wdt:P94 ?coa} }""" % re.sub(r"\s*\(.*?\)", "", t).replace('"', "")
        rows = sparql(q)
        hits = {}
        for r in rows or []:
            q_ = r["item"]["value"].rsplit("/", 1)[1]
            h = hits.setdefault(q_, {"label": r.get("lab", {}).get("value", ""), "desc": r.get("desc", {}).get("value", ""), "wp": urllib.parse.unquote(r["wp"]["value"].rsplit("/", 1)[1]).replace("_", " ") if "wp" in r else "", "p41": [], "p94": []})
            for k, f in (("flag", "p41"), ("coa", "p94")):
                if k in r:
                    n = urllib.parse.unquote(r[k]["value"].rsplit("/", 1)[1])
                    if n not in h[f]:
                        h[f].append(n)
        res[t] = {"hits": hits}
        print(t, "->", [(k, v["label"], v["wp"] == t, len(v["p41"])) for k, v in hits.items()][:2], flush=True)
        json.dump(res, open(OUT, "w"), indent=1, ensure_ascii=False)
        time.sleep(0.5)


if __name__ == "__main__":
    main()
