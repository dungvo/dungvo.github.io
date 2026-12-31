// Real browser smoke test; screenshots are captures, not illustration assets.
const {chromium}=require('playwright');
const fs=require('node:fs');
const assert=require('node:assert/strict');
(async()=>{
 const b=await chromium.launch({channel:'chrome',args:['--enable-unsafe-swiftshader']});
 const base=process.env.GAME_URL;
 const out=process.env.SHOT_DIR||'/tmp/lr-polish-shots';
 fs.mkdirSync(out,{recursive:true});
 try{
  for(const viewport of [{width:1280,height:720},{width:812,height:375}]){
   const p=await b.newPage({viewport,hasTouch:viewport.width===812,isMobile:viewport.width===812});
   const events=[],errors=[];
   p.on('console',m=>{const s=m.text();events.push(s);if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(s))errors.push(s)});
   p.on('pageerror',e=>errors.push(e.message));
   const wait=async(s)=>{for(let i=0;i<240;i++){if(errors.length)throw Error(errors[0]);if(events.some(e=>e.includes(s))){events.splice(0,events.findIndex(e=>e.includes(s))+1);return}await p.waitForTimeout(500)}throw Error('Missing '+s)};
   const shot=async(name)=>{await p.waitForTimeout(900);await p.screenshot({path:`${out}/${viewport.width}-${name}.png`});};
   await p.goto(base+'?home=1');await wait('JOURNEY_READY 4');await shot('normal');
   await p.keyboard.press('c');await wait('P04_BIG false');await shot('tiny');
   await p.keyboard.down('w');await p.waitForTimeout(650);await p.keyboard.up('w');
   await p.keyboard.press('c');await wait('P04_BIG true');await shot('return');
   await p.reload();await wait('JOURNEY_READY 4');await shot('reload');
   assert.equal(errors.length,0);await p.close();
   console.log('PASS browser',viewport.width);
  }
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exit(1)});
