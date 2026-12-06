# Scenario: Age of Revolutions (`age_of_revolutions`)

Status: v2.0 reconstruction by workstream B1. Everything marked `approximate` in `data/scenarios/age_of_revolutions.json` is a best-effort reconstruction. Population, treasury and army sizes are **gameplay estimates** produced by `ScenarioLoader` (they are not documented statistics).

## Start date
* 1789-07 (the Bastille falls on 14 July 1789). Turns are three months long; ages are computed for the start date (see `tests/t_scenarios_v2.gd`, which checks 29 ruler ages against birth years).

## What changed in v2.0
* Countries: 44 -> 91 (all 410 provinces now have a named owner; 108 provinces were previously generic `<Region> Peoples` filler).
* 47 new political entities, of which 34 are `native: true` named cultural groups where no state can be drawn.
* Scenario-specific province names layer (`province_names`): 61 provinces; geo layer notes: 0.
* Claims: 55 entries for 20 countries; alliances/vassals/wars were reviewed against the sources below.

## Sources
### Main historical sources
* European rulers: standard regnal lists (Wikipedia, CC BY-SA 4.0); Eric Hobsbawm, The Age of Revolution (1962).
* Ottoman, Persian, Indian and East Asian states: Inalcik and Quataert (eds.), An Economic and Social History of the Ottoman Empire (1994); Cambridge History of Iran vol. 7; Cambridge History of China vol. 9; Totman (2005).
* Africa: UNESCO General History of Africa vol. 5 (1992); Basil Davidson, A History of West Africa; Wikipedia lists of rulers (Asante, Dahomey, Oyo, Segou, Darfur, Imerina).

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
| FRA | Kingdom of France (Ancien Régime) | absolute_monarchy | Louis XVI (34) | Louis-Charles, Dauphin | fra_ile_de_france | 17 | no |
| SDG | Saint-Domingue (French colony) | absolute_monarchy | Comte de Peynier (governor) (50) | - | hti_haiti | 1 | yes |
| GBR | Kingdom of Great Britain | constitutional_monarchy | George III (51) | George, Prince of Wales | gbr_home_counties | 15 | no |
| IRL | Kingdom of Ireland | constitutional_monarchy | Marquess of Buckingham (Lord Lieutenant) (36) | - | irl_leinster | 4 | yes |
| HAN | Electorate of Hanover | feudal_kingdom | George III (Elector, personal union) (51) | - | deu_lower_saxony | 1 | yes |
| EIC | East India Company (British India) | military_government | Lord Cornwallis (50) | - | bgd_bangladesh | 3 | yes |
| AUT | Habsburg Monarchy | absolute_monarchy | Joseph II (48) | Leopold | aut_austria | 18 | yes |
| RUS | Russian Empire | absolute_monarchy | Catherine II the Great (60) | Paul | rus_novgorod | 20 | yes |
| OTT | Ottoman Empire | empire | Selim III (27) | - | tur_constantinople | 42 | yes |
| EGY | Egypt (Mamluk beys) | feudal_kingdom | Ibrahim Bey (54) | - | egy_cairo | 4 | yes |
| ALG | Regency of Algiers | military_government | Dey Muhammad ibn Uthman (70) | - | dza_algiers | 2 | yes |
| TUN | Beylik of Tunis | feudal_kingdom | Hammuda Pasha (30) | - | tun_tunisia | 1 | yes |
| MOR | Sultanate of Morocco | absolute_monarchy | Muhammad III ibn Abdallah (79) | - | mar_fez | 2 | yes |
| SPA | Kingdom of Spain | absolute_monarchy | Charles IV (41) | Ferdinand | esp_new_castile | 51 | yes |
| POR | Kingdom of Portugal | absolute_monarchy | Maria I (54) | John, Prince of Brazil | prt_south_portugal | 15 | yes |
| NLD | Dutch Republic | merchant_republic | William V of Orange (Stadtholder) (41) | William | nld_holland | 10 | yes |
| SWE | Kingdom of Sweden | absolute_monarchy | Gustav III (43) | Gustav Adolf | swe_svealand | 6 | yes |
| DEN | Denmark-Norway | absolute_monarchy | Crown Prince Frederick (regent for Christian VII) (21) | - | dnk_zealand | 8 | yes |
| POL | Polish-Lithuanian Commonwealth | feudal_kingdom | Stanisław August Poniatowski (57) | - | pol_masovia | 7 | yes |
| VEN | Republic of Venice | merchant_republic | Ludovico Manin (Doge) (64) | - | ita_veneto | 2 | yes |
| PAP | Papal States | theocracy | Pius VI (71) | - | ita_lazio | 2 | yes |
| NAP | Kingdom of the Two Sicilies | absolute_monarchy | Ferdinand IV (38) | Francis | ita_campania | 4 | yes |
| SAV | Kingdom of Sardinia (Savoy-Piedmont) | absolute_monarchy | Victor Amadeus III (63) | - | ita_piedmont | 2 | yes |
| GEN | Republic of Genoa | merchant_republic | Doge of Genoa (Senate) (60) | - | ita_liguria | 1 | yes |
| SWI | Swiss Confederacy | republic | Federal Diet (Tagsatzung) (50) | - | che_switzerland | 1 | yes |
| BAV | Palatinate-Bavaria | absolute_monarchy | Charles Theodore (64) | - | deu_bavaria | 2 | yes |
| SAX | Electorate of Saxony | absolute_monarchy | Frederick Augustus III (38) | - | deu_saxony | 2 | yes |
| USA | United States of America | republic | George Washington (57) | - | usa_new_york | 4 | no |
| MRT | Maratha Confederacy | feudal_kingdom | Madhavrao II (under Nana Phadnavis) (15) | - | ind_maharashtra | 3 | yes |
| MUG | Mughal Empire (Delhi) | feudal_kingdom | Shah Alam II (61) | - | ind_madhya_pradesh | 1 | yes |
| MYS | Sultanate of Mysore | military_government | Tipu Sultan (38) | - | ind_karnataka | 1 | yes |
| SKH | Sikh Misls | tribal_confederation | Maha Singh Sukerchakia (29) | - | pak_punjab | 1 | yes |
| DUR | Durrani Empire | feudal_kingdom | Timur Shah Durrani (41) | - | afg_hilmand | 6 | yes |
| QNG | Qing China | empire | Qianlong Emperor (77) | - | chn_jilin | 14 | yes |
| KOR | Joseon Korea | absolute_monarchy | Jeongjo (36) | - | kor_gangwon | 3 | yes |
| JPN | Tokugawa Japan | feudal_kingdom | Tokugawa Ienari (16) | - | jpn_iwate | 3 | yes |
| SIA | Kingdom of Siam (Rattanakosin) | absolute_monarchy | Rama I (Phutthayotfa Chulalok) (52) | - | tha_chiang_mai | 4 | yes |
| BUR | Konbaung Burma | absolute_monarchy | Bodawpaya (44) | - | mmr_shan | 2 | yes |
| DAI | Tây Sơn Vietnam | military_government | Quang Trung (Nguyễn Huệ) (36) | - | vnm_nghe_an | 2 | yes |
| ZND | Zand Persia | absolute_monarchy | Lotf Ali Khan (20) | - | irn_fars | 4 | yes |
| QAJ | Qajar Persia (rising) | absolute_monarchy | Agha Mohammad Khan (47) | - | irn_jibal | 4 | yes |
| GEO | Kingdom of Kartli-Kakheti | feudal_kingdom | Erekle II (69) | - | geo_georgia | 1 | yes |
| SAU | Emirate of Diriyah (First Saudi State) | theocracy | Abd al-Aziz ibn Muhammad (69) | - | sau_najd | 2 | yes |
| PRU | Kingdom of Prussia | absolute_monarchy | Frederick William II (44) | Frederick William | deu_brandenburg | 5 | yes |
| ASN | Asante Empire | absolute_monarchy | Asantehene Osei Kwame Panyin (25) | - | gha_ghana | 1 | yes |
| DAH | Kingdom of Dahomey | absolute_monarchy | King Agonglo (succeeding Kpengla) (30) | - | ben_benin | 2 | yes |
| OYO | Oyo Empire (Yoruba) | absolute_monarchy | Alaafin Abiodun (died 1789) (60) | - | nga_niger | 1 | yes |
| KNB | Bornu (Sayfawa Mais) | absolute_monarchy | Mai of Bornu (Sayfawa, name uncertain) (40) | - | nga_borno | 3 | yes |
| FTR | Imamate of Futa Toro | theocracy | Almamy Abdul Qadir Kan (50) | - | sen_senegal | 1 | yes |
| FTJ | Imamate of Futa Jallon | theocracy | Almami of Futa Jallon (name uncertain) (45) | - | gin_guinea | 2 | yes |
| SEG | Bamana Empire of Segou | absolute_monarchy | Monson Diarra (40) | - | mli_kayes | 1 | yes |
| ETH | Ethiopia (Gondar, Era of the Princes) | empire | Emperor Tekle Giyorgis I (puppet of the warlords) (40) | - | eth_oromiya | 2 | yes |
| DRF | Sultanate of Darfur | absolute_monarchy | Sultan Abd al-Rahman al-Rashid (40) | - | sdn_north_kordufan | 1 | yes |
| FNJ | Funj Sultanate of Sennar | absolute_monarchy | Sultan of Sennar (name uncertain) (40) | - | sdn_northern | 1 | yes |
| LND | Lunda Empire (Mwata Yamvo) | absolute_monarchy | Mwata Yamvo (name uncertain) (45) | - | cod_katanga | 2 | yes |
| MER | Kingdom of Imerina (Merina) | absolute_monarchy | Andrianampoinimerina (44) | - | mdg_madagascar | 1 | yes |
| RZV | Rozvi Empire (Changamire) | absolute_monarchy | Changamire (name uncertain) (45) | - | zwe_zimbabwe | 1 | yes |
| OMA | Sultanate of Muscat and Oman | absolute_monarchy | Hamad bin Said Al Bu Said (30) | - | omn_oman | 2 | yes |
| KWT | Sheikhdom of Kuwait | absolute_monarchy | Sheikh Abdullah I Al Sabah (50) | - | kwt_kuwait | 2 | yes |
| YEM | Zaydi Imamate of Yemen | theocracy | Imam al-Mahdi Abbas (50) | - | yem_yemen | 1 | yes |
| BKH | Emirate of Bukhara (Manghit) | absolute_monarchy | Shah Murad (39) | - | uzb_bukhoro | 2 | yes |
| KHV | Khanate of Khiva | absolute_monarchy | Avaz Inaq (Qungrat) (45) | - | uzb_karakalpakstan | 1 | yes |
| KOK | Khanate of Kokand | absolute_monarchy | Narbuta Bi (45) | - | kgz_kyrgyzstan | 1 | yes |
| NPL | Gorkha Kingdom of Nepal | absolute_monarchy | Rana Bahadur Shah (under regent Bahadur Shah) (14) | - | npl_nepal | 1 | yes |
| AHM | Ahom Kingdom | absolute_monarchy | Gaurinath Singha (20) | - | ind_arunachal_pradesh | 1 | yes |
| BRU | Sultanate of Brunei (declining) | absolute_monarchy | Sultan Muhammad Tajuddin (50) | - | brn_brunei | 3 | yes |
| BJM | Sultanate of Banjar | absolute_monarchy | Tahmidullah II (50) | - | idn_kalimantan_tengah | 1 | yes |
| ACH | Sultanate of Aceh | absolute_monarchy | Sultan Alauddin Muhammad Syah (40) | - | idn_sumatera_utara | 1 | yes |
| JOH | Sultanate of Riau-Lingga | absolute_monarchy | Sultan Mahmud Riayat Shah III (50) | - | idn_riau | 1 | yes |
| KZH | Kazakh Zhuzes (Hordes) | tribal_confederation | Khans of the three zhuzes (Ablai's successors; unnamed) (45) | - | kaz_qaraghandy | 3 | yes |
| TKM | Turkmen Tribes (Tekke, Yomut, Ersari) | tribal_confederation | Tribal elders (unnamed) (45) | - | tkm_turkmenistan | 1 | yes |
| TMB | Pashalik of Timbuktu (Arma) and Tuareg | military_government | Arma pasha of Timbuktu (name uncertain) (45) | - | mli_timbuktu | 1 | yes |
| MYA | Maya City-States | tribal_confederation | Chiefs and elders (unnamed) (40) | - | blz_belize | 1 | yes |
| PLN | Plains and Great Basin Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | usa_montana | 3 | yes |
| PAC | Pacific Coast Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | usa_oregon | 2 | yes |
| ARC | Arctic and Subarctic Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | can_yukon | 3 | yes |
| ABO | Aboriginal Australian Nations | tribal_confederation | Chiefs and elders (unnamed) (40) | - | aus_northern_territory | 5 | yes |
| PNG | Papuan and Melanesian Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | idn_papua | 8 | yes |
| MCR | Micronesian and Polynesian Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | isl_polynesia | 1 | yes |
| BOR | Bornean and Moluccan Coastal Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | idn_kalimantan_timur | 3 | yes |
| AIN | Ainu and Emishi Peoples of Ezo | tribal_confederation | Chiefs and elders (unnamed) (40) | - | jpn_hokkaido | 1 | yes |
| SHL | Hausa, Nupe and Savanna Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | nga_taraba | 3 | yes |
| GUL | Guinea Coast and Forest Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | civ_cote_d_ivoire | 6 | yes |
| CAF | Central African Forest and Savanna Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | cod_orientale | 6 | yes |
| SSD | Nilotic and Great Lakes Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | sds_s_sudan | 4 | yes |
| SWH | Swahili Coast Towns and Eastern Bantu Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | ken_kenya | 4 | yes |
| SOMA | Somali and Afar Peoples (Horn of Africa) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | som_somalia | 3 | yes |
| SAF | Southern African Peoples (Bantu, Khoikhoi and San) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | zaf_limpopo | 8 | yes |
| MAO | Early Maori Settlers of Aotearoa | tribal_confederation | Chiefs and elders (unnamed) (40) | - | nzl_waikato | 2 | yes |
| HIM | Himalayan Valleys (Nepal and Bhutan) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | btn_bhutan | 1 | yes |
| SAH | Tuareg and Saharan Oasis Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | dza_algerian_sahara | 2 | yes |

## Notes per new or changed country

* **ASN - Asante Empire**: Osei Kwame (r. 1777-1803) ruled the Gold Coast hinterland from Kumasi; his age is uncertain (he came to the Golden Stool as a young man).
* **DAH - Kingdom of Dahomey**: Kpengla died in 1789 and his son Agonglo succeeded him; the month is uncertain, age is a guess. Dahomey was a tributary of Oyo until c. 1818 and profited from the slave trade.
* **OYO - Oyo Empire (Yoruba)**: Abiodun (r. 1770-1789) died in 1789; the empire is already weakening. The Benin kingdom shares the modern region and is not drawn separately.
* **KNB - Bornu (Sayfawa Mais)**: Bornu was weakening under the Sayfawa mais before the Fulani jihad of 1804; Wadai and Baguirmi in the same region are not drawn separately.
* **FTR - Imamate of Futa Toro**: Abdul Qadir (r. 1776-1806) led the Torodbe theocratic state on the Senegal River; age is a guess.
* **FTJ - Imamate of Futa Jallon**: A Fulani theocratic state founded c. 1725; the almami of 1789 is not securely named.
* **SEG - Bamana Empire of Segou**: Monson Diarra (r. 1787-1808) ruled the Bamana state of Segou on the Niger; age is a guess.
* **ETH - Ethiopia (Gondar, Era of the Princes)**: The Zemene Mesafint (1769-1855): emperors in Gondar are controlled by regional rases; reigns of Tekle Giyorgis were interrupted several times. Age is a guess.
* **DRF - Sultanate of Darfur**: Abd al-Rahman al-Rashid (r. 1787-1801) ruled Darfur, whose lands overlap the modern Kordofan region. Age is a guess.
* **FNJ - Funj Sultanate of Sennar**: Sennar was dominated by the Hamaj regents; the sultan of 1789 is not securely named.
* **LND - Lunda Empire (Mwata Yamvo)**: The Lunda empire was at its height; its rulers of the 1780s are not securely named.
* **MER - Kingdom of Imerina (Merina)**: Andrianampoinimerina (r. 1787-1810) began the unification of the Madagascar highlands; the modern region is the whole island, most of which is other peoples.
* **RZV - Rozvi Empire (Changamire)**: The Rozvi state replaced Mutapa as the main power south of the Zambezi; its rulers are not securely named.
* **OMA - Sultanate of Muscat and Oman**: Hamad bin Said (de facto ruler of Muscat 1784-1792) sidelined the imam; age is a guess. The Trucial sheikhdoms of the coast are merged.
* **KWT - Sheikhdom of Kuwait**: Abdullah I (r. 1762-1814) ruled the trading port of Kuwait; Qatar and the Al Khalifa conquest of Bahrain (1783) are merged. Age is a guess.
* **YEM - Zaydi Imamate of Yemen**: Al-Mahdi Abbas (r. 1775-1809) ruled the declining Qasimid imamate; age is a guess.
* **BKH - Emirate of Bukhara (Manghit)**: Shah Murad (r. 1785-1800) formalised Manghit rule in Bukhara; age is approximate.
* **KHV - Khanate of Khiva**: The Qungrat inaqs ruled Khiva as vizier-regents behind figurehead khans; the exact inaq of 1789 is approximate.
* **KOK - Khanate of Kokand**: Narbuta Bi (r. 1770-1798) ruled the Ferghana khanate; age is a guess.
* **NPL - Gorkha Kingdom of Nepal**: Rana Bahadur (b. 1775, r. 1777-1799) was a child under the regency of his uncle Bahadur Shah. Nepal invades Tibet in 1788-1789.
* **AHM - Ahom Kingdom**: Gaurinath Singha (r. 1780-1795) faced the Moamoria rebellion; birth year is approximate.
* **BRU - Sultanate of Brunei (declining)**: Muhammad Tajuddin (r. 1778-1807); the large modern provinces overstate Brunei's authority. Age is a guess.
* **BJM - Sultanate of Banjar**: Tahmidullah II (r. 1761-1801) was a VOC client; age is a guess.
* **ACH - Sultanate of Aceh**: Alauddin Muhammad Syah (r. 1781-1795) ruled a weakened Aceh; age is a guess.
* **JOH - Sultanate of Riau-Lingga**: Mahmud III (r. 1761-1812) ruled Johor-Riau, fighting the Dutch (1784) and the Bugis; age is a guess.
* **KZH - Kazakh Zhuzes (Hordes)**: The Younger and Middle Zhuz accepted Russian protection from 1731-1740, but remained effectively independent.
* **TKM - Turkmen Tribes (Tekke, Yomut, Ersari)**: Nomadic Turkmen tribes under Persian, Khivan and Bukharan pressure; no state.
* **TMB - Pashalik of Timbuktu (Arma) and Tuareg**: The Arma descendants of the Moroccan conquerors of 1591 held Timbuktu under Tuareg pressure; no ruler is securely named.
* **MYA - Maya City-States**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **PLN - Plains and Great Basin Peoples**: Plains and Rocky Mountain peoples (Lakota, Crow, Blackfoot, Shoshone); no state.
* **PAC - Pacific Coast Peoples**: Pacific Northwest peoples (Nootka Crisis between Spain and Britain, 1789) and Californian peoples; Spanish missions are shown as part of Spain elsewhere.
* **ARC - Arctic and Subarctic Peoples**: Inuit, Dene, Cree and Hudson's Bay Company trading posts (Rupert's Land); no state is drawn.
* **ABO - Aboriginal Australian Nations**: Hundreds of Aboriginal nations; the First Fleet arrived at Botany Bay in 1788 (New South Wales is a British colony in this scenario).
* **PNG - Papuan and Melanesian Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **MCR - Micronesian and Polynesian Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **BOR - Bornean and Moluccan Coastal Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **AIN - Ainu and Emishi Peoples of Ezo**: Ainu lands north of the Matsumae domain; Japanese traders hold coastal posts.
* **SHL - Hausa, Nupe and Savanna Peoples**: Hausa city-states, Nupe, Jukun and Mossi peoples; the Sokoto Caliphate is founded only in 1804.
* **GUL - Guinea Coast and Forest Peoples**: Coastal peoples of Upper Guinea and Liberia; not modelled.
* **CAF - Central African Forest and Savanna Peoples**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SSD - Nilotic and Great Lakes Peoples**: Buganda, Bunyoro, Rwanda, Burundi and Nilotic peoples; no single state is drawn.
* **SWH - Swahili Coast Towns and Eastern Bantu Peoples**: East African interior and the Omani-influenced coast; Zanzibar is not yet a separate state.
* **SOMA - Somali and Afar Peoples (Horn of Africa)**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SAF - Southern African Peoples (Bantu, Khoikhoi and San)**: Zulu, Xhosa, Sotho, Tswana, Khoikhoi, San and Boer frontier peoples (the Cape Colony is part of the Dutch sphere in this scenario); the Zulu kingdom under Shaka is not yet formed.
* **MAO - Early Maori Settlers of Aotearoa**: Maori iwi (tribes); Cook visited in 1769-1777.
* **HIM - Himalayan Valleys (Nepal and Bhutan)**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SAH - Tuareg and Saharan Oasis Chiefdoms**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.


