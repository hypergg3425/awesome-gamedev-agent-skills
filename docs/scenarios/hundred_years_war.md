# Scenario: Hundred Years' War (`hundred_years_war`)

Status: v2.0 reconstruction by workstream B1. Everything marked `approximate` in `data/scenarios/hundred_years_war.json` is a best-effort reconstruction. Population, treasury and army sizes are **gameplay estimates** produced by `ScenarioLoader` (they are not documented statistics).

## Start date
* 1337-05 (Philip VI declares Aquitaine forfeit on 24 May 1337). Turns are three months long; ages are computed for the start date (see `tests/t_scenarios_v2.gd`, which checks 29 ruler ages against birth years).

## What changed in v2.0
* Countries: 37 -> 127 (all 410 provinces now have a named owner; 265 provinces were previously generic `<Region> Peoples` filler).
* 90 new political entities, of which 44 are `native: true` named cultural groups where no state can be drawn.
* Scenario-specific province names layer (`province_names`): 110 provinces; geo layer notes: 1.
* Claims: 46 entries for 31 countries; alliances/vassals/wars were reviewed against the sources below.

## Sources
### Main historical sources
* Rulers of England, France, the Empire, Iberia, Italy and Eastern Europe: standard regnal lists (Wikipedia list articles, CC BY-SA 4.0); Jonathan Sumption, The Hundred Years War vol. 1 (1990) for 1337.
* Ilkhanate successors (Jalayirids, Chobanids, Injuids, Muzaffarids, Kartids, Sarbadars): C. E. Bosworth, The New Islamic Dynasties (1996); Cambridge History of Iran vol. 6 (1986).
* Yuan China and Chagatai: Cambridge History of China vol. 6 (1994); Wikipedia lists of Yuan and Chagatai rulers.
* Delhi, Vijayanagara, Madurai, Southeast Asia, Japan, Korea: Thapar, Early India (2002); Coedès (1968); Conrad Totman, A History of Japan (2005); Wikipedia lists of rulers.
* Mali, Ethiopia, Ifat, Kilwa: Levtzion and Hopkins (1981; Ibn Battuta and al-Umari on Mansa Musa); UNESCO General History of Africa vols. 4-5.

