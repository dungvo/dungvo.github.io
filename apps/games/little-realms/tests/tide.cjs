// Visual checks on fresh browser profiles. Only the migration case copies a genuine archived save.
const {chromium,webkit}=require('playwright')
const {readFileSync}=require('node:fs')
const {createHash}=require('node:crypto')
const hash=b=>createHash('sha256').update(b).digest('hex')
const expected=hash(readFileSync(__dirname+'/../story/journey.bin'))
const url=process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/story/'
const mode=process.argv[2]||'dish'
;(async()=>{
 const browser=process.env.WEBKIT?await webkit.launch({headless:false}):await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']})
 try{
 const wide=mode==='helm'
 const t=await browser.newPage({viewport:wide?{width:1280,height:720}:{width:812,height:375},hasTouch:true,isMobile:!wide})
 let pack='',err=[],messages=[]
 t.on('response',async r=>{
  if(!r.url().includes('journey.bin'))return
  try{pack=hash(await r.body());console.log('PACK',pack)}catch(e){err.push(e.message)}
 })
 t.on('pageerror',e=>{console.log('ERROR:',e.message);err.push(e.message)})
 t.on('console',m=>{
  const s=m.text()
  if(/ERROR|JOURNEY_|FIELD_|ORCHARD_|TIDE_|GLASS_|P0[4789]_|GUARD_|HOME_|GARDEN_|SCRIPT|Godot Engine|WebGL|WARNING/.test(s))console.log(s.slice(0,360))
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))err.push(s)
  messages.push(s)
 })
 const sleep=ms=>t.waitForTimeout(ms)
 async function shot(label){
  if(process.env.NO_SHOTS && label!=='FAIL')return
  await sleep(['HALF','FLIGHT','GROW','RISE'].includes(label)?0:525)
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
 const read=k=>t.evaluate(x=>localStorage.getItem(x),k)
 const book=()=>key('j','JOURNEY_BOOK')
 const openTide=()=>visit('?p=10','JOURNEY_READY 10 0')
 const shrink=async()=>{
  await act('TIDE_ZOOM 0')
  await until('TIDE_HALF 0')
  await shot('HALF')
  await until('TIDE_SIZE 1')
 }
 if(mode==='old9'||mode==='trial10'){
  const oldURL=new URL('../releases/p09-r1/',url)
  await t.goto(oldURL.href)
  await until('JOURNEY_READY 9 0')
  await main('P09_DRY')
  await main('P09_ZOOM 0 1')
  await until('P09_SIZE 1 1')
  await main('P09_AT 1 11')
  await main('P09_CLUE 1')
  const old=await read('lr.trial.p09.r1')
  if(!old||!old.includes('pulse'))throw Error('Expected previous tree save')
  await t.evaluate(x=>localStorage.setItem('lr.journey.v1',x),old)
  if(mode==='trial10'){
   messages=[]
   await t.goto(new URL('../releases/p10-r1/',url).href)
   await until('JOURNEY_READY 10 0')
   await other('TIDE_ROUTE lotus_pool')
   await shrink()
   await reload('10 1')
   if(!await read('lr.trial.p10.r1')||old!==await read('lr.journey.v1'))throw Error('Trial leaked')
   await shot('TRIAL')
  }
  await visit('','JOURNEY_READY 9 1')
  if(await read('lr.tide.backup')!==old)throw Error('Wrong P09 backup')
  await book()
  await shot('BOOK')
  await tap(490,301,'JOURNEY_SCENE 10 0')
  await main('TIDE_ROUTE porcelain')
  await shrink()
  await book()
  await tap(490,279,'JOURNEY_SCENE 9 1')
  await reload('9 1')
  await shot('TREE')
  if(await read('lr.tide.backup')!==old||!await read('lr.trial.p09.r1'))throw Error('P09 missing')
 }else if(mode==='pond'){
  await visit('?home=1')
  await tap(181,329,'ORCHARD_RUN true')
  await tap(581,30,'HOME_PLAN')
  await shot('PLAN')
  await tap(676,273,'GARDEN_SELECT 32')
  await until('HOME_AT 15',175000)
  await shot('POND')
  await tap(183,278,'JOURNEY_SCENE 10 0')
  await main('TIDE_ROUTE porcelain')
  await key('r','TIDE_GARDEN')
  await main('P04_ACTION shrink')
  await until('P04_BIG false')
  await shot('OLDPOND')
 }else{
  const lake=mode==='lake'||wide
  const site=lake?'lotus_pool':'porcelain'
  const restore=mode==='restore10'
  if(mode==='release'){
   await t.goto(new URL('../releases/p10-r1/',url).href)
   await until('JOURNEY_READY 10 0')
  }else await openTide()
  await shot('INTRO')
  await (lake?help:act)('TIDE_ROUTE '+site)
  await shot('CHOICE')
  await shrink()
  await shot('SHORE')
  if(restore)await reload('10 1')
  await act('TIDE_AT 1 0 false')
  await shot('MIEN')
  await act('TIDE_PILOT')
  await shot('ASK')
  await (lake?help:act)('TIDE_CALL '+lake)
  if(restore){
   await reload('10 2')
   await key('Escape')
   await shot('PAUSE')
   await key('Enter')
  }
  await act('TIDE_FALL '+site)
  await sleep(1400)
  await shot('FLIGHT')
  if(restore)await reload('10 2')
  await until('TIDE_LANDED '+site)
  if(restore)await reload('10 3')
  await shot('AFTER')
  const codes=lake?['132','3123']:['213','1231','32123']
  const symbol=async(id,msg)=>wide?key(String(id),msg):tap([0,295,406,518][id],240,msg)
  for(let i=0;i<=2;i++){
   if(lake)await act('TIDE_SAIL')
   else await help('TIDE_ASSIST true')
   await sleep(1480)
   await shot('SAIL'+i)
   await until('TIDE_AT '+(i<2?3:4)+' '+i+' false')
   await shot('BUOY'+i)
   if(i===2&&lake){
    await act('TIDE_MEET '+site)
    break
   }
   await act('TIDE_SIGNAL '+i)
   if(i===0){
    await symbol(lake?2:1,'TIDE_RETRY')
    await shot('RETRY')
    if(restore){
     await tap(520,296,'TIDE_CLOSE')
     await act('TIDE_SIGNAL 0 0')
    }
   }
   await shot('CODE'+i)
   let j=0
   for(const v of codes[i]){
    await symbol(v,'TIDE_NOTE '+i+' '+(++j))
    if(restore&&j===1){await reload(i===2?'10 4':'10 3');await shot('MID'+i)}
   }
   await until(i===2?'TIDE_MEET '+site:'TIDE_BEACON '+(i+1))
   await sleep(720) // Allow the final lamp to fade before moving, even on software WebGL.
  }
  await shot('REUNION')
  if(restore)await reload('10 4')
  await act('TIDE_AT 4 2 true')
  await shot('HOME')
  await act('TIDE_ZOOM 4')
  await until('TIDE_HALF 4')
  await shot('GROW')
  await until('TIDE_DONE '+site+' '+(lake?'0':'6'))
  await shot('END')
  if(restore)await reload('10 5')
  if(mode==='through'){
   // Keep the same tab and the real journey. No seeding, URL change or saved-game edits.
   await key('Enter','JOURNEY_SCENE 11 0 000000000010')
   await shot('NEXT')
   await main('GLASS_AT 0 0')
   await main('GLASS_DIARY')
   await main('GLASS_AT 1 0')
   await other('GLASS_AIM 1')
   await main('GLASS_SIZE 2 1')
   for(let i=0;i<3;i++){
    await main('GLASS_AT 2 '+i)
    await main('GLASS_SIGN '+(i+1))
   }
   await main('GLASS_AT 3 3')
   await main('GLASS_LOCK')
   for(let i=0;i<3;i++)await tap(291+i*115,245,'GLASS_DIAL '+i)
   await until('GLASS_LETTER')
   await main('GLASS_AT 4 3')
   await main('JOURNEY_END 11 000000000011')
   await key('Enter','GLASS_GARDEN true')
   await key('j','JOURNEY_BOOK 4 000000000011')
   await shot('BOTH')
   await tap(491,301,'JOURNEY_SCENE 10 5 000000000011')
   await key('Enter','JOURNEY_SCENE 11 5 000000000011')
   await shot('REOPEN')
  }else{
   await key('r','TIDE_GARDEN '+(lake?'Hồ Súng':'Đĩa Nguyệt'))
   await shot('GARDEN')
   if(wide){await book();await shot('WIDEBOOK')}
   else{
    await tap(182,278,'JOURNEY_SCENE 10 5')
    await key('r','TIDE_GARDEN')
    await shot('RETURN')
   }
  }
 }
 if(err.length||pack!==(mode==='release'?hash(readFileSync(__dirname+'/../releases/p10-r1/journey.bin')):expected))throw Error(err[0]||'Unexpected pack '+pack)
 console.log('PASS TIDE',mode)
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
