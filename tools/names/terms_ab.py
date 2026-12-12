#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Writes data/names/terms_tr.json: given-name spellings (generated rulers/generals), polity demonyms (EN + TR adjective
forms used to assemble war names such as "Greek-Turkish War" / "Yunan-Türk Savaşı") and acronym/place exceptions.
Keys of DEMONYMS are the English short name of a polity with titles ("Kingdom of", "Republic of" ...) and any
parenthesis removed; see TermNames.base_key() in scripts/localization/term_names.gd (same normalisation).
Run: python3 tools/names/terms_ab.py"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

GIVEN = {
    "Louis": "Louis", "Charles": "Şarl", "Henri": "Anri", "Philippe": "Filip", "Alfonso": "Alfonso", "Pedro": "Pedro",
    "Giovanni": "Giovanni", "Carlo": "Carlo", "Ferdinand": "Ferdinand", "Jean": "Jan", "Alberto": "Alberto", "Raimond": "Raymond",
    "Henry": "Henry", "Edward": "Edward", "Frederick": "Frederik", "Otto": "Otto", "William": "William", "Harald": "Harald",
    "Eric": "Erik", "Wilhelm": "Wilhelm", "Konrad": "Konrad", "Richard": "Richard", "Magnus": "Magnus", "Albrecht": "Albrecht",
    "Vladimir": "Vladimir", "Boleslaw": "Boleslav", "Casimir": "Kazimierz", "Ivan": "İvan", "Mikhail": "Mihail", "Stefan": "Stefan",
    "Alexei": "Aleksey", "Wladyslaw": "Władysław", "Jaroslav": "Yaroslav", "Milos": "Miloš", "Andronikos": "Andronikos",
    "Ioannis": "İoannis", "Bela": "Béla", "Lajos": "Lajos", "Tapio": "Tapio", "Eero": "Eero", "Mehmed": "Mehmed", "Murad": "Murad",
    "Selim": "Selim", "Bayezid": "Bayezid", "Alp": "Alp", "Abdullah": "Abdullah", "Yusuf": "Yusuf", "Hasan": "Hasan",
    "Mansur": "Mansur", "Abbas": "Abbas", "Tahmasp": "Tahmasb", "Darius": "Dara", "David": "Davit", "Tamar": "Tamar",
    "Giorgi": "Giorgi", "Levan": "Levan", "Rajendra": "Rajendra", "Vikram": "Vikram", "Prithvi": "Prithvi", "Harsha": "Harşa",
    "Taizong": "Taizong", "Hongwu": "Hongwu", "Kangxi": "Kangxi", "Wanli": "Wanli", "Chengzu": "Chengzu", "Guangxu": "Guangxu",
    "Nobunaga": "Nobunaga", "Ieyasu": "İeyasu", "Hideyoshi": "Hideyoshi", "Takauji": "Takauji", "Yoritomo": "Yoritomo",
    "Mutsuhito": "Mutsuhito",
    "Maria": "Maria", "Anna": "Anna", "Eleanor": "Eleonor", "Isabella": "İzabella", "Matilda": "Matilda", "Theodora": "Theodora",
    "Zoe": "Zoe", "Fatima": "Fatma", "Leila": "Leyla", "Mei": "Mei", "Ayse": "Ayşe", "Sofia": "Sofya", "Margaret": "Margaret",
    "Catherine": "Katerina", "Adelheid": "Adelheid", "Ingrid": "Ingrid",
    "Aron": "Aron", "Teku": "Teku", "Mara": "Mara", "Dagan": "Dagan", "Ilya": "İlya", "Sato": "Sato", "Nilo": "Nilo",
}

# Title prefixes of scenario / generated persons ("Admiral X" -> "Amiral X"); applied before the name is translated.
TITLES = {
    "Admiral ": "Amiral ", "Archduke ": "Arşidük ", "Sir ": "Sör ", "Marshal ": "Mareşal ", "Prince ": "Prens ", "Princess ": "Prenses ",
    "Count ": "Kont ", "Baron ": "Baron ", "Saint ": "Aziz ", "General ": "General ", "Captain ": "Yüzbaşı ", "Bishop ": "Piskopos ",
    "Cardinal ": "Kardinal ", "Pope ": "Papa ", "Pasha ": "Paşa ", "Bey ": "Bey ", "Emir ": "Emir ", "Sultan ": "Sultan ",
    "Shah ": "Şah ", "Khan ": "Han ", "Lord ": "Lord ", "Lady ": "Leydi "
}
# "Duke of X" -> "X Dükü", "Earl of X" -> "X Kontu"
TITLE_SUFFIX = {"Duke of ": " Dükü", "Earl of ": " Kontu", "Count of ": " Kontu", "Marquis of ": " Markisi"}

