# 028 · Tasks
- [x] Hợp nhất Master Spec, roadmap và quy tắc; giữ lịch sử 001–027.
- [ ] F01 (đã deploy candidate, full manifest 12/12; browser gate còn mở) tái hiện R5, đo stride/displacement, walk/run/stop/turn; triển khai lát cắt, test manifest, gói Web và browser.
- [ ] F02 (đã có prototype nhánh riêng, target headless PASS; chưa merge/deploy) chẩn đoán camera occlusion, collider contact; triển khai theo gate F01; regression và browser.
- [ ] F03–F05 scale, entrance hai chiều, world graph.
- [ ] V01–V07 original art, rig, garden, cave, village, atmosphere, vertical slice.
- [ ] Q01 perf, save migration, desktop/touch/Safari iPhone thật và owner approval.
- [ ] Xác minh quyền public của 5 reference trước khi publish bytes; ghi asset registry.

- [x] Lưu kế hoạch bổ sung story/quest cause-effect, phương tiện, micro cinematic và Terrain3D; chưa implementation.
- [ ] S01 mở đầu normal, phòng nghiên cứu/Lăng Kính, tín hiệu và lối vào P00.
- [ ] S02 nối P00–P07 bằng quest graph và world graph, có cause/effect và nhánh.
- [ ] TD01 một tuyến travel thực tế bằng phương tiện/mount, đo thời gian và giữ movement.
- [ ] Z01 cinematic tiny↔micro tại P09, anchor/save/skip/reduced motion.
- [ ] T01 Terrain3D native prototype, Web export/fallback, so ảnh runtime/performance/collision trước V03.
- [ ] S03 nối P08–P11, kết V1 có bí ẩn, save migration, lối đi hai chiều.
- [ ] V07/Q01 nghiệm thu story từ save trắng, quest graph, travel, zoom và terrain cùng regression; P12 vẫn hoãn.

- [x] VB01 dựng bản thử riêng, kiểm thử chuyển động, tương tác, ảnh gameplay và lưu bằng chứng.
- [ ] VB01 kiểm thiết bị, so cùng góc và duyệt chất lượng trước khi nhân rộng.

- [x] VB01 r2 dựng và đo hai mẫu nhân vật, chi tiết môi trường, ảnh so sánh với r1 và xác minh Pages.
- [ ] VB01 sau r2. Kiểm tra GPU thật, bóng và chân bám mặt cầu, phản sáng mặt nước và khối lá xa. Chưa phê duyệt nhân rộng.

- [x] VB01 r3 kiểm tra mẫu Cute Blender → GLB → Godot, đi bộ và thay mẫu.
- [x] VB01 r4 sửa tóc, bước, khăn và nước, build riêng, đối chiếu Godot Web r3/r4 rồi viết hướng dẫn.
- [ ] Sau r4 kiểm thiết bị, lá xa, va chạm chân ở các góc chéo và duyệt hình trước tích hợp.

### S01 · Tiếng gọi sau mưa
- [x] Tái hiện F01 bằng gói main.
- [x] Nối mở đầu với Journey, kiểm bàn phím, chạm, chơi lại, đo và chụp ảnh Pages.
- [ ] Chủ game, máy thật và kiểm tra đồ họa.
- [x] S01 r2 · mở vòm sau châm đèn, đi hai chiều, kiểm tra va chạm và quay lại bằng Godot headless.
- [x] S01 r2 · Chrome 5/5, chụp hai chiều và đo khoảng cách khung hình trên SwiftShader.
- [x] S01 r2 · Kiểm tra vòng đi và về trên Web, ảnh thực tế, điều khiển chạm giả lập và bảo toàn ô r1.
- [x] S01 r2 · Được phép phát hành riêng, kiểm tra lối đi hai chiều trên Pages, đối chiếu gói R1 và R2.
- [ ] S01 r2 · Đo độ mượt trên Mac và Safari iPhone thật, lấy phản hồi của người chơi.

- [x] S01 R2 · Tái hiện lỗi ở rìa vùng châm đèn trên Pages, sửa vùng tương tác và kiểm tra bật và dừng ở bốn điểm bằng Godot.
- [ ] S01 R2 · Ghi nhận kết quả kiểm tra lại gói đã sửa trên Pages.

## Chapter 03 · Chronicles
- [x] Lưu 17 cảnh, style guide, thiết kế riêng, kiểm continuity C02 (không đổi nội dung cũ).
- [x] Tạo 6 cảnh + 9 vật phẩm concept art, registry, HTML đọc responsive, cập nhật index.
- [x] Xác minh Pages dad8971 (#636) và cả hai atlas, mục lục, 17 section, mở phụ lục trong Chrome desktop; không coi là nghiệm thu gameplay.
- [ ] Kiểm hiển thị trên Safari iPhone thật (CSS responsive đã có).
- [ ] Khi đến gate tích hợp C03: triển khai trong Godot và test save/runtime theo master.
