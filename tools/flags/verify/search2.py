#!/usr/bin/env python3
"""WS-AJ: slow, one-request-at-a-time Commons file search for polities with no flag yet.
Honours Retry-After on HTTP 429, backs off exponentially, resumes from the output file.
usage: search2.py OUT.json [pid ...]   (default: every non-collective polity without image and without a recheck note)"""
import json, os, random, sys, time, urllib.error, urllib.parse, urllib.request

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
UA = "GameAssetFlagAudit/1.0 (open-source strategy game; one request at a time)"
API = "https://commons.wikimedia.org/w/api.php"


def get(url, tries=12):
    wait = 20
    for _ in range(tries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            return json.loads(urllib.request.urlopen(req, timeout=60).read().decode("utf-8"))
        except urllib.error.HTTPError as e:
            ra = e.headers.get("Retry-After")
            wait = max(int(ra) + 5 if ra and ra.isdigit() else wait * 2, 15)
            print("HTTP", e.code, "wait", wait, flush=True)
        except Exception as e:  # noqa
            wait = min(wait * 2, 300)
            print("ERR", e, "wait", wait, flush=True)
        time.sleep(wait)
    return None


def search(q):
    p = urllib.parse.urlencode({"action": "query", "list": "search", "srsearch": q, "srnamespace": 6, "srlimit": 12, "format": "json", "formatversion": 2})
    d = get(API + "?" + p)
    return None if d is None else [x["title"][5:] for x in d["query"]["search"]]


def main():
    out = sys.argv[1]
    man = json.load(open(os.path.join(ROOT, "data/flags_sources.json"), encoding="utf-8"))["polities"]
    ids = sys.argv[2:] or [k for k, e in man.items() if "image" not in e and not e.get("collective") and "recheck" not in e]
    res = json.load(open(out)) if os.path.exists(out) else {}
    for pid in ids:
        if pid in res:
            continue
        q = man[pid]["title"] + " flag"
        r = search(q)
        if r is None:
            continue
        res[pid] = {"q": q, "files": r}
        json.dump(res, open(out, "w"), indent=1, ensure_ascii=False)
        print(pid, len(r), flush=True)
        time.sleep(25 + random.random() * 10)


if __name__ == "__main__":
    main()
