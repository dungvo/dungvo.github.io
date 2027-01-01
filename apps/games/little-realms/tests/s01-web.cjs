const {chromium}=require('playwright')
const fs=require('node:fs'), assert=require('node:assert/strict')
const crypto=require('node:crypto')
const kind=process.env.KIND||'desktop', touch=kind==='touch', garden=kind==='garden'
const url=process.env.GAME_URL||'https://dungvo.github.io/apps/games/little-realms/releases/s01-r1/'
const viewport=touch?{width:812,height:375}:{width:1280,height:720}
const sleep=ms=>new Promise(r=>setTimeout(r,ms))
const dir=process.env.PROOF_DIR||'proof'
fs.mkdirSync(dir,{recursive:true})
;(async()=>{
 const b=await chromium.launch({executablePath:process.env.CHROME_BIN||undefined,args:process.env.SOFTWARE_GL?['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader']:[]})
 try {
  const p=await b.newPage({viewport,hasTouch:touch})
  const logs=[], errors=[]
  const sha=data=>crypto.createHash('sha256').update(data).digest('hex')
  const expected=process.env.PACK_HASH||sha(fs.readFileSync('releases/s01-r1/journey.bin'))
  console.log(b.version(),url,kind,expected)
  p.on('pageerror',err=>errors.push(err.message))
  p.on('console',m=>{
   const x=m.text()
   if(/SCRIPT ERROR|SHADER ERROR|Compilation failed|Failed to load script|^ERROR:/.test(x))errors.push(x)
   if(/S01_|JOURNEY_|SCOUT_|VB01_|P00_|P04_|GARDEN_|HOME_|ORCHARD_|WebGL|Godot Engine|[Ee]rror|ERROR/.test(x)){logs.push(x);console.log(x.slice(0,245))}
  })
  const wait=async (label,from=0)=>{
   const until=Date.now()+145000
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
  for(let i=0;i<32;i++){
   const probe=await p.request.get(url+'journey.bin?v=s01r1&check='+i)
   if(probe.ok()&&sha(await probe.body())===expected){found=true;break}
   await sleep(7000)
  }
  assert.ok(found,'Pages pack unavailable')
  const pack=p.waitForResponse(r=>r.url().includes('journey.bin'),{timeout:130000})
  await open(garden?'?home=1':'')
  assert.equal(sha(await (await pack).body()),expected)
  await wait(garden?'JOURNEY_READY 4':'JOURNEY_READY S01')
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
   const after=await p.evaluate(()=>[localStorage.getItem('lr.journey.v1'),localStorage.getItem('lr.journey.s01.r1')])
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
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
