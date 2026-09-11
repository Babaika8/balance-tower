import {chromium} from '/Users/marcopolo/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright/index.mjs';
import fs from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const browser=await chromium.launch({headless:true,executablePath:'/Applications/Comet.app/Contents/MacOS/Comet'});
try {
  const page=await browser.newPage({viewport:{width:390,height:844},deviceScaleFactor:1});
  const errors=[];
  page.on('pageerror',e=>errors.push(e.message));
  page.on('console',m=>{if(m.type()==='error')errors.push(m.text());});
  await page.route('**/balance-tower-api.*/**',r=>r.fulfill({json:{leaderboard:[]}}));
  await page.route('**/sad.adsgram.ai/**',r=>r.fulfill({contentType:'application/javascript',body:'window.Adsgram={init:()=>({show:()=>Promise.reject(new Error("local smoke test"))})};'}));
  await page.goto(process.env.BT_TEST_URL || 'http://127.0.0.1:8784/',{waitUntil:'load',timeout:60000});
  await page.waitForFunction(()=>!document.querySelector('#status'),null,{timeout:60000});
  await page.waitForTimeout(2500);
  await page.screenshot({path:path.join(root,'web-full-zen.png')});
  await page.mouse.click(195,420);
  await page.waitForTimeout(2500);
  await page.screenshot({path:path.join(root,'web-full-zen-stone.png')});
  for(const skin of ['diner','airport','zen-return']) {
    await page.mouse.click(330,34);
    await page.waitForTimeout(2000);
    await page.screenshot({path:path.join(root,`web-full-${skin}.png`)});
  }
  const report={errors,bridge:await page.evaluate(()=>({ads:typeof window.BT_showAd,finish:typeof window.BT_finish})),viewport:{width:390,height:844}};
  await fs.writeFile(path.join(root,'verification-full-game.json'),JSON.stringify(report,null,2));
  console.log(JSON.stringify(report,null,2));
} finally {await browser.close();}
