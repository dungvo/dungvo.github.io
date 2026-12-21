const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const path = require("node:path");
const root = __dirname;
const sandbox = {window:{}};
vm.runInNewContext(fs.readFileSync(path.join(root,"lessons.js"),"utf8"), sandbox);
vm.runInNewContext(fs.readFileSync(path.join(root,"scenes.js"),"utf8"), sandbox);
vm.runInNewContext(fs.readFileSync(path.join(root,"daily-lessons.js"),"utf8"), sandbox);
const scenes = sandbox.window.STUDIO_SCENES;
const pictures = new Set();
function checkPicture(n){
 assert.ok(Number.isInteger(n) && n>0 && !pictures.has(n),"Missing or repeated picture "+n);
 pictures.add(n);
 const bytes = fs.readFileSync(path.join(root,"scenes",String(n).padStart(2,"0")+".webp"));
 assert.equal(bytes.toString("ascii",8,12),"WEBP");
}
checkPicture(36); // Library cover
const decks = sandbox.window.ENGLISH_KNOWLEDGE;
const types = new Set(["compare","flow","dialogue","build","timeline","recall"]);
const allowedViews = new Set(["express","lab","speaking","curriculum","listening"]);
const accents = new Set(["mint","gold","blue"]);
const fields = ["id","category","level","title","vi","goal","benefit","practice","practiceLabel","accent"];
const slideFields = ["title","sub","takeaway","en","vi","audio","prompt","answer"];
assert.ok(Array.isArray(decks) && decks.length>=7);
assert.equal(new Set(decks.map(d=>d.id)).size,decks.length);
let count=0; const mnemonicIds=new Set();
for(const deck of decks){
 for(const field of fields) assert.equal(typeof deck[field],"string",deck.id+" "+field);
 assert.match(deck.id,/^[a-z0-9]+(?:-[a-z0-9]+)*$/);
 assert.ok(accents.has(deck.accent));assert.ok(allowedViews.has(deck.practice));
 assert.ok(deck.slides.length>=5);assert.equal(deck.slides.at(-1).type,"recall");
 assert.equal(scenes[deck.id].length,deck.slides.length,deck.id+" scene count");
 for(const [n,alt,idea,sentence,cue,script,explanation,visual] of scenes[deck.id]){
  if(typeof n==="number") checkPicture(n);
  else {assert.match(n,/^cue:daily-[a-z0-9-]+:\d+$/);assert.ok(!mnemonicIds.has(n));mnemonicIds.add(n);assert.ok(typeof visual==="string"&&visual.trim());}
  for(const field of [alt,idea,sentence,cue,script,explanation]) assert.ok(typeof field==="string"&&field.trim(),deck.id+" incomplete scene "+n);
  assert.ok(!sentence.replace(/[*][*]([^*]+)[*][*]|[*]([^*]+)[*]/g,"").includes("*"),"Unmatched emphasis in "+n);
 }
 for(const slide of deck.slides){
  assert.ok(types.has(slide.type),slide.title);
  for(const f of slideFields) assert.ok(typeof slide[f]==="string"&&slide[f].trim().length>0,deck.id+" "+f);
  assert.ok(slide.items.length>=2&&slide.items.length<=4,slide.title);
  for(const item of slide.items) assert.ok(item.length===3&&item.every(s=>typeof s==="string"&&s.trim()),slide.title);
  count++;
 }
}
const html=fs.readFileSync(path.join(root,"index.html"),"utf8");
const js=fs.readFileSync(path.join(root,"studio.js"),"utf8");
const ids=[...html.matchAll(/\bid="([^"]+)"/g)].map(m=>m[1]);
assert.equal(new Set(ids).size,ids.length,"duplicate HTML IDs");
for(const match of js.matchAll(/\$\("([^"]+)"\)/g)) assert.ok(ids.includes(match[1]),"Missing DOM element: "+match[1]);
for(const name of ["lessons.js","scenes.js","daily-lessons.js","studio.js","studio.css"]) assert.ok(html.includes(name));
assert.match(js,/chunkLabKnowledgeTeachbackV1/);
const app=fs.readFileSync(path.join(root,"..","index.html"),"utf8");
for(const deck of decks) assert.ok(app.includes('id="'+deck.practice+'View"'),"Existing practice link invalid: "+deck.practice);
console.log("PASS: "+decks.length+" unique decks, "+count+" slides ("+mnemonicIds.size+" visual cues), valid view targets and DOM IDs.");
