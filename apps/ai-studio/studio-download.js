/* Full Studio ZIP: same-origin only; all libraries vendored. */
(function(){'use strict';
const crcTable=Uint32Array.from({length:256},(_,i)=>{for(let j=0;j<8;j++)i=(i>>>1)^((i&1)?0xedb88320:0);return i>>>0});
function crc(bytes){let c=0xffffffff;for(let b of bytes)c=(c>>>8)^crcTable[(c^b)&255];return (c^0xffffffff)>>>0}
function makeZip(entries){const enc=new TextEncoder(),parts=[],central=[];let offset=0,centralLength=0;for(let [name,data] of entries){const n=enc.encode(name),c=crc(data),local=new Uint8Array(30+n.length),l=new DataView(local.buffer);l.setUint32(0,0x04034b50,true);l.setUint16(4,20,true);l.setUint16(6,0x0800,true);l.setUint16(12,0x21,true);l.setUint32(14,c,true);l.setUint32(18,data.length,true);l.setUint32(22,data.length,true);l.setUint16(26,n.length,true);local.set(n,30);parts.push(local,data);const head=new Uint8Array(46+n.length),v=new DataView(head.buffer);v.setUint32(0,0x02014b50,true);v.setUint16(4,20,true);v.setUint16(6,20,true);v.setUint16(8,0x0800,true);v.setUint16(14,0x21,true);v.setUint32(16,c,true);v.setUint32(20,data.length,true);v.setUint32(24,data.length,true);v.setUint16(28,n.length,true);v.setUint32(42,offset,true);head.set(n,46);central.push(head);centralLength+=head.length;offset+=local.length+data.length}
const end=new Uint8Array(22),v=new DataView(end.buffer);v.setUint32(0,0x06054b50,true);v.setUint16(8,entries.length,true);v.setUint16(10,entries.length,true);v.setUint32(12,centralLength,true);v.setUint32(16,offset,true);return new Blob([...parts,...central,end],{type:'application/zip'})}


const btn=document.getElementById('studioDownload'),status=document.getElementById('studioDownloadStatus');
if(!btn||!status)return;
const base=new URL('.',location.href),enc=new TextEncoder();
function safe(p){return typeof p==='string'&&p.length>0&&p.split('/').every(x=>x&&x!=='.'&&x!=='..'&&/^[a-zA-Z0-9._ -]+$/.test(x))}
async function get(path,json=false){const u=new URL(path.split('/').map(encodeURIComponent).join('/'),base),r=await fetch(u,{cache:'no-store',credentials:'same-origin'});if(!r.ok)throw Error(path+' (HTTP '+r.status+')');return json?r.json():new Uint8Array(await r.arrayBuffer())}
async function download(){
 if(location.protocol==='file:'){status.textContent='Bản ZIP đã giải nén. Chạy START-LOCAL hoặc đọc LOCAL-README.md để mở các demo 3D.';return}
 btn.disabled=true;const label=btn.textContent;btn.textContent='Đang đóng gói…';
 try{
  const manifest=await get('download-manifest.json',true),files=manifest.files;
  if(!Array.isArray(files)||files.length>2000||new Set(files).size!==files.length||files.some(p=>!safe(p)))throw Error('Manifest không hợp lệ');
  for(const p of ['index.html','LOCAL-README.md','vendor/three/build/three.module.min.js','vendor/three/LICENSE','customer-insight/assets/presentation-premium/slide-20.webp'])if(!files.includes(p))throw Error('Thiếu file bắt buộc: '+p);
  const entries=new Map();let done=0,next=0,total=0;
  async function worker(){while(next<files.length){const p=files[next++],b=await get(p);if(!b.length)throw Error('File trống: '+p);total+=b.length;if(total>120*1024*1024)throw Error('ZIP vượt giới hạn 120 MB');entries.set(p,b);status.textContent='Đóng gói '+(++done)+'/'+files.length+' · '+p}}
  await Promise.all(Array.from({length:5},worker));
  entries.set('SOURCE-VERSION.txt',enc.encode('AI Studio package '+manifest.version+'\nThree.js r170 (vendored)\n'));
  const blob=makeZip([...entries].sort((a,b)=>a[0].localeCompare(b[0])).map(([p,b])=>['ai-studio/'+p,b]));
  const url=URL.createObjectURL(blob),link=document.createElement('a');link.href=url;link.download='ai-studio-full-'+manifest.version+'.zip';document.body.append(link);link.click();link.remove();setTimeout(()=>URL.revokeObjectURL(url),60000);
  status.textContent='Đã tạo ZIP '+entries.size+' file. Giải nén và chạy START-LOCAL.command (Mac) hoặc START-LOCAL.bat (Windows).';
 }catch(e){status.textContent='Không tạo được ZIP: '+e.message+'. Kiểm tra kết nối hoặc làm mới trang. Không tạo gói thiếu thư viện.'}finally{btn.disabled=false;btn.textContent=label}
}
btn.addEventListener('click',download);
})();