#!/usr/bin/env python3
"""Step 4: rasterise chosen Commons files and write data/flags_sources.json (the manifest used by tools/flags/real.py,
docs/FLAG_CREDITS.md and tests/t_flags_real.gd).

  python3 finalize.py plan      writes /tmp/y2/jobs.json (src -> assets/flags/<pid>.png); run rasterize.tscn on it
  python3 finalize.py manifest  reads the raster result + /tmp/y2/files.json + /tmp/y2/cands.json and writes the manifest + docs/FLAG_CREDITS.md
"""
import glob, json, os, re, sys, unicodedata, urllib.parse
sys.path.insert(0, os.path.dirname(__file__))
from choices import CHOICES, REJECTED
from titles import TITLES, COLLECTIVES, FULL
import commons

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
RETRIEVED = "2026-12-08"
ALLOW = ["Public domain", "CC0", "CC BY 2.0", "CC BY 2.5", "CC BY 3.0", "CC BY 4.0", "CC BY-SA 2.0", "CC BY-SA 2.5", "CC BY-SA 3.0", "CC BY-SA 4.0"]
WP = "https://en.wikipedia.org/wiki/"
WD = "https://www.wikidata.org/wiki/"


EVIDENCE = {
    "seljuk_empire": "Wikidata Q3708094 has no flag (P41) and the English Wikipedia infobox has no flag. Wikimedia Commons does hold unsourced modern reconstructions (Flag of the Seljuks.svg, Flag of Seljuk Empire (16 Great Turkic Empires) 1-3.svg, Flag of Great Seljuk Empire.png) that cite no contemporary source; they were seen and deliberately NOT bundled.",
    "sultanate_of_rum": "Wikidata Q975405 has no flag (P41) and the English Wikipedia infobox has no flag. Commons holds Flag of Sultanate of Rum.svg and Flag of Rum.jpg, unsourced modern reconstructions; seen and NOT bundled. Attested motifs only: double-headed eagle (Konya walls, coins), sun-lion, horseman-archer.",
}


def slug(s):
    s = s.replace("đ", "d").replace("Đ", "D")
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "_", s.lower()).strip("_")


def title_of(name):
    if name in FULL:
        return FULL[name], False
    base = re.sub(r"\s*\(.*?\)", "", name).strip()
    if base in COLLECTIVES:
        return base, True
    if base in TITLES:
        return TITLES[base], TITLES[base] is None
    return None, False


def scenario_names():
    """English names of the countries that were `generated` or `conventional` in the pre-audit data (git v2-dev)."""
    import subprocess
    out = {}
    for f in sorted(glob.glob(os.path.join(ROOT, "data/scenarios/*.json"))):
        rel = "data/scenarios/" + os.path.basename(f)
        d = json.loads(subprocess.check_output(["git", "show", "v2-dev:" + rel], cwd=ROOT).decode("utf-8"))
        for tag, c in d["countries"].items():
            if c.get("flag_status") in ("generated", "conventional"):
                out.setdefault(c["name"]["en"], []).append((d["start"]["year"], c["flag_status"]))
    return out


def polity_titles():
    """title (or collective base name) -> sorted list of scenario country names covered."""
    cov = {}
    unresolved = []
    for name in scenario_names():
        t, coll = title_of(name)
        if t is None and not coll:
            unresolved.append(name)
            continue
        cov.setdefault(t if t else re.sub(r"\s*\(.*?\)", "", name).strip(), []).append(name)
    return cov, unresolved


