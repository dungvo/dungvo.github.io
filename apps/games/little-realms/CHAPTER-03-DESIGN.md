# Little Realms — Chapter 03: Con đường trở về
**Tài liệu sản xuất có spoiler — không đọc nếu muốn tự khám phá truyện.** Ngày 02/01/2027. Thiết kế, chưa triển khai gameplay.
[Bản truyện đầy đủ 17 cảnh](chronicles/chapter-03.md) · [Trang đọc](chronicles/chapter-03.html) · [Chuẩn kể chuyện](NARRATIVE-STYLE-GUIDE.md).

## Canon và continuity
- C03 bắt đầu tại làng Thanh Diệp/gốc khế cùng Mộc, mở rộng cảnh gặp ông Lâm ở cuối C02 (cảnh 1–3 là nhịp hồi chiếu/làm quen, không phải một lần thu nhỏ mới). Không teleport hoặc reset. Nhân vật tiny 17 mm sau thu nhỏ; giữ quy ước thời gian, world graph và đồ để lại ở C01.
- Quyết định mới ưu tiên cho **mạch truyện mới**: Prototype 01 thực tế chỉ Normal → Tiny. C02 từng mô tả hai chức năng và 5% năng lượng; đọc đó là mục tiêu của thiết kế chứ không phải khả năng hiện hữu. Chỗ gắn chức năng khôi phục còn thiếu linh kiện; sạc/hiệu chỉnh đơn thuần không đủ. Chỉ người vốn normal có thể khôi phục bản thể normal; cư dân tiny bản địa không thể lớn lên với công thức đó. Giữ C01–02 xuất bản và các bản lưu/release cũ nguyên trạng; không khóa legacy save.
- Ông Lâm là người nghiên cứu, phục dựng từ tài liệu tổ tiên, có trách nhiệm tìm người từ thế giới thường giúp bộ tộc. Ông đã để dấu cho nhiều thành viên gia đình, không biết cậu là cháu của người khách trước. Ông chỉ biết một số ký hiệu, chưa biết toàn bộ công thức, không bảo đảm thành công. Cậu phải hỏi chuyên gia khác.
- Không tiết lộ Micro World, danh tính hoặc hình ảnh nhận dạng người khách, không kể về tổ tiên như sự thật đầy đủ. Chỉ ghi lời kể truyền miệng, tin đồn tranh chấp xa, chưa xác minh người ngoài hay mục tiêu của họ.
- **Spoiler nội bộ:** người khách trước chính là ông nội. Những người ngoài khác có thể muốn thống trị nhiều vùng tiny ở các khu vườn khác nhau. Chỉ hé lộ qua nhiều chương: NPC nghe chuyện → vật chứng → nghi ngờ gia đình → khi có thể về normal, tìm đồ trong phòng ông → hồi tưởng những chuyện ông kể → đối chiếu độc lập; không khẳng định ông hiện ở đâu. Một nhà thông thái khác ở chương sau mới kể thêm về lịch sử và Micro, cũng có giới hạn. Chưa chốt lịch tiết lộ hay số nguyên liệu.
- Bản C02 đã có túi lá 8 ô, dây móc, đèn, cánh lá, bình nước, thức ăn và bản đồ. Giữ tất cả; balo Miên 6 ô là **balo đi đường mới** (trang bị lưng), túi Mộc vẫn là túi đeo bên hông. Không giảm dung lượng hay nhân bản item; có thể gửi đồ ở làng, chuyển từng món giữa hai túi. Điều chỉnh cách gắn trang bị sau playtest, không đổi C02.
- Cậu muốn về gia đình, nhận hỗ trợ đổi lại giúp trong khả năng; không tiên tri, không ép cứu cả thế giới. Mộc hỗ trợ chứ không hoàn thành nhiệm vụ thay.

