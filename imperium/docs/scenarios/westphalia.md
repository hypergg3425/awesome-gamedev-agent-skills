# The Peace of Westphalia (`westphalia`, start July 1648)

Files: `data/scenarios/westphalia.json`, `data/events/hist_westphalia.json` (14 historical events), `data/events/random_westphalia.json` (4 random events). 62 named polities; `province_names` carries 129 scenario-specific EN/TR names. Era 2, default player Sweden, turn limit 160, territory victory at 10 %.

## Setting
July 1648: the envoys at Münster and Osnabrück are about to sign; the Swedes have just taken Prague's Little Side (26 Jul), France and Spain are at war (Spanish-Dutch peace ratified in May 1648, so a long truce is set), the Catalan and Portuguese revolts continue, Khmelnytsky's uprising has begun and Władysław IV is dead (interregnum), Charles I is a prisoner and the Scots invade England (8 Jul), Sultan Ibrahim is about to be deposed (8 Aug), Ming-Qing war continues in the south.

## Documented vs estimated
Documented: rulers, regnal periods and birth years behind the ages (Ferdinand III 1608, Maximilian I 1573, Frederick William 1620, Christina 1626, Louis XIV 1638, Philip IV 1605, John IV 1604, Frederick III of Denmark 1609, William II of Orange 1626, Mehmed IV 1642, Abbas II 1632, Shah Jahan 1592, Alexis 1629, Bohdan Khmelnytsky c. 1595, Injo 1595, Güshi Khan 1582, Sulinya Vongsa, Fasilides ...), the war alignments, Savoy and Lorraine's situations, the 1648 treaty terms used in event texts, and the commanders named in armies (Wrangel, Königsmarck, Condé, Turenne, Gronsfeld, Melander, Archduke Leopold Wilhelm, Owen Roe O'Neill, Cromwell, Fairfax, Lambert, Hamilton).
Estimates: all ability scores, treasuries, regiment compositions, generals' tac/log/siege, stability, civ/military levels, opinions, claims and objective thresholds. Population and development are generated from modern geometry, not historical.

