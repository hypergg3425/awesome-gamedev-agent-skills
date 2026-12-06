# Scenario: The July Crisis, 1914 (`july_crisis_1914`)

Workstream I. Start July 1914 (turn = 3 months, so the crisis events of July to September all fall on the first turn), turn limit 120, era 4, default player GBR. 71 polities cover all 410 regions (no filler).

## Sources (general knowledge; not re-verified online)
* Christopher Clark, *The Sleepwalkers* (2012); Albertini, *The Origins of the War of 1914*; Fischer, *Griff nach der Weltmacht*; Nish, *Alliance in Decline*; Jackson, *Home Rule: An Irish History*; Brown and Seaton, *Christmas Truce*. Rulers and ages: standard rulers lists (Wikipedia, CC BY-SA). Uncertain entries (Dominican, Argentine and Newfoundland leaders, Persian regent situation) are marked approximate.
* Geometry is the modern 410-region layer: regions go to the realm holding most of them (Congress Poland, Galicia, Alsace-Lorraine, Ottoman vilayets approximate). Region names for the date are in `province_names` (183 entries, EN+TR).

## Structure
* Great powers: GBR, FRA, GER, AUH, RUS, ITA, OTT, JPN, USA. Triple Alliance (GER-AUH alliance, ITA defensive), Franco-Russian alliance, Anglo-Japanese alliance, Anglo-Portuguese alliance, entente links (defensive/opinions), guarantees of Belgium (GBR, FRA, GER), Norway, Luxembourg, Serbia (RUS informal).
* Colonies are folded into the metropolitan power except British India, the dominions (CAN, AUS, NZL, ZAF, Newfoundland), Egypt, Bhutan and Sarawak (British vassals), Morocco and Tunis (French vassals), Finland and Mongolia (Russian vassals), Hejaz (Ottoman vassal). Other polities: Nejd, Yemen, Persia, Afghanistan, Nepal, Tibet, China (single republic, warlordism not modelled), Siam, Ethiopia, Liberia, Senussi (at war with Italy), Mexico split into Huerta government and Constitutionalists (war), Balkan states, Albania.
* Mobilisation plans appear as objectives (Schlieffen Plan, Plan XVII, Russian Plan 19, Austria-Hungary against Serbia, Greater Serbia, the Straits, Irredenta).
* Events: 12 historical (Hoyos mission and the "blank cheque", ultimatum, Serbian reply, Russian mobilisation, German ultimatums, Belgian neutrality, Italian neutrality, Ottoman-German treaty, Buckingham Palace Conference, Marne, Japanese ultimatum, Christmas truce), each with a cited source; 4 random events labelled random. All carry game consequences, not scripted history.
* Treasuries, armies, abilities are gameplay estimates (computed by the loader from population and tech).


## Historical verification log (workstream L2, accessed 2026-12-05)

Method: `tools/verify_history2.py persons|events` (Wikidata birth/death dates, Wikipedia reign text and article introductions; Wikidata/Wikipedia CC0 / CC BY-SA 4.0). Ages are computed for the scenario start month; where a source gives only a birth year the age is +-1. Status: VERIFIED = matches source, CORRECTED = game data changed, UNVERIFIED = not confirmed. Data keys `verified`/`verified_on` are set on checked rulers and events; events also carry `reference_url`.

Coverage: persons {'CORRECTED': 33, 'VERIFIED': 48, 'UNVERIFIED': 5}; events {'VERIFIED': 11, 'CORRECTED': 1}; other items {'VERIFIED': 1, 'UNVERIFIED': 4}.

