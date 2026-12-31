"""Run explicitly on the T003 branch. All trials use the same Chromium process."""
import hashlib
import json
import math
import statistics
import subprocess
import tempfile
from pathlib import Path

GAME = Path(__file__).resolve().parents[2]
BUILDS = {
    "fork": ("3606e3cad12cfbd5babac0be0e1c3b7f9f9f4f1d", "3e843c40fcea74e9736c58a00ff5f90cf8668b892b397909d09b8fda1199e15b"),
    "motion": ("ef86209b03d34b5f6063609535959d4a1c1cb423", "d874601024ddace783a3ba84fc6d46fe230bcead9dcfd422451a1df0e563699b"),
}
SAMPLE = """([ms,drag]) => new Promise(resolve=>{
 const times=[];
 let start,prev;
 function step(t){
   if(start===undefined) start=t;
   if(t>prev) times.push(t-prev);
   prev=t;
   if(drag){
     const x=720-240*Math.sin(Math.PI*Math.min(1,(t-start)/ms));
     document.querySelector("canvas").dispatchEvent(new MouseEvent("mousemove",
        {clientX:x,clientY:270,buttons:1,bubbles:true}));
   }
   if(t-start<ms) requestAnimationFrame(step);
   else resolve(times);
 }
 requestAnimationFrame(step);
})"""


def trial(browser, url, out, label):
    ctx = browser.new_context(viewport={"width":960,"height":540},device_scale_factor=1)
    try:
        page = ctx.new_page()
        page.goto(url,timeout=90000)
        page.locator("#status").wait_for(state="detached",timeout=90000)
        page.wait_for_timeout(4200)
        assert page.locator("canvas").evaluate("c=>[c.width,c.height]")==[960,540]
        results = {}
        def tap(x,y,delay=420):
            page.mouse.click(x*1.5,y*1.5)
            page.wait_for_timeout(delay)
        def record(name,ms):
            samples=page.evaluate(SAMPLE,[ms,name=="pan"])
            assert len(samples)>=3,(label,name,samples)
            results[name]=samples
            print("T003",label,name,len(samples),round(statistics.median(samples),1),
                  round(sorted(samples)[math.ceil(.95*len(samples))-1],1),flush=True)
        for _ in range(3):
            tap(300,320)
        page.mouse.move(720,270)
        page.mouse.down()
        record("pan",2000)
        page.mouse.move(720,270)
        page.mouse.up()
        page.wait_for_timeout(750)
        tap(169,179)
        tap(40,324)
        page.screenshot(path=str(out/(label+"-profile.png")))
        record("profile",2300)
        tap(536,44)
        tap(273,153,1600)
        tap(379,147)
        tap(485,196)
        tap(299,153)
        tap(487,291,240)
        record("duel",1550)
        page.screenshot(path=str(out/(label+"-duel.png")))
        tap(562,324,1400)
        tap(611,25)
        page.screenshot(path=str(out/(label+"-return.png")))
        return results
    finally:
        ctx.close()


def compare(browser, web, out):
    url="http://127.0.0.1:8765/"
    with tempfile.TemporaryDirectory(dir=web) as temp:
        root=Path(temp)
        urls={"candidate":url+"index.html"}
        for key,(commit,expected) in BUILDS.items():
            folder=root/key
            folder.mkdir()
            for name in ("index.html","index.pck"):
                data=subprocess.check_output(["git","show",commit+":apps/games/astral-oath-saga/map-1/"+name],cwd=GAME)
                (folder/name).write_bytes(data)
            assert hashlib.sha256(data).hexdigest()==expected
            for file in web.glob("index.*"):
                if file.name not in ("index.html","index.pck"):
                    (folder/file.name).symlink_to(file.resolve())
            urls[key]=url+root.name+"/"+key+"/index.html"
        report={}
        keys=list(urls)
        for i in range(3):
            for k in keys[i:]+keys[:i]:
                name=k+str(i+1)
                report[name]=trial(browser,urls[k],out,name)
                (out/"desktop-timing.json").write_text(json.dumps(report))
