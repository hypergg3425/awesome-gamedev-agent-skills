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

## R. Generic polity / region names replaced (workstream R)

Owner feedback: placeholder names such as "Amerika Halkları", "Güney Amerika Halkları", "Necid kabileleri" meant nothing. Method:
* `tools/names/rename_polities.py` rewrites scenario country names tag-by-tag to period-appropriate EN+TR names and refuses any result that still matches a GENERIC regex (e.g. "Peoples", "Tribes", "Halkları").
* The runtime native fallback (NAT_* countries) no longer uses a fixed name list: `tools/names/native_polities.py` generates `data/native_polities.json` (subregion or `*`, year window, lon/lat box; first match wins) and `scripts/systems/native_polities.gd` picks the entry. Zero `NAT_FB_*` neutral fallbacks remain on classic and extended maps (`tests/t_native_names.gd`).
* Names are approximate where attestation is regional (confederacies and chiefdoms named by their best-known members); date windows are approximate.
* Sources (accessed 2026-12): https://en.wikipedia.org/wiki/Indigenous_peoples_of_the_Americas , https://en.wikipedia.org/wiki/List_of_Native_American_tribes_and_ethnic_groups , https://en.wikipedia.org/wiki/Akan_people , https://en.wikipedia.org/wiki/Kingdom_of_Kongo , https://en.wikipedia.org/wiki/Emirate_of_Najd , https://en.wikipedia.org/wiki/Ainu_people , https://www.wikidata.org/ (labels, TR/EN). Britannica unreachable.

Before -> after (scenario, tag, before EN / TR, after EN / TR):

