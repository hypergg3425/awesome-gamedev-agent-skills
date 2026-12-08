"""Verified-image layer (WS-Y2): data/flags_sources.json -> per-scenario-entry flag overrides.

A country that was `generated`/`conventional` gets the polity's real Commons image (flag id `img_<polity>`) when the manifest has one
and the scenario year lies inside the image's `years` range; otherwise it keeps its emblem, which is then recorded as
`verified_absent` (the polity was searched on Wikidata / Wikipedia / Commons and nothing usable exists for that period)."""
import json, os, re, sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "verify"))
from titles import TITLES, COLLECTIVES, FULL  # noqa: E402
from kit import FLAGS  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MAN = json.load(open(os.path.join(ROOT, "data/flags_sources.json"), encoding="utf-8"))
POL = MAN["polities"]


def _slug(s):
    import unicodedata
    s = s.replace("đ", "d").replace("Đ", "D")
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "_", s.lower()).strip("_")


def polity_of(name):
    """Manifest polity id for a scenario country name, or None."""
    if name in FULL:
        t = FULL[name]
    else:
        base = re.sub(r"\s*\(.*?\)", "", name).strip()
        t = base if base in COLLECTIVES else TITLES.get(base)
        if t is None and base not in COLLECTIVES:
            return None
        t = t or base
    pid = _slug(t)
    return pid if pid in POL else None


def applies(pid, year):
    e = POL[pid]
    if "image" not in e:
        return False
    y = e.get("years")
    return not y or y[0] <= year <= y[1]


def image_fid(pid):
    e = POL[pid]
    fid = "img_" + pid
    if fid not in FLAGS:
        ar = round(e["w"] / e["h"], 4)
        FLAGS[fid] = dict(kind="historical" if e["status"] == "documented" else "heraldic_approx", name=e["title"], ar=ar, shape="rect", ops=[],
                          note=e.get("note", ""), conf="medium", status=e["status"], plain=e.get("plain", False), backdrop="#e9e1cc" if e["kind"] == "arms" else "", image="res://" + e["image"], source=e["commons_url"])
    return fid


def override(name, year, status):
    """-> (flag id or None, polity id or None). Only generated/conventional entries are touched."""
    if status not in ("generated", "conventional"):
        return None, None
    pid = polity_of(name)
    if pid is None:
        return None, None
    return (image_fid(pid) if applies(pid, year) else None), pid
