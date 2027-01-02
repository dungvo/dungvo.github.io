# Little Realms — Chapter 01: Bí ẩn dưới gốc cây
Ngày 02/01/2027 · Narrative & Gameplay Specification · thiết kế trước sản xuất.
## 1. Phạm vi và canon
Chapter 00 là đoạn sinh hoạt mở đầu bên trong Chapter 01, không phải release riêng. Phần I tập 1 kết thúc đúng lúc nhân vật lần đầu thu nhỏ ở gốc khế ban đêm. Không có thu nhỏ trong phòng thí nghiệm, không có nhiệm vụ tiny trước ending. Yêu cầu mới của chủ game thay thế riêng prologue cũ trong STORY-DESIGN §2 và đoạn mở đầu tương ứng trong MASTER-SPEC khi tích hợp; không xóa S01 R2, P00–P11, save hoặc lối hốc cây hai chiều. Giữ hai ngoại hình Cute/Adventure, Godot 4.8, Web 4.4.1, UI hiện tại. Không khẳng định ông ở đâu, ai chế tạo thiết bị hay vì sao người tí hon cần cậu. Các tên, số lượng, giá trị tuning dưới đây là đề xuất triển khai có thể chỉnh sau playtest.
## 2. Câu chuyện đầy đủ
Một ngày nghỉ, cậu thức dậy trong phòng mình, nghe tiếng mẹ gọi ăn sáng và tiếng chó ngoài hành lang. Cậu dọn giường, đeo ba lô, lấy bánh và nước. Mẹ nhờ cất đồ chơi của em và mang giỏ trái cây vào bếp; ba đang ngoài vườn nhờ hái hai trái ổi chín. Cậu đi qua nhà, thấy anh/chị đọc sách trên lầu, em đang vẽ, chó chạy theo khi ra sân. Cậu giúp ba, mang trái cây cho mẹ, ăn nhẹ nếu mệt rồi trở lại bàn học.
Khi mở tập làm bài, cậu thấy góc giấy có những nét mực nhỏ li ti. Cậu thử lau nhưng đó không phải bụi. Nhớ trong phòng thí nghiệm gia đình có kính quan sát, cậu mang tập đến đó. Kính lúp cho thấy hình có chủ đích; kính hiển vi làm rõ những nét cực nhỏ: mái nhà, đường kẻ, một hình vuông và ba hình đồ vật. Cậu chưa biết đó là chữ viết của cư dân tí hon. Hình đồ vật giống tập vẽ của em, sách thực vật trên lầu và sổ ghi chép ngoài hiên. Cậu tìm từng vật, quan sát, sao lại nét vẽ vào sổ; không xé sách của người khác.
Ghép bốn bản sao, cậu nhận ra đường viền nhà và vườn của mình. Bản đồ tổng thể còn trống gần hết; một ô phóng đại mô tả lối qua ao, nhà chòi và gốc khế có hai rễ hình chữ V. Một dấu hình bàn tay đặt giấy trước hốc cây. Cậu không kể cho gia đình vì chưa chắc đây là gì. Gọi chó Bông (tên tạm), cậu lần theo địa danh. Đến gốc khế, Bông đánh hơi nhưng không thể vào hốc. Cậu đặt bản đồ xuống phiến đá trước hốc, chờ vài giây, soi kính lúp, gọi thử. Không có phản hồi. Cậu lấy lại giấy, về nhà, cho chó nghỉ, ăn tối với gia đình. Cậu nghĩ có lẽ chỉ là trò đùa.
Trước khi ngủ, cậu thấy trên bản đồ có thêm hình trăng, đèn và mũi tên quay về gốc khế. Dấu mới nằm đúng chỗ trước đó trống. Cậu so với bản sao ban ngày và biết mình không nhìn nhầm. Cả nhà đã ngủ. Cậu lấy đèn pin ở kệ hành lang, mang kính lúp và bản đồ, đi theo lối cũ ra vườn. Bông ngủ ở hiên, không đi theo. Tiếng côn trùng đêm, ánh trăng và bóng cây khiến lối quen trở nên lạ. Hốc vẫn trống tối; nhưng trên phiến đá có một thiết bị nhỏ dạng vòng tay với thẻ hướng dẫn bằng hình. Cậu soi kính, đọc ba hình: đeo vòng, chạm nút, đứng yên. Cậu tò mò thử. Ánh sáng dịu bao quanh cổ tay; camera hạ dần, cỏ và rễ cao lên tương đối, đèn pin, ba lô, kính lúp và bản đồ rơi lại nguyên kích thước. Cậu chỉ còn cao khoảng 17 mm. Hốc cây giờ như cửa hang. Một đốm sáng xa thấp thoáng rồi biến mất. Cậu chưa bước vào. Kết chương, cinematic hồi tưởng, lưu trạng thái và mở lời hẹn Chapter 02.
### Concept Art — Storyboard
![Concept Art — diễn biến Chapter 01](art/chapter-01/04-storyboard.png)
*Bảng nhịp kể chuyện, đọc trái → phải theo từng hàng. Không phải screenshot hoặc trình tự gameplay đã chạy.*

