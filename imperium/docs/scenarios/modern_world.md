# Scenario: Modern World 2026 (`modern_world`)

Workstream I. **A gameplay simulation, not a forecast or political statement.** Start: January 2026, turn limit 200 (3-month turns), era 5, default player USA.

## Data and sources
* Geometry: the modern 410-region layer (auto-upgraded to the extended map through `data/map600/parents.json`). Every region has a named owner (177 polities, no filler natives). Region names for 2026 (`province_names`, EN+TR) are the layer name plus the two largest Natural Earth admin-1 units inside the region (checked against `/tmp/claude-0/ne` Natural Earth admin-1, public domain); TR keeps the local spelling of the admin units.
* Leaders, governments, alliances, ongoing conflicts: general knowledge up to about early 2026, **not re-verified online**. Entries with an uncertain or changing leader are marked `approximate` (interim, caretaker, post-coup, post-election cases). Ruler ages are birth-year based (+-1). Ruler skills are deterministic pseudo-random gameplay estimates (key powers are not hand-tuned).
* Population: `pop_modern_scale` 0.5 uses the modern population layer (`pop_modern_m`), then a per-country `pop_mult` calibrates start income to roughly `1.45 * GDP_bn^0.85` (GDP in USD bn, approximate 2024-25 values from general knowledge). Army size (`military` factor, a number) is calibrated to about 30% of income in upkeep, scaled low/medium/high. Treasury = 4 x target income. **All of these are gameplay estimates; the population shown is not a census.** Calibration pipeline: `tests/probe_scen.tscn` prints start income and regiments.
* Government mapping (9 types): single-party states (China, Vietnam, Laos, Cuba) = republic; North Korea, juntas = military_government; Iran, Afghanistan = theocracy; Gulf states, Brunei, Eswatini = absolute monarchy; parliamentary monarchies = constitutional monarchy.

## Era 5 handling
* `era: 5` gives start level 4 (cap 4) to advanced states, 3 to average, 2 to backward; level 5 stays to research. 23 new level-5 technologies (`data/technologies_modern.json`, `tools/gen_modern_content.py`, introduced 1950-2005) and four approximate units (`data/units_modern.json`): Mechanised Infantry, Main Battle Tank, Fighter Squadron (abstraction), Destroyer. Existing units/buildings are unchanged; no modern buildings were added. The tech sheet shows five columns. Victory tech threshold is 4.7.
* Population density table gained 1950 and 2026 columns (affects only scenarios after 1900).

## Polities not drawn separately
About 20 micro-states have no region in the layer and are folded into group entries: Malta (+ Andorra, Monaco, San Marino, Liechtenstein, Vatican), Maldives (+ Seychelles, Mauritius, Comoros), Melanesian group, Micronesian group (+ Kiribati, Nauru), Eastern Caribbean group; Hawaii is part of the USA; Bahrain, Singapore, Cape Verde, Sao Tome, Samoa, Tonga and others are not represented. Territories: Greenland (vassal of Denmark), Falklands (UK), New Caledonia (France), Puerto Rico (USA), Kosovo (separate state), Taiwan, Western Sahara (shown under Moroccan administration), Libya split into Tripoli government and eastern authority. No Palestinian polity can be drawn (no separate region); Gaza/West Bank are inside the Israeli regions, noted on the country panel.

## Relations (approximate)
NATO hub-and-spoke defensive pacts (USA, GBR, FRA, DEU plus bordering members), CSTO, GCC, Alliance of Sahel States, Russia-North Korea, China-North Korea, US bilateral treaties, Pakistan-Saudi pact, Turkey-Azerbaijan; vassals GRL, FLK, NCL, PRI; one war (Russia-Ukraine, front lines not drawn). Claims (neutral): Kashmir (India/Pakistan), Taiwan, Arunachal Pradesh (China), Kosovo (Serbia), Falklands (Argentina), Essequibo (Venezuela), Belize (Guatemala), Korea (both Koreas), Libya (both authorities), Russian claims on Ukrainian regions. South China Sea and Crimea cannot be drawn at this resolution.

## Events
12 random events (`data/events/random_modern.json`; cyber attack, pandemic, energy shock, AI boom, heatwave, migration, protests, chip shortage, election swing, sanctions, drone doctrine, climate summit). None is historical: the date lies in the future relative to any source.

## Performance
See VERSION_2_CHANGELOG notes in the workstream report: about 2.3 x the world_conquest turn time (177 countries, 135 with at most two regions). Surgical engine changes: micro-states at peace act every third turn (`AISystem.run`), espionage detection uses a per-turn watcher index.


## Historical verification log (workstream L2, accessed 2026-12-05)

As of access date 2026-12-05; office holders are checked for 2026-01-01 (scenario start) with `tools/verify_history2.py modern` (Wikidata P35 head of state, P6 head of government, P36 capital, P463 membership; Wikipedia lists). Several heads changed after January 2026 and Wikidata lags for recent changes, so UNVERIFIED rows are not necessarily wrong. Ages are birth-year based and were not re-checked. Wording on disputed territories stays neutral.

Coverage: leaders {'VERIFIED': 160, 'UNVERIFIED': 16, 'CORRECTED': 1}; capitals {'VERIFIED': 18, 'UNVERIFIED': 159} (capital names found in the region name; the region geometry is approximate); memberships/conflicts {'VERIFIED': 3, 'UNVERIFIED': 3}.