## A. Bản đồ ngôi làng và trải nghiệm không gian
Ngôi làng là **Home Base** của nhiều chương, có thể trở về nghỉ ngơi, chế tạo, mua bán, nghiên cứu, gặp NPC. Nhà leaf roof/gỗ/hốc cây, cầu nối nhiều cao độ, máng nước thật, đèn hạt, mùi gỗ/lá được chuyển thành âm thanh/ánh sáng/particle tinh tế, đường vân rễ như vách núi, mái nhà normal nhìn qua tán. NPC đồng cỡ tiny theo master, sinh vật kích thước theo loài. Buổi sáng làm việc, chiều trao đổi/về làng, tối thắp đèn nghỉ. Không ép NPC biến mất nếu người chơi cần quest; họ có chỗ chờ hoặc lịch gặp lại.
| Khu vực | Mốc và lối đi | Tương tác |
|---|---|---|
| village.square | trung tâm quảng trường, đèn hạt | hỏi đường, gặp Mộc |
| village.lab | cuối làng, gió quay thiết bị, cầu từ quảng trường | kính soi, bàn bản vẽ, hộp tài liệu, nghiên cứu |
| village.homes | phố nhà lá, cầu nối | quan sát sinh hoạt, trò chơi trẻ em |
| village.tailor | gần chợ | sợi cỏ, bàn may, nhận balo |
| village.training | phía sau làng, rễ bao quanh | hình nộm, hạt treo, khiên; đường thoát |
| village.herbs | đất ẩm cạnh khu trồng | phân loại, bảo quản, dùng thuốc game |
| village.waterwheel | bờ nước, vòng đường từ quảng trường | thấy lưu lượng giảm, điểm Hạ |
| village.gate | cuối đường main, dấu khắc | đi ra/về không teleport |
| trail.leaf_bridge | qua cổng, rêu/cỏ/sỏi | qua lá cong, dây/lối an toàn |
| trail.beetle | lá khô, đá và khe cỏ | quan sát, chờ hoặc lách; không bắt giết |
| trail.aqueduct | nghe tiếng nước | giữ máng, chèn cành, buộc dây; thấy nước đổi hướng |
Sơ đồ: nhà nghiên cứu ↔ quảng trường ↔ khu dân cư/chợ; quảng trường ↔ Miên ↔ vườn thảo dược; quảng trường ↔ sân Thạch ↔ cổng; quảng trường ↔ bánh xe nước; cổng ↔ cầu lá ↔ khe bọ ↔ máng nước. Mọi tuyến có mốc nhìn và lối về hai chiều; giữ khóa thế giới cũ. Tọa độ lấy world graph sau audit; không tự đổi DESIGN-SCALE.

![Concept art — làng, nghiên cứu, tập luyện, balo, bọ và máng nước](art/chapter-03/scenes.webp)

## B. Hệ thống vật phẩm
| Item | Nguồn | Loại và công dụng |
|---|---|---|
| Scale Device – Prototype 01 | C01 | đeo cổ tay riêng; Normal → Tiny hoạt động, Tiny → Normal chưa chế tạo; không phải skill |
| Bản thiết kế cổ | ông Lâm | quest/knowledge; xem các ký hiệu đã xác định, ghi chú và đối chiếu mẫu; không chiếm ô balo |
| Balo lá – Leaf Backpack | Miên, giúp lấy sợi cỏ khô | Equipment lưng 6 ô, nâng cấp sau qua vật liệu/thợ; túi lá 8 ô C02 giữ riêng |
| Kiếm gỗ | Thạch | Equipment tay chính; tấn công cơ bản/hình nộm; không đủ đối phó sinh vật lớn |
| Khiên gỗ | Thạch | Equipment tay phụ; phòng thủ giảm sát thương; có giới hạn |
| Dây thừng | giữ dây C02, thêm dây buộc tại làng | Material/tool, leo ở anchor hợp lệ, cố định cầu/máng; không tiêu mất dây móc duy nhất |
| Sợi cỏ khô | vùng trồng | Material; phân biệt cỏ xanh/khô; Miên dùng may dây đeo |
| Lá thuốc | Lá | Consumable hồi phục cơ bản, không phải hướng dẫn y tế ngoài đời |
| Bình nước vỏ hạt | giữ từ C02, refill làng | Consumable/tool; nước hỗ trợ sinh tồn, không hardlock |
| Nhật ký + bút | Phong | Knowledge; vẽ bản đồ, lưu người gặp, manh mối và bản thiết kế; không chiếm ô |
| Mảnh đá lạ | thợ sửa máng | Quest Item vật mẫu xanh nhạt, chưa xác định tác dụng; mang ông Lâm soi; không được bán/mất |
| Đèn hạt, cánh lá, dây móc, thức ăn, bản đồ | C02 | giữ nguyên công dụng và state |
Equipment vào vị trí riêng; consumable có thể tiêu hao; material dùng chế tạo, sửa chữa, trao đổi; quest item bảo vệ không bán; knowledge lưu nhật ký. Sợi/dây đa dụng. Khi balo đầy, có lưu kho/đặt đồ có thể nhặt lại và đường thay thế, không softlock. Khi nhận lại không nhân đôi.

