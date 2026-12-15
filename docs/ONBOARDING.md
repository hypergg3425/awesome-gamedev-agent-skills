# New-player onboarding (first ten turns)

## Research: what other games do (only sources that were actually read)

Network access was partial: several pages returned 403 or an empty shell. Only the points below come from pages whose text was retrieved.

* Apple, "Onboarding for Games", https://developer.apple.com/app-store/onboarding-for-games/ : teach one step at a time with short instructions; several short tutorials at the moment they matter instead of one long one; let the player skip; offer a replay and a reference section ("players may forget information that was presented in onboarding"); get the player into self-directed play quickly; do not assume knowledge.
* Game Developer, "The importance of the new player's experience", https://www.gamedeveloper.com/business/the-importance-of-the-new-player-s-experience : design from the newcomer's view; introduce complexity gradually (Factorio unlocks tools over time; Kerbal Space Program's open start leaves players unsure where to begin); tutorials should be replayable, help/tooltips available.
* Superjump Magazine, "Intro to Europa Universalis IV: The First Turn", https://www.superjumpmagazine.com/intro-to-europa-universalis-iv-the-first-turn/ : EU4 can be paused; alert flags in the top right are coloured by urgency (green low, yellow high, red critical); resource tooltips explain what changes.
* PocketGamer, Polytopia piece, https://www.pocketgamer.com/the-battle-of-polytopia/why-the-battle-of-polytopia-is-the-perfect-introduction-to-strategy-games/ : a columnist's impression (not a tutorial analysis): few starting choices, one starter skill per tribe, skills unlock as you grow, big readable presentation.
* Wikipedia, Civilization VI, https://en.wikipedia.org/wiki/Civilization_VI (first 100k characters read): the developers expected to ship "a large-scale tutorial" to support the in-game advisors because of the number of systems.

Not readable (403, paywall or empty page) and therefore NOT used: Paradox EU4 developer diary, civilization.2k.com guide, Windows Central Civ VI guide, Civ VI wiki advisors page, Mobidictum Polytopia interview, PC Gamer EU4 article. Not researched at all: CK3, Stellaris, Humankind, Old World, Songs of Syx, Fire Emblem hints, Rise of Kingdoms.

Design consequences drawn from what was read: one persistent next-step tip instead of many toasts; urgency ordering (threat before treasury before growth, like EU4's coloured alerts); every tip is skippable, snoozable and switchable in Settings; the tutorial stays replayable; the tip points at one concrete action.

## What was added

* `Advisor` (scripts/ui/campaign/advisor.gd): pure function of the state. Priority: visible enemy army next to your land (recruit / look), falling treasury, unrest over 40, best money building, saving for one, research, "press End turn" (turns 1-12 only). Builds come from `BuildingEconomy.estimate`: the fastest payback within 60 turns that `ConstructionSystem.can_build` allows and the treasury pays, keeping a reserve of 6 turns of a deficit. Fog-aware (only visible armies). It restores everything it touches (including lazily created diplomacy records), so a game with and without the advisor is bit-identical (tested).
* `AdvisorChip`: tip under the top bar, right of the map legend. Tap = go there (province Build tab with the building row tinted and scrolled to the top, army tab, sheet), X = hide that tip for 4 turns, second line is the build-list ROI text (`Fmt.building_roi_line`). Hidden while a sheet or the map-mode strip is open and while the tutorial runs. Settings: "Show the 'what to do now' tip" (`advisor_on`, default on). First time a tip kind shows (and `hints_on`) it pulses once and is remembered in `hints_seen` (`ADV_*`). While the advisor is on, the older toast hints are not shown (they covered the same topics); with it off they work as before.
* `StartView`: the first camera frames the capital plus its connected owned provinces (max 24) in the area not covered by the HUD and the province panel.
* Province build list: building names wrap instead of being cut ("Verg", "Administrative Ce"); the Build button is narrower on phone-width panels.
* Tutorial step 4 mentions the ROI line.

## First-ten-turn audit (headless drive: tests/t_onboarding.gd prints the trace; screenshots at 854x393)

Scenarios: world_conquest/GBR (default start, 53 countries), medieval_europe/ENG, medieval_europe/BRI (one province). Moments a newcomer would not know what to do (before) and the fix:

1. Turn 1, any scenario: nothing says what to do. Tutorial is skippable and the toast hints start on turn 2. Fix: advisor chip from turn 1 (after the tutorial).
2. The camera showed one province at zoom 2.4 (GBR: only part of the island). Fix: StartView.
3. ENG starts at -2 gold/turn in red with no hint of what to do. The advisor keeps a reserve and recommends cheap markets (payback ~23 turns), then "save N gold" instead of emptying the treasury (an early version drove ENG into "treasury drains" on turn 4; found by the trace, fixed with the reserve).
4. BRI (one province, 64 gold): the best money building takes 47-54 turns; the chip says so honestly ("Save 143 gold for Port ... ~47 turns") and then "press End turn". Small countries have few good first builds; this is a game-balance fact, not hidden.
5. GBR: the best build is often in a far colony (Tax Office in Rajputana, ~11 turns); threat advice fires for colonies far from London. The text names the province; recruiting is offered in the threatened province or next to it.
6. Research costs gold; an early version suggested it without gold (the trace caught ERR_NO_GOLD). Fixed.
7. Province build list on a phone shows about one row; the ROI line is below the fold. The chip carries the same ROI text so it is visible without scrolling. NOT fixed: a taller phone panel would need a header redesign.
8. Tutorial (12 steps) is long for a phone; it is skippable. Step 2 lists stats that sit in the "more" drop-down (its Turkish text is also rewritten by zz_ab_term_fixes.py, so not touched).

## Tests

* `t_onboarding` (210 checks): strings, pure and deterministic over three scenarios, no state change (diplomacy records excluded, restored), same future with/without advisor, ten turns of advice executed through the same commands as the UI (all legal), build advice uses the ROI text and is affordable, threat/fog/snooze, StartView.
* `ui_interaction` (touch, 854x393 and 2000x900, EN and TR): chip placement, 44 px targets, real tap goes to the Build tab, X skips, Settings toggle by touch, hidden during tutorial.

## Task B notes

* Country-select title: names are a two-line title; text after " (" and any third line go in a small line below. Longest real name (Swahili city-states, 76 chars TR) was 6 lines at 854x393; `ui_layout_check` now asserts <= 2 lines (fails on the old code).
* Frontier line over rivers: second border pass drawn above the rivers (shader `frontier_mode`). `border_probe` all-frontier case at the same view: amber pixels with rivers on / off = 88.3% before, 100.3% after (legacy=1 reproduces the old order). Trade-off: on a frontier edge that is also a river the river is covered by the amber line.
* Ghost token: `ui_interaction` taps a real ghost token (on it, and offset towards a neighbouring province); with `_token_pid_at` disabled the offset tap fails.