### Rulers and heirs

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| GBR ruler | George V (PM Asquith), age 48 -> George V (PM Asquith), age 49 | b. 1865-06-03, d. 1936-01-20; age at start 49 ; reign: 6 May 1910 –  | https://en.wikipedia.org/wiki/George_V ; https://www.wikidata.org/wiki/Q269412 | CORRECTED |
| GBR heir | Edward, Prince of Wales, age 20 | b. 1894-06-23, d. 1972-05-28; age at start 20 ; reign:  | https://en.wikipedia.org/wiki/Edward_VIII ; https://www.wikidata.org/wiki/Q590227 | VERIFIED |
| FRA ruler | President Raymond Poincaré, age 54 -> President Raymond Poincaré, age 53 | b. 1860-08-20, d. 1934-10-15; age at start 53 | https://en.wikipedia.org/wiki/Raymond_Poincaré ; https://www.wikidata.org/wiki/Q191974 | CORRECTED |
| RUS ruler | Nicholas II, age 46 | b. 1868-05-06, d. 1918-07-17; age at start 46 ; reign: 1 November 1894 –  | https://en.wikipedia.org/wiki/Nicholas_II ; https://www.wikidata.org/wiki/Q40787 | VERIFIED |
| RUS heir | Tsarevich Alexei, age 9 | b. 1904-08-12, d. 1918-07-17; age at start 9 | https://en.wikipedia.org/wiki/Alexei_Nikolaevich,_Tsarevich_of_Russia ; https://www.wikidata.org/wiki/Q154045 | VERIFIED |
| ITA ruler | Victor Emmanuel III (PM Salandra), age 44 | b. 1869-11-11, d. 1947-12-28; age at start 44 ; reign: 29 July 1900 – 9 May 1946 | https://en.wikipedia.org/wiki/Victor_Emmanuel_III ; https://www.wikidata.org/wiki/Q150642 | VERIFIED |
| ITA heir | Prince Umberto, age 10 -> Prince Umberto, age 9 | b. 1904-09-15, d. 1983-03-18; age at start 9 ; reign: 9 May 1946 – 12 June 1946 | https://en.wikipedia.org/wiki/Umberto_II_of_Italy ; https://www.wikidata.org/wiki/Q187149 | CORRECTED |
| OTT ruler | Mehmed V (CUP triumvirate Enver, Talat, Djemal), age 69 | b. 1844-11-02, d. 1918-07-03; age at start 69 ; reign: 27 April 1909 – 3 July 1918 | https://en.wikipedia.org/wiki/Mehmed_V ; https://www.wikidata.org/wiki/Q151494 | VERIFIED |
| OTT heir | Yusuf Izzeddin, age 56 | birth/death not on Wikidata (Yusuf Izzeddin) | https://en.wikipedia.org/wiki/Yusuf_Izzeddin | UNVERIFIED |
| QAJ ruler | Ahmad Shah Qajar, age 16 | b. 1898-01-21, d. 1930-02-21; age at start 16 ; reign: 16 July 1909 – 15 December 1925 | https://en.wikipedia.org/wiki/Ahmad_Shah_Qajar ; https://www.wikidata.org/wiki/Q317799 | VERIFIED |
| AFG ruler | Habibullah Khan, age 42 | b. 1872-06-03, d. 1919-02-20; age at start 42 ; reign: 1 October 1901 – 20 February 1919 | https://en.wikipedia.org/wiki/Habibullah_Khan ; https://www.wikidata.org/wiki/Q334869 | VERIFIED |
| NPL ruler | PM Chandra Shumsher Rana, age 49 -> PM Chandra Shumsher Rana, age 51 | b. 1863-07-08, d. 1929-11-26; age at start 51 ; reign: 27 June 1901 – 26 November 1929 | https://en.wikipedia.org/wiki/Chandra_Shumsher_Jung_Bahadur_Rana ; https://www.wikidata.org/wiki/Q1061786 | CORRECTED |
| BTN ruler | Ugyen Wangchuck, age 52 | b. 1862-06-11, d. 1926-08-21; age at start 52 ; reign: 17 December 1907 – 26 August 1926 | https://en.wikipedia.org/wiki/Ugyen_Wangchuck ; https://www.wikidata.org/wiki/Q333866 | VERIFIED |
| MNG ruler | Bogd Khan, age 45 -> Bogd Khan, age 44 | b. 1869-10-13, d. 1924-04-17; age at start 44 ; reign: 29 December 1911 – 20 May 1924 | https://en.wikipedia.org/wiki/Bogd_Khan ; https://www.wikidata.org/wiki/Q353547 | CORRECTED |
| CHN ruler | President Yuan Shikai, age 54 | b. 1859-09-16, d. 1916-06-06; age at start 54 ; term_start: 12 December 1915 | https://en.wikipedia.org/wiki/Yuan_Shikai ; https://www.wikidata.org/wiki/Q210329 | VERIFIED |
| JPN ruler | Emperor Taishō (PM Ōkuma), age 34 | b. 1879-08-31, d. 1926-12-25; age at start 34 ; reign: 29 July 1912 –  | https://en.wikipedia.org/wiki/Emperor_Taishō ; https://www.wikidata.org/wiki/Q157052 | VERIFIED |
| JPN heir | Hirohito, Crown Prince, age 13 | b. 1901-04-29, d. 1989-01-07; age at start 13 ; reign: 25 December 1926 –  | https://en.wikipedia.org/wiki/Hirohito ; https://www.wikidata.org/wiki/Q34479 | VERIFIED |
| SIA ruler | Vajiravudh (Rama VI), age 33 | b. 1881-01-01, d. 1925-11-25; age at start 33 ; reign: 23 October 1910 –  | https://en.wikipedia.org/wiki/Vajiravudh ; https://www.wikidata.org/wiki/Q161389 | VERIFIED |
| IND ruler | Viceroy Lord Hardinge, age 54 -> Viceroy Lord Hardinge, age 56 | b. 1858-06-20, d. 1944-08-02; age at start 56 | https://en.wikipedia.org/wiki/Charles_Hardinge,_1st_Baron_Hardinge_of_Penshurst ; https://www.wikidata.org/wiki/Q335903 | CORRECTED |
| CAN ruler | PM Robert Borden, age 59 -> PM Robert Borden, age 60 | b. 1854-06-26, d. 1937-06-10; age at start 60 | https://en.wikipedia.org/wiki/Robert_Borden ; https://www.wikidata.org/wiki/Q128655 | CORRECTED |
| ESP ruler | Alfonso XIII (PM Dato), age 28 | b. 1886-05-17, d. 1941-02-28; age at start 28 ; reign:  | https://en.wikipedia.org/wiki/Alfonso_XIII ; https://www.wikidata.org/wiki/Q18363 | VERIFIED |
| ESP heir | Alfonso, Prince of Asturias, age 7 | birth/death not on Wikidata (Alfonso, Prince of Asturias) | https://en.wikipedia.org/wiki/Alfonso,_Prince_of_Asturias ; https://www.wikidata.org/wiki/Q4721988 | UNVERIFIED |
| POR ruler | President Manuel de Arriaga, age 74 | b. 1840-06-08, d. 1917-03-05; age at start 74 ; term_start:  | https://en.wikipedia.org/wiki/Manuel_de_Arriaga ; https://www.wikidata.org/wiki/Q286764 | VERIFIED |
| BEL ruler | Albert I (PM de Broqueville), age 39 | b. 1875-04-08, d. 1934-02-17; age at start 39 ; reign: 23 December 1909 – 17 February 1934 | https://en.wikipedia.org/wiki/Albert_I_of_Belgium ; https://www.wikidata.org/wiki/Q55008046 | VERIFIED |
| BEL heir | Leopold, Duke of Brabant, age 13 -> Leopold, Duke of Brabant, age 12 | b. 1901-11-03, d. 1983-09-25; age at start 12 ; reign: 23 February 1934 –  | https://en.wikipedia.org/wiki/Leopold_III_of_Belgium ; https://www.wikidata.org/wiki/Q12973 | CORRECTED |
| NLD ruler | Wilhelmina (PM Cort van der Linden), age 34 -> Wilhelmina (PM Cort van der Linden), age 33 | b. 1880-08-31, d. 1962-11-28; age at start 33 ; reign: 23 November 1890 –  4 September 1948 | https://en.wikipedia.org/wiki/Wilhelmina_of_the_Netherlands ; https://www.wikidata.org/wiki/Q150747 | CORRECTED |
| DNK ruler | Christian X (PM Zahle), age 44 -> Christian X (PM Zahle), age 43 | b. 1870-09-26, d. 1947-04-20; age at start 43 ; reign: 14 May 1912–  | https://en.wikipedia.org/wiki/Christian_X ; https://www.wikidata.org/wiki/Q156617 | CORRECTED |
| DNK heir | Frederik, Prince, age 15 | b. 1899-03-11, d. 1972-01-14; age at start 15 ; reign:  | https://en.wikipedia.org/wiki/Frederik_IX ; https://www.wikidata.org/wiki/Q151312 | VERIFIED |
| NOR ruler | Haakon VII (PM Knudsen), age 41 | b. 1872-08-03, d. 1957-09-21; age at start 41 ; reign: 18 November 1905 −  | https://en.wikipedia.org/wiki/Haakon_VII ; https://www.wikidata.org/wiki/Q154927 | VERIFIED |
| NOR heir | Olav, Crown Prince, age 11 | b. 1903-07-02, d. 1991-01-17; age at start 11 ; reign: 21 September 1957 –  | https://en.wikipedia.org/wiki/Olav_V ; https://www.wikidata.org/wiki/Q154912 | VERIFIED |
| SWE ruler | Gustaf V (PM Hammarskjöld), age 55 -> Gustaf V (PM Hammarskjöld), age 56 | b. 1858-06-16, d. 1950-10-29; age at start 56 ; reign: 8 December 1907 –  | https://en.wikipedia.org/wiki/Gustaf_V ; https://www.wikidata.org/wiki/Q52890 | CORRECTED |
| SWE heir | Gustaf Adolf, Crown Prince, age 31 | b. 1882-11-11, d. 1973-09-15; age at start 31 ; reign: 29 October 1950 – 15 September 1973 | https://en.wikipedia.org/wiki/Gustaf_VI_Adolf ; https://www.wikidata.org/wiki/Q52878 | VERIFIED |
| GRE ruler | Constantine I (PM Venizelos), age 46 -> Constantine I (PM Venizelos), age 45 | b. 1868-08-02, d. 1923-01-11; age at start 45 ; reign: 18 March 1913 –  | https://en.wikipedia.org/wiki/Constantine_I_of_Greece ; https://www.wikidata.org/wiki/Q152099 | CORRECTED |
| GRE heir | George, Crown Prince, age 24 | b. 1890-07-19, d. 1947-04-01; age at start 24 ; reign: 27 September 1922 –  | https://en.wikipedia.org/wiki/George_II_of_Greece ; https://www.wikidata.org/wiki/Q152935 | VERIFIED |
| MNE ruler | Nikola I, age 72 | b. 1841-09-25, d. 1921-03-01; age at start 72 ; reign:  | https://en.wikipedia.org/wiki/Nicholas_I_of_Montenegro ; https://www.wikidata.org/wiki/Q283255 | VERIFIED |
| MNE heir | Danilo, Crown Prince, age 43 | b. 1871-06-29, d. 1939-09-24; age at start 43 | https://en.wikipedia.org/wiki/Danilo,_Crown_Prince_of_Montenegro ; https://www.wikidata.org/wiki/Q721995 | VERIFIED |
| ROU ruler | Carol I (PM Brătianu), age 75 | b. 1839-04-20, d. 1914-10-10; age at start 75 ; reign: 15 March 1881 – 10 October 1914 | https://en.wikipedia.org/wiki/Carol_I_of_Romania ; https://www.wikidata.org/wiki/Q57146 | VERIFIED |
| ROU heir | Ferdinand, Crown Prince, age 49 -> Ferdinand, Crown Prince, age 48 | b. 1865-08-24, d. 1927-07-20; age at start 48 ; reign: 10 October 1914 – 20 July 1927 | https://en.wikipedia.org/wiki/Ferdinand_I_of_Romania ; https://www.wikidata.org/wiki/Q57165 | CORRECTED |
| USA ruler | President Woodrow Wilson, age 57 | b. 1856-12-28, d. 1924-02-03; age at start 57 ; term_start: March 4, 1913 | https://en.wikipedia.org/wiki/Woodrow_Wilson ; https://www.wikidata.org/wiki/Q34296 | VERIFIED |
| MEX ruler | President Victoriano Huerta, age 63 | b. 1850-12-22, d. 1916-01-13; age at start 63 ; term_start: 19 February 1913 | https://en.wikipedia.org/wiki/Victoriano_Huerta ; https://www.wikidata.org/wiki/Q299168 | VERIFIED |
| GTM ruler | Manuel Estrada Cabrera, age 57 -> Manuel Estrada Cabrera, age 54 | b. 1859-11-21, d. 1924-09-24; age at start 54 ; term_start: 8 February 1898 | https://en.wikipedia.org/wiki/Manuel_Estrada_Cabrera ; https://www.wikidata.org/wiki/Q879169 | CORRECTED |
| HND ruler | Francisco Bertrand, age 48 -> Francisco Bertrand, age 47 | b. 1866-10-09, d. 1926-07-15; age at start 47 | https://en.wikipedia.org/wiki/Francisco_Bertrand ; https://www.wikidata.org/wiki/Q433525 | CORRECTED |
| SLV ruler | Carlos Meléndez, age 53 | birth/death not on Wikidata (Carlos Meléndez) | https://en.wikipedia.org/wiki/Carlos_Meléndez ; https://www.wikidata.org/wiki/Q5042362 | UNVERIFIED |
| NIC ruler | Adolfo Díaz (US-backed), age 40 -> Adolfo Díaz (US-backed), age 39 | b. 1875-07-15, d. 1964-01-29; age at start 39 ; term_start: 14 November 1926 | https://en.wikipedia.org/wiki/Adolfo_Díaz ; https://www.wikidata.org/wiki/Q142505 | CORRECTED |
| CRI ruler | Alfredo González Flores, age 37 | b. 1877-06-15, d. 1962-12-28; age at start 37 ; term_start: 8 May 1914 | https://en.wikipedia.org/wiki/Alfredo_González_Flores ; https://www.wikidata.org/wiki/Q580355 | VERIFIED |
| PAN ruler | Belisario Porras, age 58 -> Belisario Porras, age 57 | b. 1856-11-27, d. 1942-08-28; age at start 57 | https://en.wikipedia.org/wiki/Belisario_Porras ; https://www.wikidata.org/wiki/Q322239 | CORRECTED |
| CUB ruler | President Mario García Menocal, age 48 -> President Mario García Menocal, age 47 | b. 1866-12-17, d. 1941-09-07; age at start 47 ; term_start: 20 May 1913 | https://en.wikipedia.org/wiki/Mario_García_Menocal ; https://www.wikidata.org/wiki/Q878826 | CORRECTED |
| HTI ruler | President Oreste Zamor, age 53 | b. 1861, d. 1915-07-27; age at start 53 ; term_start: February 8, 1914 | https://en.wikipedia.org/wiki/Oreste_Zamor ; https://www.wikidata.org/wiki/Q887391 | VERIFIED |
| DOM ruler | President José Bordas Valdez (approximate), age 40 -> President José Bordas Valdez (approximate), age 39 | b. 1874-08-06, d. 1968-07-12; age at start 39 ; term_start: April 14, 1913 | https://en.wikipedia.org/wiki/José_Bordas_Valdez ; https://www.wikidata.org/wiki/Q6291727 | CORRECTED |
| COL ruler | President Carlos E. Restrepo, age 47 -> President Carlos E. Restrepo, age 46 | b. 1867-09-12, d. 1937-07-06; age at start 46 ; term_start: August 7, 1910 | https://en.wikipedia.org/wiki/Carlos_Eugenio_Restrepo ; https://www.wikidata.org/wiki/Q2939346 | CORRECTED |
| VEN ruler | Juan Vicente Gómez, age 57 | b. 1857-07-24, d. 1935-12-17; age at start 57 ; term_start:  | https://en.wikipedia.org/wiki/Juan_Vicente_Gómez ; https://www.wikidata.org/wiki/Q317990 | VERIFIED |
| ECU ruler | President Leónidas Plaza, age 49 | b. 1865-04-19, d. 1932-11-17; age at start 49 ; term_start: 1 September 1912 | https://en.wikipedia.org/wiki/Leónidas_Plaza ; https://www.wikidata.org/wiki/Q936939 | VERIFIED |
| PER ruler | Provisional President Óscar Benavides, age 38 | b. 1876-03-15, d. 1945-07-02; age at start 38 ; term_start: April 30, 1933 | https://en.wikipedia.org/wiki/Óscar_R._Benavides ; https://www.wikidata.org/wiki/Q129005 | VERIFIED |
| BRA ruler | President Hermes da Fonseca, age 59 | b. 1855-05-12, d. 1923-09-09; age at start 59 ; term_start: 15 November 1910 | https://en.wikipedia.org/wiki/Hermes_da_Fonseca ; https://www.wikidata.org/wiki/Q312874 | VERIFIED |
| BOL ruler | President Ismael Montes, age 53 -> President Ismael Montes, age 52 | b. 1861-10-05, d. 1933-10-16; age at start 52 ; term_start: 14 August 1913 | https://en.wikipedia.org/wiki/Ismael_Montes ; https://www.wikidata.org/wiki/Q3138065 | CORRECTED |
| PRY ruler | President Eduardo Schaerer, age 41 -> President Eduardo Schaerer, age 40 | b. 1873-12-02, d. 1941-11-12; age at start 40 ; term_start: 15 August 1912 | https://en.wikipedia.org/wiki/Eduardo_Schaerer ; https://www.wikidata.org/wiki/Q861003 | CORRECTED |
| URY ruler | President José Batlle y Ordóñez, age 57 -> President José Batlle y Ordóñez, age 58 | b. 1856-05-21, d. 1929-10-20; age at start 58 | https://en.wikipedia.org/wiki/José_Batlle_y_Ordóñez ; https://www.wikidata.org/wiki/Q15145 | CORRECTED |
| ARG ruler | President Roque Sáenz Peña (ill; approximate), age 63 | b. 1851-03-19, d. 1914-08-09; age at start 63 ; term_start: 12 October 1910 | https://en.wikipedia.org/wiki/Roque_Sáenz_Peña ; https://www.wikidata.org/wiki/Q383015 | VERIFIED |
| CHL ruler | President Ramón Barros Luco, age 78 -> President Ramón Barros Luco, age 79 | b. 1835-06-09, d. 1919-09-20; age at start 79 ; term_start: December 23, 1910 | https://en.wikipedia.org/wiki/Ramón_Barros_Luco ; https://www.wikidata.org/wiki/Q1294 | CORRECTED |
| ETH ruler | Lij Iyasu (Menelik II died Dec 1913), age 18 -> Lij Iyasu (Menelik II died Dec 1913), age 19 | b. 1895-02-04, d. 1935-11-25; age at start 19 ; reign: 12 December 1913 – 27 September 1916 | https://en.wikipedia.org/wiki/Lij_Iyasu ; https://www.wikidata.org/wiki/Q379889 | CORRECTED |
| LBR ruler | President Daniel E. Howard, age 53 -> President Daniel E. Howard, age 52 | b. 1861-08-04, d. 1935-07-09; age at start 52 ; term_start: 1 January 1912 | https://en.wikipedia.org/wiki/Daniel_Edward_Howard ; https://www.wikidata.org/wiki/Q683749 | CORRECTED |
| GER ruler | Wilhelm II (Chancellor Bethmann Hollweg), age 55 | b. 1859-01-27, d. 1941-06-04; age at start 55 ; reign: 15 June 1888 – 9 November 1918 | https://en.wikipedia.org/wiki/Wilhelm_II ; https://www.wikidata.org/wiki/Q2677 | VERIFIED |
| GER heir | Crown Prince Wilhelm, age 32 | b. 1882-05-06, d. 1951-07-20; age at start 32 ; reign: 4 June 1941–20 July 1951 | https://en.wikipedia.org/wiki/Wilhelm,_German_Crown_Prince ; https://www.wikidata.org/wiki/Q57621 | VERIFIED |
| AUH ruler | Franz Joseph I, age 83 | b. 1830-08-18, d. 1916-11-21; age at start 83 ; reign: 2 December 1848 –  | https://en.wikipedia.org/wiki/Franz_Joseph_I ; https://www.wikidata.org/wiki/Q51056 | VERIFIED |
| AUH heir | Archduke Karl, age 26 | b. 1887-08-17, d. 1922-04-01; age at start 26 ; reign: 21 November 1916 –  | https://en.wikipedia.org/wiki/Charles_I_of_Austria ; https://www.wikidata.org/wiki/Q51068 | VERIFIED |
| SNS ruler | Ahmed al-Sharif as-Senussi, age 41 -> Ahmed al-Sharif as-Senussi, age 40 | b. 1873-12-18, d. 1933-03-10; age at start 40 ; term_start: 1902 | https://en.wikipedia.org/wiki/Ahmed_Sharif_as-Senussi ; https://www.wikidata.org/wiki/Q400923 | CORRECTED |
| HEJ ruler | Sharif Hussein bin Ali, age 59 -> Sharif Hussein bin Ali, age 61 | b. 1853, d. 1931-06-04; age at start 61 ; reign: 10 June 1916 | https://en.wikipedia.org/wiki/Hussein,_King_of_Hejaz ; https://www.wikidata.org/wiki/Q128906 | CORRECTED |
| NEJ ruler | Abdulaziz Ibn Saud, age 34 -> Abdulaziz Ibn Saud, age 38 | b. 1876-01-15, d. 1953-11-09; age at start 38 ; reign: 23 September 1932 –  | https://en.wikipedia.org/wiki/Ibn_Saud ; https://www.wikidata.org/wiki/Q151509 | CORRECTED |
| YEM ruler | Imam Yahya Muhammad Hamid ed-Din, age 45 | b. 1869-06-18, d. 1948-02-17; age at start 45 | https://en.wikipedia.org/wiki/Yahya_Muhammad_Hamid_ed-Din ; https://www.wikidata.org/wiki/Q163945 | VERIFIED |
| OMN ruler | Sultan Faisal bin Turki, age 44 -> Sultan Taimur bin Faisal, age 28 | Faisal bin Turki died 4 Oct 1913 (Wikidata); Taimur bin Faisal sultan 5 Oct 1913 - 1932, b. 1886 (year only, age 27-28) | https://en.wikipedia.org/wiki/Taimur_bin_Feisal | CORRECTED |
| EGY ruler | Khedive Abbas II Hilmi (absent; consul-general Kitchener), age 40 | b. 1874-07-14, d. 1944-12-19; age at start 40 ; reign: 8 January 1892– 19(20)(21) December 1914 | https://en.wikipedia.org/wiki/Abbas_II_of_Egypt ; https://www.wikidata.org/wiki/Q157159 | VERIFIED |
| TIB ruler | 13th Dalai Lama, age 38 | b. 1876-02-12, d. 1933-12-17; age at start 38 | https://en.wikipedia.org/wiki/13th_Dalai_Lama ; https://www.wikidata.org/wiki/Q25238 | VERIFIED |
| SRW ruler | Rajah Charles Brooke, age 85 | birth/death not on Wikidata (Charles Brooke, 2nd Rajah of Sarawak) | https://en.wikipedia.org/wiki/Charles_Brooke,_2nd_Rajah_of_Sarawak | UNVERIFIED |
| NFL ruler | PM Edward Morris (Sir Richard Squires from Dec 1919; approx) -> PM Edward Morris | b. 1859-05-08, d. 1935-10-24; age at start 55 ; term_start: 2 March 1909; removed the irrelevant 1919 Squires remark | https://en.wikipedia.org/wiki/Edward_Morris,_1st_Baron_Morris ; https://www.wikidata.org/wiki/Q5344519 | VERIFIED |
| AUS ruler | PM Joseph Cook, age 55 -> PM Joseph Cook, age 53 | b. 1860-12-07, d. 1947-07-30; age at start 53 ; term_start: 24 June 1913 | https://en.wikipedia.org/wiki/Joseph_Cook ; https://www.wikidata.org/wiki/Q356230 | CORRECTED |
| NZL ruler | PM William Massey, age 58 | b. 1856-03-26, d. 1925-05-10; age at start 58 ; term_start: 10 July 1912 | https://en.wikipedia.org/wiki/William_Massey ; https://www.wikidata.org/wiki/Q923806 | VERIFIED |
| ZAF ruler | PM Louis Botha, age 52 -> PM Louis Botha, age 51 | b. 1862-09-27, d. 1919-08-27; age at start 51 ; term_start: 31 May 1910 | https://en.wikipedia.org/wiki/Louis_Botha ; https://www.wikidata.org/wiki/Q159397 | CORRECTED |
| MAR ruler | Sultan Yusef, age 32 | b. 1882-01-01, d. 1927-11-17; age at start 32 ; reign: 30 March 1912 – 17 November 1927 | https://en.wikipedia.org/wiki/Yusef_of_Morocco ; https://www.wikidata.org/wiki/Q276937 | VERIFIED |
| TUN ruler | Bey Naceur, age 59 | birth/death not on Wikidata (Muhammad V al-Nasir) | https://en.wikipedia.org/wiki/Muhammad_V_al-Nasir | UNVERIFIED |
| LUX ruler | Grand Duchess Marie-Adélaïde, age 20 | b. 1894-06-14, d. 1924-01-24; age at start 20 ; reign: 25 February 1912 –  14 January 1919 | https://en.wikipedia.org/wiki/Marie-Adélaïde,_Grand_Duchess_of_Luxembourg ; https://www.wikidata.org/wiki/Q159075 | VERIFIED |
| SRB ruler | Peter I (Regent Alexander; PM Pašić), age 69 -> Peter I (Regent Alexander; PM Pašić), age 70 | b. 1844-06-29, d. 1921-08-16; age at start 70 ; reign: 1 December 1918–  | https://en.wikipedia.org/wiki/Peter_I_of_Serbia ; https://www.wikidata.org/wiki/Q211827 | CORRECTED |
| SRB heir | Alexander, Crown Prince Regent, age 25 | b. 1888-12-16, d. 1934-10-09; age at start 25 ; reign: 16 August 1921 – 9 October 1934 | https://en.wikipedia.org/wiki/Alexander_I_of_Yugoslavia ; https://www.wikidata.org/wiki/Q207384 | VERIFIED |
| ALB ruler | Prince Wilhelm of Wied, age 38 | b. 1876-03-26, d. 1945-04-18; age at start 38 ; reign:  | https://en.wikipedia.org/wiki/Wilhelm,_Prince_of_Albania ; https://www.wikidata.org/wiki/Q57594 | VERIFIED |
| BUL ruler | Tsar Ferdinand I (PM Radoslavov), age 53 | b. 1861-02-26, d. 1948-09-10; age at start 53 ; reign: 5 October 1908 –  | https://en.wikipedia.org/wiki/Ferdinand_I_of_Bulgaria ; https://www.wikidata.org/wiki/Q151667 | VERIFIED |
| BUL heir | Boris, Crown Prince, age 20 | b. 1894-01-30, d. 1943-08-28; age at start 20 ; reign: 3 October 1918 | https://en.wikipedia.org/wiki/Boris_III_of_Bulgaria ; https://www.wikidata.org/wiki/Q159585 | VERIFIED |
| CON ruler | Venustiano Carranza, age 54 | b. 1859-12-29, d. 1920-05-21; age at start 54 ; term_start: 13 August 1914 | https://en.wikipedia.org/wiki/Venustiano_Carranza ; https://www.wikidata.org/wiki/Q313122 | VERIFIED |

