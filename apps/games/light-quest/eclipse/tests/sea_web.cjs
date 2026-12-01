const {seedSave,waitForSave} = require('./web_save.cjs');
module.exports = async function seaWeb({page,base,mobile,tap,at}) {
    const who = mobile ? 'Kha' : 'An';
    const village = 'ECLIPSE CHAPTER: 0 ' + who;
    const shore = 'ECLIPSE SKY: 3 ' + who;
    const interact = () => mobile ? tap(898,299) : page.keyboard.press('e');
    const transition = (line,act) => Promise.all([page.waitForEvent('console',{predicate:m=>m.text().includes(line),timeout:15000}),act()]);
    async function resume(line) {
        await page.goto(base);
        await page.locator('#status').waitFor({state:'detached',timeout:60000});
        await transition(line,()=>tap(170,254));
        await page.waitForTimeout(300);
    }
    const persisted = room => waitForSave(page, s => s.story_room === room && s.story_hero === who
        && s.timeline?.metal === 8 && s.timeline?.lit && s.sea?.coast?.era === 1 && s.sea.coast.lit === false,'chapter '+room);
    await seedSave(page,base,{version:2,story_room:0,story_hero:who,sky:[{},{},{},{homecoming:true}],timeline:{lit:true,era:2,metal:8}});
    await resume(village);
    await transition(shore,interact);
    await persisted(7);
    await resume(shore);
    if (mobile) {
        const dev = await page.context().newCDPSession(page);
        await dev.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[at(1,105,451)]});
        await dev.send('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:[at(1,54,451)]});
        await page.waitForTimeout(550);
        await dev.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
    } else {
        await page.keyboard.down('ArrowLeft');
        await page.waitForTimeout(550);
        await page.keyboard.up('ArrowLeft');
    }
    await transition(village,interact);
    await persisted(0);
    await seedSave(page,base,{version:2,story_room:7,story_hero:who,sky:[{},{},{},{homecoming:true}],
        timeline:{era:1,metal:7},sea:{signal:true,in_port:true,braked:true,rescued:true,chain_cut:true,coast:{era:2,lit:true,defeated:[false,false,true]}}});
    await resume(shore);
    await waitForSave(page,s=>s.sea?.in_port && s.atlas?.includes('8/0/0'),'port on an older voyage');
    if (mobile) await tap(870,44);
    else await page.keyboard.press('m');
    await page.waitForTimeout(250);
    await tap(888,42);
    await page.waitForTimeout(250);
    async function swapToLinh() {
        if (mobile) {
            await tap(78,106);
            await page.waitForTimeout(150);
            await tap(705,42);
            await page.waitForTimeout(150);
            await tap(760,433);
        } else await page.keyboard.press('t');
    }
    await swapToLinh();
    await waitForSave(page,s=>s.story_hero==='Linh','crew selection');
    if (mobile) await tap(805,449);
    else await page.keyboard.press('j');
    await waitForSave(page,s=>s.sea?.practice_bell,'arrow hits the bell');
    if (mobile) await tap(898,471);
    else await page.keyboard.press('l');
    await page.waitForTimeout(1800);
    await interact();
    await waitForSave(page,s=>s.sea?.quiver,'hook reaches the quiver');
    await interact();
    await page.waitForTimeout(220);
    await tap(78,106);
    await page.waitForTimeout(200);
    await tap(461,399);
    await page.waitForTimeout(200);
    await tap(123,188);
    await waitForSave(page,s=>s.family?.Linh===0,'equip Linh’s family bow');
    if (mobile) await transition('ECLIPSE FAMILY ART: Linh / Tên Hải Âu',()=>tap(865,342));
    else {
        await tap(865,42);
        await page.waitForTimeout(300);
        await transition('ECLIPSE FAMILY ART: Linh / Tên Hải Âu',()=>page.keyboard.press('z'));
    }
    await resume('ECLIPSE SKY: 3 Linh');
    await interact();
    await waitForSave(page,s=>s.sea?.in_port===false && s.sea.chain_cut && s.timeline.metal===7,'return rope');
    await seedSave(page,base,{version:2,story_room:7,story_hero:who,sky:[{},{},{},{homecoming:true}],
        timeline:{era:1,metal:7},sea:{signal:true,in_port:true,braked:true,rescued:true,chain_cut:true,warden:true,
            ledger:true,mirror:true,drum:true,wick:true,coast:{era:2,lit:true,defeated:[false,false,true]}}});
    await resume(shore);
    await waitForSave(page,s=>s.sea?.wick && s.atlas?.includes('9/3/0') && s.timeline.metal===7,'wake at wick station');
    console.log('ECLIPSE PORT WEB PASS',mobile?'touch':'keyboard');
    console.log('ECLIPSE SEA WEB PASS', mobile?'touch':'keyboard');
};
