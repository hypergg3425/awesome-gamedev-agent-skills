#!/usr/bin/env python3
"""Second Wikidata pass for titles without an exact enwiki sitelink match: alternative search strings. Output /tmp/y2/wd_alt.json."""
import json, re, sys, time, urllib.parse, urllib.request
sys.path.insert(0, "/home/user/wt/y2-flags/tools/flags/verify")
from wd_resolve import sparql
ALT = {"Alania": "Alania medieval kingdom", "Aydin (beylik)": "Aydinids", "Gahadavala dynasty": "Gahadavala", "Gajapati Kingdom": "Gajapati Empire",
       "Kediri Kingdom": "Kediri", "Khanate of Sibir": "Siberia Khanate", "Kingdom of Maldives": "Maldives sultanate", "Kingdom of Pegu": "Hanthawaddy",
       "Lunda Empire": "Lunda", "Majapahit": "Majapahit Empire", "Malla (Nepal)": "Malla dynasty Nepal", "Samudera Pasai Sultanate": "Samudera Pasai",
       "Sultanate of Muscat and Oman": "Muscat and Oman", "Sultanate of Sennar": "Funj Sultanate", "Toucouleur Empire": "Toucouleur", "Zaydi Imamate of Yemen": "Imamate of Yemen",
       "Zeta (medieval state)": "Principality of Zeta", "Tibet (1912–1951)": "Tibet 1912 1951", "Southern Song": "Song dynasty Southern", "Northern Song": "Northern Song Dynasty",
       "Principality of Albania (medieval)": "Principality of Arbanon", "Khwarazmian dynasty": "Khwarazmian Empire", "Senussi": "Senussi order",
       "Sápmi (area)": "Sami flag"}
out = {}
for t, s in ALT.items():
    q = """SELECT ?item ?lab ?desc ?flag ?coa WHERE { SERVICE wikibase:mwapi {bd:serviceParam wikibase:api "EntitySearch"; wikibase:endpoint "www.wikidata.org";
      mwapi:search "%s"; mwapi:language "en"; mwapi:limit "4". ?item wikibase:apiOutputItem mwapi:item.}
      OPTIONAL{?item rdfs:label ?lab FILTER(lang(?lab)="en")} OPTIONAL{?item schema:description ?desc FILTER(lang(?desc)="en")}
      OPTIONAL{?item wdt:P41 ?flag} OPTIONAL{?item wdt:P94 ?coa} }""" % s
    h = {}
    for r in sparql(q) or []:
        k = r["item"]["value"].rsplit("/", 1)[1]
        e = h.setdefault(k, {"label": r.get("lab", {}).get("value", ""), "desc": r.get("desc", {}).get("value", "")[:60], "p41": [], "p94": []})
        for kk, f in (("flag", "p41"), ("coa", "p94")):
            if kk in r:
                n = urllib.parse.unquote(r[kk]["value"].rsplit("/", 1)[1])
                if n not in e[f]:
                    e[f].append(n)
    out[t] = h
    print(t, [(k, v["label"], v["desc"][:30], len(v["p41"])) for k, v in h.items()], flush=True)
    time.sleep(0.5)
json.dump(out, open("/tmp/y2/wd_alt.json", "w"), indent=1, ensure_ascii=False)
