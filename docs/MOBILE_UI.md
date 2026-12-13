# Mobile UI (workstream Q)

Findings from a real-phone test (~2000x900 px Android phone, landscape, Turkish) and what was changed.

## 1. Scale
* **Cause of the "huge" UI:** the project stretches a 1280x720 base viewport (`canvas_items`, `expand`) and `Layout.apply()`
  then set one virtual pixel = 1 dp (`dpi/160`, clamped so that at least 360 virtual px of height remain). A 420 dpi
  2000x900 phone therefore got 800x360 virtual px, i.e. 22 px body text became 55 physical px (22 dp).
* **Fix (v1):** `Layout.DENSITY = 1.6`. **Superseded by section 9** (DENSITY 1.8, compact controls).
  Desktop behaviour is unchanged. The 360-virtual-px height floor still applies, so tiny windows (800x360, 854x393) lay out as before.
* **Sharpness:** stretch mode stays `canvas_items` (text and procedural panel frames are re-rasterised at the final physical
  size, no bitmap scaling). Icons: SVG import scale 2.0 (128 px rasters instead of 64 px) with mipmaps, and the project default
  canvas texture filter is "linear mipmap" (`rendering/textures/canvas_textures/default_texture_filter=2`), so icons are neither
  blurry when upscaled nor shimmering when downscaled. `assets/ui/*.png` have mipmaps too. Flags are rasterised at the physical pixel size by `FlagView`/`CountryList`.

## 2. Touch scrolling
`TouchScroll` (scripts/ui/touch_scroll.gd) is a `ScrollContainer` that switches `mouse_filter` STOP -> PASS for all of its content
(also nodes added later) and sets `scroll_deadzone = 10`. Godot only forwards drags to the scroll container if every control under the finger passes
the event on; the engine then cancels the button press once the drag exceeds the deadzone, while a tap still presses. Sliders, line
edits, item lists keep STOP. `UI.scroll`, `Dialogs.frame`, `Sheet` (body + tab strip), the context popup and the end screen use it.
The country list (`CountryList`) is a custom virtualised control with its own drag + inertia.
Tests: `tests/ui_interaction.gd` (`_test_touch_scroll`, `_test_country_select`).

## 3. Ad banner (removed in v2)
The banner ad is gone: `UI.bottom_reserve()` is a constant 0 and no layout leaves an empty strip at the bottom (the call sites in Campaign
layout, `Nav.safe_root`, `Dialogs` and the tutorial still subtract it, so they need no change). The test parameter `ad_reserve` no longer exists.

## 4. Toolbar captions
Toolbar buttons show icon above a short caption (`TB_*` keys, tooltip keeps the full name). Buttons are `CampaignLayout.TOOL_W_MIN` (96) wide.

## 5. Treasury
HUD chip: coin + balance, below it a smaller `+70/turn` with an up/down arrow, green when >= 0 and red otherwise; tap opens the economy sheet (finance breakdown).

## 6. Toasts
`ToastStack` is the single toast layer: opaque plate, identical messages refresh instead of stacking, max 3, self-fading.

## 7. Country select
Virtualised `CountryList`: flag + name + "government - rank" per row, recommended nations first (default player + 4 strongest), search box (Turkish-folding), real flag textures; missing flag spec falls back to a generated heraldic emblem (`FlagLib.emblem`), never a flat rectangle.

## 8. Touch input correctness (workstream T)
Rule: something is a tap/press only if it really was one. A finger drag (map pan, list scroll, pinch, long press, swipe over buttons) never selects a
province, selects or moves an army, presses/toggles a button, switches a tab or closes a dialog; a real tap with small finger jitter always registers.
* `TapRecognizer` (scripts/ui/tap_recognizer.gd) is the single decision: a press is a tap only if it stays within `SLOP_DP = 10 dp` (converted with the real
  density via `Layout.dp_px`, clamped to 10..24 virtual px) and, where given, ends within a maximum duration. Used by `GestureLayer` (map, max duration =
  long-press time), `CountryList`, `MapView`'s legacy handler and `TapGuard`.
