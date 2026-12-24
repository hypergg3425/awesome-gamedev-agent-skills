const { chromium, devices } = require('playwright');
const fs = require('fs');
exports.launch = async function (opts) {
  opts = opts || {};
  const browser = await chromium.launch({
    executablePath: '/opt/pw-browsers/chromium',
    args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--no-sandbox', '--use-angle=swiftshader'],
  });
  const ctx = await browser.newContext({
    viewport: { width: 393, height: opts.height || 851 }, deviceScaleFactor: opts.dsf || 2, isMobile: opts.mobile !== false, hasTouch: opts.mobile !== false,
    userAgent: 'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36',
  });
  const page = await ctx.newPage();
  const logs = [];
  page.on('console', m => { const t = m.text(); logs.push(t); if (opts.echo) console.log('  >', t.slice(0, 200)); });
  page.on('pageerror', e => { logs.push('PAGEERROR ' + e.message); console.log('PAGEERROR', e.message); });
  return { browser, ctx, page, logs };
};
exports.stageTap = async function (page, vx, vy) {
  const st = await page.evaluate(() => ({ r: window.__imperium.rotated, iw: window.__imperium.iw }));
  if (st.r) await page.touchscreen.tap(st.iw - vy, vx); else await page.touchscreen.tap(vx, vy);
};
exports.sleep = ms => new Promise(r => setTimeout(r, ms));
exports.waitLog = async function (logs, pat, timeout) {
  const t0 = Date.now();
  while (Date.now() - t0 < (timeout || 120000)) {
    const i = logs.findIndex(l => l.includes(pat));
    if (i >= 0) return logs[i];
    await exports.sleep(200);
  }
  throw new Error('timeout waiting for ' + pat);
};
exports.swipe = async function (page, x0, y0, x1, y1, steps, dtMs) {
  const cdp = await page.context().newCDPSession(page);
  const pt = (x, y) => [{ x, y, id: 1 }];
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: pt(x0, y0) });
  for (let i = 1; i <= steps; i++) {
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: pt(x0 + (x1 - x0) * i / steps, y0 + (y1 - y0) * i / steps) });
    await exports.sleep(dtMs);
  }
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  await cdp.detach();
};
exports.startFlow = async function (page, logs) {
  await page.goto('http://localhost:' + (process.env.PORT || 8099) + '/index.html?perf', { waitUntil: 'load' });
  await page.addInitScript(() => {});
  await page.tap('#start');
  await exports.waitLog(logs, 'menu_ready', 240000);
  await exports.sleep(2500);
  await page.touchscreen.tap(290, 150);
  await exports.sleep(3000);
  await page.touchscreen.tap(95, 645);
};
exports.pinch = async function (page, cx, cy, d0, d1, steps, dtMs) {
  // screen-css coordinates; fingers placed along the screen y axis
  const cdp = await page.context().newCDPSession(page);
  const pts = d => [{ x: cx, y: cy - d / 2, id: 1 }, { x: cx, y: cy + d / 2, id: 2 }];
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: pts(d0) });
  for (let i = 1; i <= steps; i++) {
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: pts(d0 + (d1 - d0) * i / steps) });
    await exports.sleep(dtMs);
  }
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  await cdp.detach();
};
exports.windows = function (logs, startIdx, endIdx) {
  // pair fps and draws lines in [startIdx, endIdx)
  const out = [];
  let fps = null;
  for (let i = startIdx; i < endIdx; i++) {
    const l = logs[i];
    let m = l.match(/\[perf\] fps=([\d.]+)/);
    if (m) fps = parseFloat(m[1]);
    m = l.match(/draws=(\d+) prims=(\d+) objs=(\d+) process_ms=([\d.]+)(?: zoom=([\d.]+))?/);
    if (m && fps !== null) { out.push({ fps, draws: +m[1], prims: +m[2], objs: +m[3], proc: +m[4], zoom: m[5] ? +m[5] : null }); fps = null; }
  }
  return out;
};