## 3. Bố trí world và đồ vật
Khu đất 40×50 m theo master; nhà hai tầng bên trong, không phải nhà chiếm toàn bộ đất. Tọa độ cụ thể lấy từ world graph hiện hữu sau audit; không tự tạo hệ đơn vị khác. Lối chính: phòng cậu tầng trệt → hành lang → khách/bếp → hiên → đường lát cạnh ao → nhà chòi → gốc khế. Cầu thang thật nối tầng trên; cửa WC/cống và cổng ngoài giữ khóa lore. Mỗi cửa phòng đi xuyên ngưỡng hợp lệ, không teleport. Vườn có ổi, khế, vú sữa, mận, mít, chuối, củ mì, bonsai, hoa; ao có cá/ếch/chuồn chuồn, đường khô an toàn. Kiến/bướm/ong/chim có đường đi và lịch, không tấn công trong chương này.
| Region ID | Vật dụng và chức năng |
|---|---|
| home.hero | giường/chăn (dọn, ngủ), bàn ghế, tập toán, bút, đèn bàn, ba lô, chai nước, bánh, tủ áo, cửa sổ |
| home.parents | giường đôi, tủ, ảnh gia đình, đèn; tham quan tự nguyện |
| home.sibling | bàn học, tập vẽ em (B), đồ chơi, hộp đồ chơi, giường |
| home.upstairs | cầu thang/lan can, phòng anh/chị, kệ sách, sách thực vật (C), ban công |
| home.living | sofa, TV, ảnh, bàn, đồng hồ, cửa chính |
| home.kitchen | bàn ăn, ghế, tủ lạnh, chén, bồn rửa, giỏ trái cây, nước dự phòng |
| home.lab | kính lúp cầm tay, kính hiển vi cố định, đèn soi, khay giấy, bàn ghép, sổ sao chép, kệ mẫu; không đặt thiết bị thu nhỏ ở đây |
| home.bath | lavabo, WC, vòi nước, gương; cống khóa |
| home.hall | kệ đèn pin, công tắc, cửa |
| yard.porch | sổ chăm cây (D), chỗ ngủ/bát nước chó, giỏ hái quả, xe/đồ làm vườn |
| yard.orchard | hai quả ổi chín có thể hái, cây khác và vật trang trí |
| yard.pond | ao, bờ khô, cầu/lối vòng, nhà chòi nhìn thấy từ xa |
| yard.root | gốc khế, hai rễ chữ V, hốc, phiến đá nhận giấy, thiết bị chỉ spawn ban đêm |
Mọi đồ tương tác có tên và prompt theo ngữ cảnh; đồ trang trí không giả vờ có chức năng. Ba/mẹ/anh chị em và chó có collider/animation phù hợp, không chặn cửa. Không mở khóa vùng ngoài vườn.
### Concept Art — Environment
![Concept Art — nhà, vườn và gốc khế](art/chapter-01/01-environment.png)
*Bốn góc tham khảo; bố trí và tọa độ thực lấy từ world graph, không lấy kích thước từ ảnh.*

