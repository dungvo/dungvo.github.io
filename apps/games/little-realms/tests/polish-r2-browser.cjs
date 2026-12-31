const {chromium}=require('playwright');
const fs=require('node:fs');
const assert=require('node:assert/strict');
(async()=>{
 const b=await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
 const base='https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r2/';
 const out='/tmp/lr-r2-shots';fs.mkdirSync(out,{recursive:true});
 try{
  for(const viewport of [{width:1280,height:720},{width:812,height:375}]){
   const p=await b.newPage({viewport,hasTouch:viewport.width===812,isMobile:viewport.width===812});
   const events=[],errors=[];
   p.on('console',m=>{const s=m.text();events.push(s);if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s);if(/JOURNEY_READY|P04_BIG|ORCHARD_RUN|ERROR/.test(s))console.log(s)});
   p.on('pageerror',e=>errors.push(e.message));
   const wait=async(s)=>{for(let i=0;i<240;i++){if(errors.length)throw Error(errors[0]);if(events.some(e=>e.includes(s))){events.splice(0,events.findIndex(e=>e.includes(s))+1);return}await p.waitForTimeout(500)}throw Error('Missing '+s)};
   const shot=async(name)=>{await p.waitForTimeout(350);await p.screenshot({path:out+'/'+viewport.width+'-'+name+'.png'});};
   const drag=async()=>{let x=viewport.width*.55,y=viewport.height*.72;await p.mouse.move(x,y);await p.mouse.down();await p.mouse.move(x,viewport.height*.18,{steps:13});await p.mouse.up();};
   await p.goto(base+'?home=1');await wait('JOURNEY_READY 4');await shot('normal');
   await p.keyboard.press('c');await wait('P04_BIG false');await shot('tiny');
   await drag();await shot('look-up');
   await p.keyboard.press('v');await p.keyboard.press('v');await p.keyboard.press('v');
   await p.keyboard.down('w');await p.waitForTimeout(600);await p.screenshot({path:out+'/'+viewport.width+'-walk.png'});await p.keyboard.up('w');
   await p.keyboard.press('r');await wait('ORCHARD_RUN true');await p.keyboard.down('w');await p.waitForTimeout(600);await p.screenshot({path:out+'/'+viewport.width+'-run.png'});await p.keyboard.up('w');
   await p.keyboard.press('c');await wait('P04_BIG true');await p.reload();await wait('JOURNEY_READY 4');await shot('reload');
   await p.goto(base+'?p=5');await wait('JOURNEY_READY 5');await shot('village');await drag();await shot('village-up');
   assert.equal(errors.length,0);await p.close();console.log('PASS browser r2',viewport.width);
  }
  // Fresh garden chapter, move off leaf to the lawn without changing saved state.
  const p=await b.newPage({viewport:{width:1280,height:720}});
  const errors=[],events=[];p.on('console',m=>{const s=m.text();events.push(s);if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s)});p.on('pageerror',e=>errors.push(e.message));
  await p.goto(base+'?p=4');
  for(let i=0;i<240&&!events.some(s=>s.includes('JOURNEY_READY 4'));i++){if(errors.length)throw Error(errors[0]);await p.waitForTimeout(500)}
  assert(events.some(s=>s.includes('JOURNEY_READY 4')));
  await p.keyboard.down('a');await p.waitForTimeout(7800);await p.keyboard.up('a');await p.waitForTimeout(800);
  await p.screenshot({path:out+'/1280-lawn.png'});assert.equal(errors.length,0);await p.close();
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exit(1)});
