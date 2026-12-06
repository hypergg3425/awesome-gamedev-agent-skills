"""Emblem banners for polities without a securely known flag: named (conventional) designs and generated ones.

`make(tag, name, color, religion, culture)` returns a flag id registered in kit.FLAGS. Never a plain rectangle:
  * THEMED: tag -> charge. A conventional emblem tied to the polity (Zimbabwe bird, Aztec eagle, Inca sun, Majapahit ...),
            laid out on the country colour by the generator. kind = heraldic_approx ("em_" ids).
  * POOL:   no emblem known: a charge chosen deterministically (hash of the tag) from a culture/religion pool. kind = generic ("gn_" ids).
Layout (field division) is chosen from the tag hash; all colours derive from the country's own map colour.
Hand-drawn named flags (Seljuk eagle, Mamluk lion, ...) live in defs_world.py / defs_emblems.py instead.
"""
import colorsys
import hashlib

from kit import F, FLAGS

POOLS = {
    "christian": ["cross_pattee", "cross_potent", "cross", "lion", "eagle", "castle", "tower", "keys"],
    "muslim_turkic": ["tugh", "bow_arrow", "crescent", "horse", "scimitar", "eagle"],
    "muslim": ["crescent", "star8", "scimitar", "sun16", "palm", "zulfiqar", "tower"],
    "indic": ["sun16", "lotus", "elephant", "wheel8", "trident", "lion", "bull_head", "sword"],
    "buddhist_sea": ["wheel8", "lotus", "elephant", "tower", "bird", "dragon", "snake"],
    "sinic": ["dragon", "sun16", "wheel8", "lotus", "horse", "tower"],
    "steppe": ["tugh", "horse", "bow_arrow", "eagle", "horseman"],
    "african": ["sun16", "bull_head", "spears", "elephant", "horse", "tree", "bird", "stool"],
    "native": ["sun16", "spiral", "tree", "bird", "mountain", "fish", "bow_arrow", "sun_cross"],
    "oceanian": ["ship", "fish", "spiral", "palm", "bird", "sun16"],
    "pagan": ["sun16", "tree", "horse", "bull_head", "bird"],
    "default": ["sun16", "star5", "tower", "lion", "eagle", "tree"],
}

