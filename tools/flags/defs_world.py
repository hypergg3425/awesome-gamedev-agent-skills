import math
from kit import *
from defs_europe import UNION_1606

STAR_CRESC = [["ch", "crescent", 0.42, 0.5, 0.52, "argent"], ["ch", "star8", 0.6, 0.5, 0.2, "argent"]]


def trigram(cx, cy, dx, dy, kinds):
    """Taegukgi trigram: bars stacked along (dx,dy) (pointing to the flag centre), each bar perpendicular to it."""
    ops = []
    ang = math.degrees(math.atan2(dy, dx * 1.0)) + 90
    for i, k in enumerate(kinds):
        off = (i - 1) * 0.1
        bx, by = cx + dx * off / 1.5 * 1.0, cy + dy * off
        if k:
            ops.append(["poly", "sable", rot_rect(bx, by, 0.3, 0.055, ang, 1.5)])
        else:
            for s in (-1, 1):
                ux, uy = -math.sin(math.radians(ang)) * -1, math.cos(math.radians(ang))
                ox, oy = math.cos(math.radians(ang)) * s * 0.085, math.sin(math.radians(ang)) * s * 0.085
                ops.append(["poly", "sable", rot_rect(bx + ox / 1.5, by + oy, 0.125, 0.055, ang, 1.5)])
    return ops


def taegukgi():
    ops = [["f", "argent"], ["taeguk", "gules", "azure", 0.5, 0.5, 0.25, -34]]
    d = 1 / math.hypot(1.5, 1)
    corners = {(0.17, 0.21): (1.5 * d, d, (1, 1, 1)), (0.83, 0.21): (-1.5 * d, d, (0, 1, 0)), (0.17, 0.79): (1.5 * d, -d, (1, 0, 1)), (0.83, 0.79): (-1.5 * d, -d, (0, 0, 0))}
    for (cx, cy), (dx, dy, kinds) in corners.items():
        ops += trigram(cx, cy, dx, dy, kinds)
    return ops


def usa(n_stripes, canton):
    return [["h"] + alt("gules", "argent", n_stripes), canton]


LS = [["ch", "sun16", 0.5, 0.5, 0.42, "yellow"], ["ch", "leopard", 0.5, 0.53, 0.26, "brown", "yellow"]]

