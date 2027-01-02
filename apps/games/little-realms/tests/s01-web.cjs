const {chromium}=require('playwright')
const fs=require('node:fs'), assert=require('node:assert/strict')
const crypto=require('node:crypto')
const kind=process.env.KIND||'desktop', touch=kind==='touch'||kind==='return-touch', garden=kind==='garden'
const url=process.env.GAME_URL||'https://dungvo.github.io/apps/games/little-realms/releases/s01-r2/'
const viewport=touch?{width:812,height:375}:{width:1280,height:720}
const sleep=ms=>new Promise(r=>setTimeout(r,ms))
const dir=process.env.PROOF_DIR||'proof'
fs.mkdirSync(dir,{recursive:true})
;(async()=>{
 const b=await chromium.launch({executablePath:process.env.CHROME_BIN||undefined,args:process.env.SOFTWARE_GL?['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader']:[]})
 try {
  const p=await b.newPage({viewport,hasTouch:touch})
  const roundTrip=kind==='return-touch'||kind==='return-mouse'
  // A fresh context per run. Start with the old slot at the lit lamp.
  const oldLamp='[opening]\nstep=4\n'
  if(roundTrip)await p.addInitScript(old=>{
   if(!localStorage.getItem('lr.journey.s01.r1'))localStorage.setItem('lr.journey.s01.r1',old)
   const times=window.rootFrames=[]
   let previous
   requestAnimationFrame(function sample(t){
    if(previous!==undefined)times.push(t-previous)
    previous=t
    requestAnimationFrame(sample)
   })
  },oldLamp)
  const logs=[], errors=[]
  const sha=data=>crypto.createHash('sha256').update(data).digest('hex')
  const expected=process.env.PACK_HASH||sha(fs.readFileSync('releases/s01-r2/journey.bin'))
  console.log(b.version(),url,kind,expected)
  p.on('pageerror',err=>errors.push(err.message))
  p.on('console',m=>{
   const x=m.text()
   if(/SCRIPT ERROR|SHADER ERROR|Compilation failed|Failed to load script|^ERROR:/.test(x))errors.push(x)
   if(/S01_|JOURNEY_|SCOUT_|VB01_|P00_|P04_|GARDEN_|HOME_|ORCHARD_|WebGL|Godot Engine|[Ee]rror|ERROR/.test(x)){logs.push(x);console.log(x.slice(0,245))}
  })
  const wait=async (label,from=0)=>{
   const until=Date.now()+(garden&&label==='GARDEN_AT 29'?360000:145000)
   while(!errors.length&&!logs.slice(from).some(l=>l.startsWith(label))&&Date.now()<until)await sleep(120)
   assert.deepEqual(errors,[])
   assert.ok(logs.slice(from).some(l=>l.startsWith(label)),'Missing '+label)
  }
  async function shot(tag){
   await sleep(850)
   const jpg=await p.screenshot({path:dir+'/'+kind+'-'+tag+'.jpg',quality:86,timeout:145000})
   if(process.env.REPORT_PHOTOS)for(const chunk of jpg.toString('base64').match(/.{1,6000}/g))console.log('LRPHOTO_'+kind+'-'+tag+' '+chunk)
  }
  const c=await p.context().newCDPSession(p)
  const tap=(x,y)=>p.touchscreen.tap(x,y)
  const use=()=>touch?tap(691,330):p.keyboard.press('e')
  const action=async label=>{const at=logs.length;await use();await wait(label,at)}
  const finger=(type,y)=>c.send('Input.dispatchTouchEvent',{type,touchPoints:y?[{x:78,y}]:[]})
  async function forward(until){
   const at=logs.length
   if(touch){await finger('touchStart',298);await finger('touchMove',195)}
   else await p.keyboard.down('w')
   try{await wait(until,at);await sleep(380)}
   finally{if(touch)await finger('touchEnd');else await p.keyboard.up('w')}
  }
  const open=async suffix=>{
   const r=await p.goto(url+suffix,{timeout:110000})
   assert.equal(r.status(),200)
  }
  let found=false
  for(let i=0;i<54;i++){
   const probe=await p.request.get(url+'journey.bin?v=s01r2b&check='+i)
   if(probe.ok()&&sha(await probe.body())===expected){found=true;break}
   await sleep(7000)
  }
  assert.ok(found,'Pages pack unavailable')
  const pack=p.waitForResponse(r=>r.url().includes('journey.bin'),{timeout:130000})
  await open(garden?'?home=1':'')
  assert.equal(sha(await (await pack).body()),expected)
  await wait(garden?'JOURNEY_READY 4':'JOURNEY_READY S01')
  if(roundTrip){
   await wait('JOURNEY_READY S01 4')
   await action('S01_BEGIN')
   await shot('lamp')
   async function drive(back,stop,mouse=false){
    const from=logs.length, key=back?'s':'w'
    if(touch){
     await finger('touchStart',260)
     await finger('touchMove',back?356:157)
    }else if(mouse){
     await p.mouse.move(150,570);await p.mouse.down()
     await p.mouse.move(150,back?680:455,{steps:4})
    }else await p.keyboard.down(key)
    try{await wait(stop,from)}
    finally{
     if(touch)await finger('touchEnd')
     else if(mouse)await p.mouse.up()
     else await p.keyboard.up(key)
    }
   }
   const resetFrames=()=>p.evaluate(()=>window.rootFrames.length=0)
   async function report(where){
    const a=await p.evaluate(()=>window.rootFrames.slice().sort((a,b)=>a-b))
    assert.ok(a.length>0)
    console.log('ROOT_FRAMES_MS',where,'n',a.length,'p50',a[Math.floor(.5*a.length)],'p95',a[Math.floor(.95*a.length)],'max',a.at(-1))
   }
   await drive(false,'S01_INSIDE',true)
   await shot('in')
   await drive(true,'S01_OUTSIDE',true)
   await resetFrames()
   const beforePorch=logs.length
   await drive(false,'JOURNEY_READY 0')
   await shot('light')
   await wait('S01_FADE_DONE',beforePorch)
   await report('to porch')
   await shot('porch')
   await resetFrames()
   const beforeHollow=logs.length
   await drive(true,'S01_RETURN')
   await wait('S01_FADE_DONE',beforeHollow)
   await report('to hollow')
   await shot('deep')
   await drive(true,'S01_OUTSIDE',true)
   await shot('outside')
   const at=logs.length
   await p.reload({timeout:100000})
   await wait('JOURNEY_READY S01 4',at)
   await action('S01_BEGIN')
   await action('JOURNEY_READY 0')
   const slots=await p.evaluate(()=>[localStorage.getItem('lr.journey.s01.r1'),localStorage.getItem('lr.journey.s01.r2')])
   assert.equal(slots[0],oldLamp)
   assert.match(slots[1],/step=4/)
   assert.match(slots[1],/current=0/)
   assert.deepEqual(errors,[])
   console.log('PASS root round trip and legacy slot',kind)
   return
  }
  if(kind==='legacy'||kind==='frames'){

  if(kind==='legacy'){
   await open('../../story/?p=0')
   await wait('JOURNEY_READY 0')
   await p.keyboard.press('Space')
   await wait('P00_STEP 1')
   const old=await p.evaluate(()=>localStorage.getItem('lr.journey.v1'))
   assert.match(old,/step=1/)
   const at=logs.length
   await open('')
   await wait('JOURNEY_READY S01',at)
   await p.keyboard.press('g')
   await wait('JOURNEY_READY 0 1',at)
   const after=await p.evaluate(()=>[localStorage.getItem('lr.journey.v1'),localStorage.getItem('lr.journey.s01.r2')])
   assert.equal(old,after[0])
   assert.match(after[1],/step=1/)
   console.log('PASS import P00 and preserve original save')
  }else{
   await action('S01_BEGIN')
   const sample=async where=>{
    const frames=await p.evaluate(()=>new Promise(resolve=>{
     const data=[]
     let last=0
     function tick(now){if(last>0)data.push(now-last);last=now;if(data.length===40)resolve(data);else requestAnimationFrame(tick)}
     requestAnimationFrame(tick)
    }))
    frames.sort((a,b)=>a-b)
    console.log("FRAME",where,frames.length,"p50",frames[19],"p95",frames[37])
   }
   await sample('study')
   await forward('S01_RANGE 0 true')
   await action('S01_LENS')
   await action('S01_STEP 2')
   await sample('bank')
   await shot('bank')
   const at=logs.length
   await p.keyboard.press('g')
   await wait('S01_STEP 1',at)
   await wait('S01_ZOOM true')
   console.log('PASS frame timings and reverse zoom input')
  }
  assert.deepEqual(errors,[])

   return
  }
  if(kind==='continuity'){

  await action('S01_BEGIN')
  await forward('S01_RANGE 0 true')
  await action('S01_LENS')
  await action('S01_STEP 2')
  await forward('S01_RANGE 2 true')
  await action('S01_PICKUP')
  await forward('S01_RANGE 3 true')
  await action('S01_LAMP')
  await forward('S01_INSIDE')
  await shot('hollow')
  await forward('JOURNEY_READY 0')
  await sleep(1350)
  await shot('porch')
  const back=logs.length
  await p.keyboard.down('s')
  try{await wait('S01_RETURN',back);await wait('S01_OUTSIDE',back)}
  finally{await p.keyboard.up('s')}
  await shot('back')
  await forward('S01_INSIDE')
  await forward('JOURNEY_READY 0')
  for(let n=1;n<=5;n++)await action('P00_STEP '+n)
  await wait('JOURNEY_END 0')
  await p.keyboard.press('Enter')
  await wait('JOURNEY_SCENE 1')
  await shot('rescue')
  assert.deepEqual(errors,[])
  console.log('PASS continuous S01 to P00 to P01')

   return
  }
  if(garden){
   await shot('entry')
   await p.keyboard.press('q')
   await wait('GARDEN_AT 29')
   for(const step of ['P04_BIG false','ORCHARD_LEVEL 1','ORCHARD_LEVEL 2','ORCHARD_NEAR 1','ORCHARD_STEP 1 1']){
    await sleep(700);await action(step)
    if(step==="ORCHARD_LEVEL 1")await shot("chair")
   }
   await shot('needle')
   await action('ORCHARD_EXIT 1')
  }else{
   await wait('SCOUT_GLB_READY')
   await action('S01_BEGIN')
   await action('S01_HINT')
   await forward('S01_RANGE 0 true')
   await action('S01_LENS')
   await action('S01_STEP 2')
   await forward('S01_RANGE 2 true')
   await action('S01_PICKUP')
   if(!touch)await shot('carrying')
   await action('S01_HINT')
   if(touch)await tap(736,130);else await p.keyboard.press('c')
   await wait('VB01_MODEL 1 STAGE 3')
   if(touch)await tap(736,130);else await p.keyboard.press('c')
   await wait('VB01_MODEL 0 STAGE 3')
   await forward('S01_RANGE 3 true')
   await action('S01_LAMP')
   await shot('lit')
   const at=logs.length
   if(touch)await tap(736,35);else await p.keyboard.press('r')
   await wait('S01_REPLAY',at)
   await shot('room')
   await forward('S01_RANGE 0 true')
   await action('S01_LENS')
   await action('S01_STEP 2')
   await forward('S01_RANGE 2 true')
   await action('S01_PICKUP')
   const loc=logs.length
   await p.reload({timeout:100000})
   await wait('JOURNEY_READY S01 3',loc)
   await action('S01_BEGIN')
   await forward('S01_RANGE 3 true')
   await action('S01_LAMP')
   await action('JOURNEY_READY 0')
   if(!touch)await shot('trail')
   if(touch)await tap(726,326);else await p.keyboard.press('e')
   await wait('P00_STEP 1')
   const save=await p.evaluate(()=>[localStorage.getItem('lr.journey.s01.r2'),localStorage.getItem('lr.journey.v1'),localStorage.getItem('lr.trial.foundation.f01.r1')])
   assert.match(save[0],/step=4/)
   assert.equal(save[1],null);assert.equal(save[2],null)
  }
  assert.deepEqual(errors,[])
  console.log('PASS S01',kind)
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
