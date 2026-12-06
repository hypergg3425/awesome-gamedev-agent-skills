# The Eve of Austerlitz (`austerlitz`, start September 1805)

Files: `data/scenarios/austerlitz.json`, `data/events/hist_austerlitz.json` (15 historical events), `data/events/random_austerlitz.json` (4 random events). 43 named polities; `province_names` carries 106 scenario-specific EN/TR names. Era 3, default player France, turn limit 160, territory victory at 10 %.

## Setting
September 1805: Napoleon has broken camp at Boulogne; Austria has invaded Bavaria; the Third Coalition (Britain, Austria, Russia, Sweden) is at war with France and its allies (Spain, Italy, Bavaria, Württemberg). Prussia is neutral and Naples has just signed a neutrality treaty with France. Elsewhere: the Serbian Uprising, Haiti's independence, the Wahhabi Emirate in the Hejaz, Muhammad Ali's rise in Egypt, the Russo-Persian war and the Second Maratha War.

## Documented vs estimated
Documented: rulers and birth years behind the ages (Napoleon 1769, Francis II 1768, Alexander I 1777, Frederick William III 1770, George III 1738, Selim III 1761, Fath-Ali Shah 1772, Gia Long 1762, Jefferson 1743, Ranjit Singh 1780, Dessalines c. 1758 ...), dynastic and alliance structure (e.g. Bavaria's treaty with France in Aug 1805), the Kingdom of Italy (May 1805), the annexation of Liguria (June 1805), the Batavian Republic under Schimmelpenninck (April 1805), the British protectorate over Shah Alam II, and the named commanders (Mack, Archduke Charles and John, Kutuzov, Buxhoeveden, Tsitsianov, Masséna, Mortier, Nelson, Gravina, Villeneuve, Lake, Moore, Abbas Mirza, Blücher, Brunswick).
Estimates: ability scores, treasuries, regiment counts, generals' tac/log/siege, stability, civ/military levels, opinion values, claims and objective thresholds; population and development are generated from modern geometry.

## Representation choices and limits
* Left-bank Rhineland and the Belgian regions are French; Hanover is French-occupied (they held it until Oct 1805; Prussia receives it in 1806 through diplomacy, not as a start holding).
* Austria includes Venetia and Dalmatia (lost at Pressburg) and Tyrol (lost to Bavaria); Pressburg's changes are not pre-applied (events cannot transfer provinces) but appear as `au_pressburg` decision and claims.
* Prussia holds Warsaw, Posen and West Prussia (Polish partitions); the Swedish Pomerania region is `deu_mecklenburg`.
* The East India Company is folded into the British state; Mysore is shown as British (it was a Company-protected princely state); Hyderabad, Nepal, Nassau, Baden, Hesse-Darmstadt, Ragusa, the Hanseatic cities and the Ionian Islands are not modelled.
* The Cape Colony is Batavian; `au_cape` models the January 1806 expedition.
* `chn_*` regions stand in for Qing China; Tibet and Xinjiang are Qing-held.
* Weakest data: the Algiers dey and the Ottoman Rumelian commander are unnamed or uncertain; the Prince Regent of Portugal's heir, the Mughal heir and some ages are approximate; native-state fallback covers sub-Saharan Africa and most of the Americas.
* Wars at start: the whole coalition is at war with the French camp from turn 0 (Russia and Sweden had not yet engaged; Britain and Spain were already at war), plus Russia-Persia, Serbia-Ottomans, Britain-Marathas, Ottomans-Wahhabis.

## Events
| id | window | scope | sources |
|---|---|---|---|
| au_boulogne | 1805-08 .. 12 | FRA | Chandler; Esdaile |
| au_ulm_fra / au_ulm_aut | 1805-08 .. 12 | FRA / AUT | Chandler; Rothenberg |
| au_trafalgar | 1805-08 .. 12 | GBR FRA SPA | Lavery; Adkin |
| au_vienna | 1805-08 .. 1806-01 | AUT | Chandler; Duffy |
| au_austerlitz | 1805-08 .. 1806-01 | FRA RUS AUT | Chandler; Duffy; Goetz |
| au_potsdam | 1805-09 .. 1806-06 | PRU | Clark; Sked |
| au_pressburg | 1805-10 .. 1806-06 | AUT FRA BAV WUR | Martens; Rothenberg |
| au_naples | 1805-09 .. 1806-06 | NAP | Davis; Esdaile |
| au_serbia | 1805-07 .. 1806-12 | SRB OTT | Ranke; Stavrianos |
| au_lewis_clark | 1805-09 .. 1806-09 | USA | Moulton; Ambrose |
| au_cape | 1805-09 .. 1806-03 | GBR NLD | Theal; Ross |
| au_pitt_dies | 1805-11 .. 1806-06 | GBR | Ehrman; Mori |
| au_confed_rhine | 1806-04 .. 12 | BAV WUR HES | Martens; Wilson |
| au_hre_end | 1806-04 .. 12 | AUT | Wilson; Rothenberg |
| au_rnd_subsidy, au_rnd_conscription, au_rnd_requisitions, au_rnd_privateers | random | various | n/a |

Dates used: Ulm capitulation 20 Oct, Trafalgar 21 Oct, Vienna occupied 13 Nov, Austerlitz 2 Dec, Pressburg 26 Dec 1805, Pitt's death 23 Jan 1806, Blaauwberg 8 Jan 1806, Confederation of the Rhine 12 Jul 1806, end of the Holy Roman Empire 6 Aug 1806.

## Sources
Access date 2026-11-23; no network page could be fetched during authoring, so dates and figures are from the author's knowledge of the works below and are best-effort, not re-verified.
* David G. Chandler, *The Campaigns of Napoleon* (Macmillan, 1966); Charles Esdaile, *Napoleon's Wars: An International History* (Allen Lane, 2007); Christopher Duffy, *Austerlitz 1805* (Cassell, 1977); Robert Goetz, *1805: Austerlitz* (Greenhill, 2005); Gunther Rothenberg, *The Art of Warfare in the Age of Napoleon* (Batsford, 1977) and *Napoleon's Great Adversaries* (Batsford, 1982). Published books.
* Christopher Clark, *Iron Kingdom* (2006); Peter H. Wilson, *The Holy Roman Empire: A Thousand Years of Europe's History* (Allen Lane, 2016); Alan Sked, *The Survival of the Habsburg Empire* (Longman, 1989). Published books.
* John Ehrman, *The Younger Pitt* (Constable, 1969-96); Roger Knight/Peter Lavery on Trafalgar (*Nelson's Navy*, Lavery, 1989; *The Trafalgar Companion*, Adkin, 2005).
* John A. Davis, *Naples and Napoleon* (Oxford, 2006); George McCall Theal, *History of South Africa* (public domain).
* Leopold von Ranke, *A History of Servia* (public domain); Leften Stavrianos, *The Balkans since 1453* (1958).
* *The Journals of the Lewis and Clark Expedition*, ed. Gary Moulton (Nebraska, 1983-2001); Stephen Ambrose, *Undaunted Courage* (1996).
* G. F. de Martens, *Recueil des traités* (public domain treaty texts).
* Province geometry: Natural Earth (public domain). Scenario text, Turkish translations and all numbers: original work for this project.


## Historical verification log (workstream L2, accessed 2026-12-05)

Method: `tools/verify_history2.py persons|events` (Wikidata birth/death dates, Wikipedia reign text and article introductions; Wikidata/Wikipedia CC0 / CC BY-SA 4.0). Ages are computed for the scenario start month; where a source gives only a birth year the age is +-1. Status: VERIFIED = matches source, CORRECTED = game data changed, UNVERIFIED = not confirmed. Data keys `verified`/`verified_on` are set on checked rulers and events; events also carry `reference_url`.

Coverage: persons {'VERIFIED': 38, 'UNVERIFIED': 2, 'CORRECTED': 19}; events {'CORRECTED': 2, 'VERIFIED': 13}; other items {'VERIFIED': 3, 'UNVERIFIED': 2}.

### Rulers and heirs

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| FRA ruler | Napoleon I, age 36 | b. 1769-08-15, d. 1821-05-05; age at start 36 ; reign: 18 May 1804 –  | https://en.wikipedia.org/wiki/Napoleon ; https://www.wikidata.org/wiki/Q517 | VERIFIED |
| FRA heir | Joseph Bonaparte, age 37 | b. 1768-01-07, d. 1844-07-28; age at start 37 ; reign:  | https://en.wikipedia.org/wiki/Joseph_Bonaparte ; https://www.wikidata.org/wiki/Q7726 | VERIFIED |
| ITA ruler | Eugène de Beauharnais, Viceroy for Napoleon, age 24 | b. 1781-09-03, d. 1824-02-21; age at start 24 ; reign: 5 June 1805 – 11 April 1814 | https://en.wikipedia.org/wiki/Eugène_de_Beauharnais ; https://www.wikidata.org/wiki/Q155545 | VERIFIED |
| ETR ruler | Charles Louis, age 6 -> 5 | Wikipedia title lookup failed; age 5 from author knowledge (b. 22 Dec 1799) NOT tool-verified | https://en.wikipedia.org/wiki/Charles_Louis,_Duke_of_Parma | UNVERIFIED |
| PAP ruler | Pius VII (Barnaba Chiaramonti), age 63 | b. 1742-08-14, d. 1823-08-20; age at start 63 ; term_start: 14 March 1800 | https://en.wikipedia.org/wiki/Pope_Pius_VII ; https://www.wikidata.org/wiki/Q124754 | VERIFIED |
| NAP ruler | Ferdinand IV of Naples (Maria Carolina counsels), age 54 | b. 1751-01-12, d. 1825-01-04; age at start 54 ; reign: 12 December 1816 –  | https://en.wikipedia.org/wiki/Ferdinand_I_of_the_Two_Sicilies ; https://www.wikidata.org/wiki/Q312325 | VERIFIED |
| NAP heir | Francis, Duke of Calabria, age 27 -> Francis, Duke of Calabria, age 28 | b. 1777-08-14, d. 1830-11-08; age at start 28 ; reign: 4 January 1825 –  | https://en.wikipedia.org/wiki/Francis_I_of_the_Two_Sicilies ; https://www.wikidata.org/wiki/Q312305 | CORRECTED |
| SAR ruler | Victor Emmanuel I of Sardinia, age 46 | b. 1759-07-24, d. 1824-01-10; age at start 46 ; reign: 4 June 1802 – 12 March 1821 | https://en.wikipedia.org/wiki/Victor_Emmanuel_I ; https://www.wikidata.org/wiki/Q175250 | VERIFIED |
| SPA ruler | Charles IV of Spain (Godoy governs), age 57 -> Charles IV of Spain (Godoy governs), age 56 | b. 1748-11-11, d. 1819-01-20; age at start 56 ; reign: 14 December 1788 –  | https://en.wikipedia.org/wiki/Charles_IV_of_Spain ; https://www.wikidata.org/wiki/Q183226 | CORRECTED |
| SPA heir | Ferdinand, Prince of Asturias, age 21 -> Ferdinand, Prince of Asturias, age 20 | b. 1784-10-14, d. 1833-09-29; age at start 20 ; reign: 11 December 1813 – 29 September 1833 | https://en.wikipedia.org/wiki/Ferdinand_VII ; https://www.wikidata.org/wiki/Q186256 | CORRECTED |
| POR ruler | John, Prince Regent of Portugal, age 38 | b. 1767-05-13, d. 1826-03-10; age at start 38 ; reign: 20 March 1816 –  | https://en.wikipedia.org/wiki/John_VI_of_Portugal ; https://www.wikidata.org/wiki/Q676301 | VERIFIED |
| POR heir | Pedro of Braganza, age 6 | b. 1798-10-12, d. 1834-09-24; age at start 6 ; reign: 12 October 1822– 7April 1831 | https://en.wikipedia.org/wiki/Pedro_I_of_Brazil ; https://www.wikidata.org/wiki/Q939 | VERIFIED |
| NLD ruler | Rutger Jan Schimmelpenninck (Grand Pensionary), age 44 -> Rutger Jan Schimmelpenninck (Grand Pensionary), age 43 | b. 1761-10-31, d. 1825-02-15; age at start 43 ; term_start: 29 April 1805 | https://en.wikipedia.org/wiki/Rutger_Jan_Schimmelpenninck ; https://www.wikidata.org/wiki/Q281640 | CORRECTED |
| BAV ruler | Maximilian IV Joseph of Bavaria, age 49 | b. 1756-05-27, d. 1825-10-13; age at start 49 ; reign: 1 January 1806 – 13 October 1825 | https://en.wikipedia.org/wiki/Maximilian_I_Joseph_of_Bavaria ; https://www.wikidata.org/wiki/Q44319 | VERIFIED |
| BAV heir | Ludwig of Bavaria, age 19 | b. 1786-08-25, d. 1868-02-29; age at start 19 ; reign: 13 October 1825 –   | https://en.wikipedia.org/wiki/Ludwig_I_of_Bavaria ; https://www.wikidata.org/wiki/Q44361 | VERIFIED |
| WUR ruler | Frederick II of Württemberg, age 51 -> Frederick II of Württemberg, age 50 | b. 1754-11-06, d. 1816-10-30; age at start 50 ; reign: 23 December 1797 – 30 October 1816 | https://en.wikipedia.org/wiki/Frederick_I_of_Württemberg ; https://www.wikidata.org/wiki/Q170179 | CORRECTED |
| WUR heir | William of Württemberg, age 24 | b. 1781-09-27, d. 1864-06-25; age at start 24 ; reign: 30 October 1816 | https://en.wikipedia.org/wiki/William_I_of_Württemberg ; https://www.wikidata.org/wiki/Q170398 | VERIFIED |
| HES ruler | William I of Hesse-Kassel, age 62 | b. 1743-06-03, d. 1821-02-27; age at start 62 ; reign: 15 May 1803 –28 August 1807 | https://en.wikipedia.org/wiki/William_I,_Elector_of_Hesse ; https://www.wikidata.org/wiki/Q506216 | VERIFIED |
| HES heir | William II of Hesse-Kassel, age 28 | b. 1777-07-28, d. 1847-11-20; age at start 28 ; reign: 27 February 1821 – 20 November 1847 | https://en.wikipedia.org/wiki/William_II,_Elector_of_Hesse ; https://www.wikidata.org/wiki/Q543865 | VERIFIED |
| SAX ruler | Frederick Augustus III of Saxony, age 55 -> Frederick Augustus III of Saxony, age 54 | b. 1750-12-23, d. 1827-05-05; age at start 54 ; reign: 20 December 1806 –  | https://en.wikipedia.org/wiki/Frederick_Augustus_I_of_Saxony ; https://www.wikidata.org/wiki/Q53444 | CORRECTED |
| PRU ruler | Frederick William III of Prussia, age 35 | b. 1770-08-03, d. 1840-06-07; age at start 35 ; reign: 16 November 1797 –  | https://en.wikipedia.org/wiki/Frederick_William_III ; https://www.wikidata.org/wiki/Q37134 | VERIFIED |
| PRU heir | Frederick William (IV), age 10 -> Frederick William (IV), age 9 | b. 1795-10-15, d. 1861-01-02; age at start 9 ; reign: 7 June 1840 – 2 January 1861 | https://en.wikipedia.org/wiki/Frederick_William_IV ; https://www.wikidata.org/wiki/Q57180 | CORRECTED |
| AUT ruler | Francis II (I of Austria), Holy Roman Emperor, age 37 | b. 1768-02-12, d. 1835-03-02; age at start 37 ; reign: 5 July 1792 – 6 August 1806 | https://en.wikipedia.org/wiki/Francis_II,_Holy_Roman_Emperor ; https://www.wikidata.org/wiki/Q130834 | VERIFIED |
| AUT heir | Ferdinand of Austria, age 12 | b. 1793-04-19, d. 1875-06-29; age at start 12 ; reign: 2 March 1835  | https://en.wikipedia.org/wiki/Ferdinand_I_of_Austria ; https://www.wikidata.org/wiki/Q183579 | VERIFIED |
| RUS ruler | Alexander I of Russia, age 28 -> Alexander I of Russia, age 27 | b. 1777-12-12, d. 1825-11-19; age at start 27 ; reign: 23 March 1801 –  | https://en.wikipedia.org/wiki/Alexander_I_of_Russia ; https://www.wikidata.org/wiki/Q15193 | CORRECTED |
| RUS heir | Constantine Pavlovich, age 26 | b. 1779-05-08, d. 1831-06-27; age at start 26 ; reign: 1815–1831 | https://en.wikipedia.org/wiki/Grand_Duke_Konstantin_Pavlovich_of_Russia ; https://www.wikidata.org/wiki/Q161106 | VERIFIED |
| GBR ruler | George III (William Pitt the Younger governs), age 67 | b. 1738-05-24, d. 1820-01-29; age at start 67 ; reign: 25 October 1760 | https://en.wikipedia.org/wiki/George_III ; https://www.wikidata.org/wiki/Q127318 | VERIFIED |
| GBR heir | George, Prince of Wales, age 43 | b. 1762-08-12, d. 1830-06-26; age at start 43 ; reign: 29 January 1820 –  | https://en.wikipedia.org/wiki/George_IV ; https://www.wikidata.org/wiki/Q130586 | VERIFIED |
| SWE ruler | Gustav IV Adolf, age 27 -> Gustav IV Adolf, age 26 | b. 1778-11-01, d. 1837-02-07; age at start 26 ; reign: 29 March 1792 – 29 March 1809 | https://en.wikipedia.org/wiki/Gustav_IV_Adolf ; https://www.wikidata.org/wiki/Q52929 | CORRECTED |
| SWE heir | Prince Gustav, age 6 -> Prince Gustav, age 5 | b. 1799-11-09, d. 1877-08-05; age at start 5 | https://en.wikipedia.org/wiki/Gustav,_Prince_of_Vasa ; https://www.wikidata.org/wiki/Q472635 | CORRECTED |
| DEN ruler | Frederick, Crown Prince and regent for Christian VII, age 37 | b. 1768-01-28, d. 1839-12-03; age at start 37 ; reign:  | https://en.wikipedia.org/wiki/Frederick_VI_of_Denmark ; https://www.wikidata.org/wiki/Q155002 | VERIFIED |
| OTT ruler | Selim III, age 44 -> Selim III, age 43 | b. 1761-12-24, d. 1808-07-29; age at start 43 ; reign: 7 April 1789  29 May 1807 | https://en.wikipedia.org/wiki/Selim_III ; https://www.wikidata.org/wiki/Q199633 | CORRECTED |
| OTT heir | Mustafa (future Mustafa IV), age 26 | b. 1779-09-08, d. 1808-11-17; age at start 26 ; reign: 29 May 1807  28 July 1808 | https://en.wikipedia.org/wiki/Mustafa_IV ; https://www.wikidata.org/wiki/Q199830 | VERIFIED |
| SRB ruler | Karađorđe Petrović, age 37 -> Karađorđe Petrović, age 36 | b. 1768-11-03, d. 1817-07-14; age at start 36 ; reign: 14 February 1804 – 3 October 1813 | https://en.wikipedia.org/wiki/Karađorđe ; https://www.wikidata.org/wiki/Q315172 | CORRECTED |
| MNE ruler | Petar I Petrović-Njegoš, age 57 -> Petar I Petrović-Njegoš, age 56 | b. 1749-04, d. 1830-10-18; age at start 56 ; term_start: 1784 | https://en.wikipedia.org/wiki/Petar_I_Petrović-Njegoš ; https://www.wikidata.org/wiki/Q523458 | CORRECTED |
| EGY ruler | Muhammad Ali Pasha, age 36 | b. 1769-03-04, d. 1849-08-02; age at start 36 ; term_start: 17 May 1805 | https://en.wikipedia.org/wiki/Muhammad_Ali_of_Egypt ; https://www.wikidata.org/wiki/Q182781 | VERIFIED |
| TRP ruler | Yusuf Karamanli, age 39 | b. 1766, d. 1838; age at start 39 | https://en.wikipedia.org/wiki/Yusuf_Karamanli ; https://www.wikidata.org/wiki/Q2622048 | VERIFIED |
| SAU ruler | Saud ibn Abd al-Aziz, age 57 | automatic lookup returned the 20th-century King Saud (wrong person); Saud the Great (r. 1803-1814) not verified | https://en.wikipedia.org/wiki/Saud_of_Saudi_Arabia ; https://www.wikidata.org/wiki/Q244206 | UNVERIFIED |
| OMN ruler | Said bin Sultan (under a regency), age 14 | b. 1791-06-08, d. 1856-10-19; age at start 14 ; reign: 1804 – 19 October 1856 | https://en.wikipedia.org/wiki/Said_bin_Sultan ; https://www.wikidata.org/wiki/Q506193 | VERIFIED |
| TUN ruler | Hammuda ibn Ali, age 46 -> Hammuda ibn Ali, age 45 | b. 1759-12-09, d. 1814-09-15; age at start 45 | https://en.wikipedia.org/wiki/Hammuda_ibn_Ali ; https://www.wikidata.org/wiki/Q1573956 | CORRECTED |
| MOR ruler | Sulayman of Morocco, age 39 | b. 1766, d. 1822-11-28; age at start 39 ; reign: 1792–1822 | https://en.wikipedia.org/wiki/Slimane_of_Morocco ; https://www.wikidata.org/wiki/Q1355038 | VERIFIED |
| QAJ ruler | Fath-Ali Shah Qajar, age 33 | b. 1772-08-05, d. 1834-10-23; age at start 33 ; reign: 17 June 1797 – 23 October 1834 | https://en.wikipedia.org/wiki/Fath-Ali_Shah_Qajar ; https://www.wikidata.org/wiki/Q175299 | VERIFIED |
| QAJ heir | Abbas Mirza, age 16 | b. 1789-08-20, d. 1833-10-25; age at start 16 ; reign: 20 March 1799 – 	25 October 1833 | https://en.wikipedia.org/wiki/Abbas_Mirza ; https://www.wikidata.org/wiki/Q80226 | VERIFIED |
| DUR ruler | Shah Shuja Durrani, age 20 -> Shah Shuja Durrani, age 19 | b. 1785-11-04, d. 1842-04-05; age at start 19 ; reign: 13 July 1803 – 3 May 1809 | https://en.wikipedia.org/wiki/Shuja_Shah_Durrani ; https://www.wikidata.org/wiki/Q457944 | CORRECTED |
| SKH ruler | Ranjit Singh, age 25 -> Ranjit Singh, age 24 | b. 1780-11-13, d. 1839-06-27; age at start 24 ; reign: 12 April 1801 – 27 June 1839 | https://en.wikipedia.org/wiki/Ranjit_Singh ; https://www.wikidata.org/wiki/Q332620 | CORRECTED |
| MRT ruler | Baji Rao II (Peshwa), with Yashwant Rao Holkar in arms, age 30 | b. 1775, d. 1851-01-28; age at start 30 ; term_start: 6 December 1796 | https://en.wikipedia.org/wiki/Baji_Rao_II ; https://www.wikidata.org/wiki/Q4848887 | VERIFIED |
| MUG ruler | Shah Alam II (blind, at Delhi), age 77 | b. 1728-06-25, d. 1806-11-19; age at start 77 ; reign: 10 October 1760 –  | https://en.wikipedia.org/wiki/Shah_Alam_II ; https://www.wikidata.org/wiki/Q719449 | VERIFIED |
| MUG heir | Akbar Shah II, age 46 -> Akbar Shah II, age 45 | b. 1760-04-22, d. 1837-09-28; age at start 45 ; reign:  | https://en.wikipedia.org/wiki/Akbar_II ; https://www.wikidata.org/wiki/Q2091579 | CORRECTED |
| QNG ruler | Jiaqing Emperor, age 45 -> Jiaqing Emperor, age 44 | b. 1760-11-13, d. 1820-09-02; age at start 44 ; reign: 9 February 1796 – 2 September 1820( | https://en.wikipedia.org/wiki/Jiaqing_Emperor ; https://www.wikidata.org/wiki/Q333178 | CORRECTED |
| QNG heir | Prince Minning, age 23 | b. 1782-09-16, d. 1850-02-25; age at start 23 ; reign: 3 October 1820 – 26 February 1850 | https://en.wikipedia.org/wiki/Daoguang_Emperor ; https://www.wikidata.org/wiki/Q334351 | VERIFIED |
| KOR ruler | Sunjo of Joseon (under a regency), age 15 | b. 1790-06-18, d. 1834-11-13; age at start 15 ; reign: 18 August 1800 – 13 December 1834 | https://en.wikipedia.org/wiki/Sunjo_of_Joseon ; https://www.wikidata.org/wiki/Q459964 | VERIFIED |
| JPN ruler | Tokugawa Ienari, age 32 -> Tokugawa Ienari, age 31 | b. 1773-11-18, d. 1841-03-22; age at start 31 ; term_start: 23 April 1787 | https://en.wikipedia.org/wiki/Tokugawa_Ienari ; https://www.wikidata.org/wiki/Q439717 | CORRECTED |
| SIA ruler | Rama I (Phutthayotfa Chulalok), age 68 | b. 1737-03-20, d. 1809-09-07; age at start 68 ; reign: 6 April 1782 –  | https://en.wikipedia.org/wiki/Rama_I ; https://www.wikidata.org/wiki/Q310992 | VERIFIED |
| SIA heir | Itsarasunthon (future Rama II), age 37 | b. 1768-02-24, d. 1824-07-21; age at start 37 ; reign: 7 September 1809 –  | https://en.wikipedia.org/wiki/Rama_II ; https://www.wikidata.org/wiki/Q319675 | VERIFIED |
| BUR ruler | Bodawpaya, age 60 | b. 1745-03-11, d. 1819-06-05; age at start 60 ; reign: 11 February 1782 – 5 June 1819 | https://en.wikipedia.org/wiki/Bodawpaya ; https://www.wikidata.org/wiki/Q796571 | VERIFIED |
| DAI ruler | Gia Long (Nguyễn Phúc Ánh), age 43 | b. 1762-02-08, d. 1820-02-03; age at start 43 ; reign: 1780–1802 | https://en.wikipedia.org/wiki/Gia_Long ; https://www.wikidata.org/wiki/Q210417 | VERIFIED |
| DAI heir | Nguyễn Phúc Đảm, age 14 | b. 1791-05-25, d. 1841-01-20; age at start 14 ; reign: 14 February 1820 – 15 February 1839 | https://en.wikipedia.org/wiki/Minh_Mạng ; https://www.wikidata.org/wiki/Q434419 | VERIFIED |
| USA ruler | Thomas Jefferson, age 62 | b. 1743-04-13, d. 1826-07-04; age at start 62 ; term_start: March 4, 1801 | https://en.wikipedia.org/wiki/Thomas_Jefferson ; https://www.wikidata.org/wiki/Q11812 | VERIFIED |
| HTI ruler | Jean-Jacques Dessalines, age 47 | b. 1758-09-20, d. 1806-10-17; age at start 47 ; reign: 22 September 1804 – 17 October 1806 | https://en.wikipedia.org/wiki/Jean-Jacques_Dessalines ; https://www.wikidata.org/wiki/Q212068 | VERIFIED |

### Historical events

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| au_boulogne | Napoleon's orders breaking up the camp of Boulogne, 26-29 Aug 1805 (Chandler, The Campaigns of Napoleon; Esdaile, Napoleon's Wars) -> Grande Armée leaves the Channel camps (Boulogne), orders of 26-29 Aug 1805; Wikipedia 'Trafalgar campaign' gives departure on 27 August (Chandler, The Campaigns of Napoleon; Esdaile, Napoleon's Wars) | departure 27 Aug per Wikipedia; 26-29 Aug orders from Chandler kept | https://en.wikipedia.org/wiki/Trafalgar_campaign | CORRECTED |
| au_ulm_fra | Ulm campaign and capitulation of Mack, 16-20 Oct 1805 (Chandler, The Campaigns of Napoleon; Rothenberg, The Art of Warfare in the Age of Napoleon) -> Ulm campaign, 25 Sep - 20 Oct 1805, and capitulation of Mack, 20 Oct 1805 (Chandler, The Campaigns of Napoleon; Rothenberg, The Art of Warfare in the Age of Napoleon) | Wikidata start 1805-09-25, end 1805-10-20; game gave 16-20 Oct (battle phase) | https://en.wikipedia.org/wiki/Ulm_campaign | CORRECTED |
| au_ulm_aut | Capitulation of Ulm, 20 Oct 1805 (Rothenberg, The Art of Warfare in the Age of Napoleon; Chandler, The Campaigns of Napoleon) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Ulm_campaign | VERIFIED |
| au_trafalgar | Battle of Trafalgar, 21 Oct 1805 (Nelson's memoranda; Lavery, Nelson's Navy; Adkin, The Trafalgar Companion) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Trafalgar | VERIFIED |
| au_vienna | Occupation of Vienna, 13 Nov 1805, and the seizure of the Tabor bridge (Chandler, The Campaigns of Napoleon; Wilson/Duffy, Austerlitz 1805) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/War_of_the_Third_Coalition | VERIFIED |
| au_austerlitz | Battle of Austerlitz, 2 Dec 1805 (Chandler, The Campaigns of Napoleon; Duffy, Austerlitz 1805; Goetz, 1805: Austerlitz) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Austerlitz | VERIFIED |
| au_potsdam | Treaty of Potsdam, 3 Nov 1805; Treaty of Schönbrunn, 15 Dec 1805 (Clark, Iron Kingdom; Sked, The Survival of the Habsburg Empire; Esdaile, Napoleon's Wars) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Treaty_of_Potsdam_(1805) | VERIFIED |
| au_pressburg | Treaty of Pressburg, 26 Dec 1805 (Martens, Recueil des traités; Rothenberg, Napoleon's Great Adversaries; Sked, The Survival of the Habsburg Empire) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Peace_of_Pressburg_(1805) | VERIFIED |
| au_naples | Neapolitan-French neutrality convention, 21 Sep 1805; Anglo-Russian landing, Nov 1805; French invasion, Feb 1806 (Davis, Napoleon's Naples; Esdaile, Napoleon's Wars) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/War_of_the_Third_Coalition | VERIFIED |
| au_serbia | First Serbian Uprising, 1804-1813; Battle of Ivankovac, Aug 1805 (Ranke, A History of Servia; Stavrianos, The Balkans since 1453; Ćorović, Istorija srpskog naroda) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/First_Serbian_Uprising | VERIFIED |
| au_lewis_clark | Lewis and Clark Expedition; arrival at the Pacific, Nov 1805; return Sep 1806 (The Journals of the Lewis and Clark Expedition, ed. Moulton; Ambrose, Undaunted Courage) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Lewis_and_Clark_Expedition | VERIFIED |
| au_cape | Battle of Blaauwberg, 8 Jan 1806, and capitulation of Cape Town, 10 Jan 1806 (Theal, History of South Africa; Ross, The Cambridge History of South Africa) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Battle_of_Blaauwberg | VERIFIED |
| au_pitt_dies | Death of William Pitt, 23 Jan 1806; Ministry of All the Talents, Feb 1806 (Ehrman, The Younger Pitt; Mori, William Pitt and the French Revolution) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/William_Pitt_the_Younger | VERIFIED |
| au_confed_rhine | Act of the Confederation of the Rhine, 12 Jul 1806 (Martens, Recueil des traités; Wilson, The Holy Roman Empire: A Thousand Years of Europe's History) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Confederation_of_the_Rhine | VERIFIED |
| au_hre_end | Abdication of Francis II as Holy Roman Emperor, 6 Aug 1806 (Wilson, The Holy Roman Empire: A Thousand Years of Europe's History; Rothenberg, Napoleon's Great Adversaries) | date and actors match Wikipedia intro / Wikidata | https://en.wikipedia.org/wiki/Dissolution_of_the_Holy_Roman_Empire | VERIFIED |

### Polities, alliances, religion

| item | game value | verified value | source URL | status |
|---|---|---|---|---|
| relations: Third Coalition (AUT, RUS, GBR, SWE; NAP) | alliances GBR-RUS, GBR-AUT, AUT-RUS, GBR-SWE, GBR-NAP | Third Coalition formed Apr-Aug 1805 (Britain, Russia, Austria, Sweden, Naples); France allied with Spain, Bavaria, Wurttemberg, Italy, Batavian Republic | https://en.wikipedia.org/wiki/War_of_the_Third_Coalition | VERIFIED |
| relations: truce FRA-PRU / neutrality | truce | Prussia neutral until Potsdam 3 Nov 1805 | https://en.wikipedia.org/wiki/Treaty_of_Potsdam_(1805) | VERIFIED |
| relations: war OTT vs SAU (Hejaz) | war | Ottoman-Saudi conflict over Hejaz 1803-1813 (Saudis took Mecca 1803, Medina 1805) | https://en.wikipedia.org/wiki/Ottoman%E2%80%93Saudi_War_(1811%E2%80%931818) | UNVERIFIED |
| Austrian Emperor title | Francis II (I of Austria) | Francis II HRE; styled Emperor of Austria from 11 Aug 1804 | https://en.wikipedia.org/wiki/Francis_II,_Holy_Roman_Emperor | VERIFIED |
| Algiers / Swiss rulers | name uncertain | not resolved against a source | https://en.wikipedia.org/wiki/Regency_of_Algiers | UNVERIFIED |
