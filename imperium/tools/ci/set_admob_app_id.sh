#!/usr/bin/env bash
# Sets the AdMob *application* id that the plugin's export plugin writes into AndroidManifest.xml
# (project.godot [admob] general/android/app_id; the id is not a secret).
#   tools/ci/set_admob_app_id.sh test      Google's public TEST app id  (committed default; debug builds)
#   tools/ci/set_admob_app_id.sh release   the developer's production app id (release AAB only)
# Must match scripts/ads/ad_config.gd (tests/t_ads.gd checks both ids appear here). Ad *unit* ids are chosen at runtime by
# AdConfig: production units are used only when OS.has_feature("release"), never in debug builds or tests.
set -euo pipefail
case "${1:?test|release}" in
  test)    ID="ca-app-pub-3940256099942544~3347511713" ;;
  release) ID="ca-app-pub-1178249482215901~1173982760" ;;
  *) echo "usage: $0 test|release" >&2; exit 2 ;;
esac
sed -i "s|^general/android/app_id=.*|general/android/app_id=\"${ID}\"|" project.godot
grep -q "^general/android/app_id=\"${ID}\"" project.godot || { echo "project.godot has no [admob] general/android/app_id line" >&2; exit 1; }
echo "AdMob application id set to ${ID}"
