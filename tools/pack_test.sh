#!/usr/bin/env bash
# Export the game to a .pck exactly like the Android preset (same filters, importers and remaps) but with tests/ kept in,
# then run test suites from that pack (no res:// source files). Proves assets load the way they do on a device.
# Usage: tools/pack_test.sh [suite ...]   (default: flags_render flags_real)
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
suites=("${@:-flags_render flags_real}")
mkdir "$work/proj"
tar -C "$here" --exclude=./build --exclude=./tools --exclude=./docs --exclude=./.git -cf - . | tar -C "$work/proj" -xf -
sed -i 's#,tests/\*,#,#; s#include_filter="\*.json,\*.bin,\*.txt"#include_filter="*.json,*.bin,*.txt,tests/*.gd,tests/*.tscn"#' "$work/proj/export_presets.cfg"
godot --headless --path "$work/proj" --import >/dev/null 2>&1
godot --headless --path "$work/proj" --export-pack "Android Debug (APK)" "$work/test.pck" >/dev/null 2>&1 || true   # adb daemon noise gives a non-zero exit even when the pack is written
test -s "$work/test.pck"
echo "pack: $(du -h "$work/test.pck" | cut -f1)"
mkdir -p "$work/run" && cd "$work/run"   # no project.godot here: everything must come from the pack
godot --headless --main-pack "$work/test.pck" res://tests/test_runner.tscn -- ${suites[@]}
