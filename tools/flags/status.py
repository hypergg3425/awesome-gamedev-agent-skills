"""Provenance status of every flag (WS-Y audit).

documented    a flag/banner/ensign actually used by the polity (modern national flags, Dannebrog, Union Jack, Cross of
              Burgundy, Banner of St Mark, Stars and Stripes ...), drawn from its public specification.
heraldic      a banner built from the polity's attested coat of arms / dynastic blazon (medieval and early-modern states
              mostly had no national flag; the arms on a banner is the best-attested form).
conventional  the usual modern depiction on Wikipedia / Wikimedia Commons / Flags of the World, which is NOT securely
              attested as a contemporary flag of that polity (e.g. Seljuk, Mamluk, Fatimid, Abbasid colour banners).
generated     placeholder emblem banner (field division + charge picked from a culture pool or a themed emblem, in the
              country map colour); nothing is known. Never claimed as historical.
"""
STATUSES = ("documented", "heraldic", "conventional", "generated")

# historical-kind flags that are arms-banners (heraldic)
HERALDIC = set("""anj_ancient ara_pales arm_cilicia bav_lozenges boh_lion bos_lilies bra_eagle bra_empire bri_ermine brunswick_lions bur_ducal
cas_castle cas_leon cro_chequy cyp_lusignan den_lions eng_quartered_modern eng_royal3 fla_lion flo_lily fr_ancient fr_modern gal_lion hab_monarchy
hre_eagle1 hre_eagle2 hun_anjou hun_arpad ire_harp jer_cross jpn_ashikaga jpn_minamoto jpn_tokugawa leo_lion lit_vytis lor_alerions mek_bull mil_sforza mil_visconti
milan_cross mol_aurochs mon_chief nap_bourbon nav_chains nor_lion nrm_leopards pal_lion pap_keys pisa_cross pol_eagle pom_griffin por_afonso por_royal
pru_eagle rus_eagle sar_1789 sav_cross sax_barry sco_royal ser_nemanjic sic_trinacria sil_eagle swe_crowns swn_magnus teu_cross transylvania
wales_gwynedd welf_lion alb_skanderbeg cyp_lusignan
aqu_leopard ant_cross chm_bend hainaut_arms hes_lion ire_connacht ire_leinster ire_munster ire_ulster jpn_hojo liv_sword sax_steed fin_lion rus_tsardom tus_medici tou_cross kie_trident
che_eagle vla_leopard wal_eagle sic_hauteville""".split())
# historical-kind flags whose exact form is reconstructed / conventional
CONVENTIONAL = set("""byz_palaiologos geo_five_cross ott_crescent jpn_court fr_oriflamme alb_1914 hre_sturmfahne""".split())
# heraldic_approx-kind flags that really are attested arms: keep in HERALDIC above; everything else heraldic_approx is conventional.


def status_of(fid: str, kind: str) -> str:
    if fid.startswith(("gn_", "em_")):
        return "generated"
    if fid in CONVENTIONAL:
        return "conventional"
    if fid in HERALDIC:
        return "heraldic"
    if kind == "historical":
        return "documented"
    return "conventional"


COMMONS = "https://commons.wikimedia.org/wiki/Special:Search?search=Flag+of+"
WIKI = "https://en.wikipedia.org/wiki/"

# curated sources for the flags the audit examined individually (flag id -> (url, licence note))
SRC = {
    "seljuk_eagle": ("https://www.fotw.info/FLagS/tr_imp1.html ; https://en.wikipedia.org/wiki/Seljuk_Empire", "design only; no image copied"),
    "seljuk_rum": ("https://en.wikipedia.org/wiki/Sultanate_of_Rum ; https://dergipark.org.tr/en/pub/usad/article/299565", "design only; no image copied"),
    "mongol_tugh": ("https://en.wikipedia.org/wiki/Tug_(Mongol) ; https://en.wikipedia.org/wiki/Mongol_Empire", "design only"),
    "abbasid": (WIKI + "Black_Standard", "design only"),
    "ayyubid": (WIKI + "Ayyubid_dynasty", "design only"),
    "fatimid": (WIKI + "Fatimid_Caliphate", "design only"),
    "mamluk": (WIKI + "Mamluk_Sultanate_(Cairo)", "design only"),
    "ott_beylik": (WIKI + "Ottoman_Beylik", "design only"),
    "ott_crescent": (WIKI + "Flag_of_the_Ottoman_Empire", "PD (flag geometry)"),
    "byz_palaiologos": (WIKI + "Palaiologos_cross", "PD (pre-1900 heraldry)"),
    "geo_five_cross": (WIKI + "Flag_of_Georgia_(country)", "PD (heraldry)"),
    "ven_lion": (WIKI + "Flag_of_Venice", "PD"),
    "gen_cross": (WIKI + "Flag_of_Genoa", "PD"),
    "ara_pales": (WIKI + "Senyera", "PD"),
    "den_dannebrog": (WIKI + "Flag_of_Denmark", "PD"),
    "hun_arpad": (WIKI + "Árpád_stripes", "PD"),
    "teu_cross": (WIKI + "Teutonic_Order", "PD"),
    "pap_keys": (WIKI + "Flag_of_Vatican_City", "PD (geometry)"),
    "hre_sturmfahne": (WIKI + "Reichssturmfahne", "PD"),
    "alb_skanderbeg": (WIKI + "Flag_of_Albania", "PD"),
}


def source_of(fid: str, name: str, status: str):
    if fid in SRC:
        return SRC[fid]
    q = name.split("(")[0].strip().replace(" ", "+")
    if status == "generated":
        return ("none (generated placeholder)", "own work, CC0")
    if status == "documented":
        return ("search: " + COMMONS + q, "PD (simple geometry / pre-1900 design), drawn procedurally")
    return ("search: " + COMMONS + q, "PD (pre-1900 heraldry), drawn procedurally")
