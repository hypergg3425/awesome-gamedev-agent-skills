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

## Known limits
* Banner height is measured by the plugin on a device; the emulated value in tests is `ad_reserve` dp.
* Smallest text (Tiny) is ~10 dp on a 420 dpi phone.