### Heads of state / government

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| GBR leader | King Charles III (PM Keir Starmer) (age 77) | Charles III, Keir Starmer (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| IRL leader | Taoiseach Micheál Martin (age 65) | Catherine Connolly, Micheál Martin (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| FRA leader | President Emmanuel Macron (age 48) | Emmanuel Macron, Sébastien Lecornu (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| DEU leader | Chancellor Friedrich Merz (age 70) | Frank-Walter Steinmeier, Friedrich Merz (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| NLD leader | King Willem-Alexander (PM, caretaker government) (age 58) | William Alexander of the Netherlands, Dick Schoof (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BEL leader | King Philippe (PM Bart De Wever) (age 65) | Philippe of Belgium, Bart De Wever (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| LUX leader | Grand Duke Guillaume V (PM Luc Frieden) (age 44) | Guillaume V, Grand Duke of Luxembourg, Émile Reuter, Charles-Mathias Simons, Emmanuel Servais, Léon Kauffman, Joseph Bech, Victor de Tornaco, Pierre Frieden, Mathias Mongenast, Gaspard-Théodore-Ignace de la Fontaine, Jean-Jacques Willmar, Hubert Loutsch, Pierre Dupong, Édouard Thilges, Pierre Prüm, Luc Frieden, Félix de Blochausen, Paul Eyschen, Victor Thorn (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CHE leader | Federal Council (President Guy Parmelin) (age 66) | Swiss Federal Council (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| AUT leader | Chancellor Christian Stocker (age 65) | Alexander Van der Bellen, Christian Stocker (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ITA leader | PM Giorgia Meloni (age 49) | Sergio Mattarella, Giorgia Meloni (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ESP leader | King Felipe VI (PM Pedro Sánchez) (age 57) | Felipe VI of Spain, Pedro Sánchez (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| PRT leader | PM Luís Montenegro (age 53) | Marcelo Rebelo de Sousa, Luís Montenegro (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MLT leader | PM Robert Abela (age 48) | Myriam Spiteri Debono, Robert Abela (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| GRC leader | PM Kyriakos Mitsotakis (age 57) | Konstantinos Tasoulas, Kyriakos Mitsotakis (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CYP leader | President Nikos Christodoulides (age 52) | Nicos Christodoulides (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ALB leader | PM Edi Rama (age 61) | Ilir Meta, Bajram Begaj, Edi Rama (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MKD leader | PM Hristijan Mickoski (age 50) | Gordana Siljanovska-Davkova, Hristijan Mickoski (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| KOS leader | Acting PM Albin Kurti (age 50) | no office holder on Wikidata for 2026-01-01 (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| SRB leader | President Aleksandar Vučić (age 55) | Đuro Macut (Wikidata P35/P6, valid 2026-01-01); age not checked; Wikidata P35 empty; President Vucic from game data not confirmed by query | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| MNE leader | President Jakov Milatović (age 39) | Jakov Milatović, Milojko Spajić (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BIH leader | Presidency of Bosnia and Herzegovina (rotating chair) (age 55) | Denis Bećirović, Željka Cvijanović, Željko Komšić, Borjana Krišto (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| HRV leader | PM Andrej Plenković (age 55) | Zoran Milanović, Andrej Plenković (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SVN leader | PM Robert Golob (age 58) | Nataša Pirc Musar, Robert Golob (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| HUN leader | PM Viktor Orbán (age 62) | Tamás Sulyok, Viktor Orbán (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SVK leader | PM Robert Fico (age 61) | Peter Pellegrini, Robert Fico (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CZE leader | PM Andrej Babiš (took office Dec 2025, approximate) (age 71) | Petr Pavel, Andrej Babiš (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| POL leader | PM Donald Tusk (President Karol Nawrocki) (age 68) | Karol Nawrocki, Donald Tusk (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| LTU leader | President Gitanas Nausėda (age 61) | Gitanas Nausėda, Inga Ruginienė (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| LVA leader | PM Evika Siliņa (age 50) | Edgars Rinkēvičs, Evika Siliņa (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| EST leader | PM Kristen Michal (age 50) | Alar Karis, Kaja Kallas, Kristen Michal (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| FIN leader | President Alexander Stubb (age 57) | Alexander Stubb, Petteri Orpo (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SWE leader | King Carl XVI Gustaf (PM Ulf Kristersson) (age 79) | Carl XVI Gustaf of Sweden, Ulf Kristersson (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| NOR leader | King Harald V (PM Jonas Gahr Støre) (age 88) | Harald V of Norway, Jonas Gahr Støre (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| DNK leader | King Frederik X (PM Mette Frederiksen) (age 57) | Frederik X of Denmark, Mette Frederiksen (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ISL leader | PM Kristrún Frostadóttir (age 37) | Halla Tómasdóttir, Kristrún Mjöll Frostadóttir (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| GRL leader | Premier Jens-Frederik Nielsen (age 34) | Frederik X of Denmark, Jens-Frederik Nielsen (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BLR leader | President Alexander Lukashenko (age 71) | Alexander Lukashenka, Alexander Turchyn (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| UKR leader | President Volodymyr Zelensky (age 48) | Volodymyr Zelenskyy, Yulia Svyrydenko (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MDA leader | President Maia Sandu (age 53) | Maia Sandu, Alexandru Munteanu (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ROU leader | President Nicușor Dan (age 56) | Nicușor Dan, Ilie Bolojan (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BGR leader | President Rumen Radev (Zhelyazkov government resigned Dec 2025; caretaker government, approximate) (age 62) | Rumen Radev, Rosen Zhelyazkov, Kiril Petkov (Wikidata P35/P6, valid 2026-01-01); age not checked; Bulgaria: Radev president until his resignation in Jan 2026, Zhelyazkov cabinet resigned Dec 2025 | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | CORRECTED |
| RUS leader | President Vladimir Putin (age 73) | Vladimir Putin, Mikhail Mishustin (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| GEO leader | PM Irakli Kobakhidze (age 47) | Mikheil Kavelashvili, Irakli Kobakhidze (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ARM leader | PM Nikol Pashinyan (age 50) | Vahagn Khachatryan, Nikol Pashinyan (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| AZE leader | President Ilham Aliyev (age 64) | Ilham Aliyev, Ali Asadov (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| TUR leader | President Recep Tayyip Erdoğan (age 71) | Recep Tayyip Erdoğan, Bülent Ulusu, Süleyman Demirel, Yıldırım Akbulut, Erdal İnönü, Turgut Özal (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| KAZ leader | President Kassym-Jomart Tokayev (age 72) | Kassym-Jomart Tokayev, Olzhas Bektenov (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| UZB leader | President Shavkat Mirziyoyev (age 68) | Shavkat Mirziyoyev (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| TKM leader | President Serdar Berdimuhamedow (age 44) | Serdar Berdimuhamedow (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| KGZ leader | President Sadyr Japarov (age 57) | Sadyr Japarov, Adylbek Kasymaliev (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| TJK leader | President Emomali Rahmon (age 73) | Emomali Rahmon, Kokhir Rasulzoda (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| AFG leader | Supreme Leader Hibatullah Akhundzada (age 65) | Hibatullah Akhundzada, Mohammad Hasan Akhund (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| PAK leader | PM Shehbaz Sharif (Field Marshal Asim Munir) (age 74) | Asif Ali Zardari, Shehbaz Sharif (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| IND leader | PM Narendra Modi (age 75) | Droupadi Murmu, Narendra Modi (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| NPL leader | Interim PM Sushila Karki (approximate) (age 73) | Ram Chandra Poudel, Pushpa Kamal Dahal (Wikidata P35/P6, valid 2026-01-01); age not checked; Wikidata lists Dahal/Poudel; interim PM Karki (Sept 2025) not on Wikidata | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| BTN leader | King Jigme Khesar Namgyel Wangchuck (age 45) | Jigme Khesar Namgyel Wangchuck, Tshering Tobgay (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BGD leader | Chief Adviser Muhammad Yunus (interim) (age 85) | Mohammad Shahabuddin, Muhammad Yunus (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| LKA leader | President Anura Kumara Dissanayake (age 57) | Anura Kurankan Dissanayake, Harini Amarasuriya (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MDV leader | President Mohamed Muizzu (age 47) | Mohamed Muizzu (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CHN leader | General Secretary and President Xi Jinping (age 72) | Xi Jinping, Li Qiang (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| TWN leader | President Lai Ching-te (age 66) | Lai Ching-te, Wu Den-yih, Cho Jung-tai, Chang Chun-hsiung, Vincent Siew, Frank Hsieh, Lien Chan (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MNG leader | PM Gombojavyn Zandanshatar (approximate) (age 55) | Khurelsukh Ukhnaa, Gombojavyn Zandanshatar (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| PRK leader | Supreme Leader Kim Jong Un (age 42) | Kim Jong-un, Pak Thae-song, Kim Jae-ryong (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| KOR leader | President Lee Jae-myung (age 61) | Lee Jae Myung (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| JPN leader | Emperor Naruhito (PM Sanae Takaichi) (age 66) | Naruhito, Sanae Takaichi (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| VNM leader | General Secretary Tô Lâm (age 68) | Tô Lâm, Phạm Minh Chính (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| LAO leader | General Secretary and President Thongloun Sisoulith (age 80) | Thongloun Sisoulith, Sonexay Siphandone (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| KHM leader | King Norodom Sihamoni (PM Hun Manet) (age 72) | Norodom Sihamoni, Hun Manet (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| THA leader | King Vajiralongkorn (PM Anutin Charnvirakul, approximate) (age 73) | Rama X of Thailand, Paetongtarn Shinawatra, Phumtham Wechayachai (Wikidata P35/P6, valid 2026-01-01); age not checked; Wikidata (P6) not updated: lists Paetongtarn/Phumtham; game uses Anutin (PM from Sept 2025) per news, not confirmed on Wikidata | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| MMR leader | Senior General Min Aung Hlaing (age 69) | Myint Swe, Min Aung Hlaing (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MYS leader | Yang di-Pertuan Agong Sultan Ibrahim (PM Anwar Ibrahim) (age 67) | Ibrahim Iskandar of Johor, Anwar Ibrahim (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BRN leader | Sultan Hassanal Bolkiah (age 79) | Hassanal Bolkiah I of Brunei (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| IDN leader | President Prabowo Subianto (age 74) | Prabowo Subianto (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| TLS leader | PM Xanana Gusmão (age 79) | José Ramos-Horta, Xanana Gusmão (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| PHL leader | President Ferdinand Marcos Jr. (age 68) | Bongbong Marcos (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| PNG leader | PM James Marape (King Charles III) (age 54) | Charles III, James Marape (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| AUS leader | PM Anthony Albanese (King Charles III) (age 62) | Charles III, Peter Cosgrove, Anthony Albanese (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| NZL leader | PM Christopher Luxon (King Charles III) (age 55) | Charles III, Christopher Luxon (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| FJI leader | PM Sitiveni Rabuka (age 77) | Wiliame Katonivere, Sitiveni Rabuka (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SLB leader | PM Jeremiah Manele (King Charles III) (age 57) | Charles III, Jeremiah Manele (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| VUT leader | PM Jotham Napat (age 55) | Nikenike Vurobaravu, Bob Loughman (Wikidata P35/P6, valid 2026-01-01); age not checked; Wikidata stale (Loughman); Napat PM since Feb 2025 not confirmed by query | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| NCL leader | President of the Government (office; approximate) (age 55) | no office holder on Wikidata for 2026-01-01 (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| MEL leader | Island leaders (rotating forum chair; office) (age 55) | no office holder on Wikidata for 2026-01-01 (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| MIC leader | Island leaders (rotating forum chair; office) (age 55) | no office holder on Wikidata for 2026-01-01 (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| IRN leader | Supreme Leader Ali Khamenei (President Masoud Pezeshkian) (age 86) | Ali Khamenei, Masoud Pezeshkian (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| IRQ leader | PM Mohammed Shia al-Sudani (caretaker, approximate) (age 56) | Nizar Amidi, Muhammad Shia' al-Sudani (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SYR leader | Interim President Ahmed al-Sharaa (age 43) | Ahmed al-Sharaa (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| LBN leader | President Joseph Aoun (PM Nawaf Salam) (age 62) | Joseph Aoun, Nawaf Salam (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ISR leader | PM Benjamin Netanyahu (President Isaac Herzog) (age 76) | Isaac Herzog, Benjamin Netanyahu (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| JOR leader | King Abdullah II (PM Jafar Hassan) (age 63) | Abdullah II of Jordan, Jafar Hassan (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SAU leader | King Salman (Crown Prince Mohammed bin Salman, de facto) (age 90) | Salman bin Abdulaziz Al Saud (Wikidata P35/P6, valid 2026-01-01); age not checked; match by name only for King Salman; MBS is de facto PM since 2022 | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| YEM leader | Presidential Leadership Council (Rashad al-Alimi) (age 71) | Rashad al-Alimi, Salem Saleh bin Braik (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| OMN leader | Sultan Haitham bin Tariq (age 71) | Haitham bin Tarik Al Said (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| ARE leader | President Mohamed bin Zayed Al Nahyan (age 64) | Mohammed Bin Zayed Al Nahyan, Mohammed bin Rashid Al Maktoum (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| QAT leader | Emir Tamim bin Hamad Al Thani (age 45) | Tamim bin Hamad Al Thani, Mohammed bin Abdulrahman Al Thani (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| KWT leader | Emir Mishal Al-Ahmad Al-Jaber Al-Sabah (age 85) | Mishal Al-Ahmad Al-Jaber Al-Sabah, Sabah Al-Khalid Al-Sabah (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| EGY leader | President Abdel Fattah el-Sisi (age 71) | Abdel Fattah el-Sisi, Mostafa Madbouly (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| LBY leader | PM Abdul Hamid Dbeibah (age 66) | Mohamed al-Menfi, Aguila Saleh Issa, Abd al-Hamid Al-Dabiba (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| HOR leader | Field Marshal Khalifa Haftar (age 82) | no office holder on Wikidata for 2026-01-01 (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| TUN leader | President Kais Saied (age 67) | Kais Saied, Sarra Zaafrani (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| DZA leader | President Abdelmadjid Tebboune (age 80) | Abdelmadjid Tebboune, Sifi Ghrieb (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MAR leader | King Mohammed VI (PM Aziz Akhannouch) (age 62) | Mohammed VI of Morocco (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MRT leader | President Mohamed Ould Ghazouani (age 69) | Mohamed Ould Ghazouani, Moctar Ould Djay (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MLI leader | Gen. Assimi Goïta (military transition) (age 42) | Assimi Goïta, Abdoulaye Maïga (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| NER leader | Gen. Abdourahamane Tiani (military transition) (age 60) | Abdourahamane Tiani, Hassoumi Massoudou, Ali Lamine Zeine (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BFA leader | Capt. Ibrahim Traoré (military transition) (age 38) | Ibrahim Traoré, Apollinaire Joachim Kyélem de Tambèla (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| TCD leader | President Mahamat Idriss Déby (age 42) | Mahamat Déby (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SDN leader | Gen. Abdel Fattah al-Burhan (age 65) | Abdel Fattah al-Burhan, Abdalla Hamdok (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SDS leader | President Salva Kiir (age 74) | no office holder on Wikidata for 2026-01-01 (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| ETH leader | PM Abiy Ahmed (age 49) | Taye Atske Selassie, Abiy Ahmed (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ERI leader | President Isaias Afwerki (age 79) | Isaias Afwerki (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| DJI leader | President Ismaïl Omar Guelleh (age 78) | Ismail Omar Guelleh, Abdoulkader Kamil Mohamed (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SOM leader | President Hassan Sheikh Mohamud (age 70) | Hassan Sheikh Mohamud, Hamza Abdi Barre (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| KEN leader | President William Ruto (age 59) | William Ruto (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| UGA leader | President Yoweri Museveni (age 81) | Yoweri Museveni, Nabbanja Robinah (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| TZA leader | President Samia Suluhu Hassan (age 65) | Samia Suluhu Hassan (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| RWA leader | President Paul Kagame (age 68) | Paul Kagame, Justin Nsengiyumva (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BDI leader | President Évariste Ndayishimiye (age 57) | Évariste Ndayishimiye, Gervais Ndirakobuca (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| COD leader | President Félix Tshisekedi (age 62) | Félix Tshisekedi, Ilunga Ilunkamba Sylvestre (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| COG leader | President Denis Sassou Nguesso (age 82) | Denis Sassou-Nguesso, Anatole Collinet Makosso (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| GAB leader | President Brice Oligui Nguema (age 50) | Brice Clotaire Oligui Nguema, Raymond Ndong Sima (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| GNQ leader | President Teodoro Obiang Nguema Mbasogo (age 83) | Teodoro Obiang, Manuel Osa Nsue Nsua (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CMR leader | President Paul Biya (age 92) | Paul Biya, Joseph Ngute (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CAF leader | President Faustin-Archange Touadéra (age 68) | François Bozizé, Faustin-Archange Touadéra, Félix Moloua (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| NGA leader | President Bola Tinubu (age 73) | Bola Tinubu (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BEN leader | President Patrice Talon (age 67) | Patrice Talon (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| TGO leader | Faure Gnassingbé (President of the Council) (age 59) | Jean-Lucien Savi de Tové, Faure Essozimna Gnassingbé (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| GHA leader | President John Mahama (age 67) | John Mahama, Nana Akufo-Addo (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CIV leader | President Alassane Ouattara (age 84) | Alassane Ouattara, Robert Beugré Mambé (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| LBR leader | President Joseph Boakai (age 81) | Joseph Boakai (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SLE leader | President Julius Maada Bio (age 61) | Julius Maada Bio, David Sengeh (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| GIN leader | Gen. Mamadi Doumbouya (age 45) | Mamadi Doumbouya, Bah Oury (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| GNB leader | Military transition (Gen. Horta N'Tam, approximate) (age 55) | Rui Duarte de Barros (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| GMB leader | President Adama Barrow (age 61) | Adama Barrow (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SEN leader | President Bassirou Diomaye Faye (age 45) | Bassirou Diomaye Faye (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| AGO leader | President João Lourenço (age 72) | João Lourenço (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ZMB leader | President Hakainde Hichilema (age 63) | Hakainde Hichilema, Edgar Lungu (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MWI leader | President Peter Mutharika (age 85) | Lazarus Chakwera, Peter Mutharika (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MOZ leader | President Daniel Chapo (age 49) | Daniel Chapo, Maria Benvinda Levy (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ZWE leader | President Emmerson Mnangagwa (age 83) | Emmerson Mnangagwa (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BWA leader | President Duma Boko (age 56) | Duma Boko (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| NAM leader | President Netumbo Nandi-Ndaitwah (age 73) | Netumbo Nandi-Ndaitwah, Elijah Ngurare (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ZAF leader | President Cyril Ramaphosa (age 73) | Cyril Ramaphosa (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| LSO leader | King Letsie III (PM Sam Matekane) (age 62) | Letsie III of Lesotho, Sam Matekane (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SWZ leader | King Mswati III (age 57) | Mswati III, Edeupa Yerimin (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MDG leader | Col. Michael Randrianirina (military-led government, approximate) (age 51) | Andry Rajoelina, Michael Randrianirina, Herintsalama Rajaonarivelo (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| USA leader | President Donald Trump (age 79) | Donald Trump (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CAN leader | PM Mark Carney (King Charles III) (age 60) | Charles III, Mark Carney (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| PRI leader | Governor Jenniffer González (office) (age 50) | Jenniffer González (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| MEX leader | President Claudia Sheinbaum (age 63) | Q5771800 (Wikidata P35/P6, valid 2026-01-01); age not checked; Wikidata returns an unlabelled item; Sheinbaum not confirmed by query | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| GTM leader | President Bernardo Arévalo (age 67) | Bernardo Arévalo de León (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BLZ leader | PM Johnny Briceño (King Charles III) (age 64) | Charles III, Johnny Briceño (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| HND leader | President Xiomara Castro (outgoing, approximate) (age 66) | Xiomara Castro (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SLV leader | President Nayib Bukele (age 44) | Nayib Bukele (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| NIC leader | President Daniel Ortega (co-president Rosario Murillo) (age 80) | Daniel Ortega (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CRI leader | President Rodrigo Chaves (age 64) | Rodrigo Chaves (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| PAN leader | President José Raúl Mulino (age 66) | José Raúl Mulino (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CUB leader | President Miguel Díaz-Canel (First Secretary) (age 65) | Miguel Díaz-Canel, Manuel Marrero Cruz (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| JAM leader | PM Andrew Holness (King Charles III) (age 53) | Charles III, Andrew Holness (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BHS leader | PM Philip Davis (King Charles III) (age 55) | Charles III, Philip "Brave" Davis (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| HTI leader | Transitional Presidential Council (approximate) (age 60) | Transitional Presidential Council, Alix Didier Fils-Aimé (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| DOM leader | President Luis Abinader (age 58) | Luis Abinader (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| TTO leader | PM Kamla Persad-Bissessar (age 73) | Christine Kangaloo, Kamla Persad-Bissessar (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CRB leader | CARICOM / OECS chair (rotating office) (age 55) | no office holder on Wikidata for 2026-01-01 (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| COL leader | President Gustavo Petro (age 66) | Gustavo Petro (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| VEN leader | Venezuelan executive (leadership disputed, approximate) (age 63) | no office holder on Wikidata for 2026-01-01 (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | UNVERIFIED |
| GUY leader | President Irfaan Ali (age 45) | Irfaan Ali, Hugo Chávez (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| SUR leader | President Jennifer Geerlings-Simons (age 71) | Jennifer Geerlings-Simons (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ECU leader | President Daniel Noboa (age 38) | Daniel Noboa (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| PER leader | President José Jerí (approximate) (age 39) | José Jerí (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BRA leader | President Luiz Inácio Lula da Silva (age 80) | Luiz Inácio Lula da Silva (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| BOL leader | President Rodrigo Paz (age 58) | Rodrigo Paz (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| PRY leader | President Santiago Peña (age 47) | Santiago Peña (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| URY leader | President Yamandú Orsi (age 58) | Yamandú Orsi (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| ARG leader | President Javier Milei (age 55) | Javier Milei (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| CHL leader | President Gabriel Boric (outgoing; successor takes office Mar 2026) (age 40) | Gabriel Boric (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |
| FLK leader | Governor (office; King Charles III) (age 55) | Alison Blake, Charles III (Wikidata P35/P6, valid 2026-01-01); age not checked | https://en.wikipedia.org/wiki/List_of_current_heads_of_state_and_government | VERIFIED |

### Alliances, memberships, conflicts

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| NATO membership (32) | USA GBR FRA DEU CAN ITA ESP PRT NLD BEL LUX DNK NOR ISL POL CZE SVK HUN ROU BGR GRC TUR HRV SVN ALB MNE MKD EST LVA LTU FIN SWE | Wikidata P463 (2026-01-01) returns 30 of these; DNK and NLD are missing from Wikidata but are members (Wikipedia 'Member states of NATO': 32) | https://en.wikipedia.org/wiki/Member_states_of_NATO | VERIFIED |
| CSTO (RUS BLR ARM KAZ KGZ TJK) | defensive pacts | Wikipedia 'Collective Security Treaty Organization': six members; Armenia froze participation in 2024 (still a member) | https://en.wikipedia.org/wiki/Collective_Security_Treaty_Organization | VERIFIED |
| GCC (SAU ARE KWT QAT OMN) | defensive pacts | Gulf Cooperation Council members (Bahrain not represented in the game) | https://en.wikipedia.org/wiki/Gulf_Cooperation_Council | VERIFIED |
| EU / BRICS / SCO | not modelled as alliances | Wikidata P463: EU 26 of 27 returned, SCO 8; BRICS/CSTO/GCC queries empty (Wikidata gaps); no gameplay effect | https://en.wikipedia.org/wiki/Member_state_of_the_European_Union | UNVERIFIED (not modelled) |
| Conflicts | Russia-Ukraine war only | also ongoing in Jan 2026: Sudan civil war, Myanmar civil war, Sahel insurgencies, eastern DR Congo; not modelled (neutral wording kept) | https://en.wikipedia.org/wiki/List_of_ongoing_armed_conflicts | UNVERIFIED |
| Venezuela | leadership disputed (approximate) | on 2026-01-01 Wikidata has no current P35/P6 holder; events of early Jan 2026 are not modelled | https://en.wikipedia.org/wiki/Venezuela | UNVERIFIED |

### Capitals

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| GBR capital | gbr_home_counties (London & Home Counties (Hampshire, Kent)) | London | Wikidata P36 | VERIFIED |
| IRL capital | irl_leinster (Leinster (Meath, Wexford)) | Dublin | Wikidata P36 | UNVERIFIED |
| FRA capital | fra_ile_de_france (Île-de-France (Loiret, Seien-et-Marne)) | Paris | Wikidata P36 | UNVERIFIED |
| DEU capital | deu_brandenburg (Brandenburg (Sachsen-Anhalt, Berlin)) | Berlin, Berlin, Berlin | Wikidata P36 | VERIFIED |
| NLD capital | nld_holland (Holland (Flevoland, Zeeland)) | The Hague, Amsterdam | Wikidata P36 | UNVERIFIED |
| BEL capital | bel_flanders (Flanders (Hainaut, Antwerp)) | Brussels | Wikidata P36 | UNVERIFIED |
| LUX capital | lux_luxembourg (Luxembourg) | Luxembourg | Wikidata P36 | VERIFIED |
| CHE capital | che_switzerland (Switzerland) | Bern | Wikidata P36 | UNVERIFIED |
| AUT capital | aut_austria (Austria (Niederösterreich, Oberösterreich)) | Vienna | Wikidata P36 | UNVERIFIED |
| ITA capital | ita_lazio (Lazio & Rome (Perugia, Roma)) | Rome | Wikidata P36 | VERIFIED |
| ESP capital | esp_new_castile (New Castile (Ciudad Real, Cuenca)) | Madrid | Wikidata P36 | UNVERIFIED |
| PRT capital | prt_south_portugal (Southern Portugal (Beja, Évora)) | Lisbon | Wikidata P36 | UNVERIFIED |
| MLT capital | isl_mediterranean (Mediterranean Islands (Ordino, Canillo)) | Valletta | Wikidata P36 | UNVERIFIED |
| GRC capital | grc_morea (Morea & Attica (Peloponnisos, Stereá Elláda)) | Athens, Athens | Wikidata P36 | UNVERIFIED |
| CYP capital | cyp_cyprus (Cyprus) | Nicosia | Wikidata P36 | UNVERIFIED |
| ALB capital | alb_albania (Albania) | Tirana | Wikidata P36 | UNVERIFIED |
| MKD capital | mkd_north_macedonia (North Macedonia) | Skopje | Wikidata P36 | UNVERIFIED |
| KOS capital | kos_kosovo (Kosovo) | n/a | Wikidata P36 | UNVERIFIED |
| SRB capital | srb_serbia (Serbia) | Belgrade | Wikidata P36 | UNVERIFIED |
| MNE capital | mne_montenegro (Montenegro) | Podgorica | Wikidata P36 | UNVERIFIED |
| BIH capital | bih_bosnia_and_herz (Bosnia and Herz.) | Sarajevo | Wikidata P36 | UNVERIFIED |
| HRV capital | hrv_croatia (Croatia & Slavonia (Sisacko-Moslavacka, Licko-Senjska)) | Zagreb | Wikidata P36 | UNVERIFIED |
| SVN capital | svn_slovenia (Slovenia) | Ljubljana | Wikidata P36 | UNVERIFIED |
| HUN capital | hun_great_plain (Great Hungarian Plain (Bács-Kiskun, Borsod-Abaúj-Zemplén)) | Budapest | Wikidata P36 | UNVERIFIED |
| SVK capital | svk_slovakia (Slovakia) | Bratislava | Wikidata P36 | UNVERIFIED |
| CZE capital | cze_bohemia (Bohemia (Středočeský, Jihočeský)) | Prague | Wikidata P36 | UNVERIFIED |
| POL capital | pol_masovia (Masovia (Łódź)) | Warsaw | Wikidata P36 | UNVERIFIED |
| LTU capital | ltu_lithuania (Lithuania) | Vilnius | Wikidata P36 | UNVERIFIED |
| LVA capital | lva_latvia (Latvia) | Riga | Wikidata P36 | UNVERIFIED |
| EST capital | est_estonia (Estonia) | Tallinn | Wikidata P36 | UNVERIFIED |
| FIN capital | fin_south_finland (Southern Finland (North Karelia, Northern Savonia)) | Helsinki | Wikidata P36 | UNVERIFIED |
| SWE capital | swe_svealand (Svealand (Dalarna, Värmland)) | Stockholm | Wikidata P36 | UNVERIFIED |
| NOR capital | nor_south_norway (Eastern Norway (Hedmark, Telemark)) | Q585 | Wikidata P36 | UNVERIFIED |
| DNK capital | dnk_zealand (Zealand & Funen (Sjaælland, Hovedstaden)) | Copenhagen | Wikidata P36 | UNVERIFIED |
| ISL capital | isl_iceland (Iceland) | Reykjavík | Wikidata P36 | UNVERIFIED |
| GRL capital | grl_greenland (Greenland) | Nuuk | Wikidata P36 | UNVERIFIED |
| BLR capital | blr_belarus (Belarus) | Minsk | Wikidata P36 | UNVERIFIED |
| UKR capital | ukr_kyiv (Kyiv (Chernihiv, Zhytomyr)) | Kyiv | Wikidata P36 | VERIFIED |
| MDA capital | mda_moldova (Moldova) | Chișinău | Wikidata P36 | UNVERIFIED |
| ROU capital | rou_wallachia (Wallachia (Constanta, Dolj)) | Bucharest | Wikidata P36 | UNVERIFIED |
| BGR capital | bgr_moesia (Northern Bulgaria (Moesia) (Sofia, Veliko Tarnovo)) | Sofia | Wikidata P36 | VERIFIED |
| RUS capital | rus_moscow (Muscovy (Vologda, Tver')) | Moscow | Wikidata P36 | UNVERIFIED |
| GEO capital | geo_georgia (Georgia) | Tbilisi | Wikidata P36 | UNVERIFIED |
| ARM capital | arm_armenia (Armenia) | Yerevan | Wikidata P36 | UNVERIFIED |
| AZE capital | aze_azerbaijan (Azerbaijan) | Baku | Wikidata P36 | UNVERIFIED |
| TUR capital | tur_central_anatolia (Central Anatolia (Konya, Ankara)) | Ankara | Wikidata P36 | VERIFIED |
| KAZ capital | kaz_qaraghandy (Qaraghandy (Qyzylorda, Aqmola)) | Astana | Wikidata P36 | UNVERIFIED |
| UZB capital | uzb_bukhoro (Bukhoro (Kashkadarya, Jizzakh)) | Tashkent | Wikidata P36 | UNVERIFIED |
| TKM capital | tkm_turkmenistan (Turkmenistan) | Ashgabat | Wikidata P36 | UNVERIFIED |
| KGZ capital | kgz_kyrgyzstan (Kyrgyzstan) | Bishkek | Wikidata P36 | UNVERIFIED |
| TJK capital | tjk_tajikistan (Tajikistan) | Dushanbe | Wikidata P36 | UNVERIFIED |
| AFG capital | afg_badakhshan (Badakhshan (Faryab, Baghlan)) | Kabul | Wikidata P36 | UNVERIFIED |
| PAK capital | pak_k_p (K.P. (Northern Areas, F.A.T.A.)) | Islamabad | Wikidata P36 | UNVERIFIED |
| IND capital | ind_ladakh (Ladakh (Himachal Pradesh, Uttarakhand)) | New Delhi | Wikidata P36 | UNVERIFIED |
| NPL capital | npl_nepal (Nepal) | Kathmandu | Wikidata P36 | UNVERIFIED |
| BTN capital | btn_bhutan (Bhutan) | Thimphu | Wikidata P36 | UNVERIFIED |
| BGD capital | bgd_bangladesh (Bangladesh) | Dhaka | Wikidata P36 | UNVERIFIED |
| LKA capital | lka_sri_lanka (Sri Lanka) | Sri Jayawardenepura Kotte, Colombo | Wikidata P36 | UNVERIFIED |
| MDV capital | isl_indian_ocean (Indian Ocean Islands (Moûhîlî, Andjouân)) | Malé | Wikidata P36 | UNVERIFIED |
| CHN capital | chn_jilin (Jilin (Hebei, Shanxi)) | Beijing | Wikidata P36 | UNVERIFIED |
| TWN capital | twn_taiwan (Taiwan) | Taipei | Wikidata P36 | UNVERIFIED |
| MNG capital | mng_omnogovi (Ömnögovi (Dornod, Bayanhongor)) | Ulaanbaatar | Wikidata P36 | UNVERIFIED |
| PRK capital | prk_north_korea (North Korea) | Pyongyang | Wikidata P36 | UNVERIFIED |
| KOR capital | kor_gangwon (Gangwon (Gyeonggi, North Chungcheong)) | Seoul | Wikidata P36 | UNVERIFIED |
| JPN capital | jpn_nagano (Nagano (Gifu, Hyōgo)) | Tokyo | Wikidata P36 | UNVERIFIED |
| VNM capital | vnm_nghe_an (Nghệ An (Son La, Điện Biên)) | Hanoi | Wikidata P36 | UNVERIFIED |
| LAO capital | lao_laos (Laos) | Vientiane | Wikidata P36 | UNVERIFIED |
| KHM capital | khm_cambodia (Cambodia) | Phnom Penh | Wikidata P36 | UNVERIFIED |
| THA capital | tha_chiang_mai (Chiang Mai (Nakhon Ratchasima, Kanchanaburi)) | Bangkok | Wikidata P36 | UNVERIFIED |
| MMR capital | mmr_shan (Shan (Sagaing, Kachin)) | Naypyidaw | Wikidata P36 | UNVERIFIED |
| MYS capital | mys_pahang (Pahang (Perak, Johor)) | Kuala Lumpur, Putrajaya | Wikidata P36 | UNVERIFIED |
| BRN capital | brn_brunei (Brunei) | Bandar Seri Begawan | Wikidata P36 | UNVERIFIED |
| IDN capital | idn_jawa_timur (Jawa Timur (Jawa Barat, Jawa Tengah)) | Jakarta | Wikidata P36 | UNVERIFIED |
| TLS capital | tls_timor_leste (Timor-Leste) | Dili | Wikidata P36 | UNVERIFIED |
| PHL capital | phl_isabela (Isabela (Cagayan, Quezon)) | Manila | Wikidata P36 | UNVERIFIED |
| PNG capital | png_western (Western (East Sepik, Sandaun)) | Port Moresby | Wikidata P36 | UNVERIFIED |
| AUS capital | aus_new_south_wales (New South Wales (Australian Capital Territory, Jervis Bay Territory)) | Canberra | Wikidata P36 | UNVERIFIED |
| NZL capital | nzl_waikato (Waikato (Manawatu-Wanganui, Hawke's Bay)) | Wellington | Wikidata P36 | UNVERIFIED |
| FJI capital | fji_fiji (Fiji) | Suva | Wikidata P36 | UNVERIFIED |
| SLB capital | slb_solomon_is (Solomon Is.) | Honiara | Wikidata P36 | UNVERIFIED |
| VUT capital | vut_vanuatu (Vanuatu) | Port Vila | Wikidata P36 | UNVERIFIED |
| NCL capital | ncl_new_caledonia (New Caledonia) | Nouméa | Wikidata P36 | UNVERIFIED |
| MEL capital | isl_melanesia (Melanesia Islands (Coral Sea Islands, Anetan)) | n/a | Wikidata P36 | UNVERIFIED |
| MIC capital | isl_micronesia (Micronesia Islands (Kosrae, Pohnpei)) | n/a | Wikidata P36 | UNVERIFIED |
| IRN capital | irn_jibal (Media (Tehran) (Semnan, Markazi)) | Tehran | Wikidata P36 | VERIFIED |
| IRQ capital | irq_baghdad (Baghdad (Al-Anbar, An-Najaf)) | Baghdad | Wikidata P36 | VERIFIED |
| SYR capital | syr_damascus (Damascus (Homs (Hims), Rif Dimashq)) | Damascus | Wikidata P36 | VERIFIED |
| LBN capital | lbn_lebanon (Lebanon) | Beirut | Wikidata P36 | UNVERIFIED |
| ISR capital | isr_judea (Judea & Jerusalem (HaMerkaz, Tel Aviv)) | Jerusalem, Tel Aviv | Wikidata P36 | VERIFIED |
| JOR capital | jor_jordan (Jordan) | Amman | Wikidata P36 | UNVERIFIED |
| SAU capital | sau_najd (Najd (Ar Riyad, Al Hudud ash Shamaliyah)) | Riyadh | Wikidata P36 | UNVERIFIED |
| YEM capital | yem_yemen (Yemen) | Sanaa, Aden | Wikidata P36 | UNVERIFIED |
| OMN capital | omn_oman (Oman) | Muscat | Wikidata P36 | UNVERIFIED |
| ARE capital | are_united_arab_emirates (United Arab Emirates) | Abu Dhabi | Wikidata P36 | UNVERIFIED |
| QAT capital | qat_qatar (Qatar) | Doha | Wikidata P36 | UNVERIFIED |
| KWT capital | kwt_kuwait (Kuwait) | Kuwait City | Wikidata P36 | UNVERIFIED |
| EGY capital | egy_cairo (Cairo (Al Jizah, Al Minya)) | Cairo | Wikidata P36 | VERIFIED |
| LBY capital | lby_tripolitania (Tripolitania (Mizdah, Ghadamis)) | Tripoli | Wikidata P36 | VERIFIED |
| HOR capital | lby_cyrenaica (Cyrenaica (Al Kufrah, Ajdabiya)) | n/a | Wikidata P36 | UNVERIFIED |
| TUN capital | tun_tunisia (Tunisia) | Tunis | Wikidata P36 | VERIFIED |
| DZA capital | dza_algiers (Algiers (Djelfa, Laghouat)) | Algiers | Wikidata P36 | VERIFIED |
| MAR capital | mar_fez (Fez & Rif (Meknès - Tafilalet, Oriental)) | Rabat | Wikidata P36 | UNVERIFIED |
| MRT capital | mrt_tagant (Tagant (Trarza, Hodh el Gharbi)) | Nouakchott | Wikidata P36 | UNVERIFIED |
| MLI capital | mli_kayes (Kayes (Koulikoro, Sikasso)) | Bamako | Wikidata P36 | UNVERIFIED |
| NER capital | ner_tahoua (Tahoua (Tillabéri, Maradi)) | Niamey | Wikidata P36 | UNVERIFIED |
| BFA capital | bfa_burkina_faso (Burkina Faso) | Ouagadougou | Wikidata P36 | UNVERIFIED |
| TCD capital | tcd_batha (Batha (Salamat, Kanem)) | N'Djamena | Wikidata P36 | UNVERIFIED |
| SDN capital | sdn_north_kordufan (North Kordufan (South Kordufan, Southern Darfur)) | Khartoum | Wikidata P36 | UNVERIFIED |
| SDS capital | sds_s_sudan (S. Sudan) | n/a | Wikidata P36 | UNVERIFIED |
| ETH capital | eth_oromiya (Oromiya (Amhara, Southern Nations, Nationalities and Peoples)) | Addis Ababa | Wikidata P36 | UNVERIFIED |
| ERI capital | eri_eritrea (Eritrea) | Asmara | Wikidata P36 | UNVERIFIED |
| DJI capital | dji_djibouti (Djibouti) | Djibouti | Wikidata P36 | VERIFIED |
| SOM capital | som_somalia (Somalia) | Mogadishu | Wikidata P36 | UNVERIFIED |
| KEN capital | ken_kenya (Kenya) | Nairobi | Wikidata P36 | UNVERIFIED |
| UGA capital | uga_uganda (Uganda) | Kampala | Wikidata P36 | UNVERIFIED |
| TZA capital | tza_tabora (Tabora (Mbeya, Singida)) | Dodoma | Wikidata P36 | UNVERIFIED |
| RWA capital | rwa_rwanda (Rwanda) | Kigali | Wikidata P36 | UNVERIFIED |
| BDI capital | bdi_burundi (Burundi) | Gitega | Wikidata P36 | UNVERIFIED |
| COD capital | cod_bandundu (Bandundu (Kasaï-Occidental, Bas-Congo)) | Kinshasa | Wikidata P36 | UNVERIFIED |
| COG capital | cog_congo (Congo) | Brazzaville | Wikidata P36 | UNVERIFIED |
| GAB capital | gab_gabon (Gabon) | Libreville | Wikidata P36 | UNVERIFIED |
| GNQ capital | gnq_eq_guinea (Eq. Guinea) | Malabo | Wikidata P36 | UNVERIFIED |
| CMR capital | cmr_cameroon (Cameroon) | Yaoundé | Wikidata P36 | UNVERIFIED |
| CAF capital | caf_central_african_rep (Central African Rep.) | Bangui | Wikidata P36 | UNVERIFIED |
| NGA capital | nga_niger (Niger (Kebbi, Kwara)) | Abuja | Wikidata P36 | UNVERIFIED |
| BEN capital | ben_benin (Benin) | Cotonou, Porto-Novo | Wikidata P36 | UNVERIFIED |
| TGO capital | tgo_togo (Togo) | Lomé | Wikidata P36 | UNVERIFIED |
| GHA capital | gha_ghana (Ghana) | Accra | Wikidata P36 | UNVERIFIED |
| CIV capital | civ_cote_d_ivoire (Côte d'Ivoire) | Yamoussoukro | Wikidata P36 | UNVERIFIED |
| LBR capital | lbr_liberia (Liberia) | Monrovia | Wikidata P36 | UNVERIFIED |
| SLE capital | sle_sierra_leone (Sierra Leone) | Freetown | Wikidata P36 | UNVERIFIED |
| GIN capital | gin_guinea (Guinea) | Conakry | Wikidata P36 | UNVERIFIED |
| GNB capital | gnb_guinea_bissau (Guinea-Bissau) | Bissau | Wikidata P36 | VERIFIED |
| GMB capital | gmb_gambia (Gambia) | Banjul | Wikidata P36 | UNVERIFIED |
| SEN capital | sen_senegal (Senegal) | Dakar | Wikidata P36 | UNVERIFIED |
| AGO capital | ago_malanje (Malanje (Huíla, Cunene)) | Luanda | Wikidata P36 | UNVERIFIED |
| ZMB capital | zmb_zambia (Zambia) | Lusaka | Wikidata P36 | UNVERIFIED |
| MWI capital | mwi_malawi (Malawi) | Lilongwe | Wikidata P36 | UNVERIFIED |
| MOZ capital | moz_gaza (Gaza (Inhambane, Sofala)) | Maputo | Wikidata P36 | UNVERIFIED |
| ZWE capital | zwe_zimbabwe (Zimbabwe) | Harare | Wikidata P36 | UNVERIFIED |
| BWA capital | bwa_botswana (Botswana) | Gaborone | Wikidata P36 | UNVERIFIED |
| NAM capital | nam_namibia (Namibia) | Windhoek | Wikidata P36 | UNVERIFIED |
| ZAF capital | zaf_limpopo (Limpopo (Mpumalanga, Gauteng)) | Cape Town, Pretoria, Bloemfontein | Wikidata P36 | UNVERIFIED |
| LSO capital | lso_lesotho (Lesotho) | Maseru | Wikidata P36 | UNVERIFIED |
| SWZ capital | swz_eswatini (eSwatini) | Mbabane, Lobamba | Wikidata P36 | UNVERIFIED |
| MDG capital | mdg_madagascar (Madagascar) | Antananarivo | Wikidata P36 | UNVERIFIED |
| USA capital | usa_michigan (Michigan (Minnesota, Wisconsin)) | Washington, D.C. | Wikidata P36 | UNVERIFIED |
| CAN capital | can_ontario (Ontario (Manitoba)) | Ottawa | Wikidata P36 | UNVERIFIED |
| PRI capital | pri_puerto_rico (Puerto Rico) | San Juan | Wikidata P36 | UNVERIFIED |
| MEX capital | mex_jalisco (Jalisco (Zacatecas, Guerrero)) | Mexico City | Wikidata P36 | UNVERIFIED |
| GTM capital | gtm_guatemala (Guatemala) | Guatemala City | Wikidata P36 | UNVERIFIED |
| BLZ capital | blz_belize (Belize) | Belmopan | Wikidata P36 | UNVERIFIED |
| HND capital | hnd_honduras (Honduras) | Tegucigalpa | Wikidata P36 | UNVERIFIED |
| SLV capital | slv_el_salvador (El Salvador) | San Salvador | Wikidata P36 | UNVERIFIED |
| NIC capital | nic_nicaragua (Nicaragua) | Managua | Wikidata P36 | UNVERIFIED |
| CRI capital | cri_costa_rica (Costa Rica) | San José | Wikidata P36 | UNVERIFIED |
| PAN capital | pan_panama (Panama) | Panama City | Wikidata P36 | UNVERIFIED |
| CUB capital | cub_cuba (Cuba) | Havana | Wikidata P36 | UNVERIFIED |
| JAM capital | jam_jamaica (Jamaica) | Kingston | Wikidata P36 | UNVERIFIED |
| BHS capital | bhs_bahamas (Bahamas) | Nassau | Wikidata P36 | UNVERIFIED |
| HTI capital | hti_haiti (Haiti) | Port-au-Prince | Wikidata P36 | UNVERIFIED |
| DOM capital | dom_dominican_rep (Dominican Rep.) | Santo Domingo | Wikidata P36 | UNVERIFIED |
| TTO capital | tto_trinidad_and_tobago (Trinidad and Tobago) | Port of Spain | Wikidata P36 | UNVERIFIED |
| CRB capital | isl_caribbean (Caribbean Islands (Aruba, East End)) | n/a | Wikidata P36 | UNVERIFIED |
| COL capital | col_amazonas (Amazonas (Vichada, Caquetá)) | Bogotá | Wikidata P36 | UNVERIFIED |
| VEN capital | ven_venezuela (Venezuela) | Caracas | Wikidata P36 | UNVERIFIED |
| GUY capital | guy_guyana (Guyana) | Georgetown | Wikidata P36 | UNVERIFIED |
| SUR capital | sur_suriname (Suriname) | Paramaribo | Wikidata P36 | UNVERIFIED |
| ECU capital | ecu_ecuador (Ecuador) | Quito | Wikidata P36 | UNVERIFIED |
| PER capital | per_madre_de_dios (Madre de Dios (Cusco, Puno)) | Lima | Wikidata P36 | UNVERIFIED |
| BRA capital | bra_mato_grosso_do_sul (Mato Grosso do Sul (Goiás, Distrito Federal)) | Brasília | Wikidata P36 | UNVERIFIED |
| BOL capital | bol_bolivia (Bolivia) | La Paz, Sucre | Wikidata P36 | UNVERIFIED |
| PRY capital | pry_paraguay (Paraguay) | Asunción | Wikidata P36 | UNVERIFIED |
| URY capital | ury_uruguay (Uruguay) | Montevideo | Wikidata P36 | UNVERIFIED |
| ARG capital | arg_buenos_aires (Buenos Aires (Río Negro, La Pampa)) | Buenos Aires | Wikidata P36 | VERIFIED |
| CHL capital | chl_antofagasta (Antofagasta (Atacama, Tarapacá)) | Santiago | Wikidata P36 | UNVERIFIED |
| FLK capital | flk_falkland_is (Falkland Is.) | Stanley | Wikidata P36 | UNVERIFIED |