# Scenario generals / army leaders that are not in person_tr.json.
PERSONS = {
    "Abbas Mirza's Nizam-i Jadid": "Abbas Mirza'nın Nizam-ı Cedid Ordusu", "Admiral Federico Gravina": "Amiral Federico Gravina",
    "Admiral Pierre de Villeneuve": "Amiral Pierre de Villeneuve", "André Masséna's Army of Italy": "André Masséna'nın İtalya Ordusu",
    "Archduke Charles": "Arşidük Charles", "Archduke John": "Arşidük Johann", "Archduke Leopold Wilhelm": "Arşidük Leopold Wilhelm",
    "Bavarian army (Deroy)": "Bavyera ordusu (Deroy)", "Bohdan Khmelnytsky's host (Maksym Kryvonis)": "Bohdan Hmelnitski'nin ordusu (Maksym Kryvonis)",
    "Bohemond III's household": "III. Bohemond'un muhafız birliği", "Carl Gustaf Wrangel": "Carl Gustaf Wrangel",
    "Conrad's garrison of Tyre": "Conrad'ın Sûr garnizonu", "Crown regimentarz Prince Dominik Zasławski": "Kron regimentarz Prens Dominik Zasławski",
    "Duke of Brunswick (Karl Wilhelm Ferdinand)": "Braunschweig Dükü (Karl Wilhelm Ferdinand)",
    "Duke of Hamilton's Engager army": "Hamilton Dükü'nün Engager ordusu", "Frederick Henry's veterans (Prince William's staff)": "Frederik Hendrik'in kıdemli birlikleri (Prens William'ın kurmayı)",
    "Frederick of Swabia": "Swabyalı Frederick", "Friedrich von Buxhoeveden": "Friedrich von Buxhoeveden",
    "Gazi Hüseyin Pasha (Candia expedition)": "Gazi Hüseyin Paşa (Girit seferi)", "Gebhard von Blücher": "Gebhard von Blücher",
    "Gerard Lake": "Gerard Lake", "Giovanni Giustiniani": "Giovanni Giustiniani", "Guillaume des Barres": "Guillaume des Barres",
    "Gyrth Godwinson": "Gyrth Godwinson", "Hans Christoff von Königsmarck": "Hans Christoff von Königsmarck", "Harald Hardrada": "Harald Hardrada",
    "Henri Christophe": "Henri Christophe", "Henry of Grosmont": "Grosmontlu Henry", "Horatio Nelson": "Horatio Nelson", "Jean Bureau": "Jean Bureau",
    "Jeremi Wiśniowiecki": "Jeremi Wiśniowiecki", "John Lambert": "John Lambert", "John Talbot": "John Talbot",
    "John of Austria the Younger": "Genç Avusturyalı Juan", "Jost Maximilian von Gronsfeld": "Jost Maximilian von Gronsfeld",
    "Karađorđe's uprising army": "Karadorde'nin isyan ordusu", "Karl Mack von Leiberich": "Karl Mack von Leiberich",
    "Kaykhusraw's army": "Keyhüsrev'in ordusu", "Louis II de Bourbon, Duke of Enghien (the Great Condé)": "II. Louis de Bourbon, Enghien Dükü (Büyük Condé)",
    "Louis III of Thuringia": "Thüringenli III. Louis", "Malik-Shah of Sivas": "Sivaslı Melikşah", "Margaritus of Brindisi": "Brindisili Margaritus",
    "Marquis of Leganés' Catalan army": "Leganés Markisi'nin Katalan ordusu", "Marshal Mortier's corps": "Mareşal Mortier'nin kolordusu",
    "Mikhail Kutuzov": "Mihail Kutuzov", "Napoleon's Grande Armée (Soult, Ney, Davout, Murat)": "Napolyon'un Büyük Ordusu (Soult, Ney, Davout, Murat)",
    "Oliver Cromwell": "Oliver Cromwell", "Oliver Ingham": "Oliver Ingham", "Owen Roe O'Neill": "Owen Roe O'Neill",
    "Pasha of Rumelia (name uncertain)": "Rumeli Paşası (adı belirsiz)", "Pavel Tsitsianov": "Pavel Tsitsianov",
    "Peter Melander (Holzappel)": "Peter Melander (Holzappel)", "Prague's defenders (Ottavio Piccolomini's staff)": "Prag savunucuları (Ottavio Piccolomini'nin kurmayı)",
    "Prince Dorgon's banner armies": "Prens Dorgon'un sancak orduları", "Ranulf de Glanvill": "Ranulf de Glanvill", "Raoul of Brienne": "Brienneli Raoul",
    "Richard of Poitou's household": "Poitoulu Richard'ın muhafız birliği", "Roger Borsa": "Roger Borsa", "Saladin's field army (al-Adil)": "Selahaddin'in sahra ordusu (el-Âdil)",
    "Sir John Moore": "Sör John Moore", "Taqi al-Din": "Takiyyüddin", "Thomas Fairfax": "Thomas Fairfax", "Thomas Palaiologos": "Thomas Palaiologos",
    "Tugay Bey": "Tugay Bey", "Turenne (Henri de La Tour d'Auvergne)": "Turenne (Henri de La Tour d'Auvergne)", "William Marshal": "William Marshal",
    "William fitzOsbern": "William fitzOsbern", "Zaganos Pasha": "Zaganos Paşa", "al-Aziz Uthman's Egyptian army": "el-Azîz Osman'ın Mısır ordusu",
}