![Concept art — bộ chín vật phẩm](art/chapter-03/items.webp)

## C. Skill tree
Survival (nền tảng) → ba nhánh; học qua thực hành và NPC, không tự mở khi level.
| Combat — Thạch | Exploration — Phong/Mộc | Crafting — Miên/Lá |
|---|---|---|
| Tấn công mục tiêu | Quan sát | Phân loại vật liệu |
| Né tránh | Định hướng | Bảo quản |
| Phòng thủ | Thu thập | Sửa chữa |
| Rút lui | Leo trèo | Dùng thuốc |
| Nâng cao: chưa mở | Nâng cao: chưa mở | Nâng cao: chưa mở |
Giữ toàn bộ kỹ năng C02 (leo, bám mép, chế tạo, quan sát, dây, lượn, định hướng, sinh tồn); không dạy lại như chưa biết. Chương này củng cố chúng, mở combat cơ bản, thao tác bảo quản/nhật ký và sửa chữa. Sinh vật không mặc định thù địch. Tập tính, nhận biết chuyển động/âm, cảnh giác, trở về bình thường. Thạch dạy trang bị, đánh hình nộm, né hạt, phòng thủ, quan sát thời điểm và rút lui; thực hành an toàn, có retry/assist. Không ép đánh bọ.

## D. Tiến trình gameplay Chapter 03
| Giai đoạn | Thời lượng mục tiêu | Quest, nguyên nhân → hành động → hệ quả |
|---|---:|---|
| Khám phá ngôi làng | 10 phút | C3.01 gặp các cư dân/Mộc → quan sát đường/làng, ghi mốc |
| Gặp người nghiên cứu | 10 phút | C3.02 muốn trở về → hỏi ông Lâm, xem bản vẽ, biết giới hạn; nhận quest dài hạn |
| Làm quen NPC | 10 phút | C3.03 cần học sinh tồn → gặp Miên/Lá/Phong, biết chuyên môn và nhà |
| Học chiến đấu | 10 phút | C3.04 nguy hiểm ngoài làng → thực hành Thạch → nhận kiếm/khiên, học né/thủ/rút lui |
| Thu thập và chế tạo | 10 phút | C3.05 cần balo → chọn sợi khô, mang Miên → nhận balo; C3.06 phân loại ở vườn Lá + nhật ký Phong |
| Khám phá ngoài làng | 15 phút | C3.07 cần áp dụng → qua cầu lá, tránh bọ, sửa máng → dòng nước được chỉnh hướng cục bộ |
| Phát hiện manh mối | 5 phút | C3.08 thử so mẫu, về ông Lâm → mẫu chưa xác định, nhật ký ghi gặp Hạ |
| **Tổng** | **70 phút** | dự kiến, chưa đo; khám phá tự do không giới hạn |
Quest dài hạn: Con đường trở về — bản thiết kế không đủ, nguồn tinh thể có thể ở hang nước; cần hỏi Hạ, tìm mẫu nguyên vẹn, kiểm định rồi mới nghiên cứu. Không tự đặt đủ số vật liệu. Hook C04: dòng nước yếu, người quản lý biết đường (chưa chốt kết quả C04).

### Design contracts và acceptance
- Bắt đầu từ save tiny cuối C02, lối hai chiều, Mộc chờ tại mốc an toàn. Save sau từng quan sát/quest/nhận đồ, thưởng idempotent, về làng được, không gate thời gian cứng. Mở lại phải giữ tất cả item, skill, hướng, scale, world state.
- Không unlock lớn ở bất kỳ cảnh C03; không gợi ý Micro trong UI/quest/ảnh. Không xác nhận mẫu là tinh thể trước kiểm định. Không reveal ông nội hay tên kẻ đối địch trong nội dung người đọc.
- Hành động thực thay vì nút hoàn thành giả; thử bàn phím/chạm, thất bại phục hồi, túi đầy, mất dây, bỏ dở, đi ngược, NPC chờ, lưu/tải, cả mode Cute/Adventure, legacy regression.
- Không tạo HTML game thay Godot, không sửa gameplay trong phiên docs này. Các số liệu là mục tiêu thiết kế. Concept art không phải gameplay; bản đồ là bố trí đề xuất, không phải tọa độ đã dựng.
