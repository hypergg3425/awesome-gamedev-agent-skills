#!/usr/bin/env python3
"""Reads the flag/arms fields of each polity article's infobox from English Wikipedia (action=raw), following redirects.
Wikimedia answers ~50% of requests with 429 on this network, so 429 is simply retried after 1.5 s. Output /tmp/y2/infobox.json."""
import json, os, re, sys, time, urllib.parse, urllib.request
sys.path.insert(0, os.path.dirname(__file__))
from titles import TITLES

UA = "ImperiumFlagAudit/1.0 (open-source game asset audit)"
OUT = "/tmp/y2/infobox.json"
FIELDS = re.compile(r"^\|\s*(image_flag\w*|flag_s\d+|flag_p\d+|flag\w*|image_coat\w*|coat_of_arms\w*|image_standard\w*|symbol\w*|image_symbol\w*|banner\w*|image_arms\w*|coa\w*)\s*=\s*(.*)$", re.I)


def raw(title):
    for i in range(12):
        try:
            req = urllib.request.Request("https://en.wikipedia.org/w/index.php?title=%s&action=raw" % urllib.parse.quote(title.replace(" ", "_")), headers={"User-Agent": UA})
            return urllib.request.urlopen(req, timeout=40).read().decode("utf-8")
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return ""
            time.sleep(1.5)
        except Exception:  # noqa
            time.sleep(2)
    return None


def main():
    res = json.load(open(OUT)) if os.path.exists(OUT) else {}
    for t in sorted({t for t in TITLES.values() if t}):
        if t in res and res[t].get("ok"):
            continue
        txt = raw(t)
        e = {"ok": txt is not None and txt != "", "redirect": "", "fields": {}}
        m = re.match(r"\s*#REDIRECT\s*\[\[([^\]#|]+)", txt or "", re.I)
        if m:
            e["redirect"] = m.group(1)
            txt = raw(m.group(1))
            e["ok"] = bool(txt)
        for line in (txt or "").split("\n")[:1200]:
            mm = FIELDS.match(line.strip())
            if mm and mm.group(2).strip():
                e["fields"][mm.group(1)] = re.sub(r"<!--.*?-->", "", mm.group(2)).strip()[:200]
        res[t] = e
        print(t, e["ok"], list(e["fields"].items())[:2], flush=True)
        json.dump(res, open(OUT, "w"), indent=1, ensure_ascii=False)
        time.sleep(0.8)


if __name__ == "__main__":
    main()
