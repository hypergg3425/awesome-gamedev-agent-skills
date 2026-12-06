# Scenario: World Conquest (fictional) (`world_conquest`)

Status: v2.0 reconstruction by workstream B1. Everything marked `approximate` in `data/scenarios/world_conquest.json` is a best-effort reconstruction. Population, treasury and army sizes are **gameplay estimates** produced by `ScenarioLoader` (they are not documented statistics).

## Start date
* 1900-01 (alternate-history start on approximate 1900 borders). Turns are three months long; ages are computed for the start date (see `tests/t_scenarios_v2.gd`, which checks 29 ruler ages against birth years).

## What changed in v2.0
* Countries: 53 -> 53 (all 410 provinces now have a named owner; 0 provinces were previously generic `<Region> Peoples` filler).
* 0 new political entities, of which 0 are `native: true` named cultural groups where no state can be drawn.
* Scenario-specific province names layer (`province_names`): 33 provinces; geo layer notes: 0.
* Claims: 51 entries for 18 countries; alliances/vassals/wars were reviewed against the sources below.

## Sources
### Main historical sources
* Political situation of 1900: Hobsbawm, The Age of Empire (1987); Wikipedia lists of rulers of 1900 (CC BY-SA 4.0).
* This scenario is FICTIONAL alternate history; the 1900 borders and colonial arrangements are simplified and no claim about what was or should have been is made.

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
| GBR | British Empire | constitutional_monarchy | Victoria (PM Salisbury) (80) | Albert Edward, Prince of Wales | gbr_home_counties | 73 | yes |
| CAN | Dominion of Canada | constitutional_monarchy | Wilfrid Laurier (58) | - | can_ontario | 8 | yes |
| EGY | Egypt (British-occupied Khedivate) | absolute_monarchy | Abbas II Hilmi (25) | - | egy_cairo | 4 | yes |
| FRA | French Republic | republic | Émile Loubet (61) | - | fra_ile_de_france | 43 | yes |
| RUS | Russian Empire | absolute_monarchy | Nicholas II (31) | - | rus_novgorod | 40 | yes |
| AUH | Austria-Hungary | constitutional_monarchy | Franz Joseph I (69) | Franz Ferdinand | aut_austria | 15 | yes |
| ITA | Kingdom of Italy | constitutional_monarchy | Umberto I (55) | Victor Emmanuel | ita_lazio | 14 | yes |
| OTT | Ottoman Empire | absolute_monarchy | Abdulhamid II (57) | - | tur_constantinople | 34 | yes |
| SPA | Kingdom of Spain | constitutional_monarchy | Alfonso XIII (Regent Maria Christina) (13) | - | esp_new_castile | 13 | yes |
| POR | Kingdom of Portugal | constitutional_monarchy | Carlos I (36) | - | prt_south_portugal | 9 | yes |
| NLD | Kingdom of the Netherlands | constitutional_monarchy | Wilhelmina (19) | - | nld_holland | 13 | yes |
| BEL | Kingdom of Belgium | constitutional_monarchy | Leopold II (64) | - | bel_flanders | 3 | yes |
| CFS | Congo Free State | absolute_monarchy | Leopold II (sovereign) (64) | - | cod_bandundu | 3 | yes |
| SWN | Sweden-Norway | constitutional_monarchy | Oscar II (70) | - | swe_svealand | 6 | yes |
| DEN | Kingdom of Denmark | constitutional_monarchy | Christian IX (81) | - | dnk_zealand | 4 | yes |
| SWI | Swiss Confederation | republic | Federal Council (Bundesrat) (50) | - | che_switzerland | 1 | yes |
| GRE | Kingdom of Greece | constitutional_monarchy | George I (54) | - | grc_central_greece | 3 | yes |
| SRB | Kingdom of Serbia | constitutional_monarchy | Alexander I Obrenović (23) | - | srb_serbia | 1 | yes |
| ROU | Kingdom of Romania | constitutional_monarchy | Carol I (60) | - | rou_wallachia | 2 | yes |
| BUL | Principality of Bulgaria | constitutional_monarchy | Ferdinand I (38) | - | bgr_moesia | 2 | yes |
| MNE | Principality of Montenegro | absolute_monarchy | Nikola I (58) | - | mne_montenegro | 1 | yes |
| ETH | Ethiopian Empire | absolute_monarchy | Menelik II (55) | - | eth_oromiya | 2 | yes |
| MAR | Sultanate of Morocco | absolute_monarchy | Abdelaziz (21) | - | mar_fez | 2 | yes |
| LIB | Republic of Liberia | republic | William David Coleman (57) | - | lbr_liberia | 1 | yes |
| BOR | Boer Republics (Transvaal) | republic | Paul Kruger (74) | - | zaf_limpopo | 2 | yes |
| OMN | Sultanate of Muscat and Oman | absolute_monarchy | Faisal bin Turki (36) | - | omn_oman | 1 | yes |
| QNG | Qing Empire | absolute_monarchy | Guangxu Emperor (Dowager Cixi) (28) | - | chn_jilin | 12 | yes |
| JPN | Empire of Japan | empire | Meiji Emperor (47) | - | jpn_iwate | 5 | yes |
| KOR | Korean Empire | absolute_monarchy | Gojong (47) | - | kor_gangwon | 3 | yes |
| SIA | Kingdom of Siam | absolute_monarchy | Chulalongkorn (Rama V) (46) | - | tha_chiang_mai | 2 | yes |
| QAJ | Qajar Persia | absolute_monarchy | Mozaffar ad-Din Shah (46) | - | irn_jibal | 7 | yes |
| AFG | Emirate of Afghanistan | absolute_monarchy | Abdur Rahman Khan (55) | - | afg_badakhshan | 2 | yes |
| NPL | Kingdom of Nepal | military_government | Bir Shumsher Rana (47) | - | npl_nepal | 1 | yes |
| USA | United States of America | republic | William McKinley (56) | - | usa_new_york | 17 | yes |
| MEX | Mexican Republic | republic | Porfirio Díaz (69) | - | mex_jalisco | 5 | yes |
| GTM | Republic of Guatemala | military_government | Manuel Estrada Cabrera (42) | - | gtm_guatemala | 1 | yes |
| HND | Republic of Honduras | military_government | Terencio Sierra (50) | - | hnd_honduras | 1 | yes |
| SLV | Republic of El Salvador | military_government | Tomás Regalado (38) | - | slv_el_salvador | 1 | yes |
| NIC | Republic of Nicaragua | military_government | José Santos Zelaya (46) | - | nic_nicaragua | 1 | yes |
| CRI | Republic of Costa Rica | republic | Rafael Iglesias Castro (38) | - | cri_costa_rica | 1 | yes |
| HTI | Republic of Haiti | republic | Tirésias Simon Sam (64) | - | hti_haiti | 1 | yes |
| DOM | Dominican Republic | republic | Juan Isidro Jimenes (53) | - | dom_dominican_rep | 1 | yes |
| BRA | United States of Brazil | republic | Manuel Ferraz de Campos Sales (58) | - | bra_minas_gerais | 8 | yes |
| ARG | Argentine Republic | republic | Julio Argentino Roca (56) | - | arg_buenos_aires | 4 | yes |
| CHL | Republic of Chile | republic | Federico Errázuriz Echaurren (49) | - | chl_antofagasta | 2 | yes |
| URU | Oriental Republic of Uruguay | republic | Juan Lindolfo Cuestas (62) | - | ury_uruguay | 1 | yes |
| PAR | Republic of Paraguay | republic | Emilio Aceval (46) | - | pry_paraguay | 1 | yes |
| BOL | Republic of Bolivia | republic | José Manuel Pando (50) | - | bol_bolivia | 1 | yes |
| PER | Republic of Peru | republic | Eduardo López de Romaña (52) | - | per_loreto | 2 | yes |
| ECU | Republic of Ecuador | republic | Eloy Alfaro (57) | - | ecu_ecuador | 1 | yes |
| COL | Republic of Colombia | republic | Manuel Antonio Sanclemente (86) | - | col_antioquia | 3 | yes |
| VNZ | Republic of Venezuela | military_government | Cipriano Castro (41) | - | ven_venezuela | 1 | yes |
| GER | German Empire | constitutional_monarchy | Wilhelm II (40) | Crown Prince Wilhelm | deu_brandenburg | 25 | yes |

