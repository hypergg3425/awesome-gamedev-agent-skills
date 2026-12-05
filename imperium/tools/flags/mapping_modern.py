"""Flag ids for the modern_world (2026) and july_crisis_1914 scenarios."""
from kit import FLAGS

MOD_OVR = {
    "GBR": "uk_union_1801", "FRA": "fr_tricolor", "NLD": "nld_staten", "BEL": "bel_tricolor", "CHE": "swi_square", "AUT": "aus_bindenschild",
    "GRC": "gre_1863", "ALB": "alb_skanderbeg", "SWE": "swe_cross", "DNK": "den_dannebrog", "ROU": "rou_tricolor", "BGR": "bul_1879",
    "NPL": "nepal_double", "JPN": "jpn_hinomaru", "KOR": "kor_taegukgi", "MEX": "mex_tricolor", "HND": "hnd", "SLV": "slv", "NIC": "nic",
    "CRI": "cri", "DOM": "dom", "LBR": "liberia", "NCL": "fr_tricolor", "PRT": "prt", "USA": "usa_2026", "HTI": "hti_2026", "VEN": "ven_2026",
    "BRA": "bra_2026", "HOR": "lby", "MLT": "mlt", "MEL": "mel_group", "BGD": "bgd", "ZAF": "zaf", "URY": "ury", "PRY": "pry", "BWA": "bwa",
}
JUL_OVR = {
    "GBR": "uk_1914", "FRA": "fr_tricolor", "RUS": "rus_1914", "ITA": "ita_savoy", "OTT": "ott_crescent", "QAJ": "qajar_ls", "AFG": "afghan_black",
    "NPL": "nepal_double", "BTN": "btn", "MNG": "mng", "CHN": "chn_1912", "JPN": "jpn_hinomaru", "SIA": "siam_elephant", "IND": "red_ensign_star",
    "CAN": "can_ensign", "ESP": "esp_1785", "POR": "prt", "BEL": "bel_tricolor", "NLD": "nld_staten", "CHE": "swi_square", "DNK": "den_dannebrog",
    "NOR": "nor", "SWE": "swe_cross", "GRE": "greek_cross", "MNE": "mne_tricolor", "ROU": "rou_tricolor", "USA": "usa_1912", "MEX": "mex_1914",
    "GTM": "gtm_1871", "HND": "hnd_1914", "SLV": "slv", "NIC": "nic", "CRI": "cri", "PAN": "pan", "CUB": "cub", "HTI": "hti", "DOM": "dom",
    "COL": "col", "VEN": "ven", "ECU": "ecu", "PER": "per", "BRA": "bra_1889", "BOL": "bol", "PRY": "pry", "URY": "ury", "ARG": "arg", "CHL": "chl",
    "ETH": "eth_tricolor", "LBR": "liberia", "GER": "ger_1867", "AUH": "auh_blackyellow", "FIN": "fin_lion", "SNS": "senussi", "HEJ": "hejaz_1914",
    "NEJ": "nejd_1914", "YEM": "yemen_zaydi", "OMN": "oman_red", "EGY": "egy_khedive", "TIB": "tibet_1914", "SRW": "sarawak", "NFL": "nfl_ensign",
    "AUS": "aus", "NZL": "nzl", "ZAF": "zaf_1914", "MAR": "morocco_alaouite", "TUN": "barbary_crescent", "LUX": "lux_1914", "SRB": "ser_tricolor",
    "ALB": "alb_1914", "BUL": "bul_1914", "CON": "mex_1914",
}


def match(scen, tag):
    if scen.startswith("mod"):
        fid = MOD_OVR.get(tag, tag.lower())
        return fid if fid in FLAGS else None
    if scen.startswith("jul"):
        return JUL_OVR.get(tag)
    return None