### Historical events

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| jc_blank_cheque | Clark, The Sleepwalkers (2012); Hoyos mission, 5-6 July 1914 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/July_Crisis | VERIFIED |
| jc_ultimatum | Clark, The Sleepwalkers (2012); Austro-Hungarian ultimatum, 23 July 1914 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/July_Crisis | VERIFIED |
| jc_serbian_reply | Clark, The Sleepwalkers (2012); Serbian reply, 25 July 1914 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/July_Crisis | VERIFIED |
| jc_russian_mobilisation | Clark, The Sleepwalkers (2012); Russian general mobilisation, 30-31 July 1914 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/July_Crisis | VERIFIED |
| jc_german_ultimatums | Clark, The Sleepwalkers (2012); German ultimatums, 31 July-3 August 1914 | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/July_Crisis | VERIFIED |
| jc_belgium | Treaty of London 1839; British ultimatum, 4 August 1914 (Clark, The Sleepwalkers (2012)) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Treaty_of_London_(1839) | VERIFIED |
| jc_italy_neutral | Italian declaration of neutrality, 2-3 August 1914 (Clark, The Sleepwalkers (2012)) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Military_history_of_Italy_during_World_War_I | VERIFIED |
| jc_ottoman_alliance | Ottoman-German alliance treaty, 2 August 1914 (Clark, The Sleepwalkers (2012)) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/German–Ottoman_alliance | VERIFIED |
| jc_ulster_conference | Buckingham Palace Conference, 21-24 July 1914 (Jackson, Home Rule: An Irish History) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Buckingham_Palace_Conference | VERIFIED |
| jc_marne | First Battle of the Marne, 6-12 September 1914 (Clark, The Sleepwalkers (2012)) -> First Battle of the Marne, 5-12 September 1914 (Clark, The Sleepwalkers (2012)) | Wikipedia intro: 5 to 12 September 1914 (game had 6-12) | https://en.wikipedia.org/wiki/First_Battle_of_the_Marne | CORRECTED |
| jc_japan_ultimatum | Japanese ultimatum, 15 August 1914 (Nish, Alliance in Decline) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Siege_of_Tsingtao | VERIFIED |
| jc_christmas_truce | Christmas truce of 24-25 December 1914 (Brown and Seaton, Christmas Truce) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Christmas_truce | VERIFIED |

