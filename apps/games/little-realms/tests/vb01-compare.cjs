// Capture unmodified gameplay with ordinary controls. Both releases share these two landmarks.
const {chromium}=require('playwright');
const fs=require('node:fs');
const assert=require('node:assert/strict');
(async()=>{
 const rev=process.argv[2];
 assert(['r3','r4'].includes(rev));
 const url=process.env.GAME_URL||'https://dungvo.github.io/apps/games/little-realms/releases/vb01-'+rev+'/';
 const dir=process.env.PROOF_DIR||'proof';
 fs.mkdirSync(dir,{recursive:true});
 const browser=await chromium.launch({executablePath:process.env.CHROME_BIN||undefined,
   args:process.env.SOFTWARE_GL?['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader']:[]});
 try{
  const page=await browser.newPage({viewport:{width:1100,height:650}});
  const log=[],errors=[];
  page.on('pageerror',e=>errors.push(String(e)));
  page.on('console',m=>{
   const s=m.text();
   if(/SCRIPT ERROR|SHADER ERROR|Compilation failed|Failed to load script/.test(s)) errors.push(s);
   if(/SCOUT_GLB_READY|VB01_|Godot Engine/.test(s)){log.push(s);console.log(s);}
  });
  const shot=name=>page.screenshot({path:dir+'/'+rev+'-'+name+'.jpg',quality:95,timeout:120000});
  async function wait(s){
   for(let i=0;i<1050&&!log.includes(s)&&!errors.length;i++)await page.waitForTimeout(200);
   assert.deepEqual(errors,[]);assert(log.includes(s),s);
  }
  console.log(url,browser.version(),'1100x650');
  await page.goto(url,{timeout:90000});
  await wait('VB01_READY');
  assert(log.some(s=>s.startsWith('VB01_'+rev.toUpperCase()+' ')));
  assert(log.some(s=>s.startsWith('SCOUT_GLB_READY ')));
  await page.mouse.click(1022,39);
  await wait('VB01_CAMERA true');
  const frames=n=>page.evaluate(async count=>{for(let i=0;i<count;i++)await new Promise(requestAnimationFrame)},n);
  await Promise.all([frames(22),page.waitForTimeout(2300)]);
  await shot('front');
  await page.keyboard.down('w');
  await wait('VB01_STAGE 1');
  await shot('stride');
  await wait('VB01_STAGE 2');
  // Keep holding W until the fixed path boundary. Give the pose time to settle.
  await Promise.all([frames(16),page.waitForTimeout(1800)]);
  await page.keyboard.up('w');
  await Promise.all([frames(10),page.waitForTimeout(1100)]);
  await shot('rear');
  await page.mouse.click(1022,39);
  await wait('VB01_CAMERA false');
  await Promise.all([frames(20),page.waitForTimeout(2000)]);
  await shot('wide');
  assert.deepEqual(errors,[]);
  console.log('PASS comparison',rev);
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
