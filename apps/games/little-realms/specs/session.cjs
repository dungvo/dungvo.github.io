const fs=require('node:fs'),path=require('node:path');
const read=name=>fs.readFileSync(path.join(__dirname,name),'utf8').trim();
const id=read('CURRENT.md');
if(!/^\d{3}-[a-z0-9-]+$/.test(id)) throw Error('Invalid CURRENT.md');
console.log(read('../HANDOFF.md'));
for(const name of ['spec','plan','tasks']){
 const data=read(id+'/'+name+'.md');
 if(!data)throw Error(name);
 console.log(name==='tasks'?data.split('\n').filter(x=>x.startsWith('- [ ]')).join('\n')||'Đã đánh dấu hết tác vụ. Kiểm tra hồ sơ bàn giao trước khi kết luận.':data);
}
console.log('Xem PHASES.md và handoffs. Lệnh đối chiếu hồ sơ: node specs/review.cjs Pxx');
