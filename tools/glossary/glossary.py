#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Single source of truth for IMPERIUM game terminology (EN + TR). Writes data/glossary.json and docs/GLOSSARY.md.

Each entry: (id, en, tr, banned_en, banned_tr, note)
  en / tr        the ONE term used everywhere (nominative singular, as in a menu label)
  banned_en/tr   lower-case regex fragments (whole word; \\p{L}* allows Turkish inflection) that must not be used for this
                 concept in user-visible text (checked by tests/t_terms.gd and tools/glossary/check.py)
  note           reference convention (EU4/EU5 = Europa Universalis IV/V, CK3, CIV6 = Civilization VI, TW = Total War,
                 AoE = Age of Empires) and usage hints
Turkish references: official TR localisations of EU4 / CK3 / CIV6 / Total War where they exist; terms are not copied
verbatim from any proprietary file, they are the established Turkish genre vocabulary.
Run: python3 tools/glossary/glossary.py"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

G = [
    # --- state & rule -------------------------------------------------------------------------------------------
    ("ruler", "Ruler", "Hükümdar", ["monarchs?"], [], "EU4 Monarch -> TR Hükümdar; republics/modern use the title (Başbakan, Cumhurbaşkanı)"),
    ("heir", "Heir", "Varis", [], ["veliaht(?! prens)\\p{L}*"], "CK3 Heir -> Varis"),
    ("dynasty", "Dynasty", "Hanedan", [], ["sülale\\p{L}*"], "CK3 Dynasty -> Hanedan"),
    ("regent", "Regent", "Naip", [], [], "regency = Naiplik"),
    ("country", "Nation", "Devlet", [], [], "UI uses Nation/Devlet; EN prose may say country; \"ülke\" only for geography"),
    ("province", "Province", "Eyalet", [], [], "EU4 Province -> TR Eyalet; a map unit. Region/Bölge is only a group of provinces"),
    ("region", "Region", "Bölge", [], [], "group of provinces (scenario region)"),
    ("capital", "Capital", "Başkent", [], ["merkez şehir"], ""),
    ("government", "Government", "Hükûmet", [], ["hükümet\\p{L}*"], "TDK spelling with circumflex-less 'û' (hükûmet)"),
    ("overlord", "Overlord", "Egemen", ["suzerains?", "lieges?"], ["üst devlet\\p{L}*"], "EU4 Overlord -> TR Egemen; never 'Hükümdar' (that is Ruler)"),
    ("vassal", "Vassal", "Vasal", ["client states?"], ["tâbi\\p{L}*", "tabi", "tabisi", "tabiniz", "tabiiyet", "vassal\\p{L}*", "bağımlı devlet\\p{L}*"], "EU4/CK3 Vassal -> Vasal; vassalage = Vasallık"),
    ("personal_union", "Personal union", "Kişisel birlik", [], ["şahsi birlik"], "EU4 Personal Union -> Kişisel Birlik"),
    ("legitimacy", "Legitimacy", "Meşruiyet", [], ["yasallık"], "CK3/EU4 Legitimacy -> Meşruiyet"),
    ("stability", "Stability", "İstikrar", [], [], "EU4 Stability -> İstikrar"),
    ("prestige", "Prestige", "Prestij", ["renown"], [], "EU4/CK3 Prestige -> Prestij. 'Reputation' (diplomatic) = İtibar is a different concept"),
    ("reputation", "Reputation", "İtibar", [], [], "diplomatic standing; distinct from Prestige"),
    ("corruption", "Corruption", "Yolsuzluk", [], [], ""),
    ("coup", "Coup", "Darbe", [], [], ""),
    ("faction", "Faction", "Hizip", [], [], "CK3 Faction -> Hizip"),
    ("revolt", "Revolt", "İsyan", [], [], "EU4 Rebels -> İsyancılar; Revolt -> İsyan"),
    ("rebels", "Rebels", "İsyancılar", ["insurgents"], ["asiler"], ""),
    ("civil_war", "Civil war", "İç savaş", [], [], ""),
    ("independence", "Independence", "Bağımsızlık", [], [], ""),
    # --- diplomacy & war ----------------------------------------------------------------------------------------
    ("alliance", "Alliance", "İttifak", [], [], "EU4 Alliance -> İttifak"),
    ("ally", "Ally", "Müttefik", [], [], ""),
    ("casus_belli", "Casus belli", "Savaş gerekçesi", ["war pretexts?", "war goals?"], ["casus belli", "savaş nedeni", "savaş sebebi"], "EU4 Casus Belli -> TR Savaş gerekçesi"),
    ("declare_war", "Declare war", "Savaş ilan et", [], [], ""),
    ("war_score", "War score", "Savaş skoru", [], ["savaş puanı"], "EU4 War Score -> Savaş skoru"),
    ("war_exhaustion", "War exhaustion", "Savaş yorgunluğu", ["war weariness"], ["savaş bıkkınlığı"], "EU4 War Exhaustion -> Savaş yorgunluğu"),
    ("truce", "Truce", "Ateşkes", ["ceasefires?", "armistices?"], [], "EU4 Truce -> Ateşkes"),
    ("peace_treaty", "Peace treaty", "Barış anlaşması", ["peace agreements?", "peace deals?"], ["barış antlaşma\\p{L}*", "barış andlaşma\\p{L}*"], "TDK now lists both anlaşma and antlaşma; the game uses 'anlaşma'"),
    ("treaty", "Treaty", "Anlaşma", [], ["andlaşma\\p{L}*"], ""),
    ("white_peace", "White peace", "Beraberlik barışı", [], ["beyaz barış"], "EU4 White Peace -> Beraberlik barışı"),
    ("annex", "Annex", "İlhak et", ["absorb\\p{L}*"], [], "EU4 Annex -> İlhak et"),
    ("occupy", "Occupy", "İşgal et", [], [], "province occupation = İşgal"),
    ("tribute", "Tribute", "Haraç", [], [], "vassal tribute = Vasal haracı"),
    ("embargo", "Embargo", "Ambargo", [], [], ""),
    ("marriage", "Royal marriage", "Saray evliliği", [], ["kraliyet evliliği"], ""),
    ("spy", "Spy", "Casus", ["agents?"], ["ajan\\p{L}*"], "CK3 Spymaster -> Casus başı; EU4 Spy Network -> Casus ağı. Never 'agent/ajan'"),
    ("spy_network", "Spy network", "Casus ağı", [], [], ""),
    ("intelligence", "Intelligence", "İstihbarat", [], [], ""),
    # --- military -----------------------------------------------------------------------------------------------
    ("army", "Army", "Ordu", [], [], ""),
    ("navy", "Navy", "Donanma", [], [], "a single stack of ships is a Fleet / Filo"),
    ("fleet", "Fleet", "Filo", [], [], ""),
    ("regiment", "Regiment", "Alay", [], [], "EU4 Regiment -> Alay; a unit type is a Birim (unit)"),
    ("unit", "Unit", "Birlik", [], [], "generic unit; Alay is the recruited regiment"),
    ("general", "General", "General", [], [], "EU4 General -> General. Battle report line 'Commander' = Komutan is a role label"),
    ("admiral", "Admiral", "Amiral", [], [], ""),
    ("commander", "Commander", "Komutan", [], ["kumandan", "serdar"], "role label for either a general or admiral"),
    ("battle", "Battle", "Muharebe", [], ["savaş meydanı"], "a single fight = Muharebe; a conflict = Savaş"),
    ("war", "War", "Savaş", [], [], ""),
    ("siege", "Siege", "Kuşatma", [], ["muhasara\\p{L}*"], "EU4 Siege -> Kuşatma"),
    ("blockade", "Blockade", "Abluka", [], [], ""),
    ("attrition", "Attrition", "Yıpranma", [], ["aşınma\\p{L}*"], "EU4 Attrition -> Yıpranma"),
    ("morale", "Morale", "Moral", [], ["maneviyat\\p{L}*"], "EU4 Morale -> Moral"),
    ("supply", "Supply", "İkmal", ["provisions"], ["iaşe\\p{L}*"], "EU4 Supply Limit -> İkmal sınırı"),
    ("supply_limit", "Supply limit", "İkmal sınırı", [], [], ""),
    ("manpower", "Manpower", "İnsan gücü", ["recruits"], ["işgücü\\p{L}*", "insan kaynağı\\p{L}*", "insangücü\\p{L}*"], "EU4 Manpower -> İnsan gücü"),
    ("fort", "Fort", "Kale", ["fortifications?"], ["tahkimat\\p{L}*", "istihkam\\p{L}*"], "EU4 Fort level -> Kale seviyesi"),
    ("fort_level", "Fort level", "Kale seviyesi", [], [], ""),
    ("flanking", "Flanking", "Kanat hareketi", [], ["yan kuşatma"], "Total War Flanking -> Kanat hareketi"),
    ("discipline", "Discipline", "Disiplin", [], [], ""),
    ("veteran", "Veteran", "Kıdemli", [], [], ""),
    ("campaign_military", "Campaign", "Sefer", [], [], "a military campaign; the game mode is Senaryo modu"),
    ("campaign_game", "Scenario mode", "Senaryo modu", [], ["kampanya\\p{L}*"], "the single-player game mode: EN UI says Scenario / New game; TR never 'Kampanya' (workstream Q decision)"),
    ("garrison", "Garrison", "Garnizon", [], ["muhafız birliği"], ""),
    ("upkeep", "Upkeep", "Bakım gideri", ["maintenance"], ["masraf\\p{L}*"], "unit/building maintenance cost; 'Expenses' = Gider"),
    ("mercenary", "Mercenary", "Paralı asker", [], ["kiralık asker"], ""),
    ("retreat", "Retreat", "Geri çekilme", [], ["ricat"], ""),
    ("terrain", "Terrain", "Arazi", [], [], ""),
    # --- economy ------------------------------------------------------------------------------------------------
    ("treasury", "Treasury", "Hazine", [], ["kasa(?:sı|sını|sında|nın|sına|yı)?"], ""),
    ("gold", "Gold", "Altın", ["ducats"], [], "currency of the game"),
    ("income", "Income", "Gelir", [], [], ""),
    ("expenses", "Expenses", "Gider", [], [], ""),
    ("tax", "Tax", "Vergi", [], [], ""),
    ("inflation", "Inflation", "Enflasyon", [], [], ""),
    ("trade", "Trade", "Ticaret", [], [], ""),
    ("trade_hub", "Trade hub", "Ticaret merkezi", ["trade node"], ["ticaret düğümü"], ""),
    ("building", "Building", "Bina", [], [], "buildings are Bina (established in all panels); construction = İnşaat"),
    ("construction", "Construction", "İnşaat", [], [], ""),
    ("infrastructure", "Infrastructure", "Altyapı", [], ["alt yapı"], ""),
    ("population", "Population", "Nüfus", [], [], ""),
    ("food", "Food", "Gıda", [], ["yiyecek\\p{L}*"], "resource"),
    ("famine", "Famine", "Kıtlık", [], [], ""),
    ("technology", "Technology", "Teknoloji", [], [], "research = Araştırma"),
    ("research", "Research", "Araştırma", [], [], ""),
    ("doctrine", "Doctrine", "Doktrin", [], [], ""),
    ("reform", "Reform", "Reform", [], [], ""),
    ("luxury", "Luxury goods", "Lüks mallar", [], [], ""),
    ("culture", "Culture", "Kültür", [], [], ""),
    ("religion", "Religion", "Din", [], [], "denomination = Mezhep"),
    # --- UI / meta ----------------------------------------------------------------------------------------------
    ("turn", "Turn", "Tur", [], [], "1 turn = 1 season; ordinal '1. tur'"),
    ("objective", "Objective", "Hedef", [], ["görev "], ""),
    ("event", "Event", "Olay", [], [], ""),
    ("scenario", "Scenario", "Senaryo", [], [], ""),
    ("tutorial", "Tutorial", "Öğretici", [], ["eğitim modu"], "CIV6 Tutorial -> Öğretici"),
    ("advisor", "Advisor", "Danışman", [], ["müşavir"], ""),
    ("chronicle", "Chronicle", "Vakayinâme", [], [], "history log"),
]

