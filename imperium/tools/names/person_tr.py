#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Builds data/names/person_tr.json: canonical English ruler / heir / dynasty strings -> Turkish display form.

Ruler names in scenario data are single English strings that carry their own title ("President Donald Trump",
"PM Keir Starmer (King Charles III)").  The game keeps those strings in the save state and translates them at
display time with Loc.person(), which looks the string up in this table.  Entries come from
  1. OVERRIDES: hand-written historical Turkish spellings (Kılıç Arslan, Selahaddin Eyyubi, II. Mehmed ...),
  2. rules: title words, regnal numerals ("Charles III" -> "III. Charles"), epithets, "of Place" and
     descriptive parentheses, Turkish orthography of common Arabic/Persian/Turkic name parts.
Run: python3 tools/names/person_tr.py   (reads data/scenarios/*.json and the name pools in the GDScript sources)
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

TITLES = [
    ("Supreme Leader", "Dini Lider"), ("General Secretary and President", "Genel Sekreter ve Cumhurbaşkanı"),
    ("General Secretary", "Genel Sekreter"), ("Senior General", "Kıdemli General"), ("Field Marshal", "Mareşal"),
    ("Interim President", "Geçici Cumhurbaşkanı"), ("Provisional President", "Geçici Cumhurbaşkanı"),
    ("Interim PM", "Geçici Başbakan"), ("Acting PM", "Başbakan Vekili"), ("Chief Adviser", "Baş Danışman"),
    ("Grand Duchess", "Büyük Düşes"), ("Grand Duke", "Büyük Dük"), ("Crown Princess", "Veliaht Prenses"),
    ("Crown Prince", "Veliaht Prens"), ("President", "Cumhurbaşkanı"), ("Prime Minister", "Başbakan"),
    ("Premier", "Başbakan"), ("PM", "Başbakan"), ("Chancellor", "Şansölye"), ("Taoiseach", "Başbakan"),
    ("Emperor", "İmparator"), ("Empress", "İmparatoriçe"), ("King", "Kral"), ("Queen", "Kraliçe"),
    ("Archduke", "Arşidük"), ("Prince", "Prens"), ("Princess", "Prenses"), ("Duke", "Dük"),
    ("Sultan", "Sultan"), ("Emir", "Emir"), ("Sheikh", "Şeyh"), ("Khedive", "Hidiv"), ("Rajah", "Raca"),
    ("Viceroy", "Genel Vali"), ("Governor", "Vali"), ("Doge", "Doge"), ("Asantehene", "Asantehene"),
    ("Gen.", "Gen."), ("General", "General"), ("Col.", "Albay"), ("Capt.", "Yüzbaşı"), ("Imam", "İmam"),
    ("Tsar", "Çar"), ("Tsarevich", "Çareviç"), ("Lord", "Lord"), ("Captains of the People", "Halk Kaptanları"),
    ("Federal Council", "Federal Konsey"), ("Landammann", "Landammann"),
]
TITLE_WORDS = {t[0] for t in TITLES} | {"Prince", "Duke", "Dauphin", "Archbishop", "Bishop", "Pope"}

# descriptive phrases, longest first (applied to the whole string before everything else)
PHRASES = [
    ("name uncertain", "isim belirsiz"), ("name not securely attested", "ismi kesin belgelenmemiş"),
    ("name not attested", "ismi belgelenmemiş"), ("names legendary", "isimler efsanevi"),
    ("legendary names only", "yalnızca efsanevi isimler"), ("names unrecorded", "isimler kayıtlı değil"),
    ("name unrecorded here", "ismi burada kayıtlı değil"), ("names uncertain", "isimler belirsiz"),
    ("names unknown", "isimler bilinmiyor"), ("unnamed", "isimsiz"), ("approximate", "yaklaşık"),
    ("caretaker government", "geçici hükûmet"), ("caretaker", "geçici"), ("rotating office", "dönüşümlü makam"),
    ("rotating forum chair", "dönüşümlü forum başkanı"), ("rotating chair", "dönüşümlü başkan"),
    ("rotating Agong", "dönüşümlü Agong"), ("biennial office", "iki yıllık makam"), ("annual", "yıllık"),
    ("office", "makam"), ("outgoing", "görevi bırakan"), ("under a regency", "naiplik altında"),
    ("under regency", "naiplik altında"), ("regent for", "naip:"), ("regent", "naip"), ("Regent", "Naip"), ("minor", "reşit değil"),
    ("a minor", "reşit değil"), ("interim", "geçici"), ("de facto", "fiilî"), ("military transition", "askerî geçiş"),
    ("military-led government", "askerî yönetim"), ("took office Dec 2025", "Aralık 2025'te göreve başladı"),
    ("successor takes office Mar 2026", "halefi Mart 2026'da göreve başlayacak"),
    ("Zhelyazkov government resigned Dec 2025", "Jelyazkov hükûmeti Aralık 2025'te istifa etti"),
    ("died Dec 1913", "Aralık 1913'te öldü"), ("died 1789", "1789'da öldü"), ("a prisoner of the Army", "Ordu'nun tutsağı"),
    ("personal union", "kişisel birlik"), ("captive at Hattin", "Hattin'de esir"), ("ill", "hasta"),
    ("future", "müstakbel"), ("the future", "müstakbel"), ("sovereign", "egemen"), ("nominal", "nominal"),
    ("puppet of the warlords", "savaş beylerinin kuklası"), ("with the 5th Dalai Lama", "5. Dalay Lama ile birlikte"),
    ("blind, at Delhi", "kör, Delhi'de"), ("absent", "mevcut değil"), ("US-backed", "ABD destekli"),
    ("leadership disputed", "liderlik tartışmalı"), ("Venezuelan executive", "Venezuela yönetimi"),
    ("Government of National Defence", "Ulusal Savunma Hükûmeti"), ("Engager leader", "Engager lideri"),
    ("with Yashwant Rao Holkar in arms", "Yeşvant Rao Holkar silah başında"), ("governs", "yönetiyor"),
    ("govern", "yönetiyor"), ("counsels", "danışmanlık ediyor"), ("lieutenant for", "vekili:"),
    ("under the influence of", "etkisi altında"), ("under the Duke of Albany", "Albany Dükü'nün vesayetinde"),
    ("under the", "altında"), ("with Dukes", "Dükler"), ("with", "ile"), ("and", "ve"), ("elders", "ihtiyarlar"),
    ("and chieftains", "ve reisler"), ("chieftains", "reisler"), ("chiefs", "reisler"), ("chief", "reis"),
    ("tribal", "kabile"), ("Tribal", "Kabile"), ("khans", "hanlar"), ("shaykhs", "şeyhler"), ("kings", "krallar"),
    ("lords", "beyler"), ("councils", "konseyler"), ("council", "konsey"), ("Council", "Konsey"),
    ("consuls", "konsüller"), ("Consuls", "Konsüller"), ("Consular", "Konsüler"), ("Senate", "Senato"),
    ("Chiefs", "Reisler"), ("Local", "Yerel"), ("Regional", "Bölgesel"), ("monasteries", "manastırlar"),
    ("Island leaders", "Ada liderleri"), ("Lawspeaker", "Yasa Okuyucusu"), ("Posadnik", "Posadnik"),
    ("the veche", "veçe"), ("veche", "veçe"), ("council", "konsey"), ("Presidency", "Başkanlık Konseyi"),
    ("Transitional Presidential Council", "Geçiş Başkanlık Konseyi"),
    ("Presidential Leadership Council", "Başkanlık Liderlik Konseyi"),
    ("Supreme Council of the Confederation", "Konfederasyon Yüksek Konseyi"),
    ("commanding in Ulster", "Ulster'da komuta ediyor"), ("Federal Diet", "Federal Diyet"),
    ("envoy", "elçi"), ("Archbishop of Gniezno", "Gniezno Başpiskoposu"), ("Interrex", "Interrex"),
    ("Elector-Archbishop of Mainz", "Mainz Seçici Başpiskoposu"), ("Elector Palatine", "Palatinate Seçicisi"),
    ("Elector", "Seçici"), ("Archbishop", "Başpiskopos"), ("Grand Pensionary", "Büyük Pensiyoner"),
    ("Stadtholder", "Stadtholder"), ("Lord Lieutenant", "Lord Vekili"), ("Lieutenant-General", "Korgeneral"),
     ("Dowager", "Dul Kraliçe"), ("Duchess of", ""), ("Prince of Wales", "Galler Prensi"),
    ("Prince of Orange", "Orange Prensi"), ("Princess of Orange", "Orange Prensesi"), ("Prince of Asturias", "Asturias Prensi"),
    ("Princess of Asturias", "Asturias Prensesi"), ("Prince of Brazil", "Brezilya Prensi"),
    ("Prince Regent of Portugal", "Portekiz Prens Naibi"), ("Prince Regent", "Prens Naip"), ("Crown Prince Regent", "Veliaht Prens Naip"),
    ("Duke of Calabria", "Calabria Dükü"), ("Duke of Brabant", "Brabant Düşesi"), ("Duchess of Brabant", "Brabant Düşesi"),
    ("Duke of Anjou", "Anjou Dükü"), ("Duke of Hamilton", "Hamilton Dükü"), ("Dauphin", "Dofen"),
    ("Holy Roman Emperor", "Kutsal Roma İmparatoru"), ("Emperor-elect", "seçilmiş İmparator"), ("Emperor of", "İmparatoru:"),
    ("of the Confederation", "Konfederasyon"), ("Lord of Tyre", "Sur Lordu"), ("Lord Rhys", "Lord Rhys"),
    ("Viceroy for", "Naib:"), ("Governor for", "Vali:"),
    ("as Grand Duke", "Büyük Dük olarak"), ("as Governor-General", "Genel Vali olarak"),
    ("Dey of Algiers", "Cezayir Beyi"), ("Dey and Janissary agha of Algiers", "Cezayir Beyi ve Yeniçeri Ağası"),
    ("Bey of Tunis", "Tunus Beyi"), ("Emir of Bolghar", "Bulgar Emiri"), ("Emir of Volga Bulgaria", "İdil Bulgaristan Emiri"),
    ("Nasrid Emir of Granada", "Gırnata Nasrî Emiri"), 
]

PLACES = {
    "Russia": "Rusya", "Portugal": "Portekiz", "Castile": "Kastilya", "León": "Leon", "Aragon": "Aragon",
    "Denmark": "Danimarka", "Spain": "İspanya", "Naples": "Napoli", "Sicily": "Sicilya", "Savoy": "Savoya",
    "Bavaria": "Bavyera", "Saxony": "Saksonya", "Austria": "Avusturya", "Prussia": "Prusya", "Hungary": "Macaristan",
    "Bohemia": "Bohemya", "Burgundy": "Burgonya", "Brittany": "Bretanya", "Champagne": "Şampanya",
    "Anjou": "Anjou", "Armenia": "Ermenistan", "Georgia": "Gürcistan", "Cyprus": "Kıbrıs", "Navarre": "Navarra",
    "Sardinia": "Sardinya", "Bosnia": "Bosna", "Wallachia": "Eflak", "Moldavia": "Boğdan", "Joseon": "Çoson",
    "Goryeo": "Koryo", "Kongo": "Kongo", "Granada": "Gırnata", "Toledo": "Toledo", "Ghazna": "Gazne", "Ghor": "Gur",
    "Ifat": "İfat", "Adal": "Adal", "Kilwa": "Kilve", "Kashmir": "Keşmir", "Malacca": "Malakka", "Brunei": "Brunei",
    "Kazan": "Kazan", "Bornu": "Bornu", "Tunis": "Tunus", "Morocco": "Fas", "Brandenburg": "Brandenburg",
    "Lorraine": "Lorraine", "Hainaut": "Hainaut", "Toulouse": "Toulouse", "Antioch": "Antakya", "Orange": "Orange",
    "Aquitaine": "Aquitaine", "Cusco": "Kusko", "Sukhothai": "Sukhothai", "Ava": "Ava", "Pinya": "Pinya",
    "Mainz": "Mainz", "Denmark ": "Danimarka", "Sweden": "İsveç", "Norway": "Norveç", "Poland": "Polonya",
    "Cyprus ": "Kıbrıs", "Tidore": "Tidore", "Westphalia": "Vestfalya", "Mecklenburg-Schwerin": "Mecklenburg-Schwerin",
    "Kartli": "Kartli", "Genoa": "Cenova", "Pisa": "Pisa", "Florence": "Floransa", "Venice": "Venedik", "Milan": "Milano",
    "Lombard League": "Lombard Birliği", "Novgorod": "Novgorod", "Moscow": "Moskova", "Galicia": "Galiçya",
    "Chernigov": "Çernigov", "Greater Poland": "Büyük Polonya", "Hesse-Kassel": "Hessen-Kassel", "Mecklenburg": "Mecklenburg",
    "Württemberg": "Württemberg", "Holstein": "Holstein", "Pomerania": "Pomeranya", "Luxembourg": "Lüksemburg",
    "Kannauj": "Kannauj", "Timbuktu": "Timbuktu", "Gao": "Gao", "Sindh": "Sind", "Cagliari": "Cagliari", "Arborea": "Arborea",
    "Lecce": "Lecce", "Taranto": "Taranto", "Montferrat": "Montferrat", "Brabant": "Brabant", "Styria": "Steiermark",
    "Nevers": "Nevers", "Lusignan": "Lusignan", "Évreux": "Évreux", "Valois": "Valois", "Nordheim": "Nordheim",
    "Habsburg": "Habsburg", "Hanau-Münzenberg": "Hanau-Münzenberg", "Palatinate-Zweibrücken": "Pfalz-Zweibrücken",
    "Brunswick-Wolfenbüttel": "Braunschweig-Wolfenbüttel", "Brunswick": "Braunschweig", "Brandenburg-Ansbach": "Brandenburg-Ansbach",
    "Altenburg": "Altenburg", "Boleslav": "Boleslav", "Basel": "Basel", "Kongo ": "Kongo", "Zimbabwe": "Zimbabve",
    "Janggala": "Janggala", "Panjalu": "Panjalu", "Alania": "Alanya", "Alodia": "Alodia", "Champa": "Çampa", "Dali": "Dali",
    "Takrur": "Takrur", "Kanem": "Kanem", "Sennar": "Sennar", "Pasai": "Pasai", "Wadai": "Vadai", "Srivijaya": "Srivijaya",
    "Sibir": "Sibir", "Brazil": "Brezilya", "Gniezno": "Gniezno", "Zhao": "Zhao", "Western Xia": "Batı Xia", "Jin": "Jin",
    "Song": "Song", "Chūzan": "Çuzan", "Tenochtitlan": "Tenochtitlan", "Azcapotzalco": "Azcapotzalco", "Tula": "Tula",
    "Bogotá": "Bogota", "Ailech": "Ailech", "Hesse": "Hessen", "Duchy": "Dukalık", "Orange ": "Orange",
}

EPITHETS = {
    "the Great": "Büyük", "the Wise": "Bilge", "the Bold": "Cesur", "the Just": "Adil", "the Pious": "Dindar",
    "the Stern": "Sert", "the Fair": "Adaletli", "the Elder": "Yaşlı", "the Younger": "Genç", "the Builder": "Kurucu",
    "the Lion": "Aslan", "the Lionheart": "Aslan Yürekli", "the Magnanimous": "Cömert", "the Blind": "Kör",
    "the Good": "İyi", "the Old": "Yaşlı", "the Tall": "Uzun", "the Lame": "Topal", "the Bearded": "Sakallı",
    "the Victorious": "Muzaffer", "the Bastard": "Piç", "the Fortunate": "Talihli", "the Ceremonious": "Törenci",
    "the Posthumous": "Ölümünden Sonra Doğan", "the Brilliant": "Parlak", "the Grim": "Yavuz", "the White": "Beyaz",
    "the Big Nest": "Büyük Yuva", "the Kalita": "Kalita", "the Bavarian": "Bavyeralı", "the Younger ": "Genç",
    "the Great Elector": "Büyük Seçici", "the Wise ": "Bilge", "the Younger  ": "Genç", "the Lord Rhys": "Lord Rhys",
    "the Blind ": "Kör", "the Hairy": "Tüylü", "the Bearded ": "Sakallı", "the Unready": "Hazırlıksız", "the Conqueror": "Fatih",
}

# Islamic / Turkic / Persian name parts in Turkish orthography
TOKENS = {
    "Muhammad": "Muhammed", "Mohammed": "Muhammed", "Mohammad": "Muhammed", "Mehmed": "Mehmed", "Ahmad": "Ahmed",
    "Ahmed": "Ahmed", "Abdul": "Abdül", "Abdullah": "Abdullah", "Abdulaziz": "Abdülaziz", "Abdulhamid": "Abdülhamid",
    "Abd": "Abd", "Abu": "Ebu", "Abu'l-Ghazi": "Ebülgazi", "Abu'l-Khayr": "Ebülhayr", "Abu'l-Qasim": "Ebülkasım",
    "Husayn": "Hüseyin", "Husain": "Hüseyin", "Hussein": "Hüseyin", "Yusuf": "Yusuf", "Ibrahim": "İbrahim",
    "Ismail": "İsmail", "Isma'il": "İsmail", "Uthman": "Osman", "Umar": "Ömer", "Yahya": "Yahya",
    "Sulayman": "Süleyman", "Suleiman": "Süleyman", "Sulaiman": "Süleyman", "Mansur": "Mansur", "al-Mansur": "el-Mansur",
    "Mahmud": "Mahmud", "Mas'ud": "Mesud", "Murad": "Murad", "Bayezid": "Bayezid", "Selim": "Selim", "Orhan": "Orhan",
    "Shah": "Şah", "Khan": "Han", "Pasha": "Paşa", "Mirza": "Mirza", "Bey": "Bey", "Beg": "Bey", "Qajar": "Kaçar",
    "Safavid": "Safevi", "Durrani": "Dürrani", "Shams": "Şems", "ud-Din": "üddin", "ad-Din": "eddin", "al-Din": "eddin",
    "Ali": "Ali", "Hasan": "Hasan", "Ala": "Alâ", "Ala'": "Alâ", "Alauddin": "Alâeddin", "Tughril": "Tuğrul",
    "Tughluq": "Tuğluk", "Tekish": "Tekiş", "Arslan": "Arslan", "Kilij": "Kılıç", "Kaykhusraw": "Keyhüsrev",
    "Malik-Shah": "Melikşah", "Salah": "Salâh", "Barbarossa": "Barbaros", "Hayreddin": "Hayreddin", "Inan": "İnan", "Pasha,": "Paşa,",
    "Mustafa": "Mustafa", "Umur": "Umur", "Aydın": "Aydın", "Hacı": "Hacı", "Giray": "Giray", "Islam": "İslam",
    "Uzun": "Uzun", "Hilmi": "Hilmi", "Izzeddin": "İzzeddin", "Naser": "Nâsır", "Nasir": "Nâsır", "Muzaffar": "Muzaffer",
    "Mozaffar": "Muzaffer", "Zain-ul-Abidin": "Zeynelabidin", "Jahan": "Cihan", "Jahangir": "Cihangir", "Akbar": "Ekber",
    "Babur": "Babür", "Dara": "Dara", "Shikoh": "Şikoh", "Tahmasp": "Tahmasp", "Abbas": "Abbas", "Karamanli": "Karamanlı",
    "Hammuda": "Hammuda", "Hamid": "Hamid", "Yaqub": "Yakub", "Yaqub-Beg": "Yakub Bey", "Qasim": "Kasım",
    "Salman": "Selman", "Faisal": "Faysal", "Saud": "Suud", "Said": "Said", "Khalifa": "Halife", "Hafez": "Hafız",
    "Tamim": "Temim", "Turki": "Türki", "Haitham": "Haysem", "Bolkiah": "Bolkiah", "bin": "bin", "ibn": "bin",
    "bint": "bint", "Mawlay": "Mevlây", "Moulay": "Mevlây", "Dey": "Dey", "Khedive": "Hidiv", "Qaid": "Kâid",
    "Tamerlane": "Timur", "Timur": "Timur", "Uzbeg": "Özbek", "Özbeg": "Özbek", "Tekle": "Tekle",
}

OVERRIDES = {
    "Kilij Arslan II": "II. Kılıç Arslan", "Kaykhusraw I": "I. Keyhüsrev", "Alp Arslan": "Alp Arslan",
    "Malik-Shah": "Melikşah", "Tughril III": "III. Tuğrul", "Ala al-Din Tekish": "Alâeddin Tekiş",
    "Saladin (Salah ad-Din Yusuf)": "Selahaddin Eyyubi (Salâhaddin Yusuf)", "al-Afdal Ali": "el-Efdal Ali",
    "Mehmed II": "II. Mehmed", "Mehmed IV": "IV. Mehmed", "Mehmed V (CUP triumvirate Enver, Talat, Djemal)": "V. Mehmed Reşad (İttihat ve Terakki üçlüsü: Enver, Talat, Cemal)",
    "Selim I the Grim": "I. Selim (Yavuz)", "Selim III": "III. Selim", "Bayezid": "Bayezid", "Suleiman": "Süleyman",
    "Suleiman Pasha": "Süleyman Paşa", "Orhan": "Orhan Gazi", "Abdulaziz": "Abdülaziz", "Abdulhamid II": "II. Abdülhamid",
    "Ibrahim I": "I. İbrahim", "Mustafa (future Mustafa IV)": "Mustafa (müstakbel IV. Mustafa)",
    "Yusuf Izzeddin": "Yusuf İzzeddin", "Hayreddin Barbarossa": "Barbaros Hayreddin Paşa",
    "İbrahim Bey of Karaman": "Karamanlı İbrahim Bey", "Umur Bey of Aydın": "Aydınlı Umur Bey",
    "Hacı I Giray": "I. Hacı Giray", "Mehmed I Giray": "I. Mehmed Giray", "Islam III Giray": "III. İslam Giray",
    "Uzun Hasan": "Uzun Hasan", "al-Ashraf Inal": "el-Eşref İnal", "an-Nasir Muhammad": "en-Nâsır Muhammed",
    "Muhammad bin Tughluq": "Muhammed bin Tuğluk", "Ibrahim Lodi": "İbrahim Lodi", "Shah Ali Khan": "Şah Ali Han",
    "Jahangir Khan": "Cihangir Han", "Ismail I": "I. İsmail (Şah İsmail)", "Tahmasp": "Tahmasp", "Abbas II": "II. Abbas",
    "Shah Jahan": "Şah Cihan", "Dara Shikoh": "Dara Şikoh", "Shah Alam II": "II. Şah Alem",
    "Shah Alam II (blind, at Delhi)": "II. Şah Alem (kör, Delhi'de)", "Akbar Shah II": "II. Ekber Şah",
    "Babur": "Babür", "Muhammad Ali Pasha": "Kavalalı Mehmed Ali Paşa", "Isma'il Pasha": "İsmail Paşa",
    "Abbas II Hilmi": "II. Abbas Hilmi Paşa", "Khedive Abbas II Hilmi (absent; consul-general Kitchener)": "Hidiv II. Abbas Hilmi Paşa (mevcut değil; başkonsolos Kitchener)",
    "Naser al-Din Shah": "Nâsırüddin Şah", "Mozaffar ad-Din Shah": "Muzafferüddin Şah", "Fath-Ali Shah Qajar": "Feth Ali Şah Kaçar",
    "Agha Mohammad Khan": "Ağa Muhammed Han Kaçar", "Ahmad Shah Qajar": "Ahmed Şah Kaçar", "Muzaffar ad-Din": "Muzafferüddin",
    "Tipu Sultan": "Tipu Sultan", "Timur Shah Durrani": "Timur Şah Dürrani", "Shah Shuja Durrani": "Şah Şuca Dürrani",
    "Ahmad Malik az-Zahir": "Ahmed Melik ez-Zahir", "Husam al-Din Yuluq-Arslan": "Hüsameddin Yuluk Arslan",
    "Izz al-Din Mas'ud I": "I. İzzeddin Mesud", "Mu'izz al-Din Muhammad of Ghor": "Gurlu Muizzeddin Muhammed",
    "Mu'izz ad-Din Husayn Kart": "Muizzeddin Hüseyin Kert", "Abu Sa'id Mirza": "Ebu Said Mirza", "Abbas Mirza": "Abbas Mirza",
    "Sultan Abdul Mumin": "Sultan Abdülmümin", "Abdur Rahman Khan": "Abdurrahman Han", "Habibullah Khan": "Habibullah Han",
    "Sher Ali Khan": "Şir Ali Han", "Abd al-Aziz Khan": "Abdülaziz Han", "Abu'l-Ghazi Bahadur Khan": "Ebülgazi Bahadır Han",
    "Abu'l-Khayr Khan": "Ebülhayr Han", "Abu'l-Qasim Babur Mirza": "Ebülkasım Babür Mirza", "Mahmud Khan of Kazan": "Kazanlı Mahmud Han",
    "Özbeg Khan": "Özbek Han", "Küchük Muhammad": "Küçük Muhammed", "Küchkünji Khan": "Küçkünci Han", "Hasan Kuchak": "Hasan Küçük",
    "Hasan Buzurg (Shaykh Hasan)": "Hasan Buzurg (Şeyh Hasan)", "Jahan Shah": "Cihan Şah", "Mahmud Shah Inju": "Mahmud Şah İncü",
    "Mubariz al-Din Muhammad": "Mübarizüddin Muhammed", "Qizil Arslan (Uthman)": "Kızıl Arslan (Osman)", "Yaqub Beg": "Yakub Bey",
    "Hammuda Pasha": "Hammuda Paşa", "Hammuda ibn Ali": "Hammuda bin Ali", "Ibrahim Bey": "İbrahim Bey", "Khayr Bey": "Hayır Bey",
    "Yusuf Karamanli": "Yusuf Karamanlı", "Sulayman of Morocco": "Faslı Süleyman", "Sultan Yusef": "Sultan Yusuf",
    "Husam al-Din": "Hüsameddin", "Napoleon I": "I. Napolyon", "Joseph Bonaparte": "Joseph Bonapart",
    "Catherine II the Great": "II. Katerina (Büyük)", "Alexander I of Russia": "I. Aleksandr (Rusya)",
    "Victoria (PM Gladstone)": "Viktorya (Başbakan Gladstone)", "Victoria (PM Salisbury)": "Viktorya (Başbakan Salisbury)",
    "Victoria, Crown Princess": "Veliaht Prenses Viktorya", "Baldwin of Hainaut": "Hainaut'lu Baldwin",
    "Bohemond III": "III. Bohemund", "Bohemond of Taranto": "Taranto'lu Bohemund", "Richard (the Lionheart)": "Richard (Aslan Yürekli)",
    "Frederick I Barbarossa": "I. Friedrich Barbarossa", "Skanderbeg (Gjergj Kastrioti)": "İskender Bey (Gjergj Kastrioti)",
    "Tsar Ferdinand I (PM Radoslavov)": "Çar I. Ferdinand (Başbakan Radoslavov)",
    "President Recep Tayyip Erdoğan": "Cumhurbaşkanı Recep Tayyip Erdoğan", "Interim President Ahmed al-Sharaa": "Geçici Cumhurbaşkanı Ahmed eş-Şara",
    "President Ilham Aliyev": "Cumhurbaşkanı İlham Aliyev", "President Kassym-Jomart Tokayev": "Cumhurbaşkanı Kasım-Cömert Tokayev",
    "President Shavkat Mirziyoyev": "Cumhurbaşkanı Şevket Mirziyoyev", "President Sadyr Japarov": "Cumhurbaşkanı Sadır Caparov",
    "President Serdar Berdimuhamedow": "Cumhurbaşkanı Serdar Berdimuhamedov", "President Abdel Fattah el-Sisi": "Cumhurbaşkanı Abdülfettah es-Sisi",
    "President Mohamed bin Zayed Al Nahyan": "Cumhurbaşkanı Muhammed bin Zayed Al Nahyan",
    "Emir Mishal Al-Ahmad Al-Jaber Al-Sabah": "Emir Meşal el-Ahmed el-Cabir es-Sabah",
    "Emir Tamim bin Hamad Al Thani": "Emir Temim bin Hamad Al Sani", "King Abdullah II (PM Jafar Hassan)": "Kral II. Abdullah (Başbakan Caferi Hasan)",
    "King Salman (Crown Prince Mohammed bin Salman, de facto)": "Kral Selman (fiilî yönetici: Veliaht Prens Muhammed bin Selman)",
    "Mohammed bin Salman, Crown Prince": "Veliaht Prens Muhammed bin Selman", "Sultan Haitham bin Tariq": "Sultan Heysem bin Tarık",
    "Supreme Leader Ali Khamenei (President Masoud Pezeshkian)": "Dini Lider Ali Hamaney (Cumhurbaşkanı Mesud Pezeşkiyan)",
    "Supreme Leader Hibatullah Akhundzada": "Dini Lider Heybetullah Ahundzade", "Supreme Leader Kim Jong Un": "Dini Lider Kim Jong Un",
    "President Mohamed Muizzu": "Cumhurbaşkanı Muhammed Muizzu", "President Hassan Sheikh Mohamud": "Cumhurbaşkanı Hasan Şeyh Mahmud",
    "President Isaias Afwerki": "Cumhurbaşkanı İsaias Afewerki", "Sultan Hassanal Bolkiah": "Sultan Hassanal Bolkiah",
    "Frederick William, the Great Elector": "Büyük Seçici Friedrich Wilhelm", "Charles XV": "XV. Karl",
    "Gustav Adolf": "Gustav Adolf", "Francis II (I of Austria), Holy Roman Emperor": "II. Franz (Avusturya'nın I. Franz'ı), Kutsal Roma İmparatoru",
    "Franz Joseph I": "I. Franz Joseph", "Wilhelm II": "II. Wilhelm", "Nicholas II": "II. Nikolay", "Alexander II": "II. Aleksandr",
    "Louis XVI": "XVI. Louis", "Louis XIV (minor; Anne of Austria and Mazarin govern)": "XIV. Louis (reşit değil; Avusturyalı Anne ve Mazarin yönetiyor)",
    "Henry VIII": "VIII. Henry", "George Washington": "George Washington", "Thomas Jefferson": "Thomas Jefferson",
}

OVERRIDES.update({
    "Abd al-Razzaq (Sarbadar leader)": "Abdürrezzak (Serbedar lideri)", "Afonso I (Mvemba a Nzinga)": "I. Afonso (Mvemba a Nzinga)",
    "Ahmed al-Sharif as-Senussi": "Ahmed eş-Şerif es-Senusi", "Albanian princes (Thopia, Muzaka; unnamed)": "Arnavut prensler (Thopia, Muzaka; isimsiz)",
    "Alexis I of Russia (boyar Morozov governs)": "I. Aleksey (Rusya; boyar Morozov yönetiyor)",
    "CARICOM / OECS chair (rotating office)": "CARICOM / OECS başkanı (dönüşümlü makam)",
    "Charles Emmanuel II of Savoy (minor; Christine of France regent)": "II. Charles Emmanuel (Savoya; reşit değil, naip: Fransalı Christine)",
    "Chieftains of the Eastern and Western Settlements": "Doğu ve Batı Yerleşimleri reisleri",
    "Chimú king (name not securely attested)": "Chimú kralı (ismi kesin belgelenmemiş)", "Comte de Peynier (governor)": "Kont de Peynier (vali)",
    "Consuls of the Lombard League (Milan)": "Lombard Birliği konsülleri (Milano)",
    "Council of the Lutician tribes (Redarii, Tollensians)": "Lutiç kabileleri konseyi (Redarii, Tollensianlar)",
    "Council of tribal dukes (names unrecorded)": "Kabile dükleri konseyi (isimler kayıtlı değil)",
    "Council of tribal elders (names unrecorded)": "Kabile ihtiyarları konseyi (isimler kayıtlı değil)",
    "Faure Gnassingbé (President of the Council)": "Faure Gnassingbé (Konsey Başkanı)",
    "Generalitat of Catalonia (under French protection)": "Katalonya Generalitat'ı (Fransız himayesinde)",
    "Henry IV (under the influence of Archbishop Adalbert of Bremen)": "IV. Heinrich (Bremen Başpiskoposu Adalbert'in etkisi altında)",
    "Jam of the Samma dynasty (name uncertain)": "Samma hanedanından Cam (isim belirsiz)",
    "Jurchen chiefs under Ming titles (unnamed)": "Ming unvanlı Curçen reisleri (isimsiz)",
    "Khans of the three zhuzes (Ablai's successors; unnamed)": "Üç cüzün hanları (Ablay'ın halefleri; isimsiz)",
    "Khmer king (Jayavarman Paramesvara?, name uncertain)": "Kmer kralı (Jayavarman Paramesvara?, isim belirsiz)",
    "King of Dali (Duan clan, name uncertain)": "Dali Kralı (Duan hanedanı, isim belirsiz)", "King of Gao (Za dynasty, name uncertain)": "Gao Kralı (Za hanedanı, isim belirsiz)",
    "King of Takrur (War Jabi dynasty, name uncertain)": "Takrur Kralı (War Jabi hanedanı, isim belirsiz)",
    "King of the Ethiopian highlands (name not attested)": "Etiyopya yaylaları kralı (ismi belgelenmemiş)",
    "Louis the Dauphin": "Dofen Louis", "Madhavrao II (under Nana Phadnavis)": "II. Madhavrao (Nana Fadnavis'in vesayetinde)",
    "Mai of Kanem (Sayfawa dynasty, name uncertain)": "Kanem Maisi (Sayfava hanedanı, isim belirsiz)",
    "Manikongo (Lukeni dynasty, name uncertain)": "Manikongo (Lukeni hanedanı, isim belirsiz)",
    "Muhammad Shah of Kashmir (Shah Mir dynasty)": "Keşmirli Muhammed Şah (Şah Mir hanedanı)", "Muhammad as-Sadiq Bey": "Muhammed es-Sadık Bey",
    "Nabhani ruler (name uncertain)": "Nebhani hükümdarı (isim belirsiz)", "Phagmodrupa ruler (name uncertain)": "Phagmodrupa hükümdarı (isim belirsiz)",
    "President Daniel Ortega (co-president Rosario Murillo)": "Cumhurbaşkanı Daniel Ortega (eş cumhurbaşkanı Rosario Murillo)",
    "President of the Government (office; approximate)": "Hükûmet Başkanı (makam; yaklaşık)",
    "Qarmatian council of elders (name uncertain)": "Karmati ihtiyarlar konseyi (isim belirsiz)",
    "Rana Bahadur Shah (under regent Bahadur Shah)": "Rana Bahadur Şah (naip Bahadur Şah'ın vesayetinde)",
    "Sonni ruler of Gao (name uncertain)": "Gao Sonni hükümdarı (isim belirsiz)", "Sultan of Kilwa (Mahdali dynasty, name uncertain)": "Kilve Sultanı (Mahdali hanedanı, isim belirsiz)",
    "Toltec rulers of Tula (legendary names only)": "Tula Toltek hükümdarları (yalnızca efsanevi isimler)",
    "Veche and prince (Yaroslav Vladimirovich)": "Veçe ve prens (Yaroslav Vladimiroviç)",
    "Áed in Gai Bernaig Ua Conchobair": "Áed in Gai Bernaig Ua Conchobair",
    "Albanian": "Arnavut",
    "Prince William, Prince of Wales": "Galler Prensi William", "Prince of Novgorod": "Novgorod Prensi",
    "Local knezes and voivodes (unnamed)": "Yerel knezler ve voyvodalar (isimsiz)", "Local rajas and lamas (unnamed)": "Yerel racalar ve lamalar (isimsiz)",
    "Pomeranian chieftains (unnamed)": "Pomeranyalı reisler (isimsiz)", "Maghrawa emir (name uncertain)": "Mağrava emiri (isim belirsiz)",
    "Rasulid sultan (name uncertain)": "Resulî sultanı (isim belirsiz)", "Soomra chief (name uncertain)": "Sumra reisi (isim belirsiz)",
    "Sapa Inca of Cusco (legendary list)": "Kusko Sapa İnkası (efsanevi liste)", "Mansa Mahmud III (uncertain)": "III. Mansa Mahmud (belirsiz)",
    "Military transition (Gen. Horta N'Tam, approximate)": "Askerî geçiş (Gen. Horta N'Tam, yaklaşık)",
    "President Miguel Díaz-Canel (First Secretary)": "Cumhurbaşkanı Miguel Díaz-Canel (Birinci Sekreter)",
    "Mai of Bornu (Sayfawa, name uncertain)": "Bornu Maisi (Sayfava, isim belirsiz)", "Local kings and tribal chiefs (unnamed)": "Yerel krallar ve kabile reisleri (isimsiz)",
    "Kabile": "Kabile", "Louis (the Lion)": "Louis (Aslan)", "Rhys ap Gruffydd (the Lord Rhys)": "Rhys ap Gruffydd (Lord Rhys)",
    "Meiji Emperor": "Meiji İmparatoru", "Jiaqing Emperor": "Jiaqing İmparatoru", "Qianlong Emperor": "Qianlong İmparatoru",
})

OVERRIDES.update({
    "Nicholas II as Grand Duke (Governor-General Seyn)": "II. Nikolay, Büyük Dük olarak (Genel Vali Seyn)",
    "Gaelic kings (O'Brien, Ó Conchobair, Ó Néill; unnamed)": "Gal (Gael) kralları (O'Brien, Ó Conchobair, Ó Néill; isimsiz)",
    "Gaelic kings and lords (unnamed)": "Gal (Gael) kralları ve beyleri (isimsiz)",
    "Grand Duke Guillaume V (PM Luc Frieden)": "Büyük Dük V. Guillaume (Başbakan Luc Frieden)",
    "Charles Louis (minor; Maria Luisa of Spain, regent)": "Charles Louis (reşit değil; naip: İspanyalı Maria Luisa)",
    "King Agonglo (succeeding Kpengla)": "Kral Agonglo (Kpengla'nın halefi)",
    "Kings of Janggala and Panjalu (names uncertain)": "Janggala ve Panjalu kralları (isimler belirsiz)",
    "Judge of Arborea and Cagliari (name uncertain)": "Arborea ve Cagliari yargıcı (isim belirsiz)",
    "Khan of Sibir (Taibugid, name uncertain)": "Sibir Hanı (Taybugid, isim belirsiz)",
    "Karamanid bey (Halil Mirza?, name uncertain)": "Karamanoğlu beyi (Halil Mirza?, isim belirsiz)",
    "Khattabid emir (name uncertain)": "Hattabî emiri (isim belirsiz)", "Ibadi Imam (name uncertain)": "İbadî imamı (isim belirsiz)",
    "Nabhani Imam (name uncertain)": "Nebhânî imamı (isim belirsiz)", "Kabaka Mutesa I": "Kabaka I. Mutesa",
    "Mwami Kigeli IV Rwabugiri": "Mwami IV. Kigeli Rwabugiri", "Landammann of the Confederation (annual)": "Konfederasyon Landammann'ı (yıllık)",
    "Francis II (I of Austria), Holy Roman Emperor": "II. Franz (Avusturya'nın I. Franz'ı), Kutsal Roma İmparatoru",
    "Mai of Kanem (Sayfawa dynasty, name uncertain)": "Kanem Maisi (Sayfava hanedanı, isim belirsiz)",
    "Tagsatzung (Federal Diet), envoy J. R. Wettstein of Basel": "Tagsatzung (Federal Diyet), Basel elçisi J. R. Wettstein",
    "Supreme Council of the Confederation, Owen Roe O'Neill commanding in Ulster": "Konfederasyon Yüksek Konseyi; Ulster'da komutan Owen Roe O'Neill",
    "Governor (office; King Charles III)": "Vali (makam; Kral III. Charles)",
    "Frederick, Crown Prince and regent for Christian VII": "Veliaht Prens Frederick (VII. Christian'ın naibi)",
    "Crown Prince Frederick (regent for Christian VII)": "Veliaht Prens Frederick (VII. Christian'ın naibi)",
    "Isaac Komnenos, 'Emperor' of Cyprus": "Isaac Komnenos, Kıbrıs 'İmparatoru'", "Sapa Inca of Cusco (legendary list)": "Kusko Sapa İnkası (efsanevi liste)",
    "John Hunyadi (Governor for Ladislaus V)": "John Hunyadi (V. Ladislaus'un valisi)",
    "Eugène de Beauharnais, Viceroy for Napoleon": "Eugène de Beauharnais (Napolyon'un genel valisi)",
    "Maria of Castile (lieutenant for Alfonso V)": "Kastilyalı Maria (V. Alfonso'nun vekili)",
    "Tlatoani of Tenochtitlan and Azcapotzalco (names legendary)": "Tenochtitlan ve Azcapotzalco Tlatoani'si (isimler efsanevi)",
    "Interrex Maciej Łubieński, Archbishop of Gniezno": "Interrex Maciej Łubieński, Gniezno Başpiskoposu",
    "Posadnik and the veche (council)": "Posadnik ve veçe (konsey)", "Lawspeaker and chieftains (goðar)": "Yasa Okuyucusu ve reisler (goðar)",
    "Presidency of Bosnia and Herzegovina (rotating chair)": "Bosna-Hersek Başkanlık Konseyi (dönüşümlü başkan)",
    "Federal Council (Bundesrat)": "Federal Konsey (Bundesrat)", "Federal Diet (Tagsatzung)": "Federal Diyet (Tagsatzung)",
    "Doge of Genoa (Senate)": "Ceneviz Dojları (Senato)", "Doge of Genoa (biennial office)": "Ceneviz Dojı (iki yıllık makam)",
    "Consuls of Genoa": "Ceneviz konsülleri", "Consuls of Pisa": "Pisa konsülleri", "Consular Council of Genoa": "Ceneviz Konsül Konseyi",
    "Captains of the People of Genoa": "Ceneviz Halk Kaptanları", "Council of Lübeck": "Lübeck Konseyi", "Signoria of Florence": "Floransa Signoria'sı",
    "Presidential Leadership Council (Rashad al-Alimi)": "Başkanlık Liderlik Konseyi (Reşad el-Alimi)",
})

DYNASTIES = {
    "Abbadid": "Abbâdî", "Abbasid": "Abbasî", "Ayyubid": "Eyyubî", "Seljuk": "Selçuklu", "Osman": "Osmanlı", "Mamluk": "Memlûk",
    "Safavid": "Safevî", "Qajar": "Kaçar", "Timurid": "Timurlu", "Ghaznavid": "Gazneli", "Ghurid": "Gurlu", "Zengid": "Zengî",
    "Artuqid": "Artuklu", "Aydinid": "Aydınoğulları", "Karamanid": "Karamanoğulları", "Karamanli": "Karamanlı", "Eretnid": "Eretnaoğulları",
    "Jalayirid": "Celayirli", "Chobanid": "Çobanoğulları", "Karakhanid": "Karahanlı", "Fatimid": "Fatımî", "Almohad": "Muvahhidî",
    "Marinid": "Merînî", "Wattasid": "Vattâsî", "Zayyanid": "Zeyyânî", "Hafsid": "Hafsî", "Nasrid": "Nasrî", "Shaybanid": "Şeybânî",
    "Shiban": "Şiban", "Chagatai": "Çağatay", "Jochid": "Cuçi Hanedanı", "Genghisid": "Cengiz Soyu", "Chinggisid": "Cengiz Soyu",
    "Borjigin": "Borçigin", "Barakzai": "Barakzay", "Durrani": "Dürrani", "Tughluq": "Tuğluklu", "Hashemite": "Haşimî",
    "Al Saud": "Al Suud", "Al Thani": "Al Sani", "Al Sabah": "Es-Sabah", "Alaouite": "Alevî", "Alawi": "Alevî", "Sulayhid": "Süleyhî",
    "Rasulid": "Resûlî", "Qasimid": "Kasımî", "Tahirid": "Tâhirî", "Zirid": "Zîrî", "Hammadid": "Hammâdî", "Banu Ghaniya": "Beni Ganiye",
    "Banu Khattab": "Beni Hattab", "Mahdali": "Mahdalî", "Sarbadar": "Serbedar", "Kartid": "Kertler", "Muzaffarid": "Muzafferî",
    "Injuid": "İncûlar", "Arghun": "Argun", "Qungrat": "Kongrat", "Manghit": "Mangıt", "Janid (Astrakhanid)": "Canî (Astrahanî)",
    "Zand": "Zend", "Nabhani": "Nebhânî", "Ya'rubid": "Yârubî", "Muhammad Ali": "Mehmed Ali Hanedanı", "Bayandur": "Bayundur",
    "Khoshut": "Hoşut", "Husainid": "Hüseynî", "Muradid": "Muradî", "Republic": "Cumhuriyet", "Commune": "Komün",
    "Confederacy": "Konfederasyon", "Confederation": "Konfederasyon", "Interregnum": "Fetret Dönemi", "Papacy": "Papalık", "Papal": "Papalık",
    "Tribal": "Kabile", "Cuman": "Kuman", "Teutonic Order": "Töton Şövalyeleri", "Wendish": "Vend", "Solomonic": "Süleymanî",
    "Yamato (Imperial House)": "Yamato (İmparatorluk Hanedanı)", "Paektu line (Kim)": "Paektu soyu (Kim)", "Pahang (rotating Agong)": "Pahang (dönüşümlü Agong)",
    "Democratic-Republican": "Demokratik-Cumhuriyetçi", "Hyder Ali's line": "Haydar Ali'nin soyu", "Kalbid heirs": "Kelbî varisleri",
    "Swahili-Arab": "Svahili-Arap", "Post-Angkor": "Angkor sonrası", "Baltic": "Baltık", "Sinhalese": "Sinhala", "Windsor (Saxe-Coburg-Gotha)": "Windsor (Saxe-Coburg-Gotha)",
    "Saxe-Coburg and Gotha": "Saxe-Coburg ve Gotha", "Saxe-Coburg and Gotha (Belgium)": "Saxe-Coburg ve Gotha (Belçika)",
    "Saxe-Coburg and Gotha (Bulgaria)": "Saxe-Coburg ve Gotha (Bulgaristan)", "Gwynedd and Powys": "Gwynedd ve Powys",
    "Mexica": "Meksika (Mexica)", "Hanover": "Hannover", "Hesse": "Hessen", "Normandy": "Normandiya", "Burgundy-Ivrea": "Burgonya-Ivrea",
    "Burgundy-Portugal": "Burgonya-Portekiz", "Capet-Burgundy": "Kapet-Burgonya", "Capet": "Kapet", "Valois": "Valois", "Plantagenet": "Plantagenet",
    "Savoy": "Savoya", "Habsburg-Lorraine": "Habsburg-Lorraine", "Eastern Ganga": "Doğu Ganga", "Ming": "Ming", "Shah": "Şah", "Shah Mir": "Şah Mir",
    "Shah-Armen": "Şah-ı Ermen", "Husain Shahi": "Hüseyin Şahi", "Adil Shahi": "Adil Şahi", "Ilyas Shahi": "İlyas Şahi", "Aisin Gioro": "Aisin Gioro",
    "Brunei": "Brunei", "Johor": "Johor", "Funj": "Funj", "Sonni": "Sonni", "Askia": "Askia", "Inca": "İnka", "Muisca": "Muisca",
    "Eric": "Eric", "Alfa": "Alfa", "Tall": "Tall",
}

POOLS_MALE = {"Suleiman": "Süleyman", "Omar": "Ömer", "Khalid": "Halid", "Salim": "Selim", "Ismail": "İsmail", "Shapur": "Şapur",
              "Kavus": "Kâvus", "Akbar": "Ekber", "Shivaji": "Şivaji", "Selim": "Selim", "Murad": "Murad", "Mehmed": "Mehmed",
              "Hasan": "Hasan", "Yusuf": "Yusuf", "Mansur": "Mansur", "Abdullah": "Abdullah", "Abbas": "Abbas", "Tahmasp": "Tahmasp",
              "Orhan": "Orhan", "Bayezid": "Bayezid", "Alp": "Alp", "Constantine": "Konstantinos", "Alexios": "Aleksios", "Manuel": "Manuil",
              "Michael": "Mihail", "Andronikos": "Andronikos", "Ioannis": "Ioannis", "Stephen": "István", "Matthias": "Matyás"}
POOLS_FEM = {"Ayse": "Ayşe", "Fatima": "Fatma", "Leila": "Leyla", "Sofia": "Sofya", "Catherine": "Katerina", "Theodora": "Teodora",
             "Zoe": "Zoi", "Eleanor": "Eleonor", "Isabella": "İzabella", "Matilda": "Matilda", "Margaret": "Margaret", "Maria": "Maria",
             "Anna": "Anna", "Mei": "Mei", "Adelheid": "Adelheid", "Ingrid": "Ingrid"}

ROMAN = re.compile(r"^(?:[IVX]{1,5}|[IVX]+)$")
CAP = re.compile(r"^[A-ZÀ-ÖØ-Þ][\w'’\-.]*$")


def roman_to_prefix(s: str) -> str:
    """'Charles III of X' -> 'III. Charles of X' (run of capitalised words before the numeral)."""
    toks = s.split(" ")
    out = []
    i = 0
    while i < len(toks):
        t = toks[i]
        if ROMAN.match(t) and t not in ("I",) or (t == "I" and out and CAP.match(out[-1])):
            core = t.rstrip(",)")
            tail = t[len(core):]
            if not ROMAN.match(core):
                out.append(t)
                i += 1
                continue
            j = len(out)
            while j > 0 and CAP.match(out[j - 1]) and out[j - 1].strip("(") not in TITLE_WORDS and not out[j - 1].startswith("("):
                j -= 1
            if j < len(out):
                run = out[j:]
                out = out[:j] + [core + "."] + run
                if tail:
                    out[-1] += tail
                i += 1
                continue
        out.append(t)
        i += 1
    return " ".join(out)


def translate_titles(s: str) -> str:
    for en, tr in TITLES:
        s = re.sub(r"(?<![\w])" + re.escape(en) + r"(?![\w])", tr, s)
    return s


def place_tr(p: str) -> str:
    return PLACES.get(p, p)


def _pre(title: str, name: str) -> str:
    t = {"Crown Prince": "Veliaht Prens", "Crown Prince Regent": "Veliaht Prens Naip", "Crown Princess": "Veliaht Prenses",
         "Prince of Wales": "Galler Prensi", "Prince of Orange": "Orange Prensi", "Princess of Orange": "Orange Prensesi",
         "Prince of Asturias": "Asturias Prensi", "Princess of Asturias": "Asturias Prensesi", "Prince of Brazil": "Brezilya Prensi",
         "Prince Regent of Portugal": "Portekiz Prens Naibi", "Duke of Calabria": "Calabria Dükü", "Duchess of Brabant": "Brabant Düşesi",
         "Dauphin": "Dofen", "Prince": "Prens"}[title]
    return t + " " + translate(name)


def translate_paren(tail: str) -> str:
    if not tail:
        return ""
    inner = tail.strip()
    return " " + translate(inner) if inner.startswith("(") else " " + inner


def translate(n: str) -> str:
    if n in OVERRIDES:
        return OVERRIDES[n]
    s = n
    m = re.match(r"^(.+?), (Crown Prince(?: Regent)?|Crown Princess|Prince of Wales|Prince of Orange|Princess of Orange|Prince of Asturias|Princess of Asturias|Prince of Brazil|Prince Regent of Portugal|Duke of Calabria|Duchess of Brabant|Dauphin|Prince)$", s)
    if m:
        return translate(m.group(2)) + " " + translate(m.group(1)) if False else _pre(m.group(2), m.group(1))
    m = re.match(r"^(King|Sultan|Mai|Emir|Queen) of (?:the )?([^(]+?)( \(.*)?$", s)
    if m:
        tt = {"King": "Kralı", "Sultan": "Sultanı", "Mai": "Maisi", "Emir": "Emiri", "Queen": "Kraliçesi"}[m.group(1)]
        return place_tr(m.group(2)) + " " + tt + translate_paren(m.group(3) or "")
    m = re.match(r"^(.+?) (Emperor)( \(.*)?$", s)
    if m and not s.startswith("Emperor"):
        return m.group(1) + " İmparatoru" + translate_paren(m.group(3) or "")
    s = re.sub(r"\(the ([A-Za-z ]+)\)", lambda mm: "(" + EPITHETS.get("the " + mm.group(1), mm.group(1)) + ")", s)
    for en, tr in sorted(PHRASES, key=lambda x: -len(x[0])):
        if re.search(r"(?<![\w])" + re.escape(en) + r"(?![\w])", s):
            s = re.sub(r"(?<![\w])" + re.escape(en) + r"(?![\w])", tr, s)
    for en, tr in sorted(EPITHETS.items(), key=lambda x: -len(x[0])):
        s = re.sub(r"\s*,?\s*" + re.escape(en) + r"(?![\w])", " (" + tr + ")" if en != "the Bavarian" else " (" + tr + ")", s)
    s = re.sub(r"\((\w[^()]*)\) \(", r"(\1, ", s)  # merge adjacent paren groups crudely
    m = re.search(r" of ([A-ZÀ-ÖØ-Þ][\w'’\- ]*?)(?= \(|,|$)", s)
    if m:
        s = s[:m.start()] + " (" + place_tr(m.group(1)) + ")" + s[m.end():]
    s = roman_to_prefix(s)
    s = translate_titles(s)
    for en, tr in TOKENS.items():
        if " " + en + " " in " " + s + " ":
            s = re.sub(r"(?<![\w'’-])" + re.escape(en) + r"(?![\w'’-])", tr, s)
    s = re.sub(r"\bal-([A-Z])", lambda m: "el-" + m.group(1), s)
    s = re.sub(r"\(\s*\)", "", s).replace("  ", " ").strip()
    return s


def collect():
    names, dyn, countries = {}, {}, {}
    for f in sorted(glob.glob(os.path.join(ROOT, "data", "scenarios", "*.json"))):
        d = json.load(open(f, encoding="utf-8"))
        for v in d["countries"].values():
            for w in ("ruler", "heir"):
                r = v.get(w)
                if isinstance(r, dict) and r.get("name"):
                    names[r["name"]] = 1
            r = v.get("ruler")
            if isinstance(r, dict) and r.get("dynasty"):
                dyn[r["dynasty"]] = 1
            for key in ("name", "short"):
                nm = v.get(key)
                if isinstance(nm, dict) and nm.get("en") and nm.get("tr"):
                    countries.setdefault(nm["en"], nm["tr"])
    return sorted(names), sorted(dyn), countries


def main():
    names, dyn, countries = collect()
    out = {}
    for n in names:
        t = translate(n)
        if t != n:
            out[n] = t
    for d in dyn:
        if d in DYNASTIES and DYNASTIES[d] != d:
            out[d] = DYNASTIES[d]
    for k, v in list(POOLS_MALE.items()) + list(POOLS_FEM.items()):
        if k != v:
            out.setdefault(k, v)
    for k, v in EPITHETS.items():
        if k.startswith("the ") and k == k.strip() and "  " not in k and k not in out:
            out[k] = v
    for en, tr in countries.items():
        if en != tr and en not in out:
            out[en] = tr
    for en, tr in PLACES.items():
        if en != tr and en.strip() == en and en not in out:
            out[en] = tr
    os.makedirs(os.path.join(ROOT, "data", "names"), exist_ok=True)
    json.dump(out, open(os.path.join(ROOT, "data", "names", "person_tr.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=0, sort_keys=True)
    print("ruler/heir names", len(names), "dynasties", len(dyn), "table entries", len(out))
    if "--show" in sys.argv:
        for n in names:
            print(n, "=>", out.get(n, n))


if __name__ == "__main__":
    main()
