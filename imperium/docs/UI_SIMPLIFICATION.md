# UI simplification (workstream AX)

Owner phone-test report: "too much detailed text; simplify the game a bit." Answer: progressive disclosure behind one setting, no data removed.

## Setting: Interface detail (Settings > Display)
`Settings.ui_detail` = `auto` (default) | `simple` | `normal` | `full`; `auto` resolves to Simple on touch devices and Normal on desktop (`UiDetail.level()`).
Changing it refreshes open panels. The open/closed state of every fold is remembered in `Settings.ui_open` (capped at 80 entries).

| Level | Meaning |
|---|---|
| Simple | headline numbers and actions; explanations, secondary rows and long prose sit behind `Info` / `More` / `Show details` |
| Normal | Simple plus the short explanations inline |
| Full | everything inline (the pre-2.7 content) |

Helper: `scripts/ui/ui_detail.gd` (`fold`, `note`, `prose`, `group_toggle` + `group_box` for lists of cards: ONE button per list, not one per card; toggles share one row per panel).

## What is folded at Simple
Settings (Performance / Developer / Privacy / About behind "More settings", hints behind Info); country overview (secondary state rows, modifier list), society (class wishes), government (feature bullets); doctrines (descriptions); goals and victory (descriptions, rewards); diplomacy (list limited to the 12 most relevant nations + "Show all (N)", secondary country rows); trade / credit / marriage / claims / movements / budget intros; battle report (animation blocks, terrain line, commanders, reasons and factor table behind "More"; verdict and strengths stay); event dialog (first sentences of the text, rest behind More; source and random-event note behind Source); advisor chip (headline only); scenario select (description teaser, approximation note, objectives).
Not changed: espionage (agent AV), tech and unit/recruit lists (agent AW), historical event data (texts and sources are untouched; truncation is in the view), tutorial cards (already about 100 characters per step).

## Text density (characters of visible text, 854x393 touch, tools: `ui_layout_check ... density=1 [detail=full] [dump=<ctx>]`)
"total" = all visible text including scrolled content; "in view" = on screen without scrolling. Dialog rows also count the HUD behind the dialog. Phone default = Simple.

| screen | EN total | EN in view | TR total | TR in view |
|---|---|---|---|---|
| scenario select | 1725 -> 745 | 1411 -> 431 | 1764 -> 686 | 1484 -> 416 |
| event dialog | 1564 -> 1084 | 961 -> 531 | 1563 -> 1224 | 951 -> 612 |
| battle report | 1143 -> 697 | 744 -> 523 | 1219 -> 765 | 774 -> 555 |
| settings | 2482 -> 885 | 446 -> 398 | 2800 -> 975 | 457 -> 412 |
| doctrines | 3189 -> 2065 | 522 -> 365 | 3156 -> 2067 | 526 -> 377 |
| country overview | 1226 -> 336 | 164 -> 164 | 1162 -> 317 | 147 -> 147 |
| society | 1006 -> 600 | 447 -> 297 | 989 -> 554 | 455 -> 267 |
| government | 2555 -> 2477 | 478 -> 400 | 2598 -> 2529 | 431 -> 362 |
| goals | 931 -> 418 | 465 -> 278 | 987 -> 432 | 504 -> 287 |
| victory paths | 601 -> 273 | 403 -> 220 | 606 -> 273 | 415 -> 218 |
| diplomacy relations | 3802 -> 371 | 245 -> 153 | 3903 -> 391 | 256 -> 156 |
| marriage | 883 -> 729 | 317 -> 163 | 909 -> 754 | 336 -> 181 |
| trade | 669 -> 534 | 394 -> 297 | 672 -> 537 | 411 -> 312 |
| credit | 377 -> 256 | 370 -> 249 | 374 -> 246 | 367 -> 239 |
| campaign HUD | 513 -> 465 | 311 -> 263 | 528 -> 483 | 321 -> 276 |

Sum over the 75 audited screens: EN 65218 -> 49426 (total), 26233 -> 22029 (in view); TR 67226 -> 50681, 26837 -> 22572. At `detail=full` EN total is 65469 (= today, plus the toggle row), so nothing is lost.
Known remaining heavy screens: doctrines and government reforms (effect lines are data), tutorial cards.

## Research (pages actually read)
* Nielsen Norman Group, "Progressive Disclosure" (https://www.nngroup.com/articles/progressive-disclosure/, read 2026-12-17): show the frequent options first, secondary ones behind a clearly visible, predictably labelled control; two levels at most; do not hide what users need often. Applied: one level of folding only, labelled Info / More / Show details, lists get one toggle instead of one per card, and the user's expansion state is remembered.
* Ocean View Games, "Mobile UI design for complex games" (https://oceanviewgames.co.uk/blog/posts/mobile-ui-design-complex-games, read 2026-12-17): show only what the current activity needs, collapse non-essential panels instead of removing them, keep hit areas at least 44 pt / 48 dp, keep transitions short. Applied: collapse-not-remove, toggle buttons keep the tab height (touch minimum), no animations added.
* A web search for Civilization VI mobile / Polytopia specifics returned nothing usable, so no claim is made about those games.

## Tests
`tests/t_ui_detail.gd` (defaults per device, fold / remember / cap, sentence-safe split, group toggle, Simple shows less text than Full with identical underlying text, strings in EN and TR). Audit hooks: `ui_layout_check` options `density=1`, `detail=`, `dump=`.
