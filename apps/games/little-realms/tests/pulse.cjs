// Visual checks on fresh browser profiles. Only the migration case copies a genuine archived save.
const {chromium,webkit}=require('playwright')
const {readFileSync}=require('node:fs')
const {createHash}=require('node:crypto')
const hash=b=>createHash('sha256').update(b).digest('hex')
const expected=hash(readFileSync(__dirname+'/../story/journey.bin'))
const url=process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/story/'
const mode=process.argv[2]||'sap'
;(async()=>{
 const browser=process.env.WEBKIT?await webkit.launch({headless:false}):await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']})
 try{
 const wide=mode==='lens'
 const t=await browser.newPage({viewport:wide?{width:1280,height:720}:{width:812,height:375},hasTouch:true,isMobile:!wide})
 let pack='',err=[],messages=[]
 t.on('response',async r=>{
  if(!r.url().includes('journey.bin'))return
  try{pack=hash(await r.body());console.log('PACK',pack)}catch(e){err.push(e.message)}
 })
 t.on('pageerror',e=>{console.log('ERROR:',e.message);err.push(e.message)})
 t.on('console',m=>{
  const s=m.text()
  if(/ERROR|JOURNEY_|FIELD_|ORCHARD_|P0[4789]_|GUARD_|HOME_|GARDEN_|SCRIPT|Godot Engine|WebGL|WARNING/.test(s))console.log(s.slice(0,360))
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))err.push(s)
  messages.push(s)
 })
 const sleep=ms=>t.waitForTimeout(ms)
 async function shot(label){
  await sleep(['HALF','DIVING','GROW','RISE'].includes(label)?0:525)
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
  if(msg)await until(msg,90000)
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
 const act=wide?msg=>key('Space',msg):main
 const help=wide?msg=>key('e',msg):other
 const zoom=async(a,b,c,label)=>{
  await act('P09_ZOOM '+a+' '+b)
  await until('P09_HALF '+a+' '+b)
  if(label)await shot(label)
  await until('P09_SIZE '+b+' '+c)
 }
 if(mode==='tree'){
  await visit('?home=1')
  await tap(181,329,'ORCHARD_RUN true')
  await tap(581,30,'HOME_PLAN')
  await shot('PLAN')
  await tap(495,333,'GARDEN_SELECT 37')
  await until('HOME_AT 20',180000)
  await shot('TREE')
  await main('JOURNEY_SCENE 9 0')
  await main('P09_DRY')
  await key('r','P09_ORCHARD false')
  await main('JOURNEY_SCENE 9 0')
  await main('P09_ZOOM 0 1')
  await until('P09_SIZE 1 1')
 }else if(mode==='switch'){
  const prior=new URL('../releases/p08-r1/',url)
  await t.goto(prior.href)
  await until('JOURNEY_READY 8 0')
  await other('P08_ROUTE 2')
  await reload('8 1')
  const old=await t.evaluate(()=>localStorage.getItem('lr.trial.p08.r1'))
  if(!old||!old.includes('lotus'))throw Error('Missing archived branch progress')
  // This is an isolated Playwright profile. Only copy a save made by playing the old release.
  await t.evaluate(raw=>localStorage.setItem('lr.journey.v1',raw),old)
  await visit('','JOURNEY_READY 8 1')
  if(old!==await t.evaluate(()=>localStorage.getItem('lr.sap.backup')))throw Error('The backup changed')
  await shot('MIGRATED')
  await key('j','JOURNEY_BOOK')
  await tap(488,298,'JOURNEY_SCENE 9 0')
  await main('P09_DRY')
  await zoom(0,1,1)
  await reload('9 1')
  await key('j','JOURNEY_BOOK')
  await shot('TWO')
  await tap(488,274,'JOURNEY_SCENE 8 1')
  await reload('8 1')
  await shot('PREVIOUS')
  if(old!==await t.evaluate(()=>localStorage.getItem('lr.sap.backup')))throw Error('Old page was overwritten')
 }else if(mode==='trial9'){
  await visit('?p=8','JOURNEY_READY 8 0')
  await other('P08_ROUTE 2')
  const read=async k=>t.evaluate(x=>localStorage.getItem(x),k)
  const old=await read('lr.journey.v1')
  messages=[]
  await t.goto(new URL('../releases/p09-r1/',url).href)
  await until('JOURNEY_READY 9 0')
  await main('P09_DRY')
  await zoom(0,1,1,'ZOOM')
  await reload('9 1')
  if(!old||!await read('lr.trial.p09.r1')||old!==await read('lr.journey.v1'))throw Error('Trial leaked')
  await visit('','JOURNEY_READY 8 1')
  await key('j','JOURNEY_BOOK')
  await shot('BOOK')
  await tap(493,298,'JOURNEY_SCENE 9 0')
  await shot('MAIN')
 }else{
  await visit('?p=9','JOURNEY_READY 9 0')
  await shot('LEAVES')
  await help('P09_FRESH')
  await act('P09_DRY')
  await zoom(0,1,1,'HALF')
  await shot('ROOT')
  if(mode==='restore9'){
   await reload('9 1')
   await key('Escape')
   await shot('PAUSE')
   await key('Enter')
  }
  for(const [i,d] of [11,28,46,64].entries()){
   await act('P09_AT '+(i===3?2:1)+' '+d)
   if(i<3)await act('P09_CLUE '+(i+1))
   if(mode!=='sap'||[0,3].includes(i))await shot('TINY'+i)
  }
  if(mode==='restore9')await reload('9 2')
  await zoom(1,2,3,'DIVING')
  await shot('SHIP')
  if(mode!=='scales'){
   const plans=['46','441222589996','444788522236']
   for(let i=0;i<3;i++){
    await help('P09_STARS true')
    await until('P09_PICK '+i*2)
    if(i===0)await shot('FLIGHT')
    await until('P09_AT 3 '+[30,63,96][i])
    if(i===0)await shot('VALVE')
    await act('P09_BOARD '+i)
    await shot('LOCK'+i)
    if(!wide&&i===0){
     await tap(269,210,'P09_HINT 4')
     await tap(544,210,'P09_CLOSE')
     await act('P09_BOARD 0')
    }
    for(const [j,id] of Array.from(plans[i],Number).entries()){
     const turn='P09_TURN '+i+' '+id
     if(wide)await key(''+id,turn)
     else await tap(406+((id-1)%3-1)*56.25,210+(Math.floor((id-1)/3)-1)*56.25,turn)
     if(j===0&&mode==='restore9')await reload('9 3')
    }
    await until('P09_CLEAR '+(i+1))
    if(i===0)await shot('CLEAN')
   }
   if(mode==='restore9')await reload('9 3')
   await act('P09_AT 3 0')
   await zoom(2,1,4,'RISE')
   await shot('LIGHTS')
   if(mode==='restore9')await reload('9 4')
   await act('P09_GUIDE 4')
   await sleep(1350);await shot('RETURN')
   await until('P09_AT 4 0')
   await zoom(1,0,4,'GROW')
   await until('P09_CANOPY')
   await shot('BUD')
   await act('P09_DONE 6')
   await shot('END')
   if(mode==='restore9')await reload('9 5')
   await key('Enter','JOURNEY_SCENE 10 0')
   await key('j','JOURNEY_BOOK')
   await tap(488,298,'JOURNEY_SCENE 9 5')
   await key('r','P09_ORCHARD true')
   await shot('GARDEN')
   await key('p','FIELD_VIEW true')
   await shot('GREEN')
   await key('p','FIELD_VIEW false')
   await key('v','HOME_VIEW true')
   await shot('LENS')
  }
 }
 if(err.length||pack!==expected)throw Error(err[0]||'Unexpected pack '+pack)
 console.log('PASS SAP',mode)
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
