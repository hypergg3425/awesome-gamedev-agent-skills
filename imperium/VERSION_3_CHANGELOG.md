# Version 3 changelog (rebuild + quality pass)

## Source status
The v2 source was lost in a container reset and rebuilt from the v3.6 baseline, then reconciled against the published web build
(data files and strings are byte/parsed-JSON equal to the web build; 12 code names adopted). It is not byte-identical to the lost original.

## Army selection and touch (docs/ARMY_SELECTION_DESIGN.md)
* Fixed: with an army selected, tapping another friendly army in a different province started a move preview instead of selecting it.
* New `SelectionState` (7 states, validated transitions), `TapResolver` (tap priority), `StackSelector`, `ArmyPanel`, token hit-testing in screen space with dp-aware radius and deterministic tie-breaking.
* Gesture/layout pass: move bar and panels no longer overlap, Android back unwinds selection first, density-aware scroll dead zone, `t_gesture_regression`.

## Military management
* Army overview tab (filters, sort, tap to focus), merge/split validation fixes (ownership, supply weighting, split keeps mission/endurance), split dialog with per-type counts.
* Notification log: six category groups and text search. All 15 map modes have legends (tested EN/TR).

## Advertising
The owner's final decision for this build: the original interstitial-only system stays (every 5th campaign turn, release template builds only, Google test ids elsewhere). A banner-only variant was implemented and then reverted at the owner's request (git history keeps it).

## Not verified
No real-device or APK testing in this environment (no Android SDK). Phone FPS, thermal behaviour and real ad display are unmeasured.
