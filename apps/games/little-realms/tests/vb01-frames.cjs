// Frame intervals in a still scene. This is a browser measurement, not GPU timing.
const {chromium} = require('playwright');
(async () => {
 const browser = await chromium.launch({
  executablePath:process.env.CHROME_BIN || undefined,
  args:process.env.SOFTWARE_GL ? ['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader'] : []
 });
 try {
  const viewport={width:812,height:375};
  const page=await browser.newPage({viewport,hasTouch:true});
  const url=process.env.GAME_URL || 'https://dungvo.github.io/apps/games/little-realms/releases/vb01-r1/';
  const started=Date.now();
  await page.goto(url,{timeout:90000});
  await page.waitForSelector('main[hidden]',{state:'attached',timeout:50000});
  const readyMs=Date.now()-started;
  const timing=await page.evaluate(async()=>{
   const times=[];
   for(let i=0;i<46;i++)times.push(await new Promise(resolve=>requestAnimationFrame(resolve)));
   const intervals=times.slice(1).map((t,i)=>t-times[i]).sort((a,b)=>a-b);
   return {count:intervals.length,p50Ms:intervals[22],p95Ms:intervals[42],meanMs:(times[45]-times[0])/45};
  });
  console.log({url,viewport,chromium:browser.version(),readyMs,timing});
 } finally {
  await browser.close();
 }
})().catch(err=>{console.error(err);process.exitCode=1;});