## 4. Quest graph và thời lượng
Mục tiêu 5–10 phút chơi chủ động khi biết đường (budget 8 phút 30 giây chưa tính cinematic tùy chọn); người mới có thể 12–20 phút hoặc lâu hơn, không ép timeout. Thời lượng là target chưa đo.
| ID / budget | Điều kiện và hành động | Kết quả nhìn thấy / hook |
|---|---|---|
| C1.01 35s | New Game normal cạnh giường; dọn chăn, nhặt ba lô, bánh và nước | giường gọn, inventory mở; mẹ gọi từ bếp |
| C1.02 40s | nói mẹ; cất 2 đồ chơi cạnh bàn em vào hộp | em cảm ơn, lối bàn thoáng; mẹ nhờ giúp ba |
| C1.03 65s | nói ba ở hiên, lấy giỏ, hái 2 ổi ở cành thấp, giao giỏ mẹ | quả biến khỏi cành, giỏ xuất hiện trên bàn; mẹ nhắc học bài; hồi năng lượng bữa nhẹ |
| C1.04 40s | ngồi bàn, mở tập toán, tương tác góc giấy A | phát hiện nét nhỏ, nhật ký ghi câu hỏi, mục tiêu tìm kính |
| C1.05 45s | tới lab, lấy kính lúp, soi A rồi đặt tập dưới kính hiển vi, chỉnh nét | A rõ, ghi bản sao A và ba hình gợi ý B/C/D |
| C1.06 95s | tìm B/C/D theo hình; soi từng vật bằng kính lúp và sao chép, thứ tự tự do | 4/4 mảnh; không lấy mất tập/sách; trở lại bàn ghép |
| C1.07 45s | ghép 2×2, xoay mảnh; mở map zoom | bản đồ hoàn chỉnh, gốc khế là vùng chi tiết; mở mục tiêu tìm địa danh |
| C1.08 60s | gọi Bông ở hiên, đi qua ao/nhà chòi tới gốc khế; đặt giấy, soi hốc, chờ 3s, nhặt lại | Bông đánh hơi, không có phản hồi; nhật ký ghi thử lại sau; cậu về nhà |
| C1.09 35s | về bếp ăn tối, trở lại phòng, tương tác giường chuẩn bị ngủ; nhìn bản đồ | đêm, NPC ngủ; ký hiệu mới xuất hiện trên giấy |
| C1.10 50s | soi dấu mới, lấy đèn pin ở hành lang, bật đèn, quay lại gốc khế | thiết bị hiện trên đá, thẻ hướng dẫn có thể soi |
| C1.11 20s | nhặt vòng, đeo, đọc thẻ, chạm kích hoạt tại vùng trống | thu nhỏ liên tục, vật phẩm rời ở lại, lưu ending |
Tổng 530 giây = 8 phút 50 giây. Các bước trên là hành động thực, không thay bằng cutscene hoặc nút hoàn thành giả. Không buộc nhặt thêm đồ vô nghĩa để đủ phút. Side quest tùy chọn: đổ nước cho chó (+tin cậy, chó đến nhanh hơn), tưới chậu hoa (+quan sát cây), đọc sách thực vật (+gợi ý phân biệt khế/ổi). Không gate main. Nếu người chơi đã cất đồ hoặc hái quả đúng trước khi nhận quest, ghi nhận state thay vì bắt làm lại.
## 5. Manh mối và puzzle cụ thể
| ID | Nguồn cố định | Nội dung nhìn thấy | Vai trò |
|---|---|---|---|
| clue_A | góc dưới phải trang tập toán trên bàn cậu | mái nhà, hành lang, nửa đường viền; hình tập vẽ/sách lá/sổ tưới | góc trên trái, mở tìm B/C/D |
| clue_B | mép trang hình con bướm trong tập vẽ em | sân, hiên, đường nối từ nhà | góc trên phải |
| clue_C | trang hình lá khế trong sách thực vật kệ tầng trên | ao, nhà chòi, nửa đường cong | góc dưới trái |
| clue_D | mặt trong bìa sổ chăm cây ở hiên | gốc khế, rễ V, phiến đá, bàn tay đặt giấy | góc dưới phải |
| clue_N | ô trống cạnh gốc khế trên bản đồ đã mang về | trăng lưỡi liềm + đèn + mũi tên về gốc | chỉ xuất hiện sau lần đi ban ngày và bữa tối |
A bắt buộc dùng microscope: đặt tập vào khay, điều chỉnh focus slider đến vùng nét (ví dụ 45–65%), zoom 10×→40× (UI mô phỏng, không tuyên bố quang học thực). B/C/D dùng kính lúp 5×, di chuyển vùng soi hoặc chọn điểm nổi bật, nút Sao chép chỉ hiện khi đã nhìn rõ. Sau 20s gợi ý nhẹ; sau 45s chỉ vị trí, tùy chọn hỗ trợ lấy nét. Desktop chuột/scroll, touch drag/pinch và nút +/-; không bắt thao tác chính xác quá nhỏ.
Puzzle 4 ô, mảnh xoay 90°, cạnh khớp bằng hình và nét chứ không chỉ màu. Snap đúng, âm thanh giấy; sai không phạt, có reset, sau 30s hiện đường viền, sau 60s tùy chọn trợ giúp ghép. Hoàn thành sinh map giấy duy nhất. Map overview có nhà, sân, ao, ranh vườn, các ô chưa khám phá mờ; zoom vào root tile có đường đi, nhà chòi, rễ V và hốc, không tự hiện GPS player. Sau 45s lạc đường nhật ký nhắc mốc; hỗ trợ dẫn đường tùy chọn sau 90s. Chó đi theo người, chỉ đánh hơi ở gần đích, không tự giải toàn bộ puzzle.
Bản đồ ban ngày phải lưu snapshot hash/flag nội dung A–D; đêm thêm N, không xóa nét cũ. Người chơi thấy so sánh trước/sau. Lore nội bộ: cư dân tí hon chủ động để lại ký hiệu ở các bề mặt con người hay dùng; chưa tiết lộ cách họ viết thêm hay ai gửi. Không dùng chữ dịch sẵn của tiny; hình tượng đủ suy luận.
## 6. Inventory, energy và vật phẩm
| ID | Nguồn / số lượng | Dùng / hệ quả |
|---|---|---|
| backpack | ghế phòng cậu / 1 | mở 12 slot thường; đeo/tháo, không tiêu hao |
| water | bàn học / 1 chai 3 ngụm; bếp refill | +20 energy/ngụm |
| biscuit | bàn học / 2 | +15 mỗi bánh |
| toy_a,b | sàn phòng em | cất hộp, không vào túi lâu dài |
| basket | hiên / 1 | cầm tay chứa 2 quả |
| guava | cây ổi / 2 quest + 1 tùy chọn | giao mẹ 2 quả; quả tùy chọn ăn +12 |
| notebook_A | bàn học / 1 | mang tới lab rồi trả bàn sau sao chép |
| magnifier | lab / 1 | công cụ soi, giữ đến ending |
| microscope | lab cố định | không thể nhặt |
| clue_A–D | bản sao trong sổ | key item không mất, không chiếm slot |
| map_paper | bàn ghép / 1 | mở map, đặt lên đá, nhặt lại |
| flashlight | kệ hành lang / 1 | bật/tắt, pin đủ cả đêm, không softlock |
| wrist_device | đá gốc khế ban đêm / 1 | đeo, kích hoạt lần đầu; chưa có nút lớn lại |
| instruction_card | cạnh vòng | soi hình hướng dẫn; giữ nguyên cỡ khi shrink |
Energy 100 ban đầu. Đi bộ miễn phí; chạy -0.5/s, dọn giường -2, cất đồ -1/món, hái -3/quả. Ăn tối +40, nghỉ ghế +5/s, nước/bánh dùng được qua inventory; clamp 0–100. Dưới 15 giảm sprint, 0 vẫn đi và tương tác. Không chết, không đói bắt buộc, không bán đồ. Quest fruit không được ăn trước giao; nếu thất lạc giỏ có thể lấy lại ở hiên. Key items không thể vứt tùy tiện, map chỉ đặt ở anchor hợp lệ. Full inventory không cản clue/key items; đồ thường có thể đặt ở bề mặt an toàn. Mọi giao nhận idempotent, không nhân đôi qua load.
### Concept Art — Items
![Concept Art — vật dụng và manh mối](art/chapter-01/03-items.png)
*Map có trăng là biến thể đêm. Ký hiệu thực tế theo §5; vòng tay chỉ xuất hiện tại đá gốc khế ban đêm. Bảng vật dụng không định nghĩa lại inventory.*

