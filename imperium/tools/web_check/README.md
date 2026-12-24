# Web build checks (Playwright, software GL)

```bash
godot --headless --path . --export-release "Web (GitHub Pages)" build/web/index.html
(cd build/web && python3 -m http.server 8099 &)
cd tools/web_check
NODE_PATH=$(npm root -g) node bench.js after     # begin-campaign / End-turn time, fps and triangles while idle and panning (PORT=8099)
NODE_PATH=$(npm root -g) node verify.js          # screenshots: start overlay, rotated menu, scenario list scroll, nation select
```
Chromium runs with `--use-gl=swiftshader` (software GL): numbers are relative, a phone GPU is a different machine.
The game prints `[perf] ...` lines to the console when the URL carries `?perf` (`&hide=borders,coast,overlay,fill,land,ocean` hides a layer).
Screen taps use the unrotated CSS screen coordinates of the 393x851 phone, so button positions are read off the screenshots.
