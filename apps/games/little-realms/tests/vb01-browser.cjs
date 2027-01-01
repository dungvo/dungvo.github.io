// GAME_URL is a deployed VB01 directory, or a local HTTP mirror.
// Use Playwright's installed Chromium or specify CHROME_BIN. Never modify game state.
const { chromium } = require('playwright');
const fs = require('node:fs');
const assert = require('node:assert/strict');
const touch = process.argv.includes('--touch');
const dir = process.env.PROOF_DIR || 'proof';
const url = process.env.GAME_URL || 'https://dungvo.github.io/apps/games/little-realms/releases/vb01-r3/';
const size = touch ? {width:812,height:375} : {width:1100,height:650};
(async () => {
 const browser = await chromium.launch({proxy:process.env.TEST_PROXY ? {server:process.env.TEST_PROXY}:undefined,executablePath:process.env.CHROME_BIN || undefined,
  args:process.env.SOFTWARE_GL ? ['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader'] : []});
 try {
  const page = await browser.newPage({viewport:size,hasTouch:touch});
  const log=[],errors=[];
  page.on('console',m=>{
   let line=m.text();
   if (/SCRIPT ERROR|SHADER ERROR|Failed to load script|Compilation failed/.test(line)) errors.push(line);
   if (/SCOUT_GLB_READY|VB01_|Godot Engine|WebGL/.test(line)) {log.push(line); console.log(Date.now(),line);}
  });
  page.on('pageerror',err=>errors.push(String(err)));
  fs.mkdirSync(dir,{recursive:true});
  const shot=async name=>page.screenshot({path:dir+'/'+(touch?'touch':'desktop')+'-'+name+'.jpg',quality:91,timeout:160000});
  const wait=async line=>{
   const end=Date.now()+240000;
   while(!log.includes(line)&&Date.now()<end&&!errors.length) await new Promise(resolve=>setTimeout(resolve,150));
   assert.deepEqual(errors,[]);
   assert.ok(log.includes(line),'Missing '+line);
  };
  console.log(url,browser.version(),size,Date.now());
  const res=await page.goto(url,{timeout:90000});
  assert.equal(res.status(),200);
  await wait('VB01_READY');
  assert.ok(log.some(line=>/^SCOUT_GLB_READY [1-9][0-9]+/.test(line)),"Missing Blender model");
  const switchModel=async (mode,stage)=>{
   if(touch) await page.touchscreen.tap(size.width-165,25);
   else await page.keyboard.press('c');
   await wait('VB01_MODEL '+mode+' STAGE '+stage);
  };
  await shot('start');
  const session=await page.context().newCDPSession(page);
  const send=(type,y)=>session.send('Input.dispatchTouchEvent',{type,touchPoints:y?[{x:62,y,id:1}]:[]});
  if(touch){await send('touchStart',319);await send('touchMove',218);}
  else await page.keyboard.down('ArrowUp');
  await wait('VB01_STAGE 1');
  if(touch) await send('touchEnd'); else await page.keyboard.up('ArrowUp');
  await switchModel(1,1);
  await shot('walk');
  if(touch){await send('touchStart',319);await send('touchMove',218);}
  else await page.keyboard.down('ArrowUp');
  await wait('VB01_STAGE 2');
  if(touch) await send('touchEnd'); else await page.keyboard.up('ArrowUp');
  await shot('lamp');
  await switchModel(0,2);
  if(touch) await page.touchscreen.tap(size.width-54,size.height-25);
  else await page.keyboard.press('r');
  const end=Date.now()+75000;
  while(log.filter(x=>x==='VB01_STAGE 0').length<2&&Date.now()<end) await page.waitForTimeout(250);
  assert.equal(log.filter(x=>x==='VB01_STAGE 0').length,2);
  if(touch)await page.touchscreen.tap(size.width-54,25);
  else await page.mouse.click(size.width-78,39);
  await wait('VB01_CAMERA true');
  await page.waitForTimeout(1300);
  await shot('near');
  await switchModel(1,0);
  await shot('adventure');
  assert.deepEqual(errors,[]);
  console.log('PASS VB01 browser',touch?'touch':'keyboard');
 }finally{await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
