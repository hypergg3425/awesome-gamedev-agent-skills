# Version 2.0 changelog (work completed so far — see VERSION_2_AUDIT.md §4 for what is NOT done)

## Verified real flags (workstream Y2)
* 77 polities now show their real flag/banner/arms picture from Wikimedia Commons (`assets/flags/`, <= 256 px PNG, 1.6 MB), found through Wikidata P41/P94 and the English Wikipedia infobox, licence-checked (public domain / CC0 / CC BY / CC BY-SA). Manifest `data/flags_sources.json`, attributions `docs/FLAG_CREDITS.md` and the Credits screen. 259 polities were searched and have nothing usable (`verified_absent`, with reasons). Pipeline in `tools/flags/verify/`, tests `t_flags_real`.

## Fog of war and army tokens (workstream O)
* New `VisionSystem` and Settings toggle "Fog of war" (default on): distant foreign armies, fleets, battles and sieges are hidden; see docs/FOG_OF_WAR.md.
* Army / fleet markers redrawn as heraldic banner shields with swords / ship icon, count badge, gold / green / red rims and zoom-dependent dots.
* Diplomacy panel shows foreign strength as an approximate range unless allied / vassal.

## Added
* Ads rework: banner removed; one interstitial every 5th campaign turn at a safe moment (persisted counter, 60 s minimum gap, preload, audio mute + pause restored, consent-gated), Google test ids everywhere except release exports; `t_ads` rewritten with a fake backend. See docs/ADMOB_SETUP.md.
* Interactive 12-step tutorial (EN/TR), skippable, replayable from Settings and the pause menu; `tutorial_done` is now a real setting.
* AI personalities `naval_trade` and `coalition_builder` (now 9 total, as documented) with distinct behaviour.
* Hotseat test suite; tutorial, AI-personality and ads-policy test suites.
* Real Android export pipeline run end to end: debug APK and release AAB (throw-away key) produced and statically inspected.
* AdMob: developer's app id in `project.godot`; production banner unit `ca-app-pub-1178249482215901/8669329404` used by release exports only; debug/editor builds always use Google's test unit; plugin pinned to v5.1.0.
* New documents: VERSION_2_AUDIT, HISTORICAL_SOURCES, MOBILE_DEVICE_TEST_REPORT, AI_BALANCE_REPORT, PERFORMANCE_REPORT.

## Changed
* Technology start levels capped at 3 (late scenarios started with every line maxed).
* Victory pacing: minimum turn 60 / ¼ of the campaign, hold counter starts after it, technological victory needs a 0.5-level lead, economic share 40 %.
* Android back button: closes panels / opens pause menu in a campaign, returns to the menu elsewhere, never quits mid-campaign.
* Province panel and sheets shrink instead of overflowing in Turkish; raw modifier keys replaced by labels; achievement toast wired; `crown` icon added.
* Export presets exclude plugin samples/docs.

