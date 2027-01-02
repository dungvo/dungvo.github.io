# Little Realms — World Foundation & Visual 2.0 (Master Spec)
Ngày 01/01/2027. Quyết định ưu tiên sau phản hồi R5. Đây là yêu cầu và tiêu chí, không phải xác nhận đã triển khai.
## Tầm nhìn và tương thích
Game 3D khám phá, tình bạn, giải nhiệm vụ hơn chiến đấu; Godot/GDScript native (nguồn 4.8), Web runtime tương thích 4.4.1 hiện có, mobile-first, tiếng Việt. Giữ P00–P11, Story, R5 và các bản ổn định, save/kỹ năng, lịch hai thế giới (240 giây chơi tiny = 1 ngày tiny = 5 giây sân), tỉ trọng 75% tiny/10% normal/15% micro; giữ khóa cổng/cống, lối mở nhiệm vụ, các tuyến bay/lướt/bơi/leo hợp lệ. Không thay HTML bằng game giả 3D. P12 (co-op) hoãn đến khi Q01 được nghiệm thu. Không thêm vùng rộng trước khi nền tảng tốt.
## 14 vấn đề và acceptance
| ID | Phản hồi hoặc rủi ro đã ghi nhận | Gate |
|---|---|---|
| BUG-01 | Trượt chân, bước không khớp quãng đường | F01: đo displacement và stride, chân trụ không trượt đáng kể |
| BUG-02 | Một bước màn hình di chuyển quá xa | F01/F02: so quãng đường theo thân người và camera; không giật/teleport |
| BUG-03 | Đi/chạy chưa phân biệt thuyết phục | F01/V02: walk/run, tăng/giảm tốc, dừng, rẽ, chân tiếp đất |
| BUG-04 | Camera xuyên vật thể | F02: sweep/ray, clearance và occlusion |
| BUG-05 | Camera bị che kín khi nhỏ | F02: giữ nhân vật thấy được, kiểm tra sát tường, cỏ, mái |
| BUG-06 | Đi xuyên cửa hang, phải bấm nút | F04: cổng vật lý, qua ngưỡng đúng hướng tự vào, không bỏ khóa |
| BUG-07 | Chuyển cảnh đột ngột | F04: tiếp cận, bước qua cửa, đi hành lang, ánh sáng chuyển dần; backtrack |
| BUG-08 | NPC tiny lớn hơn người chơi | F03: NPC thường cùng cỡ, ngoại lệ sinh vật có chủ đích |
| BUG-09 | Xuyên vật cứng | F02: kiểm tra swept body và đặc điểm collider |
| BUG-10 | Chưa chạm đã bị chặn | F02: collider khớp mesh theo chiều cao, tránh vùng giả cản |
| BUG-11 | Map rời rạc | F05: liên kết hai chiều, anchor và save thống nhất |
| BUG-12 | Nhân vật cứng và thô | V01/V02: hai model 3D có rig và biểu cảm |
| BUG-13 | Mặt cháy sáng | V01/V06: vật liệu da, exposure/lighting kiểm tra nhiều góc |
| BUG-14 | Cỏ, đất, cây, nhà thiếu chi tiết | V03–V06: geometry, PBR, LOD, vật liệu và ánh sáng |
## Movement, camera, physics
Đo baseline R5 theo vận tốc thực tế (sau collision), quãng đường trên mỗi chu kỳ, độ dài chân và sai số chân trụ theo world-space. Giữ input desktop/chạm, tốc độ theo tỉ lệ cơ thể và nhịp nhiệm vụ; không dùng camera để giả chuyển động. Idle thở/chớp mắt; walk/run khác tư thế, tăng giảm tốc, đổi hướng; leo, dốc, nhặt, bơi, lượn, cưỡi không regression. Dừng ép chân về pose hợp lý; skeletal AnimationTree/BlendSpace/Foot IK khi rig phù hợp, không áp dụng root motion hai lần. Secondary motion tóc/khăn/ba lô. Camera gần, xa, cao, ngước trời, giữ FOV/yaw qua zoom; smooth follow độc lập bước chân, xử lý vật cản hai chiều (rút nhanh, hồi mượt), không giấu cả nhân vật. Character capsule/collision layers hoặc dữ liệu sweep phù hợp kiến trúc hiện có; mesh và collider dùng cùng kích thước, phân biệt vật cứng, cỏ mềm, trigger, nước; kiểm tra góc chéo, bậc, thấp/cao, nhà/chậu/cây/đá/cột. Debug collider có thể bật trong QA. Kiểm tra clearance trước đổi cỡ và phục hồi save cũ.
## Tỉ lệ và thế giới
Kế thừa DESIGN-SCALE.md: ở vườn 36 units/m, người khoảng 170 cm, tiny 1:100 ~17 mm; không thay quy ước riêng ở P09/scene cũ hoặc tọa độ save. NPC tiny thường 1,3–2 cm; cỏ 5–20 cm, hoa 10–50 cm, sỏi 1–5 cm (tham chiếu, không ép mọi loài). Zoom liên tục 2 s theo quy tắc hiện có, giữ vật chủ/tọa độ/hướng/camera/thời tiết, không đổi map; giữ dấu vết khi lớn lên. Micro vào mạch cây, đất/nước theo nhiệm vụ và phương tiện. Không reset biên; giới hạn vườn bằng rào, núi, nước có lý do.
Nhà 40×50 m có hai phòng ngủ, khách, bếp, WC, phòng nghiên cứu, trần/gác, hiên, đồ dùng, sân trước/sau, chòi, xe, ao/lạch, cây vú sữa/khế/mận/ổi/mít/chuối, củ mì, bonsai/hoa, hàng rào và cổng. Cống WC vẫn khóa theo cốt truyện. Tí hon dùng khe, rễ, ống, nước/đường trèo kỹ năng mở khóa. Bộ lạc hoa/cây/đất/nước và cư dân hoạt động.
## Seamless transitions và connected world
Dùng cổng hướng vào trên lối đi thật, tự kích hoạt khi vượt ngưỡng nếu đủ điều kiện, không cần nút ở cửa mở bình thường. Không xuyên vách; cổng khóa báo lý do. Camera bám qua địa hình hành lang liên tục, preload async, ánh sáng/âm thanh thay dần, không màn đen/teleport đột ngột; nếu preload lỗi giữ vùng cũ. Vào và ra bằng đúng ngưỡng, bảo toàn yaw, scale, state và hướng. Chống trigger lặp; có đường hồi phục. World graph: mỗi region có stable ID, tọa độ/anchor, entrance/exit cặp hai chiều, host transform, scale/skill gate, lối thật, save và state; giữ collision residency ngoài camera. Không tự reset khi qua biên. Cấu trúc đề xuất: nhà ↔ sân trước ↔ vườn hoa ↔ gốc khế ↔ hang rễ ↔ hang sâu ↔ làng tiny ↔ bến Hạ/ao ↔ vườn sau ↔ đường ống về nhà; nhánh micro ở mạch cây. Lối ngầm/vùng nước hợp logic và không bỏ nhiệm vụ khóa. Dịch chuyển map cũ chỉ tùy chọn hỗ trợ, không thay đường bộ. Không xóa tuyến P00–P11.
## Art direction: Stylized Realistic Fantasy 3D
Hai lựa chọn ngoại hình, dùng chung save, nhiệm vụ, item/skill, collider gameplay và animation contract; chọn lúc bắt đầu hoặc trong settings, không reset. Mode A Cute Explorer mặc định đề xuất: đầu tròn hơi lớn, mắt có chiều sâu, tóc mềm nâu đỏ, má hồng, yếm xanh, khăn vàng, giày da, ba lô/dụng cụ, tò mò thân thiện. Mode B Adventure Explorer: tỷ lệ tự nhiên hơn, tóc nâu, khăn xanh, áo/vải/da nhiều chi tiết, phong thái phiêu lưu, biểu cảm tự nhiên. Giữ mũ/khăn/ba lô nếu phù hợp silhouette; thiết kế nguyên bản, không sao chép asset nhận diện. NPC cùng ngôn ngữ hình ảnh nhưng trang phục bộ lạc riêng, thay đổi hình dáng vừa phải; không biến NPC thành khổng lồ.
- Root tunnel: rễ đan, đất gồ ghề, rêu, ẩm, khe sáng.
- Underground cave: thể tích và chiều sâu nhiều tầng, đá/rêu/nấm, ánh nắng xuyên, đường bí mật.
- Miniature village: nhà gỗ/nấm nguyên bản, cửa/sổ/nội thất có thật, cầu/bến/nước, đèn lồng, cư dân sinh hoạt.
- Living garden: cỏ nhiều lớp mềm lay động, gân lá và ánh sáng xuyên, vỏ cây/rễ, đất và sỏi, hoa, giọt sương, nước gợn/phản chiếu, gió/mưa/sương/ngày đêm, kiến/ong/bướm, âm thanh gió/nước/lá/bước chân. Không dùng 2D render thay môi trường 3D. Model GLB/glTF/Blender, texture PBR, normal/roughness, shader nhẹ, MultiMesh, LOD/culling, baked lighting.
Standard (mobile/Web), High (desktop/MacBook), Cinematic native tùy thiết bị; đo hiệu năng, không hứa AAA chạy mobile.
## Vertical slice
Nhà normal → thu nhỏ sân → rừng cỏ/vườn hoa → gốc khế → tự vào hang rễ → đi qua hang → làng, NPC → cầu gỗ bến Hạ → quay về nhà bằng đường vật lý; kiểm tra save giữa đường và sau trở lại, cả hai mode. Đạt chất lượng trước khi nhân rộng.
## QA và phát hành
Baseline R5 cùng vị trí/góc/input; log displacement/stride/camera, ảnh và clip thực từ runtime. Test walk/run/stop/turn, va chạm chéo, gốc cây/chậu/cột/tường/bậc/nhà, camera near/far/high/ngước, đổi cỡ hai chiều cùng cảnh, NPC scale, cửa hang hai chiều, lối khóa, save cũ và P00–P11, skill/quest, thất bại/rollback. Godot manifest headless không error + marker; build độc lập có tên phiên bản, không ghi đè Story/R5. Browser thực trên Pages đúng build SHA, 1280×720 và 812×375 touch giả lập, ghi performance p50/p95 và lỗi; Safari iPhone 13 mini thật là gate riêng chưa được mặc định đạt. Mỗi phase playable, có link, bằng chứng, SHA, rollback, handoff, giới hạn, không tự xác nhận owner approval.
## Tham chiếu và quyền
Xem ART-DIRECTION.md. 5 ảnh người chơi chọn là chuẩn tham khảo, không phải asset sản xuất; chỉ commit bản ảnh khi xác minh quyền public distribution/nguồn. Không đưa nguồn riêng tư hoặc ID Library vào public repo. Asset sản xuất cần registry nguồn, tác giả, license/version, URL, attribution, sửa đổi và điều kiện phân phối; không lấy asset game có bản quyền. Không đánh dấu ảnh tham khảo là runtime proof.