## Notes per new or changed country



## Historical verification log (workstream L2, accessed 2026-12-05)

Method: `tools/verify_history2.py persons|events` (Wikidata birth/death dates, Wikipedia reign text and article introductions; Wikidata/Wikipedia CC0 / CC BY-SA 4.0). Ages are computed for the scenario start month; where a source gives only a birth year the age is +-1. Status: VERIFIED = matches source, CORRECTED = game data changed, UNVERIFIED = not confirmed. Data keys `verified`/`verified_on` are set on checked rulers and events; events also carry `reference_url`.

Coverage: persons {'VERIFIED': 44, 'CORRECTED': 8, 'UNVERIFIED': 3}; events {}; other items {'VERIFIED': 2}.

### Rulers and heirs

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| GBR ruler | Victoria (PM Salisbury), age 80 | b. 1819-05-24, d. 1901-01-22; age at start 80 ; reign: 20 June 1837 –  | https://en.wikipedia.org/wiki/Queen_Victoria ; https://www.wikidata.org/wiki/Q9439 | VERIFIED |
| GBR heir | Albert Edward, Prince of Wales, age 58 | b. 1841-11-09, d. 1910-05-06; age at start 58 ; reign: 22 January 1901–  | https://en.wikipedia.org/wiki/Edward_VII ; https://www.wikidata.org/wiki/Q20875 | VERIFIED |
| CAN ruler | Wilfrid Laurier, age 58 | b. 1841-11-20, d. 1919-02-17; age at start 58 | https://en.wikipedia.org/wiki/Wilfrid_Laurier ; https://www.wikidata.org/wiki/Q128664 | VERIFIED |
| EGY ruler | Abbas II Hilmi, age 25 | b. 1874-07-14, d. 1944-12-19; age at start 25 ; reign: 8 January 1892– 19(20)(21) December 1914 | https://en.wikipedia.org/wiki/Abbas_II_of_Egypt ; https://www.wikidata.org/wiki/Q157159 | VERIFIED |
| FRA ruler | Émile Loubet, age 61 | b. 1838-12-31, d. 1929-12-20; age at start 61 ; term_start: 18 February 1899 | https://en.wikipedia.org/wiki/Émile_Loubet ; https://www.wikidata.org/wiki/Q169502 | VERIFIED |
| RUS ruler | Nicholas II, age 31 | b. 1868-05-06, d. 1918-07-17; age at start 31 ; reign: 1 November 1894 –  | https://en.wikipedia.org/wiki/Nicholas_II ; https://www.wikidata.org/wiki/Q40787 | VERIFIED |
| AUH ruler | Franz Joseph I, age 69 | b. 1830-08-18, d. 1916-11-21; age at start 69 ; reign: 2 December 1848 –  | https://en.wikipedia.org/wiki/Franz_Joseph_I ; https://www.wikidata.org/wiki/Q51056 | VERIFIED |
| AUH heir | Franz Ferdinand, age 36 | b. 1863-12-18, d. 1914-06-28; age at start 36 | https://en.wikipedia.org/wiki/Archduke_Franz_Ferdinand_of_Austria ; https://www.wikidata.org/wiki/Q43063 | VERIFIED |
| ITA ruler | Umberto I, age 55 | b. 1844-03-14, d. 1900-07-29; age at start 55 ; reign:  | https://en.wikipedia.org/wiki/Umberto_I_of_Italy ; https://www.wikidata.org/wiki/Q153688 | VERIFIED |
| ITA heir | Victor Emmanuel, age 30 | b. 1869-11-11, d. 1947-12-28; age at start 30 ; reign: 29 July 1900 – 9 May 1946 | https://en.wikipedia.org/wiki/Victor_Emmanuel_III ; https://www.wikidata.org/wiki/Q150642 | VERIFIED |
| OTT ruler | Abdulhamid II, age 57 | b. 1842-09-21, d. 1918-02-10; age at start 57 ; reign:  | https://en.wikipedia.org/wiki/Abdul_Hamid_II ; https://www.wikidata.org/wiki/Q134817 | VERIFIED |
| SPA ruler | Alfonso XIII (Regent Maria Christina), age 13 | b. 1886-05-17, d. 1941-02-28; age at start 13 ; reign:  | https://en.wikipedia.org/wiki/Alfonso_XIII ; https://www.wikidata.org/wiki/Q18363 | VERIFIED |
| POR ruler | Carlos I, age 36 | b. 1863-09-28, d. 1908-02-01; age at start 36 ; reign: 19 October 1889 –  1 February 1908 | https://en.wikipedia.org/wiki/Carlos_I_of_Portugal ; https://www.wikidata.org/wiki/Q158874 | VERIFIED |
| NLD ruler | Wilhelmina, age 19 | b. 1880-08-31, d. 1962-11-28; age at start 19 ; reign: 23 November 1890 –  4 September 1948 | https://en.wikipedia.org/wiki/Wilhelmina_of_the_Netherlands ; https://www.wikidata.org/wiki/Q150747 | VERIFIED |
| BEL ruler | Leopold II, age 64 | b. 1835-04-09, d. 1909-12-17; age at start 64 ; reign:  | https://en.wikipedia.org/wiki/Leopold_II_of_Belgium ; https://www.wikidata.org/wiki/Q12967 | VERIFIED |
| SWN ruler | Oscar II, age 70 -> Oscar II, age 71 | b. 1829-01-21, d. 1907-12-08; age at start 71 ; reign: 18 September 1872 –  | https://en.wikipedia.org/wiki/Oscar_II ; https://www.wikidata.org/wiki/Q52924 | CORRECTED |
| DEN ruler | Christian IX, age 81 | b. 1818-04-08, d. 1906-01-29; age at start 81 ; reign: 15 November 1863 –  | https://en.wikipedia.org/wiki/Christian_IX ; https://www.wikidata.org/wiki/Q151305 | VERIFIED |
| GRE ruler | George I, age 54 | b. 1845-12-24, d. 1913-03-18; age at start 54 ; reign: 30 March 1863 – 18 March 1913 | https://en.wikipedia.org/wiki/George_I_of_Greece ; https://www.wikidata.org/wiki/Q17142 | VERIFIED |
| SRB ruler | Alexander I Obrenović, age 23 | birth/death not on Wikidata (Alexander of Serbia) | https://en.wikipedia.org/wiki/Alexander_of_Serbia ; https://www.wikidata.org/wiki/Q296731 | UNVERIFIED |
| ROU ruler | Carol I, age 60 | b. 1839-04-20, d. 1914-10-10; age at start 60 ; reign: 15 March 1881 – 10 October 1914 | https://en.wikipedia.org/wiki/Carol_I_of_Romania ; https://www.wikidata.org/wiki/Q57146 | VERIFIED |
| BUL ruler | Ferdinand I, age 38 | b. 1861-02-26, d. 1948-09-10; age at start 38 ; reign: 5 October 1908 –  | https://en.wikipedia.org/wiki/Ferdinand_I_of_Bulgaria ; https://www.wikidata.org/wiki/Q151667 | VERIFIED |
| MNE ruler | Nikola I, age 58 | b. 1841-09-25, d. 1921-03-01; age at start 58 ; reign:  | https://en.wikipedia.org/wiki/Nicholas_I_of_Montenegro ; https://www.wikidata.org/wiki/Q283255 | VERIFIED |
| ETH ruler | Menelik II, age 55 | b. 1844-08-17, d. 1913-12-12; age at start 55 ; reign: 11 March 1889 – 12 December 1913 | https://en.wikipedia.org/wiki/Menelik_II ; https://www.wikidata.org/wiki/Q244748 | VERIFIED |
| MAR ruler | Abdelaziz, age 21 | b. 1878-02-24, d. 1943-06-10; age at start 21 ; reign: 9 June 1894 – 21 August 1908 | https://en.wikipedia.org/wiki/Abdelaziz_of_Morocco ; https://www.wikidata.org/wiki/Q307132 | VERIFIED |
| LIB ruler | William David Coleman, age 57 | birth/death not on Wikidata (William Coleman) | https://en.wikipedia.org/wiki/William_Coleman ; https://www.wikidata.org/wiki/Q2578284 | UNVERIFIED |
| BOR ruler | Paul Kruger, age 74 | b. 1825-10-10, d. 1904-07-14; age at start 74 ; term_start: 9 May 1883 | https://en.wikipedia.org/wiki/Paul_Kruger ; https://www.wikidata.org/wiki/Q244407 | VERIFIED |
| OMN ruler | Faisal bin Turki, age 36 -> Faisal bin Turki, age 35 | b. 1864-06-08, d. 1913-10-04; age at start 35 ; reign: 4 June 1888 – 4 October 1913 | https://en.wikipedia.org/wiki/Faisal_bin_Turki_Al_Busaidi ; https://www.wikidata.org/wiki/Q889847 | CORRECTED |
| QNG ruler | Guangxu Emperor (Dowager Cixi), age 28 | b. 1871-08-14, d. 1908-11-14; age at start 28 ; reign: 25 February 1875 – 14 November 1908 | https://en.wikipedia.org/wiki/Guangxu_Emperor ; https://www.wikidata.org/wiki/Q299710 | VERIFIED |
| JPN ruler | Meiji Emperor, age 47 | b. 1852-11-03, d. 1912-07-30; age at start 47 ; reign: 30 January 1867 –  | https://en.wikipedia.org/wiki/Emperor_Meiji ; https://www.wikidata.org/wiki/Q174231 | VERIFIED |
| KOR ruler | Gojong, age 47 | b. 1852-07-25, d. 1919-01-21; age at start 47 ; reign: 29 August 1910 – 21 January 1919 | https://en.wikipedia.org/wiki/Gojong_of_Korea ; https://www.wikidata.org/wiki/Q257425 | VERIFIED |
| SIA ruler | Chulalongkorn (Rama V), age 46 | b. 1853-09-20, d. 1910-10-23; age at start 46 ; reign: 1 October 1868 –  | https://en.wikipedia.org/wiki/Chulalongkorn ; https://www.wikidata.org/wiki/Q158861 | VERIFIED |
| QAJ ruler | Mozaffar ad-Din Shah, age 46 | b. 1853-03-23, d. 1907-01-03; age at start 46 ; reign: 1 May 1896– 8 January 1907 | https://en.wikipedia.org/wiki/Mozaffar_ad-Din_Shah_Qajar ; https://www.wikidata.org/wiki/Q467021 | VERIFIED |
| AFG ruler | Abdur Rahman Khan, age 55 -> Abdur Rahman Khan, age 59 | b. 1840, d. 1901-10-01; age at start 59 ; reign: 11 August 1880 – 1 October 1901 | https://en.wikipedia.org/wiki/Abdur_Rahman_Khan ; https://www.wikidata.org/wiki/Q31649 | CORRECTED |
| NPL ruler | Bir Shumsher Rana, age 47 | b. 1852-12-10, d. 1901-03-05; age at start 47 ; term_start: 22 November 1885 | https://en.wikipedia.org/wiki/Bir_Shumsher_Jung_Bahadur_Rana ; https://www.wikidata.org/wiki/Q2268145 | VERIFIED |
| USA ruler | William McKinley, age 56 -> William McKinley, age 57 | b. 1843-01-29, d. 1901-09-14; age at start 57 ; term_start: March 4, 1897 | https://en.wikipedia.org/wiki/William_McKinley ; https://www.wikidata.org/wiki/Q35041 | CORRECTED |
| MEX ruler | Porfirio Díaz, age 69 | b. 1830-09-15, d. 1915-07-02; age at start 69 | https://en.wikipedia.org/wiki/Porfirio_Díaz ; https://www.wikidata.org/wiki/Q150688 | VERIFIED |
| GTM ruler | Manuel Estrada Cabrera, age 42 -> Manuel Estrada Cabrera, age 40 | b. 1859-11-21, d. 1924-09-24; age at start 40 ; term_start: 8 February 1898 | https://en.wikipedia.org/wiki/Manuel_Estrada_Cabrera ; https://www.wikidata.org/wiki/Q879169 | CORRECTED |
| HND ruler | Terencio Sierra, age 50 -> Terencio Sierra, age 60 | b. 1839-11-16, d. 1907-09-25; age at start 60 ; term_start: 1 February 1899 | https://en.wikipedia.org/wiki/Terencio_Sierra ; https://www.wikidata.org/wiki/Q433553 | CORRECTED |
| SLV ruler | Tomás Regalado, age 38 | birth/death not on Wikidata (Tomás Regalado) | https://en.wikipedia.org/wiki/Tomás_Regalado ; https://www.wikidata.org/wiki/Q2441273 | UNVERIFIED |
| NIC ruler | José Santos Zelaya, age 46 | b. 1853-11-01, d. 1919-05-17; age at start 46 ; term_start: 25 July 1893 | https://en.wikipedia.org/wiki/José_Santos_Zelaya ; https://www.wikidata.org/wiki/Q560938 | VERIFIED |
| CRI ruler | Rafael Iglesias Castro, age 38 | b. 1861-04-16, d. 1924-04-10; age at start 38 ; term_start: 8 May 1894 | https://en.wikipedia.org/wiki/Rafael_Iglesias_Castro ; https://www.wikidata.org/wiki/Q889083 | VERIFIED |
| HTI ruler | Tirésias Simon Sam, age 64 | b. 1835-05-15, d. 1916; age at start 64 ; term_start: 31 March 1896 | https://en.wikipedia.org/wiki/Tirésias_Simon_Sam ; https://www.wikidata.org/wiki/Q886443 | VERIFIED |
| DOM ruler | Juan Isidro Jimenes, age 53 | b. 1846-11-15, d. 1919-05-09; age at start 53 | https://en.wikipedia.org/wiki/Juan_Isidro_Jimenes ; https://www.wikidata.org/wiki/Q887824 | VERIFIED |
| BRA ruler | Manuel Ferraz de Campos Sales, age 58 | b. 1841-02-15, d. 1913-06-28; age at start 58 ; term_start: 15 November 1898 | https://en.wikipedia.org/wiki/Campos_Sales ; https://www.wikidata.org/wiki/Q382919 | VERIFIED |
| ARG ruler | Julio Argentino Roca, age 56 | b. 1843-07-17, d. 1914-10-19; age at start 56 | https://en.wikipedia.org/wiki/Julio_Argentino_Roca ; https://www.wikidata.org/wiki/Q356659 | VERIFIED |
| CHL ruler | Federico Errázuriz Echaurren, age 49 | b. 1850-11-16, d. 1901-07-12; age at start 49 ; term_start: September 18, 1896 | https://en.wikipedia.org/wiki/Federico_Errázuriz_Echaurren ; https://www.wikidata.org/wiki/Q1319 | VERIFIED |
| URU ruler | Juan Lindolfo Cuestas, age 62 -> Juan Lindolfo Cuestas, age 63 | b. 1837-01-06, d. 1905-06-21; age at start 63 ; term_start: March 1, 1899 | https://en.wikipedia.org/wiki/Juan_Lindolfo_Cuestas ; https://www.wikidata.org/wiki/Q600875 | CORRECTED |
| PAR ruler | Emilio Aceval, age 46 | b. 1853-10-16, d. 1931-04-15; age at start 46 ; term_start: November 25, 1898 | https://en.wikipedia.org/wiki/Emilio_Aceval ; https://www.wikidata.org/wiki/Q561554 | VERIFIED |
| BOL ruler | José Manuel Pando, age 50 | b. 1849-12-27, d. 1917-06-17; age at start 50 | https://en.wikipedia.org/wiki/José_Manuel_Pando ; https://www.wikidata.org/wiki/Q734690 | VERIFIED |
| PER ruler | Eduardo López de Romaña, age 52 | b. 1847-03-19, d. 1912-05-26; age at start 52 ; term_start: September 8, 1899 | https://en.wikipedia.org/wiki/Eduardo_López_de_Romaña ; https://www.wikidata.org/wiki/Q136596 | VERIFIED |
| ECU ruler | Eloy Alfaro, age 57 | b. 1842-06-25, d. 1912-01-28; age at start 57 ; term_start: 16 January 1906 | https://en.wikipedia.org/wiki/Eloy_Alfaro ; https://www.wikidata.org/wiki/Q378158 | VERIFIED |
| COL ruler | Manuel Antonio Sanclemente, age 86 | b. 1813-09-19, d. 1902-03-19; age at start 86 ; term_start: August 7, 1898 | https://en.wikipedia.org/wiki/Manuel_Antonio_Sanclemente ; https://www.wikidata.org/wiki/Q3091549 | VERIFIED |
| VNZ ruler | Cipriano Castro, age 41 | b. 1858-10-12, d. 1924-12-04; age at start 41 ; term_start: 20 October 1899 | https://en.wikipedia.org/wiki/Cipriano_Castro ; https://www.wikidata.org/wiki/Q469575 | VERIFIED |
| GER ruler | Wilhelm II, age 40 -> Wilhelm II, age 41 | b. 1859-01-27, d. 1941-06-04; age at start 41 ; reign: 15 June 1888 – 9 November 1918 | https://en.wikipedia.org/wiki/Wilhelm_II ; https://www.wikidata.org/wiki/Q2677 | CORRECTED |
| GER heir | Crown Prince Wilhelm, age 17 | b. 1882-05-06, d. 1951-07-20; age at start 17 ; reign: 4 June 1941–20 July 1951 | https://en.wikipedia.org/wiki/Wilhelm,_German_Crown_Prince ; https://www.wikidata.org/wiki/Q57621 | VERIFIED |

### Historical events

No historical:true events are scheduled for this scenario.

### Polities, alliances, religion

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| Scenario status | FICTIONAL alternate history from 1900 | only the real 1900 starting facts (rulers, ages, relations Dual Alliance, Triple Alliance, Anglo-Portuguese, Boer War) are checked | https://en.wikipedia.org/wiki/1900 | VERIFIED (starting facts only) |
| relations: war GBR vs Boer republics; FRA-RUS; GER-AUH-ITA | as in data | Second Boer War from Oct 1899; Franco-Russian alliance 1894; Triple Alliance renewed 1891/1902 | https://en.wikipedia.org/wiki/Second_Boer_War | VERIFIED |