def plain_image(path):
    """True when one colour covers >= 97% of the opaque pixels (a genuinely plain flag such as the Abbasid black banner)."""
    from PIL import Image
    im = Image.open(path).convert("RGBA")
    px = [p[:3] for p in im.get_flattened_data() if p[3] > 128]
    if not px:
        return True
    from collections import Counter
    return Counter((r // 16, g // 16, b // 16) for r, g, b in px).most_common(1)[0][1] / len(px) >= 0.97


def plan():
    files = json.load(open("/tmp/y2/files.json"))
    jobs = []
    for t, ch in CHOICES.items():
        m = files.get(ch["file"].replace(" ", "_"))
        if m and m.get("local") and commons.licence_ok(m):
            jobs.append({"src": m["local"], "dst": "res://assets/flags/%s.png" % slug(t)})
    json.dump(jobs, open("/tmp/y2/jobs.json", "w"))
    print(len(jobs), "jobs")


def manifest():
    files = json.load(open("/tmp/y2/files.json"))
    cands = json.load(open("/tmp/y2/cands.json"))
    res = json.load(open("/tmp/y2/jobs.json.result"))
    cov, unresolved = polity_titles()
    scen_years = scenario_names()
    pol = {}
    for t, names in sorted(cov.items()):
        pid = slug(t)
        e = {"title": t, "names": sorted(set(names))}
        cd = cands.get(t, {})
        if t in TITLES.values():
            e["wikipedia"] = WP + urllib.parse.quote(cd.get("enwiki", t).replace(" ", "_"))
        if cd.get("qid"):
            e["wikidata"] = cd["qid"]
            e["wikidata_url"] = WD + cd["qid"]
        ch = CHOICES.get(t)
        key = "res://assets/flags/%s.png" % pid
        ok = ch and res.get(key, [0, 0, False])[2]
        years_by_name = scen_years
        if ok and ch.get("years") and not any(ch["years"][0] <= y <= ch["years"][1] for n in e["names"] for y, _s in years_by_name.get(n, [])):
            ok = False
            e["anachronism"] = "the only picture found depicts %d-%d; no scenario containing this polity starts in that range" % tuple(ch["years"])
        m = files.get(ch["file"].replace(" ", "_")) if ch else None
        if ok and m:
            e.update({"status": ch["status"], "kind": ch["kind"], "image": "assets/flags/%s.png" % pid, "w": res[key][0], "h": res[key][1],
                      "commons_file": ch["file"], "commons_url": m["page"], "licence": m["licence"], "credit": m["credit"][:200], "retrieved": RETRIEVED, "note": ch["note"]})
            e["author"] = (m["artist"] or m["credit"] or "Unknown author (see the Commons file page)")[:200]
            if ch.get("years"):
                e["years"] = list(ch["years"])
            if plain_image(os.path.join(ROOT, e["image"])):
                e["plain"] = True
            e["selected_from"] = [c["src"] for c in cd.get("cands", []) if c["file"] == ch["file"]][:1]
        else:
            retained = any(s == "conventional" for n in e["names"] for _y, s in scen_years.get(n, []))
            e["status"] = "conventional" if retained else "generated"
            e["verified_absent"] = True
            if retained:
                e["retained_procedural"] = "the existing conventional procedural drawing is kept (it is labelled conventional, not historical)"
            if pid in EVIDENCE:
                e["evidence"] = EVIDENCE[pid]
            if os.path.exists(os.path.join(ROOT, "assets/flags/%s.png" % pid)):
                os.remove(os.path.join(ROOT, "assets/flags/%s.png" % pid))
                for ext in (".import",):
                    if os.path.exists(os.path.join(ROOT, "assets/flags/%s.png%s" % (pid, ext))):
                        os.remove(os.path.join(ROOT, "assets/flags/%s.png%s" % (pid, ext)))
            collective = title_of(e["names"][0])[1] and t not in TITLES.values()
            e["collective"] = bool(collective)
            seen = [c["file"] for c in cd.get("cands", [])]
            if t in REJECTED:
                e["reason"] = REJECTED[t]
            elif e.get("anachronism"):
                e["reason"] = e["anachronism"]
            elif collective:
                e["reason"] = "collective of peoples/chiefdoms or uninhabited land: no single polity and no historical flag exists; modern ethnic flags would be anachronistic"
            elif seen:
                e["reason"] = "Wikidata/Wikipedia list only unrelated, anachronistic or non-flag files (%s); none usable" % ", ".join(seen[:4])
            else:
                e["reason"] = "neither Wikidata (P41/P94) nor the English Wikipedia infobox carries a flag, banner or arms image for this polity"
            q = urllib.parse.quote_plus("flag " + t)
            e["searched"] = [WP + urllib.parse.quote(t.replace(" ", "_")) if t in TITLES.values() else None,
                             "https://commons.wikimedia.org/w/index.php?search=%s&ns6=1" % q]
            if cd.get("qid"):
                e["searched"].append(WD + cd["qid"])
            e["searched"] = [x for x in e["searched"] if x]
        pol[pid] = e
    man = {"version": 1, "retrieved": RETRIEVED, "licence_allow": ALLOW,
           "note": "Images are Wikimedia Commons files, downsized to <= 256 px PNG (same licence as the original; see docs/FLAG_CREDITS.md). "
                   "years = period the image really depicts; scenarios outside it keep a generated emblem. verified_absent = searched, nothing usable.",
           "polities": pol}
    json.dump(man, open(os.path.join(ROOT, "data/flags_sources.json"), "w"), indent=1, ensure_ascii=False)
    n_img = sum(1 for e in pol.values() if "image" in e)
    print(len(pol), "polities;", n_img, "with image;", len(pol) - n_img, "absent; unresolved names:", unresolved)
    credits(pol)


def credits(pol):
    L = ["# Flag credits", "",
         "Verified flag, banner and coat-of-arms pictures come from Wikimedia Commons (files linked below; every file was checked against the Commons licence metadata on %s)." % RETRIEVED,
         "Only public domain, CC0, CC BY and CC BY-SA files are bundled. CC BY / CC BY-SA files require attribution (author + licence + link), given here and in the in-game Credits screen;",
         "CC BY-SA files are redistributed here unmodified apart from rasterisation/downsizing to PNG (<= 256 px). The manifest `data/flags_sources.json` records file, QID and licence for each polity.", "",
         "## Attribution required (CC BY / CC BY-SA)", "", "| polity | Commons file | author | licence |", "|---|---|---|---|"]
    pub = []
    for pid, e in sorted(pol.items()):
        if "image" not in e:
            continue
        row = "| %s | [%s](%s) | %s | %s |" % (e["title"], e["commons_file"].replace("|", "/"), e["commons_url"], e["author"].replace("|", "/"), e["licence"])
        if e["licence"].startswith("CC BY"):
            L.append(row)
        else:
            pub.append(row)
    L += ["", "## Public domain / CC0 (no attribution required, listed for transparency)", "", "| polity | Commons file | author | licence |", "|---|---|---|---|"] + pub
    open(os.path.join(ROOT, "docs/FLAG_CREDITS.md"), "w", encoding="utf-8").write("\n".join(L) + "\n")


if __name__ == "__main__":
    {"plan": plan, "manifest": manifest}[sys.argv[1]]()
