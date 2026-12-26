"""Smoke test the exact CI Web export using Chrome and landscape touch emulation."""
import os, pathlib, shutil, subprocess, sys
from playwright.sync_api import sync_playwright
from PIL import Image, ImageChops
from io import BytesIO
web = pathlib.Path(sys.argv[1]).resolve()
out = pathlib.Path(sys.argv[2]).resolve()
out.mkdir(parents=True, exist_ok=True)
chrome = shutil.which("google-chrome") or shutil.which("google-chrome-stable") or shutil.which("chromium")
if not chrome:
    raise RuntimeError("No Chrome executable")
print(subprocess.check_output([chrome,"--version"],text=True))
def play(browser, url, prefix=""):
    for mobile,w,h in [(False,960,540),(True,812,375)]:
        name=prefix+("touch" if mobile else "desktop")
        ctx=browser.new_context(viewport={"width":w,"height":h},is_mobile=mobile,has_touch=mobile,device_scale_factor=3 if mobile else 1)
        page=ctx.new_page()
        errors=[]
        page.on("pageerror",lambda e:errors.append(str(e)))
        page.goto(url,wait_until="load",timeout=120000)
        cv=page.locator("canvas")
        cv.wait_for(timeout=30000)
        page.locator("#status").wait_for(state="detached",timeout=120000)
        page.wait_for_timeout(5500)
        backing=cv.evaluate("c=>[c.width,c.height]")
        print(name,"render size",backing,flush=True)
        if mobile:
            assert 810<=backing[0]<=1220 and 374<=backing[1]<=564, backing
        rect=cv.bounding_box()
        scale=min(rect["width"]/640,rect["height"]/360)
        def xy(x,y):
            return rect["x"]+(rect["width"]-640*scale)/2+x*scale,rect["y"]+(rect["height"]-360*scale)/2+y*scale
        def tap(x,y):
            xx,yy=xy(x,y)
            (page.touchscreen.tap if mobile else page.mouse.click)(xx,yy)
            page.wait_for_timeout(400)
        def browser_finger(identifier, x, y, cancel=False):
            # Playwright touchscreen.tap always starts a single contact at zero
            # in this runner. Also exercise changing WebKit-style identifiers.
            xx,yy=xy(x,y)
            cv.evaluate("""(canvas, [id, x, y, cancel]) => {
                const point = new Touch({identifier:id, target:canvas, clientX:x, clientY:y,
                    pageX:x+scrollX, pageY:y+scrollY, screenX:x, screenY:y});
                for (const type of ['touchstart',cancel ? 'touchcancel' : 'touchend']) {
                    const held = type === 'touchstart' ? [point] : [];
                    canvas.dispatchEvent(new TouchEvent(type, {bubbles:true, cancelable:true,
                        touches:held,targetTouches:held,changedTouches:[point]}));
                }
            }""", [identifier, xx, yy, cancel])
            page.wait_for_timeout(500)
        def shot(label):
            data=page.screenshot(scale="css",path=str(out/f"{name}-{label}.png"))
            return Image.open(BytesIO(data)).convert("RGB")
        def color_at(img,x,y):
            px,py=xy(x,y)
            return img.getpixel((round(px),round(py)))
        # Software WebGL may round a single RGB component up/down by one.
        # Keep color and glyph changes distinct from this quantization noise.
        def same_pixels(one,two,box):
            delta=ImageChops.difference(one.crop(box),two.crop(box))
            return max(hi for lo,hi in delta.getextrema())<=1
        def different_text(one,two,box):
            delta=ImageChops.difference(one.crop(box),two.crop(box))
            return sum(delta.convert("L").histogram()[25:])>=30
        opening=shot("opening")
        if mobile:
            # Compare the static speaking portrait, away from the animated cue.
            portrait=tuple(round(v) for v in (*xy(31,267),*xy(94,328)))
            browser_finger(15,300,320,cancel=True)
            canceled=shot("canceled")
            assert same_pixels(opening,canceled,portrait), "cancel advanced story"
            for ident in (1,42,901):
                browser_finger(ident,300,320)
        else:
            for _ in range(3): tap(300,320)
        before=shot("ready")
        tap(404,25)
        shot("atlas")
        tap(536,44)
        # Measure the browser's frame intervals without imposing the speed of
        # this virtual software renderer on real hardware.
        page.evaluate("""() => {
            window.intervals=[];
            let prev=performance.now();
            function collect(t) {
                if(t>prev) intervals.push(t-prev);
                prev=t;
                if(intervals.length<600) requestAnimationFrame(collect);
            }
            requestAnimationFrame(collect);
        }""")
        if mobile:
            browser_finger(627,169,179)
        else:
            tap(169,179)
        selected=shot("selected")
        a=color_at(before,161,151);b=color_at(selected,161,151)
        assert a!=b, f"{name}: movement highlight not rendered {a} {b}"
        tap(40,324)
        sheet=shot("profile")
        tap(480,102)
        skills=shot("skills")
        block=tuple(round(v) for v in (*xy(216,130),*xy(510,299)))
        assert different_text(sheet,skills,block), "skill tab did not update"
        tap(536,44)
        if mobile:
            browser_finger(92,247,127)
        else:
            tap(247,127)
        page.wait_for_timeout(1300)
        arrived=shot("arrived")
        c=color_at(arrived,290,83)
        assert c[0]>190 and c[1]>126 and c[2]<190 and c[0]>c[2]+55, f"{name}: context menu missing {c}"
        if mobile:
            browser_finger(236,344,80)
            print(name,"changing IDs, cancellation and entry PASS",flush=True)
        else:
            tap(344,80)
        visited=shot("visit")
        assert color_at(visited,290,83)!=c, f"{name}: visit did not open dialogue"
        tap(300,320)
        tap(611,25)
        menu=shot("system")
        c=color_at(menu,188,216)
        assert c[0]>180 and c[0]>c[2]+50, f"{name}: cannot open save menu"
        tap(316,315)
        settings=shot("settings")
        speed=color_at(settings,321,106)
        assert speed[0]>170 and speed[0]>speed[2]+50, f"{name}: no speed setting"
        tap(396,113)
        tap(396,165)
        tap(396,216)
        def view_code():
            return page.evaluate("() => localStorage.getItem('aos.map1.view.v1')")
        changed=shot("new-settings")
        assert view_code()=="210", (name, "settings not applied", view_code())
        tap(409,292)
        tap(240,205)
        shot("saved")
        # Reload the document so a memory-only save cannot pass this test.
        page.wait_for_timeout(2800)
        metrics=page.evaluate("() => intervals.slice().sort((a,b)=>a-b)")
        if metrics: print(name,"CI virtual display rAF ms, median and p95",round(metrics[len(metrics)//2],1),round(metrics[int(len(metrics)*.95)],1),flush=True)
        page.reload(wait_until="load",timeout=120000)
        page.locator("#status").wait_for(state="detached",timeout=120000)
        page.wait_for_timeout(5500)
        for _ in range(3): tap(300,320)
        tap(611,25)
        second_menu=shot("restore-menu")
        assert color_at(second_menu,188,216)==c, f"{name}: save menu did not reopen"
        tap(396,205)
        page.wait_for_timeout(650)
        loaded=shot("loaded")
        assert color_at(loaded,188,216)!=c, f"{name}: restore did not dismiss menu"
        tap(611,25)
        tap(235,257)
        roster=shot("roster")
        gold=color_at(roster,248,303)
        assert gold[0]>165 and gold[0]>gold[2]+45, f"{name}: recruit button missing {gold}"
        tap(180,301)
        shot("hammer")
        tap(316,302)
        party=shot("joined")
        assert color_at(party,248,303)!=gold, f"{name}: recruitment did not commit"
        # Zoom and pace survived the page reload. Cycle back to the default
        # framing before checking combat with fixed map coordinates.
        tap(611,25)
        tap(316,315)
        restored=shot("settings-restored")
        assert view_code()=="210", (name, "settings lost on reload", view_code())
        # Verify each rendered control, including effects and zoom, both
        # after reopening with saved values and after cycling to defaults.
        controls=[tuple(round(v) for v in (*xy(315,y),*xy(495,y+28))) for y in (98,150,202)]
        for box in controls:
            assert different_text(settings,restored,box), (name, "unchanged setting",box)
            assert same_pixels(changed,restored,box), (name, "lost setting",box)
        for _ in range(2): tap(396,113)
        tap(396,165)
        for _ in range(2): tap(396,216)
        defaults=shot("settings-defaults")
        assert view_code()=="101", (name, "defaults not applied", view_code())
        for box in controls:
            assert same_pixels(defaults,settings,box), (name, "defaults did not return",box)
        tap(409,292)
        tap(389,255)
        # Play a first-turn skill using only browser input on a fresh map.
        page.reload(wait_until="load",timeout=120000)
        page.locator("#status").wait_for(state="detached",timeout=120000)
        page.wait_for_timeout(5500)
        for _ in range(3): tap(300,320)
        assert view_code()=="101", (name, "lost zoom on quick reload", view_code())
        tap(299,153)
        scout=shot("scout")
        red=color_at(scout,298,203)
        plain=color_at(before,298,203)
        assert red[1]+10 < plain[1], f"{name}: danger range missing {red}, {plain}"
        tap(570,325)
        tap(169,179)
        tap(273,153)
        page.wait_for_timeout(1350)
        shot("orders")
        tap(379,147)
        weapons=shot("weapons")
        pick=color_at(weapons,455,123)
        assert pick[0]>180 and pick[0]>pick[2]+55,(name,"weapon list",pick)
        tap(485,196)
        tap(299,153)
        silver=shot("silver")
        tap(155,237)
        forecast=shot("forecast")
        hpblock=tuple(round(v) for v in (*xy(333,101),*xy(549,144)))
        assert different_text(silver,forecast,hpblock), "target HP projection did not change"
        attack=color_at(forecast,429,286)
        assert attack[0]>170 and attack[0]>attack[2]+50, f"{name}: no attack confirmation {attack}"
        tap(487,291)
        duel=shot("duel")
        hp_left=color_at(duel,101,46)
        hp_right=color_at(duel,454,46)
        assert hp_left[1]>hp_left[0]+60 and hp_right[0]>hp_right[1]+45, (name,hp_left,hp_right)
        tap(562,324)
        page.wait_for_timeout(1300)
        tap(611,25)
        returned=shot("after-duel")
        c=color_at(returned,188,216)
        assert c[0]>180 and c[0]>c[2]+50, f"{name}: input locked after combat"
        print(name,"threat, skill forecast, battle HP, skip and control PASS",flush=True)
        if mobile and not prefix:
            from web_seal import play_seal
            play_seal(page,url,tap,shot,same_pixels,xy)
        assert not errors, errors
        print(name,"PASS",flush=True)
        ctx.close()


server = subprocess.Popen([sys.executable,"-m","http.server","8765","--bind","127.0.0.1","--directory",str(web)])
try:
    with sync_playwright() as p:
        browser=p.chromium.launch(executable_path=chrome,headless=True,args=["--no-sandbox","--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader"])
        play(browser, "http://127.0.0.1:8765/index.html")
        if os.environ.get("GITHUB_REPOSITORY") == "dungvo/dungvo.github.io":
            from verify_receipt import PREVIEW, new_receipt, verify_public_build, verify_source
            data = new_receipt()
            if data:
                try:
                    play(browser, PREVIEW+"?v="+data["result"][:8], "pages-")
                    verify_public_build(data)
                finally:
                    verify_source(data)
        if os.environ.get("AOS_COMPARE")=="1" or (
            os.environ.get("GITHUB_REF")=="refs/heads/work/aos-sprint/map01-return-2612"
            and subprocess.run(["git","diff","--quiet","HEAD^","HEAD","--","apps/games/astral-oath-saga/godot/tests/desktop_compare.py"]).returncode==1
        ):
            from desktop_compare import compare
            compare(browser,web,out)
        browser.close()
finally:
    server.terminate()
