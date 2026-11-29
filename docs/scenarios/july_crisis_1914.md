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
