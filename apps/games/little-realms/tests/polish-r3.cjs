const {chromium} = require('playwright')
const assert = require('node:assert/strict')
const fs = require('node:fs')
const {GAME_URL, SHOT_DIR, CHROME} = process.env
fs.mkdirSync(SHOT_DIR, {recursive:true})
const slot = 'lr.trial.polish.v1.' + (GAME_URL.includes('-r2/') ? 'r2' : 'r3')

async function exercise(browser, width, height) {
 const mobile = width === 812
 const page = await browser.newPage({viewport:{width,height}, isMobile:mobile, hasTouch:mobile})
 await page.addInitScript(()=>{
  const clear=WebGL2RenderingContext.prototype.clear
  window.rendered=false
  WebGL2RenderingContext.prototype.clear=function(mask){
   window.rendered=true
   return clear.call(this,mask)
  }
 })
 const errors = []
 page.on('pageerror', error => errors.push(error.message))
 page.on('console', msg => {
  if (/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(msg.text())) errors.push(msg.text())
  if (/READY|BIG|ERROR|WebGL API/.test(msg.text())) console.log(msg.text().slice(0,200))
 })
 const wait = marker => page.waitForEvent('console',{predicate:message=>message.text().includes(marker),timeout:60000})
 const shot = name => page.screenshot({path:SHOT_DIR+'/'+width+'-'+name+'.png'})
 const settle = () => page.waitForTimeout(850)
 const read = key => page.evaluate(key=>localStorage.getItem(key),key)
 const measure = async name => {
  const frames = await page.evaluate(()=>new Promise(resolve=>{
   const stamps=[]
   function sample(now){
    if(window.rendered) stamps.push(now)
    window.rendered=false
    if(now-start<3000) requestAnimationFrame(sample)
    else resolve(stamps.slice(1).map((stamp,index)=>stamp-stamps[index]))
   }
   const start=performance.now()
   requestAnimationFrame(sample)
  }))
  frames.sort((first,second)=>first-second)
  assert.ok(frames.length>0,'No WebGL frames')
  console.log(name,width,frames.length,'frames, mean ms', (frames.reduce((sum,dt)=>sum+dt)/frames.length).toFixed(2),'p95 ms', frames[Math.floor(.95*frames.length)].toFixed(2))
 }
 const session = await page.context().newCDPSession(page)
 const touch = (type,left,top) => session.send('Input.dispatchTouchEvent',{type,touchPoints:type==='touchEnd'?[]:[{x:left,y:top}]})
 const drag = async distance => {
  if(mobile){
   await touch('touchStart',505,261)
   await touch('touchMove',505,261-distance*height/720)
   await touch('touchEnd')
  } else {
   await page.mouse.move(760,515)
   await page.mouse.down()
   await page.mouse.move(760,515-distance,{steps:8})
   await page.mouse.up()
  }
  await settle()
 }
 await Promise.all([wait('JOURNEY_READY 4'),page.goto(GAME_URL+'?home=1')])
 await settle()
 await shot('normal')
 await measure('normal')
 const tiny=wait('P04_BIG false')
 if(mobile) await page.touchscreen.tap(600,329)
 else await page.keyboard.press('c')
 await page.waitForTimeout(980)
 await shot('zoom')
 await tiny
 await settle()
 await shot('tiny')
 await drag(210)
 await shot('level')
 await measure('tiny')
 if(mobile){
  await page.touchscreen.tap(181,329)
  await touch('touchStart',80,180)
  await touch('touchMove',125,180)
 } else {
  await page.keyboard.down('Shift')
  await page.keyboard.down('d')
 }
 await page.waitForTimeout(440)
 for(let frame=0;frame<10;frame++){
  await shot('run'+frame)
  await page.waitForTimeout(26)
 }
 if(mobile) await touch('touchEnd')
 else {
  await page.keyboard.up('Shift')
  await page.waitForTimeout(450)
  await shot('walk')
  await page.keyboard.up('d')
 }
 await settle()
 await shot('idle')
 await drag(358)
 await shot('sky')
 await Promise.all([wait('P04_BIG true'),mobile?page.touchscreen.tap(600,329):page.keyboard.press('c')])
 await settle()
 await shot('return')
 const save = await read(slot)
 console.log(save.match(/p=Vector3.*|pitch=.*/g))
 assert.ok(save && save.includes('Vector3'))
 assert.ok(Number(save.match(/p=Vector3\(([^,]+)/)[1])>-251)
 assert.ok(Number(save.match(/pitch=([^\n]+)/)[1])<-.5)
 fs.writeFileSync(SHOT_DIR+'/'+width+'-save.txt', save)
 await Promise.all([wait('JOURNEY_READY 4'),page.reload()])
 await settle()
 await shot('reload')
 assert.equal((await read(slot)).match(/p=Vector3.*/)[0],save.match(/p=Vector3.*/)[0])
 assert.equal(await read('lr.journey.v1'),null)
 if(slot.endsWith('r3')){
  const prior='lr.trial.polish.v1.r2'
  const fixture=fs.readFileSync(process.env.R2_DIR+'/'+width+'-save.txt','utf8')
  await page.evaluate(({slot,prior,fixture})=>{
   localStorage.removeItem(slot)
   localStorage.setItem(prior,fixture)
  },{slot,prior,fixture})
  await Promise.all([wait('P04_RESTORE'),page.reload()])
  await settle()
  await page.keyboard.press('n')
  await page.waitForTimeout(2100)
  await shot('night')
  assert.equal(await read(prior),fixture)
  assert.ok((await read(slot)).includes(fixture.match(/p=Vector3.*/)[0]))
 }
 const lawn=save.replace(/p=Vector3.*/,'p=Vector3(-120, 0, 55)').replace(/pitch=.*/,'pitch=0.24').replace('large=true','large=false')
 await page.evaluate(({slot,lawn})=>localStorage.setItem(slot,lawn),{slot,lawn})
 await Promise.all([wait('P04_RESTORE'),page.reload()])
 await settle()
 await shot('grass')
 await measure('grass')
 await Promise.all([wait('JOURNEY_READY 5'),page.goto(GAME_URL+'?p=5')])
 await settle()
 await shot('village')
 assert.deepEqual(errors,[])
 await page.close()
 console.log('PASS',width)
}

;(async()=>{
 const browser=await chromium.launch({channel:CHROME})
 try {
  console.log(browser.version())
  await exercise(browser,1280,720)
  await exercise(browser,812,375)
 } finally { await browser.close() }
})().catch(error=>{console.error(error);process.exitCode=1})
