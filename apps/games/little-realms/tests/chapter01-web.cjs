const {chromium}=require('playwright')
const assert=require('node:assert/strict')
const fs=require('node:fs')
const url=process.env.GAME_URL||'http://127.0.0.1:8123/apps/games/little-realms/releases/chapter01-r1/'
const prefix=url.startsWith('file:')?'chapter01-local':'chapter01'
const delay=ms=>new Promise(resolve=>setTimeout(resolve,ms))
;(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME_BIN||undefined,args:['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader']})
 try{
  const page=await browser.newPage({viewport:{width:1280,height:720}})
  let lines=[],errors=[]
  page.on('requestfailed',r=>console.log('FAILED',r.url().slice(0,160),r.failure()))
  page.on('response',r=>{if(!r.ok())console.log('HTTP',r.status(),r.url().slice(0,160))})
  page.on('pageerror',err=>errors.push(err.message))
  page.on('console',msg=>{
   const s=msg.text()
   if(/CHAPTER01_|GARDEN_ZONE|Godot Engine|ERROR|Error/.test(s))console.log(s.slice(0,350))
   if(/SCRIPT ERROR|SHADER ERROR|Failed to load script|^ERROR:/.test(s))errors.push(s)
   lines.push(s)
  })
  async function wait(label){
   const finish=Date.now()+110000
   while(!errors.length&&!lines.some(l=>l.startsWith(label))&&Date.now()<finish){
    await delay(500)
    const state=await page.evaluate(()=>document.querySelector('#retry')&&!document.querySelector('#retry').hidden?document.querySelector('#state').textContent:'')
    if(state)throw Error(state)
   }
   assert.deepEqual(errors,[])
   assert.ok(lines.some(l=>l.startsWith(label)),label+' missing')
  }
  await page.goto(url,{waitUntil:'domcontentloaded'})
  await wait('CHAPTER01_READY 0')
  await page.waitForSelector('main',{state:'hidden'})
  await delay(4500)
  await page.keyboard.press('Enter')
  await delay(1500)
  await page.screenshot({path:prefix+'-start.png'})
  await page.keyboard.press('e')
  await wait('CHAPTER01_STEP bed 1')
  assert.match(await page.evaluate(()=>window.readChapterOne()),/index=1\b/)
  await delay(1200)
  await page.reload({waitUntil:'domcontentloaded'})
  await wait('CHAPTER01_READY 1')
  await page.screenshot({path:prefix+'-resume.png'})
  console.log('C01_WEB_START_SAVE_PASS')
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
