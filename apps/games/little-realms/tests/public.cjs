// Smoke test the local release candidate or the exact deployed Pages URL.
const {chromium}=require('playwright');
(async()=>{
 const b=await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
 try{
 const t=await b.newPage({viewport:{width:812,height:375},hasTouch:true,isMobile:true});
 const events=[],errors=[];
 t.on('pageerror',e=>{errors.push(e.message);console.error(e.message)});
 t.on('console',m=>{
  const s=m.text();
  if(/P00_|ERROR|Godot Engine|WARNING|WebGL/.test(s))console.log(s.slice(0,350));
  if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s);
  events.push(s)
 });
 async function shot(label){
  const buf=await t.screenshot({type:'jpeg',quality:78});
  for(const chunk of buf.toString('base64').match(/.{1,6000}/g))console.log('SHOT'+label+' '+chunk);
 }
 const start=Date.now();
 await t.goto(process.env.GAME_URL||'http://localhost:8080/apps/games/little-realms/releases/p00-r1/');
 await t.locator('main').waitFor({state:'hidden',timeout:40000}).catch(async e=>{console.log(await t.locator('main').innerText());throw e});
 console.log('Load ms',Date.now()-start);
 await t.waitForTimeout(800);await shot('START');
 await t.touchscreen.tap(727,332);await t.waitForTimeout(2700);await shot('WALK');
 if(errors.length)throw Error(errors[0])
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
