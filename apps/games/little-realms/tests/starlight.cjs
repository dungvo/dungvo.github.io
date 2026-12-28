// Fresh mobile Chrome profiles. Only upgrade seeds a slot with bytes produced by the actual r4 engine.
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
  if(/FEST_|ORCHARD_|HOME_|GARDEN_|P0[0-6]_|JOURNEY_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(Date.now()-start,s.slice(0,350));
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
 const plan=async id=>{
  await tap('HOME_PLAN',583,29);
  if(id===17)await shot('PLAN');
  await tap('GARDEN_SELECT '+(17+id),id>=17?(id===17?191:320):id%2===0?472:615,id>=17?333:62+30*Math.floor(id/2));
  await until('HOME_AT '+id);
  await t.waitForTimeout(940);
 };
 const begin=async night=>{
  await t.goto(url+(night?'?night=1':'?home=1'));
  await until('JOURNEY_READY 4 0',67000);
 };
 const note=async(i,msg)=>tap(msg,313+i*93,281);
 const at=()=>t.evaluate(()=>localStorage.getItem('lr.journey.v1'));
 if(mode==='lights'){
  await begin(true);
  await shot('NIGHT');
  await tap('ORCHARD_RUN true',180,329);
  await plan(17);await shot('STAR');
  await tap('P04_ACTION shrink');await shot('ZOOM');await until('P04_BIG false');await shot('TINY');
  await tap('ORCHARD_ENTER 6');await shot('HOLLOW');
  await tap('FEST_DAIS');await shot('DAIS');
  await tap('FEST_PATTERN 0');await shot('PATTERN');
  await until('FEST_LISTEN 0');await note(1,'FEST_RETRY 0');await shot('RETRY');
  await tap('FEST_PATTERN 0');await until('FEST_LISTEN 0');
  await note(0,'FEST_NOTE 0 1');await note(2,'FEST_NOTE 0 2');await note(1,'FEST_NOTE 0 3');
  await reload('JOURNEY_READY 4 0');await shot('ROUND2');
  await tap('FEST_PATTERN 1');await until('FEST_LISTEN 1');
  for(const [j,i] of [1,0,2,0].entries())await note(i,'FEST_NOTE 1 '+(j+1));
  await until('FEST_FRIEND');await shot('FRIEND');
  await key('y','FEST_MEMORY 4');
  await until('FEST_LISTEN 2');await shot('EXTRA');
  await tap('ORCHARD_EXIT 6',594,327);await shot('GUIDE');
  await plan(18);await shot('JACK');
  await tap('P04_BIG false');await shot('GATE');
  await tap('ORCHARD_ENTER 7');await shot('PORT');
  for(let i=0;i<4;i++){
   let passed=false;
   for(let tryNo=0;tryNo<5&&!passed;tryNo++){
    events.length=0;
    await until('FEST_GO '+i,24000);
    await t.touchscreen.tap(726,329);
    await until('FEST_LAUNCH '+i,12000);
    const deadline=Date.now()+15000;
    while(!events.some(s=>s.includes('FEST_LAND')||s.includes('FEST_BOUNCE'))&&Date.now()<deadline)
     await t.waitForTimeout(90);
    passed=events.some(s=>s.includes('FEST_LAND '+(i+1)));
   }
   if(!passed)throw Error('No landing '+i);
   if(i===1){await reload('JOURNEY_READY 4 0');await shot('LAND');}
  }
  await shot('MASTER');await tap('FEST_PARADE');await shot('PARADE');
  await key('y','FEST_RACE');await shot('AGAIN');
  await reload('JOURNEY_READY 4 0');
  await tap('ORCHARD_EXIT 7');await until('HOME_AT 0');await shot('AFTER');
  await plan(15);await shot('POND');
  await key('c','P04_BIG false');await shot('BOOST');await key('l','FEST_DASH');
  await reload('JOURNEY_READY 4 0');await key('l','FEST_DASH');
 }else if(mode==='twilight'){
  await begin(false);await shot('DAY');await tap('FEST_HOUR true',499,29);
  await t.waitForTimeout(1650);await shot('NIGHT');
  await plan(18);await shot('JACK');await tap('P04_BIG false');
  await tap('GARDEN_SELECT 34');await until('HOME_AT 17');
  await tap('P04_BIG false');await tap('ORCHARD_ENTER 6');await shot('START');
  await key('m');await shot('HELP');await key('Escape');
  await key('c','ORCHARD_EXIT 6');await key('c','P04_BIG true');
  await key('n','FEST_HOUR false');
  await reload('JOURNEY_READY 4 0');await shot('RESTORE');
 }else if(mode==='upgrade'){
  // An archived r4 game writes to a private slot. Carry its exact output to a new browser as r4 main.
  await t.goto(new URL('../releases/p04-r4/?home=1',url).href);
  await until('JOURNEY_READY 4 0',65000);
  await tap('ORCHARD_RUN true',180,329);
  await plan(12);await tap('P04_BIG false');await tap('ORCHARD_LEVEL 1');await tap('ORCHARD_LEVEL 2');
  await shot('BEFORE');
  const old=await t.evaluate(()=>localStorage.getItem('lr.starlight.backup'));
  if(!old||await at())throw Error('Missing isolated r4 save');
  await t.evaluate(v=>{localStorage.setItem('lr.journey.v1',v);localStorage.removeItem('lr.starlight.backup')},old);
  await t.goto(url);await until('ORCHARD_RESTORE 1',71000);await until('JOURNEY_READY 4 0');
  if(await t.evaluate(()=>localStorage.getItem('lr.starlight.backup'))!==old)throw Error('Backup mismatch');
  await shot('UPGRADED');
  await tap('ORCHARD_NEAR 1 0');await tap('ORCHARD_STEP 1 1');await tap('ORCHARD_EXIT 1');
  await reload('JOURNEY_READY 4 0');await shot('HOME');
 }else if(mode==='tour19'){
  await begin(true);
  await tap('ORCHARD_RUN true',181,328);
  await tap('GARDEN_SELECT 34',182,234);
  await until('HOME_AT 17');await shot('QUICK');
  await tap('P04_BIG false');await tap('ORCHARD_ENTER 6');await shot('ENTRY');
  await tap('FEST_DAIS');await tap('FEST_PATTERN 0');await until('FEST_LISTEN 0');
  await key('1','FEST_NOTE 0 1');await key('3','FEST_NOTE 0 2');await key('2','FEST_NOTE 0 3');
  await key('b');await shot('BAG');await key('b');await key('c','ORCHARD_EXIT 6');
 }else if(mode==='archive'){
  await t.goto(new URL('../releases/p04-r4/?home=1',url).href);
  await until('JOURNEY_READY 4 0',62000);
  await tap('ORCHARD_RUN true',180,329);
  await plan(1);await tap('HOME_USE tv true');await shot('ARCHIVE');
  // This profile installed the archive first. The new game must not let it overwrite main.
  await begin(true);await plan(2);await tap('HOME_USE kettle true');
  const before=await at();
  await t.goto(new URL('../releases/p04-r4/',url).href);await until('JOURNEY_READY 4 0',55000);
  await tap('HOME_USE tv false');
  if(await at()!==before)throw Error('Archive overwrote live slot');
  await t.goto(url);await until('JOURNEY_READY 4 0');await tap('HOME_USE kettle false');
  await shot('MIGRATION');
 }else if(mode==='touch'){
  await begin(true);
  const cd=await t.context().newCDPSession(t);
  const multi=(type,touchPoints)=>cd.send('Input.dispatchTouchEvent',{type,touchPoints});
  const fingers=(x,y)=>[{x:80,y,id:0},{x,y:146,id:1}];
  await multi('touchStart',fingers(623,283));
  for(let i=1;i<=8;i++){await multi('touchMove',fingers(623-6*i,283-7*i));await t.waitForTimeout(80)}
  await t.waitForTimeout(660);await shot('MOVING');
  await multi('touchEnd',[]);
  await shot('STOP');
  await plan(15);await shot('LOTUS');
  await key('n','FEST_HOUR false');await t.waitForTimeout(1410);await shot('SUN');
 }else throw Error('Unknown path');
 if(errors.length)throw Error(errors[0]);
 if(observed!==expected)throw Error('Unexpected build '+observed+' / '+expected);
 console.log('PASS FESTIVAL',mode);
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
