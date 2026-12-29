// Visual checks on fresh browser profiles. Only the migration case copies a genuine archived save.
const {chromium,webkit}=require('playwright')
const {readFileSync}=require('node:fs')
const {createHash}=require('node:crypto')
const hash=b=>createHash('sha256').update(b).digest('hex')
const expected=hash(readFileSync(__dirname+'/../story/journey.bin'))
const url=process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/story/'
const mode=process.argv[2]||'glass'
;(async()=>{
 const browser=process.env.WEBKIT?await webkit.launch({headless:false}):await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']})
 try{
 const wide=mode==='large'
 const t=await browser.newPage({viewport:wide?{width:1280,height:720}:{width:812,height:375},hasTouch:true,isMobile:!wide})
 let pack='',err=[],messages=[]
 t.on('response',async r=>{
  if(!r.url().includes('journey.bin'))return
  try{pack=hash(await r.body());console.log('PACK',pack)}catch(e){err.push(e.message)}
 })
 t.on('pageerror',e=>{console.log('ERROR:',e.message);err.push(e.message)})
 t.on('console',m=>{
  const s=m.text()
  if(/ERROR|JOURNEY_|FIELD_|ORCHARD_|GLASS_|TIDE_|P0[4789]_|GUARD_|HOME_|GARDEN_|SCRIPT|Godot Engine|WebGL|WARNING/.test(s))console.log(s.slice(0,360))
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
 const restore=mode==='restore11'
 const diary=async()=>{
  await act('GLASS_AT 0 0')
  await shot('BOOK')
  await act('GLASS_DIARY')
  await shot('NOTE')
  if(restore)await reload('11 1')
  await act('GLASS_AT 1 0')
  await shot('MIRROR')
 }
 const shrink=async i=>{
  await act('GLASS_ZOOM 1 2')
  await until('GLASS_HALF 1')
  await shot('HALF')
  await until('GLASS_SIZE 2 '+i)
 }
 if(mode==='old10'){
  await t.goto(new URL('../releases/p10-r1/',url).href)
  await until('JOURNEY_READY 10 0')
  await other('TIDE_ROUTE lotus_pool')
  await main('TIDE_ZOOM 0')
  await until('TIDE_SIZE 1')
  const old=await read('lr.trial.p10.r1')
  if(!old||!old.includes('lotus_pool'))throw Error('Expected P10 save')
  await t.evaluate(x=>localStorage.setItem('lr.journey.v1',x),old)
  await visit('','JOURNEY_READY 10 1')
  await book()
  await shot('TWELVE')
  await tap(490,322,'JOURNEY_SCENE 11 0')
  await main('GLASS_AT 0 0')
  await main('GLASS_DIARY')
  await book()
  await tap(491,301,'JOURNEY_SCENE 10 1')
  await reload('10 1')
  if(await read('lr.glass.backup')!==old||!(await read('lr.journey.v1')).includes('lotus_pool'))throw Error('P10 lost')
  await shot('TIDE')
 }else if(mode==='porch'){
  await visit('?home=1')
  await tap(181,329,'ORCHARD_RUN true')
  await tap(581,30,'HOME_PLAN')
  await shot('PLAN')
  await tap(676,186,'GARDEN_SELECT 26')
  await until('HOME_AT 9',140000)
  await shot('PORCH')
  await tap(183,278,'JOURNEY_SCENE 11 0')
  await main('GLASS_AT 0 0')
  await main('GLASS_DIARY')
  await key('r','GLASS_GARDEN false')
  await tap(183,278,'JOURNEY_SCENE 11 1')
  await shot('BACK')
 }else if(mode==='trial11'){
  await visit('?p=10','JOURNEY_READY 10 0')
  await main('TIDE_ROUTE porcelain')
  const old=await read('lr.journey.v1')
  messages=[]
  await t.goto(new URL('../releases/p11-r1/',url).href)
  await until('JOURNEY_READY 11 0')
  await diary()
  await other('GLASS_AIM 1')
  await shrink(1)
  await reload('11 2')
  if(!old||old!==await read('lr.journey.v1')||!await read('lr.trial.p11.r1'))throw Error('Trial leaked')
  await shot('TRIAL')
 }else{
  if(mode==='letter'){
   await t.goto(new URL('../releases/p11-r1/',url).href)
   await until('JOURNEY_READY 11 0')
  }else await visit('?p=11','JOURNEY_READY 11 0')
  await shot('START')
  await diary()
  if(mode==='shade'||mode==='dawn'){
   const a=mode==='shade'?0:2
   if(a===2){
    await help('GLASS_AIM 1')
    await help('GLASS_AIM 2')
    await shot('PETALS')
   }
   await shrink(a)
   await act('GLASS_AT 2 0')
   await shot('DARK')
   await act('GLASS_SHADE '+a)
   await shot('WHY')
   await reload('11 2')
   await act('GLASS_AT 2 0 true')
   await act('GLASS_SIZE 1 '+a)
   if(a===2)await help('GLASS_AIM 0')
  }
  await help('GLASS_AIM 1')
  await sleep(620)
  await shot('BEAM')
  await shrink(1)
  if(restore)await reload('11 2')
  await shot('PATH')
  for(let i=0;i<3;i++){
   await act('GLASS_AT 2 '+i)
   await shot('SIGN'+i)
   await act('GLASS_SIGN '+(i+1))
   if(restore)await reload(i===2?'11 3':'11 2')
  }
  await act('GLASS_AT 3 3')
  await shot('BOX')
  await act('GLASS_LOCK')
  await shot('DIAL')
  const turn=(i,v)=>wide?key(String(i+1),'GLASS_DIAL '+i+' '+v):tap(291+i*115,245,'GLASS_DIAL '+i+' '+v)
  await turn(2,2)
  if(restore){
   await tap(524,297,'GLASS_CLOSE')
   await act('GLASS_LOCK')
   await reload('11 3')
  }
  await turn(0,1)
  if(!wide)await tap(294,297,'GLASS_HINT')
  await shot('HELP')
  await turn(1,3)
  await until('GLASS_LETTER')
  await sleep(1100)
  await shot('LETTER')
  if(restore)await reload('11 4')
  await act('GLASS_AT 4 3')
  await shot('STUD')
  await act('GLASS_ZOOM 4 5')
  await until('GLASS_HALF 4')
  await shot('GROW')
  await until('GLASS_DONE')
  await shot('END')
  if(restore)await reload('11 5')
  await key('Enter','GLASS_GARDEN true')
  await shot('HOME')
  if(!wide){
   await tap(182,278,'JOURNEY_SCENE 11 5')
   await book()
   await shot('LEDGER')
  }
 }
 if(err.length||pack!==expected)throw Error(err[0]||'Unexpected pack '+pack)
 console.log('PASS GLASS',mode)
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
