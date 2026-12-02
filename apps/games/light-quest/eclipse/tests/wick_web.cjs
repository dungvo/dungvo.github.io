const {seedSave,waitForSave} = require('./web_save.cjs');

module.exports = async function testWicks({page,base,mobile,tap}) {
    await seedSave(page,base,{version:2,story_room:0,story_hero:'An',wicks:{wicks:7}});
    await page.goto(base);
    await page.locator('#status').waitFor({state:'detached',timeout:60000});
    async function action(line,press) {
        await Promise.all([page.waitForEvent('console',{predicate:m=>m.text().includes(line),timeout:12000}),press()]);
    }
    await action('ECLIPSE CHAPTER: 0 An',()=>tap(171,254));
    await page.waitForTimeout(450);
    if (mobile) await tap(79,156);
    else await page.keyboard.press('c');
    await page.waitForTimeout(220);
    await tap(170,245);
    await page.waitForTimeout(180);
    await tap(170,338);
    await page.waitForTimeout(180);
    await action('ECLIPSE WICK WOVEN 0',()=>tap(670,463));
    await waitForSave(page,s=>s.wicks?.learned===1 && s.wicks.equipped===0,'woven sword');
    const measure=page.waitForEvent('console',{predicate:m=>m.text().includes('ECLIPSE WICK RENDER'),timeout:12000});
    const [,frame]=await Promise.all([action('ECLIPSE WICK CAST 0',()=>mobile ? tap(102,210) : page.keyboard.press('g')),measure]);
    console.log(frame.text(),mobile?'touch':'keyboard');
    console.log('ECLIPSE WICKS WEB PASS',mobile?'touch':'keyboard');
};