## 7. Thời gian và NPC
Đồng hồ normal riêng, không đổi tỷ lệ thời gian tiny trong MASTER. Dùng thời gian kể chuyện có mốc, không bắt chờ thời gian thật: bắt đầu 07:00; khi xong việc nhà tiến tới 09:00; lúc học 10:00; ghép map 14:00; lần tìm cây 16:00; về ăn tối 18:30; chuẩn bị ngủ 21:30; đêm tìm thiết bị 22:00. Giữa mốc, đồng hồ tiến 1 phút game/5 giây chơi, clamp trước mốc tiếp theo; khi hoàn thành quest blend ánh sáng 3–5s, có caption thời gian nếu nhảy nhiều giờ. Pause/menu/inspection không chạy đồng hồ. Không tự sang đêm khi chưa xong lượt ban ngày. Không đợi NPC đến giờ mới giao được quest.
Ba: sáng hiên/vườn, trưa khách, tối bàn ăn, đêm phòng ngủ. Mẹ: sáng bếp, trưa sinh hoạt, tối bàn ăn, đêm phòng ngủ. Anh/chị: lầu đọc sách, tối ăn, đêm ngủ. Em: phòng vẽ/chơi, tối ăn, đêm ngủ. Bông: hiên, theo cậu khi gọi, đánh hơi root, về hiên sau lần tìm đầu, ngủ đêm. NPC đi theo đường nav, khi đổi lịch đang tương tác thì hoàn tất hội thoại rồi mới đi. Cửa không khóa người chơi bên trong. Đêm không có stealth fail hay bị ba mẹ bắt; chỉ tạo không khí yên tĩnh.
### Concept Art — Characters
![Concept Art — Cute, Adventure, gia đình và Bông](art/chapter-01/02-characters.png)
*Hai lựa chọn cùng gameplay; nhân vật gia đình và chó chưa phải model có rig.*

