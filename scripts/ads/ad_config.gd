class_name AdConfig
extends RefCounted
## Advertising configuration. INTERSTITIAL ONLY: one full-screen ad every INTERVAL_TURNS turns. There is no banner,
## rewarded, app-open or native code anywhere.
##
## Production ids are used only by release template exports (OS.has_feature("release")). The editor, debug exports and
## every headless test use Google's official TEST ids: clicking or even loading your own live ads while developing
## violates AdMob policy. A release QA build can opt back into test ads with the custom feature "test_ads".

const TEST_APP_ID := "ca-app-pub-3940256099942544~3347511713"             # Google's public test application id
const TEST_INTERSTITIAL_UNIT := "ca-app-pub-3940256099942544/1033173712"   # Google's official interstitial test unit
const PRODUCTION_APP_ID := "ca-app-pub-1178249482215901~1173982760"
const PRODUCTION_INTERSTITIAL_UNIT := "ca-app-pub-1178249482215901/8579111329"
const TEST_FEATURE := "test_ads"

const INTERVAL_TURNS := 5        ## show on every 5th turn the player ends
const MIN_GAP_MSEC := 60000      ## never two interstitials closer than this
const SETTLE_MSEC := 700          ## let the end-of-turn dialogs / effects appear before judging "safe"
const SAFE_WAIT_MSEC := 20000    ## give up on a due ad if no safe moment arrives within this time
const RETRY_LOAD_MSEC := 30000   ## wait before re-requesting after a failed load

## True only for release template builds that are not flagged as test builds.
static func production_ads() -> bool:
	return OS.has_feature("release") and not OS.has_feature(TEST_FEATURE)

## `release` is a parameter so the selection rule itself is unit-testable from a debug build.
static func interstitial_unit(release: bool = production_ads()) -> String:
	return PRODUCTION_INTERSTITIAL_UNIT if release else TEST_INTERSTITIAL_UNIT

static func app_id(release: bool = production_ads()) -> String:
	return PRODUCTION_APP_ID if release else TEST_APP_ID

static func using_test_ads() -> bool:
	return not production_ads()
