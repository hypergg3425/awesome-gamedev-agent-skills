#!/usr/bin/env python3
"""Merge Wikidata (P41/P94) and English Wikipedia infobox image fields into one candidate list per article. Output /tmp/y2/cands.json."""
import json, re, sys
QID_OVERRIDE = {  # titles with no exact enwiki sitelink hit: chosen Wikidata item (checked by label/description)
    "Bahmani Sultanate": "Q374521", "Bamana Empire": "Q762084", "Banjar Sultanate": "Q1660566", "Barotseland": "Q808750", "Benin Empire": "Q171203",
    "Bruneian Empire": "Q887803", "Dila'iyya": "Q1225399", "Emirate of Diriyah": "Q146871", "Emirate of Mecca": "Q4121369", "Emirate of Nejd": "Q146862",
    "Eretnids": "Q583057", "Giudicati": "Q742313", "Gorkha Kingdom": "Q3332217", "Hanthawaddy Kingdom (1287–1539)": "Q1572529", "Hoysala Empire": "Q466581",
    "Ifat Sultanate": "Q157727", "Kara Koyunlu": "Q324470", "Kartids": "Q1734616", "Khasa kingdom": "Q11980573", "Khwarazmian dynasty": "Q63134381",
    "Kingdom of Dahomey": "Q468814", "Kingdom of Imerina": "Q1071439", "Kingdom of Madagascar": "Q1071439", "Kingdom of Mutapa": "Q854468",
    "Kingdom of Zimbabwe": "Q596092", "Mamluk Sultanate (Cairo)": "Q282428", "Muisca Confederation": "Q5782830", "Northern Song": "Q319460",
    "Northern Yuan dynasty": "Q8959", "Pinya Kingdom": "Q3446213", "Principality of Albania (medieval)": "Q2454379", "Seuna (Yadava) dynasty": "Q5790",
    "Sheikhdom of Kuwait": "Q3480281", "Southern Song": "Q1147043", "Taifa of Denia": "Q252323", "Wadai Empire": "Q1132786", "Yaruba dynasty": "Q1752110",
    "Aydin (beylik)": "Q717112", "Gahadavala dynasty": "Q1147823", "Gajapati Kingdom": "Q79655", "Majapahit": "Q49326", "Kingdom of Pegu": "Q1572529",
    "Samudera Pasai Sultanate": "Q3284315", "Sultanate of Muscat and Oman": "Q157734", "Sultanate of Sennar": "Q1475713", "Toucouleur Empire": "Q536476",
    "Zeta (medieval state)": "Q178085", "Sápmi (area)": "Q62132", "Iroquois": "Q68518", "Khalkha": "Q842323",
}


def clean(v):
    out = []
    for m in re.finditer(r"(?:\[\[)?(?:File|Image|Fichier):([^|\]\n]+)", v, re.I):
        out.append(m.group(1).strip())
    if not out:
        s = re.sub(r"\{\{.*", "", v).strip()
        s = re.sub(r"^(File|Image):", "", s, flags=re.I)
        if re.search(r"\.(svg|png|jpe?g|gif|webp)\s*$", s, re.I):
            out.append(s.strip())
    return [o.replace("_", " ") for o in out]


def main():
    wd = json.load(open("/tmp/y2/wd.json"))
    alt = json.load(open("/tmp/y2/wd_alt.json"))
    ib = json.load(open("/tmp/y2/infobox.json"))
    res = {}
    for t, v in wd.items():
        q = None
        h = None
        if t in QID_OVERRIDE:
            q = QID_OVERRIDE[t]
            h = v["hits"].get(q) or alt.get(t, {}).get(q)
        else:
            for k, x in v["hits"].items():
                if x["wp"] == t:
                    q, h = k, x
                    break
        if t not in QID_OVERRIDE and q is None:
            pass
        e = {"qid": q, "label": (h or {}).get("label", ""), "cands": []}
        for f in (h or {}).get("p41", []):
            e["cands"].append({"file": f, "src": "wikidata P41"})
        for f in (h or {}).get("p94", []):
            e["cands"].append({"file": f, "src": "wikidata P94"})
        for k, val in (ib.get(t, {}).get("fields", {})).items():
            for f in clean(val):
                if not any(c["file"] == f for c in e["cands"]):
                    e["cands"].append({"file": f, "src": "enwiki infobox " + k})
        e["infobox_ok"] = ib.get(t, {}).get("ok", False)
        e["enwiki"] = ib.get(t, {}).get("redirect") or t
        res[t] = e
    json.dump(res, open("/tmp/y2/cands.json", "w"), indent=1, ensure_ascii=False)
    n0 = [t for t, e in res.items() if not e["cands"]]
    print(len(res), "articles;", len(n0), "without any flag/arms file;", sum(1 for e in res.values() if not e["qid"]), "without qid")
    for t, e in sorted(res.items()):
        print(t, e["qid"], "|", "; ".join("%s [%s]" % (c["file"][:55], c["src"].replace("enwiki infobox ", "ib:").replace("wikidata ", "wd:")) for c in e["cands"][:4]))


if __name__ == "__main__":
    main()