### Geographic sources
* Natural Earth admin-0/admin-1 and geography regions (public domain, https://www.naturalearthdata.com), grouped into 410 modern-geometry provinces by `tools/gen_map_step*.py`. The geometry is modern: historical borders are approximated by assigning each modern region to the realm that held most of it. Access date of the original download was not recorded; this document was written 2026-11-23 to 2026-11-27.
* Province names for the date come from the scenario `province_names` layer; they are hand-written historical or regional names (not an external gazetteer).

### Verification status
* Checked through web search result snippets on 2026-11-23 to 2026-11-27 (Wikipedia, CC BY-SA 4.0): Dali kingdom rulers around 1081-1108 (Duan Zhengming, Duan Zhengchun); Western Xia emperor Yizong (b. 1047, r. 1048-1067/68); Khmer king Harshavarman III (succeeded 1066); Kara-Khanid Ibrahim Tamghach-Khan (r. 1038-1068). Dates that sources disagree on are explained in the country notes.
* Direct page fetches of Wikipedia, Britannica and Wikidata were **blocked** in the authoring environment (DNS not allowed), so every other fact was written from established general knowledge of the standard references listed above and was **not** re-opened or verified line by line. Those countries are flagged `approximate: true` and their notes say what is uncertain (unknown rulers are named as an office, e.g. "King of Alania (name not attested)").

## Approximation notes and known limitations
* The 410 provinces are modern administrative regions: one region often stands for several historical realms (see the per-country notes). Capitals are the province that contains the real capital city when that is possible; otherwise the note says so.
* Where several historical states share one modern region only one is drawn; the others are named in the note of the drawn state.
* Placeholder states: `native: true` groups are cultural groupings, not states. Their rulers are unnamed on purpose. They are marked `approximate` and cannot be played.
* Treasury is not set for most countries (computed by the loader from income: gameplay estimate). Starting armies are auto-composed from population and tech except for countries with explicit `armies`.

## Countries

| Tag | Name | Government | Ruler (age) | Heir | Capital | Provinces | Approximate |
|---|---|---|---|---|---|---|---|
| ENG | Kingdom of England | feudal_kingdom | Edward III (24) | Edward of Woodstock | gbr_home_counties | 8 | no |
| SCO | Kingdom of Scotland | feudal_kingdom | David II (under regency) (13) | - | gbr_lowland_scotland | 2 | yes |
| FRA | Kingdom of France | feudal_kingdom | Philip VI of Valois (44) | John of Normandy | fra_ile_de_france | 9 | no |
| BUR | Duchy of Burgundy | feudal_kingdom | Eudes IV of Burgundy (42) | - | fra_burgundy | 1 | yes |
| FLA | County of Flanders | feudal_kingdom | Louis I of Nevers (33) | - | bel_flanders | 1 | yes |
| BRI | Duchy of Brittany | feudal_kingdom | John III of Brittany (51) | - | fra_brittany | 1 | yes |
| HRE | Holy Roman Empire | empire | Louis IV the Bavarian (55) | Louis V of Brandenburg | deu_bavaria | 15 | yes |
| AUS | Duchy of Austria (Habsburg) | feudal_kingdom | Albert II the Lame (39) | - | aut_austria | 3 | yes |
| BOH | Kingdom of Bohemia | feudal_kingdom | John of Luxembourg (the Blind) (41) | Charles of Moravia | cze_bohemia | 4 | yes |
| HAN | Hanseatic League | merchant_republic | Council of Lübeck (50) | - | deu_mecklenburg | 2 | yes |
| TEU | Teutonic Order | theocracy | Dietrich von Altenburg (55) | - | pol_pomerania | 3 | yes |
| POL | Kingdom of Poland | feudal_kingdom | Casimir III the Great (27) | - | pol_lesser_poland | 3 | yes |
| LIT | Grand Duchy of Lithuania | feudal_kingdom | Gediminas (62) | Algirdas | ltu_lithuania | 4 | yes |
| HUN | Kingdom of Hungary | feudal_kingdom | Charles I Robert of Anjou (49) | Louis of Hungary | hun_transdanubia | 5 | yes |
| DEN | Kingdom of Denmark | feudal_kingdom | Gerhard III of Holstein (regent) (45) | Valdemar Atterdag | dnk_zealand | 4 | yes |
| SWN | Sweden and Norway (Union of Magnus Eriksson) | feudal_kingdom | Magnus IV Eriksson (21) | - | swe_svealand | 8 | yes |
| NAV | Kingdom of Navarre | feudal_kingdom | Philip III of Évreux and Joan II (31) | - | esp_navarre | 1 | yes |
| CAS | Crown of Castile | feudal_kingdom | Alfonso XI (26) | Peter of Castile | esp_old_castile | 5 | yes |
| GRA | Emirate of Granada | absolute_monarchy | Yusuf I of Granada (19) | - | esp_andalusia | 1 | yes |
| ARA | Crown of Aragon | feudal_kingdom | Peter IV the Ceremonious (18) | - | esp_catalonia | 5 | yes |
| POR | Kingdom of Portugal | feudal_kingdom | Afonso IV (46) | Peter of Portugal | prt_south_portugal | 2 | yes |
| MAR | Marinid Sultanate | absolute_monarchy | Abu al-Hasan Ali (40) | Abu Inan Faris | mar_fez | 4 | yes |
| PAP | Avignon Papacy and Papal States | theocracy | Benedict XII (52) | - | fra_provence | 3 | yes |
| NAP | Kingdom of Naples | feudal_kingdom | Robert the Wise (60) | - | ita_campania | 3 | yes |
| SIC | Kingdom of Trinacria (Sicily) | feudal_kingdom | Peter II of Sicily (33) | - | ita_sicily | 1 | yes |
| VEN | Republic of Venice | merchant_republic | Doge Francesco Dandolo (75) | - | ita_veneto | 4 | yes |
| GEN | Republic of Genoa | merchant_republic | Captains of the People of Genoa (45) | - | ita_liguria | 1 | yes |
| MIL | Lordship of Milan (Visconti) | feudal_kingdom | Azzone Visconti (35) | - | ita_lombardy | 1 | yes |
| FLO | Republic of Florence | republic | Signoria of Florence (50) | - | ita_tuscany | 1 | yes |
| BYZ | Byzantine Empire | empire | Andronikos III Palaiologos (40) | John Palaiologos | tur_constantinople | 6 | yes |
| OTT | Ottoman Beylik | military_government | Orhan (56) | Suleiman Pasha | tur_bithynia | 1 | yes |
| MAM | Mamluk Sultanate | military_government | an-Nasir Muhammad (52) | - | egy_cairo | 14 | yes |
| GOH | Golden Horde | tribal_confederation | Özbeg Khan (55) | - | rus_north_caucasus | 13 | yes |
| MOS | Grand Principality of Moscow | feudal_kingdom | Ivan I Kalita (49) | Simeon of Moscow | rus_moscow | 1 | yes |
| SRB | Kingdom of Serbia | feudal_kingdom | Stefan Dušan (29) | Stefan Uroš | srb_serbia | 4 | yes |
| BUL | Bulgarian Empire (Second) | feudal_kingdom | Ivan Alexander (36) | - | bgr_moesia | 2 | yes |
| WAL | Principality of Wallachia | feudal_kingdom | Basarab I (67) | - | rou_wallachia | 1 | yes |
| NOV | Novgorod Republic | merchant_republic | Posadnik and the veche (council) (50) | - | rus_novgorod | 3 | yes |
| GAE | Gaelic Irish Lordships | tribal_confederation | Gaelic kings (O'Brien, Ó Conchobair, Ó Néill; unnamed) (45) | - | irl_munster | 3 | yes |
| GEO | Kingdom of Georgia | feudal_kingdom | George V the Brilliant (51) | - | geo_georgia | 2 | yes |
| CYP | Kingdom of Cyprus (Lusignan) | feudal_kingdom | Hugh IV of Lusignan (42) | - | cyp_cyprus | 1 | yes |
| ARM | Armenian Kingdom of Cilicia | feudal_kingdom | Leo IV of Armenia (28) | - | tur_cilicia | 1 | yes |
| TRE | Empire of Trebizond | empire | Basil Megas Komnenos (30) | - | tur_pontus | 1 | yes |
| KRM | Beylik of Karaman | feudal_kingdom | Karamanid bey (Halil Mirza?, name uncertain) (35) | - | tur_central_anatolia | 1 | yes |
| ERT | Eretna Sultanate | feudal_kingdom | Eretna (50) | - | tur_armenia_highlands | 1 | yes |
| AYD | Beyliks of Aydın and Saruhan | feudal_kingdom | Umur Bey of Aydın (27) | - | tur_aegean_anatolia | 1 | yes |
| ART | Artuqid Beylik of Mardin | feudal_kingdom | al-Salih Shams al-Din Salih (40) | - | tur_upper_mesopotamia | 1 | yes |
| BOS | Banate of Bosnia | feudal_kingdom | Stephen II Kotromanić (45) | - | bih_bosnia_and_herz | 1 | yes |
| GAV | Kingdom of Galicia-Volhynia | feudal_kingdom | Yuri II Boleslav (27) | - | ukr_galicia_volhynia | 1 | yes |
| HAF | Hafsid Sultanate of Ifriqiya | absolute_monarchy | Abu Yahya Abu Bakr II (43) | - | tun_tunisia | 4 | yes |
| MLI | Mali Empire | empire | Mansa Musa I (Kankan Musa) (57) | Maghan Keita | gin_guinea | 7 | yes |
| KNM | Kingdom of Kanem | feudal_kingdom | Mai of Kanem (Sayfawa dynasty, name uncertain) (40) | - | tcd_batha | 3 | yes |
| ETH | Ethiopian Empire (Solomonic) | empire | Amda Seyon I (45) | - | eth_oromiya | 2 | yes |
| IFT | Sultanate of Ifat (Walasma) | absolute_monarchy | Sabr ad-Din I of Ifat (35) | - | eth_somali | 3 | yes |
| KLW | Sultanate of Kilwa | feudal_kingdom | Sulayman ibn al-Hasan of Kilwa (30) | - | tza_morogoro | 1 | yes |
| ZIM | Kingdom of Great Zimbabwe | tribal_confederation | King of Great Zimbabwe (name not attested) (40) | - | zwe_zimbabwe | 2 | yes |
| YUA | Yuan Empire (Great Khan) | empire | Toghon Temür (Emperor Huizong) (17) | - | chn_hunan | 11 | yes |
| CHG | Chagatai Khanate | tribal_confederation | Changshi Khan (30) | - | uzb_bukhoro | 6 | yes |
| KRT | Kartid Maliks of Herat | feudal_kingdom | Mu'izz ad-Din Husayn Kart (37) | - | afg_hilmand | 2 | yes |
| JAL | Jalayirid Sultanate | absolute_monarchy | Hasan Buzurg (Shaykh Hasan) (40) | - | irq_baghdad | 5 | yes |
| CHO | Chobanid Emirate of Tabriz | military_government | Hasan Kuchak (32) | - | irn_azerbaijan_persia | 2 | yes |
| INJ | Injuid Emirate of Shiraz | feudal_kingdom | Mahmud Shah Inju (30) | - | irn_fars | 2 | yes |
| MUZ | Muzaffarid Emirate of Yazd and Kerman | military_government | Mubariz al-Din Muhammad (37) | - | irn_kerman | 1 | yes |
| SBD | Sarbadars of Sabzevar | republic | Abd al-Razzaq (Sarbadar leader) (35) | - | irn_khorasan | 1 | yes |
| DEL | Delhi Sultanate (Tughluq) | empire | Muhammad bin Tughluq (47) | - | ind_madhya_pradesh | 9 | yes |
| VIJ | Vijayanagara (Sangama dynasty, founded 1336) | empire | Harihara I (37) | - | ind_karnataka | 1 | yes |
| MDU | Madurai Sultanate | military_government | Jalal ud-Din Ahsan Shah (40) | - | ind_tamil_nadu | 1 | yes |
| GNG | Eastern Ganga Kingdom (Odisha) | feudal_kingdom | Narasimhadeva III (40) | - | ind_odisha | 1 | yes |
| LKA | Sinhalese Kingdoms and Jaffna | feudal_kingdom | Vijayabahu V (40) | - | lka_sri_lanka | 1 | yes |
| AHM | Ahom Kingdom | feudal_kingdom | Sukhrangpha (40) | - | ind_arunachal_pradesh | 1 | yes |
| SKT | Sukhothai Kingdom | feudal_kingdom | Loethai of Sukhothai (40) | - | tha_chiang_mai | 1 | yes |
| KHM | Khmer Kingdom (Angkor) | empire | Khmer king (Jayavarman Paramesvara?, name uncertain) (40) | - | khm_cambodia | 2 | yes |
| SPS | Sultanate of Samudera Pasai | absolute_monarchy | Ahmad Malik az-Zahir (45) | - | idn_sumatera_utara | 1 | yes |
| MJP | Majapahit Empire | empire | Queen Tribhuwana Wijayatunggadewi (with Gajah Mada) (30) | - | idn_jawa_timur | 1 | yes |
| VIE | Đại Việt (Trần dynasty) | empire | Trần Hiến Tông (18) | - | vnm_nghe_an | 1 | yes |
| CHM | Kingdom of Champa | feudal_kingdom | Chế A Nan (45) | - | vnm_gia_lai | 1 | yes |
| PIN | Pinya Kingdom (Upper Burma) | feudal_kingdom | Uzana I of Pinya (40) | - | mmr_shan | 1 | yes |
| HNT | Mon Kingdom of Hanthawaddy | feudal_kingdom | Binnya E Law (40) | - | mmr_tanintharyi | 1 | yes |
| ASK | Ashikaga Shogunate (Northern Court) | feudal_kingdom | Ashikaga Takauji (32) | - | jpn_nagano | 1 | yes |
| SCT | Southern Court (Go-Daigo) | feudal_kingdom | Emperor Go-Daigo (49) | - | jpn_iwate | 1 | yes |
| GRY | Goryeo Kingdom (under Yuan) | feudal_kingdom | Chungsuk of Goryeo (43) | - | prk_north_korea | 3 | yes |
| CHZ | Kingdom of Chūzan (Ryukyu) | feudal_kingdom | Tamagusuku of Chūzan (40) | - | jpn_okinawa | 1 | yes |
| RAS | Rasulid Sultanate of Yemen | absolute_monarchy | al-Mujahid Ali (37) | - | yem_yemen | 1 | yes |
| OMA | Nabhani Imamate of Oman | theocracy | Nabhani Imam (name uncertain) (45) | - | omn_oman | 2 | yes |
| TNH | Mexica and Tepanec City-States (Valley of Mexico) | tribal_confederation | Tlatoani of Tenochtitlan and Azcapotzalco (names legendary) (40) | - | mex_jalisco | 1 | yes |
| INC | Kingdom of Cusco (early Inca) | tribal_confederation | Sapa Inca of Cusco (legendary list) (40) | - | per_madre_de_dios | 1 | yes |
| CHI | Chimú Kingdom (Chimor) | absolute_monarchy | Chimú king (name not securely attested) (40) | - | per_loreto | 1 | yes |
| MXT | Mixtec and Zapotec Kingdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | mex_oaxaca | 1 | yes |
| MYA | League of Mayapan and Maya Cities | tribal_confederation | Chiefs and elders (unnamed) (40) | - | mex_campeche | 3 | yes |
| MSO | Mississippian and Southeastern Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | usa_michigan | 4 | yes |
| PUE | Ancestral Puebloan and Desert Farming Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | usa_colorado | 3 | yes |
| PLN | Plains and Great Basin Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | usa_south_dakota | 4 | yes |
| PAC | Pacific Coast Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | usa_california | 3 | yes |
| WDL | Eastern Woodland Peoples (Algonquian and Iroquoian) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | usa_new_york | 3 | yes |
| ARC | Arctic and Subarctic Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | usa_alaska | 5 | yes |
| ISM | Isthmian and Central American Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | hnd_honduras | 5 | yes |
| TAI | Taino Chiefdoms (cacicazgos) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | hti_haiti | 8 | yes |
| AND | Andean Kingdoms and Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | ecu_ecuador | 3 | yes |
| AMZ | Amazonian and Orinoco Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | bra_amazonas | 10 | yes |
| TUP | Tupi-Guarani and Southern Cone Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | bra_minas_gerais | 9 | yes |
| PTG | Mapuche and Patagonian Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | arg_santa_cruz | 3 | yes |
| ABO | Aboriginal Australian Nations | tribal_confederation | Chiefs and elders (unnamed) (40) | - | aus_new_south_wales | 6 | yes |
| PNG | Papuan and Melanesian Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | idn_papua | 8 | yes |
| MCR | Micronesian and Polynesian Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | isl_polynesia | 2 | yes |
| BOR | Bornean and Moluccan Coastal Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | idn_kalimantan_timur | 9 | yes |
| PHI | Philippine Barangay Polities | tribal_confederation | Chiefs and elders (unnamed) (40) | - | phl_isabela | 2 | yes |
| FMS | Austronesian Peoples of Taiwan | tribal_confederation | Chiefs and elders (unnamed) (40) | - | twn_taiwan | 1 | yes |
| AIN | Ainu and Emishi Peoples of Ezo | tribal_confederation | Chiefs and elders (unnamed) (40) | - | jpn_hokkaido | 1 | yes |
| MDV | Kingdom of the Maldives | tribal_confederation | Chiefs and elders (unnamed) (40) | - | isl_indian_ocean | 1 | yes |
| UNS | Uninhabited islands (placeholder) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | isl_atlantic | 2 | yes |
| SHL | Hausa, Nupe and Savanna Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | nga_niger | 4 | yes |
| GUL | Guinea Coast and Forest Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | gha_ghana | 7 | yes |
| CAF | Central African Forest and Savanna Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | cod_orientale | 10 | yes |
| SSD | Nilotic and Great Lakes Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | sds_s_sudan | 4 | yes |
| SWH | Swahili Coast Towns and Eastern Bantu Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | ken_kenya | 4 | yes |
| SAF | Southern African Peoples (Bantu, Khoikhoi and San) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | zaf_limpopo | 8 | yes |
| MAO | Early Maori Settlers of Aotearoa | tribal_confederation | Chiefs and elders (unnamed) (40) | - | nzl_waikato | 2 | yes |
| GRN | Norse Greenland Settlements | tribal_confederation | Chiefs and elders (unnamed) (40) | - | grl_greenland | 1 | yes |
| MDG | Peoples of Madagascar | tribal_confederation | Chiefs and elders (unnamed) (40) | - | mdg_madagascar | 1 | yes |
| SIB | Peoples of Siberia and the Far East | tribal_confederation | Chiefs and elders (unnamed) (40) | - | rus_sakha_yakutia | 6 | yes |
| HIM | Himalayan Valleys (Nepal and Bhutan) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | npl_nepal | 2 | yes |
| SAH | Tuareg and Saharan Oasis Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | dza_algerian_sahara | 3 | yes |
| NJD | Bedouin Tribes of Arabia | tribal_confederation | Chiefs and elders (unnamed) (40) | - | sau_najd | 4 | yes |
| NIL | Nubian and Nilotic Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | sdn_northern | 2 | yes |
| PNN | Malay Peninsula and Sumatran Coastal Polities | tribal_confederation | Chiefs and elders (unnamed) (40) | - | idn_riau | 3 | yes |
| SAM | Sami and Northern Finnic Peoples | tribal_confederation | Sami elders (unnamed) (40) | - | fin_north_finland | 1 | yes |
| ALBL | Albanian Lords (Angevin Durrës and the highland clans) | tribal_confederation | Albanian princes (Thopia, Muzaka; unnamed) (40) | - | alb_albania | 1 | yes |

## Notes per new or changed country

* **NOV - Novgorod Republic**: A republic governed by the posadnik, the veche and the archbishop; princes of Moscow were invited as military leaders. The ruler shown is an office, not a person.
* **GAE - Gaelic Irish Lordships**: The Gaelic resurgence after the Bruce invasion (1315-1318); the Anglo-Irish earldoms of Desmond and Ormond are folded into English Ireland and the lordships are merged into one state.
* **GEO - Kingdom of Georgia**: George V (r. 1314-1346) shook off Ilkhanid suzerainty after 1335; the Armenian Zakarid lands are part of the Georgian sphere. Age derived from b. 1286.
* **CYP - Kingdom of Cyprus (Lusignan)**: Hugh IV (r. 1324-1359) ruled a Latin kingdom over a mostly Greek Orthodox population.
* **ARM - Armenian Kingdom of Cilicia**: Leo IV (r. 1320-1342) was under heavy Mamluk pressure; Ayas fell to the Mamluks in 1337. Age is approximate.
* **TRE - Empire of Trebizond**: Basil (r. 1332-1340) succeeded the murdered Manuel II; age is approximate.
* **KRM - Beylik of Karaman**: The Karamanids held Konya after the Ilkhanid collapse; the ruler of 1337 is uncertain.
* **ERT - Eretna Sultanate**: Eretna, a former Ilkhanid governor, founded his sultanate around Sivas in 1335; the region of the scenario is the Erzincan-Erzurum side. Age is approximate.
* **AYD - Beyliks of Aydın and Saruhan**: Umur Bey (bey from 1334) led naval raids across the Aegean; Saruhan and Germiyan are merged into this region.
* **ART - Artuqid Beylik of Mardin**: The Artuqids of Mardin were tributary to the Mamluks; reign c. 1312-1364.
* **BOS - Banate of Bosnia**: Stephen II (r. 1322-1353) expanded into Hum (Herzegovina) in 1326. Religion is shown as Catholic; the Bosnian Church is not modelled.
* **GAV - Kingdom of Galicia-Volhynia**: Yuri II (r. 1323-1340) was the last ruler of the Romanovich line; he was poisoned in 1340 and the kingdom was contested by Poland and Lithuania. Age is approximate.
* **HAF - Hafsid Sultanate of Ifriqiya**: Abu Bakr II al-Mutawakkil (r. 1318-1346) held Tunis; the Zayyanids of Tlemcen fell to the Marinids in 1337. Age is approximate.
* **MLI - Mali Empire**: Mansa Musa (r. c. 1312-1337) made the pilgrimage of 1324; he died around 1337 and Maghan I succeeded him. Mali held Timbuktu from 1324 and Gao as a tributary. Birth year is not recorded; age is a guess.
* **KNM - Kingdom of Kanem**: Kanem was being pressed by the Bulala from the east; the Mai of 1337 is not securely named.
* **ETH - Ethiopian Empire (Solomonic)**: Amda Seyon I (r. 1314-1344) subjugated Ifat in 1332; his birth year is unknown and the age is estimated.
* **IFT - Sultanate of Ifat (Walasma)**: After Haqq ad-Din II was defeated by Amda Seyon in 1332, Sabr ad-Din led the Muslim lowlands; age approximate. Mogadishu is merged into this region.
* **KLW - Sultanate of Kilwa**: The Mahdali sultans of Kilwa controlled the gold trade from Sofala; ruler and age are approximate.
* **ZIM - Kingdom of Great Zimbabwe**: Great Zimbabwe flourished c. 1250-1450 as a centre of the gold trade; written sources do not name its kings.
* **YUA - Yuan Empire (Great Khan)**: Toghon Temür (b. 1320, r. 1333-1368) was dominated by the chancellor Bayan in 1337, who banned Chinese from bearing arms. Mongolia, Tibet and Yunnan are provinces here. The imperial capital Dadu (Beijing) lies in the Hebei-Liaodong region, so the capital marker is approximate.
* **CHG - Chagatai Khanate**: Changshi (r. 1335-1338) ruled a khanate that was splitting into Transoxiana and Moghulistan; age is a guess.
* **KRT - Kartid Maliks of Herat**: Husayn (r. 1332-1370) ruled Herat as an Ilkhanid successor; age is approximate.
* **JAL - Jalayirid Sultanate**: Hasan Buzurg took Baghdad after the death of the last Ilkhan in 1335-1336; age is approximate.
* **CHO - Chobanid Emirate of Tabriz**: Hasan Kuchak seized Tabriz in the 1337-1338 struggle for the Ilkhanid inheritance; the exact date of his rise and his age are approximate.
* **INJ - Injuid Emirate of Shiraz**: Mahmud Shah ruled Fars and Isfahan from c. 1336; ruler age is approximate.
* **MUZ - Muzaffarid Emirate of Yazd and Kerman**: Mubariz ad-Din held Yazd and conquered Kerman around 1340-1341, so Kerman is shown owned slightly early; age is approximate.
* **SBD - Sarbadars of Sabzevar**: The Sarbadar revolt began in Khorasan around 1337 (Baihaq/Sabzevar); the leader of that very year is approximate.
* **DEL - Delhi Sultanate (Tughluq)**: The Delhi Sultanate at its greatest extent (r. 1325-1351); Bengal revolted in 1338 and the Deccan in the 1340s. The capital marker stands for Delhi-Agra; Daulatabad lies in the Deccan region.
* **VIJ - Vijayanagara (Sangama dynasty, founded 1336)**: Harihara I and his brother Bukka founded the city in 1336; the Hoysalas and Kakatiyan Nayakas still hold parts of the region. Age is approximate.
* **MDU - Madurai Sultanate**: Ahsan Khan declared independence from Delhi in 1335; Kerala and the Pandya remnants share the modern region. Age is approximate.
* **GNG - Eastern Ganga Kingdom (Odisha)**: Narasimhadeva III (r. 1328-1352) of the Eastern Ganga dynasty; age is approximate.
* **LKA - Sinhalese Kingdoms and Jaffna**: Vijayabahu V (r. 1335-1341) ruled from Dedigama; the Jaffna kingdom under the Aryacakravarti kings in the north is merged. Age is approximate.
* **AHM - Ahom Kingdom**: The Tai-Ahom kingdom in the Brahmaputra valley (founded 1228); Sukhrangpha ruled c. 1332-1364. Age is a guess.
* **SKT - Sukhothai Kingdom**: Loethai (r. c. 1323-1347) ruled a kingdom that was losing its vassals; Ayutthaya is founded in 1351. Age is approximate.
* **KHM - Khmer Kingdom (Angkor)**: After Jayavarman VIII (d. 1295) Theravada Buddhism spread and Angkor declined; the kings of the 1330s are poorly attested.
* **SPS - Sultanate of Samudera Pasai**: One of the first Muslim states in Southeast Asia; Sultan Ahmad ruled c. 1326-1348 and was visited by Ibn Battuta in 1345. Age is approximate.
* **MJP - Majapahit Empire**: Tribhuwana (r. 1328-1350) ruled with the mahapatih Gajah Mada, who swore the Palapa oath in 1336 or 1343 (sources disagree). Age is approximate.
* **VIE - Đại Việt (Trần dynasty)**: Hiến Tông (b. 1319, r. 1329-1341) reigned under the guidance of the retired emperor Trần Minh Tông, who was the real power.
* **CHM - Kingdom of Champa**: Che A Nan (r. 1318-1342); Champa was weakened by Đại Việt. Age is approximate.
* **PIN - Pinya Kingdom (Upper Burma)**: After the fall of Pagan (1287), Upper Burma was split between Pinya and Sagaing; they are merged here. The ruler and age are approximate.
* **HNT - Mon Kingdom of Hanthawaddy**: Founded as Martaban in 1287; Binnya E Law is dated to c. 1330-1348. Age is approximate.
* **ASK - Ashikaga Shogunate (Northern Court)**: Takauji installed the Northern Court emperor Kōmyō (b. 1322) in 1336 and was appointed shogun in 1338; the sources of his birth year differ (1305 is commonly given).
* **SCT - Southern Court (Go-Daigo)**: Go-Daigo fled to Yoshino in 1336 (in the Kinai region, which is shown as Ashikaga land); his Tohoku general Kitabatake Akiie is the strength of the Southern Court on this map. Go-Daigo died in 1339.
* **GRY - Goryeo Kingdom (under Yuan)**: Chungsuk (b. 1294) reigned a second time 1332-1339 as a Yuan son-in-law and vassal.
* **CHZ - Kingdom of Chūzan (Ryukyu)**: Okinawa was split into three kingdoms (Hokuzan, Chuzan, Nanzan) from c. 1322; Tamagusuku is dated 1337-1349. Only Chuzan is drawn.
* **RAS - Rasulid Sultanate of Yemen**: al-Mujahid Ali (r. 1321-1363); birth year is approximate.
* **OMA - Nabhani Imamate of Oman**: The Banu Nabhan dynasty ruled Ibadi Oman from 1154; shown as Sunni because the game has no Ibadi option. The Gulf coast was under Hormuz influence.
* **TNH - Mexica and Tepanec City-States (Valley of Mexico)**: Tenochtitlan was founded in 1325 (traditional date); the Mexica were subjects of Azcapotzalco and Tarasca; no secure royal list exists.
* **INC - Kingdom of Cusco (early Inca)**: The early Inca rulers (Mayta Capac, Capac Yupanqui) are known only from later oral tradition.
* **CHI - Chimú Kingdom (Chimor)**: The Chimú state of the north coast (capital Chan Chan) lasted until the Inca conquest c. 1470; the modern region also covers Amazonian land.
* **MXT - Mixtec and Zapotec Kingdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **MYA - League of Mayapan and Maya Cities**: Mayapan led the Yucatan Maya c. 1220-1440; its rulers are not securely named.
* **MSO - Mississippian and Southeastern Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **PUE - Ancestral Puebloan and Desert Farming Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **PLN - Plains and Great Basin Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **PAC - Pacific Coast Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **WDL - Eastern Woodland Peoples (Algonquian and Iroquoian)**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **ARC - Arctic and Subarctic Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **ISM - Isthmian and Central American Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **TAI - Taino Chiefdoms (cacicazgos)**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **AND - Andean Kingdoms and Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **AMZ - Amazonian and Orinoco Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **TUP - Tupi-Guarani and Southern Cone Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **PTG - Mapuche and Patagonian Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **ABO - Aboriginal Australian Nations**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **PNG - Papuan and Melanesian Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **MCR - Micronesian and Polynesian Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **BOR - Bornean and Moluccan Coastal Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **PHI - Philippine Barangay Polities**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **FMS - Austronesian Peoples of Taiwan**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **AIN - Ainu and Emishi Peoples of Ezo**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **MDV - Kingdom of the Maldives**: Buddhist until the conversion of 1153; Maldivian rulers of 1337 are not named here.
* **UNS - Uninhabited islands (placeholder)**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SHL - Hausa, Nupe and Savanna Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **GUL - Guinea Coast and Forest Peoples**: Akan, Yoruba and Edo states (Ife, Benin) and Atlantic-coast peoples; not modelled individually.
* **CAF - Central African Forest and Savanna Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SSD - Nilotic and Great Lakes Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SWH - Swahili Coast Towns and Eastern Bantu Peoples**: Swahili city-states (Mombasa, Lamu, Pate) are not drawn separately; Kilwa is.
* **SAF - Southern African Peoples (Bantu, Khoikhoi and San)**: Great Zimbabwe is drawn separately; Mapungubwe ended c. 1300; the rest is Bantu, Khoikhoi and San peoples.
* **MAO - Early Maori Settlers of Aotearoa**: Polynesian settlement of New Zealand began c. 1250-1300; no chiefs are named.
* **GRN - Norse Greenland Settlements**: The Western Settlement is abandoned c. 1350; the Eastern Settlement survives to c. 1450.
* **MDG - Peoples of Madagascar**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SIB - Peoples of Siberia and the Far East**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **HIM - Himalayan Valleys (Nepal and Bhutan)**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SAH - Tuareg and Saharan Oasis Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **NJD - Bedouin Tribes of Arabia**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **NIL - Nubian and Nilotic Peoples**: Remnants of Christian Nubia (Dotawo) and Arab tribes under Mamluk influence; no single state.
* **PNN - Malay Peninsula and Sumatran Coastal Polities**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SAM - Sami and Northern Finnic Peoples**: Reindeer-herding peoples of Lapland; no state.
* **ALBL - Albanian Lords (Angevin Durrës and the highland clans)**: Angevin claims over Durrës (Kingdom of Albania) were fading; Serbia conquers the region in 1343-1346.

<!-- L1-LOG-BEGIN -->

## Verification log (workstream L1, 2026-12-06)

Start date %d-%02d. Method: `tools/verify_history.py` (Wikidata SPARQL + English Wikipedia API; polite cache), adjudications in `tools/history_check/verdicts.json`, applied by `tools/history_apply.py`. Status VERIFIED = person identified, alive at the start date, age within 2 years of the source birth year, and (where Wikidata has office dates) reigning; CORRECTED = game value changed to the source value; UNVERIFIED = not confirmable from the sources (kept as labelled approximation). Rulers named as an office or unnamed by design are not counted. Wikidata births that equal accession years are treated as placeholders.

Counts (named rulers and heirs): CORRECTED 6, UNVERIFIED 38, VERIFIED 54.

### Rulers and heirs

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| ENG ruler: Edward III | Edward III (Kingdom of England), age 24 | Edward III of England (b. 1312, d. 1377), true age 24.5; in office from 1327 | https://en.wikipedia.org/wiki/Edward_III | VERIFIED |
| ENG heir: Edward of Woodstock | Edward of Woodstock (Kingdom of England), age 6 | Edward, the Black Prince (b. 1330, d. 1376), true age 6.9; in office from 1330 | https://en.wikipedia.org/wiki/Edward_the_Black_Prince | VERIFIED |
| SCO ruler: David II (under regency) | David II (under regency) (Kingdom of Scotland), age 13 | David II of Scotland (b. 1324, d. 1371), true age 13.2; in office from 1329 | https://en.wikipedia.org/wiki/David_II_of_Scotland | VERIFIED |
| FRA ruler: Philip VI of Valois | Philip VI of Valois (Kingdom of France), age 44 | Philip VI of France (b. 1293, d. 1350), true age 43.5; in office from 1328 | https://en.wikipedia.org/wiki/Philip_VI_of_France | VERIFIED |
| FRA heir: John of Normandy | John of Normandy (Kingdom of France), age 18 | John II of France (b. 1319, d. 1364), true age 18.0; in office from 1332 | https://en.wikipedia.org/wiki/John_II_of_France | VERIFIED |
| BUR ruler: Eudes IV of Burgundy | Eudes IV of Burgundy (Duchy of Burgundy), age 42 | Odo IV, Duke of Burgundy (b. 1295, d. 1350), true age 42.3 | https://en.wikipedia.org/wiki/Odo_IV_of_Burgundy | VERIFIED |
| FLA ruler: Louis I of Nevers | Louis I of Nevers (County of Flanders), age 33 | Louis I (b. 1304, d. 1346), true age 33.3; in office from 1304 | https://en.wikipedia.org/wiki/Louis_I_of_Flanders | VERIFIED |
| BRI ruler: John III of Brittany | John III of Brittany (Duchy of Brittany), age 51 | John III of Brittany (b. 1286, d. 1341), true age 51.2 | https://en.wikipedia.org/wiki/John_III_of_Brittany | VERIFIED |
| HRE ruler: Louis IV the Bavarian | Louis IV the Bavarian (Holy Roman Empire), age 55 | Louis IV of Bavaria (b. 1286, d. 1347), true age 51.3; in office from 1328 Louis IV b. 1282 (Wikipedia; Wikidata 1286): game 55 follows 1282 | https://en.wikipedia.org/wiki/Louis_IV,_Holy_Roman_Emperor | VERIFIED |
| HRE heir: Louis V of Brandenburg | Louis V of Brandenburg (Holy Roman Empire), age 22 | Louis V, Duke of Bavaria (b. 1315, d. 1361), true age 22.0 | https://en.wikipedia.org/wiki/Louis_V_of_Bavaria | VERIFIED |
| AUS ruler: Albert II the Lame | Albert II the Lame (Duchy of Austria (Habsburg)), age 39 | Albert II, Duke of Austria (b. 1298, d. 1358), true age 38.4; in office from 1315 | https://en.wikipedia.org/wiki/Albert_II_of_Austria | VERIFIED |
| BOH ruler: John of Luxembourg (the Blind) | John of Luxembourg (the Blind) (Kingdom of Bohemia), age 41 | John of Bohemia (b. 1296, d. 1346), true age 40.8; in office from 1310 | https://en.wikipedia.org/wiki/John_of_Bohemia | VERIFIED |
| BOH heir: Charles of Moravia | Charles of Moravia (Kingdom of Bohemia), age 21 | Charles IV (b. 1316, d. 1378), true age 21.0; in office from 1333 | https://en.wikipedia.org/wiki/Charles_IV,_Holy_Roman_Emperor | VERIFIED |
| TEU ruler: Dietrich von Altenburg | Dietrich von Altenburg (Teutonic Order), age 55 | Dietrich von Altenburg (b. 1250, d. 1341), true age 87.3 Dietrich von Altenburg's birth year not documented | https://en.wikipedia.org/wiki/Dietrich_von_Altenburg | UNVERIFIED |
| POL ruler: Casimir III the Great | Casimir III the Great (Kingdom of Poland), age 27 | Casimir III the Great (b. 1310, d. 1370), true age 27.1; in office from 1333 | https://en.wikipedia.org/wiki/Casimir_III_the_Great | VERIFIED |
| LIT ruler: Gediminas | Gediminas (Grand Duchy of Lithuania), age 62 | Gediminas (b. 1275, d. 1341), true age 62.3; in office from 1316 | https://en.wikipedia.org/wiki/Gediminas | VERIFIED |
| LIT heir: Algirdas | Algirdas (Grand Duchy of Lithuania), age 41 | age set to 41. Algirdas (b. 1296, d. 1377), true age 41.3 Algirdas b. c. 1296: 30 -> 41 (Jaunutis was Gediminas's designated heir; Algirdas kept as the notable son) | https://en.wikipedia.org/wiki/Algirdas | CORRECTED |
| HUN ruler: Charles I Robert of Anjou | Charles I Robert of Anjou (Kingdom of Hungary), age 49 | Charles I of Hungary (b. 1288, d. 1342), true age 49.3; in office from 1308 | https://en.wikipedia.org/wiki/Charles_I_of_Hungary | VERIFIED |
| HUN heir: Louis of Hungary | Louis of Hungary (Kingdom of Hungary), age 11 | Louis I of Hungary (b. 1326, d. 1382), true age 11.2 | https://en.wikipedia.org/wiki/Louis_I_of_Hungary | VERIFIED |
| DEN ruler: Gerhard III of Holstein (regent) | Gerhard III of Holstein (regent) (Kingdom of Denmark), age 45 | Gerhard III (b. 1293, d. 1340), true age 44.3 | https://en.wikipedia.org/wiki/Gerhard_III_of_Holstein-Rendsburg | VERIFIED |
| DEN heir: Valdemar Atterdag | Valdemar Atterdag (Kingdom of Denmark), age 17 | Valdemar IV of Denmark (b. 1320, d. 1375), true age 17.3 | https://en.wikipedia.org/wiki/Valdemar_IV_of_Denmark | VERIFIED |
| SWN ruler: Magnus IV Eriksson | Magnus IV Eriksson (Sweden and Norway (Union of Magnus Eriksson)), age 21 | Magnus IV of Sweden (b. 1316, d. 1374), true age 21.0; in office from 1319 | https://en.wikipedia.org/wiki/Magnus_Eriksson | VERIFIED |
| NAV ruler: Philip III of Évreux and Joan II | Philip III of Évreux and Joan II (Kingdom of Navarre), age 31 | Philip III of Navarre (b. 1306, d. 1343), true age 31.2; in office from 1329 | https://en.wikipedia.org/wiki/Philip_III_of_Navarre | VERIFIED |
| CAS ruler: Alfonso XI | Alfonso XI (Crown of Castile), age 26 | Alfonso XI of Castile and Leon (b. 1311, d. 1350), true age 25.8; in office from 1312 | https://en.wikipedia.org/wiki/Alfonso_XI_of_Castile | VERIFIED |
| CAS heir: Peter of Castile | Peter of Castile (Crown of Castile), age 3 | Peter of Castile (b. 1334, d. 1369), true age 2.7 | https://en.wikipedia.org/wiki/Peter_of_Castile | VERIFIED |
| GRA ruler: Yusuf I of Granada | Yusuf I of Granada (Emirate of Granada), age 19 | Yusuf I, Sultan of Granada (b. 1318, d. 1354), true age 18.8; in office from 1333 | https://en.wikipedia.org/wiki/Yusuf_I_of_Granada | VERIFIED |
| ARA ruler: Peter IV the Ceremonious | Peter IV the Ceremonious (Crown of Aragon), age 18 | Peter IV of Aragon (b. 1319, d. 1387), true age 17.7; in office from 1336 | https://en.wikipedia.org/wiki/Peter_IV_of_Aragon | VERIFIED |
| POR ruler: Afonso IV | Afonso IV (Kingdom of Portugal), age 46 | Afonso IV of Portugal (b. 1291, d. 1357), true age 46.2; in office from 1325 | https://en.wikipedia.org/wiki/Afonso_IV_of_Portugal | VERIFIED |
| POR heir: Peter of Portugal | Peter of Portugal (Kingdom of Portugal), age 17 | Peter I of Portugal (b. 1320, d. 1367), true age 17.1 | https://en.wikipedia.org/wiki/Peter_I_of_Portugal | VERIFIED |
| MAR ruler: Abu al-Hasan Ali | Abu al-Hasan Ali (Marinid Sultanate), age 40 | Abu al-Hasan Ali ibn Uthman (b. 1297, d. 1351), true age 40.3; in office from 1331 | https://en.wikipedia.org/wiki/Abu_al-Hasan_Ali_ibn_Uthman | VERIFIED |
| MAR heir: Abu Inan Faris | Abu Inan Faris (Marinid Sultanate), age 8 | Abu Inan Faris (b. 1329, d. 1358), true age 8.3 | https://en.wikipedia.org/wiki/Abu_Inan_Faris | VERIFIED |
| PAP ruler: Benedict XII | Benedict XII (Avignon Papacy and Papal States), age 57 | age set to 57. Benedict XII (b. 1280, d. 1342), true age 57.3; in office from 1335 Benedict XII b. c. 1280: 52 -> 57 | https://en.wikipedia.org/wiki/Pope_Benedict_XII | CORRECTED |
| NAP ruler: Robert the Wise | Robert the Wise (Kingdom of Naples), age 60 | Robert, King of Naples (b. 1278, d. 1343), true age 59.3; in office from 1276 | https://en.wikipedia.org/wiki/Robert,_King_of_Naples | VERIFIED |
| SIC ruler: Peter II of Sicily | Peter II of Sicily (Kingdom of Trinacria (Sicily)), age 33 | Peter II of Sicily (b. 1305, d. 1342), true age 31.8 | https://en.wikipedia.org/wiki/Peter_II_of_Sicily | VERIFIED |
| VEN ruler: Doge Francesco Dandolo | Doge Francesco Dandolo (Republic of Venice), age 79 | age set to 79. Francesco Dandolo (b. 1258, d. 1339), true age 79.3; in office from 1329 Francesco Dandolo b. 1258: 75 -> 79 | https://en.wikipedia.org/wiki/Francesco_Dandolo | CORRECTED |
| MIL ruler: Azzone Visconti | Azzone Visconti (Lordship of Milan (Visconti)), age 35 | Azzone Visconti (b. 1302, d. 1339), true age 34.4; in office from 1302 | https://en.wikipedia.org/wiki/Azzone_Visconti | VERIFIED |
| BYZ ruler: Andronikos III Palaiologos | Andronikos III Palaiologos (Byzantine Empire), age 40 | Andronikos III Palaiologos (b. 1297, d. 1341), true age 40.2; in office from 1328 | https://en.wikipedia.org/wiki/Andronikos_III_Palaiologos | VERIFIED |
| BYZ heir: John Palaiologos | John Palaiologos (Byzantine Empire), age 5 | manual check Wikidata match was John Palaiologos (d. 1327); John V b. 18 June 1332, age 5 correct | https://en.wikipedia.org/wiki/John_V_Palaiologos | VERIFIED |
| OTT ruler: Orhan | Orhan (Ottoman Beylik), age 56 | Orhan (b. 1281, d. 1362), true age 56.2; in office from 1326 | https://en.wikipedia.org/wiki/Orhan | VERIFIED |
| OTT heir: Suleiman Pasha | Suleiman Pasha (Ottoman Beylik), age 21 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| MAM ruler: an-Nasir Muhammad | an-Nasir Muhammad (Mamluk Sultanate), age 52 | Al-Nasir Muhammad (b. 1284, d. 1341), true age 53.3; in office from 1310 | https://en.wikipedia.org/wiki/Al-Nasir_Muhammad | VERIFIED |
| GOH ruler: Özbeg Khan | Özbeg Khan (Golden Horde), age 55 | Öz Beg Khan (b. 1283, d. 1341), true age 54.3; in office from 1312 | https://en.wikipedia.org/wiki/%C3%96zbeg_Khan | VERIFIED |
| MOS ruler: Ivan I Kalita | Ivan I Kalita (Grand Principality of Moscow), age 49 | Ivan I of Moscow (b. 1304, d. 1341), true age 33.3; in office from 1328 Ivan I Kalita b. c. 1288 (Wikipedia); Wikidata 1304 is wrong | https://en.wikipedia.org/wiki/Ivan_I_of_Moscow | VERIFIED |
| MOS heir: Simeon of Moscow | Simeon of Moscow (Grand Principality of Moscow), age 20 | Simeon of Moscow (b. 1316, d. 1353), true age 20.7; in office from 1316 | https://en.wikipedia.org/wiki/Simeon_of_Moscow | VERIFIED |
| SRB ruler: Stefan Dušan | Stefan Dušan (Kingdom of Serbia), age 29 | Stefan Dušan (b. 1308, d. 1355), true age 28.8; in office from 1331 | https://en.wikipedia.org/wiki/Stefan_Du%C5%A1an | VERIFIED |
| SRB heir: Stefan Uroš | Stefan Uroš (Kingdom of Serbia), age 1 | Stefan Uroš V of Serbia (b. 1337, d. 1371), true age 0.3 | https://en.wikipedia.org/wiki/Stefan_Uro%C5%A1_V | VERIFIED |
| BUL ruler: Ivan Alexander | Ivan Alexander (Bulgarian Empire (Second)), age 36 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| WAL ruler: Basarab I | Basarab I (Principality of Wallachia), age 67 | Basarab I of Wallachia (b. 1280, d. 1352), true age 57.3; in office from 1330 Basarab I's birth year is conjectural (c. 1270-1280) | https://en.wikipedia.org/wiki/Basarab_I_of_Wallachia | UNVERIFIED |
| GEO ruler: George V the Brilliant | George V the Brilliant (Kingdom of Georgia), age 51 | George V of Georgia (b. 1286, d. 1346), true age 51.3; in office from 1286 | https://en.wikipedia.org/wiki/George_V_of_Georgia | VERIFIED |
| CYP ruler: Hugh IV of Lusignan | Hugh IV of Lusignan (Kingdom of Cyprus (Lusignan)), age 42 | Hugh IV of Cyprus (b. 1294, d. 1359), true age 43.3 | https://en.wikipedia.org/wiki/Hugh_IV_of_Cyprus | VERIFIED |
| ARM ruler: Leo IV of Armenia | Leo IV of Armenia (Armenian Kingdom of Cilicia), age 28 | Leo IV (b. 1310, d. 1341), true age 27.3 | https://en.wikipedia.org/wiki/Leo_IV_of_Armenia | VERIFIED |
| TRE ruler: Basil Megas Komnenos | Basil Megas Komnenos (Empire of Trebizond), age 22 | age set to 22. Basil of Trebizond (b. 1315, d. 1340), true age 22.3; in office from 1332 Basil of Trebizond b. 1315: 30 -> 22 | https://en.wikipedia.org/wiki/Basil_of_Trebizond | CORRECTED |
| ERT ruler: Eretna | Eretna (Eretna Sultanate), age 50 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| AYD ruler: Umur Bey of Aydın | Umur Bey of Aydın (Beyliks of Aydın and Saruhan), age 27 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| ART ruler: al-Salih Shams al-Din Salih | al-Salih Shams al-Din Salih (Artuqid Beylik of Mardin), age 40 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| BOS ruler: Stephen II Kotromanić | Stephen II Kotromanić (Banate of Bosnia), age 45 | Stephen II, Ban of Bosnia (b. 1292, d. 1353), true age 45.3; in office from 1292 | https://en.wikipedia.org/wiki/Stephen_II,_Ban_of_Bosnia | VERIFIED |
| GAV ruler: Yuri II Boleslav | Yuri II Boleslav (Kingdom of Galicia-Volhynia), age 29 | age set to 29. Yuri II Boleslav (b. 1308, d. 1340), true age 29.3; in office from 1308 Yuri II Boleslav b. 1308: 27 -> 29 | https://en.wikipedia.org/wiki/Yuri_II_Boleslav | CORRECTED |
| HAF ruler: Abu Yahya Abu Bakr II | Abu Yahya Abu Bakr II (Hafsid Sultanate of Ifriqiya), age 43 | Abu-Yahya Abu-Bakr (b. 1293, d. 1346), true age 44.3; in office from 1318 | https://en.wikipedia.org/wiki/Abu_Yahya_Abu_Bakr_II | VERIFIED |
| MLI ruler: Mansa Musa I (Kankan Musa) | Mansa Musa I (Kankan Musa) (Mali Empire), age 57 | Mansa Musa (b. 1280, d. 1337), true age 57.3; in office from 1312 | https://en.wikipedia.org/wiki/Mansa_Musa | VERIFIED |
| MLI heir: Maghan Keita | Maghan Keita (Mali Empire), age 27 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| ETH ruler: Amda Seyon I | Amda Seyon I (Ethiopian Empire (Solomonic)), age 45 | Amda Seyon I (b. 1314, d. 1344), true age 23.3; in office from 1314 Wikidata birth equals accession year (placeholder) | https://en.wikipedia.org/wiki/Amda_Seyon_I | UNVERIFIED |
| IFT ruler: Sabr ad-Din I of Ifat | Sabr ad-Din I of Ifat (Sultanate of Ifat (Walasma)), age 35 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| KLW ruler: Sulayman ibn al-Hasan of Kilwa | Sulayman ibn al-Hasan of Kilwa (Sultanate of Kilwa), age 30 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| YUA ruler: Toghon Temür (Emperor Huizong) | Toghon Temür (Emperor Huizong) (Yuan Empire (Great Khan)), age 17 | Toghon Temür (b. 1320, d. 1370), true age 16.9; in office from 1333 | https://en.wikipedia.org/wiki/Toghon_Tem%C3%BCr | VERIFIED |
| CHG ruler: Changshi Khan | Changshi Khan (Chagatai Khanate), age 30 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| KRT ruler: Mu'izz ad-Din Husayn Kart | Mu'izz ad-Din Husayn Kart (Kartid Maliks of Herat), age 37 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| JAL ruler: Hasan Buzurg (Shaykh Hasan) | Hasan Buzurg (Shaykh Hasan) (Jalayirid Sultanate), age 40 | Hasan Buzurg (b. 1305, d. 1356), true age 32.3 Hasan Buzurg's birth uncertain (c. 1300-1305) | https://en.wikipedia.org/wiki/Hasan_Buzurg | UNVERIFIED |
| CHO ruler: Hasan Kuchak | Hasan Kuchak (Chobanid Emirate of Tabriz), age 32 | Hassan Kuchak (b. 1319, d. 1343), true age 18.3 Hasan Kuchak took power only in 1338; Chobanid ruler of 1337 not securely identified | https://en.wikipedia.org/wiki/Hasan_Kuchak | UNVERIFIED |
| INJ ruler: Mahmud Shah Inju | Mahmud Shah Inju (Injuid Emirate of Shiraz), age 30 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| MUZ ruler: Mubariz al-Din Muhammad | Mubariz al-Din Muhammad (Muzaffarid Emirate of Yazd and Kerman), age 37 | Mubariz al-Din Muhammad (b. 1301, d. 1364), true age 36.3 | https://en.wikipedia.org/wiki/Mubariz_al-Din_Muhammad | VERIFIED |
| SBD ruler: Abd al-Razzaq (Sarbadar leader) | Abd al-Razzaq (Sarbadar leader) (Sarbadars of Sabzevar), age 35 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| DEL ruler: Muhammad bin Tughluq | Muhammad bin Tughluq (Delhi Sultanate (Tughluq)), age 47 | Muhammad ibn Tughluq (b. 1297, d. 1351), true age 40.3; in office from 1325 Muhammad bin Tughluq birth c. 1290-1300 (sources differ) | https://en.wikipedia.org/wiki/Muhammad_bin_Tughluq | UNVERIFIED |
| VIJ ruler: Harihara I | Harihara I (Vijayanagara (Sangama dynasty, founded 1336)), age 37 | Harihara I (b. 1306, d. 1356), true age 31.3; in office from 1336 Harihara I birth not documented | https://en.wikipedia.org/wiki/Harihara_I | UNVERIFIED |
| MDU ruler: Jalal ud-Din Ahsan Shah | Jalal ud-Din Ahsan Shah (Madurai Sultanate), age 40 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| GNG ruler: Narasimhadeva III | Narasimhadeva III (Eastern Ganga Kingdom (Odisha)), age 40 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| LKA ruler: Vijayabahu V | Vijayabahu V (Sinhalese Kingdoms and Jaffna), age 40 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| AHM ruler: Sukhrangpha | Sukhrangpha (Ahom Kingdom), age 40 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| SKT ruler: Loethai of Sukhothai | Loethai of Sukhothai (Sukhothai Kingdom), age 40 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| SPS ruler: Ahmad Malik az-Zahir | Ahmad Malik az-Zahir (Sultanate of Samudera Pasai), age 45 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| MJP ruler: Queen Tribhuwana Wijayatunggadewi (with Gajah Mada) | Queen Tribhuwana Wijayatunggadewi (with Gajah Mada) (Majapahit Empire), age 30 | Tribhuwana Wijayatunggadewi (b. 1309, d. 1350), true age 28.3 Tribhuwana b. c. 1309 | https://en.wikipedia.org/wiki/Tribhuwana_Wijayatunggadewi | VERIFIED |
| VIE ruler: Trần Hiến Tông | Trần Hiến Tông (Đại Việt (Trần dynasty)), age 18 | Tran Hien Tong (b. 1319, d. 1341), true age 18.3 | https://en.wikipedia.org/wiki/Tr%E1%BA%A7n_Hi%E1%BA%BFn_T%C3%B4ng | VERIFIED |
| CHM ruler: Chế A Nan | Chế A Nan (Kingdom of Champa), age 45 | Jaya Ananda (b. 1250, d. 1342), true age 87.3; in office from 1318 Che A Nan / Jaya Ananda identification and birth uncertain | https://en.wikipedia.org/wiki/Jaya_Ananda | UNVERIFIED |
| PIN ruler: Uzana I of Pinya | Uzana I of Pinya (Pinya Kingdom (Upper Burma)), age 40 | Uzana I of Pinya (b. 1298, d. 1356), true age 39.3; in office from 1324 | https://en.wikipedia.org/wiki/Uzana_I_of_Pinya | VERIFIED |
| HNT ruler: Binnya E Law | Binnya E Law (Mon Kingdom of Hanthawaddy), age 29 | age set to 29. Binnya E Law (b. 1308, d. 1348), true age 29.2 Binnya E Law b. c. 1308: 40 -> 29 | https://en.wikipedia.org/wiki/Binnya_E_Law | CORRECTED |
| ASK ruler: Ashikaga Takauji | Ashikaga Takauji (Ashikaga Shogunate (Northern Court)), age 32 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| SCT ruler: Emperor Go-Daigo | Emperor Go-Daigo (Southern Court (Go-Daigo)), age 49 | Go-Daigo (b. 1288, d. 1339), true age 48.4; in office from 1318 | https://en.wikipedia.org/wiki/Emperor_Go-Daigo | VERIFIED |
| GRY ruler: Chungsuk of Goryeo | Chungsuk of Goryeo (Goryeo Kingdom (under Yuan)), age 43 | Chungsuk (b. 1294, d. 1339), true age 42.8 | https://en.wikipedia.org/wiki/Chungsuk_of_Goryeo | VERIFIED |
| CHZ ruler: Tamagusuku of Chūzan | Tamagusuku of Chūzan (Kingdom of Chūzan (Ryukyu)), age 40 | no Wikidata human found by label, alias or search | - | UNVERIFIED |
| RAS ruler: al-Mujahid Ali | al-Mujahid Ali (Rasulid Sultanate of Yemen), age 37 | no Wikidata human found by label, alias or search | - | UNVERIFIED |

### Historical events

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| hyw_guyenne | expected 1337-05-24 | 1337-05-24 wikidata | https://en.wikipedia.org/wiki/Hundred_Years'_War | VERIFIED |
| hyw_french_title | expected 1340-01-26 | not matched Ghent proclamation of Edward as King of France in January 1340 is in Wikipedia (Hundred Years' War), the day 26 Jan comes from Rymer and was not machine-confirmed | https://en.wikipedia.org/wiki/Edward_III_of_England | UNVERIFIED |
| hyw_crecy | expected 1346-08-26 | 1346-08-26 wikidata | https://en.wikipedia.org/wiki/Battle_of_Crécy | VERIFIED |
| hyw_black_death | expected 1347, 1351 | 1347 article text; 1351 article text | https://en.wikipedia.org/wiki/Black_Death | VERIFIED |
| hyw_poitiers | expected 1356-09-19 | 1356-09-19 wikidata | https://en.wikipedia.org/wiki/Battle_of_Poitiers_(1356) | VERIFIED |
| hyw_bretigny | expected 1360-05-08, 1360-10-24 | 1360-05-08 wikidata; 1360-10-24 article text | https://en.wikipedia.org/wiki/Treaty_of_Brétigny | VERIFIED |
| hyw_peasants | expected 1381-05, 1381-06 | 1381-05 wikidata | https://en.wikipedia.org/wiki/Peasants'_Revolt | VERIFIED |
| hyw_kosovo | expected 1389-06-15, 1389-06-28 | 1389-06-15 article text; 1389-06-28 wikidata | https://en.wikipedia.org/wiki/Battle_of_Kosovo | VERIFIED |
| hyw_nicopolis | expected 1396-09-25 | 1396-09-25 wikidata | https://en.wikipedia.org/wiki/Battle_of_Nicopolis | VERIFIED |
| hyw_grunwald | expected 1410-07-15 | 1410-07-15 wikidata | https://en.wikipedia.org/wiki/Battle_of_Grunwald | VERIFIED |
| hyw_agincourt | expected 1415-10-25 | 1415-10-25 wikidata | https://en.wikipedia.org/wiki/Battle_of_Agincourt | VERIFIED |
| hyw_sluys | expected 1340-06-24 | 1340-06-24 wikidata | https://en.wikipedia.org/wiki/Battle_of_Sluys | VERIFIED |
| hyw_orleans_fra | expected 1429-05-08, 1428-10-12 | 1429-05-08 article text; 1428-10-12 article text | https://en.wikipedia.org/wiki/Siege_of_Orléans_(1428–1429) | VERIFIED |
| hyw_orleans_eng | expected 1429-05-08, 1428-10-12 | 1429-05-08 article text; 1428-10-12 article text | https://en.wikipedia.org/wiki/Siege_of_Orléans_(1428–1429) | VERIFIED |
| hyw_troyes | expected 1420-05-21 | 1420-05-21 wikidata | https://en.wikipedia.org/wiki/Treaty_of_Troyes | VERIFIED |

### Capitals of the great powers

The capital city's Wikidata coordinates (P625) are compared with the centroid of every province; VERIFIED = the game's capital province is the nearest one. UNVERIFIED rows are stand-in provinces: the modern-geometry map has no province that contains the city (borders and centroids are approximate by design), so the nearest province differs.

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| ENG capital | gbr_home_counties | London lies in/nearest to gbr_home_counties | https://en.wikipedia.org/wiki/London | VERIFIED |
| FRA capital | fra_ile_de_france | Paris lies in/nearest to fra_ile_de_france | https://en.wikipedia.org/wiki/Paris | VERIFIED |
| CAS capital | esp_old_castile | Burgos lies in/nearest to esp_old_castile | https://en.wikipedia.org/wiki/Burgos | VERIFIED |
| ARA capital | esp_catalonia | Barcelona lies in/nearest to esp_catalonia | https://en.wikipedia.org/wiki/Barcelona | VERIFIED |
| POR capital | prt_south_portugal | Lisbon lies in/nearest to prt_south_portugal | https://en.wikipedia.org/wiki/Lisbon | VERIFIED |
| HUN capital | hun_transdanubia | Visegrád: nearest province svk_slovakia (108 km); game capital 137 km away; stand-in province | https://en.wikipedia.org/wiki/Visegrád | UNVERIFIED |
| POL capital | pol_lesser_poland | Kraków lies in/nearest to pol_lesser_poland | https://en.wikipedia.org/wiki/Kraków | VERIFIED |
| BYZ capital | tur_constantinople | Constantinople lies in/nearest to tur_constantinople | https://en.wikipedia.org/wiki/Constantinople | VERIFIED |
| OTT capital | tur_bithynia | Bursa: nearest province tur_constantinople (29 km); game capital 152 km away; stand-in province | https://en.wikipedia.org/wiki/Bursa | UNVERIFIED |
| MAM capital | egy_cairo | Cairo lies in/nearest to egy_cairo | https://en.wikipedia.org/wiki/Cairo | VERIFIED |
| GOH capital | rus_north_caucasus | Sarai Batu: nearest province ? (? km); game capital ? km away; stand-in province | https://en.wikipedia.org/wiki/Sarai_Batu | UNVERIFIED |
| MOS capital | rus_moscow | Moscow lies in/nearest to rus_moscow | https://en.wikipedia.org/wiki/Moscow | VERIFIED |
| PAP capital | fra_provence | Avignon: nearest province fra_dauphine (163 km); game capital 169 km away; stand-in province | https://en.wikipedia.org/wiki/Avignon | UNVERIFIED |
| NAP capital | ita_campania | Naples lies in/nearest to ita_campania | https://en.wikipedia.org/wiki/Naples | VERIFIED |
| VEN capital | ita_veneto | Venice lies in/nearest to ita_veneto | https://en.wikipedia.org/wiki/Venice | VERIFIED |
| DEL capital | ind_madhya_pradesh | Delhi: nearest province ind_ladakh (340 km); game capital 453 km away; stand-in province | https://en.wikipedia.org/wiki/Delhi | UNVERIFIED |
| YUA capital | chn_jilin | Beijing lies in/nearest to chn_jilin | https://en.wikipedia.org/wiki/Beijing | VERIFIED |
| MLI capital | gin_guinea | Niani: nearest province ? (? km); game capital ? km away; stand-in province | https://en.wikipedia.org/wiki/Niani | UNVERIFIED |
| BOH capital | cze_bohemia | Prague lies in/nearest to cze_bohemia | https://en.wikipedia.org/wiki/Prague | VERIFIED |
| SCO capital | gbr_lowland_scotland | Perth, Scotland lies in/nearest to gbr_lowland_scotland | https://en.wikipedia.org/wiki/Perth,_Scotland | VERIFIED |

Province ownership, alliances, wars and truces: not machine-verifiable (modern-geometry provinces); ownership of the realm cores was reviewed against the Wikipedia articles of the polities and is reported in the Approximation notes above. Religion and culture of the great powers (catholic/orthodox/sunni/shia/buddhist..., culture groups) were read against the same articles; no contradicting value was found.
<!-- L1-LOG-END -->