## Historical verification log (workstream L2, accessed 2026-12-05)

Method: `tools/verify_history2.py persons|events` (Wikidata birth/death dates, Wikipedia reign text and article introductions; Wikidata/Wikipedia CC0 / CC BY-SA 4.0). Ages are computed for the scenario start month; where a source gives only a birth year the age is +-1. Status: VERIFIED = matches source, CORRECTED = game data changed, UNVERIFIED = not confirmed. Data keys `verified`/`verified_on` are set on checked rulers and events; events also carry `reference_url`.

Coverage: persons {'VERIFIED': 41, 'UNVERIFIED': 8, 'CORRECTED': 15}; events {'VERIFIED': 14, 'CORRECTED': 3}; other items {'VERIFIED': 2, 'UNVERIFIED': 1}.

### Rulers and heirs

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| FRA ruler | Louis XVI, age 34 | b. 1754-08-23, d. 1793-01-21; age at start 34 ; reign: 10 May 1774 –  | https://en.wikipedia.org/wiki/Louis_XVI ; https://www.wikidata.org/wiki/Q7732 | VERIFIED |
| FRA heir | Louis-Charles, Dauphin, age 4 | b. 1785-03-27, d. 1795-06-08; age at start 4 ; reign: 21 January 1793 – 8 June 1795 | https://en.wikipedia.org/wiki/Louis_XVII ; https://www.wikidata.org/wiki/Q49765 | VERIFIED |
| SDG ruler | Comte de Peynier (governor), age 50 | birth/death not on Wikidata (Philippe-Henri de Peynier) | https://en.wikipedia.org/wiki/Philippe-Henri_de_Peynier | UNVERIFIED |
| GBR ruler | George III, age 51 | b. 1738-05-24, d. 1820-01-29; age at start 51 ; reign: 25 October 1760 | https://en.wikipedia.org/wiki/George_III ; https://www.wikidata.org/wiki/Q127318 | VERIFIED |
| GBR heir | George, Prince of Wales, age 27 -> George, Prince of Wales, age 26 | b. 1762-08-12, d. 1830-06-26; age at start 26 ; reign: 29 January 1820 –  | https://en.wikipedia.org/wiki/George_IV ; https://www.wikidata.org/wiki/Q130586 | CORRECTED |
| IRL ruler | Marquess of Buckingham (Lord Lieutenant), age 36 | b. 1753-06-17, d. 1813-02-11; age at start 36 ; term_start: 19 December 1783 | https://en.wikipedia.org/wiki/George_Nugent-Temple-Grenville,_1st_Marquess_of_Buckingham ; https://www.wikidata.org/wiki/Q333744 | VERIFIED |
| HAN ruler | George III (Elector, personal union), age 51 | b. 1738-05-24, d. 1820-01-29; age at start 51 ; reign: 25 October 1760 | https://en.wikipedia.org/wiki/George_III ; https://www.wikidata.org/wiki/Q127318 | VERIFIED |
| EIC ruler | Lord Cornwallis, age 50 | b. 1738-12-31, d. 1805-10-05; age at start 50 | https://en.wikipedia.org/wiki/Charles_Cornwallis,_1st_Marquess_Cornwallis ; https://www.wikidata.org/wiki/Q164723 | VERIFIED |
| AUT ruler | Joseph II, age 48 | b. 1741-03-13, d. 1790-02-20; age at start 48 ; reign: 27 March 1764 –  | https://en.wikipedia.org/wiki/Joseph_II ; https://www.wikidata.org/wiki/Q76555 | VERIFIED |
| AUT heir | Leopold, age 42 | b. 1747-05-05, d. 1792-03-01; age at start 42 ; reign: 30 September 1790 –1 March 1792 | https://en.wikipedia.org/wiki/Leopold_II,_Holy_Roman_Emperor ; https://www.wikidata.org/wiki/Q151321 | VERIFIED |
| RUS ruler | Catherine II the Great, age 60 | b. 1729-04-21, d. 1796-11-17; age at start 60 ; reign: 9 July 1762 –  | https://en.wikipedia.org/wiki/Catherine_the_Great ; https://www.wikidata.org/wiki/Q36450 | VERIFIED |
| RUS heir | Paul, age 35 -> Paul, age 34 | b. 1754-09-20, d. 1801-03-11; age at start 34 ; reign: 17 (6) November 1796 –  | https://en.wikipedia.org/wiki/Paul_I_of_Russia ; https://www.wikidata.org/wiki/Q15189 | CORRECTED |
| OTT ruler | Selim III, age 27 | b. 1761-12-24, d. 1808-07-29; age at start 27 ; reign: 7 April 1789  29 May 1807 | https://en.wikipedia.org/wiki/Selim_III ; https://www.wikidata.org/wiki/Q199633 | VERIFIED |
| ALG ruler | Dey Muhammad ibn Uthman, age 70 | birth/death not on Wikidata (Muhammad ibn Uthman) | https://en.wikipedia.org/wiki/Muhammad_ibn_Uthman ; https://www.wikidata.org/wiki/Q119084395 | UNVERIFIED |
| TUN ruler | Hammuda Pasha, age 30 -> Hammuda Pasha, age 29 | b. 1759-12-09, d. 1814-09-15; age at start 29 | https://en.wikipedia.org/wiki/Hammuda_ibn_Ali ; https://www.wikidata.org/wiki/Q1573956 | CORRECTED |
| MOR ruler | Muhammad III ibn Abdallah, age 79 | b. 1710, d. 1790-04-09; age at start 79 ; reign: 1757–1790 | https://en.wikipedia.org/wiki/Muhammad_III_of_Morocco ; https://www.wikidata.org/wiki/Q548563 | VERIFIED |
| SPA ruler | Charles IV, age 41 -> Charles IV, age 40 | b. 1748-11-11, d. 1819-01-20; age at start 40 ; reign: 14 December 1788 –  | https://en.wikipedia.org/wiki/Charles_IV_of_Spain ; https://www.wikidata.org/wiki/Q183226 | CORRECTED |
| SPA heir | Ferdinand, age 4 | b. 1784-10-14, d. 1833-09-29; age at start 4 ; reign: 11 December 1813 – 29 September 1833 | https://en.wikipedia.org/wiki/Ferdinand_VII ; https://www.wikidata.org/wiki/Q186256 | VERIFIED |
| POR ruler | Maria I, age 54 | b. 1734-12-17, d. 1816-03-20; age at start 54 ; reign: 24 February 1777 –  | https://en.wikipedia.org/wiki/Maria_I_of_Portugal ; https://www.wikidata.org/wiki/Q773874 | VERIFIED |
| POR heir | John, Prince of Brazil, age 22 | b. 1767-05-13, d. 1826-03-10; age at start 22 ; reign: 20 March 1816 –  | https://en.wikipedia.org/wiki/John_VI_of_Portugal ; https://www.wikidata.org/wiki/Q676301 | VERIFIED |
| NLD ruler | William V of Orange (Stadtholder), age 41 | b. 1748-03-08, d. 1806-04-09; age at start 41 ; reign: 22 October 1751 – 9 April 1806 | https://en.wikipedia.org/wiki/William_V,_Prince_of_Orange ; https://www.wikidata.org/wiki/Q312215 | VERIFIED |
| NLD heir | William, age 17 -> William, age 16 | b. 1772-08-24, d. 1843-12-12; age at start 16 ; reign:  | https://en.wikipedia.org/wiki/William_I_of_the_Netherlands ; https://www.wikidata.org/wiki/Q2079957 | CORRECTED |
| SWE ruler | Gustav III, age 43 | b. 1746-01-24, d. 1792-03-29; age at start 43 ; reign: 12 February 1771 – 29 March 1792 | https://en.wikipedia.org/wiki/Gustav_III ; https://www.wikidata.org/wiki/Q52930 | VERIFIED |
| SWE heir | Gustav Adolf, age 11 -> Gustav Adolf, age 10 | b. 1778-11-01, d. 1837-02-07; age at start 10 ; reign: 29 March 1792 – 29 March 1809 | https://en.wikipedia.org/wiki/Gustav_IV_Adolf ; https://www.wikidata.org/wiki/Q52929 | CORRECTED |
| DEN ruler | Crown Prince Frederick (regent for Christian VII), age 21 | b. 1768-01-28, d. 1839-12-03; age at start 21 ; reign:  | https://en.wikipedia.org/wiki/Frederick_VI_of_Denmark ; https://www.wikidata.org/wiki/Q155002 | VERIFIED |
| POL ruler | Stanisław August Poniatowski, age 57 | b. 1732-01-17, d. 1798-02-12; age at start 57 ; reign: 7 September 1764 –  | https://en.wikipedia.org/wiki/Stanisław_August_Poniatowski ; https://www.wikidata.org/wiki/Q54019 | VERIFIED |
| VEN ruler | Ludovico Manin (Doge), age 64 | b. 1725-05-14, d. 1802-10-24; age at start 64 ; reign:  | https://en.wikipedia.org/wiki/Ludovico_Manin ; https://www.wikidata.org/wiki/Q458677 | VERIFIED |
| PAP ruler | Pius VI, age 71 | b. 1717-12-25, d. 1799-08-29; age at start 71 ; term_start: 15 February 1775 | https://en.wikipedia.org/wiki/Pope_Pius_VI ; https://www.wikidata.org/wiki/Q128019 | VERIFIED |
| NAP ruler | Ferdinand IV, age 38 | b. 1751-01-12, d. 1825-01-04; age at start 38 ; reign: 12 December 1816 –  | https://en.wikipedia.org/wiki/Ferdinand_I_of_the_Two_Sicilies ; https://www.wikidata.org/wiki/Q312325 | VERIFIED |
| NAP heir | Francis, age 12 -> Francis, age 11 | b. 1777-08-14, d. 1830-11-08; age at start 11 ; reign: 4 January 1825 –  | https://en.wikipedia.org/wiki/Francis_I_of_the_Two_Sicilies ; https://www.wikidata.org/wiki/Q312305 | CORRECTED |
| SAV ruler | Victor Amadeus III, age 63 | b. 1726-06-26, d. 1796-10-16; age at start 63 ; reign: 20 February 1773   | https://en.wikipedia.org/wiki/Victor_Amadeus_III ; https://www.wikidata.org/wiki/Q312681 | VERIFIED |
| BAV ruler | Charles Theodore, age 64 | b. 1724-12-11, d. 1799-02-16; age at start 64 ; reign: 31 December 1742 – 30 December 1777 | https://en.wikipedia.org/wiki/Charles_Theodore,_Elector_of_Bavaria ; https://www.wikidata.org/wiki/Q44961 | VERIFIED |
| SAX ruler | Frederick Augustus III, age 38 | b. 1750-12-23, d. 1827-05-05; age at start 38 ; reign: 20 December 1806 –  | https://en.wikipedia.org/wiki/Frederick_Augustus_I_of_Saxony ; https://www.wikidata.org/wiki/Q53444 | VERIFIED |
| USA ruler | George Washington, age 57 | b. 1732-02-22, d. 1799-12-14; age at start 57 ; term_start: April 30, 1789 | https://en.wikipedia.org/wiki/George_Washington ; https://www.wikidata.org/wiki/Q23 | VERIFIED |
| MRT ruler | Madhavrao II (under Nana Phadnavis), age 15 | b. 1774-04-18, d. 1795-10-27; age at start 15 | https://en.wikipedia.org/wiki/Madhavrao_II ; https://www.wikidata.org/wiki/Q6727333 | VERIFIED |
| MUG ruler | Shah Alam II, age 61 | b. 1728-06-25, d. 1806-11-19; age at start 61 ; reign: 10 October 1760 –  | https://en.wikipedia.org/wiki/Shah_Alam_II ; https://www.wikidata.org/wiki/Q719449 | VERIFIED |
| MYS ruler | Tipu Sultan, age 38 -> Tipu Sultan, age 37 | b. 1751-11-20, d. 1799-05-04; age at start 37 ; reign:  | https://en.wikipedia.org/wiki/Tipu_Sultan ; https://www.wikidata.org/wiki/Q10088 | CORRECTED |
| SKH ruler | Maha Singh Sukerchakia, age 29 -> Maha Singh Sukerchakia, age 33 | b. 1756, d. 1792-04; age at start 33 | https://en.wikipedia.org/wiki/Maha_Singh ; https://www.wikidata.org/wiki/Q6732667 | CORRECTED |
| DUR ruler | Timur Shah Durrani, age 41 -> Timur Shah Durrani, age 43 | b. 1746, d. 1793-05-18; age at start 43 ; reign: November 1772 – 20 May 1793 | https://en.wikipedia.org/wiki/Timur_Shah_Durrani ; https://www.wikidata.org/wiki/Q167283 | CORRECTED |
| QNG ruler | Qianlong Emperor, age 77 | b. 1711-09-25, d. 1799-02-07; age at start 77 ; reign: 18 October 1735 – 9 February 1796 | https://en.wikipedia.org/wiki/Qianlong_Emperor ; https://www.wikidata.org/wiki/Q19133 | VERIFIED |
| KOR ruler | Jeongjo, age 36 | b. 1752-09-22, d. 1800-06-28; age at start 36 ; reign: 22 April 1776 – 18 August 1800 | https://en.wikipedia.org/wiki/Jeongjo_of_Joseon ; https://www.wikidata.org/wiki/Q26530 | VERIFIED |
| JPN ruler | Tokugawa Ienari, age 16 -> Tokugawa Ienari, age 15 | b. 1773-11-18, d. 1841-03-22; age at start 15 ; term_start: 23 April 1787 | https://en.wikipedia.org/wiki/Tokugawa_Ienari ; https://www.wikidata.org/wiki/Q439717 | CORRECTED |
| SIA ruler | Rama I (Phutthayotfa Chulalok), age 52 | b. 1737-03-20, d. 1809-09-07; age at start 52 ; reign: 6 April 1782 –  | https://en.wikipedia.org/wiki/Rama_I ; https://www.wikidata.org/wiki/Q310992 | VERIFIED |
| BUR ruler | Bodawpaya, age 44 | b. 1745-03-11, d. 1819-06-05; age at start 44 ; reign: 11 February 1782 – 5 June 1819 | https://en.wikipedia.org/wiki/Bodawpaya ; https://www.wikidata.org/wiki/Q796571 | VERIFIED |
| DAI ruler | Quang Trung (Nguyễn Huệ), age 36 | b. 1752, d. 1792-09-16; age at start 37 ; reign: 1788–1792 | https://en.wikipedia.org/wiki/Quang_Trung ; https://www.wikidata.org/wiki/Q379775 | VERIFIED |
| ZND ruler | Lotf Ali Khan, age 20 | b. 1769, d. 1794; age at start 20 ; reign: 23 January 1789 – 20 March 1794 | https://en.wikipedia.org/wiki/Lotf_Ali_Khan ; https://www.wikidata.org/wiki/Q15859 | VERIFIED |
| QAJ ruler | Agha Mohammad Khan, age 47 | b. 1742-03-14, d. 1797-06-17; age at start 47 ; reign: 1794 – 17 June 1797 | https://en.wikipedia.org/wiki/Agha_Mohammad_Khan_Qajar ; https://www.wikidata.org/wiki/Q324974 | VERIFIED |
| GEO ruler | Erekle II, age 69 -> Erekle II, age 68 | b. 1720-11-07, d. 1798-01-11; age at start 68 ; reign: 8 January 1762 – 11 January 1798 | https://en.wikipedia.org/wiki/Heraclius_II_of_Georgia ; https://www.wikidata.org/wiki/Q379624 | CORRECTED |
| SAU ruler | Abd al-Aziz ibn Muhammad, age 69 | b. 1721, d. 1803-11-01; age at start 68 ; reign: 1765 | https://en.wikipedia.org/wiki/Abdulaziz_bin_Muhammad_Al_Saud ; https://www.wikidata.org/wiki/Q307187 | VERIFIED |
| PRU ruler | Frederick William II, age 44 | b. 1744-09-25, d. 1797-11-16; age at start 44 ; reign: 17 August 1786 – 16 November 1797 | https://en.wikipedia.org/wiki/Frederick_William_II_of_Prussia ; https://www.wikidata.org/wiki/Q152229 | VERIFIED |
| PRU heir | Frederick William, age 18 | b. 1770-08-03, d. 1840-06-07; age at start 18 ; reign: 16 November 1797 –  | https://en.wikipedia.org/wiki/Frederick_William_III ; https://www.wikidata.org/wiki/Q37134 | VERIFIED |
| ASN ruler | Asantehene Osei Kwame Panyin, age 25 | Wikidata birth/death (1800/1900) implausible; age not verified | https://en.wikipedia.org/wiki/Osei_Kwame_Panyin ; https://www.wikidata.org/wiki/Q1347501 | UNVERIFIED |
| OYO ruler | Alaafin Abiodun (died 1789), age 60 | birth/death not on Wikidata (Abiodun) | https://en.wikipedia.org/wiki/Abiodun ; https://www.wikidata.org/wiki/Q27793522 | UNVERIFIED |
| MER ruler | Andrianampoinimerina, age 44 | b. 1745, d. 1810; age at start 44 ; reign:  | https://en.wikipedia.org/wiki/Andrianampoinimerina ; https://www.wikidata.org/wiki/Q218622 | VERIFIED |
| OMA ruler | Hamad bin Said Al Bu Said, age 30 | birth/death not on Wikidata (Hamad bin Said Al Bu Said) | https://en.wikipedia.org/wiki/Hamad_bin_Said_Al_Bu_Said | UNVERIFIED |
| KWT ruler | Sheikh Abdullah I Al Sabah, age 50 | b. 1740, d. 1814-05-03; age at start 49 ; reign: 1762 – 3 May 1814 | https://en.wikipedia.org/wiki/Abdullah_I_Al-Sabah ; https://www.wikidata.org/wiki/Q3269513 | VERIFIED |
| BKH ruler | Shah Murad, age 39 | b. 1749, d. 1800; age at start 40 ; reign: 1785 – 1799 | https://en.wikipedia.org/wiki/Shah_Murad ; https://www.wikidata.org/wiki/Q4521263 | VERIFIED |
| NPL ruler | Rana Bahadur Shah (under regent Bahadur Shah), age 14 | b. 1775-05-25, d. 1806-04-25; age at start 14 ; reign: 17 November 1777 – 8 March 1799 | https://en.wikipedia.org/wiki/Rana_Bahadur_Shah ; https://www.wikidata.org/wiki/Q2714575 | VERIFIED |
| AHM ruler | Gaurinath Singha, age 20 -> Gaurinath Singha, age 24 | b. 1765, d. 1794-12-19; age at start 24 ; reign: 13 December 1780  –  19 December 1794 | https://en.wikipedia.org/wiki/Gaurinath_Singha ; https://www.wikidata.org/wiki/Q7635246 | CORRECTED |
| ETH ruler | Emperor Tekle Giyorgis I (puppet of the warlords), age 40 -> Emperor Tekle Giyorgis I (puppet of the warlords), age 38 | b. 1751, d. 1817-12-12; age at start 38 | https://en.wikipedia.org/wiki/Tekle_Giyorgis_I ; https://www.wikidata.org/wiki/Q888848 | CORRECTED |
| DRF ruler | Sultan Abd al-Rahman al-Rashid, age 40 | birth/death not on Wikidata (Abd al-Rahman al-Rashid) | https://en.wikipedia.org/wiki/Abd_al-Rahman_al-Rashid | UNVERIFIED |
| FTR ruler | Almamy Abdul Qadir Kan, age 50 | birth/death not on Wikidata (Abdul Kader Kan) | https://en.wikipedia.org/wiki/Abdul_Kader_Kan | UNVERIFIED |
| KOK ruler | Narbuta Bi, age 45 | birth/death not on Wikidata (Narbuta Bi) | https://en.wikipedia.org/wiki/Narbuta_Bi | UNVERIFIED |
| ACH ruler | Sultan Alauddin Muhammad Syah, age 40 -> Sultan Alauddin Muhammad Syah, age 29 | b. 1760, d. 1795; age at start 29 ; reign: 1781-1795 | https://en.wikipedia.org/wiki/Alauddin_Muhammad_Syah ; https://www.wikidata.org/wiki/Q18204967 | CORRECTED |

