const { chromium } = require("playwright");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const url = process.env.GAME_URL;
const dir = process.env.SHOT_DIR || "/tmp/foundation-f01";
if (!url) throw Error("Set GAME_URL to the F01 release");
fs.mkdirSync(dir, { recursive: true });
const prior = "lr.trial.polish.v1.r5", current = "lr.trial.foundation.f01.r1";
async function test(browser, width) {
  const mobile = width === 812;
  const page = await browser.newPage({ viewport: { width, height: mobile ? 375 : 720 }, hasTouch: mobile, isMobile: mobile });
  const errors = [];
  page.on("pageerror", e => errors.push(e.message));
  page.on("console", m => { if (/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(m.text())) errors.push(m.text()); });
  const ready = () => page.waitForEvent("console", { predicate: m => m.text().includes("JOURNEY_READY 4"), timeout: 60000 });
  const read = key => page.evaluate(key => localStorage.getItem(key), key);
  await Promise.all([ready(), page.goto(url + "?home=1")]);
  console.log("BOOT F01",width,"JOURNEY_READY 4");
  const template = await read(current);
  assert.ok(template?.includes("Vector3"));
  const fixture = template.replace(/p=Vector3.*/, "p=Vector3(-252,0,-176)").replace("large=true", "large=false").replace(/pitch=.*/, "pitch=0.082").replace(/yaw=.*/, "yaw=0").replace(/run=.*/, "run=false");
  const session = mobile ? await page.context().newCDPSession(page) : null;
  const touch = (type,x,y) => session.send("Input.dispatchTouchEvent",{type,touchPoints:type==="touchEnd"?[]:[{x,y}]});
  async function place() {
    await page.evaluate(({current,prior,fixture}) => { localStorage.removeItem(current); localStorage.setItem(prior,fixture); },{current,prior,fixture});
    await Promise.all([ready(),page.reload()]);
    await page.waitForTimeout(700);
    assert.equal(await read(prior),fixture);
  }
  async function move(run) {
    await place();
    if (mobile) {
      if (run) {
        const toggled=page.waitForEvent("console",{predicate:m=>m.text().includes("ORCHARD_RUN true"),timeout:10000});
        await page.touchscreen.tap(181,329);
        await toggled;
      }
      await touch("touchStart",80,180);
      await touch("touchMove",145,180);
    } else {
      if (run) await page.keyboard.down("Shift");
      await page.keyboard.down("d");
    }
    await page.waitForTimeout(2000);
    if (mobile) await touch("touchEnd");
    else { await page.keyboard.up("d"); if(run)await page.keyboard.up("Shift"); }
    await page.waitForTimeout(900);
    const xyz=(await read(current)).match(/p=Vector3\(([^)]+)\)/)[1].split(",").map(Number);
    assert.equal(await read(prior),fixture);
    assert.equal(await read("lr.journey.v1"),null);
    const dx=xyz[0]+252;
    console.log("F01 runtime displacement",width,run?"run":"walk",dx);
    // Capture only after input is released; screenshot timeout must not hide
    // the movement measurements, but remains a separate visual evidence gate.
    try { await page.screenshot({path:dir+"/"+width+"-"+(run?"run":"walk")+".png",timeout:20000}); }
    catch (err) { console.log("VISUAL EVIDENCE MISSING",width,run?"run":"walk",err.message); }
    return dx;
  }
  const walk=await move(false), run=await move(true);
  assert.ok(walk>0.15 && walk<2.0, "walk displacement "+walk);
  assert.ok(run>walk*1.4 && run<4.0, "run displacement "+run);
  assert.deepEqual(errors,[]);
  console.log("PASS F01",width,{walk,run});
  await page.close();
}
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME||undefined,channel:process.env.CHROME_CHANNEL||undefined,args:["--enable-unsafe-swiftshader"]});
 try{for(const width of [1280,812])await test(browser,width);}finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
