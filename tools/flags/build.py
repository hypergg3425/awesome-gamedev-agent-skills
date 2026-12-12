#!/usr/bin/env python3
"""Builds data/flags.json + docs/FLAGS.md and rewrites each scenario country's `flag` / `flag_kind`."""
import glob, json, os, re, sys
sys.path.insert(0, os.path.dirname(__file__))
import defs_europe, defs_world  # noqa
from kit import FLAGS, F
import mapping
import status as st
import mapping_modern, defs_modern  # noqa
import defs_emblems, emblems  # noqa
import real

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CHRISTIAN = {"catholic", "orthodox", "protestant"}
MUSLIM = {"sunni", "shia"}
INDIC = {"hindu", "buddhist"}


def hexrgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def status(fid):
    return FLAGS[fid].get("status") or st.status_of(fid, FLAGS[fid]["kind"])


ABSENT = {}   # generated flag id -> manifest polity id (searched, nothing usable: verified_absent)


def main():
    assignments = []
    for f in sorted(glob.glob(os.path.join(ROOT, "data/scenarios/*.json"))):
        txt = open(f, encoding="utf-8").read()
        d = json.loads(txt)
        sc = os.path.basename(f)[:-5]
        mapped = {}
        for tag, c in d["countries"].items():
            fid = mapping_modern.match(sc, tag) if sc.startswith(("mod", "jul")) else mapping.match(sc, tag, c["name"]["en"])
            if fid is None:
                fid = emblems.make(tag, c["name"]["en"], c["color"], c.get("religion", ""), c.get("culture", ""), tag in mapping.STEPPE)
            assert fid in FLAGS, (sc, tag, fid)
            ofid, pid = real.override(c["name"]["en"], d["start"]["year"], status(fid))
            if ofid:
                fid = ofid
            elif pid and status(fid) == "generated":
                ABSENT[fid] = pid
            mapped[tag] = fid
            assignments.append((sc, tag, c["name"]["en"], fid))
        if sc.startswith(("modern", "july")):
            # pretty-printed (indent=1) scenario files round-trip exactly through json
            for tag, c in d["countries"].items():
                c["flag"] = {"ref": mapped[tag]}
                c["flag_kind"] = FLAGS[mapped[tag]]["kind"]
                c["flag_status"] = status(mapped[tag])
            outtxt = json.dumps(d, indent=1, ensure_ascii=False)
            if outtxt != txt:
                open(f, "w", encoding="utf-8").write(outtxt)
            continue
        # rewrite text: each country line carries one "flag":{...}
        out = []
        for line in txt.split("\n"):
            m = re.match(r'^\s*"([A-Z0-9]+)":\{"name"', line)
            if m and m.group(1) in mapped:
                tag = m.group(1)
                line = re.sub(r'("flag"\s*:\s*\{\s*"ref"\s*:\s*")[^"]*(")', lambda _m: _m.group(1) + mapped[tag] + _m.group(2), line, count=1)
                line = re.sub(r'("flag_kind"\s*:\s*")[a-z_]+(")(,"flag_status"\s*:\s*"[a-z_]+")?', lambda _m: _m.group(1) + FLAGS[mapped[tag]]["kind"] + _m.group(2) + ',"flag_status":"%s"' % status(mapped[tag]), line, count=1)
            out.append(line)
        new = "\n".join(out)
        json.loads(new)
        if new != txt:
            open(f, "w", encoding="utf-8").write(new)
    lib = {k: lib_entry(k, v) for k, v in sorted(FLAGS.items())}
    used = {a[3] for a in assignments}
    lib = {k: v for k, v in lib.items() if k in used}
    json.dump({"version": 1, "flags": lib}, open(os.path.join(ROOT, "data/flags.json"), "w"), separators=(",", ":"), ensure_ascii=False)
    write_docs(assignments, used)
    write_fixture(lib)
    kinds = {}
    for a in assignments:
        kinds[FLAGS[a[3]]["kind"]] = kinds.get(FLAGS[a[3]]["kind"], 0) + 1
    sc = {}
    for a in assignments:
        sc[status(a[3])] = sc.get(status(a[3]), 0) + 1
    print("status per country entry:", sc)
    print(len(lib), "flags;", len(assignments), "country entries;", kinds)


