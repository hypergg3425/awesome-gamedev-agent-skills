# Organizations and blocs (workstream AY)

International organisations, alliances and unions. Everything is data-driven (`data/organizations.json`) and implemented by static,
node-free scripts: `OrgData` (definitions), `OrgSystem` (membership, joining, leaving, expelling, upkeep), `OrgDefence` (call to arms,
expulsion of aggressors, world-body resolutions), `OrgAi` (AI joining/leaving). UI: `PanelsOrgs` (an "Organizations" tab in the
Diplomacy sheet plus a one-line "Blocs" badge on the country sheets).

## State (JSON only, `state["orgs"]`)
`{"v":1, "o":{org_id:{"st":"active|pending|dissolved","m":[sorted tags],"since":turn,"approx":bool}}, "seen":{war_id:turn}, "res":{war_id:n}, "sanc":{target:{"until","by","org"}}, "left":{"TAG|org":turn}}`.
Built once by `OrgSystem.ensure` (from `SimExt.ensure` at scenario load, and from `SaveManager.load` for saves that predate it) using the scenario id
and the *current* date: orgs founded later are `pending` and are founded automatically in their year (waiting for peace between the founders);
orgs past their dissolution year are skipped; members that do not exist or are dead are dropped; fewer than 2 members = no org.
A scenario without any org gets no `orgs` key at all and nothing runs (golden hashes of such scenarios are unchanged). Save version stays 4.

## Data schema
Per org: `id`, `type` (military_alliance, economic_union, world_body, trade_bloc, regional_league), `name`/`short` `{en,tr}`, `founded`, optional
`dissolved`, optional `approximate`, `rules` {`defence` none|consult|binding, `reach` border|global, `min_opinion`, `open`, optional `gov_not`,
`veto` [tags], `bonus` {trade|morale|diplo|research|tax: <=0.05}}, and `scenarios` {scenario_id: {`members`:[tags], `approximate`?}}
(a bare list is also accepted). A built-in scenario file (data/scenarios) may add `"orgs": {org_id: [tags]}` to override or add membership (eras with no built-in
scenario yet; Warsaw Pact, Axis and Allies are defined for this and are inert in every built-in scenario; user-made scenarios have no blocs).

## Rules
* Join: org active, not a member, no cooldown (16 turns after leaving, 32 after expulsion), government not in `gov_not`, not at war with a member,
  `reach` border = borders a member (land or strait), mean opinion of up to 10 sampled members >= `min_opinion`. Same rules for AI and player.
* Leave: prestige cost by type (12/8/5/4), -1 stability (alliances, unions), members' opinion -6 (blocs up to 40 members); a bloc under 2 members dissolves.
* Collective defence (`defence` binding 0.85 / consult 0.45 base): when a war starts against a member (checked in the world phase, wars already
  running at scenario start are grandfathered) the other members are called once, by their strongest pact. AI joins with a probability from
  opinion of the victim, war weariness, current wars, relative strength and personality, through `DiplomacySystem.join_war`
  (so truces and enemy alliances still block it); refusing a binding call costs victim opinion. A player gets a `pending_requests`
  entry (`org_defend`) shown like other proposals; declining a binding call costs 3 prestige and opinion.
* A member attacking another member of a non-world-body bloc is expelled the turn after.
* World bodies vote every 8 turns on wars against a member: 1 condemnation (members' opinion -4), 2 sanctions (up to 8 members with an existing
  relation set `sanction`, lifted after 12 turns), 3 peace call (+3 war exhaustion on both sides). A veto holder that is the aggressor, allied to
  it or its overlord blocks the vote (UN: USA, RUS, CHN, GBR, FRA).
* Bonuses are small flat modifiers added in `Mods.country`; members of the same bloc get +6 (world bodies +2, max +12) to the opinion drift target.
* AI: every 6 turns per country (staggered by tag, only when `SimLod.ai_runs` lets it plan, so far dormant countries evaluate on their full-update
  turns only) it may leave a bloc whose members dislike it (< -50) or join one it qualifies for (personality weighted). No cost scales with the
  number of countries beyond one pass over the (<= ~40) active orgs.

## Sources and limits
Data was written from the maintainer-model's knowledge of the treaties and member lists. Checked against the live web on the day of writing
(Wikipedia, English): *Member states of NATO* (32 members), *BRICS* (10 full members; Saudi Arabia disputed, left out), *OPEC* (11 members, UAE left
in 2026), *ASEAN* (11 members incl. Timor-Leste since 26 Oct 2025). Everything else (historical treaties, EU/UN/AU/Arab League/SCO/CSTO/ECOWAS/
GCC/EAEU/Mercosur/USMCA/Commonwealth lists, bilateral treaties) is from memory and **not fetched**; entries I was less sure about carry
`approximate`: Italic League membership, League of Cognac, Schmalkaldic League (only SAX and BSW exist in the scenario), Holy League 1571,
League of the Rhine 1658, Austro-Russian alliance, First Coalition, Confederation of the Rhine, Holy Alliance, Concert of Europe, Latin Monetary Union,
Pan-American Union, UN (group tags MEL/MIC/CRB count as members), African Union (suspended members still listed), Commonwealth, CSTO (Armenia frozen).
Licence: facts only, no copied text. Wikipedia (CC BY-SA) pages: https://en.wikipedia.org/wiki/Member_states_of_NATO, /BRICS, /OPEC, /ASEAN.
Not modelled: the Hanseatic League (no Hanse city exists as a tag in any scenario), shared vision between bloc members (only alliances share sight),
bloc membership of countries that only exist as scenario groups, membership changes by event. Tag choices follow each scenario's own tags
(e.g. AUT / AUH / HAB, GBR / ENG).
