"""Flags of modern (2026) states and of 1914 polities. National flags are drawn from their official constructions;
state emblems/arms are simplified or replaced by a reduced charge, inscriptions are never rendered."""
import math
from kit import *
from defs_europe import UNION_1606, UNION_1801
import defs_world  # noqa  (registers older flags first)

AR = 1.5


def cp(cx, cy, r, a0=0, a1=360, ar=AR, n=24):
    """Polygon (flat u,v list) of a circle sector in flag coordinates (cx, cy fractions; r in H units)."""
    pts = []
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n)
        pts += [round((cx * ar + r * math.cos(a)) / ar, 4), round(cy + r * math.sin(a), 4)]
    return pts


def st(x, y, h, c="argent", n=5):
    return ["ch", "star%d" % n, x, y, h, c]


def stars_row(xs, y, h, c="argent"):
    return [st(x, y, h, c) for x in xs]


def tri(c, *p):
    return ["poly", c, list(p)]


def H(*c):
    return [["h", *c]]


def V(*c):
    return [["v", *c]]


def M(fid, name, ops, note, kind="historical", conf="high", ar=1.5, shape="rect"):
    if fid in FLAGS:
        return
    F(fid, kind, name, ops, note, conf, ar, shape)


SIMPL = " National emblem/arms simplified or omitted."
RED, WHT, BLU, GRN, YEL, BLK = "#d52b1e", "#ffffff", "#1f428f", "#169b62", "#ffd100", "#111111"