# tag -> (charge, why). Conventional emblems tied to the polity; layout and colours are generated.
THEMED = {
    "ABO": ("sun16", "Aboriginal nations: the sun, central motif of the later Aboriginal flag"),
    "ACE": ("zulfiqar", "Aceh: the Alam Zulfikar sword banner of the sultans"), "ACH": ("zulfiqar", "Aceh: the Alam Zulfikar sword banner of the sultans"),
    "ADL": ("crescent", "Adal: Muslim sultanate"), "AHM": ("dragon", "Ahom: royal dragon (conventional)"),
    "AIN": ("spiral", "Ainu: spiral (moreu) patterns of Ainu embroidery"), "ALA": ("cross_pattee", "Alania: Christian Alans"),
    "ALW": ("cross", "Alodia: Christian Nubian kingdom"), "MAK": ("cross_pattee", "Makuria: Christian Nubian kingdom"),
    "AMZ": ("tree", "Amazonian chiefdoms: the forest"), "AND": ("mountain", "Andean chiefdoms: the Andes"), "CHI": ("fish", "Chimu: fish of the Chimu coast"),
    "AQQ": ("tugh", "Turkoman confederation: horsetail standard"), "KQY": ("tugh", "Turkoman confederation: horsetail standard"),
    "ARC": ("mountain", "Arctic peoples: ice and mountains"), "ASM": ("elephant", "Brahmaputra kingdoms: elephant"),
    "ASN": ("stool", "Asante: the Golden Stool (attested royal regalia)"), "AVA": ("bird", "Ava: the hintha/peacock bird"),
    "AZT": ("eagle", "Triple Alliance: the Mexica eagle"), "TNH": ("pyramid", "Valley of Mexico: Templo Mayor pyramid"),
    "BAL": ("sun16", "Baltic peoples: Saule, the sun"), "LTT": ("sun16", "Baltic peoples: Saule, the sun"), "PRS": ("sun16", "Baltic peoples: Saule, the sun"),
    "EST": ("tree", "Finnic peoples: sacred groves"), "FNN": ("tree", "Finnic peoples: sacred groves"), "LIV": ("tree", "Finnic and Baltic peoples: sacred groves"),
    "SAM": ("sun_cross", "Sami: the sun symbol of the noaidi drum"), "URL": ("bird", "Ugrian peoples: waterfowl"),
    "LUT": ("horse", "Lutici: the sacred horse of Slavic temples"), "BHM": ("crescent", "Bahmani: Muslim sultanate"),
    "BIJ": ("sun16", "Bijapur: sun"), "BJM": ("scimitar", "Banjar: keris and sword"), "BNI": ("leopard", "Benin: the leopard, royal animal of the Oba"),
    "BRU": ("crescent_up", "Brunei: upturned crescent"), "BUG": ("spears", "Buganda: spear and shield"), "BUL": ("lion", "Bulgaria: the lion of the Tarnovo tsars"),
    "BUR": ("bird", "Konbaung: the peacock banner"), "CHK": ("lion", "Chaulukya: lion"), "CHL": ("leopard", "Chola: tiger standard (drawn with the leopard charge)"),
    "CHM": ("tower", "Champa: kalan towers"), "CND": ("sword", "Chandela: warrior kings"), "CYP": ("cross_potent", "Cyprus: Byzantine cross"),
    "CUM": ("tugh", "Cuman-Kipchak: horsetail standard"), "DAH": ("bull_head", "Dahomey: the buffalo emblem of its kings"),
    "DAL": ("wheel8", "Dali: Buddhist kingdom"), "DEL": ("crescent", "Delhi Sultanate: Muslim sultanate"), "LOD": ("crescent", "Delhi Sultanate: Muslim sultanate"),
    "DMK": ("sun16", "Demak: Surya Majapahit sun"), "DUK": ("cross", "Duklja: Christian principality"), "ZET": ("eagle2", "Zeta: double-headed eagle (Crnojevic)"),
    "FJI": ("ship", "Fiji: canoe"), "FUJ": ("lotus", "Hiraizumi: Buddhist golden city"), "GAO": ("crescent", "Gao: Muslim kingdom"),
    "GHN": ("snake", "Ghana: the serpent Bida of Wagadu legend"), "GHR": ("tower", "Ghurids: the minaret of Jam"), "GJP": ("elephant", "Gajapati: lords of elephants"),
    "GNG": ("bull_head", "Eastern Ganga: bull (Nandi)"), "GRN": ("ship", "Norse Greenland: longship"), "GRY": ("lotus", "Goryeo: Buddhist lotus"), "KOR": ("lotus", "Goryeo: Buddhist lotus"),
    "HIM": ("mountain", "Himalayan valleys: mountains"), "NPL": ("mountain", "Himalayan valleys: mountains"), "HNT": ("bird", "Hanthawaddy: the hintha bird of the Mon"), "PGU": ("bird", "Pegu: the hintha bird of the Mon"),
    "HOY": ("lion", "Hoysala: Sala slaying the lion"), "ICE": ("ship", "Iceland: settlement ships"), "INC": ("sun16", "Inca: Inti, the sun"),
    "ISM": ("bird", "Isthmian chiefdoms: bird pendants of Panamanian gold"), "JOL": ("horse", "Jolof: Wolof cavalry"), "KDR": ("eagle", "Kediri: Garuda"),
    "KHM": ("tower", "Khmer: Angkor towers"), "KLW": ("ship", "Kilwa: Swahili trading dhows"), "KNM": ("horseman", "Kanem: cavalry kingdom"), "KNB": ("horseman", "Bornu: cavalry kingdom"),
    "KNG": ("cross_pattee", "Kongo: Christian kingdom"), "KTI": ("horseman", "Qara Khitai: Khitan horsemen"), "LIA": ("horseman", "Liao: Khitan horsemen"),
    "LAN": ("elephant", "Lan Xang: the million elephants"), "LNX": ("elephant", "Lan Xang: the million elephants"), "LKA": ("lion", "Sinhalese: the lion"),
    "LND": ("spears", "Lunda: spears"), "LOZ": ("elephant", "Lozi: the Litunga's elephant"), "MAO": ("spiral", "Maori: koru spiral"),
    "MCR": ("ship", "Polynesian and Micronesian chiefdoms: voyaging canoe"), "MDG": ("bull_head", "Madagascar: zebu"), "MDV": ("palm", "Maldives: the coconut palm"),
    "MLI": ("lion", "Mali: the lion of Sundiata"), "MSC": ("ship", "Muisca: the gold raft of El Dorado"), "MSO": ("sun_cross", "Mississippian: the cross-in-circle sun motif of Cahokia"),
    "MSR": ("spears", "Yeke: spears"), "MTP": ("bird", "Mutapa: the Zimbabwe bird"), "ZIM": ("bird", "Great Zimbabwe: the Zimbabwe bird"), "RZV": ("bird", "Rozvi: the Zimbabwe bird"),
    "MXT": ("spiral", "Mixtec and Zapotec: stepped-fret (grecas) of Mitla"), "MYA": ("snake", "Maya: the feathered serpent (Kukulkan)"), "TLT": ("snake", "Toltec: Quetzalcoatl"),
    "MYS": ("leopard", "Mysore: Tipu's tiger (drawn with the leopard charge)"), "NDB": ("spears", "Ndebele: assegai"), "NYM": ("spears", "Nyamwezi: spears"),
    "OYO": ("horse", "Oyo: cavalry empire"), "PAC": ("fish", "Pacific Coast: salmon"), "PGN": ("wheel8", "Pagan: Buddhist kingdom"), "PIN": ("wheel8", "Pinya: Buddhist kingdom"),
    "PAL": ("wheel8", "Pala: Dharma wheel (seal of the Pala kings)"), "PHG": ("wheel8", "Tibet: Dharma wheel"), "YUT": ("wheel8", "Tibet: Dharma wheel"), "TIB": ("lion", "Tibet: the snow lion"),
    "PHI": ("ship", "Philippines: the balangay boat"), "BOR": ("bird", "Borneo and the Moluccas: hornbill"), "PNN": ("ship", "Malay coast: prahu"), "PLN": ("bow_arrow", "Plains peoples: bow and arrows"),
    "PNG": ("bird", "Papua: bird of paradise"), "FMS": ("snake", "Taiwan Austronesians: the hundred-pacer snake of the Paiwan"), "PTG": ("sun_cross", "Mapuche: the cross-in-circle of the kultrun drum"),
    "PUE": ("spiral", "Puebloan: spiral petroglyphs"), "RWD": ("bull_head", "Rwanda: cattle kingdom"), "RYK": ("ship", "Ryukyu: maritime trading kingdom"), "CHZ": ("ship", "Chuzan: maritime trading kingdom"),
    "RYU": ("ship", "Ryukyu: maritime trading kingdom"), "SDA": ("tree", "Arborea: the eradicated tree"), "SEG": ("horse", "Segou: Bamana cavalry"), "SHL": ("horse", "Hausa and Nupe: cavalry"),
    "SIB": ("tree", "Siberia: taiga"), "SKT": ("wheel8", "Sukhothai: Buddhist kingdom"), "SMO": ("trident", "Smolensk: the Rurikid trident"), "SON": ("horseman", "Songhai: cavalry empire"),
    "SRV": ("snake", "Srivijaya: naga"), "SSD": ("bull_head", "Nilotic peoples: cattle"), "NIL": ("bull_head", "Nubian and Nilotic peoples: cattle"), "SAF": ("bull_head", "Southern African peoples: cattle"), "XSAF": ("bull_head", "Southern African peoples: cattle"),
    "SWH": ("ship", "Swahili coast: dhows"), "TAI": ("spiral", "Taino: zemi spiral"), "TDR": ("bird", "Tidore: bird of paradise"), "TRN": ("bird", "Ternate: bird of paradise"),
    "TUP": ("bird", "Tupi-Guarani: feathered headdress"), "WDL": ("tree", "Woodland peoples: the Great Tree of Peace (Haudenosaunee)"), "XIA": ("wheel8", "Western Xia: Buddhist state"),
    "ZAG": ("cross_potent", "Zagwe: the rock-hewn cross of Lalibela"), "AXM": ("cross_potent", "Aksum: Ethiopian cross"), "GUL": ("tree", "Guinea forest peoples: forest"), "CAF": ("tree", "Central African forest peoples: forest"),
    "SAH": ("scimitar", "Tuareg: takoba sword"), "TUA": ("scimitar", "Tuareg: takoba sword"), "TMB": ("scimitar", "Tuareg: takoba sword"), "ETR": ("fleur", "Etruria: Bourbon lilies"),
    "STY": ("leopard", "Styria: the Styrian panther"), "VLK": ("cross_pattee", "Vlach knezates: Orthodox cross"), "MIC": ("ship", "Micronesian states: canoe"), "CRB": ("palm", "Caribbean states: palm"),
    "ELD": ("tugh", "Turkic atabegs: horsetail standard"), "ZEN": ("tugh", "Turkic atabegs: horsetail standard"), "ART": ("bow_arrow", "Turkic beylik: Oghuz bow and arrow"), "AYD": ("bow_arrow", "Turkic beylik: Oghuz bow and arrow"),
    "KAR": ("bow_arrow", "Turkic beylik: Oghuz bow and arrow"), "KRM": ("bow_arrow", "Turkic beylik: Oghuz bow and arrow"), "SHA": ("bow_arrow", "Turkic beylik: Oghuz bow and arrow"), "VBG": ("horse", "Volga Bulgaria: steppe horsemen"), "VOB": ("horse", "Volga Bulgaria: steppe horsemen"),
    "TKM": ("tugh", "Turkmen: horsetail standard"), "MGT": ("tugh", "Mongol tribes: horsetail standard"), "JUR": ("bow_arrow", "Jurchen: archers"), "JIN": ("dragon", "Jin: imperial dragon"),
    "DVT": ("dragon", "Dai Viet: the Ly dragon"), "DAI": ("dragon", "Dai Viet: imperial dragon"), "VIE": ("dragon", "Dai Viet: imperial dragon"), "TRI": ("dragon", "Dai Viet: imperial dragon"),
    "MAT": ("scimitar", "Mataram: keris"), "KHT": ("crescent", "Khattabid: Muslim emirate"), "HAI": ("lion", "Hainaut: the lion of Flanders and Hainaut"),
}


