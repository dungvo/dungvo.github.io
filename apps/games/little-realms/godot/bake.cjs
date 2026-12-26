const noop=()=>{},ctxMock=new Proxy({createRadialGradient:()=>ctxMock,createImageData:(a,b)=>({data:new Uint8ClampedArray(a*b*4)})},{get:(o,k)=>o[k]||noop})
let el=()=>new Proxy({querySelector:()=>({}),append(b){this.items.push(b)},items:[],replaceChildren(){this.items=[]},style:{},classList:ctxMock,getContext:k=>k==='2d'?ctxMock:null},{get:(o,k)=>k in o?o[k]:noop})
let els={}
Object.assign(global,{window:global,innerWidth:812,innerHeight:375,devicePixelRatio:1,document:{getElementById:k=>els[k]??=el(),createElement:el,addEventListener:noop,body:el(),documentElement:el()},matchMedia:()=>({matches:false}),addEventListener:noop,requestAnimationFrame:noop,localStorage:{getItem:()=>global.saved||null,setItem:(k,v)=>global.saved=v}})
let src=require('fs').readFileSync(require('node:path').join(__dirname,'..','index.html'),'utf8').split('<script>')[1].split('</script>')[0]
const assert=require('node:assert/strict');
assert(src.includes('boot();'));
// Build-time only. The Godot application loads a native MeshLibrary.
eval(src.replace('boot();',`
const catalog={...scout,canopy,highFlower,grassFan,worker,meadowBloom,antHut,trailCamp,gem,insect,skyline};
if(process.argv.includes('--trails')){
 newWorld(4);
 for(const name of Object.keys(catalog))delete catalog[name];
 stops.forEach((s,i)=>{
  const row=chunks.find(c=>c[1]===s.x&&c[2]===s.z&&c[3]===55);
  if(!row)throw Error(s.name);
  catalog['stop'+i]=row[0];
 });
}
const arrays=[];
function put(n){const b=Buffer.alloc(4);b.writeUInt32LE(n);arrays.push(b)}
put(Object.keys(catalog).length);
for(const [name,m] of Object.entries(catalog)){
 put(name.length);arrays.push(Buffer.from(name));put(m.length/12);put(m.idx.length);
 arrays.push(Buffer.from(m.buffer,m.byteOffset,m.byteLength),Buffer.from(Uint32Array.from(m.idx).buffer))
}
require('node:fs').writeFileSync(require('node:path').join(__dirname,'source.bin'),Buffer.concat(arrays));return;
`))
