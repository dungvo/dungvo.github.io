const noop=()=>{},ctxMock=new Proxy({createRadialGradient:()=>ctxMock,createImageData:(a,b)=>({data:new Uint8ClampedArray(a*b*4)})},{get:(o,k)=>o[k]||noop})
let el=()=>new Proxy({querySelector:()=>({}),append(b){this.items.push(b)},items:[],replaceChildren(){this.items=[]},style:{},classList:ctxMock,getContext:k=>k==='2d'?ctxMock:null},{get:(o,k)=>k in o?o[k]:noop})
let els={}
Object.assign(global,{window:global,innerWidth:812,innerHeight:375,devicePixelRatio:1,document:{getElementById:k=>els[k]??=el(),createElement:el,addEventListener:noop,body:el(),documentElement:el()},matchMedia:()=>({matches:false}),addEventListener:noop,requestAnimationFrame:noop,localStorage:{getItem:()=>global.saved||null,setItem:(k,v)=>global.saved=v}})
let src=require('fs').readFileSync(require('node:path').join(__dirname,'..','index.html'),'utf8').split('<script>')[1].split('</script>')[0]
const assert=require('node:assert/strict');
assert(src.includes('boot();'));
eval(src.replace('boot();',`boot();
function runSeconds(n){
 for(let i=0;i<75*n&&!paused;i++){clock+=1/75;advanceLens(1/75);update(1/75)}
 hud()
}
for(let i=0;i<4;i++){assist();runSeconds(16)}
assert.equal(realm,2);
assert.equal(story.stamps,0);
const old=JSON.parse(global.saved);delete old.story.stamps;
global.saved=JSON.stringify(old);boot();assert(restored&&story.stamps===0&&realm===2);
assert.equal(land.logs.length,17);
for(const b of land.logs.slice(8)){
 for(let i=0;i<=100;i++){
  const x=b.x+i*b.u*b.l/100,z=b.z+i*b.v*b.l/100;
  assert(pave(x,z)>=.24&&!blocked(x,z),'Broken bridge')
 }
}
const choose=label=>{
 const btn=els.extras.items.find(b=>b.textContent.includes(label));
 assert(btn,label);btn.onclick()
};
function menu(){dialog('map');choose('Khám phá 6 đảo')}
menu();choose(islands[0].name);runSeconds(1);menu();choose('Theo nhiệm vụ');
assert(!destination);cancelPilot();
for(const a of islands){
 menu();choose(a.name);runSeconds(30);
 console.log(a.name,p.x.toFixed(1),p.z.toFixed(1),story.stamps);
 assert(stamped(a)&&distance(a)<2&&!destination)
 render();assert(new Set(pixels).size>100)
}
assert(lakeFlight());fly();assert(flying);fly();
boot();assert(story.stamps===63&&lakeFlight());
menu();choose(islands[0].name);choose('Đi nhanh');assert(distance(islands[0])<.1);
menu();choose('Về bến');assert(distance({x:0,z:15})<.1);
for(let i=0;i<4;i++){assist();runSeconds(16)}
assert(realm===3&&story.met&&!lakeFlight());console.log('PASS • Bến Tinh Vân')
`))
