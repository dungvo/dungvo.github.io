const {chromium}=require('playwright')
const fs=require('node:fs')
const assert=require('node:assert/strict')
const {GAME_URL,SHOT_DIR,CHROME,WIDTH}=process.env
const prior='lr.trial.polish.v1.r3'
const current='lr.trial.polish.v1.r4'
const baseline=GAME_URL.includes('polish-v1-r3/')
const slot=baseline?prior:current
fs.mkdirSync(SHOT_DIR,{recursive:true})

async function exercise(browser,width){
 const mobile=width===812
 const height=mobile?375:720
 const page=await browser.newPage({viewport:{width,height},hasTouch:mobile,isMobile:mobile})
 const errors=[]
 page.on('pageerror',error=>errors.push(error.message))
 page.on('console',message=>{
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(message.text())){
   console.error(message.text().slice(0,350))
   errors.push(message.text())
  }
  if(/PACK_SELECT|P04_STORAGE/.test(message.text()))console.log(message.text())
 })
 const wait=marker=>page.waitForEvent('console',{predicate:msg=>msg.text().includes(marker),timeout:45000})
 const settle=async()=>page.waitForTimeout(580)
 const capture=async name=>{
  await settle()
  await page.screenshot({path:SHOT_DIR+'/'+width+'-'+name+'.png'})
  assert.deepEqual(errors,[])
  console.log('SHOT',width,name)
 }
 const read=key=>page.evaluate(key=>localStorage.getItem(key),key)
 const tap=(left,top)=>mobile?page.touchscreen.tap(left,top):page.mouse.click(left,top)
 await Promise.all([wait('JOURNEY_READY 4'),page.goto(GAME_URL+'?home=1')])
 await capture('start')
 const template=await read(slot)
 assert.ok(template.includes('Vector3'))
 async function place(position,pitch,yaw=0,view=0,stage=0){
  const fixture=template.replace(/p=Vector3.*/,'p=Vector3('+position+')').replace('large=true','large=false').replace(/pitch=.*/,'pitch='+pitch).replace(/yaw=.*/,'yaw='+yaw).replace('view=0','view='+view).replace('step=0','step='+stage)
  await page.evaluate(({slot,prior,fixture})=>{
   localStorage.removeItem(slot)
   localStorage.setItem(prior,fixture)
  },{slot,prior,fixture})
  await Promise.all([wait('P04_RESTORE'),wait('JOURNEY_READY 4'),page.reload()])
  await settle()
  if(!baseline)assert.equal(await read(prior),fixture)
 }
 await place('-252,0,208.8',-.03,0,1)
 await capture('far')
 const measure=async name=>{
  const sample=await page.evaluate(()=>new Promise(resolve=>{
   const intervals=[]
   let previous
   function tick(time){
    if(previous!==undefined)intervals.push(time-previous)
    previous=time
    if(intervals.length<90)return requestAnimationFrame(tick)
    intervals.sort((first,second)=>first-second)
    resolve({median:intervals[45],p95:intervals[85],fps:90000/intervals.reduce((sum,value)=>sum+value,0)})
   }
   requestAnimationFrame(tick)
  }))
  console.log('RAF',width,name,JSON.stringify(sample))
 }
 await measure('courtyard')
 await Promise.all([wait('P04_BAG'),mobile?tap(720,278):page.keyboard.press('b')])
 await capture('bag')
 if(!baseline){
  await Promise.all([wait('PACK_SELECT 1'),tap(width/2-120*height/720,height/2-61*height/720)])
  await capture('petal')
 }
 await page.keyboard.press('Escape')
 await capture('closed')
 await place('-252,0,-152.33',.13)
 await capture('stairs')
 await page.keyboard.down('w')
 await Promise.all([
  page.waitForTimeout(620).then(()=>page.keyboard.up('w')),
  (async()=>{
   for(let index=0;index<7;index++){
    await page.waitForTimeout(28)
    await page.screenshot({path:SHOT_DIR+'/'+width+'-climb'+index+'.png'})
   }
  })()
 ])
 await capture('landing')
 const here=await read(slot)
 const coord=here.match(/p=Vector3\(([^)]+)\)/)[1].split(',').map(Number)
 console.log('Deck',coord)
 if(!baseline)assert.ok(Math.abs(coord[1]-.432)<.001 && coord[2]<-156)
 await Promise.all([wait('JOURNEY_READY 4'),page.reload()])
 await capture('restored')
 await place('-252,0,-172',.013,Math.PI/2)
 await page.keyboard.down('d')
 await page.waitForTimeout(320)
 await page.keyboard.up('d')
 await capture('side')
 await place('-112,0,43',.18)
 await page.keyboard.down('w')
 await page.waitForTimeout(1840)
 await page.keyboard.up('w')
 await capture('trunk')
 const blocked=await read(slot)
 console.log('Root',blocked.match(/p=Vector3.*/)[0])
 if(!baseline){
  const stop=Number(blocked.match(/p=Vector3\(([^)]+)\)/)[1].split(',')[2])
  assert.ok(stop>36.7 && stop<37)
 }
 await place('-112,0,36.86',.15,Math.PI,1)
 await capture('reverse')
 await measure('reverse')
 await place('-112,0,31',.20)
 await capture('embedded')
 await place('-576,0,-920.16',.08)
 await capture('orchard')
 await place('0,0,78',.26,0,0,2)
 await Promise.all([wait('P04_BAG'),page.keyboard.press('b')])
 await capture('depot')
 if(!baseline){
  await Promise.all([wait('P04_STORAGE true'),tap(width/2,height/2+245*height/720)])
  await capture('stored')
  assert.ok((await read(slot)).includes('depot=true'))
  await Promise.all([wait('P04_STORAGE false'),tap(width/2,height/2+245*height/720)])
 }
 assert.equal(await read('lr.journey.v1'),null)
 assert.deepEqual(errors,[])
 await page.close()
 console.log('PASS',width)
}
;(async()=>{
 const browser=await chromium.launch({channel:CHROME})
 try{
  for(const width of WIDTH?[Number(WIDTH)]:[1280,812])await exercise(browser,width)
 }finally{await browser.close()}
})().catch(error=>{console.error(error);process.exitCode=1})
