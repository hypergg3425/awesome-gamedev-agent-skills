# AdMob setup (interstitial only)

**Policy of this project (owner decision, supersedes the earlier banner-only rule):** NO banner. One full-screen **interstitial** after every 5th turn the player ends, in campaign play only. No rewarded, app-open or native ads. Code: `scripts/ads/` (`ad_manager.gd` autoload `Ads` = scheduling and safe-moment rules, `ad_policy.gd` = pure decisions, `ad_backend.gd` = SDK interface, `plugin_ad_backend.gd` = Poing Studios plugin binding, `ad_config.gd` = ids and constants).

## Behaviour
* `Ads` listens to `Game.turn_ended`; the counter `Settings.ad_turn_counter` (user://settings.cfg) counts turns the player ended in the campaign. It is not part of the game save and is not reset by scene changes, new games or loading a save. Turns while the tutorial is showing are not counted.
* Turns 5, 10, 15, ... arm an ad. It is preloaded two turns ahead (turn 3, 4 of each cycle) so it is ready and fresh when due.
* Shown only at a safe moment: >= 0.7 s after the turn finished, campaign screen active, no overlay dialog (event, battle report, diplomacy request, pause menu, confirmation), no pending event, no tutorial, game not over, no finger/mouse held. If no safe moment comes within 20 s the ad is dropped (not shown late).
* At least 60 s between two interstitials. While an ad is up the Master audio bus is muted and the scene tree paused; both are restored to their previous values when it is dismissed or fails to show.
* No-op (game unaffected) when: no plugin (desktop, headless, plugin-less builds), `ads_enabled` setting false, UMP consent not settled (`required`/`unknown` after the consent flow; only `not_required`/`obtained` allow requests), ad not loaded, load/show failure (load retried after 30 s).
* Consent: Google UMP via the plugin, unchanged (not child-directed, `max_ad_content_rating = "T"`); *Settings -> Privacy options* reopens the form when Google requires it.

## Identifiers
| What | Value | Where |
|---|---|---|
| Production application id | `ca-app-pub-1178249482215901~1173982760` | `AdConfig.PRODUCTION_APP_ID`; written into `project.godot` only for the release AAB by `tools/ci/set_admob_app_id.sh release` |
| Production interstitial unit | `ca-app-pub-1178249482215901/8579111329` | `AdConfig.PRODUCTION_INTERSTITIAL_UNIT` |
| Test application id | `ca-app-pub-3940256099942544~3347511713` (Google) | committed value of `project.godot` `[admob] general/android/app_id` (debug APKs, editor) |
| Test interstitial unit | `ca-app-pub-3940256099942544/1033173712` (Google) | `AdConfig.TEST_INTERSTITIAL_UNIT` |

Production ids are selected **only** when `OS.has_feature("release")` (release template export) and the custom feature `test_ads` is not set. The editor, every debug export and every headless test use Google's test ids (clicking or loading your own live ads in development violates AdMob policy). To QA a release build with test ads add the custom feature `test_ads` to that export preset and run `tools/ci/set_admob_app_id.sh test`.
The old banner unit (`.../8669329404`) is no longer used anywhere.

## Plugin
Not committed. `tools/ci/install_admob.sh v5.1.0` copies `addons/admob`, downloads the Android native library for the Godot version, and enables the editor plugin (its export plugin writes `com.google.android.gms.ads.APPLICATION_ID` into the manifest from `admob/general/android/app_id`). Export with **Use Gradle Build**. The release job in `.github/workflows/build.yml` calls `set_admob_app_id.sh release` before `--export-release`.

API used, read from the v5.1.0 sources (not invented): `InterstitialAdLoader.load(unit, AdRequest, InterstitialAdLoadCallback)` with `on_ad_loaded(InterstitialAd)` / `on_ad_failed_to_load(LoadAdError)`; `InterstitialAd.full_screen_content_callback` (`FullScreenContentCallback.on_ad_showed_full_screen_content / on_ad_dismissed_full_screen_content / on_ad_failed_to_show_full_screen_content`), `show()`, `destroy()` (required after dismiss or failed show); `MobileAds.initialize/set_request_configuration`; `UserMessagingPlatform.consent_information.update/load_consent_form`, `ConsentForm.show`, `show_privacy_options_form`.

## Remaining steps for the developer
1. In AdMob: link the app to its Play listing after the first upload; publish the UMP consent message (EEA/UK/CH).
2. Fill and host `docs/PRIVACY_POLICY_TEMPLATE.md`; answer Play *Data safety* (advertising ID/device identifiers shared with Google).

## What is NOT verified
`tests/t_ads.gd` proves the policy with a fake backend. No emulator or device was available: real interstitial loading/showing with the test unit, the pause/mute behaviour around the native ad Activity, the UMP form and the production ids on a real device are **unverified**. Run the device checklist in `RELEASE_CHECKLIST.md`.
