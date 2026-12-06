# Historical sources

Status: **v2.0 audit snapshot.** This file lists only sources that are actually recorded in the project data, plus the limitations of that data. A full scholarly source bibliography per scenario (rulers, borders, political structure) has **not** been compiled yet — see VERSION_2_AUDIT.md §Historical inaccuracies.

## Geography

* Province geometry and sea zones: Natural Earth (admin-0 50m, admin-1 10m, geography regions 10m, marine polys 10m, land 50m, lakes 50m) — public domain (https://www.naturalearthdata.com). Processed by `tools/gen_map_step1.py` / `gen_map_step2.py`.
* **Limitation:** these are *modern* administrative regions grouped into 410 gameplay provinces. They are not reconstructions of historical borders for any of the dates. Province display names are modern/regional, not scenario-specific historical names. Access dates were not recorded when the data was fetched.

## Workstream L1: real historical verification (2026-12-06)

Scope: `medieval_europe` (1066), `third_crusade` (1187), `hundred_years_war` (1337), `fall_of_constantinople` (1453), `early_modern` (1519). Network access was available this time (English Wikipedia REST/API, Wikidata API and SPARQL; CC BY-SA 4.0 / CC0), accessed 2026-12-06.

* Tools: `tools/verify_history.py` (rulers + heirs, events, capitals), `tools/history_apply.py` (applies adjudications from `tools/history_check/verdicts.json`, writes `verified` / `verified_on` / `source_url` into rulers and `reference_url` / `verified` / `verified_on` into historical events, regenerates the log tables). Inputs: `tools/history_check/overrides.json` (label hints), `events.json` (Wikipedia article + expected dates per event), `capitals.json`.
* Per-scenario log tables (item | game value | verified value | source URL | status) are at the end of each `docs/scenarios/<id>.md` between the L1 markers.
* Method for rulers: person resolved through Wikipedia/Wikidata, then checked for being alive at the start date, age within 2 years of the source birth year, and (where Wikidata has dated offices or a description span) reigning at the date. Wikidata birth values that equal accession years or clash with Wikipedia were not accepted; "wrong entity" matches were adjudicated by hand and marked manual.
* Coverage (named rulers and heirs, 5 scenarios; 60 office/unnamed rulers excluded): 263 VERIFIED, 34 CORRECTED, 155 UNVERIFIED (mostly minor dynasties for which neither source gives a secure birth year, plus unnamed offices). Events: 75 historical events checked (72 matched a Wikidata date or the Wikipedia article text; 2 corrected: Gisors 22 Jan 1188, William II of Sicily died 11 Nov 1189; 1 day-of-month not confirmed). Capitals of ~100 great powers: nearest-province test against Wikidata city coordinates.
* Material corrections: Castile in 1066 was partitioned (Sancho II, not a united Castile-León under Alfonso VI); Đại Việt in 1519 is under Lê Chiêu Tông (Lê Tương Dực was killed in 1516); Yuan capital is Dadu/Beijing (`chn_jilin`, "Jilin & Hebei"), not `chn_hunan`; about 40 ruler/heir ages (e.g. Bohemond III, Gregory VIII, Küçük Muhammad, Alexăndrel, Ferdinand-of-Naples-style heir ages) corrected to source birth years.
* Still approximate by design: province geometry (modern), capital stand-in provinces, populations/treasuries/armies (gameplay estimates), alliance and war lists (not machine-checkable), religion/culture groups (game categories).
* Limitations: SPARQL/Wikipedia lookups use English labels; tr.wikipedia titles were not re-pulled for every ruler (existing Turkish names retained).

## Scenarios (data/scenarios/*.json)

v2.0 (workstream B1) replaced the generic "<Region> Peoples" filler with named historical polities. Each scenario has a dedicated source document with the main, geographic, ruler and political-structure references, the start-date rationale, a verification status and a country table:

* [Medieval Europe, 1066-09](docs/scenarios/medieval_europe.md): 38 -> 136 countries, 410/410 provinces owned.
* [Hundred Years' War, 1337-05](docs/scenarios/hundred_years_war.md): 37 -> 127 countries.
* [Fall of Constantinople, 1453-04](docs/scenarios/fall_of_constantinople.md): 37 -> 136 countries.
* [Early Modern Europe, 1519-06](docs/scenarios/early_modern.md): 54 -> 125 countries.
* [Age of Revolutions, 1789-07](docs/scenarios/age_of_revolutions.md): 44 -> 91 countries.
* [Industrial Era, 1871-01](docs/scenarios/industrial_era.md): 60 -> 88 countries; France is led by the Government of National Defence (Trochu) in January 1871.
* [World Conquest, 1900-01](docs/scenarios/world_conquest.md): explicitly **fictional** alternate history.

### Verification status (important)
* Reference pages (Wikipedia, Britannica, Wikidata) could **not** be fetched in the authoring environment (host blocked). Only web-search result snippets (Wikipedia, CC BY-SA 4.0, accessed 2026-11-23 to 2026-11-27) were used for a handful of dates: Dali kings of 1081-1108, Western Xia Yizong (b. 1047, r. 1048-1067/68), Khmer Harshavarman III (from 1066), Kara-Khanid Ibrahim Tamghach-Khan (1038-1068).
* Everything else was written from established general knowledge of the standard references named in each scenario document and is **not** line-by-line verified. Every country carries an `approximate` flag (false only for a few well-documented realms such as England, France, Normandy, Norway, Brittany, the United States and Germany); uncertain rulers are named as an office or "name uncertain". Province geometry is modern (Natural Earth, public domain), so borders are approximations in every scenario.
* Population, treasury, army and development numbers are **gameplay estimates** generated by the loader, never documented statistics.
* Province names for each date live in the scenario `province_names` layer (hand-written; no external gazetteer).

## Historical events and their recorded sources

Every event flagged `historical: true` carries a `source` string (dated reference). Random events carry none and are labelled random in the UI. The `source` strings are citations of events/documents as the data author recorded them; they were **not independently re-verified** in the v2.0 audit.

### hist_constantinople.json (10 historical events)

* `cp_gutenberg` — Gutenberg Bible, Mainz, c. 1454-1455 (Helmasperger notarial instrument, 1455)
* `cp_siege` — Siege of Constantinople, 6 April - 29 May 1453 (Doukas; Sphrantzes; Nicolò Barbaro; Tursun Beg)
* `cp_fall` — Fall of Constantinople, 29 May 1453 (Doukas; Sphrantzes; Kritovoulos; Leonard of Chios)
* `cp_castillon` — Battle of Castillon, 17 July 1453 (Mathieu d'Escouchy; Jean Chartier)
* `cp_stalbans` — First Battle of St Albans, 22 May 1455 (Paston Letters; Whethamstede Register)
* `cp_lodi` — Peace of Lodi, 9 April 1454; Italic League, 30 August 1454 (treaty texts; Guicciardini, Storia d'Italia)
* `cp_belgrade` — Siege of Belgrade, 4-22 July 1456 (letters of John of Capistrano; Kritovoulos)
* `cp_albulena` — Battle of Albulena, 2 September 1457 (Marin Barleti, Historia de vita et gestis Scanderbegi)
* `cp_morea` — Ottoman conquest of the Morea, 1458-1460; surrender of Mistra, 29 May 1460 (Kritovoulos; Chalkokondyles)
* `cp_trebizond` — Fall of Trebizond, August 1461 (Kritovoulos; Chalkokondyles)

### hist_early_modern.json (13 historical events)

* `em_imperial_election` — Imperial election of 1519, Frankfurt, 28 June 1519
* `em_tenochtitlan_azt` — Fall of Tenochtitlan, 13 August 1521
* `em_tenochtitlan_spa` — Fall of Tenochtitlan, 13 August 1521
* `em_worms` — Diet of Worms, 17-18 April 1521; Edict of Worms, 25 May 1521
* `em_prussia_secular` — Treaty of Kraków, 8 April 1525 (Prussian Homage)
* `em_panipat` — First Battle of Panipat, 21 April 1526
* `em_mohacs` — Battle of Mohács, 29 August 1526
* `em_sack_rome` — Sack of Rome, 6 May 1527
* `em_vienna` — First Siege of Vienna, 27 September - 15 October 1529
* `em_henry_rome` — Act of Supremacy, November 1534
* `em_augsburg` — Peace of Augsburg, 25 September 1555
* `em_lepanto` — Battle of Lepanto, 7 October 1571
* `em_armada` — Spanish Armada, July-August 1588

### hist_hyw.json (11 historical events)

* `hyw_guyenne` — Confiscation of Guyenne, 24 May 1337 (Rymer, Foedera; Froissart)
* `hyw_french_title` — Edward III assumes the arms and title of King of France, Ghent, 26 January 1340 (Rymer, Foedera)
* `hyw_crecy` — Battle of Crécy, 26 August 1346 (Froissart; Jean le Bel)
* `hyw_black_death` — Black Death in Europe, 1347-1351 (Boccaccio, Decameron; Gabriele de' Mussi)
* `hyw_poitiers` — Battle of Poitiers, 19 September 1356 (Froissart; Chandos Herald)
* `hyw_bretigny` — Treaty of Brétigny, 8 May 1360, ratified at Calais 24 October 1360 (Rymer, Foedera)
* `hyw_peasants` — Peasants' Revolt, May-June 1381 (Anonimalle Chronicle; Froissart)
* `hyw_kosovo` — Battle of Kosovo, 15 June 1389 (Mehmed Neşri; Serbian chronicle tradition)
* `hyw_nicopolis` — Battle of Nicopolis, 25 September 1396 (Froissart; Johann Schiltberger)
* `hyw_grunwald` — Battle of Grunwald (Tannenberg), 15 July 1410 (Jan Długosz; Johann von Posilge)
* `hyw_agincourt` — Battle of Agincourt, 25 October 1415 (Gesta Henrici Quinti; Monstrelet)

### hist_industrial.json (12 historical events)

* `ind_frankfurt` — Treaty of Frankfurt, 10 May 1871
* `ind_commune` — Paris Commune, 18 March - 28 May 1871
* `ind_haihan` — Abolition of the han and creation of prefectures, 29 August 1871
* `ind_suez_shares` — Purchase of the Khedive's Suez Canal shares, November 1875
* `ind_berlin_congress` — Congress of Berlin, 13 June - 13 July 1878
* `ind_berlin_conference` — Berlin Conference, 15 November 1884 - 26 February 1885
* `ind_shimonoseki` — Treaty of Shimonoseki, 17 April 1895
* `ind_fashoda` — Fashoda Incident, 18 September - 3 November 1898
* `ind_spanish_american` — Spanish-American War, 21 April - 13 August 1898
* `ind_russojapanese` — Battle of Tsushima, 27-28 May 1905; Treaty of Portsmouth, 5 September 1905
* `ind_young_turks` — Young Turk Revolution, 24 July 1908
* `ind_sarajevo` — Assassination of Archduke Franz Ferdinand, Sarajevo, 28 June 1914

### hist_medieval.json (10 historical events)

* `medieval_stamford_bridge` — Battle of Stamford Bridge, 25 September 1066 (Anglo-Saxon Chronicle)
* `medieval_hastings_eng` — Battle of Hastings, 14 October 1066 (Bayeux Tapestry; Anglo-Saxon Chronicle)
* `medieval_hastings_nrm` — Battle of Hastings, 14 October 1066 (Bayeux Tapestry; William of Poitiers)
* `medieval_harrying` — Harrying of the North, winter 1069-1070 (Domesday Book; Orderic Vitalis)
* `medieval_domesday` — Domesday Book, 1085-1086 (Anglo-Saxon Chronicle)
* `medieval_manzikert` — Battle of Manzikert, 26 August 1071 (Attaleiates; Skylitzes Continuatus)
* `medieval_canossa` — Walk to Canossa, January 1077 (Lampert of Hersfeld; Gregory VII, Registrum)
* `medieval_toledo` — Capture of Toledo, 25 May 1085 (Historia Roderici; Crónica Najerense)
* `medieval_palermo` — Siege and capture of Palermo, 1071-1072 (Geoffrey Malaterra)
* `medieval_clermont` — Council of Clermont, 27 November 1095 (Fulcher of Chartres; Robert the Monk)

### hist_revolutions.json (12 historical events)

* `rev_bastille` — Storming of the Bastille, 14 July 1789
* `rev_us_funding` — Report on Public Credit, January 1790
* `rev_haiti` — Slave uprising in Saint-Domingue, 22 August 1791 (Bois Caïman)
* `rev_louis_xvi` — Execution of Louis XVI, 21 January 1793
* `rev_partition_1793` — Second Partition of Poland, 23 January 1793
* `rev_napoleon` — Coronation of Napoleon I, 2 December 1804
* `rev_trafalgar` — Battle of Trafalgar, 21 October 1805
* `rev_continental_system` — Berlin Decree (Continental System), 21 November 1806
* `rev_waterloo` — Battle of Waterloo, 18 June 1815
* `rev_vienna` — Congress of Vienna, September 1814 - June 1815
* `rev_ayacucho` — Battle of Ayacucho, 9 December 1824
* `rev_1848` — Revolutions of 1848, February-March 1848


Total historical events with source: 68

## Not yet done (required by the v2.0 brief)
* Per-scenario bibliography of rulers, dynasties, capitals, political structure and starting dates.
* Scenario-specific historical province names and geometry.
* Documentation of access dates and licences for historical (non-geometry) sources.

## Technology eras (v2.1, approximate)
`era_year` values in `tools/gen_data.py` (ERA_YEARS, SPECS) are approximate years of first widespread use, set from general knowledge of European/world history (gunpowder infantry c.1450, rifled artillery c.1850, railways c.1830, etc.). They are gameplay gates, not scholarly dates; no external source was consulted (network access not used). Succession laws, faction and government mechanics are game abstractions.

## Per-country objectives (v2.2, workstream N)
`data/scenarios/objectives/*.json` (see docs/SCENARIO_SCHEMA.md). Goals marked `kind: historical` paraphrase well-known aims or events of the period (for example William of Normandy's claim to the English crown in 1066, Hardrada's 1066 invasion, Saladin and Jerusalem 1187, Mehmed II and Constantinople 1453, the Habsburg-Valois wars, the Partitions of Poland, the Schlieffen Plan and Plan XVII in 1914). They come from general knowledge of standard histories; no external source was consulted (network access not used) and exact years are approximate, so treat each as a gameplay aim, not a scholarly claim. `kind: challenge` goals are pure gameplay targets. modern_world goals (all 177 polities) are neutral gameplay challenges inspired by publicly stated national strategies (economic rank, technology, trade, neutrality, alliances); they are not predictions and contain no territorial claims except existing in-game claims phrased as a neutral "control province" goal.

## L2 online verification (westphalia, age_of_revolutions, austerlitz, industrial_era, world_conquest, july_crisis_1914, modern_world), accessed 2026-12-05

Network was available in this pass: Wikipedia (api.php extracts/wikitext, CC BY-SA 4.0) and Wikidata (wbgetentities, SPARQL; CC0) were queried with `tools/verify_history2.py` (inputs: `tools/history2_persons.py`, `tools/history2_events.py`). Per-item tables (item | game value | verified value | source URL | status) are at the end of each `docs/scenarios/<id>.md` (section 'Historical verification log'). This supersedes the 'not re-verified' remarks above for these seven scenarios; population, treasury, ability scores and army sizes remain gameplay estimates.

| scenario | rulers/heirs (verified/corrected/unverified) | historical events (verified/corrected) | other items |
|---|---|---|---|
| westphalia | 43/21/9 | 13/1/0 | 2/2/2 |
| age_of_revolutions | 41/15/8 | 14/3/0 | 2/0/1 |
| austerlitz | 38/19/2 | 13/2/0 | 3/0/2 |
| industrial_era | 61/14/5 | 14/1/0 | 2/0/1 |
| world_conquest | 44/8/3 | 0/0/0 | 2/0/0 |
| july_crisis_1914 | 48/33/5 | 11/1/0 | 1/0/4 |
| modern_world | 160/1/16 | 18/0/159 | 3/0/3 |

Data keys: `verified` (bool) and `verified_on` on checked rulers/events, `reference_url` (Wikipedia article) on events. Known limits: Wikidata lags for recent office changes (2025-26); the automatic check confirms birth dates and office identity, not every treaty clause; region geometry for capitals is modern and approximate; Wikipedia and Wikidata disagree on some birth dates (e.g. Ibrahim I: 1615 vs 1617 in the article text), the Wikidata value was used.
