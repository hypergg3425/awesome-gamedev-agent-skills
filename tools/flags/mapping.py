"""Maps (scenario, tag, name) -> flag id. First matching rule wins. Scenario codes: first 3 letters of the scenario id."""
import re

MED, THI, HUN, FAL, EAR, WES, AGE, AUS, IND, WOR = "med", "thi", "hun", "fal", "ear", "wes", "age", "aus", "ind", "wor"
ALL = None
RULES = []


def R(tag, fid, scens=ALL, rx=None):
    RULES.append((tag, rx, scens, fid))


def match(scen, tag, name):
    for t, rx, scens, fid in RULES:
        if t != tag:
            continue
        if scens is not None and scen[:3] not in scens:
            continue
        if rx is not None and not re.search(rx, name):
            continue
        return fid
    return None


# ---- France & British Isles
R("FRA", "fr_oriflamme", (MED,)); R("FRA", "fr_ancient", (THI, HUN)); R("FRA", "fr_modern", (FAL, EAR, WES, AGE))
R("FRA", "fr_tricolor", (AUS, IND, WOR))
R("ENG", "eng_wessex", (MED,)); R("ENG", "eng_royal3", (THI,)); R("ENG", "eng_royal3", (HUN,)); R("ENG", "eng_quartered_modern", (FAL, EAR))
R("ENG", "eng_stgeorge", (WES,))
R("GBR", "uk_union_1606", (AGE,)); R("GBR", "uk_union_1801", (AUS, IND, WOR))
R("SCO", "sco_royal"); R("WAL", "wales_gwynedd", None, r"Welsh")
R("IRL", "ire_harp"); R("IRC", "ire_green_harp"); R("GAE", "ire_harp"); R("IRE", "ire_harp")
R("MUN", "ire_munster"); R("LEI", "ire_leinster"); R("CON", "ire_connacht"); R("ULA", "ire_ulster"); R("ULS", "ire_ulster")
R("NRM", "nrm_leopards"); R("BRI", "bri_ermine"); R("AQU", "aqu_leopard"); R("TOU", "tou_cross", None, r"Toulouse")
R("CHM", "chm_bend", None, r"Champagne"); R("FLA", "fla_lion"); R("ANJ", "anj_ancient"); R("LOR", "lor_alerions")
R("BUR", "bur_ducal", None, r"Burgundy")
# ---- Iberia
R("CAS", "cas_leon", (MED,)); R("CAS", "cas_castle", (THI, HUN, FAL)); R("LEO", "leo_lion"); R("NAV", "nav_chains")
R("ARA", "ara_pales"); R("CAT", "ara_pales"); R("NAP", "ara_pales", (EAR, FAL)); R("NAP", "fr_ancient", (HUN,)); R("NAP", "nap_bourbon", (AGE, AUS))
R("SIC", "sic_trinacria", (HUN,)); R("SIC", "sic_hauteville", (THI,)); R("NIT", "sic_hauteville")
R("SPA", "esp_burgundy", (EAR, WES)); R("SPA", "esp_1785", (AGE, AUS, IND, WOR))
R("POR", "por_afonso", (THI,)); R("POR", "por_royal", (HUN, FAL, EAR)); R("POR", "por_braganza", (WES, AGE, AUS)); R("POR", "por_1830", (IND, WOR))
R("GRA", "granada_nasrid"); R("MAR", "morocco_alaouite", (AGE, AUS, IND, WOR)); R("MAR", "morocco_white", None, r"Marinid|Wattasid"); R("MRN", "morocco_white")
# ---- HRE, Germany, Central Europe
R("HRE", "hre_sturmfahne", (MED,)); R("HRE", "hre_eagle1", (THI, HUN)); R("HRE", "hre_eagle2", (FAL,)); R("HAB", "hab_monarchy")
R("AUS", "aus_bindenschild", None, r"Duchy of Austria|Habsburg Austria"); R("AUT", "hab_monarchy"); R("AUH", "auh_blackyellow")
R("BOH", "boh_lion"); R("HUN", "hun_arpad", (MED, THI, FAL, EAR)); R("HUN", "hun_anjou", (HUN,))
R("POL", "pol_eagle"); R("GPL", "pol_eagle"); R("KRA", "pol_eagle"); R("LIT", "lit_vytis")
R("MOS", "mos_george"); R("RUS", "rus_eagle", (AGE, AUS)); R("RUS", "rus_1858", (IND, WOR)); R("RUS", "rus_tsardom", (WES,))
R("VLA", "vla_leopard"); R("GAL", "gal_lion"); R("GAV", "gal_lion"); R("KIE", "kie_trident"); R("CHE", "che_eagle"); R("CHR", "che_eagle")
R("TEU", "teu_cross"); R("LIV", "liv_sword", (EAR,)); R("PRU", "pru_eagle"); R("BRA", "bra_eagle", (EAR, THI, WES), r"Brandenburg"); R("BRA", "bra_empire", (IND,)); R("BRA", "bra_1889", (WOR,))
R("GER", "ger_1867"); R("BAV", "bav_lozenges"); R("ELR", "pal_lion"); R("PAL", "pal_lion", (EAR,))
R("SAX", "sax_barry", (AGE, EAR, AUS, WES)); R("SAX", "sax_steed", (MED,)); R("HES", "hes_lion"); R("WUR", "wur_blackred")
R("WEL", "welf_lion"); R("BSW", "brunswick_lions"); R("HAN", "brunswick_lions", (AGE,)); R("HAN", "hanse", (HUN,))
R("MEK", "mek_bull"); R("POM", "pom_griffin"); R("SIL", "sil_eagle")
R("SWI", "swi_old", (AGE, EAR, WES)); R("SWI", "swi_square", (AUS, IND, WOR))
# ---- Italy
R("VEN", "ven_lion"); R("GEN", "gen_cross"); R("PIS", "pisa_cross"); R("FLO", "flo_lily"); R("LOM", "milan_cross")
R("MIL", "mil_visconti", (HUN,)); R("MIL", "mil_sforza", (FAL,)); R("SAV", "sav_cross"); R("SAR", "sar_1789"); R("MON", "mon_chief")
R("ITA", "ita_napoleon", (AUS,)); R("ITA", "ita_savoy", (IND, WOR)); R("PAP", "pap_keys"); R("TUS", "tus_medici", (WES,))
# ---- Scandinavia / Baltic
R("SWE", "swe_crowns", (MED, THI, FAL, EAR)); R("SWE", "swe_cross", (WES, AGE, AUS)); R("SWN", "swn_magnus", (HUN,)); R("SWN", "swe_cross", (IND, WOR))
R("DEN", "den_lions", (MED, THI)); R("DEN", "den_dannebrog"); R("NOR", "nor_lion"); R("HAN", "hanse")
# ---- Balkans, Byzantium, Caucasus, Crusader states
R("BYZ", "byz_komnenian", (MED, THI)); R("BYZ", "byz_palaiologos", (HUN, FAL)); R("TRE", "trebizond"); R("GEO", "geo_five_cross"); R("ARM", "arm_cilicia")
R("JER", "jer_cross"); R("ANT", "ant_cross"); R("CYP", "cyp_lusignan", (HUN, FAL)); R("SRB", "ser_nemanjic", (THI, HUN, FAL)); R("SRB", "ser_cross", (AUS,)); R("SRB", "ser_tricolor", (IND, WOR))
R("MNE", "mne_tricolor"); R("ALB", "alb_skanderbeg"); R("BOS", "bos_lilies"); R("CRO", "cro_chequy"); R("WAL", "wal_eagle"); R("MOL", "mol_aurochs")
R("ROU", "rou_tricolor"); R("BUL", "bul_1879", (WOR,), r"Principality"); R("GRE", "gre_1863"); R("BEL", "bel_tricolor"); R("ALBL", "anj_ancient")
R("NLD", "nld_staten", (WES, AGE, AUS, IND, WOR)); R("NLD", "esp_burgundy", (EAR,)); R("HET", "zap_cossack"); R("EIC", "eic")
# ---- Islamic world
R("ABB", "abbasid"); R("FAT", "fatimid"); R("AYY", "ayyubid"); R("MAM", "mamluk"); R("OTT", "ott_beylik", (HUN,)); R("OTT", "ott_crescent")
R("EGY", "egy_khedive", (IND, WOR)); R("EGY", "ott_crescent"); R("ALG", "barbary_crescent"); R("TUN", "barbary_crescent"); R("TRP", "barbary_crescent")
R("QAJ", "qajar_ls", (IND, WOR)); R("QAJ", "qajar_early", (AGE, AUS)); R("ZND", "qajar_early"); R("SAF", "safavid", None, r"Safavid")
R("TIM", "timurid_rings"); R("TSM", "timurid_rings"); R("OMA", "oman_red"); R("OMN", "oman_red"); R("ZAN", "zanzibar_red"); R("KWT", "kuwait_red")
R("YEM", "yemen_zaydi", None, r"Zaydi"); R("RAS", "rasulid"); R("AFG", "afghan_black"); R("MUG", "mughal")
# ---- Asia
R("QNG", "qing_dragon_tri", (IND, WOR)); R("QNG", "qing_dragon", (AGE, AUS)); R("QNG", "qing_yellow", (WES,))
R("CHN", "ming_sunmoon"); R("MNG", "ming_sunmoon"); R("SMG", "ming_sunmoon"); R("SNG", "song_red")
R("JPN", "jpn_hinomaru", (IND, WOR)); R("JPN", "jpn_tokugawa", (AGE, AUS)); R("TKG", "jpn_tokugawa"); R("HEI", "jpn_court"); R("SCT", "jpn_court"); R("MIN", "jpn_minamoto")
R("ASH", "jpn_ashikaga"); R("ASK", "jpn_ashikaga"); R("HOJ", "jpn_hojo"); R("KOR", "kor_taegukgi", (WOR,)); R("KOR", "kor_taeguk", (AGE, AUS, EAR, FAL, IND, WES))
R("SIA", "siam_elephant", (IND, WOR)); R("SIA", "siam_chakra", (AGE, AUS)); R("AYU", "siam_red"); R("DAI", "viet_tayson", (AGE,), r"Tây Sơn"); R("DAI", "viet_yellow")
R("NGU", "viet_yellow"); R("NPL", "nepal_double", None, r"Gorkha|Kingdom of Nepal"); R("MRT", "maratha"); R("SKH", "sikh_khanda"); R("RAJ", "mewar_sun"); R("MWR", "mewar_sun")
R("KTT", "kotte_lion")
# ---- Africa & Americas
R("ETH", "eth_tricolor", (IND, WOR)); R("ETH", "eth_solomonic"); R("LIB", "liberia"); R("CFS", "congo_free"); R("BOR", "transvaal", (IND, WOR), r"Transvaal|Boer"); R("MER", "merina"); R("MAD", "merina", None, r"Merina")
R("USA", "usa_1777", (AGE,)); R("USA", "usa_1795", (AUS,)); R("USA", "usa_1867", (IND,)); R("USA", "usa_1896", (WOR,)); R("CAN", "can_ensign")
R("MEX", "mex_tricolor"); R("GTM", "gtm_1871"); R("HND", "hnd"); R("SLV", "slv"); R("NIC", "nic"); R("CRI", "cri", None, r"Costa Rica"); R("HTI", "hti_empire", (AUS,)); R("HTI", "hti"); R("DOM", "dom")
R("ARG", "arg", None, r"Argentine"); R("CHL", "chl", None, r"Republic of Chile"); R("URU", "uru"); R("PAR", "par"); R("BOL", "bol"); R("PER", "per"); R("ECU", "col_tricolor"); R("COL", "col_tricolor"); R("VNZ", "ven")
R("SDG", "fr_modern")
# ---- conventional named designs (tools/flags/defs_emblems.py)
R("YUA", "mongol_tugh"); R("SEL", "seljuk_eagle"); R("ROM", "seljuk_rum"); R("ALM", "almohad", None, r"Almohad"); R("ALM", "almoravid", None, r"Almoravid"); R("BGH", "almoravid")
R("SRW", "sarawak_brooke"); R("MJP", "majapahit"); R("TRA", "transylvania"); R("HAI", "hainaut_arms"); R("KNG", "kongo_cross")
R("PMR", "pom_griffin"); R("OBO", "mek_bull"); R("KAB", "timurid_rings")
STEPPE = {"YUA", "GOH", "CHG", "GHD", "OIR", "MGL", "KHA", "DZU", "KZK", "KAZ", "KZH", "UZB", "MGH", "SBR", "KZN", "CRI"}
