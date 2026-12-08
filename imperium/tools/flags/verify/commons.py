"""Wikimedia Commons helpers: licence/author metadata (API extmetadata) and file download."""
import json, re, time, urllib.parse, urllib.request

UA = "ImperiumFlagAudit/1.0 (open-source game asset audit)"
OK_LICENCE = re.compile(r"^(public domain|pd[ -]|cc0|cc[ -]by(?![ -]nc)(?![ -]nd)|cc[ -]by-sa(?![ -]nc)(?![ -]nd))", re.I)


def fetch(url, binary=False, tries=40):
    for i in range(tries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            data = urllib.request.urlopen(req, timeout=90).read()
            return data if binary else data.decode("utf-8")
        except Exception:  # noqa
            time.sleep(3)
    return None


def strip_tags(s):
    return re.sub(r"\s+", " ", re.sub(r"<[^>]+>", "", s or "")).strip()


def info(names):
    """names: Commons file names without 'File:'. Returns {name: {licence, usage, artist, credit, url, mime, w, h, desc}}."""
    out = {}
    for i in range(0, len(names), 20):
        chunk = names[i:i + 20]
        q = urllib.parse.urlencode({"action": "query", "prop": "imageinfo", "iiprop": "extmetadata|url|mime|size", "format": "json", "formatversion": "2",
                                    "titles": "|".join("File:" + n for n in chunk)})
        t = fetch("https://commons.wikimedia.org/w/api.php?" + q)
        if not t:
            continue
        d = json.loads(t)
        norm = {n["to"]: n["from"] for n in d["query"].get("normalized", [])}
        for p in d["query"]["pages"]:
            if "imageinfo" not in p:
                continue
            ii = p["imageinfo"][0]
            m = ii.get("extmetadata", {})
            title = p["title"][5:]
            out[title.replace(" ", "_")] = {
                "licence": strip_tags(m.get("LicenseShortName", {}).get("value", "")), "usage": strip_tags(m.get("UsageTerms", {}).get("value", "")),
                "artist": strip_tags(m.get("Artist", {}).get("value", "")), "credit": strip_tags(m.get("Credit", {}).get("value", "")),
                "restrictions": strip_tags(m.get("Restrictions", {}).get("value", "")), "non_free": strip_tags(m.get("NonFree", {}).get("value", "")),
                "url": ii["url"], "mime": ii["mime"], "w": ii.get("width"), "h": ii.get("height"), "desc": strip_tags(m.get("ImageDescription", {}).get("value", ""))[:200],
                "page": "https://commons.wikimedia.org/wiki/File:" + urllib.parse.quote(title.replace(" ", "_")),
            }
        time.sleep(1)
    return out


def licence_ok(i):
    if i.get("non_free", "").lower() in ("true", "1", "yes"):
        return False
    lic = i.get("licence", "")
    return bool(OK_LICENCE.match(lic)) and "fair use" not in lic.lower()
