const $=id=>document.getElementById(id)
const cards=[
 ['sáng','','Có những ngày chỉ cần bắt đầu bằng việc mở cửa sổ. Phần còn lại cứ để nắng vào trước.'],
 ['sáng','Bữa sáng hai người','Sáng nào bố cũng cắt quả ổi làm đôi. Một nửa đặt cạnh máy tính của tôi, nửa kia ông mang ra hiên. Hôm nay tôi gập máy, bưng cả đĩa ra ngoài. Bố nhích chiếc ghế sang bên.'],
 ['trưa','','Giữa hai việc phải làm, vẫn còn một khoảng nhỏ vừa đủ cho một bữa cơm nóng.'],
 ['trưa','Chỗ ngồi bên cửa','Quán đông, chị bán cơm chỉ cho tôi chiếc ghế cuối cùng. Từ đó tôi thấy cây bằng lăng bên đường đã tím. Tôi vẫn đi qua con đường ấy mỗi ngày, chỉ là chưa bao giờ ngồi xuống.'],
 ['chiều','','Nắng đã dời từ chân bàn lên bức tường. Bạn cũng được phép đổi chỗ, đổi ý, đổi nhịp.'],
 ['chiều','Đường vòng','Chiều nay đường về bị chắn. Tôi rẽ vào một con hẻm có mùi bánh mì vừa nướng. Tuần sau đường thông rồi, tôi vẫn đi lối ấy, với hai ổ bánh nóng trong tay.'],
 ['tối','','Có những câu trả lời sẽ rõ hơn sau một giấc ngủ. Tối nay, mình để câu hỏi ở đây.'],
 ['tối','Ngọn đèn nhỏ','Tôi nhắn mẹ cứ ngủ trước. Về đến nhà, tôi thấy đèn bếp vẫn sáng, dưới lồng bàn có hai múi bưởi đã bóc. Tôi ăn thật chậm, rồi tắt đèn thay mẹ.'],
 ['Q1','','Một chồi non có thể nằm yên suốt nhiều tuần trước khi bạn nhận ra mùa mới.'],
 ['Q2','','Những ngày dài hơn một chút. Mình dành phần ánh sáng dư ra cho một vòng đi bộ nhé.'],
 ['Q3','','Mùa tựu trường gợi một câu hỏi. Còn điều gì bạn muốn học lại từ đầu?'],
 ['Q4','','Những tháng cuối năm, mình có thể đếm cả những ngày đã nghỉ ngơi đúng lúc.'],
 ['12-31','','Trước khi viết điều ước cho năm mới, thử nhớ một điều nhỏ bạn từng mong và giờ đã có.'],
 ['01-01','Tờ đầu tiên','Ngày đầu năm, tôi làm đổ trà lên trang đầu cuốn sổ mới. Con gái vẽ thêm mấy cánh hoa quanh vệt tròn. Thế là năm nay cuốn sổ của tôi bắt đầu bằng một bông hoa.'],
 ['11-20','','Hôm nay, bạn nhớ đến ai khi nghĩ về một điều từng rất khó mà giờ bạn đã biết làm?']
].map(([slot,title,text],id)=>({slot,title,text,id,type:title?'Chuyện ngắn':'Lời nhắn'}))
const key='selflo365-demo-v1', pad=n=>String(n).padStart(2,'0')
const dayKey=d=>[d.getFullYear(),pad(d.getMonth()+1),pad(d.getDate())].join('-')
let log=[],current,month,selected
try{
 const saved=JSON.parse(localStorage.getItem(key)||'[]')
 log=saved.filter(x=>x && Number.isInteger(x.id) && cards[x.id] && typeof x.day==='string' && /^[0-9]{4}-[0-9]{2}-[0-9]{2}$/.test(x.day) && typeof x.time==='string' && /^[0-9]{2}:[0-9]{2}$/.test(x.time))
}catch{warn()}
function warn(){$('note').textContent='Trình duyệt không lưu được lịch. Chỉ dùng trong phiên này.'}
function real(){
 const d=new Date()
 $('date').value=dayKey(d)
 $('time').value=pad(d.getHours())+':'+pad(d.getMinutes())
}
function period(t){
 const h=Number(t.slice(0,2))
 return h<5||h>=18?'tối':h<11?'sáng':h<14?'trưa':'chiều'
}
const events={'12-31':'Ngày cuối năm','01-01':'Năm mới','11-20':'Ngày Nhà giáo Việt Nam'}
function next(){
 const day=$('date').value,time=$('time').value
 if(!day||!time||!$('date').reportValidity())return
 const last=c=>log.findIndex(x=>x.id===c.id)
 const season='Q'+Math.ceil(Number(day.slice(5,7))/3)
 const slots=new Map([[day.slice(5),10],[period(time),3],[season,2]])
 const score=c=>slots.get(c.slot)+(c.type===$('taste').value?4:0)
 const available=cards.filter(c=>slots.has(c.slot))
 const fresh=available.filter(c=>last(c)<0)
 const choice=fresh.length?fresh.sort((a,b)=>score(b)-score(a))[0]:available.sort((a,b)=>last(b)-last(a))[0]
 current={day,time,id:choice.id,repeat:!fresh.length}
 log.unshift(current)
 try{localStorage.setItem(key,JSON.stringify(log))}catch{warn()}
 $('settings').open=false
 show(current)
 window.scrollTo(0,0)
}
function tabs(history){
 document.querySelector('main').classList.toggle('history',history)
 window.scrollTo(0,0)
 $('past').className=history?'on':''
 $('read').className=history?'':'on'
 $('clock').textContent=current?current.day.slice(5).split('-').reverse().join('/')+' · '+current.time+' ▾':'Chọn giờ'
}
function show(item,archive=false){
 tabs(archive)
 const c=cards[item.id],slot=period(item.time)
 const date=new Date(item.day+'T12:00')
 const label=events[item.day.slice(5)]||'Buổi '+slot
 const excerpt=c.title?c.text.split('. ')[0]+'.':c.text
 $('view').innerHTML=`<article>
 <button class="close" id="close" aria-label="Về lịch đã mở">×</button>
 <svg class="leaf" viewBox="0 0 24 24" aria-hidden="true"><path d="M2 2C9 7 21 0 22 16C18 10 10 12 6 7C10 14 18 11 21 21L19 22L16 17C5 20 1 11 2 2Z"/></svg>
 <div class="caption">${archive?'THÔNG ĐIỆP ĐÃ MỞ':'THÔNG ĐIỆP HÔM NAY'}</div>
 <div class="date">${date.getDate()} tháng ${date.getMonth()+1}</div>
 <blockquote>“${excerpt}”</blockquote>
 <div class="by">— ${c.title||'Selflo 365'} · ${label}</div>
 <div class="reactions">
 <button aria-pressed="${item.reaction==='yes'}" data-react="yes"><svg viewBox="0 0 24 24"><path d="M12 22C-10 8 5-2 12 6C19-2 34 8 12 22"/></svg>Hợp với mình</button>
 <button aria-pressed="${item.reaction==='no'}" data-react="no"><svg viewBox="0 0 24 24"><path d="M22 3H18V15H22ZM16 3H6Q4 3 3 6L1 13Q1 15 4 15H9L8 21Q10 24 12 20L16 14Z"/></svg>Chưa hợp</button></div>
 ${c.title?'<button id="story" class="action">Đọc câu chuyện</button><div class="story" hidden><h2>'+c.title+'</h2><p>'+c.text+'</p></div>':''}
 ${item.repeat?'<div class="story">Hết bài mẫu phù hợp mới · Đọc lại</div>':''}
 </article>
 <button class="action" style="margin-top:10px" id="go">${archive?'← Quay lại lịch':'Mở bài khác →'}</button>`
 $('close').onclick=archive?calendar:()=>$('past').click()
 if(c.title)$('story').onclick=()=>{
   const body=document.querySelector('.story')
   body.hidden=!body.hidden
   $('story').textContent=body.hidden?'Đọc câu chuyện':'Thu gọn'
   if(!body.hidden)body.scrollIntoView({block:'center'})
 }
 document.querySelectorAll('[data-react]').forEach(b=>b.onclick=()=>{
   item.reaction=item.reaction===b.dataset.react?null:b.dataset.react
   document.querySelectorAll('[data-react]').forEach(r=>r.setAttribute('aria-pressed',String(item.reaction===r.dataset.react)))
   try{localStorage.setItem(key,JSON.stringify(log))}catch{warn()}
 })
 $('go').onclick=archive?calendar:next
}
function calendar(){
 tabs(true)
 const y=month.getFullYear(),m=month.getMonth()
 const count=new Date(y,m+1,0).getDate()
 const days=new Set(log.map(x=>x.day))
 const rows=log.filter(x=>x.day===selected).sort((a,b)=>b.time.localeCompare(a.time))
 $('view').innerHTML=`<section><div class="row"><button id="prev" aria-label="Tháng trước">‹</button><h2>Tháng ${m+1}, ${y}</h2><button id="after" aria-label="Tháng sau">›</button></div>
 <div class="grid">${'T2 T3 T4 T5 T6 T7 CN'.split(' ').map(s=>'<small>'+s+'</small>').join('')}
 ${'<i></i>'.repeat((month.getDay()+6)%7)}
 ${Array.from({length:count},(_,i)=>{
 const d=dayKey(new Date(y,m,i+1))
 return `<button data-day="${d}" class="${days.has(d)?'seen':''} ${selected===d?'active':''}">${i+1}</button>`
 }).join('')}</div><small>● Ngày đã mở bài</small></section>
 <h2>Ngày ${Number(selected.slice(-2))} · ${events[selected.slice(5)]||rows.length+' lượt mở'}</h2>
 ${rows.map((x,i)=>`<button class="entry" data-row="${i}"><small>${x.time}</small><span>${cards[x.id].title||cards[x.id].text}</span></button>`).join('')||'<small>Ngày này chưa có lượt mở.</small>'}`
 document.querySelectorAll('[data-day]').forEach(b=>b.onclick=()=>{selected=b.dataset.day;calendar()})
 document.querySelectorAll('[data-row]').forEach(b=>b.onclick=()=>show(rows[b.dataset.row],true))
 function move(n){month=new Date(y,m+n,1);selected=dayKey(month);calendar()}
 $('prev').onclick=()=>move(-1)
 $('after').onclick=()=>move(1)
}
$('past').onclick=()=>{
 selected=current?.day||$('date').value||dayKey(new Date())
 month=new Date(selected.slice(0,7)+'-01T12:00')
 calendar()
}
$('read').onclick=()=>current?show(current):next()
$('clock').onclick=()=>{$('settings').open=true;$('settings').scrollIntoView()}
$('apply').onclick=next
$('real').onclick=()=>{real();next()}
$('year').onclick=()=>{$('date').value=($('date').value.slice(0,4)||new Date().getFullYear())+'-12-31';$('time').value='23:45';next()}
$('clear').onclick=()=>{
 if(!confirm('Xóa toàn bộ lịch đọc thử trên trình duyệt này?'))return
 log=[];current=null
 try{localStorage.removeItem(key)}catch{warn()}
 $('settings').open=false
 $('past').click()
}
real()
next()
