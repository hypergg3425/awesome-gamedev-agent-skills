#!/usr/bin/env python3
"""Replaces generic placeholder polity names in data/scenarios/*.json by specific, period-appropriate ones (EN+TR, name + short).

RENAMES[tag] = [(year_from, year_to, en, tr, short_en, short_tr), ...]; the entry whose window contains the scenario start year is applied.
Prints a before -> after table (used for docs/NAMES_AUDIT.md section R). Run: python3 tools/names/rename_polities.py [--dry]
"""
import glob, json, os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
A, B, C = (0, 1299), (1300, 1599), (1600, 1899)
R = {}


def r(tag, win, en, tr, sen=None, str_=None):
    R.setdefault(tag, []).append((win[0], win[1], en, tr, sen or en, str_ or tr))


r("ARC", A, "Thule Inuit and Dorset remnants", "Thule İnuitleri ve Dorset kalıntıları", "Thule Inuit", "Thule İnuitleri")
r("ARC", B, "Thule Inuit nations of the Arctic", "Kuzey Kutbu'nun Thule İnuit ulusları", "Inuit", "İnuitler")
r("ARC", C, "Inuit and Aleut nations", "İnuit ve Aleut ulusları", "Inuit", "İnuitler")
r("CAF", A, "Bantu and Twa chiefdoms of the Congo basin", "Kongo havzasının Bantu ve Tva reislikleri", "Congo basin chiefdoms", "Kongo havzası reislikleri")
r("CAF", B, "Kongo, Luba and Lunda chiefdoms (Congo basin)", "Kongo, Luba ve Lunda reislikleri (Kongo havzası)", "Congo basin chiefdoms", "Kongo havzası reislikleri")
r("CAF", C, "Luba, Lunda, Kuba and Zande kingdoms", "Luba, Lunda, Kuba ve Zande krallıkları", "Congo basin kingdoms", "Kongo havzası krallıkları")
r("GUL", A, "Akan and Guinea forest chiefdoms", "Akan ve Gine ormanı reislikleri", "Akan chiefdoms", "Akan reislikleri")
r("GUL", B, "Akan (Bono) and Guinea coast chiefdoms", "Akan (Bono) ve Gine kıyısı reislikleri", "Akan chiefdoms", "Akan reislikleri")
r("GUL", C, "Akan, Fante, Ga and Ewe states of the Guinea coast", "Gine kıyısının Akan, Fante, Ga ve Ewe devletleri", "Guinea coast states", "Gine kıyısı devletleri")
r("SHL", A, "Hausa city-states and Nupe chiefdoms", "Hausa şehir devletleri ve Nupe reislikleri", "Hausa and Nupe", "Hausa ve Nupe")
r("SHL", B, "Hausa city-states (Kano, Katsina) and Nupe", "Hausa şehir devletleri (Kano, Katsina) ve Nupe", "Hausa and Nupe", "Hausa ve Nupe")
r("SHL", C, "Hausa states (Kano, Katsina, Gobir), Nupe and Borgu", "Hausa devletleri (Kano, Katsina, Gobir), Nupe ve Borgu", "Hausa states", "Hausa devletleri")
r("SSD", A, "Dinka, Nuer and Shilluk pastoralists (Upper Nile)", "Dinka, Nuer ve Şilluk çobanları (Yukarı Nil)", "Upper Nile pastoralists", "Yukarı Nil çobanları")
r("SSD", B, "Dinka, Nuer and Luo pastoralists", "Dinka, Nuer ve Luo çobanları", "Nilotic pastoralists", "Nilotik çobanlar")
r("SSD", C, "Shilluk Kingdom and Dinka and Nuer pastoralists", "Şilluk Krallığı ile Dinka ve Nuer çobanları", "Shilluk and Dinka", "Şilluk ve Dinka")
r("SWH", A, "Swahili coast towns (Kilwa, Mombasa) and Eastern Bantu chiefdoms", "Svahili kıyı kentleri (Kilwa, Mombasa) ve Doğu Bantu reislikleri", "Swahili coast", "Svahili kıyısı")
r("SWH", B, "Swahili city-states (Kilwa, Mombasa, Malindi) and Eastern Bantu chiefdoms", "Svahili şehir devletleri (Kilwa, Mombasa, Malindi) ve Doğu Bantu reislikleri", "Swahili coast", "Svahili kıyısı")
r("SWH", C, "Swahili city-states (Mombasa, Lamu, Zanzibar) and Nyamwezi chiefdoms", "Svahili şehir devletleri (Mombasa, Lamu, Zanzibar) ve Nyamwezi reislikleri", "Swahili coast", "Svahili kıyısı")
r("SOMA", (0, 1899), "Somali and Afar clans (Horn of Africa)", "Somali ve Afar klanları (Afrika Boynuzu)", "Somali and Afar", "Somali ve Afar")
r("SAF", A, "Khoikhoi, San and early Bantu farmers of southern Africa", "Güney Afrika'nın Khoykhoy, San ve erken Bantu çiftçileri", "Khoikhoi and San", "Khoykhoy ve San")
r("SAF", B, "Khoikhoi and San bands and Nguni chiefdoms", "Khoykhoy ve San toplulukları ile Nguni reislikleri", "Khoikhoi and Nguni", "Khoykhoy ve Nguni")
r("SAF", (1600, 1829), "Khoikhoi, San, Xhosa and Sotho-Tswana chiefdoms", "Khoykhoy, San, Xhosa ve Sotho-Tswana reislikleri", "Xhosa and Sotho-Tswana", "Xhosa ve Sotho-Tswana")
r("SAF", (1830, 1899), "Xhosa, Sotho-Tswana and Swazi chiefdoms", "Xhosa, Sotho-Tswana ve Svazi reislikleri", "Xhosa and Sotho-Tswana", "Xhosa ve Sotho-Tswana")
r("XSAF", B, "Khoikhoi and San bands and Nguni chiefdoms", "Khoykhoy ve San toplulukları ile Nguni reislikleri", "Khoikhoi and Nguni", "Khoykhoy ve Nguni")
r("MDG", A, "Early Malagasy chiefdoms", "Erken Madagaskar reislikleri", "Malagasy chiefdoms", "Madagaskar reislikleri")
r("MDG", B, "Malagasy chiefdoms and Swahili trading posts", "Madagaskar reislikleri ve Svahili ticaret karakolları", "Malagasy chiefdoms", "Madagaskar reislikleri")
r("MDG", C, "Merina, Sakalava and Betsimisaraka kingdoms", "Merina, Sakalava ve Betsimisaraka krallıkları", "Malagasy kingdoms", "Madagaskar krallıkları")
r("NJD", A, "Najd tribes (Banu Kilab, Banu Uqayl and Banu Tamim)", "Necid kabileleri (Benî Kilâb, Benî Ukayl ve Benî Temîm)", "Najd tribes", "Necid kabileleri")
r("NJD", B, "Najd tribes (Banu Tamim, Banu Kilab and Anazzah)", "Necid kabileleri (Benî Temîm, Benî Kilâb ve Anaze)", "Najd tribes", "Necid kabileleri")
r("NIL", B, "Dotawo (late Makuria) and Nilotic pastoralists", "Dotavo (geç Makurya) ve Nilotik çobanlar", "Dotawo and Nilotes", "Dotavo ve Nilotlar")
r("SIB", A, "Samoyed, Evenki and Paleo-Siberian tribes", "Samoyed, Evenki ve Paleo-Sibirya boyları", "Siberian tribes", "Sibirya boyları")
r("SIB", B, "Sakha (Yakut), Evenki and Paleo-Siberian tribes", "Saha (Yakut), Evenki ve Paleo-Sibirya boyları", "Siberian tribes", "Sibirya boyları")
r("URL", A, "Khanty, Mansi and Samoyed tribes", "Hanti, Mansi ve Samoyed boyları", "Khanty and Mansi", "Hantı ve Mansiler")
r("PMR", A, "Pomeranian Slavs (Wolin and Szczecin)", "Pomeranyalı Slavlar (Wolin ve Stettin)", "Pomeranians", "Pomeranyalılar")
r("LTT", A, "Lithuanian lands (Aukstaitija and Samogitia)", "Litvanya toprakları (Aukštaitija ve Žemaitija)", "Lithuanians", "Litvanlar")
r("FNN", A, "Tavastian, Finnish and Karelian lands", "Hämeli, Fin ve Karelya toprakları", "Finns and Karelians", "Finler ve Karelyalılar")
r("SAM", B, "Sapmi (Sami lands)", "Sápmi (Sami toprakları)", "Sami", "Samiler")
r("MSO", A, "Mississippian chiefdoms (Cahokia and neighbours)", "Mississippi kültürü reislikleri (Cahokia ve komşuları)", "Mississippians", "Mississippi reislikleri")
r("MSO", (1300, 1449), "Late Mississippian chiefdoms (Moundville, Etowah, Cahokia remnants)", "Geç Mississippi reislikleri (Moundville, Etowah, Cahokia kalıntıları)", "Late Mississippians", "Geç Mississippi reislikleri")
r("MSO", (1450, 1599), "Mississippian chiefdoms (Coosa, Apalachee, Calusa)", "Mississippi reislikleri (Coosa, Apalaçi, Kalusa)", "Mississippian chiefdoms", "Mississippi reislikleri")
r("PUE", A, "Ancestral Puebloans and Hohokam (Chaco decline, Mesa Verde)", "Atasal Pueblolar ve Hohokam (Chaco'nun gerileyişi, Mesa Verde)", "Puebloans and Hohokam", "Pueblolar ve Hohokam")
r("PUE", B, "Pueblo villages (Hopi, Zuni, Rio Grande) and Piman farmers", "Pueblo köyleri (Hopi, Zuni, Rio Grande) ve Pima çiftçileri", "Pueblo villages", "Pueblo köyleri")
r("PLN", A, "Plains Village and Fremont farmers (Caddoan, Siouan)", "Ova Köyü ve Fremont çiftçileri (Kado, Siu)", "Plains villagers", "Ova köylüleri")
r("PLN", B, "Plains and Great Basin nations (Caddoan, Siouan, Shoshone)", "Ovalar ve Büyük Havza ulusları (Kado, Siu, Şoşon)", "Plains nations", "Ova ulusları")
r("PLN", C, "Plains and Great Basin nations (Lakota, Comanche, Shoshone)", "Ovalar ve Büyük Havza ulusları (Lakota, Komançi, Şoşon)", "Plains nations", "Ova ulusları")
r("PAC", (0, 1899), "Pacific coast nations (Tlingit, Coast Salish, Chumash)", "Pasifik kıyısı ulusları (Tlingit, Sahil Salişleri, Çumaş)", "Pacific coast nations", "Pasifik kıyısı ulusları")
r("WDL", (0, 1449), "Iroquoian and Algonquian nations of the Eastern Woodlands", "Doğu Ormanlıklarının Irokua ve Algonkin ulusları", "Woodland nations", "Ormanlık ulusları")
r("WDL", (1450, 1599), "Haudenosaunee (Iroquois) Confederacy and Algonquian nations", "Haudenosaunee (Irokua) Konfederasyonu ve Algonkin ulusları", "Haudenosaunee", "Haudenosaunee")
r("WDL", C, "Haudenosaunee (Six Nations), Algonquian and Shawnee nations", "Haudenosaunee (Altı Ulus), Algonkin ve Şavni ulusları", "Haudenosaunee", "Haudenosaunee")
r("ISM", B, "Isthmian chiefdoms (Chorotega, Nicoya, Cocle)", "İstmus reislikleri (Çorotega, Nikoya, Koklé)", "Isthmian chiefdoms", "İstmus reislikleri")
r("ISM", A, "Isthmian chiefdoms (Chorotega, Nicoya, Cocle)", "İstmus reislikleri (Çorotega, Nikoya, Koklé)", "Isthmian chiefdoms", "İstmus reislikleri")
r("TAI", B, "Taino chiefdoms (cacicazgos) of the Antilles", "Antiller'in Taino reislikleri (kasikazgolar)", "Taino chiefdoms", "Taino reislikleri")
r("TAI", (1500, 1599), "Taino, Lucayan and Kalinago chiefdoms", "Taino, Lucayan ve Kalinago reislikleri", "Taino and Kalinago", "Taino ve Kalinago")
r("AND", A, "Chimu and post-Tiwanaku Andean chiefdoms", "Chimu ve Tiwanaku sonrası And reislikleri", "Chimu and Andean chiefdoms", "Chimu ve And reislikleri")
r("AND", B, "Andean kingdoms (Chimu, Chachapoya, Colla)", "And krallıkları (Chimu, Çaçapoya, Kolla)", "Andean kingdoms", "And krallıkları")
r("AMZ", (0, 1599), "Amazonian and Orinoco chiefdoms (Marajoara, Omagua)", "Amazon ve Orinoko reislikleri (Marajoara, Omagua)", "Amazonian chiefdoms", "Amazon reislikleri")
r("TUP", (0, 1599), "Tupi-Guarani, Charrua and Querandi nations", "Tupi-Guarani, Çarrua ve Kerandi ulusları", "Tupi-Guarani", "Tupi-Guarani")
r("PTG", (0, 1599), "Mapuche (Wallmapu) and Tehuelche nations", "Mapuçe (Wallmapu) ve Tehuelçe ulusları", "Mapuche and Tehuelche", "Mapuçe ve Tehuelçe")
r("PNG", (0, 1899), "Papuan highland clans and Melanesian chiefdoms", "Papua yayla klanları ve Melanezya reislikleri", "Papuan and Melanesian clans", "Papua ve Melanezya klanları")
r("MCR", A, "Polynesian and Micronesian chiefdoms (Tonga, Samoa, Pohnpei)", "Polinezya ve Mikronezya reislikleri (Tonga, Samoa, Pohnpei)", "Pacific chiefdoms", "Pasifik reislikleri")
r("MCR", B, "Polynesian and Micronesian chiefdoms (Tu'i Tonga, Pohnpei, Hawai'i)", "Polinezya ve Mikronezya reislikleri (Tu'i Tonga, Pohnpei, Hawai'i)", "Pacific chiefdoms", "Pasifik reislikleri")
r("MCR", C, "Hawaiian, Tahitian and Tongan chiefdoms", "Hawai, Tahiti ve Tonga reislikleri", "Pacific chiefdoms", "Pasifik reislikleri")
r("FMS", (0, 1899), "Formosan Austronesian nations (Siraya, Paiwan, Atayal)", "Formosa Avustronezya ulusları (Siraya, Paiwan, Atayal)", "Formosan nations", "Formosa ulusları")
r("MAO", (0, 1899), "Maori iwi of Aotearoa", "Aotearoa'nın Maori iwileri", "Maori", "Maori")
r("HIM", A, "Himalayan principalities (Khasa, Newar, Tibetan border lords)", "Himalaya beylikleri (Khasa, Newar, Tibet sınır beyleri)", "Himalayan principalities", "Himalaya beylikleri")
r("NPL", A, "Himalayan principalities (Khasa, Newar, Tibetan border lords)", "Himalaya beylikleri (Khasa, Newar, Tibet sınır beyleri)", "Himalayan principalities", "Himalaya beylikleri")
r("HIM", B, "Malla kingdoms of the Kathmandu valley and Himalayan valleys", "Katmandu vadisinin Malla krallıkları ve Himalaya vadileri", "Malla kingdoms", "Malla krallıkları")
r("HIM", (1600, 1829), "Gorkha Kingdom and Himalayan valleys", "Gorkha Krallığı ve Himalaya vadileri", "Gorkha", "Gorkha")
r("HIM", (1830, 1899), "Kingdom of Nepal and Druk Yul (Bhutan)", "Nepal Krallığı ve Druk Yul (Butan)", "Nepal and Bhutan", "Nepal ve Butan")
r("PHI", (0, 1520), "Barangay polities (Tondo, Butuan, Cebu)", "Barangay devletçikleri (Tondo, Butuan, Cebu)", "Barangays", "Barangaylar")
r("AIN", A, "Emishi and Ainu of Ezo", "Ezo'nun Emişi ve Aynuları", "Emishi and Ainu", "Emişi ve Aynular")
r("AIN", (1300, 1899), "Ainu of Ezo (Hokkaido)", "Ezo Aynuları (Hokkaido)", "Ainu", "Aynular")
r("UNS", (0, 1899), "Uninhabited islands", "Issız adalar", "Uninhabited islands", "Issız adalar")
R["NPL"] += []


