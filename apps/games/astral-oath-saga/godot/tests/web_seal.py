"""Exercise real touch controls and IndexedDB reload in the smoke test's disposable context."""
from pathlib import Path
import subprocess
import tempfile

# Use the exact save path already created by the normal save/reload test.
# The seed only sets up the board. No fixture code ships in the export.
SLOT = """input => new Promise((resolve,reject)=>{
    const req=indexedDB.open('/userfs');
    req.onerror=()=>reject(req.error);
    req.onsuccess=()=>{
        const db=req.result;
        const tx=db.transaction('FILE_DATA', input?'readwrite':'readonly');
        const store=tx.objectStore('FILE_DATA');
        let result=null;
        const cursor=store.openCursor();
        cursor.onsuccess=()=>{
            const row=cursor.result;
            if(!row)return;
            if(!String(row.key).endsWith('/aos-coastal-v1.save')){ row.continue();return; }
            const entry=row.value;
            if(input){
                entry.contents=new Uint8Array(input);
                entry.timestamp=new Date();
                row.update(entry);
                result=true;
            } else result=Array.from(entry.contents);
        };
        tx.oncomplete=()=>{ db.close(); if(result)resolve(result);else reject(Error('Missing manual save')); };
        tx.onabort=()=>reject(tx.error);
    };
})"""


def play_seal(page, url, tap, shot, same_pixels, xy):
    project=Path(__file__).resolve().parents[1]
    def native(action,path):
        subprocess.run(['godot','--headless','--path',str(project),'--script',
                        'res://tests/harbor_fixture.gd','--',action,str(path)],check=True,timeout=30)
    def load():
        page.goto(url,wait_until="load",timeout=120000)
        page.locator("#status").wait_for(state="detached",timeout=120000)
        page.wait_for_timeout(5500)
        for _ in range(3):
            tap(300,320)
        tap(611,25)
        tap(396,205)
        page.wait_for_timeout(950)

    with tempfile.TemporaryDirectory() as tmp:
        slot=Path(tmp)/'fixture.save'
        native('prepare',slot)
        # Close the game first so its own sync cannot overwrite the test seed.
        page.goto(url.rsplit('/',1)[0]+'/index.png')
        page.evaluate(SLOT,list(slot.read_bytes()))
        load()
        tap(247,168)
        tap(247,168)
        first=shot("orders-seven")
        tap(340,77)
        shot("late-ilyra")
        tap(300,320)
        tap(300,320)
        tap(611,25)
        tap(396,205)
        page.wait_for_timeout(950)
        tap(247,168)
        tap(247,168)
        tap(340,258)
        second=shot("orders-more")
        panel=tuple(round(v) for v in (*xy(278,62),*xy(432,221)))
        assert not same_pixels(first,second,panel), "second page missing"
        tap(340,122)
        tap(310,311)
        shot("seal-confirm")
        tap(421,290)
        page.wait_for_timeout(4200)
        shot("seal-result")
        tap(140,302)
        tap(611,25)
        tap(232,205)
        page.wait_for_timeout(3300)
        tap(33,324)
        before=shot("job-before")
        saved=page.evaluate(SLOT,None)
        slot.write_bytes(bytes(saved))
        native('verify',slot)
        page.reload(wait_until='load',timeout=120000)
        page.locator("#status").wait_for(state="detached",timeout=120000)
        page.wait_for_timeout(5500)
        for _ in range(3):
            tap(300,320)
        tap(611,25)
        tap(396,205)
        page.wait_for_timeout(950)
        tap(33,324)
        after=shot("job-after")
        # The saved portrait are drawn on an opaque panel.
        card=tuple(round(v) for v in (*xy(54,98),*xy(172,216)))
        assert same_pixels(before,after,card), "promotion card changed after reload"
        print("touch seven orders, promotion and persistent class PASS",flush=True)
