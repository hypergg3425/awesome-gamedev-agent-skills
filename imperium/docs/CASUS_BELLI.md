# War reasons (casus belli)

## Audit of the old system (baseline v3.6)

* `DiplomacySystem.available_cbs` returned only: `claim` (a province claim or core of ours on their land), `holy_war` (theocratic
  government, different faith), `containment` (their infamy >= 40), `incident` (an exposed spy plot) and `conquest` (always).
* There was **no way to create a reason**. A player without a claim could only choose "conquest" and the dialog never said what it cost.
* The numbers were hard-coded in three places: the infamy table inside `declare_war`, the AI's own "claim or conquest" test in
  `AISystem._consider_war`, and the UI strings. Prestige and stability were never charged for a war without a reason, so the
  "Elçilik" screen's "sebepsiz" (no reason) option was the cheapest-looking one.
* `cmd_declare_war` accepted any reason string, held or not.
* The Proposals tab only listed pending requests; nothing told the player which reasons they held or when they expired.

## Now

* `scripts/systems/cb_data.gd` (`CbData`) holds every number: infamy / prestige / stability / peace-term multiplier per reason,
  stored lifetimes, fabrication, pressing and demand constants.
* `scripts/systems/casus_belli.gd` (`CasusBelli`) is the single source: `list_for` / `types_for` / `best`, `war_cost`, creation
  (`start_fabrication`, `press_claim`, `demand`), hooks (`on_war_declared`, `on_treaty_broken`, `on_peace`), `process`, `validate`.
  The country sheet, `DiplomacySystem.available_cbs`, the rivals and `Game.cmd_declare_war` all read it.
* State: `state["casus"] = {v, next, list:[{id,holder,target,type,pid,other,created,expires}], fab:[{holder,target,pid,ready}], cool:{}}`.
  `CasusBelli.ensure` runs in `SimExt.ensure` (new games), on save load, and `SimExt.validate` calls `CasusBelli.validate`.

### Reasons

| id | source | lifetime | infamy |
|---|---|---|---|
| core / claim | province cores / claims (also created by *press claim*) | while the province stays | 2 / 4 |
| holy_war | theocracy vs another faith | while true | 3 |
| containment | target infamy >= 40, not allied | while true | 2 |
| incident | exposed spy plot (existing) | 12 turns | 1 |
| broken_treaty | they broke a pact or alliance with us | 20 turns | 1 |
| ally_attacked | they attacked our ally / protected country | 12 turns | 1 |
| org_call | they attacked a partner in a bloc with defence "binding"/"consult" | 12 turns | 1 |
| humiliation | they dictated a harsh peace (war score >= 15, provinces/gold/vassalage) | truce + 24 turns | 2 |
| fabricated | fabricated claim or spy "Fabricate incident" | 24 turns | 3 |
| demand_refused | refused tribute demand | 12 turns | 2 |
| conquest | no reason | - | 14, prestige -10, stability -1 |

Not implemented (no data exists for them): border dispute, ideological rivalry.

### Creating a reason
* **Fabricate claim**: 60 gold + 15 admin, 6 turns, one border province chosen. When ready the plot may be uncovered
  (25% + 4% per point of the target's counter-intelligence, max 60%): their opinion -25, infamy +2, nothing gained.
* **Press claim**: 20 admin, on a province of our own culture held by someone else; the claim is written onto the province.
* **Demand tribute** (AI targets only): paid if we have 1.5x their power, otherwise the refusal is `demand_refused`.
* **Spy operation "Fabricate incident"**: network level 3, gives `fabricated` (source: spies); exposure uses the existing rules.

### Rivals
`AISystem._consider_war` uses `CasusBelli.best` (reason -> need x0.75). A non-aggressive ruler whose best option would be a war without
a reason starts a fabrication (same price) and waits; aggressive ones pay the full no-reason price.

### Screens
Country sheet: "War reasons" card (source, expiry, effects, creation buttons with a one-line "why not"); the declare button reads
"Declare war (reason: X)" or "(no reason)"; the no-reason dialog lists prestige, stability, infamy and opinion costs and always
asks to confirm. The Proposals tab is now "Offers" and lists held reasons and plots under way.
