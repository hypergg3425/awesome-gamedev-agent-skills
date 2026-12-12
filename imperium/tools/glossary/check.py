#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Reports banned synonyms (data/glossary.json) in every EN / TR user-visible string. Exit 1 when found."""
import glob, json, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools"))

def tr_lower(s): return s.replace("I", "ı").replace("İ", "i").lower()

def pairs():
    out = []
    def walk(o, f, p):
        if isinstance(o, dict):
            if isinstance(o.get("en"), str) and isinstance(o.get("tr"), str):
                out.append((f, p, o["en"], o["tr"]))
            for k, v in o.items():
                if k.endswith("_tr") and isinstance(v, str):
                    en = o.get(k[:-3], "")
                    out.append((f, p + "/" + k, en if isinstance(en, str) else "", v))
                walk(v, f, p + "/" + str(k))
        elif isinstance(o, list):
            for i, v in enumerate(o): walk(v, f, p + "/%d" % i)
    for f in sorted(glob.glob(os.path.join(ROOT, "data", "**", "*.json"), recursive=True)):
        if f.endswith(("glossary.json", "person_tr.json", "terms_tr.json", "turkish_audit.json")): continue
        try: walk(json.load(open(f, encoding="utf-8")), os.path.relpath(f, ROOT), "")
        except Exception: pass
    return out

PL = "[a-zçğıöşüâîûïéèêëáàäôóñ]"

def _rx(frag):
    return re.compile("(?<!" + PL + ")(?:" + frag.replace("\\p{L}", PL) + ")(?!" + PL + ")")

def hits(items=None):
    g = json.load(open(os.path.join(ROOT, "data", "glossary.json"), encoding="utf-8"))["terms"]
    comp = [(t["id"], [_rx(b) for b in t["banned_en"]], [_rx(b) for b in t["banned_tr"]], bool(t.get("tr_ui_only"))) for t in g]
    res = []
    for f, p, en, tr in (items or pairs()):
        el, tl = en.lower(), tr_lower(tr)
        ui = f.endswith("strings.json")
        for gid, ben, btr, tr_ui in comp:
            for r in ben:
                if ui and r.search(el): res.append((f, p, gid, "en:" + r.pattern, en))
            for r in btr:
                if (ui or not tr_ui) and r.search(tl): res.append((f, p, gid, "tr:" + r.pattern, tr))
    return res

if __name__ == "__main__":
    h = hits()
    for x in h: print(*x, sep=" | ")
    print(len(h), "banned-synonym hits")
    sys.exit(1 if h else 0)