def lib_entry(k, v):
    e = {"kind": v["kind"], "status": status(k), "name": v["name"], "ar": v["ar"], "shape": v["shape"], "ops": v["ops"]}
    if "image" in v:
        e["image"] = v["image"]
        e["source"] = v["source"]
        if v.get("plain"):
            e["plain"] = True
        if v.get("backdrop"):
            e["backdrop"] = v["backdrop"]
    if k in ABSENT:
        e["verified_absent"] = True
        e["polity"] = ABSENT[k]
    return e


def _strs(ops, out):
    for op in ops:
        for a in op[1:]:
            if isinstance(a, str) and (a.startswith("#") or a in TINCTURES):
                out.add(a)
        if op[0] == "region":
            _strs(op[5], out)


TINCTURES = {"gules", "azure", "or", "argent", "sable", "vert", "purpure", "tenne", "sanguine", "murrey", "ermine"}


def write_fixture(lib):
    """Checked-in spec for documented flags: aspect, shape and the first (field) op; compared by tests/t_flags_status.gd."""
    fx = {}
    for k, v in sorted(lib.items()):
        if v["status"] == "documented" and "image" not in v:
            first = v["ops"][0]
            fx[k] = {"ar": v["ar"], "shape": v["shape"], "ops": len(v["ops"]), "first": [first[0]] + [a for a in first[1:] if isinstance(a, str)]}
    os.makedirs(os.path.join(ROOT, "tests/fixtures"), exist_ok=True)
    json.dump(fx, open(os.path.join(ROOT, "tests/fixtures/flag_documented_spec.json"), "w"), indent=0, ensure_ascii=False)