## Representation choices and limits
* The Empire is represented by the Habsburg monarchy plus Bavaria, Saxony, Brandenburg, Hesse-Kassel, Württemberg, Brunswick-Lüneburg, Mecklenburg and the Rhenish ecclesiastical states (one region, with the Palatinate folded in). Münster, Cleves, Baden, the Saxon duchies, the Free Cities and the Palatinate are not separate.
* Territorial changes of the Peace (Swedish Pomerania/Bremen, French Alsace, Brandenburg's Farther Pomerania, Swiss exemption) are not pre-applied. They appear as claims and wars, with `wp_peace`, `wp_brandenburg`, `wp_swiss` as decision events; events cannot transfer provinces.
* `fra_alsace` starts Habsburg with a French claim; `fra_lorraine` is the exiled Charles IV's Lorraine under a French war.
* England is Parliament and the Army: ruler Charles I (captive), heir Cromwell, so `kill_ruler` in `wp_charles_trial` models the regicide and the Army's government (the game cannot change the government form). The Second Civil War is not modelled; the Scots (Engager regime) and Confederate Ireland are.
* Poland-Lithuania starts in interregnum: the ruler is the Interrex (Łubieński), the heir John Casimir; `wp_poland_election` (Nov 1648) uses `kill_ruler` to install him.
* France: Louis XIV (9) with the regency of Anne of Austria and Mazarin; the Fronde starts as `wp_fronde`.
* Region stand-ins: `chn_jilin` for the Qing heartland, `chn_hunan`/`chn_sichuan` for Qing-held centre (Sichuan was in chaos), `chn_guangxi`/`chn_yunnan` for Southern Ming; Golconda has no region; `idn_jawa_timur` is Mataram (Dutch Batavia is unmodelled); `lka_sri_lanka` is Dutch with Kandy not separate.
* Weakest data: Maghrebi regimes (Algiers dey and Tunis bey are not reliably named), Morocco's fragmentation, Tüsheet Khan, Erdeni Batur's age, Jahangir Khan, Abd al-Aziz of Bukhara, Pindale's age, Ramathipadi's age, the Nguyễn succession in 1648, Cambodia, Aceh, Omani Imam, Yemen's Imam.

## Events
| id | window | scope | sources |
|---|---|---|---|
| wp_prague | 1648-07 .. 12 | SWE HAB | Theatrum Europaeum; Wilson; Parker |
| wp_ibrahim | 1648-07 .. 12 | OTT | Naima; Finkel; Faroqhi |
| wp_candia | 1648-07 .. 1649-06 | OTT VEN | Setton; Finkel |
| wp_lens | 1648-07 .. 12 | FRA SPA | Lynn; Wilson |
| wp_fronde | 1648-07 .. 1649-03 | FRA | Retz; Moote |
| wp_peace | 1648-07 .. 1649-06 | 12 powers | Instrumenta Pacis; Croxton; Wilson |
| wp_brandenburg | 1648-08 .. 1649-03 | BRA | IPO art. X-XI; Clark |
| wp_swiss | 1648-08 .. 1649-06 | SWI | HLS; IPO art. VI |
| wp_pilyavtsi | 1648-07 .. 1649-03 | HET POL CRI | Frost; Plokhy; Subtelny |
| wp_poland_election | 1648-08 .. 1649-03 | POL | Frost; Davies |
| wp_ulozhenie | 1648-07 .. 1649-06 | RUS | Hellie; Kollmann |
| wp_charles_trial | 1648-10 .. 1649-03 | ENG | Gardiner; Kishlansky |
| wp_luanda | 1648-07 .. 1649-03 | POR | Boxer; Israel |
| wp_kandahar | 1648-10 .. 1649-06 | SAF MUG | Cambridge History of Iran VI; Richards |
| wp_rnd_mutiny, wp_rnd_typhus, wp_rnd_refugees, wp_rnd_mercenary_offer | random | various | n/a |

## Sources
Access date 2026-11-23; the network was restricted during authoring (no page could be fetched) so all dates come from the author's knowledge of these works and were not re-verified. Event `source` strings are best-effort citations.
* Peter H. Wilson, *Europe's Tragedy: A History of the Thirty Years War* (Allen Lane, 2009). Published book.
* Geoffrey Parker (ed.), *The Thirty Years' War* (Routledge, 1984). Published book.
* Derek Croxton, *Westphalia: The Last Christian Peace* (Palgrave, 2013). Published book.
* Instrumentum Pacis Osnabrugense / Monasteriense (1648), public-domain treaty texts.
* Christopher Clark, *Iron Kingdom* (Allen Lane, 2006); John Lynn, *The Wars of Louis XIV* (Longman, 1999); Jonathan Israel, *The Dutch Republic* (Oxford, 1995). Published books.
* Robert Frost, *The Oxford History of Poland-Lithuania*, vol. 1 (Oxford, 2015); Serhii Plokhy, *The Gates of Europe* (Basic Books, 2015); Orest Subtelny, *Ukraine: A History* (Toronto, 1988). Published books.
* S. R. Gardiner, *History of the Great Civil War* (public domain); Mark Kishlansky, *A Monarchy Transformed* (Penguin, 1996).
* Caroline Finkel, *Osman's Dream* (John Murray, 2005); Suraiya Faroqhi, *The Ottoman Empire and the World Around It* (I. B. Tauris, 2004); Kenneth Setton, *Venice, Austria and the Turks in the Seventeenth Century* (American Philosophical Society, 1991).
* Richard Hellie, *Enserfment and Military Change in Muscovy* (Chicago, 1971); Nancy Kollmann, *The Russian Empire 1450-1801* (Oxford, 2017).
* C. R. Boxer, *Salvador de Sá and the Struggle for Brazil and Angola* (Athlone, 1952); John F. Richards, *The Mughal Empire* (Cambridge, 1993); *The Cambridge History of Iran* vol. 6.
* Province geometry: Natural Earth (public domain). Scenario text, Turkish translations and all numbers: original work for this project.


## Historical verification log (workstream L2, accessed 2026-12-05)

Method: `tools/verify_history2.py persons|events` (Wikidata birth/death dates, Wikipedia reign text and article introductions; Wikidata/Wikipedia CC0 / CC BY-SA 4.0). Ages are computed for the scenario start month; where a source gives only a birth year the age is +-1. Status: VERIFIED = matches source, CORRECTED = game data changed, UNVERIFIED = not confirmed. Data keys `verified`/`verified_on` are set on checked rulers and events; events also carry `reference_url`.

Coverage: persons {'VERIFIED': 43, 'CORRECTED': 21, 'UNVERIFIED': 9}; events {'VERIFIED': 13, 'CORRECTED': 1}; other items {'CORRECTED': 2, 'VERIFIED': 2, 'UNVERIFIED': 2}.

### Rulers and heirs

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| HAB ruler | Ferdinand III, age 40 | b. 1608-07-13, d. 1657-04-02; age at start 40 ; reign: 15 February 1637 –2 April 1657 | https://en.wikipedia.org/wiki/Ferdinand_III,_Holy_Roman_Emperor ; https://www.wikidata.org/wiki/Q150575 | VERIFIED |
| HAB heir | Ferdinand IV, age 14 | b. 1633-09-08, d. 1654-07-09; age at start 14 ; reign: 31 May 1653 – 9 July 1654 | https://en.wikipedia.org/wiki/Ferdinand_IV,_King_of_the_Romans ; https://www.wikidata.org/wiki/Q157103 | VERIFIED |
| BAV ruler | Maximilian I of Bavaria, age 75 | b. 1573-04-17, d. 1651-09-27; age at start 75 ; reign: 15 October 1597 | https://en.wikipedia.org/wiki/Maximilian_I,_Elector_of_Bavaria ; https://www.wikidata.org/wiki/Q57206 | VERIFIED |
| BAV heir | Ferdinand Maria, age 14 -> Ferdinand Maria, age 11 | b. 1636-10-31, d. 1679-05-26; age at start 11 ; reign: 27 September 1651 – 26 May 1679 | https://en.wikipedia.org/wiki/Ferdinand_Maria,_Elector_of_Bavaria ; https://www.wikidata.org/wiki/Q60438 | CORRECTED |
| SAX ruler | John George I of Saxony, age 63 | b. 1585-03-05, d. 1656-10-08; age at start 63 ; reign: 23 June 1611 – 8 October 1656 | https://en.wikipedia.org/wiki/John_George_I_of_Saxony ; https://www.wikidata.org/wiki/Q366652 | VERIFIED |
| SAX heir | John George II, age 35 | b. 1613-05-31, d. 1680-08-22; age at start 35 ; reign: 8 October 1656 - 22 August 1680 | https://en.wikipedia.org/wiki/John_George_II_of_Saxony ; https://www.wikidata.org/wiki/Q505548 | VERIFIED |
| BRA ruler | Frederick William, the Great Elector, age 28 | birth/death not on Wikidata (Frederick William of Brandenburg) | https://en.wikipedia.org/wiki/Frederick_William_of_Brandenburg ; https://www.wikidata.org/wiki/Q1463281 | UNVERIFIED |
| ELR ruler | Johann Philipp von Schönborn (Elector-Archbishop of Mainz), age 43 -> Johann Philipp von Schönborn (Elector-Archbishop of Mainz), age 42 | b. 1605-08-06, d. 1673-02-12; age at start 42 | https://en.wikipedia.org/wiki/Johann_Philipp_von_Schönborn ; https://www.wikidata.org/wiki/Q65766 | CORRECTED |
| HES ruler | Amalie Elisabeth of Hanau-Münzenberg (regent), age 46 | b. 1602-01-29, d. 1651-08-08; age at start 46 ; reign: 21 September 1637 – 5 October 1650 | https://en.wikipedia.org/wiki/Countess_Amalie_Elisabeth_of_Hanau-Münzenberg ; https://www.wikidata.org/wiki/Q272682 | VERIFIED |
| HES heir | William VI of Hesse-Kassel, age 19 | b. 1629-05-23, d. 1663-07-16; age at start 19 ; reign: 21 September 1637 –16 July 1663 | https://en.wikipedia.org/wiki/William_VI_of_Hesse-Kassel ; https://www.wikidata.org/wiki/Q702876 | VERIFIED |
| BSW ruler | Augustus the Younger of Brunswick-Wolfenbüttel, age 69 | b. 1579-04-10, d. 1666-09-17; age at start 69 ; reign: 11 August 1634 – 17 September 1666 | https://en.wikipedia.org/wiki/Augustus_II_of_Brunswick ; https://www.wikidata.org/wiki/Q61963 | VERIFIED |
| MEK ruler | Adolf Friedrich I of Mecklenburg-Schwerin, age 63 -> Adolf Friedrich I of Mecklenburg-Schwerin, age 59 | b. 1588-12-15, d. 1658-02-27; age at start 59 ; reign: 22 March 1592  27 February 1658(deposed by Albrecht von Wallenstein | https://en.wikipedia.org/wiki/Adolphus_Frederick_I ; https://www.wikidata.org/wiki/Q361663 | CORRECTED |
| WUR ruler | Eberhard III of Württemberg, age 34 -> Eberhard III of Württemberg, age 33 | b. 1614-12-16, d. 1674-07-02; age at start 33 ; reign: 18 July 1628 –  | https://en.wikipedia.org/wiki/Eberhard_III,_Duke_of_Württemberg ; https://www.wikidata.org/wiki/Q61362 | CORRECTED |
| SWI ruler | Tagsatzung (Federal Diet), envoy J. R. Wettstein of Basel, age 54 -> Tagsatzung (Federal Diet), envoy J. R. Wettstein of Basel, age 53 | b. 1594-10-27, d. 1666-04-12; age at start 53 | https://en.wikipedia.org/wiki/Johann_Rudolf_Wettstein ; https://www.wikidata.org/wiki/Q676457 | CORRECTED |
| SWE ruler | Christina of Sweden, age 21 | b. 1626-12-18, d. 1689-04-19; age at start 21 ; reign:  | https://en.wikipedia.org/wiki/Christina,_Queen_of_Sweden ; https://www.wikidata.org/wiki/Q52937 | VERIFIED |
| SWE heir | Charles Gustav of Palatinate-Zweibrücken, age 26 -> Charles Gustav of Palatinate-Zweibrücken, age 25 | b. 1622-11-08, d. 1660-02-13; age at start 25 ; reign: 6 June 1654 – 13 February 1660 | https://en.wikipedia.org/wiki/Charles_X_Gustav ; https://www.wikidata.org/wiki/Q52936 | CORRECTED |
| DEN ruler | Frederick III of Denmark, age 39 | b. 1609-03-18, d. 1670-02-09; age at start 39 ; reign: 6 July 1648 – 9 February 1670 | https://en.wikipedia.org/wiki/Frederick_III_of_Denmark ; https://www.wikidata.org/wiki/Q157812 | VERIFIED |
| DEN heir | Christian (the future Christian V), age 2 | b. 1646-04-15, d. 1699-08-25; age at start 2 ; reign: 9 February 1670 – 25 August 1699 | https://en.wikipedia.org/wiki/Christian_V_of_Denmark ; https://www.wikidata.org/wiki/Q157793 | VERIFIED |
| FRA ruler | Louis XIV (minor; Anne of Austria and Mazarin govern), age 9 | b. 1638-09-05, d. 1715-09-01; age at start 9 ; reign: 14 May 1643 – 1 September 1715 | https://en.wikipedia.org/wiki/Louis_XIV ; https://www.wikidata.org/wiki/Q7742 | VERIFIED |
| FRA heir | Philippe, Duke of Anjou, age 7 | b. 1640-09-21, d. 1701-06-09; age at start 7 | https://en.wikipedia.org/wiki/Philippe_I,_Duke_of_Orléans ; https://www.wikidata.org/wiki/Q296555 | VERIFIED |
| LOR ruler | Charles IV of Lorraine, age 44 | b. 1604-04-05, d. 1675-09-18; age at start 44 ; reign: 1 December 1625 – 19 January 1634 | https://en.wikipedia.org/wiki/Charles_IV_of_Lorraine ; https://www.wikidata.org/wiki/Q505101 | VERIFIED |
| NLD ruler | William II of Orange (Stadtholder), age 21 -> William II of Orange (Stadtholder), age 22 | b. 1626-05-27, d. 1650-11-06; age at start 22 ; reign: 14 March 1647 | https://en.wikipedia.org/wiki/William_II_of_Orange ; https://www.wikidata.org/wiki/Q311455 | CORRECTED |
| SPA ruler | Philip IV of Spain, age 43 | b. 1605-04-08, d. 1665-09-17; age at start 43 ; reign: 31 March 1621 –  | https://en.wikipedia.org/wiki/Philip_IV_of_Spain ; https://www.wikidata.org/wiki/Q691402 | VERIFIED |
| SPA heir | Maria Theresa of Spain, age 9 | b. 1638-09-10, d. 1683-07-30; age at start 9 ; reign: 9 June 1660 – 30 July 1683 | https://en.wikipedia.org/wiki/Maria_Theresa_of_Spain ; https://www.wikidata.org/wiki/Q152549 | VERIFIED |
| POR ruler | John IV of Portugal, age 44 | b. 1604-03-19, d. 1656-11-06; age at start 44 ; reign: 1 December 1640 – 6 November 1656 | https://en.wikipedia.org/wiki/John_IV_of_Portugal ; https://www.wikidata.org/wiki/Q1060796 | VERIFIED |
| POR heir | Teodósio, Prince of Brazil, age 13 -> Teodósio, Prince of Brazil, age 14 | b. 1634-02-08, d. 1653-05-15; age at start 14 | https://en.wikipedia.org/wiki/Teodósio,_Prince_of_Brazil ; https://www.wikidata.org/wiki/Q2574511 | CORRECTED |
| PAP ruler | Innocent X (Giovanni Battista Pamphili), age 74 | b. 1574-05-06, d. 1655-01-07; age at start 74 ; term_start: 15 September 1644 | https://en.wikipedia.org/wiki/Pope_Innocent_X ; https://www.wikidata.org/wiki/Q101266 | VERIFIED |
| VEN ruler | Francesco Molin (Doge), age 73 | b. 1575-04-21, d. 1655-02-27; age at start 73 | https://en.wikipedia.org/wiki/Francesco_Molin ; https://www.wikidata.org/wiki/Q648728 | VERIFIED |
| TUS ruler | Ferdinando II de' Medici, age 38 | b. 1610-06-14, d. 1670-05-23; age at start 38 ; reign:  | https://en.wikipedia.org/wiki/Ferdinando_II_de'_Medici ; https://www.wikidata.org/wiki/Q314558 | VERIFIED |
| SAV ruler | Charles Emmanuel II of Savoy (minor; Christine of France regent), age 13 -> Charles Emmanuel II of Savoy (minor; Christine of France regent), age 14 | b. 1634-06-20, d. 1675-06-12; age at start 14 ; reign: 4 October 1638 – 12 June 1675 | https://en.wikipedia.org/wiki/Charles_Emmanuel_II ; https://www.wikidata.org/wiki/Q355755 | CORRECTED |
| ENG ruler | Charles I (a prisoner of the Army), age 47 | b. 1600-11-19, d. 1649-01-30; age at start 47 ; reign: 27 March 1625– 30 January 1649 | https://en.wikipedia.org/wiki/Charles_I_of_England ; https://www.wikidata.org/wiki/Q81506 | VERIFIED |
| ENG heir | Oliver Cromwell (Lieutenant-General), age 49 | b. 1599-04-25, d. 1658-09-03; age at start 49 ; term_start: 16 December 1653 | https://en.wikipedia.org/wiki/Oliver_Cromwell ; https://www.wikidata.org/wiki/Q44279 | VERIFIED |
| SCO ruler | James Hamilton, Duke of Hamilton (Engager leader), age 42 | b. 1606-06-19, d. 1649-03-09; age at start 42 ; term_start: 1628 | https://en.wikipedia.org/wiki/James_Hamilton,_1st_Duke_of_Hamilton ; https://www.wikidata.org/wiki/Q336106 | VERIFIED |
| IRC ruler | Supreme Council of the Confederation, Owen Roe O'Neill commanding in Ulster, age 63 -> Supreme Council of the Confederation, Owen Roe O'Neill commanding in Ulster, age 58 | b. 1590, d. 1649-11-06; age at start 58 | https://en.wikipedia.org/wiki/Owen_Roe_O'Neill ; https://www.wikidata.org/wiki/Q2360966 | CORRECTED |
| POL ruler | Interrex Maciej Łubieński, Archbishop of Gniezno, age 76 | b. 1572, d. 1652; age at start 76 ; term_start: 1641 | https://en.wikipedia.org/wiki/Maciej_Łubieński ; https://www.wikidata.org/wiki/Q4110494 | VERIFIED |
| POL heir | John Casimir Vasa, age 39 | b. 1609-03-22, d. 1672-12-16; age at start 39 ; reign: November 1648 – 16 September 1668 | https://en.wikipedia.org/wiki/John_II_Casimir_Vasa ; https://www.wikidata.org/wiki/Q53452 | VERIFIED |
| HET ruler | Bohdan Khmelnytsky, age 52 | b. 1595, d. 1657-07-27; age at start 53 ; term_start: 30 January 1648 | https://en.wikipedia.org/wiki/Bohdan_Khmelnytsky ; https://www.wikidata.org/wiki/Q203808 | VERIFIED |
| CRI ruler | Islam III Giray, age 44 | b. 1604, d. 1654; age at start 44 ; reign: 1644–1654 | https://en.wikipedia.org/wiki/İslâm_III_Giray ; https://www.wikidata.org/wiki/Q344132 | VERIFIED |
| RUS ruler | Alexis I of Russia (boyar Morozov governs), age 19 | b. 1629-03-19, d. 1676-01-29; age at start 19 ; reign:  | https://en.wikipedia.org/wiki/Alexis_of_Russia ; https://www.wikidata.org/wiki/Q7731 | VERIFIED |
| TRA ruler | György I Rákóczi, age 55 | b. 1593-06-08, d. 1648-10-11; age at start 55 ; reign: 1630–1648 | https://en.wikipedia.org/wiki/George_I_Rákóczi ; https://www.wikidata.org/wiki/Q503196 | VERIFIED |
| TRA heir | György II Rákóczi, age 27 | b. 1621-01-30, d. 1660-06-07; age at start 27 ; reign: 11 October 1648–  | https://en.wikipedia.org/wiki/George_II_Rákóczi ; https://www.wikidata.org/wiki/Q195625 | VERIFIED |
| WAL ruler | Matei Basarab, age 68 | b. 1580, d. 1654-04-25; age at start 68 | https://en.wikipedia.org/wiki/Matei_Basarab ; https://www.wikidata.org/wiki/Q719546 | VERIFIED |
| MOL ruler | Vasile Lupu, age 53 | b. 1595, d. 1661; age at start 53 | https://en.wikipedia.org/wiki/Vasile_Lupu ; https://www.wikidata.org/wiki/Q220653 | VERIFIED |
| OTT ruler | Ibrahim I, age 33 -> Ibrahim I, age 32 | b. 1615-11-05, d. 1648-08-18; age at start 32 ; reign: 9 February 1640 –  | https://en.wikipedia.org/wiki/Ibrahim_of_the_Ottoman_Empire ; https://www.wikidata.org/wiki/Q168776 | CORRECTED |
| OTT heir | Mehmed IV, age 5 -> Mehmed IV, age 6 | b. 1642-01-02, d. 1693-01-06; age at start 6 ; reign: 8 August 1648 –  | https://en.wikipedia.org/wiki/Mehmed_IV ; https://www.wikidata.org/wiki/Q170514 | CORRECTED |
| TUN ruler | Hammuda Pasha (Bey of Tunis, approximate), age 55 | birth/death not on Wikidata (Hammuda Pasha) | https://en.wikipedia.org/wiki/Hammuda_Pasha | UNVERIFIED |
| YEM ruler | al-Mutawakkil Isma'il, age 38 | b. 1610, d. 1676; age at start 38 | https://en.wikipedia.org/wiki/Al-Mutawakkil_Isma'il ; https://www.wikidata.org/wiki/Q4702988 | VERIFIED |
| OMN ruler | Nasir ibn Murshid al-Ya'rubi, age 48 | birth/death not on Wikidata (Nasir bin Murshid al-Ya'rubi) | https://en.wikipedia.org/wiki/Nasir_bin_Murshid_al-Ya'rubi | UNVERIFIED |
| SAF ruler | Abbas II, age 15 -> Abbas II, age 14 | b. 1633-12-20, d. 1666-10-26; age at start 14 ; reign: 15 May 1642– 26 October 1666 | https://en.wikipedia.org/wiki/Abbas_II_of_Persia ; https://www.wikidata.org/wiki/Q287081 | CORRECTED |
| MUG ruler | Shah Jahan, age 56 | b. 1592-01-15, d. 1666-01-22; age at start 56 ; reign:  | https://en.wikipedia.org/wiki/Shah_Jahan ; https://www.wikidata.org/wiki/Q83672 | VERIFIED |
| MUG heir | Dara Shikoh, age 33 | b. 1615-03-20, d. 1659-08-30; age at start 33 ; reign: 1633 – 31 July 1658 | https://en.wikipedia.org/wiki/Dara_Shikoh ; https://www.wikidata.org/wiki/Q604647 | VERIFIED |
| BIJ ruler | Muhammad Adil Shah, age 34 | birth/death not on Wikidata (Muhammad Adil Shah) | https://en.wikipedia.org/wiki/Muhammad_Adil_Shah ; https://www.wikidata.org/wiki/Q92784404 | UNVERIFIED |
| VIJ ruler | Sriranga III of Vijayanagara (nominal) and Tirumala Nayak, age 45 | birth/death not on Wikidata (Sriranga III) ; reign: 29 October 1642 | https://en.wikipedia.org/wiki/Sriranga_III ; https://www.wikidata.org/wiki/Q3535867 | UNVERIFIED |
| BUK ruler | Abd al-Aziz Khan, age 34 | birth/death not on Wikidata (Abdu'l-Aziz Khan) | https://en.wikipedia.org/wiki/Abdu'l-Aziz_Khan ; https://www.wikidata.org/wiki/Q112796677 | UNVERIFIED |
| KHV ruler | Abu'l-Ghazi Bahadur Khan, age 45 | birth/death not on Wikidata (Abu'l-Ghazi Bahadur) | https://en.wikipedia.org/wiki/Abu'l-Ghazi_Bahadur | UNVERIFIED |
| KAZ ruler | Jahangir Khan, age 50 | birth/death not on Wikidata (Jahangir Khan (Kazakh khan)) | https://en.wikipedia.org/wiki/Jahangir_Khan_(Kazakh_khan) | UNVERIFIED |
| DZU ruler | Erdeni Batur Khongtaiji, age 54 -> Erdeni Batur Khongtaiji, age 48 | b. 1600, d. 1653; age at start 48 ; reign: 1634–1653 | https://en.wikipedia.org/wiki/Erdeni_Batur ; https://www.wikidata.org/wiki/Q743749 | CORRECTED |
| TIB ruler | Güshi Khan (with the 5th Dalai Lama), age 66 | b. 1582, d. 1655; age at start 66 ; reign: 1642-1655 | https://en.wikipedia.org/wiki/Güshi_Khan ; https://www.wikidata.org/wiki/Q1333775 | VERIFIED |
| QNG ruler | Shunzhi Emperor (regent Dorgon governs), age 9 -> Shunzhi Emperor (regent Dorgon governs), age 10 | b. 1638-03-15, d. 1661-02-05; age at start 10 ; reign: 8 October 1643 – 5 February 1661( | https://en.wikipedia.org/wiki/Shunzhi_Emperor ; https://www.wikidata.org/wiki/Q310453 | CORRECTED |
| SMG ruler | Yongli Emperor (Zhu Youlang), age 25 | b. 1623, d. 1662; age at start 25 ; reign: 24 December 1646 – 1 June 1662 | https://en.wikipedia.org/wiki/Yongli_Emperor ; https://www.wikidata.org/wiki/Q1326844 | VERIFIED |
| TKG ruler | Tokugawa Iemitsu, age 44 -> Tokugawa Iemitsu, age 43 | b. 1604-08-12, d. 1651-06-08; age at start 43 ; term_start: 23 August 1623 | https://en.wikipedia.org/wiki/Tokugawa_Iemitsu ; https://www.wikidata.org/wiki/Q314481 | CORRECTED |
| TKG heir | Tokugawa Ietsuna, age 7 -> Tokugawa Ietsuna, age 6 | b. 1641-09-07, d. 1680-06-04; age at start 6 | https://en.wikipedia.org/wiki/Tokugawa_Ietsuna ; https://www.wikidata.org/wiki/Q323422 | CORRECTED |
| KOR ruler | Injo of Joseon, age 52 | b. 1595-11-07, d. 1649-05-08; age at start 52 ; reign: 13 April 1623 – 17 June 1649 | https://en.wikipedia.org/wiki/Injo_of_Joseon ; https://www.wikidata.org/wiki/Q484453 | VERIFIED |
| KOR heir | Hyojong (Prince Bongnim), age 29 | b. 1619-05-22, d. 1659-05-04; age at start 29 ; reign: 17 June 1649 – 23 June 1659 | https://en.wikipedia.org/wiki/Hyojong_of_Joseon ; https://www.wikidata.org/wiki/Q484446 | VERIFIED |
| AYU ruler | Prasat Thong, age 49 | b. 1600, d. 1655-08-08; age at start 48 ; reign: 1629 | https://en.wikipedia.org/wiki/Prasat_Thong ; https://www.wikidata.org/wiki/Q882997 | VERIFIED |
| TOU ruler | Pindale Min, age 40 (as ruler) | July 1648 ruler is Thalun (r. 1629 - 27 Aug 1648); Pindale Min acceded 27 Aug 1648 (per en.wikipedia), so now heir; Thalun age 64 approximate (no birth on Wikidata) | https://en.wikipedia.org/wiki/Pindale_Min ; https://www.wikidata.org/wiki/Q3388649 | CORRECTED |
| KHM ruler | Ramathipadi I (Ponhea Chan), age 21 -> Ramathipadi I (Ponhea Chan), age 28 | b. 1620, d. 1659; age at start 28 ; reign: 1642–1658 | https://en.wikipedia.org/wiki/Ramathipadi_I ; https://www.wikidata.org/wiki/Q3418379 | CORRECTED |
| LAN ruler | Sulinya Vongsa, age 30 | b. 1618, d. 1694; age at start 30 ; reign: 1637–1694 | https://en.wikipedia.org/wiki/Sourigna_Vongsa ; https://www.wikidata.org/wiki/Q888712 | VERIFIED |
| TRI ruler | Trịnh Tráng, age 71 -> Trịnh Tráng, age 70 | b. 1577-08-06, d. 1654-05-28; age at start 70 ; reign: 16231657 | https://en.wikipedia.org/wiki/Trịnh_Tráng ; https://www.wikidata.org/wiki/Q10829888 | CORRECTED |
| NGU ruler | Nguyễn Phúc Tần, age 28 | b. 1620-07-18, d. 1687-04-30; age at start 28 ; reign: 1648–1687 | https://en.wikipedia.org/wiki/Nguyễn_Phúc_Tần ; https://www.wikidata.org/wiki/Q7022929 | VERIFIED |
| MAT ruler | Amangkurat I, age 29 | b. 1619, d. 1677; age at start 29 ; reign: 1646 – 1677 | https://en.wikipedia.org/wiki/Amangkurat_I_of_Mataram ; https://www.wikidata.org/wiki/Q2270649 | VERIFIED |
| ACE ruler | Safiatuddin Syah, age 36 | birth/death not on Wikidata (Safiatuddin of Aceh) | https://en.wikipedia.org/wiki/Safiatuddin_of_Aceh | UNVERIFIED |
| ETH ruler | Fasilides, age 40 -> Fasilides, age 44 | b. 1603-11-20, d. 1667-10-18; age at start 44 ; reign: 1632 – 18 October 1667 | https://en.wikipedia.org/wiki/Fasilides ; https://www.wikidata.org/wiki/Q642265 | CORRECTED |

### Historical events

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| wp_prague | Capture of the Lesser Town of Prague, 26 Jul 1648 (Theatrum Europaeum; Wilson, Europe's Tragedy; Parker, The Thirty Years' War) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Prague_(1648) | VERIFIED |
| wp_ibrahim | Deposition of Ibrahim I, 8 Aug 1648; accession of Mehmed IV (Naima; Faroqhi, The Ottoman Empire and the World Around It; Finkel, Osman's Dream) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Ibrahim_of_the_Ottoman_Empire | VERIFIED |
| wp_candia | Beginning of the Ottoman siege of Candia, 1648 (Setton, Venice, Austria and the Turks in the Seventeenth Century; Finkel, Osman's Dream) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Siege_of_Candia | VERIFIED |
| wp_lens | Battle of Lens, 20 Aug 1648 (Mazarin's and Condé's correspondence; Lynn, The Wars of Louis XIV; Wilson, Europe's Tragedy) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Lens | VERIFIED |
| wp_fronde | Day of the Barricades, 26-27 Aug 1648, and the declaration of Saint-Louis, 22 Oct 1648 (Mémoires of Cardinal de Retz; Kossmann/Moote, The Revolt of the Parlements) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Fronde | VERIFIED |
| wp_peace | Peace of Westphalia, Treaties of Münster and Osnabrück, 24 Oct 1648 (Instrumentum Pacis Osnabrugensis / Monasteriensis; Croxton, Westphalia: The Last Christian Peace; Wilson, Europe's Tragedy) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Peace_of_Westphalia | VERIFIED |
| wp_brandenburg | Instrumentum Pacis Osnabrugense, art. X-XI (Brandenburg compensation), Oct 1648 (Clark, Iron Kingdom; Wilson, Europe's Tragedy) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Peace_of_Westphalia | VERIFIED |
| wp_swiss | Wettstein at Münster; Instrumentum Pacis Osnabrugense art. VI (Swiss exemption), 1648 (Historisches Lexikon der Schweiz; Wilson, Europe's Tragedy) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Johann_Rudolf_Wettstein | VERIFIED |
| wp_pilyavtsi | Battle of Pyliavtsi, 21-23 Sep 1648 (Frost, The Oxford History of Poland-Lithuania I; Plokhy, The Gates of Europe; Subtelny, Ukraine: A History) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Pyliavtsi | VERIFIED |
| wp_poland_election | Election of John Casimir, 17 Nov 1648; coronation Jan 1649 (Frost, The Oxford History of Poland-Lithuania I; Davies, God's Playground) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/1648_Polish%E2%80%93Lithuanian_royal_election | VERIFIED |
| wp_ulozhenie | Zemsky Sobor of 1648-49 and the Sobornoye Ulozheniye, adopted 29 Jan 1649 (Hellie, Enserfment and Military Change in Muscovy; Kollmann, The Russian Empire 1450-1801) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Sobornoye_Ulozheniye | VERIFIED |
| wp_charles_trial | Pride's Purge, 6 Dec 1648; trial and execution of Charles I, 20-30 Jan 1649 (Gardiner, History of the Great Civil War; Kishlansky, A Monarchy Transformed) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Execution_of_Charles_I_of_England | VERIFIED |
| wp_luanda | Recapture of Luanda by Salvador Correia de Sá, 15-18 Aug 1648 (Boxer, Salvador de Sá and the Struggle for Brazil and Angola; Israel, The Dutch Republic) -> Recapture of Luanda by Salvador Correia de Sá, August 1648 (Dutch surrender 21 Aug in Wikipedia 'Angolan Wars'; other accounts 15-24 Aug) (Boxer, Salvador de Sá and the Struggle for Brazil and Angola; Israel, The Dutch Republic) | sources disagree on the day (15-24 Aug); month and actors confirmed | https://en.wikipedia.org/wiki/Recapture_of_Angola | CORRECTED |
| wp_kandahar | Safavid recapture of Kandahar, Dec 1648 - Feb 1649 (Jackson & Lockhart, The Cambridge History of Iran VI; Richards, The Mughal Empire) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Siege_of_Kandahar_(1648–1649) | VERIFIED |

### Polities, alliances, religion

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| relations: alliance ENG-NLD | alliance | no Anglo-Dutch alliance existed in 1648 (Parliament's England was not allied to the States General; treaty only 1654) | https://en.wikipedia.org/wiki/Anglo-Dutch_Wars | CORRECTED (removed) |
| relations: war SWE+FRA+HES vs HAB+BAV; FRA vs SPA+LOR; OTT vs VEN (Cretan War); SCO vs ENG (Second Civil War, invasion 8 Jul 1648); HET+CRI vs POL; QNG vs SMG | as listed | all in force in July 1648 (Thirty Years' War, Franco-Spanish War 1635-59, Cretan War 1645-69, Second English Civil War, Khmelnytsky Uprising from Jan 1648) | https://en.wikipedia.org/wiki/Peace_of_Westphalia | VERIFIED (from article text; not line-by-line) |
| relations: SPA-NLD truce | truce | Dutch-Spanish peace of Munster signed 30 Jan 1648, ratified 15 May 1648 (modelled as a long truce) | https://en.wikipedia.org/wiki/Peace_of_Mu%CC%88nster | UNVERIFIED |
| relations: FRA-NLD alliance | alliance | 1635 alliance formally broken by the Dutch separate peace of 1648; kept as a gameplay link | https://en.wikipedia.org/wiki/Eighty_Years%27_War | UNVERIFIED |
| religion/culture of major polities | catholic Habsburg/France/Spain; protestant Sweden/Denmark/Dutch/Saxony; orthodox Russia; sunni Ottoman; Ya'rubid Oman set 'sunni' | Ya'rubid Oman was Ibadi (the game has no Ibadi religion); others consistent with Wikipedia articles | https://en.wikipedia.org/wiki/Ya%27rubid_dynasty | VERIFIED (Oman: approximation noted) |
| Toungoo ruler | Pindale Min -> Thalun | Pindale Min acceded 27 Aug 1648, after the 1648-07 start | https://en.wikipedia.org/wiki/Pindale_Min | CORRECTED |
