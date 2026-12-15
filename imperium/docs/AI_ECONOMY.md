# AI economy: budget planner

Problem (after docs/BUILDING_ECONOMY.md): AI countries built more money buildings but left the surplus idle. Median treasury was 7.5 x income in the 200-turn sims
(the engine's idle leak caps hoards at 10 x income), and medieval_europe had 17-29 bankrupt countries at turn 200.
Implementation: `scripts/ai/ai_budget.gd` (`AIBudget`) plus the spending step `AISystem._spend_surplus`. Rules unchanged: the AI uses the same costs and rules as the player,
never creates gold, difficulty only changes decision quality.

## What was read (honest list)

Many Paradox forum pages and the Paradox wikis could not be fetched (the sites returned "a required part of this site couldn't load" / HTTP 403). The points below come from
the web-search result summaries of the pages named; the full pages were NOT read by me. Nothing here is a claim about vanilla source code.

* EU4 AI budget: a community mod listing (https://catalogue.smods.ru/archives/62153) describes EU4's AI budget constants: a share of surplus reserved as long-term savings (mod: 25 % -> 40 %),
  army maintenance capped at a share of monthly income (70 % -> 40 %), and the AI runs a deficit only when savings cover a number of months of it (6 -> 18 months; 48 -> 72 in peace). These are community tuning values, not vanilla.
* EU4 dev diary 25 Jan 2022 (https://forum.paradoxplaza.com/forum/threads/europa-universalis-iv-development-diary-25th-of-january-2022.1507905/), via search summary: tightening the AI budget made it stop maintaining forts and hiring advisors,
  which had to be corrected. Lesson: a hard budget needs per-category floors, not only a global cap.
* EU4 console `ai_budget` prints the AI's budget breakdown (https://eu4commands.com/command/ai-budget): budgets are per category.
* CK3 dev diary 104 "AI, AI, AI" (https://forum.paradoxplaza.com/forum/threads/ck3-dev-diary-104-ai-ai-ai.1539411/), via search summary: the AI puts gold into a war chest before other options; cautious rulers want a buffer, allies and a strong military; warlike ones spend only after long peace; later changes prioritise realm stability over hoarding.
* Civilization (Purchases.lua of a city-state diplomacy mod, https://forums.civfanatics.com/threads/city-state-diplomacy-mod-updated.392543/page-67, and https://forums.civfanatics.com/threads/ai-gold-spending.455722/), via search summary: spend only when stored gold exceeds a threshold and profit per turn is positive, keep a reserve out of the budget,
  handle critical needs (negative income, unhappiness) first, and "burn excess gold rather than leave it idle".
* Total War: a 2018 ACCU talk by Creative Assembly developers (https://accu.org/conf-docs/PDFs_2018/Guy_Davidson__Duygu_Cakmak_-_How_AI_can_deliver_entertainment_in_Total_War.pdf) lists separate financial and construction subsystems in the campaign AI (listing only; I did not read its content beyond the search snippet). Players report the vanilla AI manages its economy poorly.

Distilled principles (design choices of ours, informed by the above): (1) a reserve that scales with expenses, war and threat; (2) a war chest before a war; (3) crisis handling first, spending only above the reserve;
(4) idle gold is worth little, so spend the surplus in order of marginal return; (5) cuts must be gradual and must not starve whole categories.

## Planner

* Reserve = 40 + expenses x months + 15 % of debt. months = 3 (peace) or 5 (war), + up to 2 when the visible neighbour strength exceeds our army; multiplied by 1 + 0.8 (1 - quality) (easy 1.32, normal 1, hard 0.84, expert 0.76: worse difficulty hoards more).
* Crisis (gold < 0, bankrupt, or net < 0 and gold + 3 x net < one turn of expenses): no construction / development / research / recruitment; army funding 0.7; when not at war (or already bankrupt) and military upkeep >= 20 % of income, the weakest land army is disbanded (one per turn) before debt arrives.
* War chest: no war is declared with debt or with less than 2 turns of expenses.
* Spending order each planning turn (above the reserve): 1. construction, as many starts as the surplus pays for (up to 5; every 3rd turn on a tight budget, every 2nd with a surplus > income, every turn above 4 x income; the scan covers more provinces), money buildings scored additionally by payback
  (`BuildingEconomy.estimate`, +300 / payback x econ weight; buildings that do not pay back are skipped); 2. development; 3. research and admin (only when the surplus is over 2.5 x income, so that construction money is not drained between build turns); 4. army: the surplus raises the desired size (up to +35 %) and the allowed upkeep share (up to +0.15).
  Gifts were deliberately not added (no sensible return for the AI).

## Measurements (tests/sim_balance.tscn, normal, 200 turns, seeds 1-3, mean over the nine runs; before = v2-dev 0122cf8, after = this branch)

| metric | before | after |
|---|---|---|
| idle treasury, median of gold / income | 7.46 | 4.09 |
| idle treasury, p90 | 9.07 | 5.63 |
| bankrupt countries at t=200 | 13.6 | 7.8 |
| money-building levels | 6410 | 6525 |
| buildings built per country (cumulative) | 56 | 46 |
| regiments / (100 x income) | 4.74 | 4.39 |
| wars started | 99 | 94 |
| land share of the leader | 0.08 | 0.09 |
| econ share of the leader | 0.14 | 0.16 |

Per scenario (before -> after): idle median early_modern 7.7 -> 4.1, medieval_europe 6.9 -> 4.2, modern_world 7.8 -> 3.9; bankrupt early_modern 6.7 -> 2.7, medieval_europe 25.3 -> 16, modern_world 8.7 -> 4.7.
Fewer buildings are built per country because money buildings that do not pay back on a province are now skipped and the payback is only evaluated for the four best candidates; money-building levels are equal or higher.
Iteration history: a first version that put research at surplus > income gave idle 3.3 but cut construction by a third; research now waits for surplus > 2.5 x income.
Remaining spend: the money goes mostly into research, development and a larger building share; the army is deliberately about the same size (income-relative), since a bigger standing army would drive wars and upkeep.
Per-turn cost (tests/perf.tscn modern_world 12, interleaved A/B x2): AI phase 157/165 ms -> 196/201 ms (+~22 %), whole turn 628/650 -> 674/704 ms (+~8 %).
Not measured: industrial_era (victory ends it before turn 200), hard / expert difficulty, per-turn ms of the sims .