## Fixed
* Audio shutdown leak (see audit #15). Stale victory test. Missing `victory_type` default. Missing `crown` icon.

## Reverted / not done
* (superseded) The earlier banner-only ad policy was replaced by interstitial-only advertising, see below.


## v2 integration (2026-11-28) — merged workstreams
* **Map:** extended 1062-province dataset (default), parents mapping, 337 rivers / 74 passes / 22 straits, 926 sea links; 15 map modes with legends; relief/coast/water shaders; markers; zoom tiers.
* **Scenarios:** 7 rebuilt with named polities (136 countries in the medieval ones), historical names layer, 3 new scenarios (1187, 1648, 1805), per-scenario source docs (docs/scenarios/*.md).
* **Simulation:** espionage, dynasties, factions/coups/civil wars, government mechanics, economy depth, 138 techs with era gating, 31 buildings.
* **Military/naval:** factor-based battle reports, commanders, 14 doctrines, 61 units, rivers/passes/weather, full naval layer.
* **UI:** responsive layout engine, HUD, menu, theme, gestures + long-press, animations, back-button chain, tutorial improvements, layout/interaction/regression tests.
* **Systems:** event effects/conditions extension, editor model API, atomic saves with healing, lifecycle autosave, hotseat seat persistence.
* **Integration fixes found by the merged test run:** trade payouts exceeded commerce (merchant-fleet bonus) → capped; AI bankrupted by food imports → guard; runtime-created countries lacked naval/doctrine fields → save/load divergence; corruption formula ignored province scale; override exclusions ("-id") now supported; GeoFeatures read the classic dir on the extended set; several test fixtures that depended on the old scenario layout were made robust.


## v2 mobile UI fixes (workstream Q)
* **Scale:** automatic touch density (`Layout.DENSITY`) - ~1.5x more content on phones; crisper icons (SVG scale 2 + mipmaps).
* **Scrolling:** `TouchScroll` - finger drag scrolls every list/sheet/dialog, also when it starts on a button; taps still press.
* **Ads:** 320 dp anchored adaptive banner (~50 dp); `UI.bottom_reserve()`; `ad_reserve` test flag.
* **HUD:** toolbar captions; treasury chip with separate net-per-turn (arrow, green/red); single toast layer.
* **Country select:** virtualised list with flag, name, government and rank, search, recommended first; new heraldic fallback flags.
* **Turkish:** "Kampanya" -> "Senaryo Modu" / "Yeni Senaryo" / "Senaryoyu başlat" (and related strings).

## Turkish audit (workstream X)
* **Ruler / heir / dynasty names** are now localized at display time: `Loc.person()` looks the canonical English string up in `data/names/person_tr.json` (built by `tools/names/person_tr.py`: titles from a title table, regnal numerals "II. Mehmed", epithets, "of Place", historical spellings such as "II. Kılıç Arslan", "Selahaddin Eyyubi", "Melikşah"; modern leaders "Cumhurbaşkanı Donald Trump", "Başbakan ...", "Kral ..."). Generated names (council / house / heir / claimant / "X the Bold") are composed through `NAME_*` keys and the epithet table.
* **Headings:** Cinzel draws lower case as small capitals with an undotted i, so Turkish `Title/Heading/Sub/Hero/InkHeading` labels are upper-cased with `Loc.upper()` (i -> İ, ı -> I).
* **Data fixes:** "İstihkâm Birlikleri", Turkish province spellings (Tekirdağ, Eskişehir, Balıkesir, Şanlıurfa, Diyarbakır, İstanbul), English fragments in Turkish province names, "Ormanlar Gölü", "Moravya Markgrafı", Seine-et-Marne / Quảng Nam spelling.
* **Tooling:** `tools/audit_turkish.py` (scanner), `tests/t_turkish.gd`.

## Terminology and Turkish grammar (workstream AB)
* **Glossary:** `docs/GLOSSARY.md` / `data/glossary.json` (98 concepts, EN + TR, banned synonyms) generated by `tools/glossary/glossary.py`; `tools/glossary/check.py` and `tests/t_terms.gd` fail on a banned synonym. TR decisions: Vasal (never tâbi/vassal), Egemen (overlord), Savaş gerekçesi, Savaş yorgunluğu, Kale seviyesi, İkmal, Bakım gideri, Casus (never ajan), Prestij (İtibar = reputation), Hükûmet, Öğretici.
* **Case suffixes:** `TrGrammar` (vowel harmony, d/t, n/y buffers, possessive compounds, apostrophe) behind `Loc.tr_suffix()` and `{name:gen|dat|acc|loc|abl}` placeholders in `Loc.tf()` / `Loc.fill()` / event text; the fixed-suffix event strings (`{country}'de`) were converted.
* **Generated names:** `Murad the Stern` -> `Sert Murad`, `Henry II` -> `II. Henry`, `Duke of X` -> `X Dükü`, scenario generals via `data/names/terms_tr.json`; battle report commander names, river / pass names are localised.
* **War names:** `TermNames.war_name` assembles `Greek–Turkish War` / `Yunan–Türk Savaşı` from 511 demonyms.
* **Formats:** Turkish number grouping and decimal comma, `Mn` / `B` abbreviations, `%12` percent placement (`Util.pct_n`), `M.Ö.` era suffix.