# ---- Europe
M("irl", "Ireland", V("#169b62", "#ffffff", "#ff883e"), "Green-white-orange tricolour.", ar=2.0)
M("deu", "Germany", H("sable", "#dd0000", "#ffce00"), "Black-red-gold tricolour (1949).")
M("lux", "Luxembourg", H("#ed2939", "#ffffff", "#00a1de"), "Red-white-light-blue.", ar=2.0)
M("ita", "Italy", V("#009246", "#ffffff", "#ce2b37"), "Green-white-red tricolore.")
M("esp", "Spain", H("#aa151b:1", "#f1bf00:2", "#aa151b:1"), "Red-yellow-red 1:2:1." + SIMPL, ar=1.5)
M("prt", "Portugal", V("#046a38:2", "#da291c:3") + [["circ", "#ffd100", 0.4, 0.5, 0.2], ["ch", "shield", 0.4, 0.5, 0.2, "#da291c", "#ffffff"], ["ch", "quina", 0.4, 0.5, 0.13, "azure"]], "Green-red with armillary sphere and shield (simplified).")
M("cyp", "Cyprus", [["f", "argent"], ["poly", "#d57800", cp(0.5, 0.45, 0.2, 0, 360, 1.5, 8)[:0] or [0.34, 0.46, 0.42, 0.36, 0.55, 0.36, 0.62, 0.3, 0.68, 0.4, 0.62, 0.5, 0.5, 0.54, 0.4, 0.55]], ["ch", "palm", 0.5, 0.74, 0.16, "#4e5b31"]], "White with the copper island silhouette and olive branches (simplified).")
M("mkd", "North Macedonia", [["f", "#d20000"], ["rays", "#ffe600", 0.5, 0.5, 0.0, 1.0, 16, 0], ["circ", "#ffe600", 0.5, 0.5, 0.2], ["circ", "#d20000", 0.5, 0.5, 0.15]], "Sun of Vergina: red with a yellow eight-ray sun.", ar=2.0)
M("kos", "Kosovo", [["f", "#244aa5"], ["poly", "#d0a650", [0.36, 0.5, 0.44, 0.38, 0.55, 0.36, 0.62, 0.4, 0.62, 0.5, 0.5, 0.58, 0.42, 0.58]]] + [st(0.28 + 0.11 * i, 0.22 - 0.03 * math.sin(math.pi * i / 4), 0.1) for i in range(5)], "Blue with the gold map of Kosovo and six white stars (five shown).", ar=1.4)
M("srb", "Serbia", H("#c6363c", "#0c4076", "#ffffff") + [["ch", "shield", 0.3, 0.5, 0.42, "#c6363c", "#ffd100"], ["ch", "eagle2", 0.3, 0.46, 0.24, "argent"]], "Tricolour with a reduced coat of arms.")
M("mne", "Montenegro", [["f", "#c40308"], ["border", "#d3ae3b", 0.06], ["ch", "eagle2", 0.5, 0.5, 0.6, "#d3ae3b", "#c40308"]], "Red with gold border and double-headed eagle.", ar=2.0)
M("bih", "Bosnia and Herzegovina", [["f", "#002395"], ["poly", "#fecb00", [0.26, 0.0, 0.84, 0.0, 0.84, 1.0]]] + [st(0.2 + 0.07 * i, 0.04 + 0.2 * i * 0.9 / 1.0 * 0.0 + 0.1 * i, 0.09) for i in range(1, 9)], "Blue with a yellow triangle and a line of white stars.", ar=2.0)
M("hrv", "Croatia", H("#ff0000", "#ffffff", "#171796") + [["region", 0.4, 0.28, 0.6, 0.72, [["f", "#ff0000"], ["chequy", "#ffffff", "#ff0000", 5, 5]]]], "Tricolour with the chequy shield (simplified).", ar=2.0)
M("svn", "Slovenia", H("#ffffff", "#005da4", "#ed1c24") + [["ch", "shield", 0.3, 0.3, 0.32, "#005da4", "#ffffff"]], "White-blue-red with a reduced coat of arms.")
M("hun", "Hungary", H("#ce2939", "#ffffff", "#477050"), "Red-white-green.", ar=2.0)
M("svk", "Slovakia", H("#ffffff", "#0b4ea2", "#ee1c25") + [["ch", "shield", 0.32, 0.5, 0.56, "#ee1c25", "#ffffff"], ["ch", "cross_lorraine", 0.32, 0.46, 0.3, "argent"]], "White-blue-red with the double cross shield.")
M("cze", "Czechia", H("#ffffff", "#d7141a") + [["tri", "#11457e", 0.5, 0.5]], "White-red with a blue triangle.")
M("pol", "Poland", H("#ffffff", "#dc143c"), "White over red.", ar=1.6)
M("ltu", "Lithuania", H("#fdb913", "#006a44", "#c1272d"), "Yellow-green-red.", ar=1.67)
M("lva", "Latvia", H("#9e3039:2", "#ffffff:1", "#9e3039:2"), "Carmine with a narrow white stripe.", ar=2.0)
M("est", "Estonia", H("#0072ce", "#000000", "#ffffff"), "Blue-black-white.", ar=1.57)
M("fin", "Finland", [["f", "#ffffff"], ["+", "#003580", 0.2, 0.36]], "Blue Nordic cross on white.", ar=1.64)
M("nor", "Norway", [["f", "#ba0c2f"], ["+", "#ffffff", 0.22, 0.36], ["+", "#00205b", 0.11, 0.36]], "Blue-white-red Nordic cross.", ar=1.37)
M("isl", "Iceland", [["f", "#02529c"], ["+", "#ffffff", 0.22, 0.36], ["+", "#dc1e35", 0.11, 0.36]], "Red cross fimbriated white on blue.", ar=1.39)
M("grl", "Greenland", H("#ffffff", "#d00c33") + [["poly", "#d00c33", cp(0.37, 0.5, 0.3, 180, 360)], ["poly", "#ffffff", cp(0.37, 0.5, 0.3, 0, 180)]], "White-red with an offset disc in reversed colours.")
M("blr", "Belarus", H("#c8313e:2", "#4aa657:1") + [["rect", "#ffffff", 0, 0, 0.16, 1], ["ch", "star8", 0.08, 0.2, 0.11, "#c8313e"], ["ch", "star8", 0.08, 0.5, 0.11, "#c8313e"], ["ch", "star8", 0.08, 0.8, 0.11, "#c8313e"]], "Red-green with a white hoist ornament (simplified).", ar=2.0)
M("ukr", "Ukraine", H("#0057b7", "#ffd700"), "Blue over yellow.")
M("mda", "Moldova", V("#0046ae", "#ffcc00", "#cc092f") + [["ch", "eagle", 0.5, 0.5, 0.36, "#8b5a2b", "#cc092f"]], "Blue-yellow-red with the aurochs eagle arms (simplified).", ar=2.0)
M("rus", "Russia", H("#ffffff", "#0039a6", "#d52b1e"), "White-blue-red.")
M("geo", "Georgia", [["f", "#ffffff"], ["+", "#ff0000", 0.2], ["ch", "cross_pattee", 0.25, 0.25, 0.2, "#ff0000"], ["ch", "cross_pattee", 0.75, 0.25, 0.2, "#ff0000"], ["ch", "cross_pattee", 0.25, 0.75, 0.2, "#ff0000"], ["ch", "cross_pattee", 0.75, 0.75, 0.2, "#ff0000"]], "Five-cross flag (2004).", ar=1.5)
M("arm", "Armenia", H("#d90012", "#0033a0", "#f2a800"), "Red-blue-orange.", ar=2.0)
M("aze", "Azerbaijan", H("#00b5e2", "#ef3340", "#509e2f") + [["ch", "crescent", 0.47, 0.5, 0.24, "#ffffff"], ["ch", "star8", 0.58, 0.5, 0.1, "#ffffff"]], "Blue-red-green with a crescent and eight-pointed star.", ar=2.0)
M("tur", "Türkiye", [["f", "#e30a17"], ["ch", "crescent", 0.4, 0.5, 0.5, "argent"], ["ch", "star5", 0.55, 0.5, 0.22, "argent"]], "Red with white crescent and star.")
M("kaz", "Kazakhstan", [["f", "#00afca"], ["ch", "sun16", 0.5, 0.42, 0.34, "#fec50c"], ["ch", "eagle", 0.5, 0.74, 0.18, "#fec50c"], ["rect", "#fec50c", 0.04, 0.2, 0.08, 0.8]], "Sky blue with a gold sun, soaring eagle and hoist ornament (simplified).", ar=2.0)
M("uzb", "Uzbekistan", H("#1eb53a:", "#ffffff", "#0099b5")[:0] + [["h", "#0099b5:3", "#ce1126:0.2", "#ffffff:3", "#ce1126:0.2", "#1eb53a:3"], ["ch", "crescent", 0.1, 0.1, 0.12, "#ffffff"], st(0.3, 0.1, 0.05), st(0.38, 0.1, 0.05), st(0.46, 0.1, 0.05)], "Blue-white-green with red fimbriations, crescent and stars (reduced).", ar=2.0)
M("tkm", "Turkmenistan", [["f", "#00843d"], ["rect", "#d22630", 0.1, 0, 0.22, 1], ["ch", "crescent", 0.34, 0.15, 0.22, "#ffffff"]] + [st(0.43 + 0.04 * i, 0.15, 0.06) for i in range(5)], "Green with the carpet-guls band, crescent and five stars.")
M("kgz", "Kyrgyzstan", [["f", "#e8112d"], ["ch", "sun16", 0.5, 0.5, 0.7, "#ffef00"], ["ring", "#e8112d", 0.5, 0.5, 0.17, 0.03]], "Red with a yellow sun and tunduk (simplified).", ar=1.67)
M("tjk", "Tajikistan", H("#cc0000:2", "#ffffff:3", "#006600:2") + [["ch", "crown", 0.5, 0.5, 0.2, "#f8c300"]] + [st(0.34 + 0.05 * i, 0.4, 0.045, "#f8c300") for i in range(7)], "Red-white-green with a gold crown and seven stars.", ar=2.0)
M("afg", "Afghanistan", [["f", "#ffffff"], ["border", "#1b1a19", 0.03], ["ch", "calligraphy", 0.5, 0.5, 0.62, "#1b1a19"]], "White banner of the Islamic Emirate with the black shahada; the calligraphy here is decorative strokes standing for the inscription, not readable text.", kind="historical", conf="medium", ar=1.5)
M("pak", "Pakistan", [["f", "#01411c"], ["rect", "#ffffff", 0, 0, 0.25, 1], ["ch", "crescent", 0.62, 0.5, 0.5, "#ffffff"], ["ch", "star5", 0.69, 0.4, 0.2, "#ffffff"]], "Green with white hoist band, crescent and star.")
M("ind", "India", H("#ff9933", "#ffffff", "#138808") + [["ch", "wheel24", 0.5, 0.5, 0.28, "#000080"]], "Saffron-white-green with the Ashoka Chakra.")
M("btn", "Bhutan", [["f", "#ff8000"], ["poly", "#ffd520", [0, 0, 1, 0, 0, 1]], ["ch", "dragon", 0.5, 0.5, 0.7, "#ffffff", "#ffffff"]], "Yellow and orange diagonal with the white Druk (simplified dragon).")
M("bgd", "Bangladesh", [["f", "#006a4e"], ["circ", "#f42a41", 0.45, 0.5, 0.3]], "Green with a red disc.", ar=1.67)
M("lka", "Sri Lanka", [["f", "#ffbe29"], ["frame", "#ffbe29", 0.0, 0.03], ["rect", "#00534e", 0.04, 0.06, 0.16, 0.94], ["rect", "#eb7400", 0.16, 0.06, 0.28, 0.94], ["rect", "#8d153a", 0.28, 0.06, 0.96, 0.94], ["ch", "lion", 0.62, 0.5, 0.6, "#ffbe29", "#8d153a"]], "Lion flag with green and orange stripes (simplified).", ar=2.0)
M("mdv", "Maldives", [["f", "#d21034"], ["rect", "#007e3a", 0.2, 0.2, 0.8, 0.8], ["ch", "crescent", 0.52, 0.5, 0.3, "#ffffff"]], "Red with a green panel and white crescent.", ar=1.5)
M("chn", "China", [["f", "#de2910"], ["ch", "star5", 0.17, 0.25, 0.27, "#ffde00"], ["ch", "star5", 0.34, 0.1, 0.09, "#ffde00"], ["ch", "star5", 0.4, 0.2, 0.09, "#ffde00"], ["ch", "star5", 0.4, 0.35, 0.09, "#ffde00"], ["ch", "star5", 0.34, 0.45, 0.09, "#ffde00"]], "Red with a large star and four small stars.")
M("twn", "Taiwan", [["f", "#fe0000"], ["region", 0, 0, 0.5, 0.5, [["f", "#000095"], ["rays", "#ffffff", 0.5, 0.5, 0.22, 0.46, 12, 0], ["circ", "#ffffff", 0.5, 0.5, 0.2], ["circ", "#000095", 0.5, 0.5, 0.15], ["circ", "#ffffff", 0.5, 0.5, 0.12]]]], "Red with a blue canton and white sun.")
M("mng", "Mongolia", V("#c4272f", "#015197", "#c4272f") + [["ch", "crescent_up", 0.17, 0.36, 0.1, "#f9cf02"], ["circ", "#f9cf02", 0.17, 0.5, 0.045], ["rect", "#f9cf02", 0.1, 0.18, 0.115, 0.82], ["rect", "#f9cf02", 0.225, 0.18, 0.24, 0.82], ["ch", "star5", 0.17, 0.2, 0.08, "#f9cf02"]], "Red-blue-red with the golden Soyombo (simplified).", ar=2.0)
M("prk", "North Korea", [["h", "#024fa2:6", "#ffffff:1", "#ed1c27:16", "#ffffff:1", "#024fa2:6"], ["circ", "#ffffff", 0.33, 0.5, 0.25], ["ch", "star5", 0.33, 0.5, 0.36, "#ed1c27"]], "Blue-white-red-white-blue with the red star in a white disc.", ar=2.0)
M("vnm", "Vietnam", [["f", "#da251d"], ["ch", "star5", 0.5, 0.5, 0.6, "#ffff00"]], "Red with a yellow star.")
M("lao", "Laos", [["h", "#ce1126:1", "#002868:2", "#ce1126:1"], ["circ", "#ffffff", 0.5, 0.5, 0.2]], "Red-blue-red with a white disc.")
M("khm", "Cambodia", [["h", "#032ea1:1", "#e00025:2", "#032ea1:1"], ["ch", "castle", 0.5, 0.5, 0.42, "#ffffff", "#e00025"]], "Blue-red-blue with Angkor Wat (simplified).")
M("tha", "Thailand", [["h", "#a51931:1", "#f4f5f8:1", "#2d2a4a:2", "#f4f5f8:1", "#a51931:1"]], "Red-white-blue-white-red.")
M("mmr", "Myanmar", H("#fecb00", "#34b233", "#ea2839") + [["ch", "star5", 0.5, 0.5, 0.66, "#ffffff"]], "Yellow-green-red with a white star.")
M("mys", "Malaysia", [["h"] + alt("#cc0001", "#ffffff", 14), ["region", 0, 0, 0.5, 0.5714, [["f", "#010066"], ["ch", "crescent", 0.45, 0.5, 0.5, "#ffcc00"], ["ch", "star14", 0.62, 0.5, 0.3, "#ffcc00"]]]], "Fourteen stripes, blue canton, crescent and 14-point star.", ar=2.0)
M("brn", "Brunei", [["f", "#f7e017"], ["bend", "#ffffff", 0.2], ["bend", "#000000", 0.1], ["ch", "crescent_up", 0.5, 0.5, 0.3, "#cf1126"], ["circ", "#cf1126", 0.5, 0.5, 0.0]], "Yellow with white and black diagonal bands and the red crest (simplified).", ar=2.0)
M("idn", "Indonesia", H("#ff0000", "#ffffff"), "Red over white.")
M("tls", "Timor-Leste", [["f", "#dc241f"], ["poly", "#ffc726", [0, 0, 0.52, 0.5, 0, 1]], ["poly", "#000000", [0, 0, 0.35, 0.5, 0, 1]], ["ch", "star5", 0.13, 0.5, 0.2, "#ffffff", "", 90]], "Red with yellow and black triangles and a white star.", ar=2.0)
M("phl", "Philippines", H("#0038a8", "#ce1126") + [["poly", "#ffffff", [0, 0, 0.5, 0.5, 0, 1]], ["ch", "sun16", 0.15, 0.5, 0.24, "#fcd116"]] + [st(0.04, 0.12, 0.1, "#fcd116"), st(0.04, 0.88, 0.1, "#fcd116"), st(0.4, 0.5, 0.1, "#fcd116")], "Blue-red with a white triangle, sun and three stars.", ar=2.0)
M("png", "Papua New Guinea", [["f", "#000000"], ["poly", "#ce1126", [0, 0, 1, 0, 1, 1]], ["ch", "star5", 0.2, 0.7, 0.1, "#ffffff"], ["ch", "star5", 0.3, 0.8, 0.08, "#ffffff"], ["ch", "star5", 0.1, 0.8, 0.08, "#ffffff"], ["ch", "eagle", 0.72, 0.3, 0.3, "#fcd116"]], "Diagonal red and black with the bird of paradise and Southern Cross (simplified).", ar=1.33)
SOUTHERN = [st(0.75, 0.82, 0.14, "#fff", 7), st(0.62, 0.45, 0.1, "#fff"), st(0.88, 0.4, 0.1), st(0.7, 0.2, 0.1), st(0.85, 0.68, 0.07)]
M("aus", "Australia", [["f", "#00008b"], ["region", 0, 0, 0.5, 0.5, UNION_1801], ["ch", "star7", 0.25, 0.75, 0.2, "#ffffff"], st(0.75, 0.2, 0.12, "#fff", 7), st(0.6, 0.45, 0.12, "#fff", 7), st(0.9, 0.4, 0.12, "#fff", 7), st(0.75, 0.82, 0.14, "#fff", 7), st(0.82, 0.58, 0.07)], "Blue ensign with Union canton, Commonwealth Star and Southern Cross.", ar=2.0)
M("nzl", "New Zealand", [["f", "#00247d"], ["region", 0, 0, 0.5, 0.5, UNION_1801]] + [st(*p, "#cc142b") for p in ((0.75, 0.2, 0.1), (0.6, 0.45, 0.1), (0.9, 0.4, 0.1), (0.75, 0.8, 0.12))], "Blue ensign with the Southern Cross in red stars.", ar=2.0)
M("fji", "Fiji", [["f", "#68bfe5"], ["region", 0, 0, 0.5, 0.5, UNION_1801], ["ch", "shield", 0.75, 0.55, 0.45, "#ffffff", "#c8102e"], ["fess", "#c8102e", 0.3, 0.5]], "Light blue ensign with Union canton and the Fijian shield (simplified).", ar=2.0)
M("slb", "Solomon Islands", [["f", "#0051ba"], ["poly", "#215b33", [0, 1, 1, 0, 1, 1]], ["bend", "#fcd116", 0.07]] + [st(0.12 + 0.07 * (i % 3), 0.15 + 0.15 * (i // 3), 0.1) for i in range(5)], "Blue and green diagonals with a yellow stripe and five stars.", ar=2.0)
M("vut", "Vanuatu", [["h", "#d21034", "#009543"], ["tri", "#000000", 0.4, 0.5], ["ch", "crescent_up", 0.12, 0.5, 0.2, "#fdce12", "", 90]], "Red-green with a black triangle and yellow device (simplified).", ar=1.9)

# ---- Middle East & North Africa
M("irn", "Iran", H("#239f40", "#ffffff", "#da0000") + [["ch", "zulfiqar", 0.5, 0.5, 0.28, "#da0000"]], "Green-white-red with the red emblem (simplified).", ar=1.75)
M("irq", "Iraq", H("#ce1126", "#ffffff", "#000000"), "Red-white-black (the green takbir inscription is not rendered).", ar=1.5)
M("syr", "Syria", H("#007a3d", "#ffffff", "#000000") + [st(0.28, 0.5, 0.2, "#ce1126"), st(0.5, 0.5, 0.2, "#ce1126"), st(0.72, 0.5, 0.2, "#ce1126")], "Green-white-black with three red stars (adopted 2024/25).")
M("lbn", "Lebanon", H("#ed1c24:1", "#ffffff:2", "#ed1c24:1") + [["ch", "palm", 0.5, 0.5, 0.45, "#00a651"]], "Red-white-red with the green cedar (simplified).")
M("isr", "Israel", H("#ffffff:5", "#0038b8:1", "#ffffff:13", "#0038b8:1", "#ffffff:5")[:0] + [["f", "#ffffff"], ["rect", "#0038b8", 0, 0.08, 1, 0.2], ["rect", "#0038b8", 0, 0.8, 1, 0.92], ["ch", "star6", 0.5, 0.5, 0.42, "#0038b8"], ["ch", "star6", 0.5, 0.5, 0.31, "#ffffff"]], "White with two blue stripes and a blue Star of David.", ar=1.45)
M("jor", "Jordan", H("#000000", "#ffffff", "#007a3d") + [["tri", "#ce1126", 0.5, 0.5], ["ch", "star7", 0.17, 0.5, 0.14, "#ffffff"]], "Black-white-green with a red triangle and seven-pointed star.", ar=2.0)
M("sau", "Saudi Arabia", [["f", "#006c35"], ["ch", "sword", 0.5, 0.74, 0.5, "#ffffff", "#ffffff", 90]], "Green with a white sword (the shahada inscription is not rendered).", ar=1.5)
M("yem", "Yemen", H("#ce1126", "#ffffff", "#000000"), "Red-white-black.")
M("omn", "Oman", [["h", "#ffffff", "#db161b", "#008000"], ["rect", "#db161b", 0, 0, 0.25, 1], ["ch", "sword", 0.125, 0.2, 0.2, "#ffffff", "#ffffff", 45]], "White-red-green with a red hoist band and emblem (simplified).", ar=2.0)
M("are", "United Arab Emirates", [["h", "#00732f", "#ffffff", "#000000"], ["rect", "#ff0000", 0, 0, 0.25, 1]], "Pan-Arab colours with a red hoist band.", ar=2.0)
M("qat", "Qatar", [["f", "#ffffff"], ["poly", "#8d1b3d", [0.28, 0, 1, 0, 1, 1, 0.28, 1, 0.34, 0.95, 0.28, 0.9, 0.34, 0.85, 0.28, 0.8, 0.34, 0.75, 0.28, 0.7, 0.34, 0.65, 0.28, 0.6, 0.34, 0.55, 0.28, 0.5, 0.34, 0.45, 0.28, 0.4, 0.34, 0.35, 0.28, 0.3, 0.34, 0.25, 0.28, 0.2, 0.34, 0.15, 0.28, 0.1, 0.34, 0.05]]], "Maroon with a white serrated hoist edge.", ar=2.55)
M("kwt", "Kuwait", H("#007a3d", "#ffffff", "#ce1126") + [["poly", "#000000", [0, 0, 0.25, 0.33, 0.25, 0.67, 0, 1]]], "Green-white-red with a black trapezoid.", ar=2.0)
M("egy", "Egypt", H("#ce1126", "#ffffff", "#000000") + [["ch", "eagle", 0.5, 0.5, 0.3, "#c09300"]], "Red-white-black with the Eagle of Saladin (simplified).")
M("lby", "Libya", [["h", "#e70013:1", "#000000:2", "#239e46:1"], ["ch", "crescent", 0.47, 0.5, 0.28, "#ffffff"], ["ch", "star5", 0.55, 0.5, 0.12, "#ffffff"]], "Red-black-green with white crescent and star.", ar=2.0)
M("tun", "Tunisia", [["f", "#e70013"], ["circ", "#ffffff", 0.5, 0.5, 0.3], ["ch", "crescent", 0.49, 0.5, 0.36, "#e70013"], ["ch", "star5", 0.52, 0.5, 0.16, "#e70013"]], "Red with a white disc, red crescent and star.")
M("dza", "Algeria", V("#006233", "#ffffff") + [["ch", "crescent", 0.5, 0.5, 0.4, "#d21034"], ["ch", "star5", 0.55, 0.5, 0.16, "#d21034"]], "Green-white with a red crescent and star.")
M("mar", "Morocco", [["f", "#c1272d"], ["ch", "star5", 0.5, 0.5, 0.42, "#006233"], ["ch", "star5", 0.5, 0.52, 0.27, "#c1272d"]], "Red with a green pentagram.")
M("mrt", "Mauritania", [["f", "#006233"], ["rect", "#d01c1f", 0, 0, 1, 0.1], ["rect", "#d01c1f", 0, 0.9, 1, 1], ["ch", "crescent_up", 0.5, 0.5, 0.4, "#ffc400"], ["ch", "star5", 0.5, 0.36, 0.14, "#ffc400"]], "Green with gold crescent and star and red bands.", ar=1.5)
# ---- Sub-Saharan Africa
M("mli", "Mali", V("#14b53a", "#fcd116", "#ce1126"), "Green-yellow-red.")
M("ner", "Niger", H("#e05206", "#ffffff", "#0db02b") + [["circ", "#e05206", 0.5, 0.5, 0.11]], "Orange-white-green with an orange disc.", ar=1.17)
M("bfa", "Burkina Faso", H("#ef2b2d", "#009e49") + [["ch", "star5", 0.5, 0.5, 0.45, "#fcd116"]], "Red-green with a yellow star.")
M("tcd", "Chad", V("#002664", "#fecb00", "#c60c30"), "Blue-yellow-red.", ar=1.5)
M("sdn", "Sudan", H("#d21034", "#ffffff", "#000000") + [["tri", "#007229", 0.3, 0.5]], "Red-white-black with a green triangle.", ar=2.0)
M("sds", "South Sudan", H("#000000", "#ffffff:0.25", "#da121a", "#ffffff:0.25", "#078930") [:0] + [["h", "#000000:3", "#ffffff:0.5", "#da121a:3", "#ffffff:0.5", "#078930:3"], ["tri", "#0f47af", 0.4, 0.5], ["ch", "star5", 0.14, 0.5, 0.22, "#fcdd09"]], "Black-red-green with white fimbriations, blue triangle and gold star.", ar=2.0)
M("eth", "Ethiopia", H("#078930", "#fcdd09", "#da121a") + [["circ", "#0f47af", 0.5, 0.5, 0.3], ["ch", "star5", 0.5, 0.5, 0.36, "#fcdd09"]], "Green-yellow-red with a blue disc and yellow pentagram.", ar=2.0)
M("eri", "Eritrea", [["f", "#4189dd"], ["poly", "#12ad2b", [0, 0, 1, 0, 1, 0.5, 0, 0.5]], ["poly", "#ea0437", [0, 0, 1, 0.5, 0, 1]], ["ch", "palm", 0.2, 0.5, 0.3, "#ffc726"]], "Red triangle at hoist, green and blue fields, gold wreath (simplified).", ar=2.0)
M("dji", "Djibouti", H("#6ab2e7", "#12ad2b") + [["tri", "#ffffff", 0.43, 0.5], ["ch", "star5", 0.14, 0.5, 0.25, "#d7141a"]], "Light blue-green with a white triangle and red star.", ar=1.6)
M("som", "Somalia", [["f", "#4189dd"], ["ch", "star5", 0.5, 0.5, 0.5, "#ffffff"]], "Light blue with a white star.")
M("ken", "Kenya", [["h", "#000000:6", "#ffffff:1", "#bb0000:6", "#ffffff:1", "#006600:6"], ["ch", "shield", 0.5, 0.5, 0.6, "#bb0000", "#ffffff"], ["ch", "sword", 0.5, 0.5, 0.7, "#ffffff", "#000000", 90]], "Black-red-green with white fimbriations and the Maasai shield.")
M("uga", "Uganda", [["h", "#000000", "#fcdc04", "#d90000", "#000000", "#fcdc04", "#d90000"], ["circ", "#ffffff", 0.5, 0.5, 0.22], ["ch", "eagle", 0.5, 0.5, 0.26, "#8a8a8a"]], "Six stripes with a white disc and crested crane (simplified).")
M("tza", "Tanzania", [["f", "#1eb53a"], ["poly", "#00a3dd", [1, 1, 0, 1, 1, 0]], ["bend", "#fcd116", 0.36], ["bend", "#000000", 0.24]], "Green and blue diagonals with a black band edged yellow.")
M("rwa", "Rwanda", H("#00a1de:2", "#fad201:1", "#20603d:1") + [["ch", "sun16", 0.85, 0.2, 0.28, "#e5be01"]], "Blue-yellow-green with a golden sun.")
M("bdi", "Burundi", [["f", "#ce1126"], ["poly", "#1eb53a", [0, 0, 0, 1, 0.5, 0.5]], ["poly", "#1eb53a", [1, 0, 1, 1, 0.5, 0.5]], ["x", "#ffffff", 0.1], ["circ", "#ffffff", 0.5, 0.5, 0.2]] + [st(0.5, 0.4, 0.09, "#ce1126"), st(0.44, 0.55, 0.09, "#ce1126"), st(0.56, 0.55, 0.09, "#ce1126")], "White saltire, red and green fields, white disc with three stars.", ar=1.5)
M("cod", "DR Congo", [["f", "#007fff"], ["bend", "#f7d618", 0.28], ["bend", "#ce1021", 0.2]] + [st(0.12, 0.17, 0.2, "#f7d618")], "Sky blue with a red diagonal edged yellow and a yellow star.", ar=1.33)
M("cog", "Congo (Brazzaville)", [["f", "#fbde4a"], ["poly", "#009543", [0, 0, 0, 1, 1, 0.0]], ["poly", "#dc241f", [1, 0, 1, 1, 0, 1]]], "Green-yellow-red diagonal.")
M("gab", "Gabon", H("#009e60", "#fcd116", "#3a75c4"), "Green-yellow-blue.", ar=1.33)
M("gnq", "Equatorial Guinea", H("#3e9a00", "#ffffff", "#e32118") + [["tri", "#0073ce", 0.25, 0.5]], "Green-white-red with a blue triangle (arms omitted).")
M("cmr", "Cameroon", V("#007a5e", "#ce1126", "#fcd116") + [["ch", "star5", 0.5, 0.5, 0.26, "#fcd116"]], "Green-red-yellow with a yellow star.")
M("caf", "Central African Republic", [["h", "#003082", "#ffffff", "#289728", "#ffce00"], ["pale", "#d21034", 0.43, 0.57], ["ch", "star5", 0.1, 0.11, 0.16, "#ffce00"]], "Four stripes crossed by a red band with a yellow star.", ar=1.5)
M("nga", "Nigeria", V("#008751", "#ffffff", "#008751"), "Green-white-green.", ar=2.0)
M("ben", "Benin", [["f", "#fcd116"], ["rect", "#008751", 0, 0, 0.4, 1], ["rect", "#e8112d", 0.4, 0.5, 1, 1]][:2] + [["rect", "#e8112d", 0.4, 0.5, 1, 1]] + [["rect", "#fcd116", 0.4, 0, 1, 0.5]], "Green hoist band, yellow and red.", ar=1.5)
M("tgo", "Togo", [["h"] + alt("#006a4e", "#ffce00", 5), ["region", 0, 0, 0.4, 0.6, [["f", "#d21034"], ["ch", "star5", 0.5, 0.5, 0.55, "#ffffff"]]]], "Five stripes with a red canton and white star.", ar=1.62)
M("gha", "Ghana", H("#ce1126", "#fcd116", "#006b3f") + [["ch", "star5", 0.5, 0.5, 0.36, "#000000"]], "Red-gold-green with a black star.", ar=1.5)
M("civ", "Côte d'Ivoire", V("#f77f00", "#ffffff", "#009e60"), "Orange-white-green.")
M("sle", "Sierra Leone", H("#1eb53a", "#ffffff", "#0072c6"), "Green-white-blue.")
M("gin", "Guinea", V("#ce1126", "#fcd116", "#009460"), "Red-yellow-green.")
M("gnb", "Guinea-Bissau", [["f", "#fcd116"], ["rect", "#ce1126", 0, 0, 0.33, 1], ["rect", "#fcd116", 0.33, 0, 1, 0.5], ["rect", "#009e49", 0.33, 0.5, 1, 1], ["ch", "star5", 0.16, 0.5, 0.3, "#000000"]], "Red hoist with black star, yellow over green.", ar=2.0)
M("gmb", "The Gambia", [["h", "#ce1126:6", "#ffffff:1", "#0c1c8c:4", "#ffffff:1", "#3a7728:6"]], "Red-blue-green with white fimbriations.")
M("sen", "Senegal", V("#00853f", "#fdef42", "#e31b23") + [["ch", "star5", 0.5, 0.5, 0.3, "#00853f"]], "Green-yellow-red with a green star.")
M("ago", "Angola", [["h", "#cc092f", "#000000"], ["ring", "#ffcb00", 0.5, 0.5, 0.2, 0.03], ["ch", "star5", 0.5, 0.5, 0.2, "#ffcb00"], ["ch", "sword", 0.5, 0.5, 0.35, "#ffcb00", "#ffcb00", 60]], "Red-black with the gold half-gear, machete and star (simplified).")
M("zmb", "Zambia", [["f", "#198a00"], ["rect", "#de2010", 0.7, 0.5, 0.78, 1], ["rect", "#000000", 0.78, 0.5, 0.86, 1], ["rect", "#ef7d00", 0.86, 0.5, 0.94, 1], ["ch", "eagle", 0.84, 0.25, 0.3, "#ef7d00"]], "Green with an orange eagle and red-black-orange bars.", ar=1.5)
M("mwi", "Malawi", H("#000000", "#ce1126", "#339e35") + [["rays", "#ce1126", 0.5, 0.33, 0.1, 0.22, 31, 0], ["circ", "#ce1126", 0.5, 0.33, 0.1]], "Black-red-green with a red rising sun.")
M("moz", "Mozambique", [["h", "#007168:5", "#ffffff:1", "#000000:5", "#ffffff:1", "#fce100:5"], ["tri", "#d21034", 0.4, 0.5], ["ch", "star5", 0.14, 0.5, 0.25, "#fce100"]], "Green-black-yellow, red triangle with star (rifle and book omitted).", ar=1.5)
M("zwe", "Zimbabwe", [["h", "#319208", "#ffd200", "#de2010", "#000000", "#de2010", "#ffd200", "#319208"], ["poly", "#ffffff", [0, 0, 0.45, 0.5, 0, 1]], ["poly", "#000000", [0, 0.04, 0.4, 0.5, 0, 0.96]], ["poly", "#ffffff", [0, 0.1, 0.34, 0.5, 0, 0.9]], ["ch", "star5", 0.12, 0.5, 0.2, "#de2010"]], "Seven stripes with white triangle and red star (bird omitted).", ar=2.0)
M("bwa", "Botswana", [["f", "#75aadb"], ["fess", "#ffffff", 0.36, 0.64], ["fess", "#000000", 0.4, 0.6]], "Light blue with a black band edged white.", ar=1.5)
M("nam", "Namibia", [["f", "#009543"], ["poly", "#003580", [0, 0, 1, 0, 0, 1]], ["bend", "#ffffff", 0.3], ["bend", "#d21034", 0.22], ["ch", "sun16", 0.17, 0.2, 0.25, "#ffce00"]], "Blue and green diagonals with a red band edged white and a gold sun.")
M("zaf", "South Africa", [["h", "#e03c31", "#001489"], ["poly", "#ffffff", [0, 0, 0.18, 0, 0.5, 0.4, 1, 0.4, 1, 0.6, 0.5, 0.6, 0.18, 1, 0, 1, 0.3, 0.5]], ["poly", "#007749", [0, 0.06, 0.15, 0.06, 0.48, 0.45, 1, 0.45, 1, 0.55, 0.48, 0.55, 0.15, 0.94, 0, 0.94, 0.3, 0.5]], ["poly", "#ffb81c", [0, 0.0, 0.06, 0.0, 0.34, 0.5, 0.06, 1, 0, 1, 0.26, 0.5]][:0] or ["tri", "#000000", 0.28, 0.5]], "Rainbow Y design: red, blue, green and black with gold/white edging (simplified).", ar=1.5)
M("lso", "Lesotho", H("#00209f", "#ffffff:2", "#009543"), "Blue-white-green (hat omitted).")
M("swz", "Eswatini", [["h", "#3e5eb9:1", "#ffd900:0.3", "#b10c0c:3", "#ffd900:0.3", "#3e5eb9:1"], ["ch", "shield", 0.5, 0.5, 0.4, "#ffffff", "#000000"]], "Blue-yellow-red bands with the Emasotsha shield (simplified).")
M("mdg", "Madagascar", [["f", "#ffffff"], ["rect", "#fc3d32", 0.33, 0, 1, 0.5], ["rect", "#007e3a", 0.33, 0.5, 1, 1]], "White hoist band, red over green.")
# ---- Americas
STARS50 = []
for ri in range(9):
    n = 6 if ri % 2 == 0 else 5
    for i in range(n):
        STARS50.append(st(round((i + 0.5) / 6 if n == 6 else (i + 1) / 6, 3), round((ri + 0.5) / 9, 3), 0.06))
M("usa_2026", "United States (50 stars)", [["h"] + alt("#b22234", "#ffffff", 13), ["region", 0, 0, 0.4, 0.5385, [["f", "#3c3b6e"]] + STARS50]], "Thirteen stripes, fifty stars (1960-).", ar=1.9)
M("can", "Canada", V("#d52b1e:1", "#ffffff:2", "#d52b1e:1") + [["ch", "maple", 0.5, 0.5, 0.6, "#d52b1e"]], "Red-white-red with the maple leaf.", ar=2.0)
M("pri", "Puerto Rico", [["h"] + alt("#ed0000", "#ffffff", 5), ["tri", "#0050f0", 0.4, 0.5], ["ch", "star5", 0.12, 0.5, 0.3, "#ffffff"]], "Five stripes with a blue triangle and white star.", ar=1.5)
M("gtm", "Guatemala", V("#4997d0", "#ffffff", "#4997d0") + [["ch", "eagle", 0.5, 0.5, 0.3, "#3d7a3d", "#c9a24a"]], "Blue-white-blue with the quetzal arms (simplified).", ar=1.6)
M("blz", "Belize", [["f", "#003f87"], ["rect", "#ce1126", 0, 0, 1, 0.1], ["rect", "#ce1126", 0, 0.9, 1, 1], ["circ", "#ffffff", 0.5, 0.5, 0.36], ["ring", "#4a9a3b", 0.5, 0.5, 0.32, 0.05]], "Blue with red bands and a white disc wreath (simplified).", ar=1.5)
M("pan", "Panama", [["f", "#ffffff"], ["region", 0.5, 0, 1, 0.5, [["f", "#d21034"]]], ["region", 0, 0.5, 0.5, 1, [["f", "#005293"]]], ["ch", "star5", 0.25, 0.25, 0.3, "#005293"], ["ch", "star5", 0.75, 0.75, 0.3, "#d21034"]], "Quartered white/red/blue/white with two stars.")
M("cub", "Cuba", [["h"] + alt("#002a8f", "#ffffff", 5), ["tri", "#cb1515", 0.43, 0.5], ["ch", "star5", 0.14, 0.5, 0.25, "#ffffff"]], "Blue and white stripes with a red triangle and star.", ar=2.0)
M("jam", "Jamaica", [["f", "#009b3a"], ["poly", "#000000", [0, 0, 0.5, 0.5, 0, 1]], ["poly", "#000000", [1, 0, 0.5, 0.5, 1, 1]], ["x", "#fed100", 0.2]], "Gold saltire dividing green and black.", ar=2.0)
M("bhs", "The Bahamas", [["h", "#00778b", "#ffc72c", "#00778b"], ["tri", "#000000", 0.4, 0.5]], "Aquamarine-gold-aquamarine with a black triangle.", ar=2.0)
M("hti_2026", "Haiti", H("#00209f", "#d21034") + [["rect", "#ffffff", 0.34, 0.3, 0.66, 0.7], ["ch", "palm", 0.5, 0.5, 0.3, "#016a16"]], "Blue over red with a white panel and palm (arms simplified).")
M("tto", "Trinidad and Tobago", [["f", "#ce1126"], ["bend", "#ffffff", 0.34], ["bend", "#000000", 0.24]], "Red with a black diagonal edged white.", ar=1.67)
M("guy", "Guyana", [["f", "#009e49"], ["poly", "#ffffff", [0, 0, 1, 0.5, 0, 1]], ["poly", "#fcd116", [0, 0.04, 0.96, 0.5, 0, 0.96]], ["poly", "#000000", [0, 0, 0.4, 0.5, 0, 1]], ["poly", "#ce1126", [0, 0.07, 0.34, 0.5, 0, 0.93]]][:2] + [["poly", "#fcd116", [0, 0.04, 0.96, 0.5, 0, 0.96]], ["poly", "#ce1126", [0, 0.07, 0.34, 0.5, 0, 0.93]]], "Golden Arrowhead: green with white-edged yellow arrow and black-edged red triangle.", ar=1.67)
M("sur", "Suriname", [["h", "#377e3f:2", "#ffffff:1", "#b40a2d:4", "#ffffff:1", "#377e3f:2"], ["ch", "star5", 0.5, 0.5, 0.5, "#ecc81d"]], "Green-white-red-white-green with a yellow star.")
M("col", "Colombia", H("#fcd116:2", "#003893", "#ce1126"), "Yellow-blue-red (2:1:1).")
M("ven_2026", "Venezuela", H("#ffcc00", "#00247d", "#cf142b") + [st(round(0.3 + 0.057 * k, 3), round(0.5 - 0.06 * math.sin(math.pi * k / 7), 3), 0.07) for k in range(8)], "Yellow-blue-red with an arc of eight stars (2006).")
M("ecu", "Ecuador", H("#ffdd00:2", "#034ea2", "#ed1c24") + [["ch", "shield", 0.5, 0.5, 0.3, "#d4a017", "#034ea2"]], "Yellow-blue-red with the arms (simplified).")
M("per", "Peru", V("#d91023", "#ffffff", "#d91023"), "Red-white-red.")
M("bra_2026", "Brazil", [["f", "#009c3b"], ["poly", "#ffdf00", [0.5, 0.08, 0.92, 0.5, 0.5, 0.92, 0.08, 0.5]], ["circ", "#002776", 0.5, 0.5, 0.25], ["fess", "#ffffff", 0.46, 0.53]] + [st(0.44 + 0.04 * i, 0.43 + 0.03 * (i % 2), 0.04) for i in range(4)], "Green with yellow rhombus, blue globe and white band (motto omitted).", ar=1.43)
M("bol", "Bolivia", H("#d52b1e", "#f9e300", "#007934"), "Red-yellow-green (arms omitted).", ar=1.5)
M("pry", "Paraguay", H("#d52b1e", "#ffffff", "#0038a8") + [["circ", "#ffffff", 0.5, 0.5, 0.15], ["ring", "#0b6b2c", 0.5, 0.5, 0.15, 0.025]], "Red-white-blue with an emblem disc (simplified).")
M("ury", "Uruguay", [["h"] + alt("#ffffff", "#0038a8", 9), ["region", 0, 0, 0.33, 0.5556, [["f", "#ffffff"], ["ch", "sun16", 0.5, 0.5, 0.62, "#fcd116"]]]], "Nine stripes with the Sun of May canton.", ar=1.5)
M("arg", "Argentina", H("#74acdf", "#ffffff", "#74acdf") + [["ch", "sun16", 0.5, 0.5, 0.26, "#f6b40e"]], "Light blue-white-light blue with the Sun of May.", ar=1.6)
M("chl", "Chile", [["h", "#ffffff", "#d52b1e"], ["region", 0, 0, 0.33, 0.5, [["f", "#0039a6"], ["ch", "star5", 0.5, 0.5, 0.55, "#ffffff"]]]], "White-red with a blue star canton.", ar=1.5)
M("flk", "Falkland Islands", [["f", "#012169"], ["region", 0, 0, 0.5, 0.5, UNION_1801], ["ch", "shield", 0.76, 0.52, 0.5, "#4a8fd1", "#ffffff"], ["ch", "ship", 0.76, 0.5, 0.18, "#ffffff"]], "Blue ensign with Union canton and the island shield with a ship (simplified).", ar=2.0)

# ---- 1914 additions
M("uk_1914", "British Empire", UNION_1801, "Union Flag; the Red and Blue Ensigns flew at sea and in the colonies.")
M("rus_1914", "Russian Empire (1914)", [["h", "#000000", "#fcd116", "#ffffff"]], "Imperial state flag black-yellow-white (1858); the civil flag was white-blue-red.", kind="historical", conf="high")
M("chn_1912", "Republic of China (Five Races)", [["h", "#cc0000", "#ffcc00", "#0033cc", "#ffffff", "#000000"]], "Five-Colour flag of the Beiyang Republic (1912-28).", ar=1.5)
M("greek_cross", "Greece (land flag)", [["f", "#0d5eaf"], ["+", "#ffffff", 0.25]], "White cross on blue, the Greek flag of 1914 (stripes were the naval flag).", ar=1.5)
M("usa_1912", "United States (48 stars)", [["h"] + alt("#b22234", "#ffffff", 13), ["region", 0, 0, 0.4, 0.5385, [["f", "#3c3b6e"]] + [st(round((i + 0.5) / 8, 3), round((r + 0.5) / 6, 3), 0.1) for r in range(6) for i in range(8)]]], "Forty-eight stars (1912-59).", ar=1.9)
M("red_ensign_star", "British India (Star of India)", [["f", "#c8102e"], ["region", 0, 0, 0.5, 0.5, UNION_1801], ["ch", "star6", 0.76, 0.55, 0.38, "#7fb2e5"], ["ch", "star6", 0.76, 0.55, 0.22, "#ffffff"]], "Red ensign with the Star of India badge (simplified).", ar=2.0)
M("nfl_ensign", "Newfoundland (ensign)", [["f", "#c8102e"], ["region", 0, 0, 0.5, 0.5, UNION_1801], ["ch", "shield", 0.76, 0.55, 0.4, "#ffffff", "#c8102e"]], "Red ensign with the colonial shield badge (simplified).", conf="medium", ar=2.0)
M("zaf_1914", "Union of South Africa (ensign)", [["f", "#c8102e"], ["region", 0, 0, 0.5, 0.5, UNION_1801], ["ch", "shield", 0.76, 0.55, 0.4, "#ffffff", "#c8102e"]], "Red ensign with the Union's shield badge (simplified).", conf="medium", ar=2.0)
M("fin_lion", "Grand Duchy of Finland (arms)", [["f", "#c8102e"], ["ch", "lion", 0.5, 0.5, 0.7, "or", "argent"]], "Gules, a lion rampant or: the arms of Finland (no official flag existed under Russia).", kind="heraldic_approx", conf="medium")
M("senussi", "Senussi", [["f", "#000000"], ["ch", "crescent", 0.45, 0.5, 0.4, "#ffffff"], ["ch", "star5", 0.57, 0.5, 0.15, "#ffffff"]], "Black with a white crescent and star (the later Cyrenaican/Senussi flag).", kind="heraldic_approx", conf="medium")
M("hejaz_1914", "Emirate of Mecca", [["f", "#c8102e"], ["rect", "#006c35", 0, 0, 0.14, 1], ["ch", "crescent", 0.55, 0.5, 0.5, "#ffffff"], ["ch", "star8", 0.7, 0.5, 0.2, "#ffffff"]], "Red with a green hoist band and the Ottoman crescent and star: the Sharifian banner before the 1916 Arab Revolt flag was not securely attested; this is a conventional stand-in.", kind="heraldic_approx", conf="low")
M("nejd_1914", "Emirate of Nejd", [["f", "#006c35"], ["border", "#ffffff", 0.03], ["ch", "calligraphy", 0.5, 0.36, 0.4, "#ffffff"], ["ch", "sword", 0.5, 0.72, 0.5, "#ffffff", "#ffffff", 90]], "Green with the white shahada and sword (the Saudi flag family, in use from the early 20th c.); calligraphy shown as decorative strokes, not readable text.", kind="heraldic_approx", conf="medium")
M("tibet_1914", "Tibet", [["f", "#1f6fb2"], ["rays", "#ffd100", 0.5, 0.34, 0.08, 0.5, 24, 0], ["ch", "lion", 0.5, 0.62, 0.5, "#ffffff", "#1f6fb2"]], "Snow lion beneath the sun: simplified from the 1912 Tibetan flag.", kind="heraldic_approx", conf="low")
M("sarawak", "Raj of Sarawak", [["f", "#c8102e"], ["region", 0, 0, 0.5, 0.5, [["f", "#000000"]]], ["region", 0.5, 0.5, 1, 1, [["f", "#000000"]]], ["+", "#ffd100", 0.14]], "Brooke Sarawak flag: black and red quarters with a yellow cross.", conf="medium")
M("mex_1914", "Mexico", [["v", "#006847", "#ffffff", "#ce1126"], ["ch", "eagle", 0.5, 0.5, 0.34, "#8b5a2b", "#c9a24a"]], "Green-white-red with the eagle on the cactus (simplified).", conf="high")
M("alb_1914", "Principality of Albania", [["f", "#e41e20"], ["ch", "eagle2", 0.5, 0.5, 0.75, "#000000", "#e41e20"], ["ch", "star5", 0.5, 0.14, 0.12, "#ffffff"]], "Skanderbeg's eagle on red with the prince's star (Wied, 1914).", conf="medium")
M("bul_1914", "Kingdom of Bulgaria", H("#ffffff", "#00966e", "#d62612"), "White-green-red (Tsardom since 1908).")
M("lux_1914", "Luxembourg", H("#ed2939", "#ffffff", "#00a1de"), "Red-white-light-blue.")
M("hnd_1914", "Honduras", [["h", "#0073cf", "#ffffff", "#0073cf"]] + [st(x, y, 0.1, "#0073cf") for x, y in ((0.5, 0.5), (0.41, 0.43), (0.59, 0.43), (0.41, 0.57), (0.59, 0.57))], "Blue-white-blue with five stars.")

M("mlt", "Malta", [["v", "#ffffff", "#cf142b"], ["ch", "cross", 0.12, 0.2, 0.2, "#c0c0c0"]], "White-red with the George Cross in the canton (simplified).", ar=1.5)
M("mel_group", "Melanesian island states", [["f", "#0b6b6b"], ["+", "#f5f1e6", 0.1, 0.36], ["ch", "star5", 0.18, 0.2, 0.16, "#f5f1e6"]], "Group of island states: a sober banner in the group colour (no common flag exists).", kind="heraldic_approx", conf="low")