* `TapGuard` (scripts/ui/tap_guard.gd, installed by `Layout.install`) hooks every `BaseButton` (buttons, toggles, check boxes, option buttons, tab buttons).
  Buttons already act on release (default `action_mode`); the guard additionally cancels the pending press once the finger leaves the slop circle, so a
  drag that starts *and ends* on a button (toolbar / tab strip swipe) does nothing. In this engine controls receive `InputEventScreenTouch/Drag` directly
  (no emulated mouse events for touches), so the guard listens to both touch and mouse events. It also counts the fingers that are down.
* `GestureLayer`: a second finger cancels the single-finger tap (pinch end never taps the land under the last finger); a finger that lands on the map while
  another is held on UI is ignored; release after a long press never taps; releases of unknown indices are ignored.
* Dialog backdrops (`Dialogs.overlay`) swallow touches but have no tap-to-dismiss, so a drag or tap on them cannot close a dialog or reach the map.
* Map-mode strip: the legend is hidden while the strip is open (it used to cover mode buttons), buttons shrink instead of running under the province
  panel, and on phones the province panel steps aside while the strip is open. Doctrine cards stack name/button (a long name no longer forces the sheet wider).
* Captions: toolbar "Diplomacy/Diplomasi" is now "Envoys/Elçilik" (tooltip keeps the full name); `ui_layout_check` asserts that no toolbar caption is ellipsised.
Tests: `tests/ui_interaction.gd::_test_tap_correctness` (drag on province, 5 px jitter, two-finger lift, finger on a button + finger on the map, long press with
jitter, army select/toggle, drag with army selected, 6 px jitter / 25 px move / swipe on a button, check-box toggling, backdrop drag/tap).
Known limit: touch handling of third-party ScrollContainers relies on the engine's own deadzone cancel (TouchScroll).

## Known limits
* Smallest text (Tiny) is ~10 dp on a 420 dpi phone.

## 9. Resolution and panel compaction (workstream V)
Phone test (2000x900, TR) showed side panels with ~110 px tall tab rows and 1-2 visible rows, low-contrast bar labels and truncated names.
* **Resolution:** the project is a 1920x1080 landscape design: `display/window/size/viewport_*` = 1920x1080, `canvas_items` + `expand`,
  `handheld/orientation = 4` (sensor landscape; the Android template takes the manifest orientation from this setting, the export preset has no own field).
  `Layout.BASE` is 1920x1080. Because every pixel constant in `scripts/ui` was authored for a 1280x720 grid, `Layout.apply()` keeps that grid:
  `content_scale_factor = target_scale / base_scale`, with `target_scale` = `min(w/1280, h/720)` (>= 0.9) on desktop (`Layout.DESKTOP_REF`) and
  `dpi/160/DENSITY` on touch. So a 1920x1080 window still lays out 1280x720 virtual px, and phones keep their physical sizes; `Layout.dp_px`, the tap
  slop (`TapRecognizer`/`TapGuard`), toasts, map labels and the map camera (`MapView.fit_world` works on the control size) need no per-device change.
* **Density:** `DENSITY` 1.6 -> 1.8 (a 420 dpi 2000x900 phone lays out ~1372x617 virtual px; body text ~12 dp, `MIN_TOUCH_FONT` 17 ~ 9.4 dp).
  On touch devices `Layout.size_class` is always COMPACT below 700 virtual px of height (phones keep the compact layout).
* **Control heights** (virtual px at 420 dpi in brackets): `touch_min()` primary chrome (HUD chips, toolbar, End turn) = 40 dp capped at 10% of the screen
  height (62); `ctl_px()` = 0.87 x that (54): buttons, list rows, save slots; `tab_px()` = 0.85 x ctl (46): tab strips and panel-header icon buttons.
  All are >= 40 px, a deliberate trade-off against the 44 dp rule: ~30-34 dp on a 420 dpi phone, because panels must show content (the old 72 px
  tabs took a third of the province panel). Spacing on touch is tighter (theme separations 4/8, card margin 8, sheet margin 10, button vertical margin 3).
