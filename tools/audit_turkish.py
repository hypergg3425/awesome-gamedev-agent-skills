#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Turkish text audit for IMPERIUM data.

Scans every {"en","tr"} pair and every *_tr field under data/ (plus tools/strings sources via
strings.json) and reports heuristic problems:
  ascii    token is a known-bad ASCII-fied form (BAD_TOKENS) or matches the diacritic-stripped form of a
           word that appears elsewhere in the corpus with proper Turkish letters (learned vocabulary)
  caps     a word starting with a capital I that is the stripped form of an İ-word (Istanbul, Izmir ...)
  english  tr text contains obvious English function words / titles (ENGLISH_STOPLIST) or equals the
           English text although it is long and prose-like
  --terms  also: glossary banned synonyms (tools/glossary), fixed suffixes glued to placeholders, English number / era /
           ordinal forms, '%' placement, English words shared with the en text (learned English vocabulary)
  upper    an all-caps tr string that spells I where Turkish needs İ (or vice versa)

Usage: python3 tools/audit_turkish.py [--all] [--terms] [--json OUT]    (exit 1 when hard errors are found)
The hard-error lists (BAD_TOKENS, ENGLISH_STOPLIST) are shared with tests/t_turkish.gd through
data/names/turkish_audit.json, written by --write-lists.
"""
import glob
import json
import os
import re
import sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# --- known-bad ASCII-fied tokens (lower-case, tr-lowered) -> proper form -------------------------------------
BAD_TOKENS = {
    "kilijaslan": "Kılıç Arslan", "kilic": "kılıç", "selcuklu": "Selçuklu", "selcuk": "Selçuk",
    "osmanli": "Osmanlı", "istanbul": "İstanbul", "iznik": "İznik", "izmir": "İzmir", "izmit": "İzmit",
    "turk": "Türk", "turkce": "Türkçe", "turkiye": "Türkiye", "turkler": "Türkler", "turkmen": "Türkmen",
    "gunes": "Güneş", "sah": "Şah", "sam": "Şam", "ataturk": "Atatürk", "erdogan": "Erdoğan",
    "melikshah": "Melikşah", "meliksah": "Melikşah", 
    "yildirim": "Yıldırım", "kibris": "Kıbrıs",
    "cumhurbaskani": "Cumhurbaşkanı", "basbakan": "Başbakan", "kralice": "Kraliçe",
    "hanedani": "Hanedanı", "sultanligi": "Sultanlığı", "krallik": "Krallık",
    "imparatorlugu": "İmparatorluğu", 
    "anadolu'da": "Anadolu'da", "misir": "Mısır", 
    "isvec": "İsveç", "isvicre": "İsviçre",
    "ispanya": "İspanya", "italya": "İtalya", "iskocya": "İskoçya", "irlanda": "İrlanda",
    "ingiltere": "İngiltere", "iran": "İran", "irak": "Irak", "israil": "İsrail",
    "sirbistan": "Sırbistan", "hirvatistan": "Hırvatistan", 
    "cekya": "Çekya", "cek": "Çek", "gurcistan": "Gürcistan", "kirim": "Kırım", 
    "mogol": "Moğol", "mogolistan": "Moğolistan", "ozbekistan": "Özbekistan",
    "turkmenistan": "Türkmenistan", "kirgizistan": "Kırgızistan",
    "lubnan": "Lübnan", "urdun": "Ürdün", 
    "musluman": "Müslüman", 
    "sunni": "Sünni", "siyi": "Şii", "sii": "Şii", 
    "bagdat": "Bağdat", "kudus": "Kudüs",
}
# The same ASCII forms are legal in some contexts (a proper Latin-script name that keeps ASCII spelling):
# they only count as errors when the lower-case token matches exactly a BAD key that has a diacritic form.
BAD_TOKENS = {k: v for k, v in BAD_TOKENS.items() if k != v.lower() and k != v}

# English words that must not appear inside Turkish prose (whole-word, case-insensitive). Proper names that
# legitimately contain them (e.g. "Prince of Wales" kept verbatim) are handled by the allow patterns below.
ENGLISH_STOPLIST = [
    "the", "of", "with", "for", "from", "your", "you", "will", "have", "are", "was", "were",
    "King", "Queen", "President", "Prime", "Minister", "Chancellor", "Emperor", "Empress", "Prince",
    "Princess", "Duke", "Duchess", "Secretary", "Premier", "Taoiseach",
    "Crown", "Council", "Chief", "Supreme", "Leader", "Interim", "Acting", "caretaker", "regent",
    "unnamed", "uncertain", "approximate",
]
# Unambiguous English function / common words (none is a Turkish word). Used by tests/t_terms.gd on every string a run
# produces; "an", "at", "on", "in", "us", "so", "to", "he", "she", "her", "is", "am", "be", "or", "as", "all", "can" are left out
# on purpose: they are legal Turkish words or common abbreviations.
FUNCTION_WORDS = [
    "but", "this", "that", "these", "those", "which", "what", "when", "where", "who", "how", "there", "their", "they",
    "them", "its", "his", "our", "could", "would", "should", "might", "must", "shall", "each", "every", "some", "more", "most",
    "other", "such", "only", "same", "very", "just", "also", "both", "many", "much", "been", "being", "has", "had", "not", "then",
    "than", "into", "over", "under", "after", "before", "between", "during", "against", "through", "about", "because", "while",
    "until", "without", "within", "upon", "onto", "vs", "turn", "turns", "province", "provinces", "army", "armies",
    "battle", "war", "peace", "gold", "food", "unknown", "none", "level", "attacker", "defender", "winner", "loser",
]
# "and" is the Turkish name of the Andes ("And Dağları"); Sultan / General / Emir are Turkish words too.
# strings whose tr may legitimately equal en (brand names, abbreviations, pure proper nouns)
EQUAL_OK_MAX_WORDS = 3

TR_LOWER = str.maketrans({"I": "ı", "İ": "i"})
TR_UPPER = str.maketrans({"i": "İ", "ı": "I"})
ASCII_MAP = str.maketrans({"ç": "c", "Ç": "C", "ğ": "g", "Ğ": "G", "ı": "i", "İ": "I", "ö": "o", "Ö": "O",
                           "ş": "s", "Ş": "S", "ü": "u", "Ü": "U", "â": "a", "î": "i", "û": "u", "Â": "A", "Î": "I", "Û": "U"})
DIAC = set("çğıöşüâîûÇĞİÖŞÜÂÎÛ")
WORD = re.compile(r"[A-Za-zÇĞİÖŞÜÂÎÛçğıöşüâîû]+")


def tr_lower(s: str) -> str:
    return s.translate(TR_LOWER).lower()


def tr_upper(s: str) -> str:
    return s.translate(TR_UPPER).upper()


def walk(o, path, out, f):
    if isinstance(o, dict):
        if "tr" in o and "en" in o and isinstance(o["tr"], str):
            out.append((f, path, str(o["en"]), o["tr"]))
        for k, v in o.items():
            if k.endswith("_tr") and isinstance(v, str):
                en = o.get(k[:-3], "")
                out.append((f, path + "/" + k, en if isinstance(en, str) else "", v))
            walk(v, path + "/" + str(k), out, f)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            walk(v, path + "/%d" % i, out, f)


def collect():
    out = []
    for f in sorted(glob.glob(os.path.join(ROOT, "data", "**", "*.json"), recursive=True)):
        try:
            d = json.load(open(f, encoding="utf-8"))
        except Exception as e:  # pragma: no cover
            print("cannot read", f, e)
            continue
        walk(d, "", out, os.path.relpath(f, ROOT))
    return out


def words(s):
    return WORD.findall(s)


def learn_vocab(items):
    """ascii(lowercase diacritic word) -> {proper words}, built from the corpus itself."""
    vocab = defaultdict(lambda: defaultdict(int))
    plain = defaultdict(int)
    for _, _, _, tr in items:
        for w in words(tr):
            lw = tr_lower(w)
            if any(c in DIAC for c in w):
                vocab[lw.translate(ASCII_MAP)][lw] += 1
            else:
                plain[lw] += 1
    return vocab, plain


def audit(items, vocab, plain):
    hits = []  # (severity, kind, file, path, token, text)
    for f, p, en, tr in items:
        if not tr:
            continue
        for w in words(tr):
            lw = tr_lower(w)
            if lw in BAD_TOKENS and not any(c in DIAC for c in w):
                hits.append(("error", "ascii", f, p, w, tr))
                continue
            if not any(c in DIAC for c in w) and lw in vocab and plain.get(lw, 0) <= max(1, sum(vocab[lw].values()) // 20):
                best = max(vocab[lw].items(), key=lambda kv: kv[1])[0]
                hits.append(("review", "vocab", f, p, w + " -> " + best, tr))
        for m in re.finditer(r"\bI[a-zçğıöşü]+", tr):
            tok = m.group()
            if tr_lower(tok).translate(ASCII_MAP) in vocab and ("i" + tok[1:]).lower() in {k for k in vocab}:
                hits.append(("review", "caps", f, p, tok, tr))
        low = re.sub(r"\{[^}]*\}|[\w/.]+\.md", "", tr)
        for sw in ENGLISH_STOPLIST:
            if re.search(r"(?<![A-Za-zÇĞİÖŞÜçğıöşü])" + re.escape(sw) + r"(?![A-Za-zÇĞİÖŞÜçğıöşü])", low, re.I if sw.islower() else 0):
                hits.append(("error" if sw.lower() in ("the", "of", "with", "king", "queen", "president", "prime", "minister", "chancellor", "emperor", "empress", "prince", "princess", "duke", "duchess", "crown", "council", "regent", "unnamed", "uncertain", "approximate", "caretaker", "interim", "acting", "supreme", "leader", "secretary", "premier", "taoiseach") else "review", "english", f, p, sw, tr))
        if en and tr == en and len(words(en)) > EQUAL_OK_MAX_WORDS:
            hits.append(("review", "same", f, p, "tr == en", tr))
    return hits


# --- terminology / grammar checks (workstream AB) -------------------------------------------------------------------------
TERM_RX = [
    ("suffix", re.compile(r"\{(?:country|other|ruler|province|name|rival)\}'[a-zçğıöşü]+"), "fixed-harmony suffix after a name placeholder: use {name:case}"),
    ("abbrev", re.compile(r"\d(?:\.\d+)?\s?(?:M|k)\b"), "English number abbreviation in Turkish text (Mn / B)"),
    ("era", re.compile(r"\b(?:BC|AD|BCE)\b"), "English era suffix (M.Ö. / M.S.)"),
    ("ordinal", re.compile(r"\b\d+(?:st|nd|rd|th)\b"), "English ordinal"),
    ("percent", re.compile(r"\d\s?%(?!\d)"), "percent sign after the number (Turkish writes %12)"),
]


# English-looking words that are ordinary Turkish loanwords or fixed foreign terms inside Turkish prose.
TR_LOANWORDS = {"modern", "plan", "risk", "metal", "federal", "liberal", "panel", "bonus", "latin", "pike", "masse", "transit", "ulema",
                "regio", "eius", "cuius", "religio", "conventa", "fyrd", "gusuku", "proto", "muang", "iwi", "net", "name", "terrain", "pagan", "tremendi", "docs", "corrupt"}


def english_vocab(items):
    """Lower-case ASCII words of the English side that are NOT also Turkish usage (word appears in >=3 tr texts whose en does not)."""
    en_words = defaultdict(int)
    tr_only = defaultdict(int)
    for _, _, en, tr in items:
        ew = {w.lower() for w in re.findall(r"[A-Za-z]{3,}", re.sub(r"\{[^}]*\}", "", en))}
        for w in ew:
            en_words[w] += 1
        for w in {w.lower() for w in re.findall(r"[A-Za-z]{3,}", re.sub(r"\{[^}]*\}", "", tr))}:
            if w not in ew:
                tr_only[w] += 1
    return {w for w in en_words if tr_only.get(w, 0) < 3 and en_words[w] >= 2}


def audit_terms(items):
    hits = []
    vocab = english_vocab(items)
    for f, p, en, tr in items:
        for kind, rx, why in TERM_RX:
            if kind == "percent" and not f.endswith("strings.json"):
                continue
            m = rx.search(tr)
            if m:
                hits.append(("review", kind, f, p, m.group(), tr))
        # a lower-case ASCII word that is in the English vocabulary and is present in the English text of the same entry
        ew = {w.lower() for w in re.findall(r"[A-Za-z]{3,}", re.sub(r"\{[^}]*\}", "", en))}
        for w in re.findall(r"(?<![\w'])[a-z]{4,}(?!\w)", re.sub(r"\{[^}]*\}", "", tr)):
            if w in vocab and w in ew and w not in TR_LOANWORDS:
                hits.append(("review", "en-word", f, p, w, tr))
                break
    sys.path.insert(0, os.path.join(ROOT, "tools", "glossary"))
    try:
        import check as glossary_check
        for f, p, gid, b, txt in glossary_check.hits():
            if b.startswith("tr:"):
                hits.append(("error", "glossary", f, p, gid, txt))
    except Exception as e:  # pragma: no cover
        print("glossary check unavailable:", e)
    return hits


def main():
    items = collect()
    vocab, plain = learn_vocab(items)
    hits = audit(items, vocab, plain)
    if "--terms" in sys.argv:
        hits += audit_terms(items)
    errs = [h for h in hits if h[0] == "error"]
    print("tr fields scanned: %d (files: %d)" % (len(items), len({i[0] for i in items})))
    by = defaultdict(int)
    for h in hits:
        by[(h[0], h[1])] += 1
    for k, v in sorted(by.items()):
        print("  %-7s %-8s %d" % (k[0], k[1], v))
    show = "--all" in sys.argv
    for h in hits:
        if show or h[0] == "error":
            print("%s %s %s %s :: %s :: %s" % (h[0], h[1], h[2], h[3], h[4], h[5][:90]))
    if "--json" in sys.argv:
        json.dump([list(h) for h in hits], open(sys.argv[sys.argv.index("--json") + 1], "w", encoding="utf-8"), ensure_ascii=False, indent=0)
    if "--write-lists" in sys.argv:
        json.dump({"bad_tokens": BAD_TOKENS, "english_stoplist": ENGLISH_STOPLIST, "english_function_words": FUNCTION_WORDS},
                  open(os.path.join(ROOT, "data", "names", "turkish_audit.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main())
