# Mobile UI (workstream Q)

Findings from a real-phone test (~2000x900 px Android phone, landscape, Turkish) and what was changed.

## 1. Scale
* **Cause of the "huge" UI:** the project stretches a 1280x720 base viewport (`canvas_items`, `expand`) and `Layout.apply()`
  then set one virtual pixel = 1 dp (`dpi/160`, clamped so that at least 360 virtual px of height remain). A 420 dpi
  2000x900 phone therefore got 800x360 virtual px, i.e. 22 px body text became 55 physical px (22 dp).
* **Fix:** `Layout.DENSITY = 1.6`: on touch devices one virtual pixel is 1/1.6 dp. The same phone now lays out ~1220x549
  virtual px (~1.5x more content). Body text is ~14 dp, touch targets stay >= 44 dp (`Layout.MIN_TOUCH_DP`, caps by screen
  height), the smallest font on touch devices is 16 virtual px (`Layout.MIN_TOUCH_FONT`, ~10 dp; applied by `UI.fs`).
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

## 3. Ad banner
Banner only. `AdManager` now requests an anchored adaptive banner of **320 dp width** (about 50 dp tall) instead of the full-width one,
and the fallback reservation uses the real screen density (`Layout.dpi()/160`). `UI.bottom_reserve()` returns the banner height in
virtual px; Campaign layout, menus (`Nav.safe_root`), dialogs and the tutorial subtract it. `ui_layout_check` takes `ad_reserve=<dp>`.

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
* Banner height is measured by the plugin on a device; the emulated value in tests is `ad_reserve` dp.
* Smallest text (Tiny) is ~10 dp on a 420 dpi phone.