### Historical events

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| rev_valmy | Battle of Valmy, 20 September 1792 (cannonade) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Valmy | VERIFIED |
| rev_louisiana | Louisiana Purchase Treaty, 30 April 1803 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Louisiana_Purchase | VERIFIED |
| rev_tilsit | Treaties of Tilsit, 7 and 9 July 1807 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Treaties_of_Tilsit | VERIFIED |
| rev_russia_1812 | Russian campaign of 1812; Battle of Borodino, 7 September 1812 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/French_invasion_of_Russia | VERIFIED |
| rev_leipzig | Battle of Leipzig, 16-19 October 1813 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Leipzig | VERIFIED |
| rev_bastille | Storming of the Bastille, 14 July 1789 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Storming_of_the_Bastille | VERIFIED |
| rev_us_funding | Report on Public Credit, January 1790 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/First_Report_on_the_Public_Credit | VERIFIED |
| rev_haiti | Slave uprising in Saint-Domingue, 22 August 1791 (Bois Caïman) -> Slave uprising in Saint-Domingue, began 22 August 1791 (Bois Caïman ceremony traditionally dated 14 August 1791) | uprising start 22 Aug 1791 (Wikidata P580); Bois Caïman ceremony is traditionally 14 Aug, not 22 Aug | https://en.wikipedia.org/wiki/Haitian_Revolution | CORRECTED |
| rev_louis_xvi | Execution of Louis XVI, 21 January 1793 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Execution_of_Louis_XVI | VERIFIED |
| rev_partition_1793 | Second Partition of Poland, 23 January 1793 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Second_Partition_of_Poland | VERIFIED |
| rev_napoleon | Coronation of Napoleon I, 2 December 1804 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Coronation_of_Napoleon | VERIFIED |
| rev_trafalgar | Battle of Trafalgar, 21 October 1805 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Trafalgar | VERIFIED |
| rev_continental_system | Berlin Decree (Continental System), 21 November 1806 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Continental_System | VERIFIED |
| rev_waterloo | Battle of Waterloo, 18 June 1815 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Waterloo | VERIFIED |
| rev_vienna | Congress of Vienna, September 1814 - June 1815 -> Congress of Vienna, 1 November 1814 - 9 June 1815 (delegates arrived from September 1814; Final Act 9 June 1815) | Wikidata start 1814-11, Final Act signed 9 June 1815 | https://en.wikipedia.org/wiki/Congress_of_Vienna | CORRECTED |
| rev_ayacucho | Battle of Ayacucho, 9 December 1824 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Ayacucho | VERIFIED |
| rev_1848 | Revolutions of 1848, February-March 1848 -> Revolutions of 1848, January 1848 - October 1849 (main outbreaks February-March 1848) | Wikidata 1848-01-12 to 1849-10-04; game said Feb-Mar only | https://en.wikipedia.org/wiki/Revolutions_of_1848 | CORRECTED |

### Polities, alliances, religion

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| relations: Triple Alliance GBR-PRU-NLD (1788), FRA-SPA Family Compact, FRA-AUT 1756, AUT-RUS 1781, OTT vs RUS+AUT (1787-92), SWE vs RUS (1788-90) | as in data | consistent with Wikipedia articles on the Triple Alliance (1788), Pacte de Famille, Russo-Turkish War 1787-92, Russo-Swedish War 1788-90 | https://en.wikipedia.org/wiki/Triple_Alliance_(1788) | VERIFIED (from article text; not line-by-line) |
| Ottoman sultan Selim III | acceded 7 Apr 1789 | Abdul Hamid I died 7 Apr 1789 | https://en.wikipedia.org/wiki/Selim_III | VERIFIED |
| Saint-Domingue governor Peynier | Comte de Peynier | no Wikipedia page found by title | https://en.wikipedia.org/wiki/Saint-Domingue | UNVERIFIED |
