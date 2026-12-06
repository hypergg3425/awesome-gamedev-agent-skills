# Scenario: Industrial Era (`industrial_era`)

Status: v2.0 reconstruction by workstream B1. Everything marked `approximate` in `data/scenarios/industrial_era.json` is a best-effort reconstruction. Population, treasury and army sizes are **gameplay estimates** produced by `ScenarioLoader` (they are not documented statistics).

## Start date
* 1871-01 (the German Empire is proclaimed on 18 January 1871; Paris capitulates on 28 January). Turns are three months long; ages are computed for the start date (see `tests/t_scenarios_v2.gd`, which checks 29 ruler ages against birth years).

## What changed in v2.0
* Countries: 60 -> 88 (all 410 provinces now have a named owner; 51 provinces were previously generic `<Region> Peoples` filler).
* 28 new political entities, of which 24 are `native: true` named cultural groups where no state can be drawn.
* Scenario-specific province names layer (`province_names`): 51 provinces; geo layer notes: 0.
* Claims: 43 entries for 22 countries; alliances/vassals/wars were reviewed against the sources below.

## Sources
### Main historical sources
* European rulers and the Franco-Prussian War: Michael Howard, The Franco-Prussian War (1961); standard regnal lists (Wikipedia, CC BY-SA 4.0).
* Ottoman, Qing, Meiji and South/Southeast Asian states: Cambridge History of China vol. 10-11; Totman (2005); Thapar (2002).
* Africa: UNESCO General History of Africa vol. 6 (1989); Roland Oliver, The African Experience (1991); Wikipedia lists of rulers (Asante, Dahomey, Sokoto, Bornu, Wadai, Buganda, Yeke, Ndebele).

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
| GBR | United Kingdom of Great Britain and Ireland | constitutional_monarchy | Victoria (PM Gladstone) (51) | Albert Edward, Prince of Wales | gbr_home_counties | 49 | yes |
| FRA | French Republic (National Defence) | republic | Louis-Jules Trochu (Government of National Defence) (55) | - | fra_ile_de_france | 26 | yes |
| AUH | Austria-Hungary | constitutional_monarchy | Franz Joseph I (40) | Rudolf | aut_austria | 14 | yes |
| RUS | Russian Empire | absolute_monarchy | Alexander II (52) | Alexander | rus_novgorod | 35 | yes |
| OTT | Ottoman Empire | absolute_monarchy | Abdulaziz (40) | - | tur_constantinople | 36 | yes |
| ITA | Kingdom of Italy | constitutional_monarchy | Victor Emmanuel II (50) | Umberto | ita_lazio | 12 | yes |
| SPA | Kingdom of Spain | constitutional_monarchy | Amadeo I (25) | - | esp_new_castile | 17 | yes |
| POR | Kingdom of Portugal | constitutional_monarchy | Luís I (32) | - | prt_south_portugal | 8 | yes |
| NLD | Kingdom of the Netherlands | constitutional_monarchy | William III (53) | - | nld_holland | 14 | yes |
| BEL | Kingdom of Belgium | constitutional_monarchy | Leopold II (35) | - | bel_flanders | 2 | yes |
| SWN | United Kingdoms of Sweden and Norway | constitutional_monarchy | Charles XV (44) | Oscar | swe_svealand | 6 | yes |
| DEN | Kingdom of Denmark | constitutional_monarchy | Christian IX (52) | - | dnk_zealand | 4 | yes |
| SWI | Swiss Confederation | republic | Federal Council (Bundesrat) (50) | - | che_switzerland | 1 | yes |
| GRE | Kingdom of Greece | constitutional_monarchy | George I (25) | - | grc_central_greece | 3 | yes |
| SRB | Principality of Serbia | constitutional_monarchy | Prince Milan Obrenović IV (16) | - | srb_serbia | 1 | yes |
| ROU | Principality of Romania | constitutional_monarchy | Carol I (31) | - | rou_wallachia | 2 | yes |
| MNE | Principality of Montenegro | absolute_monarchy | Nikola I (29) | - | mne_montenegro | 1 | yes |
| EGY | Khedivate of Egypt | absolute_monarchy | Isma'il Pasha (40) | - | egy_cairo | 8 | yes |
| TUN | Beylik of Tunis | absolute_monarchy | Muhammad as-Sadiq Bey (57) | - | tun_tunisia | 1 | yes |
| MAR | Sultanate of Morocco | absolute_monarchy | Muhammad IV (65) | - | mar_fez | 2 | yes |
| ETH | Ethiopian Empire | absolute_monarchy | Kassa Mercha (Yohannes IV) (33) | - | eth_oromiya | 1 | yes |
| ZAN | Sultanate of Zanzibar | absolute_monarchy | Barghash bin Said (34) | - | tza_morogoro | 2 | yes |
| MAD | Kingdom of Madagascar (Merina) | absolute_monarchy | Ranavalona II (41) | - | mdg_madagascar | 1 | yes |
| BOR | South African Republic (Transvaal) | republic | Marthinus Wessel Pretorius (51) | - | zaf_limpopo | 1 | yes |
| LIB | Republic of Liberia | republic | Edward James Roye (55) | - | lbr_liberia | 1 | yes |
| QAJ | Qajar Persia | absolute_monarchy | Naser al-Din Shah (39) | - | irn_jibal | 7 | yes |
| OMN | Sultanate of Muscat and Oman | absolute_monarchy | Turki bin Said (38) | - | omn_oman | 2 | yes |
| QNG | Qing Empire | absolute_monarchy | Tongzhi Emperor (Dowager Cixi) (14) | - | chn_jilin | 12 | yes |
| KOR | Joseon Korea | absolute_monarchy | Gojong (Daewongun regent) (18) | - | kor_gangwon | 3 | yes |
| JPN | Empire of Japan (Meiji) | empire | Meiji Emperor (18) | - | jpn_iwate | 4 | yes |
| SIA | Kingdom of Siam | absolute_monarchy | Chulalongkorn (Rama V) (17) | - | tha_chiang_mai | 3 | yes |
| BUR | Konbaung Burma | absolute_monarchy | Mindon Min (62) | - | mmr_shan | 1 | yes |
| DAI | Đại Nam (Nguyễn Vietnam) | absolute_monarchy | Tự Đức (41) | - | vnm_nghe_an | 1 | yes |
| AFG | Emirate of Afghanistan | absolute_monarchy | Sher Ali Khan (45) | - | afg_badakhshan | 3 | yes |
| KSH | Kashgaria (Yaqub Beg) | absolute_monarchy | Yaqub Beg (51) | - | chn_xinjiang | 1 | yes |
| KOK | Khanate of Kokand | absolute_monarchy | Khudayar Khan (41) | - | kgz_kyrgyzstan | 1 | yes |
| BUK | Emirate of Bukhara (Russian protectorate) | absolute_monarchy | Muzaffar ad-Din (40) | - | uzb_bukhoro | 2 | yes |
| KHV | Khanate of Khiva | absolute_monarchy | Muhammad Rahim II (25) | - | uzb_karakalpakstan | 2 | yes |
| NPL | Kingdom of Nepal (Rana regime) | military_government | Jung Bahadur Rana (54) | - | npl_nepal | 1 | yes |
| USA | United States of America | republic | Ulysses S. Grant (48) | - | usa_new_york | 12 | yes |
| CAN | Dominion of Canada | constitutional_monarchy | John A. Macdonald (55) | - | can_ontario | 6 | yes |
| MEX | Mexican Republic | republic | Benito Juárez (64) | - | mex_jalisco | 5 | yes |
| BRA | Empire of Brazil | constitutional_monarchy | Pedro II (45) | - | bra_minas_gerais | 8 | yes |
| ARG | Argentine Republic | republic | Domingo F. Sarmiento (59) | - | arg_buenos_aires | 4 | yes |
| URU | Oriental Republic of Uruguay | republic | Lorenzo Batlle (60) | - | ury_uruguay | 1 | yes |
| PAR | Republic of Paraguay | republic | Cirilo Antonio Rivarola (34) | - | pry_paraguay | 1 | yes |
| CHL | Republic of Chile | republic | José Joaquín Pérez (69) | - | chl_antofagasta | 2 | yes |
| BOL | Republic of Bolivia | republic | Agustín Morales (62) | - | bol_bolivia | 1 | yes |
| PER | Republic of Peru | republic | José Balta (56) | - | per_loreto | 2 | yes |
| ECU | Republic of Ecuador | republic | Gabriel García Moreno (49) | - | ecu_ecuador | 1 | yes |
| COL | United States of Colombia | republic | Eustorgio Salgar (39) | - | col_antioquia | 3 | yes |
| VNZ | Republic of Venezuela | republic | Antonio Guzmán Blanco (41) | - | ven_venezuela | 1 | yes |
| HTI | Republic of Haiti | republic | Nissage Saget (61) | - | hti_haiti | 1 | yes |
| DOM | Dominican Republic | republic | Buenaventura Báez (59) | - | dom_dominican_rep | 1 | yes |
| GTM | Republic of Guatemala | military_government | Vicente Cerna (56) | - | gtm_guatemala | 1 | yes |
| HND | Republic of Honduras | military_government | José María Medina (50) | - | hnd_honduras | 1 | yes |
| SLV | Republic of El Salvador | military_government | Francisco Dueñas (59) | - | slv_el_salvador | 1 | yes |
| NIC | Republic of Nicaragua | military_government | Fernando Guzmán (58) | - | nic_nicaragua | 1 | yes |
| CRI | Republic of Costa Rica | military_government | Tomás Guardia Gutiérrez (40) | - | cri_costa_rica | 1 | yes |
| GER | German Empire | constitutional_monarchy | Wilhelm I (Chancellor Bismarck) (73) | Frederick William | deu_brandenburg | 13 | no |
| ASN | Asante Empire | absolute_monarchy | Asantehene Kofi Karikari (35) | - | gha_ghana | 1 | yes |
| DAH | Kingdom of Dahomey | absolute_monarchy | King Glele (57) | - | ben_benin | 2 | yes |
| SOK | Sokoto Caliphate | theocracy | Sultan Ahmadu Rufai (60) | - | nga_niger | 2 | yes |
| KNB | Bornu (Shehu Umar) | absolute_monarchy | Shehu Umar of Bornu (50) | - | nga_borno | 1 | yes |
| WAD | Sultanate of Wadai | absolute_monarchy | Sultan Ali of Wadai (40) | - | tcd_batha | 2 | yes |
| BUG | Kingdom of Buganda | absolute_monarchy | Kabaka Mutesa I (34) | - | uga_uganda | 1 | yes |
| RWD | Kingdoms of Rwanda and Burundi | absolute_monarchy | Mwami Kigeli IV Rwabugiri (31) | - | rwa_rwanda | 2 | yes |
| NYM | Nyamwezi Kingdoms (Mirambo) | tribal_confederation | Mirambo (31) | - | tza_tabora | 1 | yes |
| MSR | Yeke Kingdom of Msiri (Garanganze) | absolute_monarchy | Msiri (40) | - | cod_katanga | 1 | yes |
| TTP | Swahili-Arab Trading Domain (Tippu Tip) | military_government | Hamed bin Muhammad (Tippu Tip) (38) | - | cod_orientale | 1 | yes |
| KNG | Kingdom of Kongo (São Salvador) | absolute_monarchy | Pedro V of Kongo (45) | - | cog_congo | 2 | yes |
| NDB | Ndebele Kingdom | absolute_monarchy | Lobengula (26) | - | zwe_zimbabwe | 1 | yes |
| LOZ | Lozi Kingdom (Barotseland) | absolute_monarchy | Litunga Sipopa (45) | - | zmb_zambia | 1 | yes |
| TCL | Toucouleur Empire | theocracy | Ahmadu Seku (35) | - | mli_kayes | 2 | yes |
| KWT | Sheikhdom of Kuwait | absolute_monarchy | Sheikh Abdullah II Al Sabah (56) | - | kwt_kuwait | 2 | yes |
| NJD | Emirate of Najd (Second Saudi State) | theocracy | Abdallah bin Faisal (43) | - | sau_najd | 1 | yes |
| BRU | Sultanate of Brunei (reduced) | absolute_monarchy | Sultan Abdul Mumin (70) | - | brn_brunei | 2 | yes |
| SRW | Raj of Sarawak (Brooke) | absolute_monarchy | Rajah Charles Brooke (41) | - | mys_sarawak | 1 | yes |
| FJI | Fijian Chiefdoms (Cakobau) | tribal_confederation | Ratu Seru Cakobau (55) | - | fji_fiji | 1 | yes |
| PNG | Papuan and Melanesian Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | png_west_new_britain | 5 | yes |
| SHL | Hausa, Nupe and Savanna Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | nga_taraba | 2 | yes |
| GUL | Guinea Coast and Forest Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | civ_cote_d_ivoire | 5 | yes |
| CAF | Central African Forest and Savanna Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | cmr_cameroon | 3 | yes |
| SWH | Swahili Coast Towns and Eastern Bantu Peoples | tribal_confederation | Chiefs and elders (unnamed) (40) | - | mwi_malawi | 1 | yes |
| SOMA | Somali and Afar Peoples (Horn of Africa) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | som_somalia | 3 | yes |
| SAF | Southern African Peoples (Bantu, Khoikhoi and San) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | bwa_botswana | 3 | yes |
| HIM | Himalayan Valleys (Nepal and Bhutan) | tribal_confederation | Chiefs and elders (unnamed) (40) | - | btn_bhutan | 1 | yes |
| SAH | Tuareg and Saharan Oasis Chiefdoms | tribal_confederation | Chiefs and elders (unnamed) (40) | - | dza_algerian_sahara | 2 | yes |

