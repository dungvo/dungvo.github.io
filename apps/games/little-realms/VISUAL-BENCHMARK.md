# VB01 · Góc vườn dưới khế

**Mục tiêu**. Khi đứng yên và khi bước qua cầu, người chơi nhận ra lối vào giữa rễ khế, ánh đèn nhà nhỏ và dòng nước. Chất lượng cần giữ được ở góc nhìn điều khiển bình thường trên trình duyệt. Đây là khu thử của Visual 2.0, tách khỏi thế giới và bản lưu chính.

## Phân biệt bằng chứng

| Nhãn | Phạm vi |
|---|---|
| Reference | Năm ảnh người chơi chọn trong ART-DIRECTION. Chỉ tiêu thẩm mỹ, không phân phối khi chưa có quyền. |
| Concept Art | Tranh ý tưởng, mockup, ảnh render ngoài game, màn hình tải. Chỉ để định hướng. |
| Actual Gameplay | Khung hình không chỉnh sửa từ đúng build Godot đang điều khiển được. Ghi URL, SHA, thiết bị, trình duyệt, độ phân giải, camera, tác vụ và giới hạn. |

## Trình tự
1. Làm cảnh thử 10 × 10 m. Dựng hình khối riêng cho rễ, thân, lá, quả khế, đất, sỏi, rêu, cỏ, nước, cửa hang và nhà nhỏ. Kiểm tra tỉ lệ bằng nhân vật có thể đi lại. Vườn chính vẫn 36 đơn vị/m và Tiny 1/100. Mọi quy đổi phải ghi rõ.
2. Chuẩn sản xuất dùng mẫu 3D gốc có quyền, nguồn chỉnh sửa (Blender hoặc tương đương), UV, vật liệu PBR với màu nền, normal, roughness và che sáng tiếp xúc, rig và animation theo quãng đường, LOD và batching. Kiểm tra nắng xuyên tán, bóng sát chân, nước có chuyển động và khoảng cách đọc được. Mẫu hình học tạm phải nêu rõ phần chưa đạt. Hai mode Cute và Adventure cùng luật di chuyển. Theo dõi nguồn trong ASSET-LICENSES.
3. Kiểm thử một vòng có nguyên nhân và hậu quả, đường quay về, bờ nước và cửa, va chạm, camera gần/xa, không trượt hoặc bị che. So cùng vị trí, góc, kích thước và ánh sáng trước/sau. Cảnh mới lấy r1 làm mốc riêng, ảnh khác map chỉ để đối chiếu. Chụp toàn cảnh, cận cảnh và lúc di chuyển trên desktop và touch. Kiểm tra thêm chuyển cỡ khi tích hợp.
4. Ghi thời gian tải, chi phí khung hình p50/p95, bộ nhớ, kích thước gói, lỗi shader và thiết bị. Tách phần mềm mô phỏng khỏi GPU máy thật. Kiểm tra Safari iPhone 13 mini thật, giữ link về Story. Chạy manifest, review và bàn giao mỗi phiên. Không suy ra plugin Terrain3D hoạt động từ mesh tự tạo. T01 phải có bằng chứng native và web riêng.
5. Chỉ sau khi chủ game duyệt ảnh gameplay và chơi thử, đủ gate kỹ thuật, mới tái sử dụng rộng cho V01–V07. Giữ S01–S03, TD01, Z01, T01 và Q01 theo roadmap.
