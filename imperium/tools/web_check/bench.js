const L = require('./lib.js');
const label = process.argv[2] || 'run';
const mark = (logs, name) => { const i = logs.findIndex(l => l.includes('[perf] ' + name + ' ')); return i; };
const tms = (logs, name, from) => { for (let i = from || 0; i < logs.length; i++) { const m = logs[i].match(new RegExp('\\[perf\\] ' + name + ' t=(\\d+)')); if (m) return +m[1]; } return NaN; };
(async () => {
  const { browser, page, logs } = await L.launch({});
  const res = { label };
  await L.startFlow(page, logs);
  await L.sleep(14000);
  await page.screenshot({ path: label + '_nat.png' });
  await page.touchscreen.tap(30, 700);
  await L.waitLog(logs, 'campaign_ready', 240000);
  res.begin_ms = tms(logs, 'campaign_ready') - tms(logs, 'begin_campaign');
  await L.sleep(7000);
  await page.touchscreen.tap(155, 430);   // skip tutorial
  await L.sleep(2500);
  await page.touchscreen.tap(330, 835);   // close province panel (x)
  await L.sleep(1500);
  await page.screenshot({ path: label + '_camp.png' });
  const phase = async (name, fn, ms) => {
    await L.sleep(3500);                      // let the window boundary pass
    const s = logs.length;
    const t0 = Date.now();
    await fn(ms);
    const e = logs.length;
    const w = L.windows(logs, s, e).slice(1);
    res[name] = w;
  };
  const panFor = async ms => { const t0 = Date.now(); let k = 0; while (Date.now() - t0 < ms) { await L.swipe(page, 300, k % 2 ? 250 : 650, 120, k % 2 ? 650 : 250, 18, 35); k++; } };
  await phase('idle_zoomed', async ms => L.sleep(ms), 7000);
  await phase('pan_zoomed', panFor, 9000);
  // zoom out to the world view
  for (let i = 0; i < 7; i++) { await L.pinch(page, 200, 500, 360, 60, 14, 30); await L.sleep(300); }
  await L.sleep(2500);
  await page.screenshot({ path: label + '_far.png' });
  await phase('idle_far', async ms => L.sleep(ms), 7000);
  await phase('pan_far', panFor, 9000);
  // end turn
  const s0 = logs.length;
  await page.touchscreen.tap(27, 760);
  try { await L.waitLog(logs, 'end_turn_done', 240000); } catch (e) { await page.screenshot({ path: label + '_fail.png' }); throw e; }
  res.end_turn_ms = tms(logs, 'end_turn_done', s0) - tms(logs, 'end_turn_start', s0);
  await L.sleep(2500);
  await page.screenshot({ path: label + '_after.png' });
  const avg = (a, k) => a.length ? +(a.reduce((x, y) => x + y[k], 0) / a.length).toFixed(1) : null;
  const sum = {};
  for (const k of ['idle_zoomed', 'pan_zoomed', 'idle_far', 'pan_far']) sum[k] = { n: res[k].length, fps: avg(res[k], 'fps'), prims: avg(res[k], 'prims'), draws: avg(res[k], 'draws'), proc_ms: avg(res[k], 'proc'), zoom: avg(res[k], 'zoom') };
  const zl = logs.filter(l => l.includes('zoom_')).slice(-2); console.log(zl.join('\n'));
  console.log(JSON.stringify({ label, begin_ms: res.begin_ms, end_turn_ms: res.end_turn_ms, ...sum }, null, 1));
  await browser.close();
})().catch(e => { console.log(e); process.exit(1); });
