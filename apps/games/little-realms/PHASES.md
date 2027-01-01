# Little Realms • Kế hoạch phát hành từng phần
27/12/2026 · Kế hoạch đề xuất, chưa phải danh sách tính năng đã phát hành.

[Bản chơi 008](https://dungvo.github.io/apps/games/little-realms/?v=db153a37) · [Bàn giao](HANDOFF.md) · [Việc đầu tiên](specs/009-first-trail/tasks.md) · [Mẫu nghiệm thu](handoffs/TEMPLATE.md)

**Mỗi phase thêm một hành trình có thể tự chơi từ đầu đến cuối.** Người nghiệm thu mở một liên kết trên điện thoại và có thể vào thẳng cảnh mới. Không cần cài Godot, chạy lệnh, đăng nhập ChatGPT hoặc chơi lại các chương cũ. Ngoài lối thử nhanh phải kiểm tra cả lối vào từ bản lưu thật.

## Ưu tiên mới 01/01/2027 — Foundation & Visual 2.0
Master: [MASTER-SPEC.md](MASTER-SPEC.md). P00–P11 và lịch sử bên dưới giữ nguyên. **P12 tạm hoãn**, chỉ mở sau Q01 và nghiệm thu. Trước khi hoàn thành F01/F02, không thêm map mới. Mỗi dòng cần release riêng, regression, browser và handoff.
| Phase | Deliverable | Trạng thái |
|---|---|---|
| [VB01](VISUAL-BENCHMARK.md) | Ưu tiên thử hình ảnh độc lập 10 × 10 m song song F01/F02. Chưa mở map chính | [r4 · Cute qua cầu](https://dungvo.github.io/apps/games/little-realms/releases/vb01-r4/) · [hướng dẫn](handoffs/VB01-guide.md) · [bàn giao](handoffs/VB01.md) · Đang làm |
| F01 | Movement: stride/contact, walk–run–stop, tốc độ camera hợp thân | Candidate r1 đã deploy; headless 12/12, browser gate mở |
| F02 | Camera + physics: occlusion, sweep và collider | Prototype nhánh riêng; chờ F01 gate |
| F03 | Scale NPC và thế giới | Kế hoạch |
| F04 | Seamless entrance tự động hai chiều | Kế hoạch |
| F05 | Connected world graph và lối đi thật | Kế hoạch |
| V01 | Hai mode nhân vật | Kế hoạch |
| V02 | Rig/animation/biểu cảm | Kế hoạch |
| V03 | Living garden PBR/geometry | Kế hoạch |
| V04 | Root tunnel/cave | Kế hoạch |
| V05 | Miniature village | Kế hoạch |
| V06 | Ánh sáng/nước/thời tiết/âm thanh | Kế hoạch |
| V07 | Tích hợp vertical slice | Kế hoạch |
| Q01 | Performance + QA + iPhone thực; owner gate | Kế hoạch |

## Narrative, Traversal, Cosmic Micro & Terrain — bổ sung 01/01/2027
[Story Design](STORY-DESIGN.md) · [Traversal](DESIGN-TRAVERSAL.md) · [Micro Transition](DESIGN-MICRO-TRANSITION.md) · [Terrain3D](DESIGN-TERRAIN3D.md).
S01/S02/S03 và TD01/Z01/T01 bổ sung gate cho roadmap F/V/Q, không thay hoặc tuyên bố hoàn thành P00–P11. Khi F01/F02 chưa qua gate, chỉ thiết kế/prototype isolated; giữ bản chơi ổn định.
| Phase/gate | Kết quả chơi được cần đạt | Phụ thuộc |
|---|---|---|
| S01 | Prologue normal → tình cờ vào phòng nghiên cứu → nhận Lăng Kính và tín hiệu → vào P00 bằng lối thật | F01/F02 với F03/F04, F05 |
| S02 | Chuỗi nguyên nhân–kết quả P00–P07 qua quest/world graph, nhiệm vụ và lối đi có mục đích | S01, F05 |
| TD01 | Đi nhanh bằng phương tiện/mount đã mở, trước hết một tuyến vườn thật có kiểm thử | F01/F02, F03; kết hợp P04/P06/P08 |
| Z01 | Zoom tiny↔micro kiểu vũ trụ, giữ anchor, vật chủ và trạng thái, P09 thử trước | F03/F04, S02, P09 |
| T01 | Terrain3D mảnh vườn Native + benchmark Web hoặc bake fallback minh bạch | F01/F02/F03, trước V03 |
| S03 | P08–P11 có nguyên nhân, hệ quả và kết V1, vẫn giữ bí ẩn/khóa phần sau | S02, TD01, Z01 |
| V07/Q01 | Vertical slice, narrative/quest graph từ save trắng, travel, micro và terrain; hồi quy toàn bộ bản cũ, nghiệm thu | Tất cả các gate trên |

## Chơi liền mạch

[Hành trình P00–P06](https://dungvo.github.io/apps/games/little-realms/story/?p=0) · [Vườn sau mưa](https://dungvo.github.io/apps/games/little-realms/story/?p=4) · [Đến làng](https://dungvo.github.io/apps/games/little-realms/story/?p=5) · [Lên tán lá](https://dungvo.github.io/apps/games/little-realms/story/?p=6)

Người chơi đi tiếp ngay từ đoạn kết và mở Hành trình để chọn chặng, xem mốc và kỷ vật. Các bản cũ còn dùng để thử riêng và có lối sang bản chung. Khi mở phần mới, nối thẳng vào chặng trước và kiểm tra cả một lượt liên tục. P07 sẽ bổ sung kết chương và lựa chọn của người chơi.

## Định hướng giữ xuyên suốt
Ưu tiên cuộc sống tí hon, khám phá và tình bạn. Dự kiến 75% tí hon, 10% người, 15% vi mô. Người thường không bay bằng lá. Tí hon chỉ lượn khi có độ cao và gió. Vi mô dùng phương tiện riêng. Chuyển tỉ lệ theo cùng vật chủ. Thay đổi ở vườn phải có dấu vết khi trở lại. Mỗi nơi có mốc nhìn, đường đến, cách quay về. Chặn bằng vật thể nhìn thấy, không dùng rìa vô hình. Không ép chiến đấu.

Bản 008 giữ chế độ khám phá nối vòng. Trong cốt truyện mới, khu vườn người lớn có giới hạn tự nhiên. Không bê nguyên vòng lặp cảnh vào vườn thật. Giữ nhịp một ngày tí hon bằng 5 giây ngoài vườn trong 240 giây chơi ở tầm nhỏ. Cỡ 5 mm là giả thuyết thử ở P02, chưa thay bản lưu 34 mm. Các con số về số bộ lạc và tổng giờ chơi là mục tiêu dài hạn.

## Trạng thái
- **Đang làm** khi còn thiếu đường chơi hoặc còn lỗi chặn. Mỗi phiên kết thúc ghi việc dở và cách tái hiện.
- **Sẵn sàng nghiệm thu** khi bản mới đã phát hành riêng, đã chơi qua URL thật và có bàn giao. Gửi chủ game liên kết, ba thao tác, kết quả mong đợi và vấn đề còn lại.
- **Đạt** khi có kết quả nghiệm thu khớp phiên bản. Ghi rõ người thử, máy và bằng chứng. Phân biệt kết quả kỹ thuật với xác nhận của chủ game. Không tự ghi chủ game đã duyệt. Nếu có lỗi chặn, mở lại phase, sửa và kiểm tra lại trước khi chuyển.
- Chỉ thay bản ổn định khi đã được phép phát hành. Không để phiên sau bắt đầu bằng suy đoán. Nếu phần việc quá lớn, tách thành các bản nhỏ và áp dụng cùng điều kiện bàn giao cho từng bản.

## Lộ trình 13 phase
Thời gian dưới đây là thời gian cho lượt nghiệm thu nhanh, không phải ước lượng công phát triển. Thứ tự ưu tiên từ P00 đến P07. Các phase sau được điều chỉnh theo kết quả chơi thực tế.

### P00 · Ba dấu chân sau mưa · 3–5 phút
**Làm** sửa khởi động Godot Web và dựng một đoạn chơi tí hon có điểm đầu, điểm cuối.  
**Thử** từ hiên theo hai dấu chân → đóng rồi mở lại → tìm dấu thứ ba, mang đèn về hiên.  
**Đạt khi** mở lại đúng mốc, thấy lời nhắn của Mộc, nhận đèn một lần và có thể chơi lại sạch. Thử cả máy thiếu WebGL để kiểm tra đường lui. [Chi tiết](specs/009-first-trail/spec.md).

### P01 · Người đưa thư mắc kẹt · 5 phút
**Làm** đi, chạy, nhảy, bám rễ, leo thấp, camera gần/xa/nâng cao và cứu hộ khi ngã.  
**Thử** nhìn lên rễ → trèo lấy túi thư → xuống bằng lối khác và trả túi.  
**Đạt khi** nhân vật nhìn rõ khi sát cây, không xuyên đất, trượt chân vẫn thử lại được. Dùng được cần chạm và vuốt nhìn đồng thời. Người đưa thư tặng dây đeo.

### P02 · Chiếc lá rách đôi · 5–8 phút
**Làm** một góc vườn có lá, đất và nước. Ghi điểm trên vật chủ, hướng nhìn và khoảng trống khi lớn lên.  
**Thử** đánh dấu lá ở tầm người → thu nhỏ tìm mảnh bản đồ bên vết rách → di chuyển lá, thu lại và tìm dấu.  
**Đạt khi** dấu đi cùng lá, đất vẫn là đất và nước vẫn là nước. Lớn lên trong hốc phải thấy lối thoát. Không có nút bay ở tầm người.

### P03 · Băng qua sân gạch · 8 phút
**Làm** rừng cỏ, sân trống, gốc cây, đường râm, gió và mốc trú chân. Tải cảnh quanh nhân vật.  
**Thử** giao thư từ bãi cỏ qua sân → đi đường râm hoặc chờ gió dịu → tìm đường về.  
**Đạt khi** cả hai cách tới được đích, cỏ nghiêng báo gió, không chặn giữa nền trống. Đi qua ranh giới vùng và tải lại vẫn nhận ra đường cũ.

### P04 · Sợi chỉ bắc qua vực · 8–10 phút
**Làm** balo, dụng cụ, vật liệu, trang bị, kỹ năng và công trình.  
**Thử** gặp khe lá → về hiên lấy chỉ, căng giữa hai cuống → thu nhỏ, bện đai và trượt qua khe.  
**Đạt khi** tháo chỉ làm mất cầu nhưng còn kỹ năng. Balo đầy có thể gửi đồ, không mất vật phẩm nhiệm vụ. Lưu khi đang đeo đai rồi mở lại.

### P05 · Đèn làng Thanh Diệp · 10 phút
**Làm** làng đầu tiên, nhà, kho, ba cư dân có mục đích riêng, trao đổi và trạng thái tin cậy.  
**Thử** gặp Mộc → tìm dầu đèn bằng trao đổi hoặc thu nhặt → thắp đèn làng.  
**Đạt khi** đèn sáng thật, lời thoại đổi, kho ghi đúng giao dịch. Vào làng với dầu có sẵn cũng hoàn thành được.

### P06 · Giải cứu trên tán lá · 10 phút
**Làm** Mộc đồng hành, kỹ năng lượn, móc gai dùng để cứu hộ và tự vệ, phản ứng theo hành động.  
**Thử** tìm người mắc kẹt → dùng dây cứu hoặc ghép lá đón gió → cùng trở về làng.  
**Đạt khi** mỗi nhánh có phản ứng khác, Mộc không bị bỏ kẹt và kỹ năng chỉ trao một lần. Hoàn thành được mà không tấn công.

### P07 · Ngọn đèn trở về · 15 phút thử nhanh, 30–45 phút chơi liền
**Làm** nối P00–P06 thành chương một có mở đầu và kết thúc. Để người chơi quyết định có tiết lộ thân phận với Mộc.  
**Thử** bắt đầu từ bản lưu trắng → giải cứu → xem cảnh cả làng đón người về và mở lại sau đoạn kết.  
**Đạt khi** không cần chế độ nhà phát triển, hai lựa chọn được ghi nhớ, có thể tiếp tục khám phá sau kết chương. Bắt buộc kiểm tra thêm một lượt nguyên chương.

### P08 · Đường tới bến sen · 10–15 phút
**Làm** một tuyến thủy, một tuyến trên cành, bộ lạc nước và Lam. Thêm các vùng tiếp theo bằng những chuyến riêng.  
**Thử** gặp dòng nước → đi bè hoặc dùng cầu dây từ P04 → cứu thuyền và học bơi.  
**Đạt khi** Lam nhận ra cách người chơi đã đến, có thể quay về bằng kỹ năng mới. Không phải học lại đai trượt.

### P09 · Vì sao cổ thụ héo? · 12–15 phút
**Làm** mở vi mô qua điều tra. Một khoang mạch cây, tàu, bến và cộng đồng đầu tiên.  
**Thử** nhìn lá héo ở tầm người → cùng Nhiên lần theo nhánh khô ở tầm nhỏ → vào vi mô, khơi thông dòng chảy và trở ra.  
**Đạt khi** đúng nhánh cây có nước lại, làng đổi sinh hoạt, chồi xuất hiện sau thời gian đã báo. Tải lại giữa ba tỉ lệ không làm đảo ngược kết quả. Chuyến bay có đường về.

### P10 · Mùa các thế giới gặp nhau · 10–15 phút
**Làm** thêm cộng đồng bằng dữ liệu có mã ổn định. Biến cố giọt nước rơi, lịch hai thế giới và hậu quả có thể theo dấu.  
**Thử** đặt đĩa hứng hoặc để giọt xuống hồ → theo tín hiệu tìm lại cảng → gặp cùng hoa tiêu.  
**Đạt khi** hai vị trí có lịch sử khác nhau. Lưu trước, sau lúc rơi không sinh hai cảng. Thêm một bộ lạc không làm mất kỹ năng cũ. Không phạt người đóng game.

### P11 · Bí mật sau cổng rừng · 10–15 phút
**Làm** mở thêm tuyến người thường, điều tra nhật ký của ông, dùng công cụ đời thường và tạo bóng lên vườn.  
**Thử** tìm gương ở hiên → chỉnh ánh sáng → trở lại tầm nhỏ đọc dấu đường và nhận thư.  
**Đạt khi** hướng gương có hệ quả, vẫn chơi tiếp được nếu chọn sai. Mở đường ra rừng là mốc mở rộng sau V1.

### P12 · Hai nhà thám hiểm (TẠM HOÃN) · 15 phút trên hai máy
**Làm** thử hợp tác riêng sau V1, mời bạn, quyền của chủ vườn, đồng bộ vật chủ và khôi phục kết nối.  
**Thử** gặp nhau ở tầm người → một người đỡ lá, người kia thu nhỏ tìm tín hiệu → ngắt kết nối rồi vào lại.  
**Đạt khi** cùng thấy đúng trạng thái lá, khách không phá được vườn khi chưa có quyền, không nhân đôi đồ. Bản offline vẫn chơi được khi máy chủ không hoạt động.

## Kiểm tra chung trước khi bàn giao
1. Chốt phạm vi trong spec, plan, tasks. Giữ đường dẫn bản ổn định. Tạo bản thử riêng theo phiên bản, ví dụ thư mục releases/p00-r1/. Chỉ dùng URL có thật sau khi triển khai. In mã bản trên màn hình. Không dùng tham số URL thay cho việc lưu bản cũ.
2. Mở URL từ phiên mới, không cần đăng nhập. Thử điều khiển, camera, tạm dừng và trở về. Thử thao tác sai, phục hồi, lưu giữa đường, mở lại, hoàn thành, chơi lại. Kiểm tra bằng chuột/phím và cảm ứng. Ghi riêng giả lập và điện thoại thật. Ưu tiên Safari iPhone 13 mini nằm ngang. Chưa thử máy thật thì ghi rõ, không tuyên bố đạt trên máy đó.
3. Kiểm tra luồng cũ và bản lưu trước. Sao lưu trước khi chuyển đổi định dạng. Ô thử nhanh tách riêng. Lỗi không mở, màn hình đen, mất điều khiển, kẹt nhiệm vụ, mất lưu hoặc mất đường về đều chặn bàn giao hoàn tất.
4. Đính kèm bằng chứng theo phiên bản. Nếu chưa deploy được thì ghi Đang làm và đường dẫn ổn định cũ. Khi hỏng, chuyển lối vào về bản đã kiểm chứng, giữ bản lưu và phát hành bản sửa mới. Không hoàn tác công việc khác trong repo.
5. Sao chép mẫu thành handoffs/Pxx.md, cập nhật HANDOFF.md và tasks. Chạy node specs/session.cjs rồi node specs/review.cjs Pxx. Lệnh thứ hai chỉ kiểm tra hồ sơ. Ghi nhận xét của chủ game đúng nguyên văn khi có. Nếu đổi mã sau kiểm thử phải ghi phiên bản mới và thử lại.
6. Bàn giao cho người chơi gồm link trực tiếp, phiên bản, mục tiêu mới, cách thử trong ba bước, kết quả cần thấy, lỗi còn lại và link quay lui. Bàn giao cho agent thêm SHA, PR, CI, nguồn lưu, thay đổi dữ liệu và bước đầu tiên phiên sau.

## Điều chỉnh theo phản hồi 27/12/2026
Ưu tiên mở vườn ở P04 r2 trước kết chương. Các chặng kể chuyện cần đi được từ khu vườn. Lối qua nước có thể bỏ qua nhiệm vụ bện dây. Tiếp tục dùng [quy tắc zoom hai chiều](DESIGN-SCALE.md) cho các vùng mới.

## Nhà của nhân vật • 017

[Đi từ sân trước](https://dungvo.github.io/apps/games/little-realms/story/?home=1) để khám phá ở cỡ người. Khu đất 40 × 50 m dùng chung nền chơi với khu vườn nhỏ. Giữ trục cổng, cửa trước, sảnh, cửa sau và vườn cam đi được hai chiều. Trên sơ đồ Nhà tôi, mốc 11 trở về vườn cũ.

## Những vương quốc sau hiên • 018

P04 r4 dành cho chuyến thám hiểm tự chọn. Mở [sân trước](https://dungvo.github.io/apps/games/little-realms/story/?home=1), chọn Phòng của bé rồi thu nhỏ. Tìm kim, giúp gia tộc kiến, vào ruột ổi, lặn ở ao hoa súng rồi kết bạn với chuồn chuồn. Sang nhà tắm, xem ổ khóa ở cuối cống. Giữ cổng và cống đóng cho đến khi có phần tìm chìa. Mục tiêu vẫn là vườn nhà. Cưỡi côn trùng và cá phụ thuộc vào nhiệm vụ từng vùng.

Từ đây, tỉ lệ của bản đồ chung tuân theo [quy tắc 1/100](DESIGN-SCALE.md). Mốc 13–17 trong Nhà tôi và các mốc cùng số trong Bản đồ là hai nhóm riêng. [Bản nhà r3](https://dungvo.github.io/apps/games/little-realms/releases/p04-r3/?home=1) dành cho đường quay lui.

## Đêm hội đom đóm • 019

P04 r5 mở nhánh tự chọn từ [sân ban đêm](https://dungvo.github.io/apps/games/little-realms/story/?night=1). Mốc 18 và 19 bên dưới sơ đồ Nhà tôi đưa tới Khế sao và Bến Mít. Giải cứu Đốm bằng trí nhớ, giúp kiến thợ thắp đèn bằng cách nhảy qua múi, trở lại ao xem hoa đăng và thử lướt sáng ở cỡ tí hon. Hai thử thách có thể chơi lại để lập kỷ lục. Giữ cửa sắt cuối cống đóng và giữ nguyên đường qua Xóm Lân Tinh. [Mở r4](https://dungvo.github.io/apps/games/little-realms/releases/p04-r4/?home=1) để chơi bản trước.

## Đàn kiến vượt lũ • 020

P04 r6 mở nhánh tự chọn từ [Trạm Kiến](https://dungvo.github.io/apps/games/little-realms/story/?ants=1) ở mốc 20 trong Nhà tôi. Bắt đầu bằng việc thu nhỏ bên cờ đỏ. Chọn một gia tộc, giải cứu hai kiến thợ trên hai bến lá và đẩy lùi Muỗi Chúa ở cổng làng. Tù và đưa cả đội về vườn, giúp người chơi ở Thành Kiến mốc 14. Thử lại với hai gia tộc khác để sưu tập đủ cờ. Khi rời trạm, trở về đúng luống củ mì. Cổng vườn và cống mốc 17 vẫn khóa. [Chơi Đêm hội ở r5](https://dungvo.github.io/apps/games/little-realms/releases/p04-r5/) để quay lại bản trước.

## Sổ tay nhà thám hiểm • 021

P04 r7 dùng chung giao diện với chín chặng truyện. Thử [sân nhà](https://dungvo.github.io/apps/games/little-realms/story/?home=1), ẩn điều khiển bằng khung ngắm, mở lại và chạm mốc 20 trong Nhà tôi. Có thể đổi chặng ở mục Hành trình. Mỗi chặng nhớ điểm dừng. [Về r6](https://dungvo.github.io/apps/games/little-realms/releases/p04-r6/) dùng dữ liệu dự phòng.

## Ngọn đèn trở về • 022

P07 r1 nối trực tiếp đoạn đoàn cứu hộ từ tán lá về làng. [Chơi riêng](https://dungvo.github.io/apps/games/little-realms/releases/p07-r1/) hoặc [mở chặng trên hành trình chính](https://dungvo.github.io/apps/games/little-realms/story/?p=7). Đưa Vân qua cổng, thắp ba đèn theo lời Vân rồi trả lời Mộc. Cách cứu Vân ở P06 thay đổi thứ tự đèn. Thả đèn để xem kết chương và đi đến bến sen. Có thể mở lại hoặc chơi lại để trả lời khác. Lời hẹn được nhắc ở chặng sau.

## Đường tới bến sen • 023

P08 r1 có [ô thử riêng](https://dungvo.github.io/apps/games/little-realms/releases/p08-r1/) và [chặng chính](https://dungvo.github.io/apps/games/little-realms/story/?p=8). Chèo bè hoặc leo cành rồi trượt dây. Đai đã bện được giữ lại. Mộc đưa đai dự phòng nếu người chơi vào thẳng. Tung dây cứu thuyền, gặp Lam và bơi về. Mỗi lượt có tám hạt sen để thử tay lái. Có thể dùng Bám vòng. Trở về Bến của Hạ để thử kỹ năng bơi ở khe lá khi đang tí hon. Đường qua cống và guồng nước vẫn dùng được. Cổng ngoài và lối thoát nhà tắm vẫn khóa.

Cả hai chặng được đóng chung để nối cốt truyện. Mỗi bản thử cố định có tệp trò chơi và ô lưu riêng. Thời lượng trên lộ trình là mục tiêu phát triển. Hai chặng r1 có đường chơi rút gọn. P09 tiếp theo là điều tra nhánh cây héo cùng Nhiên.

### Cập nhật 29/12/2026 • P09 r1

[Cây vú sữa](https://dungvo.github.io/apps/games/little-realms/story/?p=9) · [Bản thử riêng](https://dungvo.github.io/apps/games/little-realms/releases/p09-r1/) · [P08 r1](https://dungvo.github.io/apps/games/little-realms/releases/p08-r1/)

Mốc 21 ở vườn sau nối với ngôi làng dưới rễ. Nhiên dẫn đi tìm hai dấu trước khi xuống bến. Trong mạch cây có ba van và sáu sao tùy chọn. Mở van rồi trở về để thấy làng thay đổi và chồi mới ở đúng nhánh. Bản r1 có dẫn đường và gợi ý nên có thể hoàn thành nhanh hơn mục tiêu 12–15 phút. Đợi người chơi nhận xét trên thiết bị thật. Hướng tiếp theo là P10, theo dấu một giọt nước qua hai thế giới.

## 025 • [Mùa các thế giới gặp nhau](handoffs/P10.md) · P10 r1 · 29/12/2026

[Mở từ sân](https://dungvo.github.io/apps/games/little-realms/story/?home=1) tại ao hoa súng hoặc [đi thẳng tới bến](https://dungvo.github.io/apps/games/little-realms/story/?p=10). Một cảng, hai lịch, hai nơi neo và lựa chọn về lời hứa với Miên. Bản phát hành tách ô chơi thử ở [p10-r1](https://dungvo.github.io/apps/games/little-realms/releases/p10-r1/). Chờ nhận xét trên thiết bị thật.

## 026 • [Bí mật sau cổng rừng](handoffs/P11.md) · P11 r1 · 29/12/2026

Từ Bến Trôi, qua hiên và soi chiếc gương đồng. [Chơi trong hành trình](https://dungvo.github.io/apps/games/little-realms/story/?p=11) · [Thử riêng](https://dungvo.github.io/apps/games/little-realms/releases/p11-r1/). Đọc nhật ký ở cỡ người và đến hòm thư ở cỡ 1/100. Cổng và cống tiếp tục khóa. Chú ý kiểm tra hai hướng lệch, thiết bị thật và cảm giác đi bộ trước khi đánh giá thời lượng.

## 027 · V1 Polish · 31/12/2026

Tạm hoãn P12. Ưu tiên ba lát cắt Polish 01 (góc máy và mặt đỡ), 02 (vật liệu vườn và ánh sáng), 03 (đặt chân vào mặt đất). Giữ bản chính P11 r1 làm ổn định. Thử riêng bằng ô lưu `lr.trial.polish.v1.r1`. Chỉ chuyển bản chính khi đã có ảnh render và nghiệm thu URL thật. [Spec](specs/027-v1-polish/spec.md) · [Handoff](handoffs/POLISH.md).