def _hash(*parts: str) -> int:
    return int(hashlib.sha1("|".join(parts).encode()).hexdigest()[:8], 16)


def _hex(rgb):
    return "#%02x%02x%02x" % tuple(int(round(c * 255)) for c in rgb)


def _rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def _shade(h, dl=0.0, dh=0.0):
    r, g, b = _rgb(h)
    hh, l, s = colorsys.rgb_to_hls(r, g, b)
    return _hex(colorsys.hls_to_rgb((hh + dh) % 1.0, min(0.95, max(0.06, l + dl)), s))


def _lum(h):
    r, g, b = _rgb(h)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def deepen(h):
    r, g, b = _rgb(h)
    hh, l, s = colorsys.rgb_to_hls(r, g, b)
    return _hex(colorsys.hls_to_rgb(hh, min(l, 0.46), min(1.0, s * 1.1)))


def pool_for(religion, culture, steppe):
    if steppe:
        return "steppe"
    if culture in ("native_american", "latin_american", "native"):
        return "native"
    if culture == "oceanian":
        return "oceanian"
    if culture == "african":
        return "muslim" if religion in ("sunni", "shia") else ("christian" if religion in ("orthodox", "catholic") else "african")
    if religion in ("catholic", "orthodox", "protestant"):
        return "christian"
    if religion in ("sunni", "shia"):
        return "muslim_turkic" if culture == "turkic" else "muslim"
    if religion == "buddhist" and culture in ("southeast_asian", "indic"):
        return "buddhist_sea"
    if religion in ("hindu", "buddhist") or culture == "indic":
        return "indic"
    if culture in ("sinic", "japonic"):
        return "sinic"
    if religion in ("pagan", "tengri"):
        return "pagan"
    return "default"


