// Only the migration test seeds the main slot, using data produced directly by archived r5.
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
  if(/GUARD_|POST_|FEST_|ORCHARD_|HOME_|GARDEN_|P0[0-6]_|JOURNEY_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(Date.now()-start,s.slice(0,350));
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
  await until(msg,60000);
 };
 const key=async(k,msg)=>{
  await t.waitForTimeout(550);await t.keyboard.press(k);
  if(msg)await until(msg)
 };
 const reload=async msg=>{
  await t.waitForTimeout(580);events.length=0;
  await t.reload();await until(msg,25000)
 };
 const mode=process.argv[2];
 const startPost=async()=>{
  await t.goto(url+'?ants=1');await until('POST_READY');await until('JOURNEY_READY 4 0');await shot('POST');
  await tap('P04_ACTION shrink');await shot('ZOOM');await until('P04_BIG false');await shot('TINY');
  await tap('ORCHARD_ENTER 8');await shot('PICK')
 };
 const choose=async i=>{await tap('GUARD_CLAN '+i,263+125*i,277);await shot('RIDE'+i)};
 const proceed=async i=>{
  await tap('GUARD_MOVE '+i);await shot('BRIDGE'+i);await until('GUARD_BATTLE '+i);await shot('RIVAL'+i)
 };
 const battle=async i=>{
  const end=Date.now()+110000;
  let imageTaken=false,open=false,shield=false,shots=0;
  while(Date.now()<end){
   const has=msg=>events.some(s=>s.includes(msg));
   if(has('GUARD_LOST')){await shot('DOWN');throw Error('Guard down '+i)}
   if(has('GUARD_SAFE '+i)){await until('GUARD_SAFE '+i);await until('GUARD_READY safe '+i);await shot('SAFE'+i);return}
   if(has('GUARD_CUE ')){
    await until('GUARD_CUE ');
    await t.touchscreen.tap(725,277);
    if(!shield){shield=true;await shot('WALL'+i)}
    continue
   }
   if(has('GUARD_MARK ')){
    await until('GUARD_MARK ');open=false;
    if(!imageTaken){imageTaken=true;await shot('WARN'+i)}
    continue
   }
   if(has('GUARD_OPEN ')){await until('GUARD_OPEN ');open=true}
   if((i<2||open)&&shots<55){await t.touchscreen.tap(724,329);shots++}
   await t.waitForTimeout(375)
  }
  await shot('TIMEOUT');throw Error('battle '+i)
 };
 if(mode==='route'||mode==='preview'){
  await startPost();await choose(0);
  for(let i=0;i<3;i++){
   await proceed(i);await battle(i);
   await tap(i===2?'GUARD_VICTORY 1':'GUARD_RESCUE '+(i+1));
   await shot('POST'+(i+1));
   if(i===0&&mode==='route'){await reload('GUARD_ENTER 0 1');await shot('RESTORE')}
  }
  await tap('GUARD_HOME 1');await shot('BACK');
  await tap('ORCHARD_RIDE 1',185,280);await shot('ESCORT');
  await reload('ORCHARD_RESTORE 0');await shot('AWARD');
  await key('x','ORCHARD_RIDE 0');await key('c','P04_ACTION grow');await until('P04_BIG true');await shot('LARGE')
 }else if(mode==='camp'){
  await startPost();await choose(1);await proceed(0);
  await until('GUARD_MARK 0');await shot('DANGER');await key('Escape');await shot('PAUSE');
  await key('Escape');await until('GUARD_LOST 0',130000);await shot('LOST');
  await tap('GUARD_RETRY 0');await shot('RETRY');
  await key('c','ORCHARD_EXIT 8');await shot('OUT');await tap('GUARD_ENTER 1 0');
  await shot('REJOIN')
 }else if(mode==='plan'){
  await t.goto(url+'?home=1');await until('JOURNEY_READY 4 0');
  await tap('ORCHARD_RUN true',181,329);
  await tap('HOME_PLAN',583,29);await shot('MAP');
  await tap('GARDEN_SELECT 36',450,331);await until('HOME_AT 19');await shot('FIELD');
  await tap('P04_BIG false');await tap('ORCHARD_ENTER 8');
  await choose(2);await tap('GUARD_MOVE 0');await until('GUARD_BATTLE 0');
  await until('GUARD_CUE 0');await t.keyboard.press('e');await until('GUARD_PARRY 0',15000);
  await shot('PARRY');await key('m');await shot('HELP');await key('Escape');await key('c','ORCHARD_EXIT 8')
 }else if(mode==='move'){
  await startPost();await choose(2);
  const cd=await t.context().newCDPSession(t);
  const fingers=(x,y)=>[{x:79,y,id:0},{x,y:176,id:1}];
  const multi=(type,touchPoints)=>cd.send('Input.dispatchTouchEvent',{type,touchPoints});
  await multi('touchStart',fingers(608,283));
  for(let i=1;i<=7;i++){await multi('touchMove',fingers(608-3*i,283-8*i));await t.waitForTimeout(70)}
  await t.waitForTimeout(570);await shot('MOVING');await multi('touchEnd',[]);
  await shot('STOP');await key('Escape');await shot('HALT');
  await reload('GUARD_ENTER 2 0');await shot('RESUME');
  await key('c','ORCHARD_EXIT 8');await key('c','P04_BIG true')
 }else if(mode==='upgrade5'){
  const arch=new URL('../releases/p04-r5/?night=1',url).href;
  await t.goto(arch);await until('JOURNEY_READY 4 0',74000);
  await tap('ORCHARD_RUN true',181,329);await tap('GARDEN_SELECT 34',181,234);
  await until('HOME_AT 17');await tap('P04_BIG false');await tap('ORCHARD_ENTER 6');await shot('OLD');
  const old=await t.evaluate(()=>localStorage.getItem('lr.riverguard.backup'));
  if(!old||await t.evaluate(()=>localStorage.getItem('lr.journey.v1')))throw Error('Archive is not isolated');
  await t.evaluate(v=>{localStorage.setItem('lr.journey.v1',v);localStorage.removeItem('lr.riverguard.backup')},old);
  await t.goto(url);await until('ORCHARD_RESTORE 6');await until('JOURNEY_READY 4 0');
  if(old!==await t.evaluate(()=>localStorage.getItem('lr.riverguard.backup')))throw Error('Lost r5');
  await shot('NEW');await tap('FEST_DAIS');await tap('FEST_PATTERN 0');await until('FEST_LISTEN 0');
  for(let j of [0,2,1])await key(String(j+1),'FEST_NOTE 0');
  await reload('ORCHARD_RESTORE 6');await shot('ADVANCE');
  const current=await t.evaluate(()=>localStorage.getItem('lr.journey.v1'));
  await t.goto(arch);await until('JOURNEY_READY 4 0');await key('n','FEST_HOUR false');
  if(current!==await t.evaluate(()=>localStorage.getItem('lr.journey.v1')))throw Error('Old writes into live slot');
 }else throw Error('Unknown path');
 if(errors.length)throw Error(errors[0]);
 if(observed!==expected)throw Error('Unexpected build '+observed+' / '+expected);
 console.log('PASS GUARD',mode);
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
