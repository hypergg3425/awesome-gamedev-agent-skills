#!/usr/bin/env python3
"""Static flag audit: for every country tag of every scenario, classify the flag it uses.

  flat         spec is one plain fill (renders as a single-colour rectangle)
  placeholder  generated colour banner without any charge/emblem (plain/frame/border/cross-only on a country colour)
  ok           has an emblem (charge), or a multi-part design of a real flag (stripes, cantons, ...)
  missing      no flag ref or the ref is not in data/flags.json

Usage: python3 tools/audit_flags.py [--json out.json] [--list]
The headless render check lives in tests/t_flag_audit.gd (renders every tag and measures colour variety).
"""
import glob, json, os, sys, collections

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


def classify(spec):
    names = [o[0] for o in spec["ops"]]
    if len(names) == 1 and names[0] == "f":
        return "flat"
    if spec.get("kind") == "generic" and "ch" not in names:
        return "placeholder"
    return "ok"


def audit():
    lib = json.load(open(os.path.join(ROOT, "data/flags.json")))["flags"]
    rows = []
    for f in sorted(glob.glob(os.path.join(ROOT, "data/scenarios/*.json"))):
        sid = os.path.basename(f)[:-5]
        d = json.load(open(f))
        for tag, c in d["countries"].items():
            ref = (c.get("flag") or {}).get("ref")
            spec = lib.get(ref)
            cls = "missing" if spec is None else classify(spec)
            rows.append(dict(scenario=sid, tag=tag, name=c["name"]["en"], ref=ref, kind=(spec or {}).get("kind"), cls=cls))
    return rows


def main():
    rows = audit()
    per = collections.defaultdict(collections.Counter)
    for r in rows:
        per[r["scenario"]][r["cls"]] += 1
    tot = collections.Counter(r["cls"] for r in rows)
    print("%-26s %5s %5s %5s %5s %7s" % ("scenario", "total", "flat", "plhld", "ok", "missing"))
    for sid, c in sorted(per.items()):
        print("%-26s %5d %5d %5d %5d %7d" % (sid, sum(c.values()), c["flat"], c["placeholder"], c["ok"], c["missing"]))
    print("%-26s %5d %5d %5d %5d %7d" % ("TOTAL (country entries)", len(rows), tot["flat"], tot["placeholder"], tot["ok"], tot["missing"]))
    uniq = {r["ref"] for r in rows if r["cls"] in ("flat", "placeholder")}
    print("distinct flag ids needing work: %d" % len(uniq))
    if "--list" in sys.argv:
        for r in rows:
            if r["cls"] != "ok":
                print("  %-22s %-5s %-12s %s [%s]" % (r["scenario"], r["tag"], r["cls"], r["name"], r["ref"]))
    if "--json" in sys.argv:
        json.dump(rows, open(sys.argv[sys.argv.index("--json") + 1], "w"), indent=1)
    return 1 if (tot["flat"] or tot["placeholder"] or tot["missing"]) and "--strict" in sys.argv else 0


if __name__ == "__main__":
    sys.exit(main())