DEMON_NOTE = "Demonyms for war names live in data/names/terms_tr.json (tools/names/terms_ab.py)."


# EN bans apply to UI strings (strings.json) only: event/scenario narrative may use natural English prose.
# These ids also restrict their TR bans to strings.json (the tech line "Fortification / Tahkimat" is a tech-tree name).
UI_ONLY_TR = {"fort", "campaign_game"}


def build() -> dict:
    out = []
    for gid, en, tr, ben, btr, note in G:
        out.append({"id": gid, "en": en, "tr": tr, "banned_en": ben, "banned_tr": btr, "note": note,
                    "tr_ui_only": gid in UI_ONLY_TR})
    return {"version": 1, "terms": out}


def md(data: dict) -> str:
    lines = ["# IMPERIUM terminology glossary (EN / TR)", "",
             "Generated by `tools/glossary/glossary.py` from the single source of truth; do not edit by hand.",
             "Rule: one term per concept, used in every panel, event, tutorial and tooltip. `tests/t_terms.gd` fails when a",
             "banned synonym appears in a user-visible string. Conventions follow Europa Universalis IV/V, Crusader Kings III,",
             "Civilization VI, Total War and Age of Empires (English) and the established Turkish genre vocabulary",
             "(official TR localisations of those games where they exist).", "",
             "| Concept | English | Türkçe | Banned EN | Banned TR | Note |", "|---|---|---|---|---|---|"]
    for t in data["terms"]:
        lines.append("| %s | %s | %s | %s | %s | %s |" % (t["id"], t["en"], t["tr"], ", ".join(t["banned_en"]), ", ".join(t["banned_tr"]), t["note"]))
    lines += ["", "## Turkish writing conventions", "",
              "- Case suffixes on inserted names use `Loc.tr_suffix` / `{name:dat}` placeholders (vowel harmony, d/t, apostrophe):"
              " `Fransa'nın`, `Yunanistan'a`, `İstanbul'da`, `Paris'ten`.",
              "- Numbers: `1.234` (thousands dot) and decimal comma in Turkish; `1,234` / `1.5` in English. Abbreviations: `1,19 Mn` (milyon),"
              " `12,3 B` (bin) in Turkish; `1.19M`, `12.3k` in English.",
              "- Percent: `%12` in Turkish (sign first), `12%` in English.",
              "- Dates: `Temmuz 1187`; before the common era `44 M.Ö.` / `44 BC`.",
              "- Ordinals: `1. tur`; regnal numbers `II. Mehmed`.",
              "- Epithets precede the name in Turkish: `Murad the Stern` -> `Sert Murad`; `Louis of Hungary` -> `Louis (Macaristan)`.",
              "- War names: `{a}–{b} War` / `{a}–{b} Savaşı` built from demonyms: `Greek–Turkish War` / `Yunan–Türk Savaşı`.", "",
              DEMON_NOTE, ""]
    return "\n".join(lines)


def main() -> None:
    data = build()
    json.dump(data, open(os.path.join(ROOT, "data", "glossary.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    open(os.path.join(ROOT, "docs", "GLOSSARY.md"), "w", encoding="utf-8").write(md(data))
    print("glossary terms", len(data["terms"]))


if __name__ == "__main__":
    main()
