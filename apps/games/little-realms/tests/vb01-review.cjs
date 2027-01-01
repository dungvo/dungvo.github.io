const check=require('../specs/review.cjs');
const assert=require('node:assert/strict');
const doc=require('node:fs').readFileSync(__dirname+'/../handoffs/VB01.md','utf8');
const missing=text=>check('VB01',text).filter(e=>e.startsWith('Thiếu'));
assert.deepEqual(missing(doc),[]);
assert.equal(missing(doc.replaceAll('Actual Gameplay','Concept Art')).length,1);
assert.equal(missing(doc.replaceAll('vb01/','reference/')).length,1);
assert.equal(missing(doc.replaceAll('Actual Gameplay','Reference').replaceAll('vb01/','other/')).length,2);
console.log('PASS VB01 evidence guard');
