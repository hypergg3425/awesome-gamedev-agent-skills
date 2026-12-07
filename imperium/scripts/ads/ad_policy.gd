class_name AdPolicy
extends RefCounted
## Pure decisions for the interstitial schedule (no nodes, no SDK).

## `count` is the number of turns the player has ended so far, including the one that just finished.
static func is_due(count: int) -> bool:
	return count > 0 and count % AdConfig.INTERVAL_TURNS == 0

static func gap_ok(now_msec: int, last_shown_msec: int) -> bool:
	return last_shown_msec < 0 or now_msec - last_shown_msec >= AdConfig.MIN_GAP_MSEC

## Ads may be requested only when consent is settled: not needed in this region, or given.
static func consent_allows(status: String) -> bool:
	return status == "not_required" or status == "obtained"