## Notes per new or changed country

* **ASN - Asante Empire**: Kofi Karikari (r. 1867-1874) was about to invade the Gold Coast protectorate (1873); the British Gold Coast Colony is formed only in 1874, so the whole region is Asante here. Age is approximate.
* **DAH - Kingdom of Dahomey**: Glele (r. 1858-1889) ruled Dahomey with its Amazon regiments; birth year is approximate.
* **SOK - Sokoto Caliphate**: Ahmadu Rufai (r. 1867-1873) headed the caliphate founded by Usman dan Fodio in 1804; the emirates (Gwandu, Kano, Yola) are merged and the Yoruba states in the same modern region are not drawn separately. Age is a guess.
* **KNB - Bornu (Shehu Umar)**: Umar (r. 1853-1881) ruled Bornu as shehu of the Kanemi dynasty after the Sayfawa mais; age is approximate.
* **WAD - Sultanate of Wadai**: Ali ibn Muhammad Sharif (r. 1858-1874) was the strong ruler of Wadai in the central Sudan; age is approximate.
* **BUG - Kingdom of Buganda**: Mutesa I (r. 1856-1884) received Speke (1862) and Stanley (1875); birth year c. 1837.
* **RWD - Kingdoms of Rwanda and Burundi**: Rwabugiri (r. 1853-1895) expanded Rwanda; Burundi under Mwezi IV Gisabo (r. 1852-1908) is merged. Ages are approximate.
* **NYM - Nyamwezi Kingdoms (Mirambo)**: Mirambo (c. 1840-1884) was building his Ruga-Ruga state in the early 1870s; the date of his rise is approximate.
* **MSR - Yeke Kingdom of Msiri (Garanganze)**: Msiri (r. c. 1856-1891) built a copper-and-ivory trading state in Katanga; birth year is approximate.
* **TTP - Swahili-Arab Trading Domain (Tippu Tip)**: From the 1870s Tippu Tip built a trading domain in the eastern Congo; in 1871 it is still emerging.
* **KNG - Kingdom of Kongo (São Salvador)**: Pedro V (r. 1859-1891) ruled a Portuguese-influenced rump kingdom; its capital São Salvador lies in Angola, so the modern regions shown are only its sphere.
* **NDB - Ndebele Kingdom**: Lobengula was crowned in 1870 after Mzilikazi's death in 1868 (b. c. 1845, approximate).
* **LOZ - Lozi Kingdom (Barotseland)**: Sipopa (r. 1864-1876) restored the Lozi kingdom after the Kololo interlude; age is approximate.
* **TCL - Toucouleur Empire**: Ahmadu Seku (r. 1864-1893) inherited El Hadj Umar's empire from Segou; Masina and Timbuktu are only loosely held. Birth year c. 1836.
* **KWT - Sheikhdom of Kuwait**: Abdullah II (r. 1866-1892); Qatar under the Al Thani is merged. Age is approximate.
* **NJD - Emirate of Najd (Second Saudi State)**: Abdallah and Saud (sons of Faisal bin Turki) fought over Najd in 1865-1871; the Rashidis of Hail are rising. Age is approximate.
* **BRU - Sultanate of Brunei (reduced)**: Abdul Mumin (r. 1852-1885) lost territory to Sarawak; Sabah is shown with Brunei before the British North Borneo Company (1881). Age is approximate.
* **SRW - Raj of Sarawak (Brooke)**: Charles Brooke (b. 1829) succeeded James Brooke in 1868 as White Rajah.
* **FJI - Fijian Chiefdoms (Cakobau)**: Cakobau (b. c. 1815) led the Tovata confederacy; he proclaims the Kingdom of Fiji in June 1871, so it is shown slightly early.
* **PNG - Papuan and Melanesian Peoples**: New Guinea and Melanesian peoples; German and British claims on the coast come after 1884.
* **SHL - Hausa, Nupe and Savanna Peoples**: Mossi and Gur peoples and non-caliphate Hausa areas.
* **GUL - Guinea Coast and Forest Peoples**: Mande (Samori's Wassoulou emerges in the 1870s), Akan, Yoruba and Atlantic-coast peoples; not modelled.
* **CAF - Central African Forest and Savanna Peoples**: Peoples of the Congo basin, Cameroon, Gabon and the Ubangi; the Adamawa emirate and the Fang are not drawn separately.
* **SWH - Swahili Coast Towns and Eastern Bantu Peoples**: Interior peoples of Malawi and the lakes region; Zanzibar and the coast are shown separately.
* **SOMA - Somali and Afar Peoples (Horn of Africa)**: Somali clan sultanates (Majeerteen, Geledi) and Afar sultans; Ottoman and Egyptian garrisons hold some coastal towns.
* **SAF - Southern African Peoples (Bantu, Khoikhoi and San)**: Zulu (Mpande, d. 1872), Swazi, Tswana and Sotho kingdoms and Khoikhoi groups beyond the colonial frontier; not drawn individually.
* **HIM - Himalayan Valleys (Nepal and Bhutan)**: A cultural group, not one state: the political map of this region and date is not securely documented, so no ruler is named.
* **SAH - Tuareg and Saharan Oasis Chiefdoms**: Tuareg confederations and the Moorish emirates of Mauritania (Trarza, Adrar); no single state.


## Historical verification log (workstream L2, accessed 2026-12-05)

Method: `tools/verify_history2.py persons|events` (Wikidata birth/death dates, Wikipedia reign text and article introductions; Wikidata/Wikipedia CC0 / CC BY-SA 4.0). Ages are computed for the scenario start month; where a source gives only a birth year the age is +-1. Status: VERIFIED = matches source, CORRECTED = game data changed, UNVERIFIED = not confirmed. Data keys `verified`/`verified_on` are set on checked rulers and events; events also carry `reference_url`.

Coverage: persons {'VERIFIED': 61, 'CORRECTED': 14, 'UNVERIFIED': 5}; events {'VERIFIED': 14, 'CORRECTED': 1}; other items {'VERIFIED': 2, 'UNVERIFIED': 1}.

### Rulers and heirs

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| GBR ruler | Victoria (PM Gladstone), age 51 | b. 1819-05-24, d. 1901-01-22; age at start 51 ; reign: 20 June 1837 –  | https://en.wikipedia.org/wiki/Queen_Victoria ; https://www.wikidata.org/wiki/Q9439 | VERIFIED |
| GBR heir | Albert Edward, Prince of Wales, age 29 | b. 1841-11-09, d. 1910-05-06; age at start 29 ; reign: 22 January 1901–  | https://en.wikipedia.org/wiki/Edward_VII ; https://www.wikidata.org/wiki/Q20875 | VERIFIED |
| FRA ruler | Louis-Jules Trochu (Government of National Defence), age 55 | b. 1815-03-12, d. 1896-10-07; age at start 55 ; term_start: 4 September 1870 | https://en.wikipedia.org/wiki/Louis-Jules_Trochu ; https://www.wikidata.org/wiki/Q441235 | VERIFIED |
| AUH ruler | Franz Joseph I, age 40 | b. 1830-08-18, d. 1916-11-21; age at start 40 ; reign: 2 December 1848 –  | https://en.wikipedia.org/wiki/Franz_Joseph_I ; https://www.wikidata.org/wiki/Q51056 | VERIFIED |
| AUH heir | Rudolf, age 12 | b. 1858-08-21, d. 1889-01-30; age at start 12 | https://en.wikipedia.org/wiki/Rudolf,_Crown_Prince_of_Austria ; https://www.wikidata.org/wiki/Q152923 | VERIFIED |
| RUS ruler | Alexander II, age 52 | b. 1818-04-17, d. 1881-03-01; age at start 52 ; reign: 2 March 1855 | https://en.wikipedia.org/wiki/Alexander_II_of_Russia ; https://www.wikidata.org/wiki/Q83171 | VERIFIED |
| RUS heir | Alexander, age 25 | b. 1845-03-10, d. 1894-10-20; age at start 25 ; reign: 13 March 1881 | https://en.wikipedia.org/wiki/Alexander_III_of_Russia ; https://www.wikidata.org/wiki/Q120180 | VERIFIED |
| OTT ruler | Abdulaziz, age 40 | b. 1830-02-08, d. 1876-06-04; age at start 40 ; reign: 25 June 1861 | https://en.wikipedia.org/wiki/Abdulaziz ; https://www.wikidata.org/wiki/Q151500 | VERIFIED |
| ITA ruler | Victor Emmanuel II, age 50 | b. 1820-03-14, d. 1878-01-09; age at start 50 ; reign:  | https://en.wikipedia.org/wiki/Victor_Emmanuel_II ; https://www.wikidata.org/wiki/Q168691 | VERIFIED |
| ITA heir | Umberto, age 26 | b. 1844-03-14, d. 1900-07-29; age at start 26 ; reign:  | https://en.wikipedia.org/wiki/Umberto_I_of_Italy ; https://www.wikidata.org/wiki/Q153688 | VERIFIED |
| SPA ruler | Amadeo I, age 25 | b. 1845-05-30, d. 1890-01-18; age at start 25 ; reign: 16 November 1870 | https://en.wikipedia.org/wiki/Amadeo_I_of_Spain ; https://www.wikidata.org/wiki/Q32432 | VERIFIED |
| POR ruler | Luís I, age 32 | b. 1838-10-31, d. 1889-10-19; age at start 32 ; reign: 11 November 1861 –  19 October 1889 | https://en.wikipedia.org/wiki/Luís_I_of_Portugal ; https://www.wikidata.org/wiki/Q156175 | VERIFIED |
| NLD ruler | William III, age 53 | b. 1817-02-19, d. 1890-11-23; age at start 53 ; reign: 17 March 1849 – 23 November 1890 | https://en.wikipedia.org/wiki/William_III_of_the_Netherlands ; https://www.wikidata.org/wiki/Q125649 | VERIFIED |
| BEL ruler | Leopold II, age 35 | b. 1835-04-09, d. 1909-12-17; age at start 35 ; reign:  | https://en.wikipedia.org/wiki/Leopold_II_of_Belgium ; https://www.wikidata.org/wiki/Q12967 | VERIFIED |
| SWN ruler | Charles XV, age 44 | b. 1826-05-03, d. 1872-09-18; age at start 44 ; reign: 8 July 1859 – 18 September 1872 | https://en.wikipedia.org/wiki/Charles_XV ; https://www.wikidata.org/wiki/Q52925 | VERIFIED |
| SWN heir | Oscar, age 41 -> Oscar, age 42 | b. 1829-01-21, d. 1907-12-08; age at start 42 ; reign: 18 September 1872 –  | https://en.wikipedia.org/wiki/Oscar_II ; https://www.wikidata.org/wiki/Q52924 | CORRECTED |
| DEN ruler | Christian IX, age 52 | b. 1818-04-08, d. 1906-01-29; age at start 52 ; reign: 15 November 1863 –  | https://en.wikipedia.org/wiki/Christian_IX ; https://www.wikidata.org/wiki/Q151305 | VERIFIED |
| GRE ruler | George I, age 25 | b. 1845-12-24, d. 1913-03-18; age at start 25 ; reign: 30 March 1863 – 18 March 1913 | https://en.wikipedia.org/wiki/George_I_of_Greece ; https://www.wikidata.org/wiki/Q17142 | VERIFIED |
| SRB ruler | Prince Milan Obrenović IV, age 16 | b. 1854-08-10, d. 1901-01-29; age at start 16 ; reign: 6 March 1882 – 6 March 1889 | https://en.wikipedia.org/wiki/Milan_I_of_Serbia ; https://www.wikidata.org/wiki/Q313829 | VERIFIED |
| ROU ruler | Carol I, age 31 | b. 1839-04-20, d. 1914-10-10; age at start 31 ; reign: 15 March 1881 – 10 October 1914 | https://en.wikipedia.org/wiki/Carol_I_of_Romania ; https://www.wikidata.org/wiki/Q57146 | VERIFIED |
| MNE ruler | Nikola I, age 29 | b. 1841-09-25, d. 1921-03-01; age at start 29 ; reign:  | https://en.wikipedia.org/wiki/Nicholas_I_of_Montenegro ; https://www.wikidata.org/wiki/Q283255 | VERIFIED |
| EGY ruler | Isma'il Pasha, age 40 | b. 1830-12-31, d. 1895-03-02; age at start 40 ; reign: 19 January 1863 – 26 June 1879 | https://en.wikipedia.org/wiki/Isma'il_Pasha_of_Egypt ; https://www.wikidata.org/wiki/Q159378 | VERIFIED |
| TUN ruler | Muhammad as-Sadiq Bey, age 57 | b. 1813-02-07, d. 1882-10-28; age at start 57 | https://en.wikipedia.org/wiki/Muhammad_III_as-Sadiq ; https://www.wikidata.org/wiki/Q1588031 | VERIFIED |
| MAR ruler | Muhammad IV, age 65 -> Muhammad IV, age 67 | b. 1803, d. 1873-09-16; age at start 67 ; reign: 1859–1873 | https://en.wikipedia.org/wiki/Muhammad_IV_of_Morocco ; https://www.wikidata.org/wiki/Q962860 | CORRECTED |
| ETH ruler | Kassa Mercha (Yohannes IV), age 33 | b. 1837-07-11, d. 1889-03-09; age at start 33 ; reign: 11 July 1871 – 10 March 1889 | https://en.wikipedia.org/wiki/Yohannes_IV ; https://www.wikidata.org/wiki/Q315659 | VERIFIED |
| ZAN ruler | Barghash bin Said, age 34 | b. 1837, d. 1888-03-26; age at start 33 ; reign: 7 October 1870 – 26 March 1888 | https://en.wikipedia.org/wiki/Barghash_bin_Said_of_Zanzibar ; https://www.wikidata.org/wiki/Q703018 | VERIFIED |
| MAD ruler | Ranavalona II, age 41 | b. 1829, d. 1883-07-13; age at start 41 ; reign: 2 April 1868 – 13 July 1883 | https://en.wikipedia.org/wiki/Ranavalona_II ; https://www.wikidata.org/wiki/Q240168 | VERIFIED |
| BOR ruler | Marthinus Wessel Pretorius, age 51 | b. 1819-09-17, d. 1901-05-19; age at start 51 | https://en.wikipedia.org/wiki/Marthinus_Wessel_Pretorius ; https://www.wikidata.org/wiki/Q440141 | VERIFIED |
| LIB ruler | Edward James Roye, age 55 | b. 1815-02-03, d. 1872-02-12; age at start 55 ; term_start: January 3, 1870 | https://en.wikipedia.org/wiki/Edward_James_Roye ; https://www.wikidata.org/wiki/Q879069 | VERIFIED |
| QAJ ruler | Naser al-Din Shah, age 39 | b. 1831-07-16, d. 1896-05-01; age at start 39 ; reign: 5 September 1848 – 1 May 1896 | https://en.wikipedia.org/wiki/Naser_al-Din_Shah_Qajar ; https://www.wikidata.org/wiki/Q159416 | VERIFIED |
| OMN ruler | Turki bin Said, age 38 | b. 1832-06-04, d. 1888-06-04; age at start 38 ; reign: 30 January 1871 – 4 June 1888 | https://en.wikipedia.org/wiki/Turki_bin_Said ; https://www.wikidata.org/wiki/Q580930 | VERIFIED |
| QNG ruler | Tongzhi Emperor (Dowager Cixi), age 14 | b. 1856-04-27, d. 1875-01-12; age at start 14 ; reign: 11 November 1861 – 12 January 1875( | https://en.wikipedia.org/wiki/Tongzhi_Emperor ; https://www.wikidata.org/wiki/Q318811 | VERIFIED |
| KOR ruler | Gojong (Daewongun regent), age 18 | b. 1852-07-25, d. 1919-01-21; age at start 18 ; reign: 29 August 1910 – 21 January 1919 | https://en.wikipedia.org/wiki/Gojong_of_Korea ; https://www.wikidata.org/wiki/Q257425 | VERIFIED |
| JPN ruler | Meiji Emperor, age 18 | b. 1852-11-03, d. 1912-07-30; age at start 18 ; reign: 30 January 1867 –  | https://en.wikipedia.org/wiki/Emperor_Meiji ; https://www.wikidata.org/wiki/Q174231 | VERIFIED |
| SIA ruler | Chulalongkorn (Rama V), age 17 | b. 1853-09-20, d. 1910-10-23; age at start 17 ; reign: 1 October 1868 –  | https://en.wikipedia.org/wiki/Chulalongkorn ; https://www.wikidata.org/wiki/Q158861 | VERIFIED |
| BUR ruler | Mindon Min, age 62 | b. 1808-07-08, d. 1878-10-01; age at start 62 ; reign: 18 February 1853 – 1 October 1878 | https://en.wikipedia.org/wiki/Mindon_Min ; https://www.wikidata.org/wiki/Q574358 | VERIFIED |
| DAI ruler | Tự Đức, age 41 | b. 1829-09-22, d. 1883-07-17; age at start 41 ; reign: 5 November 1847 – 19 July 1883 | https://en.wikipedia.org/wiki/Tự_Đức ; https://www.wikidata.org/wiki/Q466976 | VERIFIED |
| AFG ruler | Sher Ali Khan, age 45 | b. 1825, d. 1879-02-21; age at start 45 ; reign: 9 June 1863 – 10 May 1866 | https://en.wikipedia.org/wiki/Sher_Ali_Khan ; https://www.wikidata.org/wiki/Q40427 | VERIFIED |
| KSH ruler | Yaqub Beg, age 51 | birth/death not on Wikidata (Yakub Beg) | https://en.wikipedia.org/wiki/Yakub_Beg ; https://www.wikidata.org/wiki/Q21073149 | UNVERIFIED |
| KOK ruler | Khudayar Khan, age 41 -> Khudayar Khan, age 35 | b. 1835, d. 1886; age at start 35 ; reign: 1845 — 1875 | https://en.wikipedia.org/wiki/Muhammad_Khudayar_Khan ; https://www.wikidata.org/wiki/Q6402843 | CORRECTED |
| BUK ruler | Muzaffar ad-Din, age 40 -> Muzaffar ad-Din, age 36 | b. 1834, d. 1885-10-31; age at start 36 ; reign: 1860 – 1885 | https://en.wikipedia.org/wiki/Muzaffar_bin_Nasrullah ; https://www.wikidata.org/wiki/Q4305947 | CORRECTED |
| KHV ruler | Muhammad Rahim II, age 25 | b. 1845, d. 1910; age at start 25 ; reign:  | https://en.wikipedia.org/wiki/Muhammad_Rahim_Khan_II_of_Khiva ; https://www.wikidata.org/wiki/Q3827288 | VERIFIED |
| NPL ruler | Jung Bahadur Rana, age 54 -> Jung Bahadur Rana, age 53 | b. 1817-06-18, d. 1877-02-25; age at start 53 ; reign: 6 August 1856 – 25 February 1877 | https://en.wikipedia.org/wiki/Jung_Bahadur_Rana ; https://www.wikidata.org/wiki/Q2355896 | CORRECTED |
| USA ruler | Ulysses S. Grant, age 48 | b. 1822-04-27, d. 1885-07-23; age at start 48 ; term_start: March 4, 1869 | https://en.wikipedia.org/wiki/Ulysses_S._Grant ; https://www.wikidata.org/wiki/Q34836 | VERIFIED |
| CAN ruler | John A. Macdonald, age 55 -> John A. Macdonald, age 56 | b. 1815-01-11, d. 1891-06-06; age at start 56 ; term_start: 17 October 1878 | https://en.wikipedia.org/wiki/John_A._Macdonald ; https://www.wikidata.org/wiki/Q128702 | CORRECTED |
| MEX ruler | Benito Juárez, age 64 | b. 1806-03-21, d. 1872-07-18; age at start 64 ; term_start: 21 January 1858 | https://en.wikipedia.org/wiki/Benito_Juárez ; https://www.wikidata.org/wiki/Q182276 | VERIFIED |
| BRA ruler | Pedro II, age 45 | b. 1825-12-02, d. 1891-12-05; age at start 45 ; reign: 7 April 1831–  | https://en.wikipedia.org/wiki/Pedro_II_of_Brazil ; https://www.wikidata.org/wiki/Q156774 | VERIFIED |
| ARG ruler | Domingo F. Sarmiento, age 59 | b. 1811-02-15, d. 1888-09-11; age at start 59 ; term_start: 12 October 1868 | https://en.wikipedia.org/wiki/Domingo_Faustino_Sarmiento ; https://www.wikidata.org/wiki/Q254041 | VERIFIED |
| URU ruler | Lorenzo Batlle, age 60 | b. 1810-08-10, d. 1887-05-08; age at start 60 ; term_start: 1 March 1868 | https://en.wikipedia.org/wiki/Lorenzo_Batlle_y_Grau ; https://www.wikidata.org/wiki/Q501740 | VERIFIED |
| PAR ruler | Cirilo Antonio Rivarola, age 34 | b. 1836, d. 1878-12-31; age at start 34 ; term_start: 1 September 1870 | https://en.wikipedia.org/wiki/Cirilo_Antonio_Rivarola ; https://www.wikidata.org/wiki/Q2610334 | VERIFIED |
| CHL ruler | José Joaquín Pérez, age 69 | b. 1801-05-06, d. 1889-06-01; age at start 69 ; term_start:  | https://en.wikipedia.org/wiki/José_Joaquín_Pérez ; https://www.wikidata.org/wiki/Q1327 | VERIFIED |
| BOL ruler | Agustín Morales, age 62 | b. 1808-03-11, d. 1872-11-27; age at start 62 ; term_start: 15 January 1871 | https://en.wikipedia.org/wiki/Agustín_Morales ; https://www.wikidata.org/wiki/Q399334 | VERIFIED |
| PER ruler | José Balta, age 56 | b. 1814-04-25, d. 1872-07-26; age at start 56 | https://en.wikipedia.org/wiki/José_Balta ; https://www.wikidata.org/wiki/Q2321115 | VERIFIED |
| ECU ruler | Gabriel García Moreno, age 49 | b. 1821-12-24, d. 1875-08-06; age at start 49 ; term_start: 10 August 1869 | https://en.wikipedia.org/wiki/Gabriel_García_Moreno ; https://www.wikidata.org/wiki/Q434730 | VERIFIED |
| COL ruler | Eustorgio Salgar, age 39 | b. 1831-11-01, d. 1885-11-25; age at start 39 ; term_start: April 1, 1870 | https://en.wikipedia.org/wiki/Eustorgio_Salgar ; https://www.wikidata.org/wiki/Q3061101 | VERIFIED |
| VNZ ruler | Antonio Guzmán Blanco, age 41 | b. 1829-02-20, d. 1899-07-28; age at start 41 ; term_start: 15 September 1886 | https://en.wikipedia.org/wiki/Antonio_Guzmán_Blanco ; https://www.wikidata.org/wiki/Q602420 | VERIFIED |
| HTI ruler | Nissage Saget, age 61 -> Nissage Saget, age 60 | b. 1810-09-20, d. 1880-04-07; age at start 60 ; term_start: December 27, 1869 | https://en.wikipedia.org/wiki/Jean-Nicolas_Nissage_Saget ; https://www.wikidata.org/wiki/Q886426 | CORRECTED |
| DOM ruler | Buenaventura Báez, age 59 -> Buenaventura Báez, age 58 | b. 1812-07-14, d. 1884-03-14; age at start 58 ; term_start: May 29, 1849 | https://en.wikipedia.org/wiki/Buenaventura_Báez ; https://www.wikidata.org/wiki/Q330837 | CORRECTED |
| GTM ruler | Vicente Cerna, age 56 | b. 1815-01-22, d. 1885-06-28; age at start 56 ; term_start: 24 May 1865 | https://en.wikipedia.org/wiki/Vicente_Cerna_y_Cerna ; https://www.wikidata.org/wiki/Q882177 | VERIFIED |
| HND ruler | José María Medina, age 50 -> José María Medina, age 44 | b. 1826-03-19, d. 1878-01-23; age at start 44 | https://en.wikipedia.org/wiki/José_María_Medina ; https://www.wikidata.org/wiki/Q887800 | CORRECTED |
| SLV ruler | Francisco Dueñas, age 59 -> Francisco Dueñas, age 60 | b. 1810-12-03, d. 1884-03-04; age at start 60 ; term_start: 26 October 1863 | https://en.wikipedia.org/wiki/Francisco_Dueñas ; https://www.wikidata.org/wiki/Q888882 | CORRECTED |
| NIC ruler | Fernando Guzmán, age 58 | b. 1812-05-30, d. 1891-10-19; age at start 58 ; term_start: 1 March 1867 | https://en.wikipedia.org/wiki/Fernando_Guzmán_Solórzano ; https://www.wikidata.org/wiki/Q352744 | VERIFIED |
| CRI ruler | Tomás Guardia Gutiérrez, age 40 -> Tomás Guardia Gutiérrez, age 39 | b. 1831-12-16, d. 1882-07-06; age at start 39 ; term_start: 23 September 1877 | https://en.wikipedia.org/wiki/Tomás_Guardia_Gutiérrez ; https://www.wikidata.org/wiki/Q440671 | CORRECTED |
| GER ruler | Wilhelm I (Chancellor Bismarck), age 73 | b. 1797-03-22, d. 1888-03-09; age at start 73 ; reign: 18 January 1871 –  | https://en.wikipedia.org/wiki/Wilhelm_I ; https://www.wikidata.org/wiki/Q150652 | VERIFIED |
| GER heir | Frederick William, age 39 | b. 1831-10-18, d. 1888-06-15; age at start 39 ; reign: 9 March – 15 June 1888 | https://en.wikipedia.org/wiki/Frederick_III,_German_Emperor ; https://www.wikidata.org/wiki/Q58600 | VERIFIED |
| ASN ruler | Asantehene Kofi Karikari, age 35 -> Asantehene Kofi Karikari, age 33 | b. 1837, d. 1884; age at start 33 ; reign:  | https://en.wikipedia.org/wiki/Kofi_Karikari ; https://www.wikidata.org/wiki/Q1778369 | CORRECTED |
| DAH ruler | King Glele, age 57 | b. 1814, d. 1889-12-29; age at start 56 | https://en.wikipedia.org/wiki/Glele ; https://www.wikidata.org/wiki/Q718588 | VERIFIED |
| SOK ruler | Sultan Ahmadu Rufai, age 60 | birth/death not on Wikidata (Ahmadu Rufai) | https://en.wikipedia.org/wiki/Ahmadu_Rufai ; https://www.wikidata.org/wiki/Q21039531 | UNVERIFIED |
| BUG ruler | Kabaka Mutesa I, age 34 | b. 1837, d. 1884-10-19; age at start 33 ; reign: 1856–1884 | https://en.wikipedia.org/wiki/Muteesa_I_of_Buganda ; https://www.wikidata.org/wiki/Q889311 | VERIFIED |
| RWD ruler | Mwami Kigeli IV Rwabugiri, age 31 | b. 1840, d. 1895-09; age at start 30 ; reign: 1867 – September 1895Vansina (2004). ''Antecedents to Modern Rwanda : The Nyiginya  | https://en.wikipedia.org/wiki/Kigeli_IV_Rwabugiri ; https://www.wikidata.org/wiki/Q327452 | VERIFIED |
| NYM ruler | Mirambo, age 31 | b. 1840, d. 1884-12-02; age at start 30 ; reign: 1860–1884 | https://en.wikipedia.org/wiki/Mirambo ; https://www.wikidata.org/wiki/Q1392361 | VERIFIED |
| MSR ruler | Msiri, age 40 | b. 1830, d. 1891-12-20; age at start 40 | https://en.wikipedia.org/wiki/Msiri ; https://www.wikidata.org/wiki/Q1457609 | VERIFIED |
| TTP ruler | Hamed bin Muhammad (Tippu Tip), age 38 -> Hamed bin Muhammad (Tippu Tip), age 33 | b. 1837, d. 1905-06-13; age at start 33 | https://en.wikipedia.org/wiki/Tippu_Tip ; https://www.wikidata.org/wiki/Q458421 | CORRECTED |
| NDB ruler | Lobengula, age 26 | b. 1845, d. 1894-01; age at start 25 ; reign: September 1868 – January 1894 | https://en.wikipedia.org/wiki/Lobengula ; https://www.wikidata.org/wiki/Q1390927 | VERIFIED |
| TCL ruler | Ahmadu Seku, age 35 -> Ahmadu Seku, age 34 | b. 1836-06-21, d. 1897-12-15; age at start 34 ; reign: 1864-1893 | https://en.wikipedia.org/wiki/Ahmadu_Tall ; https://www.wikidata.org/wiki/Q2740187 | CORRECTED |
| KWT ruler | Sheikh Abdullah II Al Sabah, age 56 | b. 1814, d. 1892; age at start 56 ; reign: November 1866 – 1892 | https://en.wikipedia.org/wiki/Abdullah_II_Al-Sabah ; https://www.wikidata.org/wiki/Q3269504 | VERIFIED |
| NJD ruler | Abdallah bin Faisal, age 43 | lookup returned a different person (b. 1921); Abdallah bin Faisal (r. 1865-1871 and 1871-1871 contested) not verified | https://en.wikipedia.org/wiki/Abdullah_bin_Faisal_Al_Saud_(1923–2007) ; https://www.wikidata.org/wiki/Q4165546 | UNVERIFIED |
| BRU ruler | Sultan Abdul Mumin, age 70 | birth/death not on Wikidata (Abdul Momin of Brunei) | https://en.wikipedia.org/wiki/Abdul_Momin_of_Brunei | UNVERIFIED |
| SRW ruler | Rajah Charles Brooke, age 41 | birth/death not on Wikidata (Charles Brooke, 2nd Rajah of Sarawak) | https://en.wikipedia.org/wiki/Charles_Brooke,_2nd_Rajah_of_Sarawak | UNVERIFIED |
| FJI ruler | Ratu Seru Cakobau, age 55 | b. 1815, d. 1883; age at start 55 ; reign: 5 June 1871 – 10 October 1874 | https://en.wikipedia.org/wiki/Seru_Epenisa_Cakobau ; https://www.wikidata.org/wiki/Q681408 | VERIFIED |

### Historical events

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| ind_meiji_constitution | Constitution of the Empire of Japan, promulgated 11 February 1889 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Meiji_Constitution | VERIFIED |
| ind_bismarck_dismissed | Resignation of Otto von Bismarck, 18 March 1890 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Otto_von_Bismarck | VERIFIED |
| ind_wright | First flight of the Wright Flyer, Kitty Hawk, 17 December 1903 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Wright_Flyer | VERIFIED |
| ind_frankfurt | Treaty of Frankfurt, 10 May 1871 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Treaty_of_Frankfurt_(1871) | VERIFIED |
| ind_commune | Paris Commune, 18 March - 28 May 1871 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Paris_Commune | VERIFIED |
| ind_haihan | Abolition of the han and creation of prefectures, 29 August 1871 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Abolition_of_the_han_system | VERIFIED |
| ind_suez_shares | Purchase of the Khedive's Suez Canal shares, November 1875 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Suez_Canal | VERIFIED |
| ind_berlin_congress | Congress of Berlin, 13 June - 13 July 1878 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Congress_of_Berlin | VERIFIED |
| ind_berlin_conference | Berlin Conference, 15 November 1884 - 26 February 1885 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Berlin_Conference | VERIFIED |
| ind_shimonoseki | Treaty of Shimonoseki, 17 April 1895 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Treaty_of_Shimonoseki | VERIFIED |
| ind_fashoda | Fashoda Incident, 18 September - 3 November 1898 -> Fashoda Incident, 10 July - 3 November 1898 (Marchand reached Fashoda 10 July; Kitchener 18 September) | Wikipedia: incident ran 10 July - 3 Nov 1898; Kitchener's arrival 18 Sep | https://en.wikipedia.org/wiki/Fashoda_Incident | CORRECTED |
| ind_spanish_american | Spanish-American War, 21 April - 13 August 1898 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Spanish–American_War | VERIFIED |
| ind_russojapanese | Battle of Tsushima, 27-28 May 1905; Treaty of Portsmouth, 5 September 1905 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Tsushima | VERIFIED |
| ind_young_turks | Young Turk Revolution, 24 July 1908 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Young_Turk_Revolution | VERIFIED |
| ind_sarajevo | Assassination of Archduke Franz Ferdinand, Sarajevo, 28 June 1914 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Assassination_of_Archduke_Franz_Ferdinand | VERIFIED |

### Polities, alliances, religion

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| France in Jan 1871 | Government of National Defence (Trochu) | Trochu head of the Government of National Defence until 22 Jan 1871 | https://en.wikipedia.org/wiki/Louis_Jules_Trochu | VERIFIED |
| Germany Jan 1871 | German Empire, Wilhelm I | German Empire proclaimed 18 Jan 1871; before that King of Prussia / North German Confederation | https://en.wikipedia.org/wiki/German_Empire | VERIFIED (start month straddles the proclamation) |
| relations: war GER vs FRA; GBR-POR alliance; AUH-GER defensive | as in data | Franco-Prussian war in force Jan 1871; the Austro-German Dual Alliance dates from 1879, so a 1871 AUH-GER pact is anachronistic (kept as gameplay link) | https://en.wikipedia.org/wiki/Dual_Alliance_(1879) | UNVERIFIED |
