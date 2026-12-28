// Visual checks on fresh browser profiles. Only the migration case copies a genuine archived save.
const {chromium,webkit}=require('playwright')
const {readFileSync}=require('node:fs')
const {createHash}=require('node:crypto')
const hash=b=>createHash('sha256').update(b).digest('hex')
const expected=hash(readFileSync(__dirname+'/../story/journey.bin'))
const url=process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/story/'
const mode=process.argv[2]||'folio'
;(async()=>{
 const browser=process.env.WEBKIT?await webkit.launch():await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']})
 try{
 const wide=mode==='secret'
 const t=await browser.newPage({viewport:wide?{width:1280,height:720}:{width:812,height:375},hasTouch:true,isMobile:!wide})
 let pack='',err=[],messages=[]
 t.on('response',async r=>{
  if(!r.url().includes('journey.bin'))return
  try{pack=hash(await r.body());console.log('PACK',pack)}catch(e){err.push(e.message)}
 })
 t.on('pageerror',e=>{console.log('ERROR:',e.message);err.push(e.message)})
 t.on('console',m=>{
  const s=m.text()
  if(/ERROR|JOURNEY_|FIELD_|ORCHARD_|P0[478]_|GUARD_|HOME_|GARDEN_|SCRIPT|Godot Engine|WebGL|WARNING/.test(s))console.log(s.slice(0,360))
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))err.push(s)
  messages.push(s)
 })
 const sleep=ms=>t.waitForTimeout(ms)
 async function shot(label){
  await sleep(525)
  const data=await t.screenshot({type:'jpeg',quality:89})
  for(const c of data.toString('base64').match(/.{1,6000}/g))console.log('SHOT'+label+' '+c)
 }
 async function until(msg,limit=85000){
  const end=Date.now()+limit
  while(!messages.some(s=>s.includes(msg))){
   if(err[0]||Date.now()>end){await shot('FAIL');throw Error(err[0]||'Missing '+msg)}
   await sleep(190)
  }
  messages.splice(0,1+messages.findIndex(s=>s.includes(msg)))
 }
 const tap=async(x,y,msg)=>{
  await sleep(390);await t.touchscreen.tap(x,y)
  if(msg)await until(msg,30000)
 }
 const key=async(k,msg)=>{
  await sleep(370);await t.keyboard.press(k);if(msg)await until(msg,65000)
 }
 const visit=async(extra,first='JOURNEY_READY 4 0')=>{
  messages=[];await t.goto(url+extra);await until(first)
 }
 const reload=async m=>{messages=[];await t.reload();await until('JOURNEY_READY '+m)}
 const main=async msg=>tap(725,329,msg)
 const other=async msg=>tap(725,278,msg)
 if(mode==='truth'||mode==='secret'){
  await visit('?p=7'+(wide?'&demo=1':''),'JOURNEY_READY 7 0')
  await shot('RETURN')
  for(let i=0;i<2;i++){
   if(wide)await key('Space','P07_AT '+i);else await main('P07_AT '+i)
   await shot('PLACE'+i)
   if(wide)await key('Space','P07_STEP '+(i+1));else await main('P07_STEP '+(i+1))
  }
  await shot('LIGHTS')
  if(wide){
   await key('3','P07_RETRY 0')
   for(let i=1;i<=3;i++)await key(''+i,'P07_LIGHT '+i)
  }else{
   await tap(510,325,'P07_RETRY 0');await shot('WRONG')
   await tap(297,325,'P07_LIGHT 1')
   await reload('7 2');await shot('MEMORY')
   await tap(406,325,'P07_LIGHT 2');await tap(513,325,'P07_LIGHT 3')
  }
  await until('P07_STEP 3');await sleep(500);await shot('TRUST')
  if(wide)await key('2','P07_STEP 4 3 2')
  else await tap(330,326,'P07_STEP 4 3 1')
  await shot('ANSWER')
  await reload('7 4')
  if(wide)await key('Space','P07_FLY 2');else await main('P07_FLY 1')
  await sleep(1600);await shot('SKY');await until('P07_STEP 5');await shot('END')
  await reload('7 5')
  await key('Enter','P08_READY 0 0 false false '+(wide?2:1))
  await shot('NEXT')
  if(wide&&await t.evaluate(()=>localStorage.getItem('lr.journey.v1')))throw Error('Demo wrote to main')
 }else if(mode==='boat'||mode==='branch'){
  const branch=mode==='branch',r=branch?2:1
  await visit('?p=8','JOURNEY_READY 8 0');await shot('RIVER')
  if(branch)await other('P08_ROUTE 2')
  else await main('P08_ROUTE 1')
  await shot('FIRST')
  if(branch)await main('P08_GO 1');else await other('P08_GO 1')
  await until('P08_SEED 1 0');await shot('GO')
  if(!branch){
   await key('Escape');await shot('PAUSE');await reload('8 1')
   await main('P08_GO 1')
  }
  await until('P08_SEED 1 2');await shot('LATE')
  await until('P08_STEP 2',90000);await shot('STUCK')
  for(let i=0;i<3;i++){
   await main('P08_AIM')
   if(i===0)await shot('AIM')
   if(i===2)await sleep(1750)
   await main('P08_CAST')
   if(messages.some(s=>s.includes('P08_STEP 3')))break
   let limit=Date.now()+40000
   while(!messages.some(s=>/P08_AGAIN|P08_LAM/.test(s))&&Date.now()<limit)await sleep(180)
   if(messages.some(s=>s.includes('P08_LAM')))break
  }
  await until('P08_STEP 3');await shot('LAM')
  await reload('8 3')
  await main('P08_STEP 4');await shot('LEARN')
  if(branch)await other('P08_GO 4')
  else await main('P08_GO 4')
  await until('P08_SEED 4 0');await shot('SWIM')
  await until('P08_STEP 5 '+r+' 8',120000);await shot('PRIZE')
  await reload('8 5');await key('Enter','JOURNEY_SCENE 4');await shot('GARDEN')
  await key('j','JOURNEY_BOOK');await shot('BOOK')
  if(mode==='boat'){
   await key('Escape')
   await key('m','GARDEN_MAP')
   await tap(469,240,'GARDEN_SELECT 4')
   await until('GARDEN_ZONE Bãi nước cạn');await shot('OPEN')
   await until('GARDEN_AT 4')
   await key('m','GARDEN_MAP')
   await tap(469,122,'GARDEN_SELECT 11')
   await until('GARDEN_CROSS swim')
   await until('GARDEN_AT 11')
  }
 }else if(mode==='cross'){
  for(const p of [7,8]){
   messages=[]
   await t.goto(new URL('../releases/p0'+p+'-r1/',url).href)
   await until('JOURNEY_READY '+p+' 0')
   await shot('TRIAL'+p)
   if(p===7)await main('P07_AT 0');else await other('P08_ROUTE 2')
   if(p===7)await main('P07_STEP 1')
   await reload(p+' 1')
   if(await t.evaluate(()=>localStorage.getItem('lr.journey.v1')))throw Error('Trial overwrote journey')
  }
  await visit('?home=1')
  await shot('ORIGINAL')
 }else throw Error(mode)
 if(err.length||pack!==expected)throw Error(err[0]||'Unexpected pack '+pack)
 console.log('PASS PASSAGE',mode)
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
