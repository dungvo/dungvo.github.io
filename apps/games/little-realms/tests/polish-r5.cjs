const {chromium}=require('playwright')
const fs=require('node:fs')
const assert=require('node:assert/strict')
const {GAME_URL,SHOT_DIR,CHROME,WIDTH}=process.env
const prior='lr.trial.polish.v1.r4'
const current='lr.trial.polish.v1.r5'
const baseline=GAME_URL.includes('polish-v1-r4/')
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
 async function place(position,pitch,yaw=0,view=0,stage=0,big=false){
  const fixture=template.replace(/p=Vector3.*/,'p=Vector3('+position+')').replace('large=true','large='+big).replace(/pitch=.*/,'pitch='+pitch).replace(/yaw=.*/,'yaw='+yaw).replace('view=0','view='+view).replace('step=0','step='+stage)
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
 await place('-252,0,-176',.082)
 const session=await page.context().newCDPSession(page)
 const touch=(type,x,y)=>session.send('Input.dispatchTouchEvent',{type,touchPoints:type==='touchEnd'?[]:[{x,y}]})
 if(mobile){
  await Promise.all([wait('ORCHARD_RUN true'),tap(181,329)])
  await touch('touchStart',80,180)
  await touch('touchMove',145,180)
 }else{
  await page.keyboard.down('Shift')
  await page.keyboard.down('d')
 }
 await page.waitForTimeout(530)
 for(let index=0;index<12;index++){
  await page.screenshot({path:SHOT_DIR+'/'+width+'-run'+index+'.png'})
  await page.waitForTimeout(15)
 }
 if(mobile)await touch('touchEnd')
 else{
  await page.keyboard.up('Shift')
  await page.waitForTimeout(460)
  await page.screenshot({path:SHOT_DIR+'/'+width+'-walk.png'})
  await page.keyboard.up('d')
 }
 await capture('idle')
 const coords=async()=> (await read(slot)).match(/p=Vector3\(([^)]+)\)/)[1].split(',').map(Number)
 console.log('Run',await coords())
 assert.ok((await coords())[0]>-247)
 const probe=async(name,x,z,end,ms,big=false)=>{
  await place([x*36,0,z*36].join(','),.15,0,0,0,big)
  await page.keyboard.down('Shift')
  await page.keyboard.down('w')
  await page.waitForTimeout(ms)
  await page.screenshot({path:SHOT_DIR+'/'+width+'-'+name+'-held.png'})
  await page.keyboard.up('w')
  await page.keyboard.up('Shift')
  await capture(name)
  const pos=await coords()
  console.log(name,pos)
  if(!baseline)assert.ok(Math.abs(pos[2]/36-end)<.001)
 }
 await probe('pot',-10.4,-4.73,-5.42+.225*1.18+.0046,1350)
 await measure('pot')
 await probe('post',.7,-3.95,-4.6+.14+.0046,1970)
 await probe('hall',-8.24,-11.,-11.62+.225*.91+.0046,1230)
 await probe('normal',-10.4,-4.18,-5.42+.255*1.18+.265,640,true)
 await place('-374.4,0,-195.12',.13)
 await capture('restored')
 await place('-374.4,0,-164.5',.118,Math.PI/2)
 await page.keyboard.down('Shift')
 await page.keyboard.down('d')
 await page.waitForTimeout(1680)
 await capture('edge')
 await page.keyboard.up('d')
 await page.keyboard.up('Shift')
 await settle()
 const edge=await coords()
 console.log('Side',edge)
 if(!baseline)assert.ok(Math.abs(edge[2]/36-(-5.42+.225*1.18+.0046))<.001)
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
