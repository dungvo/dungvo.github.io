// Visual checks on fresh browser profiles. Only the migration case copies a genuine archived save.
const {chromium}=require('playwright')
const {readFileSync}=require('node:fs')
const {createHash}=require('node:crypto')
const hash=b=>createHash('sha256').update(b).digest('hex')
const expected=hash(readFileSync(__dirname+'/../story/journey.bin'))
const url=process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/story/'
const mode=process.argv[2]||'folio'
;(async()=>{
 const browser=await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']})
 try{
 const wide=mode==='desktop'
 const t=await browser.newPage({viewport:wide?{width:1280,height:720}:{width:812,height:375},hasTouch:true,isMobile:!wide})
 let pack='',err=[],messages=[]
 t.on('response',async r=>{
  if(!r.url().includes('/story/journey.bin'))return
  try{pack=hash(await r.body());console.log('PACK',pack)}catch(e){err.push(e.message)}
 })
 t.on('pageerror',e=>{console.log('ERROR:',e.message);err.push(e.message)})
 t.on('console',m=>{
  const s=m.text()
  if(/ERROR|JOURNEY_|FIELD_|ORCHARD_|P04_|GUARD_|HOME_|GARDEN_|SCRIPT|Godot Engine|WebGL|WARNING/.test(s))console.log(s.slice(0,360))
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))err.push(s)
  messages.push(s)
 })
 const sleep=ms=>t.waitForTimeout(ms)
 async function shot(label){
  await sleep(810)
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
  await sleep(510);await t.touchscreen.tap(x,y)
  if(msg)await until(msg,30000)
 }
 const key=async(k,msg)=>{
  await sleep(540);await t.keyboard.press(k);if(msg)await until(msg,65000)
 }
 const visit=async(extra,first='JOURNEY_READY 4 0')=>{
  messages=[];await t.goto(url+extra);await until(first)
 }
 if(mode==='folio'){
  await t.route('**/lab-03/index.wasm*',async r=>{await sleep(1650);await r.continue()})
  await t.goto(url+'?home=1');await shot('COVER');await until('JOURNEY_READY 4 0');await shot('YARD')
  await tap(456,330,'FIELD_VIEW true');await shot('CLEAR')
  await tap(456,330,'FIELD_VIEW false');await shot('SHOW')
  await tap(385,329,'JOURNEY_BOOK');await shot('BOOK')
  await tap(615,323);await tap(720,278,'P04_BAG');await shot('BAG')
  await key('Escape');await tap(767,29);await shot('PAUSE')
  await key('Escape');await tap(592,276,'GARDEN_MAP');await shot('ATLAS')
  await key('Escape');await tap(181,329,'ORCHARD_RUN true');await tap(581,30,'HOME_PLAN');await shot('PLAN')
  await tap(325,119,'FIELD_PIN true 20');await until('GARDEN_SELECT 36');await until('HOME_AT 19',180000);await shot('POST')
  await tap(725,329,'P04_ACTION shrink');await shot('ZOOM');await until('P04_BIG false');await shot('TINY')
  await tap(725,329,'ORCHARD_ENTER 8');await shot('PICK')
  await tap(388,277,'GUARD_CLAN 1');await shot('RIDE')
  await tap(725,329,'GUARD_MOVE 0');await until('GUARD_BATTLE 0');await shot('FIGHT')
  await until('GUARD_CUE 0');await tap(725,276,'GUARD_SHIELD');await shot('SHIELD')
  await tap(588,276);await shot('HELP')
 }else if(mode==='desktop'){
  await visit('?ants=1');await shot('WIDE')
  await key('p','FIELD_VIEW true');await key('p','FIELD_VIEW false')
  await key('h','HOME_PLAN');await shot('WIDEMAP')
  await key('Escape');await key('j','JOURNEY_BOOK');await shot('WIDEBOOK')
  await key('Escape');await key('Space','P04_ACTION shrink');await until('P04_BIG false')
  await key('Space','ORCHARD_ENTER 8');await shot('WIDEPICK')
  await key('1','GUARD_CLAN 0');await key('Space','GUARD_MOVE 0');await until('GUARD_BATTLE 0');await shot('WIDEDUEL')
  await key('Escape');await shot('WIDESTOP')
 }else if(mode==='archive6'){
  const oldUrl=new URL('../releases/p04-r6/?ants=1',url).href
  await t.goto(oldUrl);await until('JOURNEY_READY 4 0');await shot('OLD')
  await tap(725,329,'P04_BIG false');await tap(725,329,'ORCHARD_ENTER 8');await shot('OLDPICK')
  await tap(512,279,'GUARD_CLAN 2')
  const old=await t.evaluate(()=>localStorage.getItem('lr.fieldbook.backup'))
  if(!old||await t.evaluate(()=>localStorage.getItem('lr.journey.v1')))throw Error('Archive not isolated')
  await t.evaluate(v=>{localStorage.setItem('lr.journey.v1',v);localStorage.removeItem('lr.fieldbook.backup')},old)
  await visit('','GUARD_ENTER 2 0');await until('JOURNEY_READY 4 0');await shot('RESTORE')
  if(old!==await t.evaluate(()=>localStorage.getItem('lr.fieldbook.backup')))throw Error('Missing backup')
  await key('c','ORCHARD_EXIT 8');await shot('NEW')
  const save=await t.evaluate(()=>localStorage.getItem('lr.journey.v1'))
  await t.goto(oldUrl);await until('JOURNEY_READY 4 0');await key('n','FEST_HOUR true')
  if(save!==await t.evaluate(()=>localStorage.getItem('lr.journey.v1')))throw Error('Overwrote r7')
 }else throw Error(mode)
 if(err.length||pack!==expected)throw Error(err[0]||'Unexpected pack '+pack)
 console.log('PASS FIELD',mode)
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
