// Play on a fresh mobile-sized Chrome profile, without editing game state.
const {chromium}=require('playwright');
(async()=>{
 const b=await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
 try {
 const t=await b.newPage({viewport:{width:812,height:375},hasTouch:true,isMobile:true});
 const events=[],errors=[],start=Date.now();
 t.on('pageerror',e=>errors.push(e.message));
 t.on('console',m=>{
  const s=m.text();
  if(/P03_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(Date.now()-start,s.slice(0,350));
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s);
  events.push(s)
 });
 const until=async (msg,limit=140000)=>{
  const deadline=Date.now()+limit;
  while(!events.some(s=>s.includes(msg))){
   if(Date.now()>deadline||errors.length)throw Error(errors[0]||'Missing '+msg);
   await t.waitForTimeout(180)
  }
  events.splice(0,events.findIndex(s=>s.includes(msg))+1)
 };
 async function shot(label){
  await t.waitForTimeout(600);
  const buf=await t.screenshot({type:'jpeg',quality:75});
  for(const chunk of buf.toString('base64').match(/.{1,6000}/g))console.log('SHOT'+label+' '+chunk);
 }
 const reload=async step=>{
  await t.waitForTimeout(450);events.length=0;
  await t.reload();await until('P03_RENDERED '+step)
 };
 await t.goto(process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/releases/p03-r1/');
 await until('P03_RENDERED 0');await shot('START');
 const cd=await t.context().newCDPSession(t);
 const touch=(type,touchPoints)=>cd.send('Input.dispatchTouchEvent',{type,touchPoints});
 await touch('touchStart',[{x:80,y:299,id:1}]);
 await touch('touchStart',[{x:80,y:299,id:1},{x:570,y:190,id:2}]);
 await touch('touchMove',[{x:80,y:258,id:1},{x:550,y:202,id:2}]);
 await t.waitForTimeout(500);await touch('touchEnd',[]);
 await until('P03_DUAL',8000);
 for(let i=1;i<=3;i++){
  await t.keyboard.press('v');await until('P03_VIEW '+i%3);
  if(i===2)await t.waitForTimeout(500)
 }
 await t.keyboard.press('Escape');await t.waitForTimeout(600);await t.keyboard.press('Enter');
 const press=async (msg,y=329)=>{
  await t.waitForTimeout(550);await t.touchscreen.tap(724,y);await until(msg);
 };
 await press('P03_AT 0');await press('P03_STEP 1');await press('P03_STEP 2');
 await shot('FORK');
 await press('P03_ROUTE 2 1');
 await until('P03_ZONE 3');await shot('SHADE');
 await reload('2 1 ');
 await press('P03_GUIDE 2');await until('P03_AT 2');await shot('TREE');
 await press('P03_STEP 3');await press('P03_ROUTE 3 2',277);
 await until('P03_WAIT 3');await shot('WIND');
 await until('P03_STEP 4');await press('P03_AT 4');await press('P03_STEP 5');
 await shot('END');await reload('5 2');await t.keyboard.press('Enter');await reload('0 0 0');
 if(errors.length)throw Error(errors[0]);
 console.log('PASS P03 shade, zone reload, tree, wind, return and replay')
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
