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
  if(/GARDEN_|P0[0-6]_|JOURNEY_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(Date.now()-start,s.slice(0,350));
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s);
  if(s.startsWith('Godot Engine'))starts++;
  events.push(s)
 });
 const until=async (msg,limit=115000)=>{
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
 const mark=async i=>{
  await tap("GARDEN_MAP",590,278);
  if(i===1)await shot('MAP');
  await tap('GARDEN_SELECT',(i%2===1)?472:615,62+30*Math.floor((i-1)/2));
 };
 const enter=async()=>{
  await t.goto(url+'?p=4');
  await until("JOURNEY_READY 4 0",60000)
 };
 if(['mushroom','honey','kite'].includes(path)){
  const i=['mushroom','honey','kite'].indexOf(path);
  await enter();
  await key('c','P04_BIG true');
  await mark(15+i);await until('GARDEN_AT '+(14+i));
  await shot('WIDE');
  await tap('P04_ACTION shrink',600,327);
  await t.waitForTimeout(1600);await shot('ZOOM');
  await until('P04_BIG false');await shot('CLOSE');
  for(let j=1;j<4;j++){
   await tap('GARDEN_AT -1');
   if(j===1)await shot('TASK');
   const event='GARDEN_TASK '+i+' '+j;
   if(i===2&&j===3){
    for(let n=0;n<18;n++){
     await t.waitForTimeout(875);
     if(events.some(e=>e.includes(event)))break;
     await t.touchscreen.tap(725,329)
    }
    await until(event,22000)
   }else await tap(event);
   if(j===2)await reload('JOURNEY_READY 4 0')
  }
  await shot('CHANGE');
  await tap('GARDEN_GIFT '+i);
  await until('GARDEN_AT -1');
  await reload('JOURNEY_READY 4 0');
  await shot('HOME');
  await key('c','P04_BIG true');await shot('AFTER');
 }else if(path==='canal'){
  await enter();
  await shot('START');
  await mark(1);await until("GARDEN_AT 7");await shot("DOOR");
  await tap("GARDEN_SELECT 8");await until("GARDEN_ZONE Cống");
  await t.waitForTimeout(4000);await shot("PIPE");
  await until("GARDEN_AT 8");await shot('PEARL');
  await key('c','GARDEN_DENIED');
  await tap('GARDEN_GEM');await reload('JOURNEY_READY 4 0');
  await tap("GARDEN_AT 9");await shot("WHEEL");
  await tap("GARDEN_WHEEL");
  await tap('GARDEN_AT 13');await shot('EXIT');
  await mark(6);await until("GARDEN_ZONE Lạch");await shot("LOTUS");await until("GARDEN_AT 10");
  await key('b','P04_BAG');await shot('BAG');
 }else if(path==='stream'){
  await t.goto(url);
  await until('JOURNEY_READY 4 0',60000);await shot('FIRST');
  await tap('P04_BIG true',600,327);await shot("BIG");
  await t.keyboard.down('w');
  await until("GARDEN_ZONE Bãi");await shot("WATER");
  await until("GARDEN_CROSS stream");await t.keyboard.up('w');
  await tap("P04_BIG false",600,327);
  await mark(5);await until("GARDEN_AT 11");
  await tap("P04_STEP 5");await shot('FERRY');
  await key('Enter','P05_READY 0 false false false false');await shot('TOWN');
  await key('r','GARDEN_RETURN 5');await shot('RETURN');
 }else if(path==='edge'){
  await t.goto(url+'?p=0');await until('JOURNEY_READY 0 0',50000);
  await t.keyboard.down("s");await until("GARDEN_RETURN 0");await t.keyboard.up('s');
  await shot('PORCH');
  await mark(8);await until("GARDEN_AT 1");await tap('JOURNEY_SCENE 1 0');
  await shot('ROOT');await tap("GARDEN_RETURN 1",578,30);
  await reload("JOURNEY_READY 4 0");await shot('GARDEN');
 }else if(path==='old'){
  await t.goto(new URL('../releases/p06-r1/?p=4',url).href);
  await until('JOURNEY_READY 4 0',50000);await tap('P04_AT 0');await tap('P04_STEP 1');
  await tap('P04_BIG true');await t.goto(url);
  await until('P04_RESTORE 2 false false false false');await until('JOURNEY_READY 4 2');await shot("LEGACY");
  await key('c','P04_BIG false');await reload('JOURNEY_READY 4 2');
  const current=()=>t.evaluate(()=>localStorage.getItem('lr.journey.v1'));
  const saved=await current();
  if(!saved?.includes('pearl='))throw Error('Missing P04 r2 fields');
  await t.goto(new URL('../releases/p06-r1/?p=5',url).href);
  await until('JOURNEY_READY 5 0',50000);
  if(await current()!==saved)throw Error('P06 changed the garden');
  await t.goto(url);await until('JOURNEY_READY 4 2',50000);
  console.log('PASS P06 kept garden');
 }else if(path==='ford'){
  await enter();
  await tap('P04_BIG true',600,327);
  await tap('GARDEN_CROSS stream');
  await until('GARDEN_AT -1');
  await tap('P04_BIG false');
  await tap('P04_STEP 5');await shot('FORD');
 }else throw Error('Missing garden mode');
 if(errors.length)throw Error(errors[0]);
 console.log("PASS GARDEN",path)
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
