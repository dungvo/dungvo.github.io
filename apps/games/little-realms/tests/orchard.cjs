// Play on a fresh mobile-sized Chrome profile, without editing game state.
const {chromium}=require('playwright');
const {readFileSync}=require('node:fs');
const {createHash}=require('node:crypto');
const digest=bytes=>createHash('sha256').update(bytes).digest('hex');
const expected=digest(readFileSync(__dirname+'/../story/journey.bin'));
(async()=>{
 const b=await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
 try {
 const t=await b.newPage({viewport:{width:812,height:375},hasTouch:true,isMobile:true});
 const events=[],errors=[],start=Date.now();
 let observed='';
 t.on('response',async response=>{
  if(!response.url().includes('/story/journey.bin'))return;
  try{observed=digest(await response.body());console.log('PACK',observed)}
  catch(e){errors.push(e.message)}
 });

 t.on('pageerror',e=>errors.push(e.message));
 t.on('console',m=>{
  const s=m.text();
  if(/ORCHARD_|HOME_|GARDEN_|P0[0-6]_|JOURNEY_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(Date.now()-start,s.slice(0,350));
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s);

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
 await t.goto(url+'?home=1')
 await until('JOURNEY_READY 4 0',74000)
 if(path==='tour'){
  const turn=async(dx,dy=0)=>{
   await t.mouse.move(584,167)
   await t.mouse.down()
   await t.mouse.move(584+dx,167+dy,{steps:7})
   await t.mouse.up()
   await t.waitForTimeout(1900)
  }
  await key('f','HOME_VIEW true')
  await turn(-120,24)
  await shot('PARK')
  await tap('ORCHARD_RUN true',182,332)
  await tap('GARDEN_SELECT 29')
  await until('HOME_AT 12')
  await turn(-153,30)
  await shot('NURSERY')
  await turn(178)
  await turn(153)
  await shot('SHELVES')
  await route(13)
  await turn(30,-139)
  await turn(0,-130)
  await shot('TREES')
 }else if(path==='house'){
  await shot('START')
  await key('r','ORCHARD_RUN true')
  await route(12)
  await shot('ROOM')
  await key('c','P04_ACTION shrink')
  await shot('MID')
  await until('P04_BIG false')
  await shot('TINY')
  await key('c','P04_BIG true')
  await shot('RETURN')
 }else if(path==='legacy'){
  const current=()=>t.evaluate(()=>localStorage.getItem('lr.journey.v1'));
  await route(1);
  await tap('HOME_USE tv true');
  const before=await current();
  if(!before)throw Error('No journey at new house');
  await t.goto(new URL('../releases/p04-r3/?home=1',url).href)
  await until('JOURNEY_READY 4 0')
  await route(2)
  await tap('HOME_USE kettle true')
  await shot('R3')
  if((await current())!==before)throw Error('New save changed from old release')
  await t.goto(url)
  await until('P04_RESTORE 0')
  await until('JOURNEY_READY 4 0')
  await tap('HOME_USE tv false')
  await shot('R4')
 }else if(path==='plants'){
  await route(0)
  await route(13);await shot('ANT')
  await route(14);await shot('GUAVA')
  await route(15);await shot('POND')
  await route(16);await shot('DRAIN')
 }else if(['trip','water','lock'].includes(path)){
  await tap('ORCHARD_RUN true',182,332)
  const approach=async k=>{
   await route(11+k)
   await tap('P04_BIG false')
   await tap('ORCHARD_ENTER '+k)
   await shot('ENTER'+k)
  }
  const leave=async k=>tap('ORCHARD_EXIT '+k,595,330)
  const step=async(k,j)=>{
   await tap('ORCHARD_NEAR '+k+' '+(j-1))
   await tap('ORCHARD_STEP '+k+' '+j)
  }
  const battle=async(n)=>{
   await tap('ORCHARD_NEAR 2 '+n)
   await tap('ORCHARD_BATTLE '+n)
   await shot('DUEL'+n)
   for(let i=0;i<15;i++){
    await t.waitForTimeout(535)
    await t.touchscreen.tap(723,329)
    await t.waitForTimeout(220)
    if(events.some(s=>s.includes('ORCHARD_STEP 2 '+(n+1))))break
   }
   await until('ORCHARD_STEP 2 '+(n+1),11000)
  }
  if(path==='trip'){
   await approach(1)
   await until('ORCHARD_LEVEL 1')
   await shot('CHAIR')
   await tap('ORCHARD_LEVEL 2')
   await shot('DESK')
   await reload('JOURNEY_READY 4 0')
   await step(1,1)
   await leave(1)
   await approach(2)
   await step(2,1)
   await battle(1)
   await battle(2)
   await step(2,4)
   await tap('ORCHARD_RIDE 1',185,282)
   await shot('RIDER')
   await leave(2)
   await approach(3)
   for(let i=1;i<=3;i++)await step(3,i)
   await shot('NECTAR')
   await leave(3)
  }
  if(path!=='lock'){
   await approach(4)
   for(let i=1;i<=4;i++)await step(4,i)
   await shot('FISH')
   await leave(4)
   if(path==='trip'){
    await tap('ORCHARD_BOND')
    await shot('WINGS')
    await reload('JOURNEY_READY 4 0')
    await shot('SAVED')
   }
  }
  await approach(5)
  await step(5,1)
  await shot('LOCK')
  await leave(5)
  await key('c','P04_BIG true')
  await shot('BACK')
 }else throw Error('Unknown path')
 if(errors.length)throw Error(errors[0])
 if(observed!==expected)throw Error('Unexpected build '+observed+' / '+expected)
 console.log('PASS ORCHARD',path)
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