## 8. Dialogue và HUD
Mẹ: “Con dọn giường rồi xuống nhé. Giúp mẹ cất đồ chơi của em nữa.” / “Ba đang ngoài hiên, con mang giỏ ổi vào giúp mẹ.” / “Cảm ơn con. Ăn chút gì rồi học bài nhé.”
Ba: “Hai quả ổi chín ở cành thấp kia. Con hái bỏ vào giỏ nhé.”
Em: “Anh cất giúp em với! Anh xem tập vẽ của em cũng được.”
Cậu lúc thấy A: “Nhỏ quá... đây đâu phải nét chữ của mình.” Lab: “Có hình ngôi nhà. Ba hình kia giống đồ trong nhà mình.”
Ghép: “Đây là sân nhà mình! Cái cây cạnh ao... hình như là cây khế.”
Root ngày: “Không có gì cả. Bông, về thôi.”
Đêm: “Khoan... lúc chiều đâu có hình mặt trăng này?” / “Có ai muốn mình quay lại sao?”
Vòng: “Đeo vào... chạm nút... đứng yên? Thử xem.” Sau shrink: “Ơ... đèn pin của mình... sao lớn thế?”
HUD chỉ một mục tiêu chính hiện tại, substep rõ (0/2 quả, 1/4 clue), energy, icon túi, đồng hồ. Nhật ký lưu lý do/hành động/kết quả/hook. Hướng dẫn WASD/mũi tên, kéo camera, E tương tác, nút touch tương đương; giữ binding thực của game sau audit, không ghi đè nếu khác. Hint theo ngữ cảnh, có thể tắt.
## 9. Transformation và ending contract
Kích hoạt chỉ khi C1.10 hoàn tất, vòng đã đeo, vùng đá có clearance; không cho kích hoạt từ xa. Zoom khoảng 2s theo DESIGN-SCALE, giữ world anchor/yaw, blend camera và collision, không đổi map. Chỉ actor, quần áo đang mặc và vòng đang đeo scale 1:100; không scale backpack, contents, kính, giấy, đèn, chó, môi trường. Trước tween detach ba lô và đồ cầm tay sang world item nodes, đặt ở anchor cạnh đá không xuyên vật, giữ ID và contents; đèn pin còn sáng nếu đang bật. Sau tween kiểm capsule/ground contact. Tiny inventory rỗng ngoại trừ thiết bị đeo; clue knowledge/journal vẫn còn, không đồng nghĩa mang giấy vật lý. Nếu animation bị gián đoạn/load, khôi phục snapshot trước hoặc commit trạng thái sau một lần, không nhân bản. Không cho bước vào hốc hoặc tự phóng lớn trước kết chương. Legacy save đã mở scale không bị khóa bởi chapter mới.
Ending cinematic 6 ảnh nguyên bản nhất quán với ngoại hình đã chọn, hoặc capture runtime có quyền; mỗi 5–7s, tổng 36–45s, pan/zoom nhẹ, fade, chữ tiếng Việt xuất hiện dần, không khóa đọc, skip/replay, reduced motion, nhạc có license. Không dùng ảnh web chưa xác minh quyền.
1. Sáng gia đình: “Mọi chuyện bắt đầu như một ngày bình thường.”
2. Tập vở và kính: “Những nét vẽ bé đến mức chẳng ai để ý đã khiến cậu dừng lại.”
3. Bốn mảnh bản đồ: “Từng mảnh ghép hé lộ một thế giới nằm ngay trong ngôi nhà quen thuộc.”
4. Cậu và Bông trước gốc khế: “Lần tìm kiếm đầu tiên không mang lại câu trả lời.”
5. Đèn pin, vòng tay trong đêm: “Nhưng khi cả nhà đã ngủ, một lời hẹn mới xuất hiện.”
6. Cậu tí hon bên đèn pin khổng lồ: “Chỉ trong một khoảnh khắc, mọi thứ quen thuộc trở thành một thế giới xa lạ.”
Title: “Chapter 01 — Bí ẩn dưới gốc cây · Hoàn thành”. Subtitle: “Ai đã để lại những dấu hiệu ấy?” Nút xem lại, về menu; tiếp tục Chapter 02 chỉ khi có bản chơi được, nếu chưa thì ghi “Còn tiếp”. Lưu trước cinematic và sau skip, không bắt replay khi load.
### Concept Art — Ending cinematic
![Concept Art — sáu khung kết chương](art/chapter-01/05-ending.png)
*Bảng hồi tưởng sáu khung cho Cute Explorer; đây là concept sheet, chưa phải sáu cinematic asset độc lập, chưa có phiên bản Adventure. Quy tắc scale 1:100, vật phẩm và anchor ở §9 thắng mọi sai lệch tỷ lệ minh họa.*