### Polities, alliances, religion

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| relations: GER-AUH alliance; GER/AUH-ITA Triple Alliance; ROU secret pact; FRA-RUS; GBR-JPN; GBR-POR; SRB-GRE (1913); SRB-MNE | as in data | treaties in force July 1914 | https://en.wikipedia.org/wiki/Triple_Alliance_(1882) | VERIFIED (from article text; not line-by-line) |
| relations: GBR-FRA, GBR-RUS 'defensive' | defensive | only ententes (1904, 1907), no treaty of alliance; kept as a gameplay link | https://en.wikipedia.org/wiki/Entente_Cordiale | UNVERIFIED (abstraction) |
| relations: RUS guarantee of Serbia | guarantee | informal Russian support, no treaty | https://en.wikipedia.org/wiki/July_Crisis | UNVERIFIED (abstraction) |
| Argentina | Roque Saenz Pena (ill) | Saenz Pena was incapacitated from 1913; Vice President Victorino de la Plaza acted as president (not verified) | https://en.wikipedia.org/wiki/Roque_S%C3%A1enz_Pe%C3%B1a | UNVERIFIED |
| Mexico | Huerta government | Huerta resigned 15 July 1914 (start month ambiguity) | https://en.wikipedia.org/wiki/Victoriano_Huerta | UNVERIFIED |