# ------------- Islamic world
F("abbasid", "heraldic_approx", "Abbasid black banner", [["f", "sable"], ["border", "argent", 0.04], ["ch", "bow_arrow", 0.5, 0.5, 0.55, "argent", "argent"]], "Black banner (rayat al-sawda): the colour is firmly attested for the Abbasids. The bow-and-arrow badge is a conventional emblem (Turkic soldiery of the caliphate) added to avoid a blank field; plain black with inscriptions is the attested form.", "medium")
F("fatimid", "heraldic_approx", "Fatimid white banner", [["f", "argent"], ["border", "#2d7a4a", 0.05], ["ch", "star8", 0.5, 0.5, 0.5, "#2d7a4a"], ["ring", "#2d7a4a", 0.5, 0.5, 0.36, 0.025]], "White was the Fatimid dynastic colour (attested), green their Ismaili accent; banners bore inscriptions that are not reproduced. The eight-pointed star is a conventional filler.", "low")
F("ayyubid", "heraldic_approx", "Ayyubid yellow with eagle", [["f", "yellow"], ["border", "#8f1d2c", 0.04], ["ch", "eagle", 0.5, 0.5, 0.62, "sable", "yellow"]], "Yellow was the Ayyubid banner colour (attested). The eagle is the conventional 'Eagle of Saladin' (an emblem on Cairo Citadel and Egyptian state arms, later in date); inscriptions omitted.", "medium")
F("mamluk", "heraldic_approx", "Mamluk yellow with lion of Baybars", [["f", "yellow"], ["border", "#8f1d2c", 0.04], ["ch", "lion", 0.5, 0.52, 0.6, "#8f1d2c", "yellow"]], "Yellow was the Mamluk sultanal banner (attested). The passant-style lion is Baybars' attested monumental blazon (Cairo, Lydda bridge) used as a conventional flag emblem.", "medium")
F("ott_beylik", "heraldic_approx", "Early Ottoman banner", [["f", "gules"], ["border", "or", 0.045], ["ch", "bow_arrow", 0.5, 0.5, 0.58, "or", "or"]], "Red banner with the Oghuz bow-and-arrow: the Ottoman beylik's early standard is unattested; bow-and-arrow reflects the Oghuz/Kayi tradition (conventional).", "low")
F("ott_crescent", "historical", "Ottoman crescent flag", [["f", "gules"]] + STAR_CRESC, "Red flag with white crescent and star; the form fixed in 1844 and traceable in earlier Ottoman use.", "medium")
F("egy_khedive", "historical", "Khedivial Egypt", [["f", "gules"]] + sum([[["ch", "crescent", x - 0.03, y, 0.24, "argent"], ["ch", "star5", x + 0.045, y, 0.09, "argent"]] for x, y in ((0.2, 0.3), (0.2, 0.7), (0.4, 0.5))], []), "Red with three white crescents each with a star (Khedivate, 1867-1914).", "high")
F("barbary_crescent", "heraldic_approx", "Ottoman-regency red and crescent", [["f", "gules"], ["ch", "crescent", 0.5, 0.5, 0.5, "argent"]], "Red flag with a white crescent: the Ottoman provincial regencies of Algiers/Tunis/Tripoli flew variants of Ottoman colours.", "low")
F("qajar_ls", "historical", "Persia (Lion and Sun tricolour)", [["h", "green", "argent", "gules"]] + LS, "Green-white-red with the Lion and Sun: Qajar Persia's national flag.", "high")
F("qajar_early", "heraldic_approx", "Early Qajar Lion and Sun", [["f", "argent"], ["border", "green", 0.07]] + LS, "White field with green border and Lion and Sun: approximation of early Qajar/Zand standards.", "medium")
F("safavid", "heraldic_approx", "Safavid Lion and Sun", [["f", "argent"], ["border", "gules", 0.07]] + LS, "Lion and Sun, the Safavid state emblem, on a sober field; actual standards varied.", "low")
F("timurid_rings", "heraldic_approx", "Timurid three rings", [["f", "gules"], ["ring", "or", 0.5, 0.3, 0.13, 0.04], ["ring", "or", 0.37, 0.6, 0.13, 0.04], ["ring", "or", 0.63, 0.6, 0.13, 0.04]], "Three rings (Timur's tamgha) on red; field colour uncertain.", "medium")
F("granada_nasrid", "historical", "Nasrid banner of Granada", [["f", "gules"], ["bend", "or", 0.4], ["bend", "argent", 0.28]], "Red banner with a white diagonal band edged gold (the motto on the band is not rendered): Nasrid Emirate of Granada.", "medium")
F("morocco_alaouite", "heraldic_approx", "Alaouite red with Seal of Solomon", [["f", "gules"], ["ch", "star5", 0.5, 0.5, 0.52, "#00743c"]], "Red banner of the Alaouite sultans (attested to 1915); the green five-pointed star was added officially in 1915 and is used here as the identifying emblem for earlier dates too (conventional).", "medium")
F("morocco_white", "heraldic_approx", "Marinid/Wattasid banner", [["f", "argent"], ["border", "#8f1d2c", 0.04], ["ch", "star6", 0.5, 0.5, 0.55, "#8f1d2c"]], "White: the colour attributed to Marinid and Wattasid banners (low confidence); the six-pointed Seal of Solomon is a conventional device of Maghrebi dynasties.", "low")
F("oman_red", "heraldic_approx", "Oman (red, crossed khanjars)", [["f", "gules"], ["border", "argent", 0.035], ["ch", "sword", 0.5, 0.5, 0.62, "argent", "argent", 52], ["ch", "sword", 0.5, 0.5, 0.62, "argent", "argent", -52]], "Plain red is the attested flag of Oman and Muscat. The crossed daggers/swords are the national emblem of the later Sultanate, projected back as a conventional device.", "medium")
F("zanzibar_red", "heraldic_approx", "Zanzibar (red, clove palm)", [["f", "gules"], ["border", "argent", 0.035], ["ch", "palm", 0.5, 0.5, 0.58, "argent", "argent"]], "Plain red is the attested flag of the Sultanate of Zanzibar (from 1856); the palm is a conventional filler (Zanzibar's clove/coconut economy).", "medium")
F("kuwait_red", "heraldic_approx", "Kuwait (red, dhow)", [["f", "gules"], ["border", "argent", 0.035], ["ch", "ship", 0.5, 0.5, 0.52, "argent", "argent"]], "Red flag of the Sheikhdom of Kuwait (attested; Arabic inscription omitted); the dhow is a conventional emblem of its maritime economy.", "medium")
F("yemen_zaydi", "heraldic_approx", "Zaydi Imamate", [["f", "gules"], ["ch", "zulfiqar", 0.5, 0.5, 0.72, "argent"]], "Red with the Zulfiqar sword: after the Mutawakkilite standard, applied to the Zaydi Imamate.", "low")
F("rasulid", "heraldic_approx", "Rasulid rosette", [["f", "gules"], ["ch", "rose", 0.5, 0.5, 0.52, "or", "gules"]], "The Rasulid rosette (their emblem) in gold on red.", "low")
F("afghan_black", "heraldic_approx", "Afghanistan (black, emblem)", [["f", "sable"], ["ring", "argent", 0.5, 0.5, 0.3, 0.03], ["ch", "crescent_up", 0.5, 0.56, 0.34, "argent"]], "Plain black flag of the Barakzai amirs (Abdur Rahman, 1880-1901, attested); the white ring-and-crescent stands in for the arms (mosque) added from 1901.", "medium")
F("mughal", "heraldic_approx", "Mughal Lion and Sun", [["f", "yellow"], ["ch", "sun16", 0.5, 0.5, 0.5, "gules"], ["ch", "leopard", 0.5, 0.53, 0.26, "brown", "yellow"]], "Lion-and-sun (shams-o-sher) on yellow, a standard associated with the Mughals; not securely attested.", "low")
# ------------- East Asia
F("qing_dragon_tri", "historical", "Qing Yellow Dragon flag", [["f", "yellow"], ["ch", "dragon", 0.4, 0.5, 0.6, "azure", "gules"], ["circ", "gules", 0.09, 0.3, 0.06]], "Yellow triangular flag with a blue dragon chasing the red pearl (1862-1890s).", "high", shape="pennant")
F("qing_dragon", "historical", "Qing Yellow Dragon banner", [["f", "yellow"], ["ch", "dragon", 0.52, 0.5, 0.7, "azure", "gules"], ["circ", "gules", 0.1, 0.3, 0.06]], "Yellow banner with a blue dragon, the Qing imperial colour scheme (rectangular form).", "medium")
F("qing_yellow", "heraldic_approx", "Qing Eight-Banner yellow", [["f", "yellow"], ["border", "gules", 0.06]], "Yellow Banner with red border: the Bordered Yellow Banner of the Manchu Eight Banners.", "medium")
F("ming_sunmoon", "heraldic_approx", "Ming sun and moon", [["f", "gules"], ["circ", "or", 0.34, 0.5, 0.2], ["ch", "crescent", 0.7, 0.5, 0.42, "silver"]], "Red field with sun and moon (the two parts of the character Ming): Ming banner approximation.", "low")
F("song_red", "heraldic_approx", "Song red with dragon", [["f", "gules"], ["border", "or", 0.04], ["ch", "dragon", 0.5, 0.5, 0.66, "or", "or"]], "Red: the Song dynasty's dynastic (fire-virtue) colour; the gold dragon is the conventional imperial emblem (no attested single Song flag).", "low")
F("jpn_hinomaru", "historical", "Hinomaru", [["f", "argent"], ["circ", "crimson", 0.5, 0.5, 0.3]], "Red disc on white: Japan's merchant flag (1870) and national flag.", "high")
F("jpn_tokugawa", "historical", "Tokugawa aoi mon", [["f", "navy"], ["ch", "aoi", 0.5, 0.5, 0.7, "argent", "navy"]], "Three hollyhock leaves (Tokugawa aoi) as a banner; the shogunate's actual banners varied.", "medium")
F("jpn_court", "historical", "Imperial brocade banner", [["f", "crimson"], ["circ", "or", 0.32, 0.38, 0.13], ["circ", "silver", 0.68, 0.38, 0.13]], "Red banner with gold sun and silver moon (nishiki no mihata) of the imperial court.", "medium")
F("jpn_minamoto", "historical", "Genji white with court chrysanthemum", [["f", "argent"], ["border", "#8f1d2c", 0.04], ["ch", "kiku", 0.5, 0.5, 0.48, "or", "#8f1d2c"]], "Plain white is the attested Minamoto (Genji) banner colour; the red border and chrysanthemum (imperial court seal) are conventional decoration for the shared Kamakura/Kyoto entry.", "medium")
F("jpn_ashikaga", "historical", "Ashikaga futatsu-hikiryō", [["f", "argent"], ["ring", "sable", 0.5, 0.5, 0.3, 0.05], ["rect", "sable", 0.35, 0.4, 0.65, 0.46], ["rect", "sable", 0.35, 0.54, 0.65, 0.6]], "Ring with two bars: the Ashikaga clan mon (futatsu-hikiryō) on white.", "medium")
F("jpn_hojo", "heraldic_approx", "Hōjō uroko", [["f", "argent"], ["poly", "sable", [0.5, 0.2, 0.43, 0.46, 0.57, 0.46]], ["poly", "sable", [0.41, 0.54, 0.34, 0.8, 0.48, 0.8]], ["poly", "sable", [0.59, 0.54, 0.52, 0.8, 0.66, 0.8]]], "Three scales (mitsu-uroko), the Hōjō mon, on white.", "medium")
F("kor_taegukgi", "historical", "Taegukgi", taegukgi(), "Korean Empire flag with taeguk and four trigrams (1882/1897).", "high")
F("kor_taeguk", "heraldic_approx", "Joseon taeguk", [["f", "argent"], ["taeguk", "gules", "azure", 0.5, 0.5, 0.28, -34]], "Taeguk disc on white: the emblem of Joseon (the pre-1882 royal banner is not securely known).", "low")
# ------------- South & Southeast Asia
F("siam_elephant", "historical", "Siam (white elephant)", [["f", "gules"], ["ch", "elephant", 0.5, 0.5, 0.6, "argent"]], "White elephant on red (1855-1917).", "high")
F("siam_chakra", "historical", "Rattanakosin (chakra)", [["f", "gules"], ["ch", "wheel8", 0.5, 0.5, 0.55, "argent"]], "White chakra on red: early Chakri flag.", "medium")
F("siam_red", "heraldic_approx", "Ayutthaya red with chakra", [["f", "gules"], ["ch", "wheel8", 0.5, 0.5, 0.56, "argent", "gules"]], "Plain red: Ayutthaya's standard (medium confidence); the white chakra is the later Siamese royal badge, used as a conventional emblem.", "medium")
F("viet_yellow", "historical", "Nguyen yellow (Long Tinh)", [["f", "yellow"], ["fess", "gules", 0.28, 0.34], ["fess", "gules", 0.46, 0.52], ["fess", "gules", 0.64, 0.7]], "Yellow with three red stripes: the Nguyen imperial flag (Co Long Tinh) of the 19th c.; the plain yellow of earlier Nguyen lords is attested, the stripes are the later form.", "medium")
F("viet_tayson", "heraldic_approx", "Tay Son red", [["f", "gules"], ["border", "or", 0.04], ["ch", "sun16", 0.5, 0.5, 0.42, "or", "gules"]], "Plain red: the Tay Son banner; the gold border and sun are conventional.", "medium")
F("nepal_double", "historical", "Nepal double pennant", [["f", "crimson"], ["border", "azure", 0.035], ["ch", "crescent_up", 0.2, 0.24, 0.2, "argent"], ["ch", "sun16", 0.2, 0.72, 0.22, "argent"]], "Crimson double pennant with moon and sun, blue-bordered (Gorkha/Rana Nepal).", "medium", ar=0.82, shape="nepal")
F("maratha", "historical", "Bhagwa Jhenda", [["f", "saffron"], ["border", "gules", 0.07], ["ch", "sword", 0.3, 0.5, 0.52, "argent", "argent", 90]], "Saffron pennant of the Maratha Confederacy (bhagwa jhenda, attested); the Bhavani sword is a conventional addition, the red edge decoration.", "high", shape="pennant")
F("sikh_khanda", "historical", "Sikh Empire (Nishan Sahib)", [["f", "saffron"], ["ch", "khanda", 0.28, 0.5, 0.42, "azure"]], "Saffron pennant with the khanda (Sikh Empire/Misls).", "medium", shape="pennant")
F("mewar_sun", "historical", "Mewar (sun)", [["f", "saffron"], ["ch", "sun16", 0.5, 0.5, 0.58, "or"]], "Sun on saffron: the Sisodia/Mewar banner.", "medium")
F("kotte_lion", "historical", "Sinhala lion", [["f", "maroon"], ["ch", "lion", 0.5, 0.5, 0.74, "or", "maroon"]], "Gold lion on maroon (sword omitted): the Sinhalese kings' lion flag.", "medium")
# ------------- Africa / Americas / misc
F("eth_tricolor", "historical", "Ethiopian tricolour", [["h", "green", "yellow", "gules"]], "Green-yellow-red pennant/flag of Menelik's Ethiopia (1897; the Lion of Judah is omitted).", "high")
F("eth_solomonic", "heraldic_approx", "Solomonic Ethiopia (processional cross)", [["f", "gules"], ["ch", "cross_potent", 0.5, 0.5, 0.74, "or"]], "Gold cross on red: sober approximation of Solomonic imperial banners, which are not securely documented.", "low")
F("liberia", "historical", "Liberia", [["h"] + alt("gules", "argent", 11), ["region", 0, 0, 0.33, 0.4545, [["f", "azure"], ["ch", "star5", 0.5, 0.5, 0.6, "argent"]]]], "Eleven red-white stripes with a blue canton and star (1847).", "high")
F("congo_free", "historical", "Congo Free State", [["f", "azure"], ["ch", "star5", 0.5, 0.5, 0.45, "or"]], "Gold star on blue (1885-1908).", "high")
F("transvaal", "historical", "Vierkleur (Transvaal)", [["h", "gules", "argent", "azure"], ["rect", "green", 0, 0, 0.2, 1]], "Red-white-blue with green hoist stripe (South African Republic).", "high")
F("merina", "heraldic_approx", "Merina Madagascar", [["h", "argent", "gules"]], "White over red: Merina Kingdom flag (details varied).", "medium")
F("usa_1777", "historical", "Stars and Stripes (13 stars)", usa(13, us_canton(13, True)), "Thirteen stripes, thirteen stars in a ring (1777-95).", "high")
F("usa_1795", "historical", "Stars and Stripes (15 stars)", usa(15, us_canton(15, False, 0.4, 0.5333)), "Fifteen stars and stripes (1795-1818).", "high")
F("usa_1867", "historical", "Stars and Stripes (37 stars)", usa(13, us_canton(37)), "Thirty-seven stars (1867-77).", "high")
F("usa_1896", "historical", "Stars and Stripes (45 stars)", usa(13, us_canton(45)), "Forty-five stars (1896-1908).", "high")
F("can_ensign", "historical", "Canadian Red Ensign", [["f", "gules"], ["region", 0, 0, 0.5, 0.5, UNION_1606], ["ch", "shield", 0.76, 0.55, 0.4, "argent", "gules"]], "Red ensign with Union canton and a shield badge in the fly (Dominion of Canada, 1870s-).", "medium")
F("mex_tricolor", "historical", "Mexico", [["v", "green", "argent", "gules"], ["ch", "eagle", 0.5, 0.5, 0.34, "brown", "or"]], "Green-white-red with the eagle (Republic, 1823-1916).", "high")
F("gtm_1871", "historical", "Guatemala (1871)", [["v", "sky", "argent", "sky"]], "Blue-white-blue (liberal reform, 1871).", "high")
F("hnd", "historical", "Honduras", [["h", "azure", "argent", "azure"]] + [["ch", "star5", x, y, 0.1, "azure"] for x, y in ((0.5, 0.5), (0.41, 0.43), (0.59, 0.43), (0.41, 0.57), (0.59, 0.57))], "Blue-white-blue with five stars (Federal Republic of Central America heritage).", "medium")
F("slv", "historical", "El Salvador", [["h", "azure", "argent", "azure"]], "Blue-white-blue (1865-1912; the arms are omitted).", "medium")
F("nic", "historical", "Nicaragua", [["h", "azure", "argent", "azure"]], "Blue-white-blue (federal heritage).", "medium")
F("cri", "historical", "Costa Rica", [["h", "azure", "argent", "gules:2", "argent", "azure"]], "Blue-white-red-white-blue (1848).", "high")
F("hti", "historical", "Haiti", [["h", "azure", "gules"]], "Blue over red (1859-).", "high")
F("hti_empire", "historical", "Haiti (1804)", [["v", "sable", "gules"]], "Black and red vertical bicolour of Dessalines' Haiti (1804).", "high")
F("dom", "historical", "Dominican Republic", [["f", "azure"], ["region", 0.5, 0, 1, 0.5, [["f", "gules"]]], ["region", 0, 0.5, 0.5, 1, [["f", "gules"]]], ["+", "argent", 0.2]], "White cross with blue and red quarters (1844).", "high")
F("bra_empire", "historical", "Empire of Brazil", [["f", "green"], ["poly", "yellow", [0.5, 0.08, 0.9, 0.5, 0.5, 0.92, 0.1, 0.5]], ["circ", "azure", 0.5, 0.5, 0.17]], "Yellow lozenge on green with a central arms (reduced to a disc).", "high")
F("bra_1889", "historical", "United States of Brazil", [["f", "green"], ["poly", "yellow", [0.5, 0.08, 0.9, 0.5, 0.5, 0.92, 0.1, 0.5]], ["circ", "azure", 0.5, 0.5, 0.25]], "Yellow lozenge and blue globe on green (the 1889-90 design; band and motto omitted).", "medium")
F("arg", "historical", "Argentina", [["h", "sky", "argent", "sky"], ["ch", "sun16", 0.5, 0.5, 0.26, "or"]], "Sky blue-white-sky blue with the Sun of May.", "high")
F("chl", "historical", "Chile", [["h", "argent", "gules"], ["region", 0, 0, 0.33, 0.5, [["f", "azure"], ["ch", "star5", 0.5, 0.5, 0.55, "argent"]]]], "White-red with a blue star canton (1817).", "high")
F("uru", "historical", "Uruguay", [["h"] + alt("argent", "azure", 9), ["region", 0, 0, 0.33, 0.5556, [["f", "argent"], ["ch", "sun16", 0.5, 0.5, 0.62, "or"]]]], "Nine stripes with the Sun of May canton (1830).", "high")
F("par", "historical", "Paraguay", [["h", "gules", "argent", "azure"]], "Red-white-blue horizontal tricolour (seal omitted).", "high")
F("bol", "historical", "Bolivia", [["h", "gules", "yellow", "green"]], "Red-yellow-green (1851).", "high")
F("per", "historical", "Peru", [["v", "gules", "argent", "gules"]], "Red-white-red vertical (1825).", "high")
F("col_tricolor", "historical", "Colombia/Ecuador tricolour", [["h", "yellow:2", "azure", "gules"]], "Yellow-blue-red (Gran Colombia heritage).", "high")
F("ven", "historical", "Venezuela", [["h", "yellow", "azure", "gules"]] + [["ch", "star5", round(0.3 + 0.4 * k / 6, 3), round(0.5 - 0.07 * math.sin(math.pi * k / 6), 3), 0.07, "argent"] for k in range(7)], "Yellow-blue-red with an arc of seven stars on the blue band (1836-1905 style).", "medium")