## 10. Mở hướng Chapter 02 — Ánh đèn trong lòng rễ (chỉ thiết kế)
Bắt đầu đúng anchor tiny đêm dưới gốc khế, không reset về hiên. Cậu thử gọi Bông nhưng giọng quá nhỏ; không tự lấy được đèn pin/ba lô. Cậu nhìn đốm sáng ở cửa hốc và nhận ra dấu trên bản đồ. Đi qua hốc vật lý hai chiều theo S01 R2, ánh sáng/âm thanh chuyển dần. Bên trong có dấu chân và đèn của Mộc; cậu học leo qua rễ, tìm nguồn sáng tiny, gặp cư dân đầu tiên và giúp thắp đèn vì họ đang tìm người đưa thư. Mộc nhận ra ký hiệu trên vòng, nhưng không giải thích toàn bộ nguồn gốc. Cậu hỏi cách trở lại kích thước cũ; Mộc nói cần tìm người hiểu thiết bị. Hook P00→P01 cứu người đưa thư; sau đó nối P02–P11, không thay lore đã có. Đồ normal còn nguyên ở đá, sáng hôm sau gia đình có thể nhận ra cậu vắng mặt; xử lý timeline normal/tiny trong thiết kế chương sau, không tự khẳng định gia đình đã trải qua nhiều giờ. Chưa triển khai Chapter 02.
## 11. Data contract và QA
State: chapter_id, quest_id, completed_ids, objective_counts, discovered_clue_ids, copied_clue_ids, map_layout, map_assembled, map_location, day_root_attempted, dinner_done, night_mark_seen, clock_phase/minute, energy, inventory/container IDs, item world transforms, NPC schedule, dog_follow, device_equipped, scale, actor transform/yaw, ending_seen, save_version. Autosave sau mỗi quest, trước/sau shrink; save atomic, migration không ghi đè slot cũ. Stable IDs dùng chung world graph. Load ở mọi mốc khôi phục đồ vật, NPC, giờ và objective. Không softlock khi hết energy, bỏ qua hint, đi sai đường, tìm clue khác thứ tự, đặt map, đóng puzzle, reload trước/sau shrink. Không cho lấy vòng ban ngày hoặc nhảy quest qua debug trong release.
Acceptance: chơi trắng từ phòng ngủ đến ending trên cùng hành trình; đo active time (không menu/cinematic) ít nhất 3 lượt biết đường, target 5–10 phút, ghi riêng người mới; test desktop và touch, đủ 4 clue, puzzle sai/đúng, ngày/đêm, chó, energy 0, full bag, save/reload từng gate, camera/collider, shrink item conservation, ending skip/replay, legacy P00–P11 và lối hốc hai chiều. Native headless + browser Pages đúng build + Safari iPhone thật riêng; ảnh Actual Gameplay đúng SHA, không dùng concept làm proof.
## 12. Bàn giao sản xuất
Chỉ tài liệu ở phiên này. Trước code đọc AGENTS, MASTER, ART-DIRECTION, PHASES, CURRENT, HANDOFF, DESIGN-SCALE, các skill QA và source hiện hữu; audit HEAD/PR/CI, đối chiếu prologue cũ. Tạo spec/plan/tasks theo constitution và template, không đổi CURRENT đang làm cho tới khi thống nhất tích hợp. C01.1 nhà/lịch; C01.2 chores/inventory; C01.3 clue/puzzle; C01.4 root ngày; C01.5 đêm; C01.6 shrink/ending; C01.7 integration/playtest. Mỗi phase playable, không mở rộng visual trước gate VB01, không bỏ F/V/Q, P12 hoãn. Không merge/deploy khi chưa được phép. Bước tiếp theo owner review tài liệu rồi lập spec sản xuất và audit khả năng tái sử dụng nhà/vườn hiện có.

## 13. Concept Art Chapter 01
Xem [gallery nguyên bản và ghi nguồn](art/chapter-01/README.md). Tất cả là Concept Art tạo mới dựa trên thiết kế này và Master; không phải Reference chưa rõ quyền hoặc Actual Gameplay. Chưa thay đổi Godot, UI, quest, gameplay, save hoặc release. Không dùng ảnh này làm bằng chứng VB01/V/Q.
