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
  if(/ORCHARD_|HOME_|GARDEN_|P0[0-6]_|JOURNEY_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(Date.now()-start,s.slice(0,350));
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
 await t.goto(url+'?home=1')
 await until('JOURNEY_READY 4 0',74000)
 if(path==='house'){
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
 }else if(path==='plants'){
  await route(0)
  await route(13);await shot('ANT')
  await route(14);await shot('GUAVA')
  await route(15);await shot('POND')
  await route(16);await shot('DRAIN')
 }else throw Error('Unknown path')
 if(errors.length)throw Error(errors[0])
 console.log('PASS ORCHARD',path)
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
