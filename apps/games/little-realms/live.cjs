const {chromium}=require('playwright'), fs=require('fs');
(async()=>{
 const b=await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
 try{
 const page=await b.newPage({viewport:{width:812,height:375},hasTouch:true,isMobile:true});
 const url=process.env.GAME_URL;
 for(let i=0;i<=55;i++){
  const r=await page.request.get(url+'dew.bin?verify='+i);
  if(r.ok()&&(await r.body()).equals(fs.readFileSync('releases/p00-r1/dew.bin')))break;
  if(i===55)throw Error('Missing live P00 package');
  await page.waitForTimeout(10000)
 }
 console.log('PASS live package bytes');
 await page.addInitScript(()=>{Object.defineProperty(window,'DecompressionStream',{value:undefined})});
 page.on('response',r=>{if(r.request().isNavigationRequest())console.log('Page',r.url(),r.status())});page.on('pageerror',e=>console.log('Page error',e.message));
 await page.goto(url+"?v=11");
 await page.getByText(/chưa hỗ trợ giải nén/).waitFor();
 await page.getByText('Chơi bản nhẹ').tap();
 await page.waitForTimeout(2300);console.log('Body',page.url(),await page.title(),(await page.locator('body').innerText()).slice(0,220));
 console.log("Canvases",await page.locator("canvas").evaluateAll(xs=>xs.map(c=>[c.id,c.width,c.height,c.clientWidth])));await page.waitForTimeout(2500)
 await page.locator('#pause').dispatchEvent('click',{},{timeout:60000});await page.locator('#back').waitFor({state:'visible',timeout:60000});await page.locator('#back').dispatchEvent('click',{},{timeout:60000});await page.locator('#back').waitFor({state:'hidden',timeout:60000})
 console.log('PASS 008 fallback pause and resume',page.url())
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
