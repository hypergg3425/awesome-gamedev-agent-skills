#!/usr/bin/env python3
"""Flag Turkish player-facing strings where a real Turkish word was typed in ASCII-folded form
(e.g. "Knezligi" for "Knezliği", "KARADENIZ" for "KARADENİZ").

Vocabulary of real Turkish words = every word with a Turkish-only letter (ç ğ ı ö ş ü İ) found in the Turkish text of the
game itself, plus `wordfreq` (optional: `pip install wordfreq`, never commit wheels) when available.
A word is flagged when its ASCII form is not a word in its own right but folds from a known Turkish word.

Usage: python3 tools/tr_ascii_check.py [--strict]     (exit 1 when anything is flagged)
Per-word exceptions go in tools/tr_ascii_allow.txt (one lower-case word per line, # comments).
"""
import glob, json, os, re, sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FOLD = str.maketrans("çğıöşüÇĞİÖŞÜâîûÂÎÛ", "cgiosuCGIOSUaiuAIU")
SPECIAL = set("çğıöşüÇĞİÖŞÜ")
WORD = re.compile(r"(?<!['’A-Za-zÇĞİÖŞÜçğıöşüâîûÂÎÛ])[A-Za-zÇĞİÖŞÜçğıöşüâîûÂÎÛ]{4,}")   # >= 4 letters, never an apostrophe suffix


def lower_tr(w):
    return w.replace("I", "ı").replace("İ", "i").lower()


def tr_texts():
    """(source, text) for every Turkish string: string table + tr/name_tr values in data/."""
    out = []
    st = json.load(open(os.path.join(ROOT, "data/localization/strings.json"), encoding="utf-8"))
    for k, v in st.items():
        out.append(("strings:" + k, v.get("tr", "")))

    def walk(x, src, key=""):
        if isinstance(x, dict):
            for k, v in x.items():
                if k == "tr" and isinstance(v, str):
                    out.append((src, v))
                elif k.endswith("_tr") and isinstance(v, str):
                    out.append((src, v))
                else:
                    walk(v, src, k)
        elif isinstance(x, list):
            for e in x:
                walk(e, src, key)
        elif isinstance(x, str) and key in ("tr", "name_tr", "text_tr", "title_tr"):
            out.append((src, x))

    for f in glob.glob(os.path.join(ROOT, "data/**/*.json"), recursive=True):
        if f.endswith("localization/strings.json"):
            continue
        try:
            walk(json.load(open(f, encoding="utf-8")), os.path.relpath(f, ROOT))
        except ValueError:
            pass
    # the data-name dictionaries map EN -> TR (value is Turkish)
    for f in glob.glob(os.path.join(ROOT, "data/names/*_tr.json")):
        d = json.load(open(f, encoding="utf-8"))
        for k, v in d.items():
            if isinstance(v, str):
                out.append((os.path.relpath(f, ROOT) + ":" + k, v))
    return out


def main():
    texts = tr_texts()
    allow = set()
    ap = os.path.join(ROOT, "tools/tr_ascii_allow.txt")
    if os.path.exists(ap):
        allow = {l.split("#")[0].strip().lower() for l in open(ap, encoding="utf-8") if l.split("#")[0].strip()}
    okp = os.path.join(ROOT, "data/names/tr_ascii_ok.json")  # reviewed foreign proper names that fold to a Turkish word (shipped data)
    if os.path.exists(okp):
        allow |= {w.lower() for w in json.load(open(okp, encoding="utf-8"))}
    count = Counter()
    for _, t in texts:
        for m in WORD.finditer(t):
            count[lower_tr(m.group(0))] += 1
    special = {w for w in count if any(c in SPECIAL for c in w)}
    folds = {}
    for w in special:
        folds.setdefault(w.translate(FOLD), set()).add(w)
    zipf = None
    try:
        from wordfreq import zipf_frequency
        zipf = lambda w: zipf_frequency(w, "tr")
    except ImportError:
        pass
    flagged = {}
    for src, t in texts:
        for m in WORD.finditer(t):
            w = m.group(0)
            lw = lower_tr(w)
            # shouting caps (KARADENIZ) carry no case information: only judge words as written in prose or Title case
            if lw in allow or any(c in SPECIAL for c in lw):
                continue
            # an upper-case ASCII "I" may be a legitimate dotless capital (KARADENIZ is not; "Irak" is): judge on the lower form
            cands = folds.get(lw.translate(FOLD))
            if not cands:
                continue
            real = {c for c in cands if c != lw}
            if not real:
                continue
            own = count[lw] - (0)
            if zipf and zipf(lw) >= 3.0:
                continue
            # the ASCII form is also used far more often than the accented forms: it is a word of its own ("is" vs "iş")
            if own >= 2 * sum(count[c] for c in real) + 3:
                continue
            flagged.setdefault((w, tuple(sorted(real))), []).append(src)
    for (w, real), srcs in sorted(flagged.items()):
        print("%-22s -> %-30s %s" % (w, "/".join(real), ", ".join(sorted(set(srcs))[:2])))
    print("%d strings, %d suspicious words" % (len(texts), len(flagged)))
    if flagged and "--strict" in sys.argv:
        sys.exit(1)


if __name__ == "__main__":
    main()
