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
for(let i=0;i<4;i++){
 $('lens').onclick();tap(shots3D[i][0]);assert.equal(story.view,i);
 easingView=null;advance(1);render();
 const foot=project(p.x,p.y,p.z),head=project(p.x,p.y+1.9,p.z);
 assert(foot&&head&&head[1]>0&&foot[1]<H&&foot[1]>head[1]);
 console.log(shots3D[i][0],Math.round(foot[1]-head[1]),'px')
}
$('lens').onclick();tap('Tiêu chuẩn');assert(!story.raised);
boot();assert.equal(story.view,3);assert.equal(cam.zoom,17);assert(!story.raised);
$('lens').onclick();tap('Nâng cao');assert(story.raised);
keys.w=true;advance(1);render();assert(stride>.9&&joints.size===10);
for(const m of joints.values())assert(m.every(Number.isFinite));
console.log('PASS framing, camera menu, save and joint transforms')
`))
