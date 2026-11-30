const SLOT = '/userfs/godot/app_userdata/Light Quest- Eclipse/eclipse_chapters_v2.json';

async function seedSave(page,base,save) {
    const fixture = new URL('garden-fixture.html', base).href;
    await page.route(fixture, route => route.fulfill({contentType: 'text/html', body: '<html></html>'}));
    await page.goto(fixture);
    await page.evaluate(async ({slot, save}) => {
        const db = await new Promise((resolve, reject) => {
            const request = indexedDB.open('/userfs', 21);
            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
        const tx = db.transaction('FILE_DATA', 'readwrite');
        let dir = '/userfs';
        for (const part of slot.split('/').slice(2,-1)) {
            dir += '/' + part;
            tx.objectStore('FILE_DATA').put({timestamp:new Date(),mode:0o40777},dir);
        }
        tx.objectStore('FILE_DATA').put({timestamp: new Date(), mode: 0o100666,
            contents: new TextEncoder().encode(JSON.stringify(save))}, slot);
        await new Promise((resolve, reject) => {
            tx.oncomplete = resolve;
            tx.onerror = () => reject(tx.error);
        });
        db.close();
    }, {slot: SLOT, save});
}

async function waitForSave(page, matches, label) {
    const deadline = Date.now()+15000;
    do {
        const save = await page.evaluate(async slot => {
            const db = await new Promise(resolve => {
                const request = indexedDB.open('/userfs');
                request.onsuccess = () => resolve(request.result);
            });
            const record = await new Promise(resolve => {
                const request = db.transaction('FILE_DATA').objectStore('FILE_DATA').get(slot);
                request.onsuccess = () => resolve(request.result);
            });
            db.close();
            return record ? JSON.parse(new TextDecoder().decode(record.contents)) : null;
        }, SLOT);
        if (save && matches(save)) return;
        await page.waitForTimeout(180);
    } while (Date.now()<deadline);
    throw new Error('Timed out waiting for saved ' + label);
}
module.exports = {seedSave, waitForSave};
