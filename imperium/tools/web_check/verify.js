const L = require('./lib.js');
(async () => {
  const { browser, page, logs } = await L.launch({});
  await page.goto('http://localhost:8099/index.html?perf', { waitUntil: 'load' });
  await page.screenshot({ path: 'v_0_overlay.png' });
  await page.tap('#start');
  await L.waitLog(logs, 'menu_ready', 240000);
  await L.sleep(3000);
  await page.screenshot({ path: 'v_1_menu.png' });
  const st = await page.evaluate(() => JSON.stringify(window.__imperium));
  console.log('state', st);
  await page.touchscreen.tap(290, 150);
  await L.sleep(4000);
  await page.screenshot({ path: 'v_2_scen_a.png' });
  await L.swipe(page, 120, 300, 560, 300, 20, 30);   // along screen x = stage y (the list axis)
  await L.sleep(1500);
  await page.screenshot({ path: 'v_3_scen_b.png' });
  await L.swipe(page, 560, 300, 120, 300, 20, 30);
  await L.sleep(1500);
  await page.screenshot({ path: 'v_3b_scen_c.png' });
  await page.touchscreen.tap(95, 645);
  await L.sleep(15000);
  await page.screenshot({ path: 'v_4_nation.png' });
  await browser.close();
})().catch(e => { console.log(e); process.exit(1); });
