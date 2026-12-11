const assert = require('node:assert/strict');
const path = require('node:path');
const {seedSave, waitForSave} = require('./web_save.cjs');

module.exports = async function mudBellsWeb({page, base, mobile, at, tap, evidence}) {
    const who = mobile ? 'Kha' : 'An';
    await seedSave(page, base, {version:2, story_room:0, story_hero:who});
    await page.goto(base);
    await page.locator('#status').waitFor({state:'detached', timeout:60000});
    const [reader] = await Promise.all([
        page.context().waitForEvent('page', {timeout:10000}),
        tap(458,495)
    ]);
    await reader.getByRole('heading', {name:'Dây báo ghe'}).waitFor();
    const details = reader.locator('details');
    assert.equal(await details.getAttribute('open'), null);
    await reader.locator('summary').click();
    await reader.getByRole('heading', {name:'Người chờ bằng tay'}).waitFor();
    assert(await reader.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
    await reader.close();
    await page.bringToFront();
    await Promise.all([
        page.waitForEvent('console', {predicate:m => m.text().includes('ECLIPSE CHAPTER: 0 '+who)}),
        tap(170,254)
    ]);
    if (mobile) {
        const dev = await page.context().newCDPSession(page);
        await dev.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[at(1,105,451)]});
        await dev.send('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:[at(1,54,451)]});
        await page.waitForTimeout(1100);
        await dev.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
        await dev.detach();
        await tap(898,299);
    } else {
        await page.keyboard.down('ArrowLeft');
        await page.waitForTimeout(1100);
        await page.keyboard.up('ArrowLeft');
        await page.keyboard.press('e');
    }
    await waitForSave(page, s => s.atlas?.includes('0/6/0'), 'visit to the mud bells');
    await page.waitForTimeout(2000);
    await page.locator('#canvas').screenshot({path:path.join(evidence, 'mud-bells-'+(mobile?'touch':'desktop')+'.png')});
    console.log('ECLIPSE MUD BELLS WEB PASS', who, mobile?'touch':'keyboard');
};
