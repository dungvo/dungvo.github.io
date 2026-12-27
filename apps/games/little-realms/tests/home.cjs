// Play on a fresh mobile-sized Chrome profile, without editing game state.
const {chromium}=require('playwright');
(async()=>{
 const b=await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
 try {
 const t=await b.newPage({viewport:{width:812,height:375},hasTouch:true,isMobile:true});
 const events=[],errors=[],start=Date.now();
 let starts=0;
 t.on('pageerror',e=>errors.push(e.message));
 t.on('console',m=>{
  const s=m.text();
  if(/HOME_|GARDEN_|P0[0-6]_|JOURNEY_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(Date.now()-start,s.slice(0,350));
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s);
  if(s.startsWith('Godot Engine'))starts++;
  events.push(s)
 });
 const until=async (msg,limit=160000)=>{
  const deadline=Date.now()+limit;
  while(!events.some(s=>s.includes(msg))){
   if(Date.now()>deadline||errors.length){await shot('FAIL');throw Error(errors[0]||'Missing '+msg)};
   await t.waitForTimeout(180)
  }
  events.splice(0,events.findIndex(s=>s.includes(msg))+1)
 };
 async function shot(label){
  await t.waitForTimeout(600);
  const buf=await t.screenshot({type:'jpeg',quality:75});
  for(const chunk of buf.toString('base64').match(/.{1,6000}/g))console.log('SHOT'+label+' '+chunk);
 }
 const url=process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/story/';

 const tap=async(msg,x=725,y=329)=>{
  await t.waitForTimeout(580);await t.touchscreen.tap(x,y);
  await until(msg,x===406?14000:(msg==="P00_STEP 5"?218000:120000));
 };
 const key=async(k,msg)=>{
  await t.waitForTimeout(550);await t.keyboard.press(k);
  if(msg)await until(msg)
 };
 const reload=async msg=>{
  await t.waitForTimeout(580);events.length=0;
  await t.reload();await until(msg,25000)
 };
 const path=process.argv[2];
 const route=async(i)=>{
  await tap('HOME_PLAN',583,29)
  if(i===1)await shot('PLAN')
  await tap('GARDEN_SELECT '+(17+i),i%2===0?472:615,62+30*Math.floor(i/2))
  await until('HOME_AT '+i)
  await t.waitForTimeout(1190)
 }
 const places=['PORCH','LOUNGE','KITCHEN','BED','BATH','LAB','ORCHARD','TEA','GATE','ENTRY','TINY','BACK'];
 const flags=['','tv','kettle','cool','rain','study','orange','lantern'];
 const visit=async i=>{
  await route(i)
  if(flags[i])await tap('HOME_USE '+flags[i]+' true')
  await shot(places[i])
 };
 if(path==='return'){
  await t.goto(new URL('../releases/p04-r2/?p=4',url).href)
  await until("JOURNEY_READY 4 0",55000);
  await tap('P04_BIG true',600,327);
  await t.goto(url);
  await until('P04_RESTORE 0');await until('JOURNEY_READY 4 0');
  await route(0);await shot('COURT');
  await route(10);await shot('TINY')
 }else{
  await t.goto(url+'?home=1')
  await until("HOME_READY",55000)
  await until('JOURNEY_READY 4 0')
  if(path==='rooms'){
   await shot('START')
   await visit(1);await visit(2);
   await key('f','HOME_VIEW false');await shot('CHASE');
   await reload('JOURNEY_READY 4 0')
   await tap('HOME_USE kettle false')
  }else if(path==='lab'){
   await visit(5);await visit(4);await visit(3)
   await reload('JOURNEY_READY 4 0');await shot('SAVED')
   await tap('HOME_USE cool false')
  }else if(path==='yard'){
   await visit(7);await visit(6);await visit(11);await visit(8)
  }else if(path==='walk'){
   await shot('START');
   await t.keyboard.down('w')
   await until('GARDEN_ZONE Hiên trước')
   await shot('DOOR')
   await until('GARDEN_ZONE Sảnh giữa');await t.keyboard.up('w')
   await shot('HALL')
   await tap('P04_ACTION shrink',600,329)
   await shot('ZOOM')
   await until('P04_BIG false');await shot('SMALL')
   await tap('P04_BIG true',600,329);await shot('FULL')
   await key('Escape');await t.waitForTimeout(850);await shot('PAUSE')
   await key('Enter')
   await route(11)
  }else throw Error('Invalid test route')
 }
 if(errors.length)throw Error(errors[0]);
 console.log('PASS HOME',path)
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
