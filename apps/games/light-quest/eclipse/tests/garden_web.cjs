// Each caller supplies its own fresh browser context. Stage an old campaign slot;
// all movement and grappling after loading it use the game's ordinary controls.
const path = require('node:path');
const SLOT = '/userfs/godot/app_userdata/Light Quest- Eclipse/eclipse_chapters_v2.json';

async function gardenWeb({page, base, mobile, tap, at, evidence}) {
    const fixture = new URL('garden-fixture.html', base).href;
    await page.route(fixture, route => route.fulfill({contentType: 'text/html', body: '<html></html>'}));
    await page.goto(fixture);
    await page.evaluate(async ({slot, hero}) => {
        const db = await new Promise((resolve, reject) => {
            const request = indexedDB.open('/userfs', 21);
            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
        const tx = db.transaction('FILE_DATA', 'readwrite');
        const save = {version: 2, story_room: 4, story_hero: hero, journey_next: 4};
        tx.objectStore('FILE_DATA').put({timestamp: new Date(), mode: 0o100666,
            contents: new TextEncoder().encode(JSON.stringify(save))}, slot);
        await new Promise((resolve, reject) => {
            tx.oncomplete = resolve;
            tx.onerror = () => reject(tx.error);
        });
        db.close();
    }, {slot: SLOT, hero: mobile ? 'Kha' : 'An'});
    await page.goto(base);
    await page.locator('#status').waitFor({state: 'detached', timeout: 60000});
    const started = page.waitForEvent('console', {predicate: m => m.text().includes('ECLIPSE SKY: 1')});
    await tap(170, 254);
    await started;
    const dev = mobile ? await page.context().newCDPSession(page) : null;
    async function walk(milliseconds) {
        if (mobile) {
            await dev.send('Input.dispatchTouchEvent', {type: 'touchStart', touchPoints: [at(1, 105, 451)]});
            await dev.send('Input.dispatchTouchEvent', {type: 'touchMove', touchPoints: [at(1, 157, 451)]});
        } else {
            await page.keyboard.down('ArrowRight');
        }
        await page.waitForTimeout(milliseconds);
        if (mobile) await dev.send('Input.dispatchTouchEvent', {type: 'touchEnd', touchPoints: []});
        else await page.keyboard.up('ArrowRight');
    }
    async function waitForProgress(key, value) {
        await page.waitForFunction(async ({slot, key, value}) => {
            const db = await new Promise(resolve => {
                const request = indexedDB.open('/userfs');
                request.onsuccess = () => resolve(request.result);
            });
            const record = await new Promise(resolve => {
                const request = db.transaction('FILE_DATA').objectStore('FILE_DATA').get(slot);
                request.onsuccess = () => resolve(request.result);
            });
            db.close();
            if (!record) return false;
            const save = JSON.parse(new TextDecoder().decode(record.contents));
            return key === 'atlas' ? save.atlas?.includes(value) : save.sky?.[1]?.[key] === value;
        }, {slot: SLOT, key, value}, {polling: 180, timeout: 15000});
    }
    await page.waitForTimeout(500);
    await walk(760);
    for (const count of [1, 2]) {
        if (mobile) await tap(410, 498);
        else await page.keyboard.press('3');
        await waitForProgress('grove_rings', count);
        await page.waitForTimeout(1500);
    }
    await walk(3600);
    await waitForProgress('atlas', '4/6/0');
    await page.screenshot({path: path.join(evidence, 'v25-nursery-' + (mobile ? 'touch' : 'desktop') + '.png')});
    console.log('ECLIPSE GARDEN WEB PASS', mobile ? 'touch' : 'keyboard');
}
module.exports = gardenWeb;