def write_docs(assignments, used):
    users = {}
    for sc, tag, name, fid in assignments:
        users.setdefault(fid, []).append("%s:%s" % (sc[:3], tag))
    n_img = sum(1 for a in assignments if a[3].startswith("img_"))
    n_abs = sum(1 for a in assignments if a[3] in ABSENT)
    cnt = {}
    for sc_, tag_, name_, fid_ in assignments:
        cnt[status(fid_)] = cnt.get(status(fid_), 0) + 1
    L = ["# IMPERIUM flags", "", "Generated by `python3 tools/flags/build.py` (do not edit by hand; edit `tools/flags/defs_*.py` and `mapping.py`).", "",
         "## Status audit (WS-Y)", "",
         "Every country carries `flag_status` (and the flag entry in `data/flags.json` carries `status`). Be aware that most medieval states had NO national flag; the status says honestly what we show:", "",
         "* `documented`: a flag/banner/ensign really used by the polity (modern national flags, Dannebrog, Union Flag, Banner of St Mark ...).",
         "* `heraldic`: a banner of the polity's attested coat of arms / dynastic blazon (the best-attested form for medieval and early-modern states).",
         "* `conventional`: the usual modern depiction (Wikipedia/Commons/FOTW) that is not securely attested as a contemporary flag (e.g. Seljuk, Fatimid, Abbasid, Mamluk, Ottoman beylik, Mongol tug).",
         "* `generated`: placeholder emblem banner in the country colour (nothing known); never claimed as historical.", "",
         "Country entries per status (all scenarios, %d entries): %s." % (len(assignments), ", ".join("%s %d" % (k, cnt.get(k, 0)) for k in st.STATUSES)), "",
         "### Seljuks (the audit trigger)", "",
         "No Seljuk flag of either the Great Seljuk Sultanate or the Sultanate of Rum is attested: Wikipedia's articles carry no flag, the only chronicle 'banner' is the sultan's banner lost at Basiani (1203, colour unrecorded), and Flags of the World lists the Great Seljuk flag as 'alleged'. What IS attested are motifs: the double-headed eagle (Konya walls, Kubadabad tiles, copper coins of Mas'ud II), the sun-lion (dirhams of Kaykhusraw II) and the horseman-archer / bow-and-arrow (coins; Oghuz tribal tamga). The earlier red field with a golden sun was not a Seljuk design and was replaced: Rum = black double-headed eagle on gold (`seljuk_rum`), Great Seljuk = white double-headed eagle with black bow and arrow on blue (`seljuk_eagle`, after FOTW's alleged flag). Both are `conventional`, confidence low.", "",
         "Re-checked on 2026-12-08 (WS-Y2): Wikidata Seljuk Empire Q3708094 and Sultanate of Rum Q975405 carry no flag (P41) or arms (P94), and neither English Wikipedia infobox shows a flag. Commons holds only unsourced modern reconstructions (Flag of the Seljuks.svg, Flag of Sultanate of Rum.svg, Flag of Rum.jpg ...); they cite no contemporary source and were not bundled. The labelling above therefore stands (`data/flags_sources.json`, polities `seljuk_empire` and `sultanate_of_rum`).", "",
         "Sources: https://en.wikipedia.org/wiki/Sultanate_of_Rum, https://en.wikipedia.org/wiki/Seljuk_Empire, https://www.fotw.info/FLagS/tr_imp1.html, https://dergipark.org.tr/en/pub/usad/article/299565 (all accessed 2026-12-07). Licence: designs only; all pictures are original procedural drawings (PD-compatible geometry/heraldry; CC0 for our code).", "",
         "Source links in the table are curated (Wikipedia/FOTW article), the exact Wikimedia Commons file page for verified real images (`img_*`), or - for procedurally drawn flags nobody has re-checked yet - the note `unverified: no Commons file checked` (the design follows the published specification / attested heraldry, but no source file was checked; WS-AF removed the former unverified Commons search links); 'none' for generated placeholders.", "",
         "## Verified real flags (WS-Y2)", "",
         "Every polity that was `generated` or `conventional` was looked up on Wikidata (P41 flag, P94 coat of arms), the English Wikipedia infobox (image_flag, flag_s*, image_coat ...) and Wikimedia Commons (licence metadata via the Commons API). Findings are in `data/flags_sources.json` (polity -> file, Commons page, Wikidata QID, licence, author, retrieval date, status), attributions in `docs/FLAG_CREDITS.md` (also shown in the in-game Credits screen). Only public domain / CC0 / CC BY / CC BY-SA files are bundled, downsized to PNG <= 256 px (`assets/flags/`).",
         "* `img_<polity>` flags show the real Commons picture (aspect preserved, no distortion). Status `documented` = flag really used in the period; `conventional` = Wikipedia/Commons depiction or reconstruction (e.g. after the Catalan Atlas); `heraldic` = arms / dynastic emblem. A picture is only used for scenarios inside its `years` range (anachronism rule).",
         "* A polity with no usable file keeps a generated emblem and is recorded as `status: generated, verified_absent: true` with the searched URLs and the reason (most medieval states had no flag; collectives of peoples never did). `FlagLib.verified_absent()` exposes it.",
         "* %d country entries now show a verified real picture; %d generated entries are verified absent (searched, nothing usable) out of %d polities in the manifest." % (n_img, n_abs, len(real.POL)), "",
         "Review tooling: `godot --headless --path . res://tools/flag_sheet.tscn -- /tmp/claude-0/flagsheets` renders labelled contact sheets per scenario (PNG + index txt, status bar colour); `tests/t_flags_status.gd` checks statuses, the documented-flag spec fixture (`tests/fixtures/flag_documented_spec.json`, generated by build.py), flat/duplicate flags and the Seljuk designs.", "",
         "Every country in all 10 scenarios references a flag in `data/flags.json` (`\"flag\": {\"ref\": id}`) and carries `flag_kind`:",
         "* `historical`: the real flag/banner/arms-banner of the polity at the scenario date (or the nearest well-attested one), drawn originally.",
         "* `heraldic_approx` (\"conventional\"): a plausible banner built from the ruler's dynasty/state arms, attributed arms, or a conventional emblem tied to the polity (e.g. Zimbabwe bird, Seljuk eagle) on its colour; the field colour/emblem is NOT securely attested as a flag. Plain attested flags that got a decorative emblem are listed here too.",
         "* `generic` (\"generated\"): nothing is known; an emblem banner (field division + a charge chosen deterministically from a culture/religion pool, e.g. cross for Christian, crescent/horsetail for Muslim/steppe, sun/lotus for Indic) in the country's own map colour. Never a flat rectangle (`tools/audit_flags.py`, `tests/t_flag_audit.gd`).", "",
         "Rendering: software rasteriser at 3-4x supersampling, Lanczos downscale, subtle cloth shading overlay (`FlagPaint.cloth_overlay`), FlagView draws at >= 2x the control size with mipmapped linear filtering and FlagLib caches textures. Licence: all drawings are original code/paths; the designs follow public-domain heraldry and national flags (no copied SVGs).", "",
         "All drawings are original vector code (no copied artwork). Inscriptions (Arabic mottos etc.) are deliberately not rendered.", "",
         "## Spec language", "",
         "`{ar, shape: rect|swallow|pennant|tails|banner|nepal, ops:[[op,...],...]}`. Coordinates are fractions of the current frame; thickness/charge sizes are fractions of frame height. Colours: tincture names (gules, azure, or, argent, sable, vert, purpure...) or `#rrggbb`.",
         "Ops: `f` fill, `h`/`v` stripes (`col:weight`), `+` cross, `x` saltire, `bend`/`bends`, `pale`, `fess`, `rect`, `tri`/`trir`, `poly`, `circ`, `ring`, `rays`, `border`, `frame`, `chequy`, `lozy`, `bendy`, `semy`, `taeguk`, `region` (canton/quarter with nested ops), `ch` (charge: name, cx, cy, height, colour, colour2, rotation).",
         "Charges (`scripts/ui/flag_charges.gd`, `flag_charge_defs.gd`): crosses (cross, cross_latin, cross_pattee, cross_potent, cross_jerusalem, cross_lorraine, cross_swiss), fleur, crown, castle, tower, keys, sword, zulfiqar, harp, anchor, ship, bull_head, tugh, lion, leopard, winged_lion, griffin, eagle, eagle2, dragon, horse, horseman, elephant, trident, khanda, palm, shield, quina, stars (star5..star12), sun16, wheel8/24, kiku, aoi, chains, crescent(_up), rose, firesteel, ermine, disc.", "",
         "## Flags (confidence = how sure we are the design matches the historical flag)", "",
         "| id | status | kind | design | basis | confidence | source | licence | used by |", "|---|---|---|---|---|---|---|---|---|"]
    gen = [k for k in sorted(used) if k.startswith(("gn_", "em_"))]
    for k in sorted(used):
        if k in gen:
            continue
        v = FLAGS[k]
        u = users[k]
        us = ", ".join(u[:8]) + (" +%d more" % (len(u) - 8) if len(u) > 8 else "")
        stt = status(k)
        if k.startswith("img_"):
            src, lic = v["source"], real.POL[k[4:]]["licence"]
        else:
            src, lic = st.source_of(k, v["name"], stt)
        L.append("| %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (k, stt, v["kind"], v["name"], v["note"].replace("|", "/"), v["conf"], src, lic, us))
    n = sum(len(users[k]) for k in gen)
    absent_rows = ["", "## Verified absent (searched, nothing usable)", "",
                   "Polities with `verified_absent` in `data/flags_sources.json`: no flag, banner or arms picture with an acceptable licence exists on Wikidata (P41/P94), the English Wikipedia infobox or Commons that depicts them in the scenario periods; they keep a generated emblem (or, when marked retained, their conventional procedural drawing).", "",
                   "| polity | Wikidata | reason | retained |", "|---|---|---|---|"]
    for pid, e in sorted(real.POL.items()):
        if e.get("verified_absent"):
            absent_rows.append("| %s | %s | %s | %s |" % (e["title"], e.get("wikidata", "-"), e["reason"].replace("|", "/")[:160], "conventional drawing" if e.get("retained_procedural") else "generated emblem"))
    L += ["", "## Generic / steppe banners", "", "%d country entries use %d generated emblem banners: `em_*` = conventional emblem tied to the polity (kind heraldic_approx, see `THEMED` in tools/flags/emblems.py for the reason per tag), `gn_*` = pool-chosen emblem (kind generic). Confidence: none claimed." % (n, len(gen)), "",
          "## Per-country assignment", "", "| scenario | tag | name | flag id |", "|---|---|---|---|"]
    L[len(L) - 4:len(L) - 4] = absent_rows
    for sc, tag, name, fid in assignments:
        L.append("| %s | %s | %s | %s |" % (sc, tag, name, fid))
    open(os.path.join(ROOT, "docs/FLAGS.md"), "w").write("\n".join(L) + "\n")


if __name__ == "__main__":
    main()
