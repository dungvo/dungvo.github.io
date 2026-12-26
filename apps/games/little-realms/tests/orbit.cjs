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
for(let r=0;r<=4;r++){
 for(const [name,dx,dz] of headings){
  const limit=r===0&&dz?127:96;
  place(r,{x:dx*(limit-4),z:dz*(limit-4),yaw:atan2(dx,-dz)});
  keys.w=true;advance(14);keys.w=false;
  assert(p.x*dx+p.z*dz>limit+40,[r,name,p.x,p.z].join());
  assert(Number.isFinite(p.y));assert(abs(p.y-soil(p.x,p.z))<1);
  place(r,{x:dx*(HALF-2),z:dz*(HALF-2),yaw:atan2(dx,-dz)});
  keys.w=true;advance(1);keys.w=false;
  assert(p.x*dx+p.z*dz< -HALF+10);
  assert(abs(soil(p.x,p.z)-soil(p.x+dx*LAP,p.z+dz*LAP))<1e-6)
 }
 place(r,{x:116,z:31});render();hud();map(true);
 assert(land.tiles.size<=(r===4?49:25));
 console.log('Edges',r);
}
for(let d=0;d<4;d++){
 place(d,{x:11,z:2});
 dialog('map');tap('Vòng quanh thế giới');tap('Khởi hành · '+headings[d][0]);
 const start=remember();advance(1);hud();assert(cruising);assert(distance(start)>7.9);
 saveNow();boot();assert(!cruising);dialog('orbit');tap('Tiếp tục ·');
 assert(cruising);for(let step=0;step<2701&&cruising;step++){
  for(let j=0;j<10;j++)update(.1);
  if(step%675===0){hud();map(true);render()}
 }
 assert(!cruising);assert.equal(story.orbit.done,LAP);
 assert(distance(start)<.001);assert.equal(story.laps,d+1);
 dialog('orbit');tap('Về nơi trước');assert.equal(p.x,11);assert.equal(p.z,2);
 console.log('Loop',d,story.laps)
}
place(1,{x:0,z:270,yaw:TAU/4});keys.w=true;
for(let j=0;j<54000;j++)update(.4/4.67);
keys.w=false;assert(distance({x:0,z:270})<.001);console.log("Manual full lap OK");
place(4,{x:HALF-150,z:29});walkToPoint(nextStop(1));advance(48);
assert(p.x< -HALF+300&&pilot);
console.log('PASS edges, seam, four full laps, camps, map, return, route across seam')
`))
