// Smoke test the local release candidate or the exact deployed Pages URL.
const {chromium}=require('playwright');
(async()=>{
 const b=await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
 try{
 const t=await b.newPage({viewport:{width:812,height:375},hasTouch:true,isMobile:true});
 const events=[],errors=[];
 t.on('pageerror',e=>{errors.push(e.message);console.error(e.message)});
 t.on('console',m=>{
  const s=m.text();
  if(/P00_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(s.slice(0,350));
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s);
  events.push(s)
 });
 async function shot(label){
  const buf=await t.screenshot({type:'jpeg',quality:63});
  for(const chunk of buf.toString('base64').match(/.{1,6000}/g))console.log('SHOT'+label+' '+chunk);
 }
 const start=Date.now();
 await t.goto(process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/releases/p00-r1/');
 await t.locator('main').waitFor({state:'hidden',timeout:40000}).catch(async e=>{console.log(await t.locator('main').innerText());throw e});
 console.log('Load ms',Date.now()-start);
 await t.waitForTimeout(800);await shot('START');
 const until=async (msg,limit=200000)=>{
  const deadline=Date.now()+limit;
  while(!events.some(s=>s.includes(msg))){
   if(Date.now()>deadline||errors.length)throw Error(errors[0]||'Missing '+msg);
   await t.waitForTimeout(300)
  }
  console.log('Timing',msg,Date.now()-start);
  events.length=0
 }
 const reload=async step=>{
  await t.waitForTimeout(3400);events.length=0;
  await t.reload();await until('P00_RENDERED '+step,50000)
 }
 const cd=await t.context().newCDPSession(t);
 async function touch(type,x,y){
  await cd.send('Input.dispatchTouchEvent',{type,touchPoints:type==='touchEnd'?[]:[{x,y,id:1}]})
 }
 await touch('touchStart',79,300);await touch('touchMove',79,253);
 await t.waitForTimeout(900);await touch('touchEnd');
 await t.keyboard.down('w');await t.waitForTimeout(1150);await t.keyboard.up('w');
 await t.touchscreen.tap(696,29);await until('P00_WIDE true',10000);await t.waitForTimeout(1200);await shot('FAR');
 await t.touchscreen.tap(696,29);await until('P00_WIDE false',10000);
 for(let i=0;i<5;i++){
  await t.touchscreen.tap(727,332);await until('P00_GUIDE '+i,12000);
  if(i===0){await t.waitForTimeout(3400);await shot('WALK')}
  await until('P00_STEP '+(i+1));
  if(i===1)await reload(2);
  if(i===3)await shot('LAMP')
 }
 await shot('END');await reload(5);await t.keyboard.press('Enter');await reload(0);
 if(errors.length)throw Error(errors[0]);
 console.log('PASS P00 Pages journey and replay')
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
