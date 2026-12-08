#!/usr/bin/env python3
"""Step 3: licence metadata + download of every chosen Commons file. Output /tmp/y2/files.json and originals in /tmp/y2/dl/."""
import json, os, re, sys, time, urllib.parse
sys.path.insert(0, os.path.dirname(__file__))
import commons
from choices import CHOICES

OUT = "/tmp/y2/files.json"


def thumb_url(m, width=250):
    """Standard-size thumbnail (full-size originals are rate-limited on this network). SVG -> PNG rendered by Wikimedia."""
    u = m["url"].split("?")[0]
    head, name = u.rsplit("/", 1)
    base, h = head.split("/commons/", 1)
    suffix = ".png" if m["mime"] == "image/svg+xml" else ""
    if m["w"] and m["w"] < width:
        return u
    return "%s/commons/thumb/%s/%s/%dpx-%s%s" % (base, h, name, width, name, suffix)


def main():
    meta = json.load(open(OUT)) if os.path.exists(OUT) else {}
    names = sorted({c["file"] for c in CHOICES.values()})
    todo = [n for n in names if n.replace(" ", "_") not in meta]
    for i in range(0, len(todo), 10):
        got = commons.info(todo[i:i + 10])
        meta.update(got)
        print(i, len(got), flush=True)
        json.dump(meta, open(OUT, "w"), indent=1, ensure_ascii=False)
    for n in names:
        k = n.replace(" ", "_")
        m = meta.get(k)
        if not m or m.get("local") and os.path.exists(m["local"]):
            continue
        if not commons.licence_ok(m):
            continue
        data = commons.fetch(thumb_url(m), binary=True, tries=6)
        if data:
            ext = ".png" if m["mime"] in ("image/svg+xml", "image/png") else os.path.splitext(m["url"].split("?")[0])[1].lower()
            p = "/tmp/y2/dl/%s%s" % (re.sub(r"[^A-Za-z0-9]+", "_", k)[:60], ext)
            open(p, "wb").write(data)
            m["local"] = p
            m["bytes"] = len(data)
            print("dl", k, len(data), flush=True)
            json.dump(meta, open(OUT, "w"), indent=1, ensure_ascii=False)
        time.sleep(0.6)
    missing = [n for n in names if n.replace(" ", "_") not in meta]
    print("missing metadata:", missing)


if __name__ == "__main__":
    main()