## Bổ sung 01/01/2027 — Linh hồn cốt truyện, phương tiện, vũ trụ vi mô, Terrain3D
Bốn tài liệu [STORY-DESIGN.md](STORY-DESIGN.md), [DESIGN-TRAVERSAL.md](DESIGN-TRAVERSAL.md), [DESIGN-MICRO-TRANSITION.md](DESIGN-MICRO-TRANSITION.md), [DESIGN-TERRAIN3D.md](DESIGN-TERRAIN3D.md) là yêu cầu cùng Master. Bắt đầu normal, tình cờ vào phòng nghiên cứu, nhận thiết bị co giãn và thông điệp; mọi map/quest có lý do, nguyên nhân, hệ quả nhìn thấy, clue và phần thưởng mở bước sau. Giữ P00–P11; không tiết lộ ông ở đâu, cổng/cống khóa và P12 hoãn. Giữ đi bộ hợp bước F01, mở phương tiện/xe/thú cưỡi theo quest để đưa người chơi đi xa nhanh hơn. Tiny↔micro có cinematic zoom thiên hà/hành tinh ẩn dụ morph thành cấu trúc vi mô; giữ anchor, save, luồng zoom normal↔tiny. Terrain3D thực tế trong T01 prototype và benchmark Web/native trước V03, fallback minh bạch nếu không đạt. Vertical slice phải thể hiện lý do khám phá và hệ quả, không chỉ đi qua map đẹp. Các chi tiết lore/tuning cụ thể là đề xuất cần owner review.

## Chuẩn hình ảnh bổ sung
[VB01](VISUAL-BENCHMARK.md) là cổng duyệt hình ảnh bắt buộc trước khi nhân rộng Visual 2.0. Đánh giá trực tiếp trong bản có thể điều khiển. Giữ đủ 14 vấn đề và các tiêu chí cũ.

## Narrative canon bổ sung 02/01/2027 — Chapter 03
[Narrative Style Guide](NARRATIVE-STYLE-GUIDE.md) và [Chapter 03 Design](CHAPTER-03-DESIGN.md) là chuẩn cho tuyến truyện mới. Prototype lúc đầu chỉ thu nhỏ; cơ chế phục hồi kích thước phải nghiên cứu và tìm vật liệu qua nhiều nhiệm vụ. Quy tắc zoom và bảo toàn vị trí vẫn áp dụng khi mở khóa về sau; không khóa lại legacy. Các mô tả Normal↔Tiny cũ là capability dài hạn/legacy, không phải unlock của Chapter 03. Đây là thay đổi tài liệu, không thay gameplay, phase hoặc gate hiện hành.