def layout(field, charge, style):
    """Ops for a field with a central charge; every style keeps the charge on a contrasting ground."""
    dark = _lum(field) < 0.62
    ink = "#f3e6b8" if dark else "#241d17"
    gold = "#e6b93a" if dark else "#241d17"
    trim = _shade(field, 0.26 if dark else -0.3)
    alt = _shade(field, 0.13 if dark else -0.14, dh=0.04)
    c = ink if charge.startswith("cross") else gold
    if style == 0:   # bordure + charge
        return [["f", field], ["border", trim, 0.07], ["ch", charge, 0.5, 0.5, 0.6, c, ink]]
    if style == 1:   # per fess with a roundel behind the charge
        return [["f", field], ["fess", alt, 0.5, 1.0], ["circ", trim, 0.5, 0.5, 0.36], ["ch", charge, 0.5, 0.5, 0.5, ink if dark else "#f3e6b8", c]]
    if style == 2:   # per pale with a ringed roundel
        return [["f", field], ["pale", alt, 0.5, 1.0], ["border", trim, 0.05], ["circ", field, 0.5, 0.5, 0.34], ["ring", gold, 0.5, 0.5, 0.34, 0.025], ["ch", charge, 0.5, 0.5, 0.46, c, ink]]
    if style == 3:   # saltire behind a ringed roundel
        return [["f", field], ["x", alt, 0.2], ["circ", field, 0.5, 0.5, 0.34], ["ring", trim, 0.5, 0.5, 0.34, 0.03], ["ch", charge, 0.5, 0.5, 0.46, c, ink]]
    if style == 4:   # chief and base bands
        return [["f", field], ["fess", alt, 0.0, 0.14], ["fess", alt, 0.86, 1.0], ["ch", charge, 0.5, 0.5, 0.6, c, ink]]
    return [["f", field], ["bend", alt, 0.3], ["circ", field, 0.5, 0.5, 0.33], ["ring", gold, 0.5, 0.5, 0.33, 0.025], ["ch", charge, 0.5, 0.5, 0.44, c, ink]]


def make(tag, name, color, religion, culture, steppe=False):
    field = deepen(color)
    themed = THEMED.get(tag)
    pool_name = pool_for(religion, culture, steppe)
    if themed is not None:
        charge, why = themed
        kind, conf, prefix = "heraldic_approx", "low", "em"
        note = "Conventional emblem (%s) on the country colour; no flag is attested. Field division generated." % why
    else:
        pool = POOLS[pool_name]
        charge = pool[_hash(tag, name) % len(pool)]
        kind, conf, prefix = "generic", "none", "gn"
        note = "Generated emblem (%s) from the %s pool; no flag or arms are known for this polity." % (charge, pool_name)
    style = _hash(tag, "layout") % 6
    fid = "%s_%s_%d_%s" % (prefix, charge, style, field[1:])
    if fid not in FLAGS:
        F(fid, kind, "Emblem banner (%s)" % charge, layout(field, charge, style), note, conf)
    return fid
