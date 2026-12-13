const { chromium } = require(process.env.AOS_PLAYWRIGHT);
(async () => {
 const browser = await chromium.launch({headless:true,args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
 try {
 const page = await browser.newPage({viewport:{width:640,height:360},deviceScaleFactor:1});
 const errors=[];
 page.on('pageerror', e=>errors.push(String(e)));
 page.on('console',m=>{if(m.type()==='error'&&/SCRIPT ERROR|Parse Error|Invalid access|Failed to load script/.test(m.text()))errors.push(m.text())});
 await page.goto('http://127.0.0.1:8765/',{waitUntil:'load',timeout:60000});
 await page.waitForFunction(()=>!document.querySelector('#status'),{},{timeout:120000});
 await page.waitForTimeout(1500);
 const shot=async n=>page.screenshot({path:process.env.AOS_SHOTS+'/battle-v12-'+n+'.png'});
 await page.mouse.click(200,18); await page.waitForTimeout(300);await shot('gallery');
 for(const [i,name] of ['crescent','aim','starlight','guard-passive','aim-passive','heal','spear'].entries()){
 await page.mouse.click(230,93+i*33);
 await page.waitForTimeout(i===5?650:(i===3||i===4?480:1000));await shot(name);
 await page.waitForTimeout(1800);
 }
 await page.mouse.click(480,55);await page.mouse.click(90,148);await page.mouse.click(550,209);await page.waitForTimeout(300);await shot('weapons');
 if(errors.length) throw Error(errors.join('\n'));
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exit(1)});
