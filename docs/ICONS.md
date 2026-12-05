# IMPERIUM icon set

All icons are **original**, generated procedurally by `tools/assets/gen_icons.py`; no third-party artwork is used.
License: the project's own (same as the rest of IMPERIUM).

## Format

* `assets/icons/<id>.svg`, viewBox `0 0 64 64`, pure white `#ffffff` strokes/fills on transparent (tint in-engine).
* 4px stroke, round joins and caps, about 6px padding, one concept per icon (see `docs/ART_DIRECTION.md`).
* Religion icons are generic symbols (crosses, crescent, star, wheel, lotus, sun, gate); no people or sacred figures.

## v2.2 redesign (workstream M): landmark style for buildings, unit classes, resources and tech branches

`tools/assets/gen_icons_m.py` (run LAST) re-cuts 68 icons in one solid-silhouette style: all 49 building icons (`b_<id>`, the 31 base and 18 modern buildings), the
8 unit-class icons (`unit_<class>`), the 7 material icons (`gold food iron wood stone coal luxury`) and the 4 tech-branch icons (`t_*`).
Rules: a SOLID white silhouette with negative-space cut-outs (SVG `fill-rule="evenodd"`, every cut-out >= 4 px) for doors, windows and details; 4 px round strokes only
for thin structure (masts, rails, cranes, strings, wires), 2.5-3 px for fine detail; buildings stand on the shared ground line y=54; one distinct outer silhouette per id.
Still tintable pure-white-on-transparent 64x64 SVGs. UI glyphs (arrows, panels, diplomacy, terrain, religion, government, class icons) remain the line family.
Unit roundels (`assets/illustrations/units`, `tools/assets/art_units.py`) gained `heli`, `missile`, `sub`, `carrier` for the modern units.

Review sheet: `xvfb-run -a -s "-screen 0 1400x1000x24" godot --path . --rendering-driver opengl3 res://tests/ui_icon_gallery.tscn -- /tmp/icons [prefix,prefix]`
(64, 32 and 24 px, gold on navy, labelled; run `godot --headless --path . --import` first so changed SVGs are re-imported).

## Regenerating

```
cd tools/assets && python3 gen_icons.py && python3 gen_icons_ext.py && python3 gen_icons_v3.py && python3 gen_icons_m.py
```

Edit the per-icon functions in the scripts and re-run; later scripts override earlier ones (gen_icons_m.py wins for the ids it defines).

## Ids (212 unique icons)

### Resources / stats

`gold`, `food`, `manpower`, `iron`, `wood`, `stone`, `coal`, `luxury`, `prestige`, `admin`, `stability`, `legitimacy`, `inflation`, `debt`, `trade`, `research`, `population`, `income`, `expense`

### UI

`end_turn`, `menu`, `settings`, `save`, `load`, `close`, `back`, `next`, `plus`, `minus`, `check`, `cross`, `info`, `warning`, `lock`, `search`, `filter`, `map`, `zoom_in`, `zoom_out`, `mode_political`, `mode_terrain`, `mode_economic`, `mode_diplomatic`, `mode_military`, `mode_population`, `mode_supply`, `mode_trade`

### Panels

`country`, `economy`, `military`, `diplomacy`, `technology`, `construction`, `population`, `events`, `objectives`, `politics`, `history`, `statistics`, `achievements`, `editor`, `credits`, `language`, `sound`, `music`, `video`

### Military

`unit_infantry`, `unit_heavy_infantry`, `unit_archers`, `unit_cavalry`, `unit_heavy_cavalry`, `unit_artillery`, `unit_engineer`, `unit_naval`, `general`, `siege`, `battle`, `move`, `recruit`, `disband`, `merge`, `split`, `fort`

### Diplomacy

`war`, `peace`, `alliance`, `nap`, `defensive`, `access`, `trade_agreement`, `vassal`, `guarantee`, `gift`, `relations`, `sanction`, `coalition`, `embargo`, `transfer`, `assist`

### Terrain

`terrain_plains`, `terrain_hills`, `terrain_mountains`, `terrain_forest`, `terrain_desert`, `terrain_jungle`, `terrain_marsh`, `terrain_steppe`, `terrain_arctic`

### Buildings

`b_farm`, `b_market`, `b_workshop`, `b_mine`, `b_sawmill`, `b_port`, `b_trading_center`, `b_barracks`, `b_fort`, `b_arsenal`, `b_military_academy`, `b_government_office`, `b_court`, `b_tax_office`, `b_admin_center`, `b_road`, `b_bridge`, `b_canal`, `b_railway`, `b_university`, `b_hospital`, `b_cultural_institution`, `b_religious_building`, `b_granary`, `b_bank`, `b_stock_exchange`, `b_factory`, `b_post_office`, `b_intelligence_office`, `b_shipyard`, `b_gendarmerie`; modern: `b_power_plant`, `b_oil_refinery`, `b_highway`, `b_airport`, `b_container_port`, `b_telecom_hub`, `b_internet_exchange`, `b_financial_district`, `b_research_lab`, `b_tech_park`, `b_mechanised_base`, `b_air_base`, `b_missile_defense`, `b_nuclear_plant`, `b_modern_hospital`, `b_university_campus`, `b_industrial_park`, `b_renewable_park`

### Tech branches

`t_military`, `t_economic`, `t_administration`, `t_society`

### Governments

`g_absolute_monarchy`, `g_constitutional_monarchy`, `g_republic`, `g_merchant_republic`, `g_empire`, `g_tribal_confederation`, `g_theocracy`, `g_feudal_kingdom`, `g_military_government`

### Religions (abstract symbols only)

`r_catholic`, `r_orthodox`, `r_protestant`, `r_sunni`, `r_shia`, `r_jewish`, `r_buddhist`, `r_hindu`, `r_eastern_faiths`, `r_pagan`, `r_animist`, `r_tengri`, `r_shinto`, `r_secular`

### Classes

`c_nobility`, `c_merchants`, `c_peasants`, `c_clergy`, `c_artisans`, `c_military`
