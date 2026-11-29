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
