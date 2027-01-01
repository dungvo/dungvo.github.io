function emit(name,data){for(const chunk of data.toString("base64").match(/.{1,6000}/g)) console.log('LRPHOTO_'+name+' '+chunk)}
const {chromium}=require('playwright');
(async()=>{
const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader']});
try{
const kind='desktop',t=kind==='touch';let p=await b.newPage({viewport:t?{width:812,height:375}:{width:1280,height:720},hasTouch:t,isMobile:t});
require('fs').mkdirSync('proof');let logs=[];p.on('console',m=>{let s=m.text();logs.push(s);if(/GARDEN|JOURNEY|HOME_|ORCHARD|ERROR|P04/.test(s))console.log(s.slice(0,150))});
const shot=async s=>{await p.waitForTimeout(1150);const jpg=await p.screenshot({path:'proof/f01-'+kind+'-'+s+'.jpg',quality:84,timeout:105000});if(['entry','target','action2','action5'].includes(s))emit(s,jpg);console.log(s,await p.evaluate(()=>localStorage.getItem('lr.trial.foundation.f01.r1')?.match(/p=Vector3[^)]*\)/)?.[0]))};
console.log(b.version(),'https://dungvo.github.io/apps/games/little-realms/releases/f01-r1/');await p.goto('https://dungvo.github.io/apps/games/little-realms/releases/f01-r1/',{timeout:90000});await p.waitForSelector('main[hidden]',{state:'attached',timeout:180000});await shot('entry');
if(t){let c=await p.context().newCDPSession(p);const touch=(type,y)=>c.send('Input.dispatchTouchEvent',{type,touchPoints:y?[{x:80,y}]:[]});await touch('touchStart',280);await touch('touchMove',175);await p.waitForTimeout(2600);await touch('touchEnd');await shot('move');await p.touchscreen.tap(717,329);await shot('use');await p.touchscreen.tap(717,329);await shot('end');return}
const key=k=>p.keyboard.press(k);await p.keyboard.down('w');await p.waitForTimeout(2400);await p.keyboard.up('w');await shot('move');await key('e');await shot('e');await key('q');await shot('route');
for(let i=0;i<140&&!logs.some(l=>l.includes('HOME_AT 12')||l.includes('GARDEN_AT 29'));i++)await p.waitForTimeout(500);
await shot('target');for(let i=1;i<=5;i++){await key('Space');await p.waitForTimeout(4300);await shot('action'+i)}
}finally{await b.close()}})().catch(e=>{console.error(e);process.exitCode=1})
