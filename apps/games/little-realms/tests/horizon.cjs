const noop=()=>{},ctxMock=new Proxy({createRadialGradient:()=>ctxMock,createImageData:(a,b)=>({data:new Uint8ClampedArray(a*b*4)})},{get:(o,k)=>o[k]||noop})
let el=()=>new Proxy({querySelector:()=>({}),append(b){this.items.push(b)},items:[],replaceChildren(){this.items=[]},style:{},classList:ctxMock,getContext:k=>k==='2d'?ctxMock:null},{get:(o,k)=>k in o?o[k]:noop})
let els={}
Object.assign(global,{window:global,innerWidth:812,innerHeight:375,devicePixelRatio:1,document:{getElementById:k=>els[k]??=el(),createElement:el,addEventListener:noop,body:el(),documentElement:el()},matchMedia:()=>({matches:false}),addEventListener:noop,requestAnimationFrame:noop,localStorage:{getItem:()=>global.saved||null,setItem:(k,v)=>global.saved=v}})
let src=require('fs').readFileSync(require('node:path').join(__dirname,'..','index.html'),'utf8').split('<script>')[1].split('</script>')[0]
const assert=require('node:assert/strict');
assert(src.includes('boot();'));
eval(src.replace('boot();',`boot();
function advance(n){
 for(let i=0;i<n*30&&!paused;i++){
  tickTime(1/30);clock+=1/30;advanceLens(1/30);update(1/30)
 }
}
function tap(label){
 const b=els.extras.items.find(i=>i.textContent.includes(label));assert(b,label);b.onclick()
}
exploreField();
function fill(){
 for(let i=0;i<25;i++)streamMeadow();
 assert.equal(land.tiles.size,49);
 assert(chunks.length<=land.fixed+147)
}
fill();render();
const mesh=land.tiles.get('0,3').parts;
for(let i=0;i<4;i++){
 place(4,vistaStart);dialog('travel');tap(headings[i][0]+' ·');
 const start=story.visits;
 for(let j=0;j<230&&story.visits<start+5;j++){
  advance(1);streamMeadow();
  if(!pilot)break;
 }
 console.log(headings[i][0],Math.round(p.x),Math.round(p.z),story.visits-start,!!pilot);
 assert(story.visits>=start+5&&pilot);
 fill();assert(!land.tiles.has('0,3'));
 dialog('travel');tap('Cắm trại');
 assert(!pilot);
}
const camp=remember();
assert.equal(story.camps.length,3);
boot();assert.equal(realm,4);assert(distance(camp)<.01);
dialog('travel');tap('Đồi ngắm cảnh');fill();
assert.deepEqual(land.tiles.get('0,3').parts,mesh);
dialog('travel');tap('Trại 1');assert(distance(camp)<.01);render();
const before=cam.zoom;viewMode();assert.notEqual(cam.zoom,before);render();
console.log('PASS • continuous travel, cache, return, three camps and zoom')
`))
