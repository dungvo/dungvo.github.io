// Each caller supplies its own fresh browser context. Stage an old campaign slot;
// all movement and grappling after loading it use the game's ordinary controls.
const path = require('node:path');
const {seedSave,waitForSave} = require('./web_save.cjs');
async function gardenWeb({page, base, mobile, tap, at, evidence}) {
    await seedSave(page,base,{version:2,story_room:4,story_hero:mobile?'Kha':'An',journey_next:4});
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
    const waitForProgress = (key,value) => waitForSave(page, s => key === 'atlas' ? s.atlas?.includes(value) : s.sky?.[1]?.[key] === value,key);
    await page.waitForTimeout(500);
    await walk(760);
    for (const count of [1, 2]) {
        if (mobile) await tap(410, 498);
        else await page.keyboard.press('3');
        await waitForProgress('grove_rings', count);
        await page.waitForTimeout(1500);
    }
    // Software-rendered touch runs can advance fewer physics frames per wall-clock second.
    // Keep ordinary movement active until the actual persisted room is observed.
    await walk(3600);
    if (mobile) {
        let reached = false;
        for (let attempt = 0; attempt < 3 && !reached; attempt++) {
            try {
                await waitForProgress('atlas', '4/6/0');
                reached = true;
            } catch (error) {
                if (error.message !== 'Timed out waiting for saved atlas' || attempt === 2) throw error;
                await walk(1800);
            }
        }
    } else {
        await waitForProgress('atlas', '4/6/0');
    }
    if (dev) await dev.detach();
    await page.screenshot({path: path.join(evidence, 'v25-nursery-' + (mobile ? 'touch' : 'desktop') + '.png')});
    console.log('ECLIPSE GARDEN WEB PASS', mobile ? 'touch' : 'keyboard');
}
module.exports = gardenWeb;
