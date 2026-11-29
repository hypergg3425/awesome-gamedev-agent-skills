# Province, sea and scenario name audit (workstream J)

Tool: `python3 tools/audit_names.py [--out report.txt] [--set classic|extended|both]` (needs the Natural Earth layers in
`/tmp/claude-0/ne` + `/tmp/claude-0/ne3`; missing ones are downloaded from naturalearth.s3.amazonaws.com). Regression test: `tests/t_names.gd`.

## Method and authority
| check | source | what is verified |
|---|---|---|
| GEO | NE admin-1 (name, name_en, name_alt), populated places, admin-0, geography regions | every place token in the English name resolves to an NE feature that lies in / next to the province polygon (rebuilt from `geometry.bin`); `GEO-FAR` = more than 1 deg (places 2.5 deg) away |
| WEAK | NE admin-1 | soft signal: a name made of admin-1 units that cover < 35 % of the province |
| TR | NE `name_tr` (admin-1, places, admin-0) | our Turkish text contains the NE Turkish name (type words like Vilayeti/Oblastı removed) |
| STRUCT | rules | duplicates (EN, TR, map label), abbreviations / codes, English words in Turkish names, label (text before ` (`) <= 32 chars |
| SEA | NE marine polygons (name_en, name_tr) | label position inside the polygon of the same name; EN/TR names; coastal province -> sea zone is a sea whose polygon touches/is nearest to the province |
| SCEN | same gazetteer | scenario `province_names` tokens lie in the classic province they are attached to |
| LABEL/LATLON | geometry | label point inside the province, lat/lon not wrong for antimeridian provinces |

## What was wrong (before -> after, hard errors)
| rule | classic before/after | extended before/after |
|---|---|---|
| abbreviations (`Bosnia and Herz.`, `K.P.`, `Eq. Guinea` ...) | 9 -> 0 | 7 -> 0 |
| duplicate names / map labels | 6 -> 0 | 5 -> 0 |
| sea zone names wrong (Algiers on the Atlantic, Catalonia/Provence on the Bay of Biscay, Michigan on the Gulf of Mexico, Khuzestan on the Caspian ...) | 44 -> 0 | 71 -> 0 |
| sea TR differing from NE (`Kuzey Buz Denizi`, `Selebes`, `Botna`, `Okhotsk`) | 1 -> 0 | 4 -> 0 (accepted variants: Sarı Deniz, İyon Denizi) |
| wrong lat/lon of antimeridian provinces (Chukotka at 114E, Fiji) | 1 -> 0 | 2 -> 0 |
| over-long labels | 2 -> 0 | 1 -> 0 |

Root cause of most wrong classic names: auto-clustered provinces were named after the largest admin-1 unit of the cluster
(`chn_hunan` was mostly Hubei, `usa_california` was Nevada, `usa_colorado` was Kansas ..., `rus_maga_buryatdan` used a bad NE name).
`tools/map_names.py` now names a cluster only with units it really contains (one unit >= 60 %, else "A & B", else "A, B & C", else a compass
sector) and uses NE `name_en`/`name_tr` (with a few data-error fixes). 101 classic names changed. Ids are unchanged (an id is an internal key;
e.g. `usa_colorado` is the province named "Missouri" or "Colorado & Wyoming" depending on the set).
Scenario names are authored on classic ids; on the extended map `data/map600/name_layers.json` (tools/gen_name_layers.py) routes each name to the
child province(s) that contain the places it names (`MapUpgrade._remap_names`); 310 of 987 entries moved off the old core child.
Scenario typo fixed: `Yeni Foundland` -> `Newfoundland`.

## Hand-verified tokens
Historic / ambiguous tokens that NE cannot resolve (or resolves to a namesake elsewhere) are in `HAND_VERIFIED` in the audit script with the reasoning
(Aba, Maine, Susa, Kalinga, Galicia, Beira, Acre, Montréal = Shawbak ...). They were checked against the province geometry by hand.

## Residual doubt (honest list)
* **UNRESOLVED** (755 extended / 110 classic tokens): historical names (Arachosia, Vaspurakan, Tokharistan ...) are not in Natural Earth. They are
  authored regional names; nothing in NE verifies them except the modern places in the same name. Where a historical name was uncertain only the
  modern name is shown. They were not checked against historical atlases.
* **TR-DIFF** (190 extended / 30 classic): NE `name_tr` mixes transliterations (Şantung/Şandong, Orissa/Odişa, Kâbil/Kabil). Ours are accepted modern
  Turkish forms; they were reviewed by name, not mechanically corrected, except clear errors (Bahariye, Chin Tepeleri, Newfoundland, Batı Yeni Britanya).
* **SCEN-TR** (154): same transliteration differences inside scenario names. Scenario names for the date (e.g. `Rumeli`, `Outremer`) are
  plausible period names authored earlier; only their *location* is machine-checked, the *date* plausibility was reviewed by reading, not by a source.
* **WEAK** (63 extended / 50 classic): mostly names of cities whose NE admin-1 unit is tiny (Kuwait, Djibouti, Constantine) or Italian province-level units.
* Sea names: `Biskay Körfezi` follows NE/TDK (not "Biscay"); `Sarı Deniz` and `İyon Denizi` follow TDK / Turkish Wikipedia where NE differs.
* Names of refined regions in the Americas / Africa / Oceania / Siberia are compass parts of admin-1 units ("Northern Nunavut") or the largest populated
  place inside a Voronoi part ("Longreach Region"): correct by construction, but dull and not historical. The Voronoi frontiers are approximate.
