# Army selection and touch interaction

## The bug this replaces
`CampaignScreen._on_province_tapped` previewed a move whenever an army was selected and the tapped land differed from the army's land,
before looking at the token under the finger. A second friendly army could therefore never be selected by tapping its token.

## Components
| File | Role |
|---|---|
| `scripts/ui/campaign/selection_state.gd` (`SelectionState`) | Explicit state model: `NONE, PROVINCE_SELECTED, FRIENDLY_ARMY_SELECTED, FRIENDLY_FLEET_SELECTED, ARMY_STACK_SELECTION, MOVEMENT_PREVIEW, ENEMY_ARMY_INSPECTION`; table of legal transitions (illegal ones are refused and counted); `sanitize`/`sync` drop stale ids (disbanded, merged, captured, other hot-seat player, no land position); `can_group_move` (same owner, same province, never land + fleet). |
| `scripts/ui/campaign/tap_resolver.gd` (`TapResolver`) | Pure decision "what does this tap mean", plus stack ordering and the selector's sections (vision applied). |
| `scripts/map/army_token_painter.gd` | `hit_tokens` / `is_ambiguous`: hit areas from the real drawn positions (zoom, fan offset, stacking), dp-aware radius, ties broken by token properties, never by array order, cheap per-token reject before the distance test. Selected token: white ring + gold glow, drawn last. |
| `scripts/ui/campaign/stack_selector.gd` | Compact panel for tokens too close to tell apart: one row per army (name, soldiers, composition, commander, morale, supply), sections armies / fleets / allied / foreign, "Select all" only when `can_group_move` accepts. |
| `scripts/ui/campaign/army_panel.gd` | Compact panel for the selected force: strength, commander, morale, supply, orders, location; only valid actions (stop, split, merge, inspect, disband with confirmation). Reuses `Game.cmd_*`. |
| `GestureLayer` | Publishes `tapped_hits` (all tokens in reach, nearest first) next to `tapped_token`. Pinch constants and `_pinch_rebase` untouched. |

## Tap priority
1. Own token under the finger: select exactly that force, ahead of any move preview. Tapping the same group again walks its armies in natural id order (A2 before A10) and after the last one selects the land.
2. Several tokens whose distances differ by less than 4 dp: stack selector (nothing is selected until a row is chosen).
3. Visible foreign token: inspection (province panel, army tab); with an own force selected the land also becomes the move target.
4. No token, own force selected, different land: movement preview (real `MilitarySystem.find_path`, route and turns shown, nothing consumed until Confirm; tapping another land recalculates; Cancel returns to the selected force).
5. No token, own forces on the land: select them (as before); otherwise select the land.
6. Empty map tap clears everything.
Ghost (last-known, fog) tokens are never units; hidden foreign forces have no token and are filtered from the selector.

## Save/load
`Game.selected_army` is UI state and is not saved; `load_game` and every new game reset it, and `Game.select_army` sanitises its argument, so an invalid selection can never be restored or set.

## Not done / limits
There is no "reinforce" or "change commander" command in the simulation, so the panel does not offer them (the commander is displayed). The group move issues one `cmd_move` per army along the primary army's previewed route. Hit-testing is a per-token reject, not a spatial grid: token counts are in the low hundreds.

## Tests
`tests/t_army_touch_selection.gd` (30 cases, real CampaignScreen / MapView / GestureLayer), `tests/ui_interaction.gd` (`_test_army_selection` updated for the new priority).

# Army overview, merge / split and campaign log (v3-army)

## Army overview sheet
Military sheet, tab "Overview" (`TAB_OVERVIEW`, second tab, no new toolbar button so the 854x393 layout is unchanged). `ArmyOverview` (pure) builds one row per own army / fleet: name, place, region, strength, commander, morale, supply, status (idle, moving, in transit, besieging, at sea) and type. Filters: type (all / armies / fleets), status, commander (any / has / none), free text (place, region, force name, commander; case and Turkish-letter folding). Sort: strength, descending or ascending, ties by natural id. `PanelsArmyOverview` keeps the filter in a static dictionary so it survives sheet rebuilds; typing only rebuilds the list. Tapping a row closes the sheet, focuses the map (`MapView.focus_province`), selects the land and then the force through `CampaignScreen.select_army` (a force that is between lands only selects the land it left). The fleet view is the type filter "Fleets".

## Merge / split
`MilitarySystem.can_merge` / `can_split` return `{ok, reason}` and are used by `Game.cmd_merge` / `cmd_split`, the AI-safe `merge_armies` / `split_army` (optional `actor`), and the dialogs. Rules: same owner (and the acting player), same place, never army + fleet, never a force that is between lands, whole regiments only, at least one regiment moves and some strength stays. Merge adds units and targets, strength-weights morale, xp, discipline and supply (supply was not merged before), keeps the better commander (tactics). Split inherits morale, xp, discipline, supply, mission and sea endurance (supply, mission and endurance used to reset) and leaves the commander with the original force. `SplitDialog` lets the player choose the count per unit type (- / +, half, clear, live summary, confirm only when valid).
Known limits: the merged-away force's commander is discarded; a new force of six or more regiments (three ships) still receives a freshly generated commander from `create_army`, as before; no new simulation rules were added.

## Notification log
The existing "Notifications" tab (`Game.state["notes"]`, capped at 400 entries by `GS.note`, saved with the state) gained category filters (all, war, diplomacy, economy, politics, crises; `LogFilter.GROUP_OF` maps the 14 note categories) and a text search over the rendered text (countries, provinces, forces named in the note), 120 entries shown at most. Notes exist for wars, battles, diplomacy, economy, construction, research, politics, events, uprisings and disasters; army movements and sieges only appear when the simulation writes a note for them.

## Map legends
All 15 modes in `MapModes.MODES` have a legend (ramp or swatch list, note); `t_army_overview.test_all_15_map_modes_have_a_legend` checks title, stops/swatches, end labels and note in EN and TR.

Tests: `tests/t_army_overview.gd`.
