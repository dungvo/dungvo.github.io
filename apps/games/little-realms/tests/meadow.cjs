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
tickTime(120);assert.equal(tinyHour(),18);assert(lightTarget()>0);tickTime(60);assert.equal(lightTarget(),1);story.elapsed=0;
tickTime(240);assert.equal(story.elapsed,5);timeHUD();
assert.equal(els.tinyTime.textContent,'Ngày 2 · 06:00');assert.equal(els.bigTime.textContent,'Sân 06:00:05');
dialog('map');tickTime(100);assert.equal(story.elapsed,5);
tap('Đến đại đồng cỏ');assert.equal(realm,4);
dialog('field');tap('Nghỉ đến 20 giờ');assert.equal(nightLevel,1);render();
dialog('field');tap('Nghỉ đến 7 giờ');assert.equal(nightLevel,0);assert(Math.abs(tinyHour()-7)<1e-7);
for(const a of stops){
 dialog('field');tap(a.name);
 for(let i=0;i<100&&destination;i++)advance(1);
 console.log(a.name,p.x.toFixed(1),p.z.toFixed(1),story.field);
 assert(found(a)&&distance(a)<3&&!destination);
 render();assert(new Set(pixels).size>100);
}
assert.equal(story.field,1023);fly();assert(flying);fly();
saveNow();const elapsed=story.elapsed;boot();assert.equal(story.elapsed,elapsed);assert.equal(story.field,1023);assert.equal(realm,4);
dialog('field');tap(stops[1].name);tap('Đi nhanh');assert(distance(stops[1])<.1);
story.lens=true;shift();advance(2);assert.equal(realm,1);shift();advance(2);assert.equal(realm,4);assert(distance(stops[1])<.1);
leaveField();assert.equal(realm,0);
story.lens=true;shift();advance(2);assert.equal(realm,1);
let t=story.elapsed;tickTime(1);assert.equal(story.elapsed,t+1);
document.hidden=true;tickTime(90);assert.equal(story.elapsed,t+1);document.hidden=false;
shift();advance(2);assert.equal(realm,0);console.log('PASS • time, field, save, return')
`))
