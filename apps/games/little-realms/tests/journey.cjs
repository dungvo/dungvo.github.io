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
  if(/P0[0-4]_|JOURNEY_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(Date.now()-start,s.slice(0,350));
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s);
  if(s.startsWith('Godot Engine'))starts++;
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
 const url=process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/story/';
 const short=process.argv.includes('--bridge');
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
 if(process.argv.includes('--legacy')){
  for(const i of [0,2,3,1]){
   await t.goto(new URL('../releases/p0'+i+'-r1/',url).href);
   await until('P0'+i+'_RENDERED 0',50000);
   const a=t.locator('#journey');
   if(!((await a.getAttribute('href'))||'').endsWith('story/?from='+i))throw Error('Missing link');
  }
  for(let i=0;i<6;i++){
   if(i!==3)await tap('P01_AT',733,278);
   await tap(i===4?'P01_LANDED':'P01_STEP '+(i<4?i+1:5))
  }
  await shot('LEGACY');
  const old=await t.evaluate(()=>localStorage.getItem('lr.p01.r1'));
  if(!old||!old.includes('step=5'))throw Error('Missing old save');
  await t.locator('#journey').tap();
  await until('JOURNEY_IMPORT 1 5',30000);
  await until('JOURNEY_SCENE 2 0 01000');
  await until('JOURNEY_READY 2 0');
  await tap('P02_AT 0');await tap('P02_STEP 1');
  await reload('JOURNEY_READY 2 1');
  if(old!==await t.evaluate(()=>localStorage.getItem('lr.p01.r1')))throw Error('Overwritten legacy save');
  if(errors.length)throw Error(errors[0]);
  console.log('PASS P00-P03 entries, P01 to story, strap and reload');
  return
 }
 if(short){
  await t.goto(url+'?p=4');await until('JOURNEY_READY 4 0',45000)
 }else{
  await t.goto(url);await until('JOURNEY_READY 0 0',45000);
  for(let i=0;i<5;i++)await tap('P00_STEP '+(i+1));
  await shot('LETTER');
  await tap('JOURNEY_SCENE 1 0 10000',406,220);
  for(let i=0;i<6;i++){
   if(i!==3)await tap('P01_AT',733,278);
   await tap(i===4?'P01_LANDED':'P01_STEP '+(i<4?i+1:5))
  }
  await key('Enter','JOURNEY_SCENE 2 0 11000');
  for(const m of ['AT 0','STEP 1','SIZE true','AT 1','STEP 2','AT 2','STEP 3','AT 3','SIZE false','STEP 4','SIZE true','AT 4','STEP 5'])await tap('P02_'+m);
  await key('Enter','JOURNEY_SCENE 3 0 11100');
  for(const m of ['AT 0','STEP 1','STEP 2','ROUTE 2 1'])await tap('P03_'+m);
  await until('P03_AT 2');
  await tap('P03_STEP 3');
  await tap('P03_ROUTE 3 2',725,278);
  await until('P03_STEP 4');
  await tap('P03_AT 4');await tap('P03_STEP 5');
  await shot('REPLY');
  await key('Enter','JOURNEY_SCENE 4 0 11110');
  if(starts!==1)throw Error('Restart');
  console.log('PASS seamless journey to P04')
 }
 await shot('GAP');
 await tap('P04_AT 0');await tap('P04_STEP 1');
 await tap('P04_BIG true');await shot('PORCH');
 await tap('P04_AT 2');await tap('P04_BAG false false');
 await shot('BAG');
 await tap('P04_STORAGE true',406,270);
 await key('Enter');
 await tap('P04_STEP 3');await tap('P04_AT 3');await tap('P04_STEP 4');
 await tap('P04_BIG false');await shot('ROPE');
 await tap('P04_SKILL '+(!short));await tap('P04_WORN');
 await reload('P04_RESTORE 4 true true true true');await until('JOURNEY_READY 4 4');
 await tap('P04_ACTION slide');await t.waitForTimeout(2800);await shot('SLIDE');
 await until('P04_SHORE true');await tap('P04_AT 4');await shot('VILLAGE');
 await tap('P04_STEP 5');await shot('END');
 await key('Enter','JOURNEY_BOOK 4 '+(short?'00001':'11111'));
 await shot('BOOK');await key('Escape');
 await reload('JOURNEY_READY 4 5');
 if(errors.length)throw Error(errors[0]);
 console.log('PASS P04 load, storage, bridge, equipment, reload, slide and journal')
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