# Base English polity name -> (English adjective, Turkish adjective used before a noun: "Yunan-Türk Savaşı").
D = """
Abbasids=Abbasid|Abbâsî
Aceh=Acehnese|Açe
Adal=Adal|Adal
Afghanistan=Afghan|Afgan
Aksum=Aksumite|Aksum
Albania=Albanian|Arnavut
Algeria=Algerian|Cezayir
Algiers=Algerian|Cezayir
Almohads=Almohad|Muvahhid
Almoravids=Almoravid|Murabıt
Angola=Angolan|Angola
Anjou=Angevin|Anjou
Antioch=Antiochene|Antakya
Aq Qoyunlu=Aq Qoyunlu|Akkoyunlu
Aquitaine=Aquitanian|Akitanya
Aragon=Aragonese|Aragon
Argentina=Argentine|Arjantin
Argentine Republic=Argentine|Arjantin
Armenia=Armenian|Ermeni
Ashikaga=Ashikaga|Aşikaga
Asante=Asante|Aşanti
Australia=Australian|Avustralya
Austria=Austrian|Avusturya
Austria-Hungary=Austro-Hungarian|Avusturya-Macaristan
Ayutthaya=Ayutthayan|Ayutthaya
Ayyubids=Ayyubid|Eyyubî
Azerbaijan=Azerbaijani|Azerbaycan
Aztecs=Aztec|Aztek
Bahamas=Bahamian|Bahama
Bangladesh=Bangladeshi|Bangladeş
Batavian Republic=Batavian|Batav
Bavaria=Bavarian|Bavyera
Belarus=Belarusian|Belarus
Belgium=Belgian|Belçika
Bengal=Bengali|Bengal
Benin=Beninese|Benin
Bhutan=Bhutanese|Butan
Bohemia=Bohemian|Bohemya
Bolivia=Bolivian|Bolivya
Bosnia=Bosnian|Bosna
Bosnia and Herzegovina=Bosnian|Bosna
Botswana=Botswanan|Botsvana
Brandenburg=Brandenburgian|Brandenburg
Brazil=Brazilian|Brezilya
Britain=British|İngiliz
British Empire=British|İngiliz
British India=British Indian|İngiliz-Hint
Brittany=Breton|Bretanya
Brunei=Bruneian|Brunei
Bukhara=Bukharan|Buhara
Bulgaria=Bulgarian|Bulgar
Burgundy=Burgundian|Burgonya
Burma=Burmese|Burma
Byzantium=Byzantine|Bizans
Cambodia=Cambodian|Kamboçya
Cameroon=Cameroonian|Kamerun
Canada=Canadian|Kanada
Castile=Castilian|Kastilya
Catalonia=Catalan|Katalan
Champa=Cham|Çampa
Chile=Chilean|Şili
China=Chinese|Çin
Cilicia=Cilician|Kilikya
Colombia=Colombian|Kolombiya
Confederate Ireland=Confederate Irish|İrlanda Konfederasyonu
Congo=Congolese|Kongo
Congo Free State=Congolese|Kongo
Cossack Hetmanate=Cossack|Kazak Hetmanlığı
Costa Rica=Costa Rican|Kosta Rika
Crimea=Crimean|Kırım
Croatia=Croatian|Hırvat
Cuba=Cuban|Küba
Cyprus=Cypriot|Kıbrıs
Czechia=Czech|Çek
Dahomey=Dahomean|Dahomey
Delhi=Delhi|Delhi
Denmark=Danish|Danimarka
Denmark-Norway=Dano-Norwegian|Danimarka-Norveç
Dominican Republic=Dominican|Dominik
Dutch Republic=Dutch|Hollanda
Ecuador=Ecuadorian|Ekvador
Egypt=Egyptian|Mısır
El Salvador=Salvadoran|El Salvador
England=English|İngiliz
Eritrea=Eritrean|Eritre
Estonia=Estonian|Estonya
Ethiopia=Ethiopian|Habeş
Ethiopian Empire=Ethiopian|Habeş
Fatimids=Fatimid|Fâtımî
Finland=Finnish|Fin
Flanders=Flemish|Flandre
Florence=Florentine|Floransa
France=French|Fransız
French Republic=French|Fransız
Gabon=Gabonese|Gabon
Gambia=Gambian|Gambiya
Genoa=Genoese|Cenova
Georgia=Georgian|Gürcü
German Empire=German|Alman
Germany=German|Alman
Ghana=Ghanaian|Gana
Ghaznavids=Ghaznavid|Gazneli
Ghurids=Ghurid|Gurlu
Golden Horde=Golden Horde|Altın Orda
Granada=Granadan|Gırnata
Greece=Greek|Yunan
Greenland=Greenlandic|Grönland
Guatemala=Guatemalan|Guatemala
Guinea=Guinean|Gine
Habsburgs=Habsburg|Habsburg
Hafsids=Hafsid|Hafsî
Haiti=Haitian|Haiti
Hanover=Hanoverian|Hannover
Hanseatic League=Hanseatic|Hansa
Hesse-Kassel=Hessian|Hessen
Honduras=Honduran|Honduras
Hungary=Hungarian|Macar
Iceland=Icelandic|İzlanda
Inca=Inca|İnka
India=Indian|Hint
Indonesia=Indonesian|Endonezya
Iran=Iranian|İran
Iraq=Iraqi|Irak
Ireland=Irish|İrlanda
Israel=Israeli|İsrail
Italy=Italian|İtalyan
Jamaica=Jamaican|Jamaika
Japan=Japanese|Japon
Jerusalem=Jerusalemite|Kudüs
Jin=Jin|Jin
Johor-Riau=Johorese|Johor
Jordan=Jordanian|Ürdün
Joseon=Joseon|Joseon
Kamakura=Kamakura|Kamakura
Karaman=Karamanid|Karaman
Kazakhstan=Kazakh|Kazak
Kazan=Kazan|Kazan
Kenya=Kenyan|Kenya
Khiva=Khivan|Hive
Khmer=Khmer|Khmer
Khwarazm=Khwarazmian|Harezm
Kiev=Kievan|Kiev
Kokand=Kokandi|Hokand
Kongo=Kongolese|Kongo
Korea=Korean|Kore
Kosovo=Kosovar|Kosova
Kuwait=Kuwaiti|Kuveyt
Kyivan Rus=Kyivan|Kiev Rus
Kyrgyzstan=Kyrgyz|Kırgız
Laos=Lao|Laos
Latvia=Latvian|Letonya
Lebanon=Lebanese|Lübnan
Liberia=Liberian|Liberya
Libya=Libyan|Libya
Lithuania=Lithuanian|Litvan
Livonia=Livonian|Livonya
Lombard League=Lombard|Lombard
Lorraine=Lorrainer|Lorraine
Luxembourg=Luxembourgish|Lüksemburg
Madagascar=Malagasy|Madagaskar
Majapahit=Majapahit|Majapahit
Malacca=Malaccan|Malaka
Malawi=Malawian|Malavi
Malaysia=Malaysian|Malezya
Mali=Malian|Mali
Malta=Maltese|Malta
Mamluks=Mamluk|Memlük
Marathas=Maratha|Marata
Marinids=Marinid|Merinî
Mecklenburg=Mecklenburgian|Mecklenburg
Mexico=Mexican|Meksika
Milan=Milanese|Milano
Ming=Ming|Ming
Ming China=Ming|Ming
Moldavia=Moldavian|Boğdan
Moldova=Moldovan|Moldova
Mongolia=Mongolian|Moğol
Mongols=Mongol|Moğol
Montenegro=Montenegrin|Karadağ
Morocco=Moroccan|Fas
Mozambique=Mozambican|Mozambik
Mughals=Mughal|Babür
Muscovy=Muscovite|Moskova
Myanmar=Burmese|Myanmar
Mysore=Mysorean|Maysur
Naples=Neapolitan|Napoli
Navarre=Navarrese|Navarra
Nepal=Nepalese|Nepal
Netherlands=Dutch|Hollanda
New Zealand=New Zealand|Yeni Zelanda
Nicaragua=Nicaraguan|Nikaragua
Niger=Nigerien|Nijer
Nigeria=Nigerian|Nijerya
Normandy=Norman|Normandiya
North Korea=North Korean|Kuzey Kore
North Macedonia=North Macedonian|Kuzey Makedonya
Norway=Norwegian|Norveç
Novgorod=Novgorodian|Novgorod
Oman=Omani|Umman
Ottoman Empire=Ottoman|Osmanlı
Ottomans=Ottoman|Osmanlı
Pakistan=Pakistani|Pakistan
Palatinate=Palatine|Pfalz
Panama=Panamanian|Panama
Papacy=Papal|Papalık
Paraguay=Paraguayan|Paraguay
Persia=Persian|Fars
Peru=Peruvian|Peru
Philippines=Philippine|Filipin
Pisa=Pisan|Pisa
Poland=Polish|Leh
Poland-Lithuania=Polish-Lithuanian|Leh-Litvan
Pomerania=Pomeranian|Pomeranya
Portugal=Portuguese|Portekiz
Prussia=Prussian|Prusya
Qajar Persia=Qajar|Kaçar
Qatar=Qatari|Katar
Qing=Qing|Çing
Qing China=Qing|Çing
Romania=Romanian|Rumen
Rum Seljuks=Seljuk|Selçuklu
Russia=Russian|Rus
Russian Empire=Russian|Rus
Rwanda=Rwandan|Ruanda
Safavids=Safavid|Safevî
Samarkand=Samarkandi|Semerkant
Sardinia=Sardinian|Sardinya
Saudi Arabia=Saudi|Suudi
Savoy=Savoyard|Savoya
Savoy-Sardinia=Sardinian|Sardinya
Saxony=Saxon|Saksonya
Scotland=Scottish|İskoç
Seljuks=Seljuk|Selçuklu
Senegal=Senegalese|Senegal
Serbia=Serbian|Sırp
Sicily=Sicilian|Sicilya
Sierra Leone=Sierra Leonean|Sierra Leone
Slovakia=Slovak|Slovak
Slovenia=Slovenian|Sloven
Somalia=Somali|Somali
Song=Song|Song
Song China=Song|Song
Songhai=Songhai|Songhay
South Africa=South African|Güney Afrika
South Korea=South Korean|Güney Kore
South Sudan=South Sudanese|Güney Sudan
Spain=Spanish|İspanyol
Sri Lanka=Sri Lankan|Sri Lanka
Sudan=Sudanese|Sudan
Suriname=Surinamese|Surinam
Sweden=Swedish|İsveç
Sweden-Norway=Swedish-Norwegian|İsveç-Norveç
Swiss Confederation=Swiss|İsviçre
Switzerland=Swiss|İsviçre
Syria=Syrian|Suriye
Taiwan=Taiwanese|Tayvan
Tajikistan=Tajik|Tacik
Tanzania=Tanzanian|Tanzanya
Teutonic Order=Teutonic|Töton
Thailand=Thai|Tayland
Tibet=Tibetan|Tibet
Timurids=Timurid|Timur
Togo=Togolese|Togo
Transylvania=Transylvanian|Erdel
Trebizond=Trapezuntine|Trabzon
Trinidad and Tobago=Trinidadian|Trinidad ve Tobago
Tunisia=Tunisian|Tunus
Turkmenistan=Turkmen|Türkmen
Turkmens=Turkmen|Türkmen
Tuscany=Tuscan|Toskana
Two Sicilies=Two Sicilies|İki Sicilya
Türkiye=Turkish|Türk
Uganda=Ugandan|Uganda
Ukraine=Ukrainian|Ukrayna
Union of South Africa=South African|Güney Afrika
United Arab Emirates=Emirati|Birleşik Arap Emirlikleri
United Kingdom=British|İngiliz
United States=American|Amerikan
United States of America=American|Amerikan
Uruguay=Uruguayan|Uruguay
Oriental Republic of Uruguay=Uruguayan|Uruguay
Uzbekistan=Uzbek|Özbek
Uzbeks=Uzbek|Özbek
Venezuela=Venezuelan|Venezuela
Venice=Venetian|Venedik
Vietnam=Vietnamese|Vietnam
Dai Viet=Vietnamese|Vietnam
Đại Việt=Vietnamese|Vietnam
Vijayanagara=Vijayanagara|Vicayanagara
Wales=Welsh|Galler
Wallachia=Wallachian|Eflak
Württemberg=Württemberger|Württemberg
Yemen=Yemeni|Yemen
Zambia=Zambian|Zambiya
Zand Persia=Zand|Zend
Zanzibar=Zanzibari|Zanzibar
Zimbabwe=Zimbabwean|Zimbabve
Timbuktu=Timbuktu|Timbuktu
Cusco=Cuscan|Kuzko
Durrani=Durrani|Durrani
Timurids=Timurid|Timur
Chagatai=Chagatai|Çağatay
Jalayirids=Jalayirid|Celâyirli
Eldiguzids=Eldiguzid|Eldigüzlü
Artuqids=Artuqid|Artuklu
Kara Koyunlu=Kara Koyunlu|Karakoyunlu
Khalkha=Khalkha|Halha
Oirats=Oirat|Oyrat
Dzungars=Dzungar|Cungar
Kazakhs=Kazakh|Kazak
Sikhs=Sikh|Sih
Rajputs=Rajput|Racput
Mewar=Mewari|Mevar
Bijapur=Bijapuri|Bicapur
Bahmanis=Bahmani|Behmenî
Hoysalas=Hoysala|Hoysala
Cholas=Chola|Çola
Palas=Pala|Pala
Sokoto=Sokoto|Sokoto
Bornu=Bornu|Bornu
Kanem=Kanem|Kanem
Oyo=Oyo|Oyo
Buganda=Bugandan|Buganda
Kilwa=Kilwan|Kilve
Mutapa=Mutapan|Mutapa
Funj=Funj|Funj
Makuria=Makurian|Makuria
Hausa states=Hausa|Hausa
Transvaal=Transvaal|Transvaal
Boers=Boer|Boer
Maori=Maori|Maori
Ryukyu=Ryukyuan|Ryukyu
Hōjō=Hōjō|Hōjō
Muromachi Japan=Japanese|Japon
Goryeo=Goryeo|Koryo
Liao=Liao|Liao
Western Xia=Western Xia|Batı Xia
Yuan China=Yuan|Yuan
Southern Ming=Southern Ming|Güney Ming
Siam=Siamese|Siyam
Pagan=Pagan|Pagan
Pegu=Peguan|Pegu
Hanthawaddy=Hanthawaddy|Hanthawaddy
Lan Xang=Lan Xang|Lan Xang
Srivijaya=Srivijaya|Srivijaya
Mataram=Mataram|Mataram
Brunswick=Brunswick|Braunschweig
Brunswick-Lüneburg=Brunswick-Lüneburg|Braunschweig-Lüneburg
Silesia=Silesian|Silezya
Styria=Styrian|Steiermark
Galicia=Galician|Galiçya
Galicia-Volhynia=Galician-Volhynian|Galiçya-Volhinya
Smolensk=Smolensk|Smolensk
Chernigov=Chernigov|Çernigov
Vladimir-Suzdal=Vladimir-Suzdal|Vladimir-Suzdal
Volga Bulgaria=Volga Bulgar|Volga Bulgar
Cumans=Cuman|Kuman
Sicily=Sicilian|Sicilya
Muslim Sicily=Sicilian Muslim|Sicilya Müslüman
Norman Italy=Norman|Norman
Toulouse=Toulousain|Toulouse
Champagne=Champenois|Şampanya
Hainaut=Hainaut|Hainaut
Toledo=Toledan|Toledo
Seville=Sevillian|Sevilla
León=Leonese|León
Denia=Denian|Denia
Duklja=Dukljan|Dukla
Zeta=Zeta|Zeta
Zirids=Zirid|Zîrî
Hammadids=Hammadid|Hammâdî
Tlemcen=Tlemcen|Tilimsan
Tunis=Tunisian|Tunus
Tripoli=Tripolitan|Trablus
Fezzan=Fezzan|Fizan
Mecca=Meccan|Mekke
Najd=Najdi|Necid
Diriyah=Diriyah|Dirîyye
Mosul=Mosul|Musul
Mardin=Mardin|Mardin
Ahlat=Ahlat|Ahlat
Aydin=Aydinid|Aydın
Eretna=Eretnid|Eretna
Cyprus=Cypriot|Kıbrıs
Papal States=Papal|Papalık
Holy Roman Empire=Imperial|İmparatorluk
Maldives=Maldivian|Maldiv
Timor-Leste=Timorese|Doğu Timor
Papua New Guinea=Papua New Guinean|Papua Yeni Gine
Fiji=Fijian|Fiji
Solomon Islands=Solomon Islands|Solomon Adaları
Vanuatu=Vanuatuan|Vanuatu
New Caledonia=New Caledonian|Yeni Kaledonya
Mauritania=Mauritanian|Moritanya
Burkina Faso=Burkinabe|Burkina Faso
Chad=Chadian|Çad
Djibouti=Djiboutian|Cibuti
Burundi=Burundian|Burundi
DR Congo=Congolese|Kongo
Equatorial Guinea=Equatorial Guinean|Ekvator Ginesi
Central African Republic=Central African|Orta Afrika
Côte d'Ivoire=Ivorian|Fildişi Sahili
Guinea-Bissau=Bissau-Guinean|Gine-Bissau
Namibia=Namibian|Namibya
Lesotho=Basotho|Lesotho
Eswatini=Swazi|Esvatini
Puerto Rico=Puerto Rican|Porto Riko
Belize=Belizean|Belize
Guyana=Guyanese|Guyana
Falkland Islands=Falkland|Falkland
Dominion of Canada=Canadian|Kanada
Dominion of New Zealand=New Zealand|Yeni Zelanda
Dominion of Newfoundland=Newfoundland|Newfoundland
Portuguese Republic=Portuguese|Portekiz
United States of Brazil=Brazilian|Brezilya
Imamate of Yemen=Yemeni|Yemen
Ahom=Ahom|Ahom
Ainu=Ainu|Aynu
Alania=Alan|Alan
Alodia=Alodian|Aloda
Arghuns=Arghun|Argun
Ava=Ava|Ava
Banjar=Banjarese|Banjar
Banu Ghaniya=Banu Ghaniya|Beni Ganiye
Chahamanas=Chahamana|Çahamana
Chalukyas=Chalukya|Çaluka
Chandelas=Chandela|Chandela
Chaulukyas=Chaulukya|Çauluka
Chimu=Chimú|Çimu
Chobanids=Chobanid|Çobanoğulları
Chuzan=Chūzan|Çuzan
Connacht=Connacht|Connacht
Dali=Dali|Dali
Darfur=Darfuri|Darfur
Deccan=Deccan|Dekkan
Demak=Demak|Demak
East Java=East Javanese|Doğu Cava
Etruria=Etrurian|Etrurya
Futa Jallon=Futa Jallon|Futa Callon
Futa Toro=Futa Toro|Futa Toro
Gaelic Ireland=Gaelic Irish|Gal İrlanda
Gahadavalas=Gahadavala|Gahadavala
Gao=Gao|Gao
Gorkha=Gorkha|Gorkha
Great Horde=Great Horde|Büyük Orda
Greater Poland=Greater Polish|Büyük Polonya
Haudenosaunee=Haudenosaunee|Haudenosaunee
Hiraizumi=Hiraizumi|Hiraizumi
Ifat=Ifat|İfat
Imerina=Merina|İmerina
Injuids=Injuid|İncüoğulları
Iraqi Seljuks=Seljuk|Selçuklu
Jolof=Jolof|Colof
Jurchens=Jurchen|Curçen
Kabul=Kabul|Kabil
Kalinga=Kalinga|Kalinga
Kanto=Kantō|Kanto
Karakhanids=Karakhanid|Karahanlı
Kartids=Kartid|Kert
Kashgaria=Kashgarian|Kaşgar
Kashmir=Kashmiri|Keşmir
Kotte=Kotte|Kotte
Kraków=Kraków|Krakov
Leinster=Leinster|Leinster
Lithuanians=Lithuanian|Litvan
Lunda=Lunda|Lunda
Madurai=Madurai|Madurai
Moghulistan=Moghul|Moğolistan
Montferrat=Montferrat|Montferrat
Muisca=Muisca|Muiska
Munster=Munster|Munster
Muscat and Oman=Omani|Umman
Muzaffarids=Muzaffarid|Muzafferî
Nayakas=Nayaka|Nayaka
Ndebele=Ndebele|Ndebele
Nejd and Hasa=Najdi|Necid
Nepal and Bhutan=Nepalese|Nepal
Nyamwezi=Nyamwezi|Nyamwezi
Obotrites=Obotrite|Obotrit
Odisha=Odia|Odişa
Pasai=Pasai|Pasai
Pinya=Pinya|Pinya
Pomeranians=Pomeranian|Pomeranya
Prussians=Prussian|Prusya
Qara Khitai=Qara Khitai|Karahıtay
Qarmatians=Qarmatian|Karmatî
Raj of Sarawak=Sarawak|Sarawak
Riau-Lingga=Riau-Lingga|Riau-Lingga
Rozvi=Rozvi|Rozvi
Rwanda-Burundi=Rwandan-Burundian|Ruanda-Burundi
Saint-Domingue=Saint-Dominguan|Saint-Domingue
Sarawak=Sarawak|Sarawak
Sarbadars=Sarbadar|Serbedar
Segou=Segou|Segu
Senas=Sena|Sena
Senussi Order=Senussi|Senûsî
Sibir=Sibir|Sibir
Sindh=Sindhi|Sind
Southern Court=Southern Court|Güney Sarayı
Sukhothai=Sukhothai|Sukhothai
Takrur=Takrur|Takrur
Ternate=Ternate|Ternate
Thomond=Thomond|Thomond
Tidore=Tidore|Tidore
Toltecs=Toltec|Tolteks
Toucouleur Empire=Toucouleur|Tukuler
Ulster=Ulster|Ulster
Wadai=Wadai|Vadai
Welf=Welf|Welf
Yadavas=Yadava|Yadava
Yarkent=Yarkent|Yarkent
Zagwe=Zagwe|Zagwe
Đàng Ngoài=Đàng Ngoài|Đàng Ngoài
Đàng Trong=Đàng Trong|Đàng Trong
"""

def build() -> dict:
    dem = {}
    for line in D.strip().splitlines():
        k, v = line.split("=", 1)
        en, tr = v.split("|")
        dem[k] = [en, tr]
    return {"given": GIVEN, "demonyms": dem, "persons": PERSONS, "titles": TITLES, "title_suffix": TITLE_SUFFIX}


def main() -> None:
    out = build()
    path = os.path.join(ROOT, "data", "names", "terms_tr.json")
    json.dump(out, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=0, sort_keys=True)
    print("given", len(out["given"]), "demonyms", len(out["demonyms"]))


if __name__ == "__main__":
    main()
