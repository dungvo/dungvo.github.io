// Expanded narrative for the web reader. Each choice records one chapter outcome.
const chapters = [
  {place:'Làng Trăng', title:'Tiếng thứ hai', text:[
    'Chiếc bánh mẹ Tín để trên bậu cửa đã sũng nước. An nhấc nó lên. Dưới đáy bánh còn một vết bấm nhỏ. Tín có thói quen ấy từ lần An chia cho em nửa phần ăn ở bến. “Nó tính để dành,” An nói. Ngoài sân, Kha đang tháo chiếc phao đo nước mình đã đóng tuần trước. Cọc vẫn chỉ lạch đông. Lá mục quanh chân cọc lại trôi về tây.',
    'Đồng hồ nước ở miếu nhỏ liền ba giọt. Cả ba giọt đều rơi trở lên bát. Thợ Lưu Giữ sờ vào chuông, rụt tay như vừa chạm phải chảo nóng. “Có người kéo nhịp chờ ghe. Chừng nào đầu bến kia còn chưa đáp, bộ kính trên tháp sẽ giữ nguyên đêm này.” Một tiếng là gọi. Hai tiếng là đã nghe. Tiếng thứ hai chưa tới.',
    'An và Kha chia việc. Một người vượt Sân Chuông Tàn, người kia ở lại thay chiếc phao sai luồng và giữ đèn cho người đi. Khi vệ binh ngã xuống, trong lòng chuông lăn ra một cục sáp có dấu răng trẻ con.'],
    options:[['An lên đường và trèo Gác Gửi Thư','Trong thư, Tín vẽ hai ngọn đèn. An nhét thư vào lớp áo trong để sáp khỏi tan.','letter'],['Kha lên đường dọc lòng sông','Kha đóng lại ba chiếc phao. Chiếc thứ ba lập tức xoay ngang. Nước đang tìm đường dưới chân cầu.','buoy']]},
  {place:'Rừng Vọng',title:'Đèn buộc ngang đầu gối',text:[
    'Dưới mỗi gầm cầu có một vòng dây đen. Dây trên cao phủ rêu. Dây thấp ngang đầu gối bóng nhẵn. Người kéo ghe vẫn lần tay dọc theo đó. Bên kia rừng, Lang Vương vừa tru thì tiếng vọng đã đáp trước nửa nhịp. Rừng đang nhớ một tiếng tru từ đêm cũ.',
    'Qua hang sói, đường ngắn dẫn xuống hầm. Một tấm bảng ở Chòi Đèn Tắt ghi tên cha Tín. Dưới tên ông có lời phạt vì đã tự ý hạ đèn công xuống thấp. Người viết lời phạt gạch nó đi bằng nét bút run.'],
    options:[['Đánh dấu chòi để trở lại với Tụ Quang','Về sau, cuốn sổ trong chòi cho biết chính người viết lời phạt là khách trên chiếc ghe được ngọn đèn thấp cứu.','log'],['Theo ngay vệt nước xuống hầm','Một dây đèn sắp đứt. Bạn nối hai đầu rồi đi tiếp. Sau lưng có người lần được tới bờ.','rope']]},
  {place:'Hầm Bóng',title:'Nét phấn bên kia tường',text:[
    'Kẻ Dệt Bóng đánh dấu nơi chân bạn vừa chạm. Qua được Điện Dệt Bóng, bạn thấy bốn vạch phấn trên bia. Ba vạch nằm cùng phía bức tường. Vạch thứ tư ở mặt sau. Có chiếc ghe đã đi vòng mà người trên tháp không nhìn thấy.',
    'Ở Giếng Bản Đồ, nước lại dâng. Muốn in đủ hai mặt bia, phải quay lưng về phía thang, giữ tấm vải cho tới lúc mực ngấm. Phía trên, dây chuông lại rung. Người gác hầm giơ tay định kéo bạn lên.'],
    options:[['Ở lại in hai mặt bia','Nước lên tới cằm thì mặt sau mới hiện. Linh từng khâu một dấu nhỏ ngay góc vải để người đọc khỏi đặt bản in ngược chiều.','map'],['Đưa người gác lên thang trước','Ông cụ vịn lên vai bạn, giữ cây đèn cao cho tới khi cả hai lên khỏi miệng giếng. Bia vẫn còn dưới đó.','keeper']]},
  {place:'Tháp Gió',title:'Chỗ mực lem',text:[
    'Gió luồn qua bánh tiêu luồng, lật hết các trang sổ trừ trang cuối. Một sợi chỉ mắc ở gáy giữ nó lại. Muốn đọc phải căng buồm cầu cho dây sách chùng xuống. Trong sổ, ba chuyến ghe được ký bằng mực dầu. Dòng thứ tư viết bằng than bếp.',
    'Sau hồi chuông của Người Gác Thiên Chung, bạn đọc được: “Con nhận lượt. Cha cứ đi.” Chữ “nhận” bị tô nhiều lần. Tín đã đứng ra nhận ca của cha để ông quay lại đón nhà bên bãi. Từ trên tháp nhìn xuống, bến đó khuất hẳn sau Cầu Đồng.'],
    options:[['Chép nguyên dòng chữ cho Tín','Bạn chép cả chỗ mực lem. Đó là chỗ ngón tay cái của em đã tì lên giấy.','copy'],['Gấp trang sổ về phía bến khuất','Người trực ca sau có thể nhìn thấy bến ấy ngay khi mở sổ.','fold']]},
  {place:'Vườn Treo',title:'Chiếc khuy vừa tay',text:[
    'Lá buồm ở nhà ươm nặng hơn tưởng tượng. Kéo hàng dây phía trên, buồm nghiêng sang một bên. Bạn quỳ xuống hàng khuy thứ hai. Lá buồm lập tức hứng gió. Hàng khuy thấp vừa tầm một đứa trẻ.',
    'Ở đường về, hai cú vồ liền nhau của Lang Vương Tán Mây xé một vạt buồm. Cạnh vết rách là mũi chỉ cũ, một mũi dài chen hai mũi ngắn. Linh đã sửa buồm cho em nhiều lần. Trong túi buồm vẫn còn kim xâu sẵn.'],
    options:[['Vá lại hàng khuy thấp','Bạn khâu chậm. Sau mũi thứ ba, bàn tay đã nhớ được nhịp chỉ của Linh.','sew'],['Cuộn buồm mang nguyên về làng','Bạn cất cả chiếc kim trong túi. Tín có thể tự chọn màu chỉ cho lần vá sau.','sail']]},
  {place:'Đỉnh Nguyệt',title:'Cái chốt mang dấu ngón tay',text:[
    'Trên Đài Soi Dòng Cũ, Thủ Hộ Nhật Thực đứng che một khe kính chỉ rộng bằng bàn tay. Khi nó ngã, ánh đèn từ bờ xa lọt qua. Bên kia khe, mặt trăng đã trôi khỏi bóng đen. Chỉ mặt nước quanh Làng Trăng còn in vầng trăng bị che.',
    'Trong hộp kính có hai chốt đồng. Trên chốt “chờ” in một ngón tay cháy xém. Chốt “đã về” sạch bụi ở mép trên, ngoài tầm một đứa trẻ. Người trực có thể giữ nguyên vệt sáng trên mặt lạch cho ghe cuối đi nốt. Mỗi lần kính quay mà thiếu tiếng đáp, nó chiếu lại toàn bộ ca trực. Cả làng đang ở trong vùng sáng ấy.'],
    options:[['Nhìn theo khe kính về bãi bồi','Ngoài rìa vùng sáng, một đứa trẻ đã buộc đèn vào mái chèo để giơ nó cao hơn.','look'],['Hạ gương xuống ngang mặt nước','Một vệt đèn thoáng lướt dưới gầm cầu. Dưới ấy còn ghe. Tháo chốt ngay bây giờ sẽ làm họ mất đường.','mirror']]},
  {place:'Đường Chân Trời',title:'Người nhận ca',text:[
    'Qua Sân Hải Đăng, bạn đi tiếp tới Bãi Đèn Trôi. Tín ngồi trong một chiếc ghe mắc cọc. Hai bàn tay em bám đầy muội. “Con kéo nhịp chờ. Chị bảo còn người. Rồi con với không tới chốt còn lại.” Em đã thử kê thùng gỗ, thử đứng lên vai chèo. Khi nước rút, tháp trôi khỏi tầm tay.',
    'Bạn đưa Tín về. Em bước qua cửa rồi quay ra, mang bánh trên bậu chia cho người chèo ghe. Tới lúc ấy em mới hỏi Linh đang ở đâu. Ngoài bến có một sợi dây đỏ căng về phía Bờ Đá. Người ở đầu kia vẫn thỉnh thoảng kéo dây cho nó khỏi chìm.'],
    options:[['Để Tín trực đèn ở bến làng','Em kê một ghế thấp. Lần này em tự thử cả cần nâng lẫn cần hạ trước khi nhận ca.','watch'],['Nhờ Tín đếm ghe vào bến','Em đặt một viên sỏi cho mỗi mái chèo cập bờ. Em dành một khoảng trống ở cuối hàng.','count']]},
  {place:'Bờ Đá Ba Thời',title:'Tiếng đáp đến muộn',text:[
    'Bà Lam thời còn ở lò nhận ra vết cháy trên chốt. Bà đã chế bộ kính sau một mùa mất trắng ghe. Hai đầu bến cùng phải đáp vì người đứng cao thường tưởng chiếc ghe vừa khuất là đã về. “Ta quên mất một ngày sẽ đến lượt đứa bé trực,” bà nói, rồi đặt cần gạt xuống thấp hơn một gang.',
    'Ở hiện tại, nước đã khoét rỗng chân Cầu Đồng. Ở tương lai, đèn trên hải đăng rọi ra chiếc phao buộc mảnh buồm khô. Linh dặn giật ba lần. Hai lần đầu có tiếng dây đập vào gỗ. Lần thứ ba, có bàn tay kéo trả.'],
    options:[['Mang lõi đồng về quá khứ, giữ nhịp cầu','Bạn đi qua cây cầu còn đứng. Dưới thành cầu có ba vết lõm do người đi ghe gõ chuông đáp.','bridge'],['Theo Bướm Đèn qua lối dưới cầu','Bạn đi sát mặt nước. Đứng ở đây mới thấy ngọn đèn trên cao bị bóng cầu che hết.','under']]},
  {place:'Bến Chìm',title:'Sổ nhận người',text:[
    'Linh ở trong lồng chắn rác, tay vẫn giữ đầu dây. Hãm tời xong, bạn trao cung cho cô. Mũi đầu chệch vòng đồng vì ba ngón tay đã tê. Cô kẹp bàn tay vào nách cho ấm, tự giương cung lần nữa. Xích rơi. Từ đây người cầm cung qua bến chính là Linh.',
    'Trong sổ của cha ở Cửa Xả có một dòng do người trực bờ tây viết: “Đã nhận người chèo chuyến bốn. Bỏng tay, còn tỉnh. Theo đoàn lên trạm thượng nguồn.” Linh đọc hai lượt, rồi gấp trang giấy làm tư cho vừa túi áo em. Suốt mấy chương đi tìm một chiếc ghe trở về, hai chị em lần đầu biết cha đã lên bờ nào.',
    'Bên song sắt, tấm vé cuối vẫn bị ghim vào cọc. Có tên Linh ở dưới, phía trên là dấu ngón tay nhỏ xíu của đứa trẻ đã đi thay cô. Nước bắt đầu tràn qua sàn.'],
    options:[['Lấy tấm vé rồi mới rời bến','Linh cất vé sát trang sổ. Cô muốn nhìn xem bàn tay ấy bây giờ lớn chừng nào.','ticket'],['Leo lên giữ cửa xả cho đoàn ghe','Linh giữ dây cho đến khi chiếc ghe thấp nhất qua khỏi ngưỡng. Từ giữa dòng, ai đó vẫy một mảnh buồm.','gate']]},
  {place:'Hải Đăng Cuối Triều',title:'Đến lượt mình hạ đèn',text:[
    'Trong Phòng Kính, Bóng Giữ Đèn làm lại từng động tác của người trực đêm cũ. Linh đưa tay sang trái, nó cũng sang trái. Tới trước chốt “đã về”, nó lại kéo chốt “chờ”. Trong ký ức mà kính giữ được chỉ có bàn tay Tín ở đầu ca. Chưa ai từng ghi vào đó một động tác kết ca.',
    'An và Kha giữ phòng kính mở cho Linh ra ban công. Dưới bến, Tín kéo một nhịp. Linh đợi. Tiếng thứ hai đến trễ vì em còn phải cúi hẳn người để kéo chiếc cần Bà Lam đã hạ thấp. Linh nhấc chốt. Bạn hạ đèn sát mặt nước. Lần đầu tiên sau đêm ấy, ánh trăng trên sông trôi cùng chiều với lá.'],
    options:[['Đứng cùng Linh đếm ghe','Khi cô đếm sót, Tín giơ đúng số ngón tay từ dưới bến.','stay'],['Xuống bến nhận dây cùng Tín','Em đưa bạn cuộn dây khô nhất. “Người đi xa dễ tuột tay,” em dặn, y hệt chị.','dock']]}
];
const illustrations=['moon-village','ruins','cistern-waterworks','moon-tower','sail-nursery','crystal-tower','open-moon-coast','sluice-port','linh-port','guardian-hall'];
const id=name=>document.getElementById(name);
const key='eclipse.ca-den.v1';
let answers=[],page=0;
try {
  const saved=JSON.parse(localStorage.getItem(key));
  if(Array.isArray(saved?.answers))answers=chapters.map((ch,i)=>ch.options.find(o=>o[2]===saved.answers[i])?.[2]||null);
  if(Number.isInteger(saved?.page))page=Math.max(0,Math.min(10,saved.page));
} catch {}
function save(){try{localStorage.setItem(key,JSON.stringify({answers,page}));}catch{}}
function endPages(){
  const found=token=>answers.includes(token);
  const lines=['Bình minh, Tín ngồi trên bậc cuối hong trang sổ bờ tây. Trạm thượng nguồn cách làng ba ngày chèo. Em muốn đi ngay. Linh đặt vào tay em chìa khóa phòng kính. “Hết ca rồi chị em mình đi.” Hai đứa treo lên cửa một tấm bảng ghi giờ đổi ca. Lần này cả làng đều biết mấy giờ phải đến thay.'];
  if(found('ticket'))lines.push('Ở chiếc ghe cuối, đứa nhỏ nhận ra tấm vé. Nó áp tay lên dấu cũ; các đầu ngón đã thò ra ngoài. Linh cho nó giữ vé. Nó đưa cô một cái khuy buồm để đổi.');
  if(found('letter')&&found('map'))lines.push('An mở thư, Kha trải bản in dưới ngọn đèn thấp. Hai dấu chéo trùng nhau ở một lạch ngỡ đã lấp. Đến trưa, thêm hai ghe từ lạch cũ cập bến. Tín dịch hàng sỏi cho dài ra.');
  if(found('copy'))lines.push('Tín nhận lại dòng than chép từ tháp gió. Em chấm ngón cái lên chỗ mực lem, viết ngay dưới đó: “Con đã giao ca.”');
  if(found('sew'))lines.push('Lúc dựng buồm ngược dòng, em với tới đúng chiếc khuy đã được vá. Linh có thể buông cả hai tay một lát để tháo dây bến.');
  lines.push('Ba ngày sau, ở trạm thượng nguồn, Linh nghe tiếng mái chèo gõ hai nhịp vào thành ghe. Cha ngồi bên cầu gỗ, bàn tay trái còn băng vải. Tín định chạy tới rồi dừng lại để buộc dây ghe cho chắc. Cha ngồi chờ em buộc xong. “Nút đó ai dạy con?” Tín chỉ chị. Linh chỉ bàn tay ông. Lúc ấy Tín mới chạy.');
  return lines;
}
const select=id('chapter');
[...chapters.map((c,i)=>(i+1)+'. '+c.place),'Hậu truyện'].forEach((name,i)=>select.add(new Option(name,i)));
function render(){
  const chapter=chapters[page],selected=chapter?.options.find(o=>o[2]===answers[page]);
  select.value=page;
  id('art').src='media/'+(illustrations[page]||'open-moon-coast')+'.webp';
  id('title').textContent=chapter?chapter.title:'Ba ngày ngược dòng';
  const paragraphs=chapter?chapter.text:endPages();
  id('story').replaceChildren(...paragraphs.map(s=>{const p=document.createElement('p');p.textContent=s;return p;}));
  id('choices').replaceChildren();
  for(const o of chapter?.options||[]){
    const b=document.createElement('button');b.textContent=o[0];b.setAttribute('aria-pressed',String(selected===o));
    b.onclick=()=>{answers[page]=o[2];save();render();};id('choices').append(b);
  }
  id('result').textContent=selected?.[1]||'';id('result').hidden=!selected;
  id('next').hidden=chapter?!selected:false;
  id('next').textContent=page===10?'Đọc lại từ đầu':page===9?'Đọc hậu truyện':'Sang '+chapters[page+1].place;
  id('route').href='truyen.html#c'+Math.min(10,page+1);
  id('route').textContent='Xem tuyến đường, boss và vật phẩm trong Sổ tay';
}
function go(n){page=n;save();render();window.scrollTo(0,0);}
select.onchange=()=>go(Number(select.value));
id('next').onclick=()=>go((page+1)%11);
render();
