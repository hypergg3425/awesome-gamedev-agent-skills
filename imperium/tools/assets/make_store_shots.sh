#!/bin/bash
# Takes the 8 store phone screenshots (1920x1080 landscape) from real game renders. Usage: tools/assets/make_store_shots.sh
set -e
cd "$(dirname "$0")/../.."
T=$(mktemp -d)
xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 --resolution 1920x1080 res://tests/ui_shots.tscn -- "$T/s" en
mkdir -p assets/store
i=1
for n in menu scenarios campaign sheet_economy sheet_military province_build map_economic sheet_technology; do
  cp "$T/s_$n.png" "assets/store/screenshot_$i.png"; i=$((i+1))
done