| scenario | tag | before | after |
|---|---|---|---|
| age_of_revolutions | PLN | Plains and Great Basin Peoples / Ova ve Büyük Havza Halkları | Plains and Great Basin nations (Lakota, Comanche, Shoshone) / Ovalar ve Büyük Havza ulusları (Lakota, Komançi, Şoşon) |
| age_of_revolutions | PAC | Pacific Coast Peoples / Pasifik Kıyısı Halkları | Pacific coast nations (Tlingit, Coast Salish, Chumash) / Pasifik kıyısı ulusları (Tlingit, Sahil Salişleri, Çumaş) |
| age_of_revolutions | ARC | Arctic and Subarctic Peoples / Kuzey Kutbu ve Alt Kutup Halkları | Inuit and Aleut nations / İnuit ve Aleut ulusları |
| age_of_revolutions | PNG | Papuan and Melanesian Peoples / Papua ve Melanezya Halkları | Papuan highland clans and Melanesian chiefdoms / Papua yayla klanları ve Melanezya reislikleri |
| age_of_revolutions | MCR | Micronesian and Polynesian Chiefdoms / Mikronezya ve Polinezya Reislikleri | Hawaiian, Tahitian and Tongan chiefdoms / Hawai, Tahiti ve Tonga reislikleri |
| age_of_revolutions | SHL | Hausa, Nupe and Savanna Peoples / Hausa, Nupe ve Savan Halkları | Hausa states (Kano, Katsina, Gobir), Nupe and Borgu / Hausa devletleri (Kano, Katsina, Gobir), Nupe ve Borgu |
| age_of_revolutions | GUL | Guinea Coast and Forest Peoples / Gine Kıyısı ve Orman Halkları | Akan, Fante, Ga and Ewe states of the Guinea coast / Gine kıyısının Akan, Fante, Ga ve Ewe devletleri |
| age_of_revolutions | CAF | Central African Forest and Savanna Peoples / Orta Afrika Orman ve Savan Halkları | Luba, Lunda, Kuba and Zande kingdoms / Luba, Lunda, Kuba ve Zande krallıkları |
| age_of_revolutions | SSD | Nilotic and Great Lakes Peoples / Nilotik ve Büyük Göller Halkları | Shilluk Kingdom and Dinka and Nuer pastoralists / Şilluk Krallığı ile Dinka ve Nuer çobanları |
| age_of_revolutions | SWH | Swahili Coast Towns and Eastern Bantu Peoples / Svahili Kıyı Kentleri ve Doğu Bantu Halkları | Swahili city-states (Mombasa, Lamu, Zanzibar) and Nyamwezi chiefdoms / Svahili şehir devletleri (Mombasa, Lamu, Zanzibar) ve Nyamwezi reislikleri |
| age_of_revolutions | SOMA | Somali and Afar Peoples (Horn of Africa) / Somali ve Afar Halkları (Afrika Boynuzu) | Somali and Afar clans (Horn of Africa) / Somali ve Afar klanları (Afrika Boynuzu) |
| age_of_revolutions | SAF | Southern African Peoples (Bantu, Khoikhoi and San) / Güney Afrika Halkları (Bantu, Khoykhoy ve San) | Khoikhoi, San, Xhosa and Sotho-Tswana chiefdoms / Khoykhoy, San, Xhosa ve Sotho-Tswana reislikleri |
| age_of_revolutions | MAO | Early Maori Settlers of Aotearoa / Aotearoa'nın İlk Maori Yerleşimcileri | Maori iwi of Aotearoa / Aotearoa'nın Maori iwileri |
| age_of_revolutions | HIM | Himalayan Valleys (Nepal and Bhutan) / Himalaya Vadileri (Nepal ve Bhutan) | Gorkha Kingdom and Himalayan valleys / Gorkha Krallığı ve Himalaya vadileri |
| early_modern | MSO | Mississippian and Southeastern Chiefdoms / Mississippi ve Güneydoğu Kabile Reislikleri | Mississippian chiefdoms (Coosa, Apalachee, Calusa) / Mississippi reislikleri (Coosa, Apalaçi, Kalusa) |
| early_modern | PUE | Ancestral Puebloan and Desert Farming Peoples / Atasal Pueblo ve Çöl Çiftçisi Halklar | Pueblo villages (Hopi, Zuni, Rio Grande) and Piman farmers / Pueblo köyleri (Hopi, Zuni, Rio Grande) ve Pima çiftçileri |
| early_modern | PLN | Plains and Great Basin Peoples / Ova ve Büyük Havza Halkları | Plains and Great Basin nations (Caddoan, Siouan, Shoshone) / Ovalar ve Büyük Havza ulusları (Kado, Siu, Şoşon) |
| early_modern | PAC | Pacific Coast Peoples / Pasifik Kıyısı Halkları | Pacific coast nations (Tlingit, Coast Salish, Chumash) / Pasifik kıyısı ulusları (Tlingit, Sahil Salişleri, Çumaş) |
| early_modern | WDL | Eastern Woodland Peoples (Algonquian and Iroquoian) / Doğu Ormanlık Halkları (Algonkin ve Irokua) | Haudenosaunee (Iroquois) Confederacy and Algonquian nations / Haudenosaunee (Irokua) Konfederasyonu ve Algonkin ulusları |
| early_modern | ARC | Arctic and Subarctic Peoples / Kuzey Kutbu ve Alt Kutup Halkları | Thule Inuit nations of the Arctic / Kuzey Kutbu'nun Thule İnuit ulusları |
| early_modern | ISM | Isthmian and Central American Chiefdoms / Orta Amerika ve İstmus Reislikleri | Isthmian chiefdoms (Chorotega, Nicoya, Cocle) / İstmus reislikleri (Çorotega, Nikoya, Koklé) |
| early_modern | TAI | Carib and Lucayan Peoples / Karip ve Lukaya Halkları | Taino chiefdoms (cacicazgos) of the Antilles / Antiller'in Taino reislikleri (kasikazgolar) |
| early_modern | AMZ | Amazonian and Orinoco Chiefdoms / Amazon ve Orinoko Reislikleri | Amazonian and Orinoco chiefdoms (Marajoara, Omagua) / Amazon ve Orinoko reislikleri (Marajoara, Omagua) |
| early_modern | TUP | Tupi-Guarani and Southern Cone Peoples / Tupi-Guarani ve Güney Koni Halkları | Tupi-Guarani, Charrua and Querandi nations / Tupi-Guarani, Çarrua ve Kerandi ulusları |
| early_modern | PTG | Mapuche and Patagonian Peoples / Mapuçe ve Patagonya Halkları | Mapuche (Wallmapu) and Tehuelche nations / Mapuçe (Wallmapu) ve Tehuelçe ulusları |
| early_modern | PNG | Papuan and Melanesian Peoples / Papua ve Melanezya Halkları | Papuan highland clans and Melanesian chiefdoms / Papua yayla klanları ve Melanezya reislikleri |
| early_modern | MCR | Micronesian and Polynesian Chiefdoms / Mikronezya ve Polinezya Reislikleri | Polynesian and Micronesian chiefdoms (Tu'i Tonga, Pohnpei, Hawai'i) / Polinezya ve Mikronezya reislikleri (Tu'i Tonga, Pohnpei, Hawai'i) |
| early_modern | PHI | Philippine Barangay Polities / Filipin Barangay Devletleri | Barangay polities (Tondo, Butuan, Cebu) / Barangay devletçikleri (Tondo, Butuan, Cebu) |
| early_modern | FMS | Austronesian Peoples of Taiwan / Tayvan Avustronezya Halkları | Formosan Austronesian nations (Siraya, Paiwan, Atayal) / Formosa Avustronezya ulusları (Siraya, Paiwan, Atayal) |
| early_modern | SHL | Hausa, Nupe and Savanna Peoples / Hausa, Nupe ve Savan Halkları | Hausa city-states (Kano, Katsina) and Nupe / Hausa şehir devletleri (Kano, Katsina) ve Nupe |
| early_modern | GUL | Guinea Coast and Forest Peoples / Gine Kıyısı ve Orman Halkları | Akan (Bono) and Guinea coast chiefdoms / Akan (Bono) ve Gine kıyısı reislikleri |
| early_modern | CAF | Central African Forest and Savanna Peoples / Orta Afrika Orman ve Savan Halkları | Kongo, Luba and Lunda chiefdoms (Congo basin) / Kongo, Luba ve Lunda reislikleri (Kongo havzası) |
| early_modern | SSD | Nilotic and Great Lakes Peoples / Nilotik ve Büyük Göller Halkları | Dinka, Nuer and Luo pastoralists / Dinka, Nuer ve Luo çobanları |
| early_modern | SWH | Swahili Coast Towns and Eastern Bantu Peoples / Svahili Kıyı Kentleri ve Doğu Bantu Halkları | Swahili city-states (Kilwa, Mombasa, Malindi) and Eastern Bantu chiefdoms / Svahili şehir devletleri (Kilwa, Mombasa, Malindi) ve Doğu Bantu reislikleri |
| early_modern | XSAF | Southern African Peoples (Bantu, Khoikhoi and San) / Güney Afrika Halkları (Bantu, Khoykhoy ve San) | Khoikhoi and San bands and Nguni chiefdoms / Khoykhoy ve San toplulukları ile Nguni reislikleri |
| early_modern | MAO | Early Maori Settlers of Aotearoa / Aotearoa'nın İlk Maori Yerleşimcileri | Maori iwi of Aotearoa / Aotearoa'nın Maori iwileri |
| early_modern | MDG | Peoples of Madagascar / Madagaskar Halkları | Malagasy chiefdoms and Swahili trading posts / Madagaskar reislikleri ve Svahili ticaret karakolları |
| early_modern | SIB | Peoples of Siberia and the Far East / Sibirya ve Uzak Doğu Halkları | Sakha (Yakut), Evenki and Paleo-Siberian tribes / Saha (Yakut), Evenki ve Paleo-Sibirya boyları |
| early_modern | HIM | Himalayan Valleys (Nepal and Bhutan) / Himalaya Vadileri (Nepal ve Bhutan) | Malla kingdoms of the Kathmandu valley and Himalayan valleys / Katmandu vadisinin Malla krallıkları ve Himalaya vadileri |
| early_modern | NJD | Bedouin Tribes of Arabia / Arabistan Bedevî Kabileleri | Najd tribes (Banu Tamim, Banu Kilab and Anazzah) / Necid kabileleri (Benî Temîm, Benî Kilâb ve Anaze) |
| fall_of_constantinople | SAM | Sami and Northern Finnic Peoples / Sami ve Kuzey Fin Halkları | Sapmi (Sami lands) / Sápmi (Sami toprakları) |
| fall_of_constantinople | MSO | Mississippian and Southeastern Chiefdoms / Mississippi ve Güneydoğu Kabile Reislikleri | Mississippian chiefdoms (Coosa, Apalachee, Calusa) / Mississippi reislikleri (Coosa, Apalaçi, Kalusa) |
| fall_of_constantinople | PUE | Ancestral Puebloan and Desert Farming Peoples / Atasal Pueblo ve Çöl Çiftçisi Halklar | Pueblo villages (Hopi, Zuni, Rio Grande) and Piman farmers / Pueblo köyleri (Hopi, Zuni, Rio Grande) ve Pima çiftçileri |
| fall_of_constantinople | PLN | Plains and Great Basin Peoples / Ova ve Büyük Havza Halkları | Plains and Great Basin nations (Caddoan, Siouan, Shoshone) / Ovalar ve Büyük Havza ulusları (Kado, Siu, Şoşon) |
| fall_of_constantinople | PAC | Pacific Coast Peoples / Pasifik Kıyısı Halkları | Pacific coast nations (Tlingit, Coast Salish, Chumash) / Pasifik kıyısı ulusları (Tlingit, Sahil Salişleri, Çumaş) |
| fall_of_constantinople | WDL | Eastern Woodland Peoples (Algonquian and Iroquoian) / Doğu Ormanlık Halkları (Algonkin ve Irokua) | Haudenosaunee (Iroquois) Confederacy and Algonquian nations / Haudenosaunee (Irokua) Konfederasyonu ve Algonkin ulusları |
| fall_of_constantinople | ARC | Arctic and Subarctic Peoples / Kuzey Kutbu ve Alt Kutup Halkları | Thule Inuit nations of the Arctic / Kuzey Kutbu'nun Thule İnuit ulusları |
| fall_of_constantinople | ISM | Isthmian and Central American Chiefdoms / Orta Amerika ve İstmus Reislikleri | Isthmian chiefdoms (Chorotega, Nicoya, Cocle) / İstmus reislikleri (Çorotega, Nikoya, Koklé) |
| fall_of_constantinople | TAI | Taino Chiefdoms (cacicazgos) / Taino Reislikleri (kasikazgolar) | Taino chiefdoms (cacicazgos) of the Antilles / Antiller'in Taino reislikleri (kasikazgolar) |
| fall_of_constantinople | AND | Andean Kingdoms and Chiefdoms / And Krallıkları ve Reislikleri | Andean kingdoms (Chimu, Chachapoya, Colla) / And krallıkları (Chimu, Çaçapoya, Kolla) |
| fall_of_constantinople | AMZ | Amazonian and Orinoco Chiefdoms / Amazon ve Orinoko Reislikleri | Amazonian and Orinoco chiefdoms (Marajoara, Omagua) / Amazon ve Orinoko reislikleri (Marajoara, Omagua) |
| fall_of_constantinople | TUP | Tupi-Guarani and Southern Cone Peoples / Tupi-Guarani ve Güney Koni Halkları | Tupi-Guarani, Charrua and Querandi nations / Tupi-Guarani, Çarrua ve Kerandi ulusları |
| fall_of_constantinople | PTG | Mapuche and Patagonian Peoples / Mapuçe ve Patagonya Halkları | Mapuche (Wallmapu) and Tehuelche nations / Mapuçe (Wallmapu) ve Tehuelçe ulusları |
| fall_of_constantinople | PNG | Papuan and Melanesian Peoples / Papua ve Melanezya Halkları | Papuan highland clans and Melanesian chiefdoms / Papua yayla klanları ve Melanezya reislikleri |
| fall_of_constantinople | MCR | Micronesian and Polynesian Chiefdoms / Mikronezya ve Polinezya Reislikleri | Polynesian and Micronesian chiefdoms (Tu'i Tonga, Pohnpei, Hawai'i) / Polinezya ve Mikronezya reislikleri (Tu'i Tonga, Pohnpei, Hawai'i) |
| fall_of_constantinople | PHI | Philippine Barangay Polities / Filipin Barangay Devletleri | Barangay polities (Tondo, Butuan, Cebu) / Barangay devletçikleri (Tondo, Butuan, Cebu) |
| fall_of_constantinople | FMS | Austronesian Peoples of Taiwan / Tayvan Avustronezya Halkları | Formosan Austronesian nations (Siraya, Paiwan, Atayal) / Formosa Avustronezya ulusları (Siraya, Paiwan, Atayal) |
| fall_of_constantinople | UNS | Uninhabited islands (placeholder) / Issız adalar (yer tutucu) | Uninhabited islands / Issız adalar |
| fall_of_constantinople | SHL | Hausa, Nupe and Savanna Peoples / Hausa, Nupe ve Savan Halkları | Hausa city-states (Kano, Katsina) and Nupe / Hausa şehir devletleri (Kano, Katsina) ve Nupe |
| fall_of_constantinople | GUL | Guinea Coast and Forest Peoples / Gine Kıyısı ve Orman Halkları | Akan (Bono) and Guinea coast chiefdoms / Akan (Bono) ve Gine kıyısı reislikleri |
| fall_of_constantinople | CAF | Central African Forest and Savanna Peoples / Orta Afrika Orman ve Savan Halkları | Kongo, Luba and Lunda chiefdoms (Congo basin) / Kongo, Luba ve Lunda reislikleri (Kongo havzası) |
| fall_of_constantinople | SSD | Nilotic and Great Lakes Peoples / Nilotik ve Büyük Göller Halkları | Dinka, Nuer and Luo pastoralists / Dinka, Nuer ve Luo çobanları |
| fall_of_constantinople | SWH | Swahili Coast Towns and Eastern Bantu Peoples / Svahili Kıyı Kentleri ve Doğu Bantu Halkları | Swahili city-states (Kilwa, Mombasa, Malindi) and Eastern Bantu chiefdoms / Svahili şehir devletleri (Kilwa, Mombasa, Malindi) ve Doğu Bantu reislikleri |
| fall_of_constantinople | SAF | Southern African Peoples (Bantu, Khoikhoi and San) / Güney Afrika Halkları (Bantu, Khoykhoy ve San) | Khoikhoi and San bands and Nguni chiefdoms / Khoykhoy ve San toplulukları ile Nguni reislikleri |
| fall_of_constantinople | MAO | Early Maori Settlers of Aotearoa / Aotearoa'nın İlk Maori Yerleşimcileri | Maori iwi of Aotearoa / Aotearoa'nın Maori iwileri |
| fall_of_constantinople | MDG | Peoples of Madagascar / Madagaskar Halkları | Malagasy chiefdoms and Swahili trading posts / Madagaskar reislikleri ve Svahili ticaret karakolları |
| fall_of_constantinople | SIB | Peoples of Siberia and the Far East / Sibirya ve Uzak Doğu Halkları | Sakha (Yakut), Evenki and Paleo-Siberian tribes / Saha (Yakut), Evenki ve Paleo-Sibirya boyları |
| fall_of_constantinople | HIM | Himalayan Valleys (Nepal and Bhutan) / Himalaya Vadileri (Nepal ve Bhutan) | Malla kingdoms of the Kathmandu valley and Himalayan valleys / Katmandu vadisinin Malla krallıkları ve Himalaya vadileri |
| fall_of_constantinople | NJD | Bedouin Tribes of Arabia / Arabistan Bedevî Kabileleri | Najd tribes (Banu Tamim, Banu Kilab and Anazzah) / Necid kabileleri (Benî Temîm, Benî Kilâb ve Anaze) |
| fall_of_constantinople | NIL | Nubian and Nilotic Peoples / Nubya ve Nilotik Halklar | Dotawo (late Makuria) and Nilotic pastoralists / Dotavo (geç Makurya) ve Nilotik çobanlar |
| hundred_years_war | MSO | Mississippian and Southeastern Chiefdoms / Mississippi ve Güneydoğu Kabile Reislikleri | Late Mississippian chiefdoms (Moundville, Etowah, Cahokia remnants) / Geç Mississippi reislikleri (Moundville, Etowah, Cahokia kalıntıları) |
| hundred_years_war | PUE | Ancestral Puebloan and Desert Farming Peoples / Atasal Pueblo ve Çöl Çiftçisi Halklar | Pueblo villages (Hopi, Zuni, Rio Grande) and Piman farmers / Pueblo köyleri (Hopi, Zuni, Rio Grande) ve Pima çiftçileri |
| hundred_years_war | PLN | Plains and Great Basin Peoples / Ova ve Büyük Havza Halkları | Plains and Great Basin nations (Caddoan, Siouan, Shoshone) / Ovalar ve Büyük Havza ulusları (Kado, Siu, Şoşon) |
| hundred_years_war | PAC | Pacific Coast Peoples / Pasifik Kıyısı Halkları | Pacific coast nations (Tlingit, Coast Salish, Chumash) / Pasifik kıyısı ulusları (Tlingit, Sahil Salişleri, Çumaş) |
| hundred_years_war | WDL | Eastern Woodland Peoples (Algonquian and Iroquoian) / Doğu Ormanlık Halkları (Algonkin ve Irokua) | Iroquoian and Algonquian nations of the Eastern Woodlands / Doğu Ormanlıklarının Irokua ve Algonkin ulusları |
| hundred_years_war | ARC | Arctic and Subarctic Peoples / Kuzey Kutbu ve Alt Kutup Halkları | Thule Inuit nations of the Arctic / Kuzey Kutbu'nun Thule İnuit ulusları |
| hundred_years_war | ISM | Isthmian and Central American Chiefdoms / Orta Amerika ve İstmus Reislikleri | Isthmian chiefdoms (Chorotega, Nicoya, Cocle) / İstmus reislikleri (Çorotega, Nikoya, Koklé) |
| hundred_years_war | TAI | Taino Chiefdoms (cacicazgos) / Taino Reislikleri (kasikazgolar) | Taino chiefdoms (cacicazgos) of the Antilles / Antiller'in Taino reislikleri (kasikazgolar) |
| hundred_years_war | AND | Andean Kingdoms and Chiefdoms / And Krallıkları ve Reislikleri | Andean kingdoms (Chimu, Chachapoya, Colla) / And krallıkları (Chimu, Çaçapoya, Kolla) |
| hundred_years_war | AMZ | Amazonian and Orinoco Chiefdoms / Amazon ve Orinoko Reislikleri | Amazonian and Orinoco chiefdoms (Marajoara, Omagua) / Amazon ve Orinoko reislikleri (Marajoara, Omagua) |
| hundred_years_war | TUP | Tupi-Guarani and Southern Cone Peoples / Tupi-Guarani ve Güney Koni Halkları | Tupi-Guarani, Charrua and Querandi nations / Tupi-Guarani, Çarrua ve Kerandi ulusları |
| hundred_years_war | PTG | Mapuche and Patagonian Peoples / Mapuçe ve Patagonya Halkları | Mapuche (Wallmapu) and Tehuelche nations / Mapuçe (Wallmapu) ve Tehuelçe ulusları |
| hundred_years_war | PNG | Papuan and Melanesian Peoples / Papua ve Melanezya Halkları | Papuan highland clans and Melanesian chiefdoms / Papua yayla klanları ve Melanezya reislikleri |
| hundred_years_war | MCR | Micronesian and Polynesian Chiefdoms / Mikronezya ve Polinezya Reislikleri | Polynesian and Micronesian chiefdoms (Tu'i Tonga, Pohnpei, Hawai'i) / Polinezya ve Mikronezya reislikleri (Tu'i Tonga, Pohnpei, Hawai'i) |
| hundred_years_war | PHI | Philippine Barangay Polities / Filipin Barangay Devletleri | Barangay polities (Tondo, Butuan, Cebu) / Barangay devletçikleri (Tondo, Butuan, Cebu) |
| hundred_years_war | FMS | Austronesian Peoples of Taiwan / Tayvan Avustronezya Halkları | Formosan Austronesian nations (Siraya, Paiwan, Atayal) / Formosa Avustronezya ulusları (Siraya, Paiwan, Atayal) |
| hundred_years_war | UNS | Uninhabited islands (placeholder) / Issız adalar (yer tutucu) | Uninhabited islands / Issız adalar |
| hundred_years_war | SHL | Hausa, Nupe and Savanna Peoples / Hausa, Nupe ve Savan Halkları | Hausa city-states (Kano, Katsina) and Nupe / Hausa şehir devletleri (Kano, Katsina) ve Nupe |
| hundred_years_war | GUL | Guinea Coast and Forest Peoples / Gine Kıyısı ve Orman Halkları | Akan (Bono) and Guinea coast chiefdoms / Akan (Bono) ve Gine kıyısı reislikleri |
| hundred_years_war | CAF | Central African Forest and Savanna Peoples / Orta Afrika Orman ve Savan Halkları | Kongo, Luba and Lunda chiefdoms (Congo basin) / Kongo, Luba ve Lunda reislikleri (Kongo havzası) |
| hundred_years_war | SSD | Nilotic and Great Lakes Peoples / Nilotik ve Büyük Göller Halkları | Dinka, Nuer and Luo pastoralists / Dinka, Nuer ve Luo çobanları |
| hundred_years_war | SWH | Swahili Coast Towns and Eastern Bantu Peoples / Svahili Kıyı Kentleri ve Doğu Bantu Halkları | Swahili city-states (Kilwa, Mombasa, Malindi) and Eastern Bantu chiefdoms / Svahili şehir devletleri (Kilwa, Mombasa, Malindi) ve Doğu Bantu reislikleri |
| hundred_years_war | SAF | Southern African Peoples (Bantu, Khoikhoi and San) / Güney Afrika Halkları (Bantu, Khoykhoy ve San) | Khoikhoi and San bands and Nguni chiefdoms / Khoykhoy ve San toplulukları ile Nguni reislikleri |
| hundred_years_war | MAO | Early Maori Settlers of Aotearoa / Aotearoa'nın İlk Maori Yerleşimcileri | Maori iwi of Aotearoa / Aotearoa'nın Maori iwileri |
| hundred_years_war | MDG | Peoples of Madagascar / Madagaskar Halkları | Malagasy chiefdoms and Swahili trading posts / Madagaskar reislikleri ve Svahili ticaret karakolları |
| hundred_years_war | SIB | Peoples of Siberia and the Far East / Sibirya ve Uzak Doğu Halkları | Sakha (Yakut), Evenki and Paleo-Siberian tribes / Saha (Yakut), Evenki ve Paleo-Sibirya boyları |
| hundred_years_war | HIM | Himalayan Valleys (Nepal and Bhutan) / Himalaya Vadileri (Nepal ve Bhutan) | Malla kingdoms of the Kathmandu valley and Himalayan valleys / Katmandu vadisinin Malla krallıkları ve Himalaya vadileri |
| hundred_years_war | NJD | Bedouin Tribes of Arabia / Arabistan Bedevî Kabileleri | Najd tribes (Banu Tamim, Banu Kilab and Anazzah) / Necid kabileleri (Benî Temîm, Benî Kilâb ve Anaze) |
| hundred_years_war | NIL | Nubian and Nilotic Peoples / Nubya ve Nilotik Halklar | Dotawo (late Makuria) and Nilotic pastoralists / Dotavo (geç Makurya) ve Nilotik çobanlar |
| hundred_years_war | SAM | Sami and Northern Finnic Peoples / Sami ve Kuzey Fin Halkları | Sapmi (Sami lands) / Sápmi (Sami toprakları) |
| industrial_era | PNG | Papuan and Melanesian Peoples / Papua ve Melanezya Halkları | Papuan highland clans and Melanesian chiefdoms / Papua yayla klanları ve Melanezya reislikleri |
| industrial_era | SHL | Hausa, Nupe and Savanna Peoples / Hausa, Nupe ve Savan Halkları | Hausa states (Kano, Katsina, Gobir), Nupe and Borgu / Hausa devletleri (Kano, Katsina, Gobir), Nupe ve Borgu |
| industrial_era | GUL | Guinea Coast and Forest Peoples / Gine Kıyısı ve Orman Halkları | Akan, Fante, Ga and Ewe states of the Guinea coast / Gine kıyısının Akan, Fante, Ga ve Ewe devletleri |
| industrial_era | CAF | Central African Forest and Savanna Peoples / Orta Afrika Orman ve Savan Halkları | Luba, Lunda, Kuba and Zande kingdoms / Luba, Lunda, Kuba ve Zande krallıkları |
| industrial_era | SWH | Swahili Coast Towns and Eastern Bantu Peoples / Svahili Kıyı Kentleri ve Doğu Bantu Halkları | Swahili city-states (Mombasa, Lamu, Zanzibar) and Nyamwezi chiefdoms / Svahili şehir devletleri (Mombasa, Lamu, Zanzibar) ve Nyamwezi reislikleri |
| industrial_era | SOMA | Somali and Afar Peoples (Horn of Africa) / Somali ve Afar Halkları (Afrika Boynuzu) | Somali and Afar clans (Horn of Africa) / Somali ve Afar klanları (Afrika Boynuzu) |
| industrial_era | SAF | Southern African Peoples (Bantu, Khoikhoi and San) / Güney Afrika Halkları (Bantu, Khoykhoy ve San) | Xhosa, Sotho-Tswana and Swazi chiefdoms / Xhosa, Sotho-Tswana ve Svazi reislikleri |
| industrial_era | HIM | Himalayan Valleys (Nepal and Bhutan) / Himalaya Vadileri (Nepal ve Bhutan) | Kingdom of Nepal and Druk Yul (Bhutan) / Nepal Krallığı ve Druk Yul (Butan) |
| medieval_europe | PMR | Pomeranian Tribes / Pomeranya Kabileleri | Pomeranian Slavs (Wolin and Szczecin) / Pomeranyalı Slavlar (Wolin ve Stettin) |
| medieval_europe | LTT | Lithuanian Tribes / Litvanya Kabileleri | Lithuanian lands (Aukstaitija and Samogitia) / Litvanya toprakları (Aukštaitija ve Žemaitija) |
| medieval_europe | FNN | Finnish and Karelian Tribes / Fin ve Karelya Kabileleri | Tavastian, Finnish and Karelian lands / Hämeli, Fin ve Karelya toprakları |
| medieval_europe | URL | Ugrian and Samoyed Tribes / Ugor ve Samoyed Kabileleri | Khanty, Mansi and Samoyed tribes / Hanti, Mansi ve Samoyed boyları |
| medieval_europe | SIB | Peoples of Siberia and the Far East / Sibirya ve Uzak Doğu Halkları | Samoyed, Evenki and Paleo-Siberian tribes / Samoyed, Evenki ve Paleo-Sibirya boyları |
| medieval_europe | NJD | Bedouin Tribes of Najd / Necid Bedevî Kabileleri | Najd tribes (Banu Kilab, Banu Uqayl and Banu Tamim) / Necid kabileleri (Benî Kilâb, Benî Ukayl ve Benî Temîm) |
| medieval_europe | NPL | Himalayan Valleys (Nepal and Bhutan) / Himalaya Vadileri (Nepal ve Bhutan) | Himalayan principalities (Khasa, Newar, Tibetan border lords) / Himalaya beylikleri (Khasa, Newar, Tibet sınır beyleri) |
| medieval_europe | MSO | Mississippian Chiefdoms (Cahokia and neighbours) / Mississippi Kabile Reislikleri (Cahokia ve komşuları) | Mississippian chiefdoms (Cahokia and neighbours) / Mississippi kültürü reislikleri (Cahokia ve komşuları) |
| medieval_europe | PUE | Ancestral Puebloan and Desert Farming Peoples / Atasal Pueblo ve Çöl Çiftçisi Halklar | Ancestral Puebloans and Hohokam (Chaco decline, Mesa Verde) / Atasal Pueblolar ve Hohokam (Chaco'nun gerileyişi, Mesa Verde) |
| medieval_europe | PLN | Plains and Great Basin Peoples / Ova ve Büyük Havza Halkları | Plains Village and Fremont farmers (Caddoan, Siouan) / Ova Köyü ve Fremont çiftçileri (Kado, Siu) |
| medieval_europe | PAC | Pacific Coast Peoples / Pasifik Kıyısı Halkları | Pacific coast nations (Tlingit, Coast Salish, Chumash) / Pasifik kıyısı ulusları (Tlingit, Sahil Salişleri, Çumaş) |
| medieval_europe | WDL | Eastern Woodland Peoples (Algonquian and Iroquoian) / Doğu Ormanlık Halkları (Algonkin ve Irokua) | Iroquoian and Algonquian nations of the Eastern Woodlands / Doğu Ormanlıklarının Irokua ve Algonkin ulusları |
| medieval_europe | ARC | Arctic and Subarctic Peoples (Thule Inuit and others) / Kuzey Kutbu ve Alt Kutup Halkları (Thule İnuitleri ve diğerleri) | Thule Inuit and Dorset remnants / Thule İnuitleri ve Dorset kalıntıları |
| medieval_europe | ISM | Isthmian and Central American Chiefdoms / Orta Amerika ve İstmus Reislikleri | Isthmian chiefdoms (Chorotega, Nicoya, Cocle) / İstmus reislikleri (Çorotega, Nikoya, Koklé) |
| medieval_europe | AND | Andean Kingdoms and Chiefdoms (Chimú and the post-Tiwanaku lands) / And Krallıkları ve Reislikleri (Chimu ve Tiwanaku sonrası topraklar) | Chimu and post-Tiwanaku Andean chiefdoms / Chimu ve Tiwanaku sonrası And reislikleri |
| medieval_europe | AMZ | Amazonian and Orinoco Chiefdoms / Amazon ve Orinoko Reislikleri | Amazonian and Orinoco chiefdoms (Marajoara, Omagua) / Amazon ve Orinoko reislikleri (Marajoara, Omagua) |
| medieval_europe | TUP | Tupi-Guarani and Southern Cone Peoples / Tupi-Guarani ve Güney Koni Halkları | Tupi-Guarani, Charrua and Querandi nations / Tupi-Guarani, Çarrua ve Kerandi ulusları |
| medieval_europe | PTG | Mapuche and Patagonian Peoples / Mapuçe ve Patagonya Halkları | Mapuche (Wallmapu) and Tehuelche nations / Mapuçe (Wallmapu) ve Tehuelçe ulusları |
| medieval_europe | PNG | Papuan and Melanesian Peoples / Papua ve Melanezya Halkları | Papuan highland clans and Melanesian chiefdoms / Papua yayla klanları ve Melanezya reislikleri |
| medieval_europe | MCR | Micronesian and Polynesian Chiefdoms / Mikronezya ve Polinezya Reislikleri | Polynesian and Micronesian chiefdoms (Tonga, Samoa, Pohnpei) / Polinezya ve Mikronezya reislikleri (Tonga, Samoa, Pohnpei) |
| medieval_europe | PHI | Philippine Barangay Polities (Tondo, Butuan, Cebu) / Filipin Barangay Devletleri (Tondo, Butuan, Cebu) | Barangay polities (Tondo, Butuan, Cebu) / Barangay devletçikleri (Tondo, Butuan, Cebu) |
| medieval_europe | FMS | Austronesian Peoples of Taiwan / Tayvan Avustronezya Halkları | Formosan Austronesian nations (Siraya, Paiwan, Atayal) / Formosa Avustronezya ulusları (Siraya, Paiwan, Atayal) |
| medieval_europe | UNS | Uninhabited islands (placeholder) / Issız adalar (yer tutucu) | Uninhabited islands / Issız adalar |
| medieval_europe | SHL | Hausa, Nupe and Savanna Peoples / Hausa, Nupe ve Savan Halkları | Hausa city-states and Nupe chiefdoms / Hausa şehir devletleri ve Nupe reislikleri |
| medieval_europe | GUL | Guinea Coast and Forest Peoples / Gine Kıyısı ve Orman Halkları | Akan and Guinea forest chiefdoms / Akan ve Gine ormanı reislikleri |
| medieval_europe | CAF | Central African Forest and Savanna Peoples / Orta Afrika Orman ve Savan Halkları | Bantu and Twa chiefdoms of the Congo basin / Kongo havzasının Bantu ve Tva reislikleri |
| medieval_europe | SSD | Nilotic Peoples of the Upper Nile / Yukarı Nil Nilotik Halkları | Dinka, Nuer and Shilluk pastoralists (Upper Nile) / Dinka, Nuer ve Şilluk çobanları (Yukarı Nil) |
| medieval_europe | SWH | Swahili Coast Towns and Eastern Bantu Peoples / Svahili Kıyı Kentleri ve Doğu Bantu Halkları | Swahili coast towns (Kilwa, Mombasa) and Eastern Bantu chiefdoms / Svahili kıyı kentleri (Kilwa, Mombasa) ve Doğu Bantu reislikleri |
| medieval_europe | SOMA | Somali and Afar Peoples (Horn of Africa) / Somali ve Afar Halkları (Afrika Boynuzu) | Somali and Afar clans (Horn of Africa) / Somali ve Afar klanları (Afrika Boynuzu) |
| medieval_europe | SAF | Southern African Peoples (Bantu, Khoikhoi and San) / Güney Afrika Halkları (Bantu, Khoykhoy ve San) | Khoikhoi, San and early Bantu farmers of southern Africa / Güney Afrika'nın Khoykhoy, San ve erken Bantu çiftçileri |
| medieval_europe | MDG | Peoples of Madagascar / Madagaskar Halkları | Early Malagasy chiefdoms / Erken Madagaskar reislikleri |
| age_of_revolutions | AIN | Ainu and Emishi Peoples of Ezo / Ezo Aynu ve Emişi Halkları | Ainu of Ezo (Hokkaido) / Ezo Aynuları (Hokkaido) |
| early_modern | AIN | Ainu and Emishi Peoples of Ezo / Ezo Aynu ve Emişi Halkları | Ainu of Ezo (Hokkaido) / Ezo Aynuları (Hokkaido) |
| fall_of_constantinople | AIN | Ainu and Emishi Peoples of Ezo / Ezo Aynu ve Emişi Halkları | Ainu of Ezo (Hokkaido) / Ezo Aynuları (Hokkaido) |
| hundred_years_war | AIN | Ainu and Emishi Peoples of Ezo / Ezo Aynu ve Emişi Halkları | Ainu of Ezo (Hokkaido) / Ezo Aynuları (Hokkaido) |
| medieval_europe | AIN | Ainu and Emishi Peoples of Ezo / Ezo Aynu ve Emişi Halkları | Emishi and Ainu of Ezo / Ezo'nun Emişi ve Aynuları |
