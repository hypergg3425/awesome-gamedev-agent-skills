#!/usr/bin/env python3
"""WS-AJ flags round 2: record the slow Commons re-search of polities without a flag and bundle the accepted files.
Inputs (made by search2.py / info lookups, kept out of the repo): /tmp/claude-0/aj/search.json, dl/*.png.
Run: python3 round2.py   (then godot rasterise is NOT needed: thumbnails were fetched as <=250 px PNG)"""
import json, os, re, shutil, sys
sys.path.insert(0, os.path.dirname(__file__))
from PIL import Image
import finalize

ROOT = finalize.ROOT
MAN = os.path.join(ROOT, "data/flags_sources.json")
WORK = "/tmp/claude-0/aj"
DATE = "2026-12-12"
WP = "https://commons.wikimedia.org/wiki/File:"

# pid -> (commons file, local png, status, kind, years, note, author, licence, credit)
ADD = {
    "byzantine_empire": ("Byzantine imperial flag, 14th century.svg", "Byzantine_imperial_flag_14th_century_svg.png", "conventional", "flag", [1261, 1453],
                         "imperial ensign (basilikon phlamoulon) after the Castilian Book of All Kingdoms (c. 1350) and Pseudo-Kodinos; modern redrawing", "Cplakidas (derived from an earlier Byzantine imperial flag file)", "CC BY-SA 3.0", ""),
    "ayyubid_dynasty": ("Flag of Ayyubid Dynasty.svg", "Flag_of_Ayyubid_Dynasty_svg.png", "conventional", "flag", [1171, 1260],
                        "plain yellow: yellow was the colour of the ruler's banner under Ayyubids and Mamluks (J. Hathaway); exact design not attested", "Ch1902", "Public domain", ""),
    "mamluk_sultanate_cairo": ("Flag of the Mamluk Sultanate (Alexandria).svg", "Flag_of_the_Mamluk_Sultanate_Alexandria_svg.png", "conventional", "flag", [1250, 1517],
                               "after the Catalan Atlas (c. 1375) and Dulcert's portolan chart (1339); modern redrawing", "Samhanin", "CC BY-SA 3.0", ""),
    "isaac_komnenos_of_cyprus": ("Attributed arms of Isaak Comnenus of Cyprus.svg", "Attributed_arms_of_Isaak_Comnenus_of_Cyprus_svg.png", "heraldic", "arms", [1184, 1191],
                                 "arms attributed to Isaac Komnenos by later English heraldic tradition (the arms of Portsmouth); not contemporary", "Dragases at en.wikipedia", "Public domain", ""),
}
# searched in round 2 (Commons file search, one request at a time); candidates seen but not bundled, with the reason
NOT_BUNDLED = "unsourced or speculative modern reconstructions, non-depictions, wrong-period files or odd renderings; none bundled"
SKIPPED = {
    "almoravid_dynasty": "Banner of the Almoravids.svg (per N. Mouline) renders as a banner with decorative tabs on a transparent background; not usable as a flag picture; other files unsourced",
    "marinid_dynasty": "Banner of the Merinids.svg is gold calligraphy on a transparent background (no field); others unsourced or flagged 'possible'",
    "mughal_empire": "Flag of the Mughal Empire (triangular).svg is a Commons user's reconstruction of the alam; the other files are fictional or flag-map crops",
    "tahirid_dynasty": "Flag of the Tahirids.svg (CC BY 4.0, after Lux-Wurm 2001) is usable but the dynasty ended 1517 and the only scenario containing it starts 1519",
    "sultanate_of_zanzibar": "Flag of the Sultanate of Zanzibar.svg shows an ornate striped design that could not be matched to a source for the period shown",
    "timurid_empire": "the 1599 Safavid manuscript file is a miniature crop, not a flag picture; the other files are modern attributions (1969) or fictive",
    "eretnids": "Flag of Semiso in Catalan atlas.svg is marked highly speculative about which polity it shows",
}


def main():
    man = json.load(open(MAN, encoding="utf-8"))
    pol = man["polities"]
    info = json.load(open(os.path.join(WORK, "info1.json")))
    srch = json.load(open(os.path.join(WORK, "search.json")))
    for pid, (f, png, st, kind, yrs, note, author, lic, _c) in ADD.items():
        e = pol[pid]
        m = info[f]
        assert m["licence"] == lic, (f, m["licence"])
        im = Image.open(os.path.join(WORK, "dl", png)).convert("RGBA")
        assert max(im.size) <= 256
        im.save(os.path.join(ROOT, "assets/flags/%s.png" % pid))
        for k in ("verified_absent", "retained_procedural", "reason", "searched", "evidence"):
            e.pop(k, None)
        e.update({"status": st, "kind": kind, "image": "assets/flags/%s.png" % pid, "w": im.size[0], "h": im.size[1], "commons_file": f,
                  "commons_url": WP + f.replace(" ", "_"), "licence": lic, "credit": m["credit"][:200], "retrieved": DATE, "note": note,
                  "author": author, "years": yrs, "selected_from": ["Commons file search '%s'" % srch[pid]["q"] if pid in srch else "Commons file search"]})
        e["collective"] = False
        if finalize.plain_image(os.path.join(ROOT, e["image"])):
            e["plain"] = True
    for pid, r in srch.items():
        e = pol[pid]
        if "image" in e:
            continue
        e["recheck"] = "%s (WS-AJ): Commons file search '%s' re-run slowly (%d results); %s" % (DATE, r["q"], len(r["files"]), SKIPPED.get(pid, NOT_BUNDLED if r["files"] else "no file found"))
    json.dump(man, open(MAN, "w"), indent=1, ensure_ascii=False)
    finalize.credits(pol)


if __name__ == "__main__":
    main()
