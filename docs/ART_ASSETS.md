# IMPERIUM — Art assets

All images below are **original** and **script-generated** (Python 3, Pillow + numpy; no third-party art, fonts,
photos, stock or AI-image sources). Style follows `docs/ART_DIRECTION.md`: layered silhouettes, etched hatching,
paper grain and vignettes in the project palette. No text is rendered into any image.

Regenerate everything: `python3 tools/assets/gen_art.py` (or groups: `parchment vignette menu loading events badges ui icons`).

Generator modules (`tools/assets/`): `gen_art.py` (entry), `art_kit.py` (canvas, hatching, noise, scenery, galleon,
crown, figures), `art_backgrounds.py`, `art_events.py`, `art_ui.py`.
`assets/icon.svg` is a hand-written SVG (embedded as a literal in `art_ui.py` and written on render).

## Backgrounds (`assets/backgrounds/`)
| file | size | notes |
|---|---|---|
| menu_bg.png | 1920x1080 | sea-chart with crown cartouche, galleons, compass rose; left third kept calm/dark for buttons |
| loading_1.png … loading_4.png | 1280x720 | castle on hill at dusk; galleons at sea; army column crossing a bridge; walled city with towers |
| parchment.png | 512x512 | seamless tileable paper texture |
| vignette.png | 1024x1024 | RGBA radial navy vignette (transparent centre) |

## Event illustrations (`assets/illustrations/`, 960x540)
ev_famine, ev_plague, ev_uprising, ev_court, ev_battle, ev_trade, ev_storm, ev_fire, ev_church, ev_diplomacy,
ev_science, ev_coronation, ev_harbor, ev_mine, ev_generic (`.png`).

## Achievement badges (`assets/illustrations/`, 256x256, transparent outside circle)
ach_first_conquest, ach_great_diplomat, ach_economic_powerhouse, ach_military_supremacy, ach_world_conqueror,
ach_peaceful_expansion, ach_technological_pioneer, ach_survived_against_all_odds (`.png`).

## UI (`assets/ui/`)
| file | size | notes |
|---|---|---|
| panel_frame.png | 192x192 | gold frame on transparent, 48 px corners, uniform edges (9-patch margins 48) |
| divider.png | 512x24 | ornamental gold divider, faded ends |
| ribbon.png | 384x96 | burgundy title ribbon, no text |
| crown.png | 256x256 | gold crown emblem on transparent |
| logo_mark.png | 512x512 | crown over crossed sword and quill in a laurel ring, gold on navy disc |

## Launcher / store (`assets/`)
icon.svg (512, navy + gold crown), icon_foreground.png (432, adaptive foreground, safe-zone padded),
icon_background.png (432, textured navy), icon_512.png (512 store icon), splash.png (1080, logo on navy),
store_feature_graphic.png (1024x500).

## v2.0 additions (workstream F)
| asset | generator | notes |
|---|---|---|
| backgrounds/menu_twilight.png (1920x1080), menu_clouds.png (1024x256 RGBA, tileable) | `tools/assets/art_menu2.py` | main-menu key art (castle city, galleons, dusk sky); clouds drift in `MenuBackground` |
| icons: chevron_up/down/right, bell, more, pin, hourglass, sparkle, shield, eye, home, refresh, flag | `tools/assets/gen_icons_ext.py` | same 64px white-stroke style |
| Panel/button chrome | `scripts/ui/frame_style.gd` | procedural gradient + gold hairline + corner ornaments (no bitmap) |

## v2.1 additions (workstream H: flags + art)
| asset | generator | notes |
|---|---|---|
| Flags (data/flags.json, ~470 specs) | `tools/flags/*.py` -> `scripts/ui/flag_paint.gd` | historically grounded flags/banners/arms for all 946 scenario country entries; see `docs/FLAGS.md` (basis + confidence per flag). Renderer: `flag_raster.gd` (software scanline rasteriser, 3-4x supersampled), `flag_paint.gd` (spec ops), `flag_charges.gd` + `flag_charge_defs.gd` (~45 original vector charges), `flag_lib.gd` (library, legacy conversion, texture cache), `flag_view.gd` (control) |
| Flag gallery | `tests/ui_flag_gallery.tscn` | contact sheets of every flag at 108x72 and 46x31 (works headless) |
| Unit roundels (12) `illustrations/units/unit_<group>.png` 256x256 | `tools/assets/art_units.py` | spear, heavy_foot, musket, archer, light_cav, heavy_cav, elephant, artillery, engineer, galley, sail, steam; map unit id -> group in `data/unit_art.json`; `scripts/ui/unit_art.gd`; shown in the province recruit list |
| Ruler portraits | `scripts/ui/portrait_paint.gd`, `portrait_view.gd` | procedural, keyed by ruler name+dynasty+culture+government (crown/turban/hat, hair, beard, robe); shown in the Country sheet; not likenesses |
| Loading cover | `scripts/ui/menus/loading_screen.gd` | one of `backgrounds/loading_1..4.png` + 12 localized tips (`LOAD_TIP_n`) shown for ~1 s when a campaign starts |
| Store (assets/store/) | `tools/assets/art_store.py`, `make_store_shots.sh` | feature_graphic_1024x500.png (also assets/store_feature_graphic.png), icon_512.png, screenshot_1..8.png (1920x1080, real game renders via `tests/ui_shots.tscn`) |
| Icons refresh | `tools/assets/gen_icons_v3.py` | terrain_*, resources (gold food iron wood stone coal luxury), t_* branch icons redrawn as one family; ids unchanged. Run after gen_icons_ext.py is not needed (v3 rewrites the base set, then run gen_icons_ext.py) |
v2.2 (workstream M): building (b_*, 49), unit-class, material and tech-branch icons redrawn in one solid-silhouette style by `tools/assets/gen_icons_m.py` (see docs/ICONS.md); gallery `tests/ui_icon_gallery.tscn`; four new unit roundels (heli, missile, sub, carrier) in `art_units.py`. Earlier note:  flag art for the many generic polities is deliberately plain.

Modern/1914 additions: flags for `modern_world` (177) and `july_crisis_1914` (71) in `tools/flags/defs_modern.py` + `mapping_modern.py` (documented in docs/FLAGS.md; arms simplified, no inscriptions); unit roundels `unit_mech|tank|jet|destroyer.png`.