GENERIC = re.compile(r"Peoples|Tribes|Settlers|Chiefdoms|Valleys|Barangay|Uninhabited|Nilotic|Swahili Coast Towns|Peoples of")


def apply(dry):
    rows = []
    for f in sorted(glob.glob(os.path.join(ROOT, "data/scenarios/*.json"))):
        txt = open(f, encoding="utf-8").read()
        d = json.loads(txt)
        year = int(d["start"]["year"])
        sid = os.path.basename(f)[:-5]
        for tag, c in d["countries"].items():
            ent = next((x for x in R.get(tag, []) if x[0] <= year <= x[1]), None)
            if ent is None or not GENERIC.search(c["name"]["en"]):
                continue   # tags are reused for different polities across scenarios: only touch generic placeholders
            en, tr, sen, st = ent[2:]
            old = (c["name"]["en"], c["name"]["tr"])
            if old == (en, tr) and c["short"]["en"] == sen:
                continue
            rows.append((sid, tag, old[0], old[1], en, tr))
            q = r'"%s":\{"name"\s*:\s*\{"en"\s*:\s*)"(?:[^"\\]|\\.)*"(\s*,\s*"tr"\s*:\s*)"(?:[^"\\]|\\.)*"(\}\s*,\s*"short"\s*:\s*\{"en"\s*:\s*)"(?:[^"\\]|\\.)*"(\s*,\s*"tr"\s*:\s*)"(?:[^"\\]|\\.)*"' % re.escape(tag)
            js = lambda t: json.dumps(t, ensure_ascii=False)
            m = re.search(r'(\n\s*"%s":\{"name"\s*:\s*\{"en"\s*:\s*)' % re.escape(tag) + q[len('"%s":\\{"name"\\s*:\\s*\\{"en"\\s*:\\s*)' % re.escape(tag)):], txt)
            assert m, (sid, tag)
            txt = txt[:m.start()] + m.group(1) + js(en) + m.group(2) + js(tr) + m.group(3) + js(sen) + m.group(4) + js(st) + txt[m.end():]
        if not dry:
            json.loads(txt)
            open(f, "w", encoding="utf-8").write(txt)
    return rows


if __name__ == "__main__":
    rows = apply("--dry" in sys.argv)
    for row in rows:
        print("| %s | %s | %s / %s | %s / %s |" % row)
    print(len(rows), "country names replaced", file=sys.stderr)
