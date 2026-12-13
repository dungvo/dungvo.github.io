const { chromium } = require(process.env.AOS_PLAYWRIGHT);
const fs = require('node:fs');
(async () => {
 const browser = await chromium.launch({headless:true,args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
 try {
  const page = await browser.newPage({viewport:{width:640,height:360},deviceScaleFactor:1});
  const errors=[];
  page.on('pageerror', e => errors.push(String(e)));
  page.on('console', m => {if(m.type()==='error' && /SCRIPT ERROR|Parse Error|Invalid access|Failed to load script/.test(m.text())) errors.push(m.text());});
  await page.goto('http://127.0.0.1:8765/',{waitUntil:'load',timeout:60000});
  await page.waitForFunction(() => !document.querySelector('#status'),{},{timeout:120000});
  await page.waitForTimeout(1500);
  await page.screenshot({path:process.env.AOS_SHOTS+'/rpg-map.png'});
  await page.mouse.click(90,148);
  await page.mouse.click(550,209);
  await page.waitForTimeout(500);
  await page.screenshot({path:process.env.AOS_SHOTS+'/rpg-inventory.png'});
  await page.mouse.click(250,155);
  await page.mouse.click(250,239);
  await page.waitForTimeout(300);
  if(errors.length) throw Error(errors.join('\n'));
  console.log('Web loaded; mouse interaction and real screenshots recorded.');
 } finally {await browser.close();}
})().catch(e=>{console.error(e);process.exit(1)});
