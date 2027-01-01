// Check the handoff record, not the game. Run from little-realms/.
const fs=require('node:fs'), path=require('node:path');
function issues(id,doc) {
 const fields=Object.fromEntries(doc.split(/\r?\n/).filter(x=>x.includes(' = ')).map(x=>{
   const i=x.indexOf(' = ');return [x.slice(0,i),x.slice(i+3).trim()]
 }));
 const errors=[];
 const required=fs.readFileSync(path.join(__dirname,'../handoffs/TEMPLATE.md'),'utf8').split(/\r?\n/).filter(x=>x.includes(' = ')).map(x=>x.split(' = ')[0]);
 for(const k of required){
   if(k==='Kết quả nghiệm thu'&&fields['Trạng thái']!=='Đạt')continue;
   if(!fields[k]||/^(\.\.\.|…|TBD|TODO|N\/A)$/i.test(fields[k]))errors.push(k);
 }
 if(fields.Phase!==id)errors.push('Sai phase');
 if(!['Sẵn sàng nghiệm thu','Đạt'].includes(fields['Trạng thái']))errors.push('Chưa sẵn sàng');
 if(fields['Lỗi chặn']!=='Không')errors.push('Cần xử lý lỗi chặn');
 if(!/^[0-9a-f]{40}$/.test(fields['SHA gameplay']))errors.push('Cần SHA đầy đủ');
 const urls=['Link chơi','Link ổn định trước'].map(k=>fields[k]);
 for(const url of urls)if(!/^https:\/\/(dungvo\.github\.io|dungvo\.io)\/apps\/games\/little-realms\//.test(url))errors.push('Kiểm tra link Pages');
 if(urls[0]===urls[1])errors.push('Cần đường lui riêng');
 if(/^V(B01|0[1-7])$/.test(id)){
   // Check evidence is present. Only a reviewer can judge what it depicts.
   if(!/\bActual Gameplay\b/i.test(fields['Bằng chứng']||''))errors.push('Thiếu nhãn Actual Gameplay');
   const shots=[...doc.matchAll(/\]\(([a-z0-9_-]+\/[a-z0-9_.-]+\.(?:png|jpe?g|webp))\)/ig)]
     .map(m=>m[1]).filter(name=>name.startsWith(id.toLowerCase()+'/'));
   if(!shots.some(name=>fs.existsSync(path.join(__dirname,'../handoffs',name))))
     errors.push('Thiếu ảnh gameplay tại handoffs/'+id.toLowerCase()+'/');
 }
 return errors;
}
module.exports=issues;
if(require.main===module){
 const id=process.argv[2]||'';
 if(!/^(P(0[0-9]|1[0-2])|F0[1-5]|V0[1-7]|VB01|Q01)$/.test(id))throw Error('Dùng mã P00–P12, F01–F05, V01–V07, VB01 hoặc Q01');
 const file=path.join(__dirname,'../handoffs',id+'.md');
 if(!fs.existsSync(file)){console.error('Chưa bàn giao '+id+' • dùng handoffs/TEMPLATE.md');process.exit(1)}
 const errors=issues(id,fs.readFileSync(file,'utf8'));
 if(errors.length){console.error('Hồ sơ chưa đạt • '+errors.join(', '));process.exit(1)}
 console.log('Đủ trường bàn giao. Cần đối chiếu link, SHA và bằng chứng chơi thật.');
}
