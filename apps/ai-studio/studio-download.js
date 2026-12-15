/* Full Studio ZIP: pinned GitHub tree + local Three.js dependencies. */
(function(){'use strict';
const crcTable=Uint32Array.from({length:256},(_,i)=>{for(let j=0;j<8;j++)i=(i>>>1)^((i&1)?0xedb88320:0);return i>>>0});
function crc(bytes){let c=0xffffffff;for(let b of bytes)c=(c>>>8)^crcTable[(c^b)&255];return (c^0xffffffff)>>>0}
function makeZip(entries){const enc=new TextEncoder(),parts=[],central=[];let offset=0,centralLength=0;for(let [name,data] of entries){const n=enc.encode(name),c=crc(data),local=new Uint8Array(30+n.length),l=new DataView(local.buffer);l.setUint32(0,0x04034b50,true);l.setUint16(4,20,true);l.setUint16(6,0x0800,true);l.setUint16(12,0x21,true);l.setUint32(14,c,true);l.setUint32(18,data.length,true);l.setUint32(22,data.length,true);l.setUint16(26,n.length,true);local.set(n,30);parts.push(local,data);const head=new Uint8Array(46+n.length),v=new DataView(head.buffer);v.setUint32(0,0x02014b50,true);v.setUint16(4,20,true);v.setUint16(6,20,true);v.setUint16(8,0x0800,true);v.setUint16(14,0x21,true);v.setUint32(16,c,true);v.setUint32(20,data.length,true);v.setUint32(24,data.length,true);v.setUint16(28,n.length,true);v.setUint32(42,offset,true);head.set(n,46);central.push(head);centralLength+=head.length;offset+=local.length+data.length}
const end=new Uint8Array(22),v=new DataView(end.buffer);v.setUint32(0,0x06054b50,true);v.setUint16(8,entries.length,true);v.setUint16(10,entries.length,true);v.setUint32(12,centralLength,true);v.setUint32(16,offset,true);return new Blob([...parts,...central,end],{type:'application/zip'})}

const repo='dungvo/dungvo.github.io',api='https://api.github.com/repos/'+repo,root='apps/ai-studio',cdn='https://cdn.jsdelivr.net/npm/three@0.170.0/',enc=new TextEncoder(),dec=new TextDecoder();
const btn=document.getElementById('studioDownload'),status=document.getElementById('studioDownloadStatus');if(!btn||!status)return;
const note=t=>{status.textContent=t};
async function request(url,json=false){const r=await fetch(url,{cache:'no-store',credentials:'omit'});if(!r.ok)throw Error('HTTP '+r.status+' · '+url);return json?r.json():new Uint8Array(await r.arrayBuffer())}
const safe=p=>p.split('/').every(x=>x&&x!=='.'&&x!=='..'&&!x.includes('\\'));
async function download(){
 if(location.protocol==='file:'){note('Bạn đang mở bản local đã giải nén.');return}
 if(!navigator.onLine){note('Cần Internet để lấy bản ZIP từ GitHub.');return}
 btn.disabled=true;let original=btn.textContent;btn.textContent='Đang đóng gói…';
 try{
  note('Đọc phiên bản GitHub…');const ref=await request(api+'/git/ref/heads/main',true),sha=ref.object.sha;
  const listing=await request(api+'/contents/'+root+'?ref='+sha,true);
  let files=[];for(const f of listing){if(f.type==='file')files.push({path:f.name,size:f.size});else if(f.type==='dir'){const t=await request(api+'/git/trees/'+f.sha+'?recursive=1',true);if(t.truncated)throw Error('Danh sách file bị cắt ngắn');for(const x of t.tree){if(x.type==='blob'&&x.mode!=='120000')files.push({path:f.name+'/'+x.path,size:x.size});else if(x.type!=='tree')throw Error('Loại file chưa được hỗ trợ: '+x.path)}}else throw Error('Loại file chưa hỗ trợ: '+f.name)}
  if(!files.length||files.length>2000||files.some(f=>!safe(f.path)))throw Error('Danh sách file không hợp lệ hoặc quá lớn');
  if(files.reduce((a,f)=>a+(f.size||0),0)>100*1024*1024)throw Error('Gói vượt giới hạn 100 MB');
  const entries=new Map();let done=0,next=0;const worker=async()=>{while(next<files.length){const f=files[next++],url='https://raw.githubusercontent.com/'+repo+'/'+sha+'/'+root+'/'+f.path.split('/').map(encodeURIComponent).join('/'),b=await request(url);if(b.length!==f.size)throw Error('Kích thước không khớp: '+f.path);entries.set(f.path,b);note('Đọc '+(++done)+'/'+files.length+' file · '+f.path)}};await Promise.all(Array.from({length:5},worker));
  // Recursively mirror relative static imports in the known Three.js modules.
  const seeds=['build/three.module.js','examples/jsm/controls/OrbitControls.js','examples/jsm/postprocessing/EffectComposer.js','examples/jsm/postprocessing/RenderPass.js','examples/jsm/postprocessing/UnrealBloomPass.js','examples/jsm/postprocessing/OutputPass.js','LICENSE'],seen=new Set();
  async function vendor(p){if(seen.has(p))return;if(!safe(p)||seen.size>=100)throw Error('Đường dẫn thư viện không hợp lệ');seen.add(p);note('Đóng gói thư viện 3D · '+p);const b=await request(cdn+p);entries.set('vendor/three/'+p,b);if(!p.endsWith('.js'))return;const src=dec.decode(b);const matches=src.matchAll(/(?:\bfrom\s*|\bimport\s*)(['"])(\.{1,2}\/[^'"\r\n]+)\1/g);for(const m of matches){const u=new URL(m[2],cdn+p);if(!u.href.startsWith(cdn))throw Error('Import bên ngoài thư viện: '+u.href);await vendor(u.href.slice(cdn.length))}}
  for(const p of seeds)await vendor(p);
  for(const p of ['human-universe.html','insurance-universe.html','customer-insight/index.html']){if(!entries.has(p))throw Error('Thiếu module 3D: '+p);const prefix=p.includes('/')?'../vendor/three/':'./vendor/three/';const s=dec.decode(entries.get(p));entries.set(p,enc.encode(s.split(cdn).join(prefix)))}
  entries.set('SOURCE-VERSION.txt',enc.encode('Git commit: '+sha+'\nThree.js: 0.170.0\n'));
  if(entries.size>65535||[...entries.values()].reduce((n,b)=>n+b.length,0)>120*1024*1024)throw Error('ZIP quá lớn');
  const blob=makeZip([...entries].sort((a,b)=>a[0].localeCompare(b[0])).map(([p,b])=>['ai-studio/'+p,b]));
  const url=URL.createObjectURL(blob),a=document.createElement('a');a.href=url;a.download='ai-studio-full-'+sha.slice(0,8)+'.zip';document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(url),60000);
  note('Đã tạo ZIP '+entries.size+' file ('+(blob.size/1048576).toFixed(1)+' MB). Giải nén, đọc LOCAL-README.md và mở index.html.');
 }catch(e){note('Không tạo được ZIP: '+e.message+'. Thử lại khi kết nối ổn định. Không tạo gói thiếu file.')}finally{btn.disabled=false;btn.textContent=original}
}
btn.addEventListener('click',download);
})();