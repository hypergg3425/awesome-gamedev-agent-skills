#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""One-off glossary normalisation of Turkish texts in data/**/*.json (raw text replace: formatting and key order stay
untouched). Safe to re-run (idempotent). The banned-synonym test (tests/t_terms.gd) keeps them from coming back."""
import glob, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
R = [
    (r"Hükümet", "Hükûmet"), (r"hükümet", "hükûmet"),
    (r"İşgücü", "İnsan gücü"), (r"işgücü", "insan gücü"),
    (r"Yiyecek", "Gıda"), (r"yiyecek", "gıda"),
    (r"Veliahtı halka", "Varisi halka"), (r"Veliaht devlet", "Varis devlet"), (r"Veliaht savaşı", "Varis savaşı"),
    (r"Veliaht diplomasi", "Varis diplomasi"), (r"veliahtları", "varisleri"),
    (r"Onu tabi dük yap", "Onu vasal dük yap"), (r"sadık bir tabi devlet", "sadık bir vasal devlet"),
    (r"Tabiniz olurlar", "Vasalınız olurlar"), (r"Haraç ve tabiiyet", "Haraç ve vasallık"),
    (r"Danimarka tabisi", "Danimarka vasalı"), (r"İsmâilî tâbii olarak", "İsmâilî vasalı olarak"),
    (r"bağımlı devletlerini", "vasal devletlerini"),
    (r"masrafları kıs", "giderleri kıs"), (r"bakım masrafı", "bakım gideri"), (r"hazine masrafı", "hazine gideri"),
    (r"masraf yok", "gider yok"),
    (r"iaşe olarak", "ikmal olarak"), (r"iaşe baskınları", "ikmal baskınları"), (r"İaşe Teşkilatı", "İkmal Teşkilatı"),
    (r"Dolu Kasa", "Dolu Hazine"), (r"Cumhuriyetinin Kasası", "Cumhuriyetinin Hazinesi"),
    (r"toprak tahkimatlar", "toprak kaleler"),
    (r"ajanlarını", "casuslarını"), (r"ajanlarının", "casuslarının"), (r"Ajanlar", "Casuslar"), (r"ajanlar", "casuslar"),
    (r"ajanına", "casusuna"), (r"Haşhaşî ajanı", "Haşhaşî suikastçısı"), (r"çifte ajana", "çifte casusa"), (r"ajan devşirir", "casus devşirir"),
]

def main() -> int:
    n = 0
    for f in glob.glob(os.path.join(ROOT, "data", "**", "*.json"), recursive=True):
        if os.path.basename(f) in ("strings.json", "glossary.json", "person_tr.json", "terms_tr.json"):
            continue
        t = open(f, encoding="utf-8").read()
        o = t
        for a, b in R:
            t = t.replace(a, b)
        if t != o:
            open(f, "w", encoding="utf-8").write(t)
            n += 1
            print("fixed", os.path.relpath(f, ROOT))
    print(n, "files changed")
    return 0

if __name__ == "__main__":
    sys.exit(main())