* **Result (2000x900 touch, `ui_layout_check verbose=1`):** province panel content viewport 337 of 452 px (75%), sheets 461 of 527 (87%);
  the province panel shows ~9 rows of info instead of 2-5. `ui_layout_check` asserts >= 55% / 60%.
* **Contrast:** `UI.progress` labels are white, `Small`, with a dark outline and clip/ellipsis (gold bars were unreadable with the dim `Tiny` colour).
* **Names:** the HUD country button sizes itself to the full short name and shrinks the font (down to 14) instead of ellipsising; `CountryList` shrinks
  the name font to 14 px and then wraps onto two lines (no sub line); diplomacy rows wrap; the province title fits by font size or wraps (`UI.fit_font`);
  `Sheet.kv` splits the row width by text length so long values wrap less.
* **Army tap state:** the end of a turn (`Game.end_turn` + `CampaignScreen.reset_tap_state`, also on hot-seat hand-off) clears the selected army and the
  pending move preview, so the next turn starts with the first-tap rule (tap = select unit, second tap = select land). Test: `ui_interaction::_test_end_turn`.
* Test tooling: `ui_shots` takes `only=<names>`; run tests with `XDG_DATA_HOME` pointing at a scratch dir (the shared user `settings.cfg` carried `text_scale=1.3`),
  `ui_layout_check` now forces `text_scale` 1.0 unless `scale=` is given.

## Real-device defects (WS-AA, v2.7)
Found on a 2000x900 Turkish phone after every headless / xvfb test passed:
* **White flags** - flag texture cache eviction (see docs/FLAGS.md "Device bugs"). `tests/flag_gpu_probe.tscn` reproduces it on a real renderer.
* **One-letter-per-line labels / stretched flag** (proposal dialog): a wrapping `Label` inside an `HBoxContainer` has ~0 minimum width, so it was squeezed to
  one character while the row grew tall and stretched the flag. `UI.label(..., wrap=true)` now sets EXPAND_FILL and a 96 px minimum width; `FlagView.make`
  uses SHRINK_CENTER and draws `fit_rect()` (flag aspect). `ui_layout_check::_check_label_shape/_check_flag` assert: wrapping label >= 6 chars wide, short
  labels not taller than 6 lines, no flag control off its designed aspect by > 5%, no blank flag.
* **Battle report clipped**: `Dialogs.frame` now has a fixed footer slot (`foot`); `BattleReportView` puts title + verdict in the fixed header, the scrolling body
  in the middle (no nested scroll for the factor table) and the Next/Close button in the footer; the stray yellow "clash" dashes are gone and the unit-square
  area is sized from the unit count. Covered for land, naval, proposal and the longest event in `ui_layout_check` (`UiFixtures` in `tests/ui_fixtures.gd`).
* Tooling: `ui_shots` takes `size=WxH scenario=id:TAG`; `tools/pack_test.sh` runs suites from an exported PCK (`test_runner` now accepts `*.gd.remap`).

## Map labels, token touch areas, pinned options (WS-AM)
* `LabelPlacer` (screen-space hash grid): army tokens and city glyphs are obstacles; city names (right / left / clear of the token) and province names (below / lower, biggest provinces first) are placed in priority order and hidden when everything collides.
* Ghost / army tokens keep their small look; `ArmyTokenPainter.hit_pid` gives them a 22 dp (min 26 px) invisible touch radius plus the `TapRecognizer` slop (smaller for far-zoom dots), used by `GestureLayer` taps and long presses.
* Country select pins scope + difficulty above "Begin campaign" when the virtual height is < 640 px (854x393 and 2000x900 phones); descriptions stay in the scroll body.
* Borders bug: `BorderLines.setup` appended ids to a packed-array copy, so every border read the class of entry 0 (no frontier / front / country styling anywhere). Not a GL limitation. `tests/border_probe.tscn` proves amber frontier pixels; `t_borders` asserts the ids.
