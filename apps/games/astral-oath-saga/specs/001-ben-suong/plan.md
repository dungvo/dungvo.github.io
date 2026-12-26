# M1 · Kế hoạch hiện tại

## T003 · Hiệu năng và độ rõ của thao tác

**Ý tưởng A, chọn trước.** Kiểm tra chi phí dựng hình với cùng kích thước và cùng máy. Giữ độ rõ nếu có thể giảm việc vẽ thừa. **Ý tưởng B, dự phòng.** Hạ độ phân giải desktop có thể làm chữ mờ. Chỉ cân nhắc khi chứng minh chi phí nằm ở số pixel.

1. Lấy hai bản Web từ PR và CI ghi trong CURRENT. Chạy xen kẽ ít nhất ba lượt mỗi bản trên cùng Chrome, cùng GPU và viewport, sau thời gian khởi động bằng nhau. Ghi median và p95 theo cảnh. Nếu thiếu bản cũ, thêm phép đo trong godot/tests/web_smoke.py và xác minh trước khi kết luận.
2. Tách kéo bản đồ, mở hồ sơ, đánh rồi bỏ qua. Kiểm tra godot/coastal.gd, harbor_duel.gd và export_presets.cfg. Chọn một sửa đổi dựa trên số đo, ghi file và giả thuyết vào nhật ký.
3. So sánh trước/sau. Chỉ nhận tối ưu nếu cảnh đích cải thiện lặp lại, không hỏng đọc chữ hoặc vùng chạm. Nếu chưa tái hiện, ghi rõ và giữ T003 mở hoặc blocked. Chuyển qua một phần M1 độc lập.

## T004–T005

Chạy test_coastal_touch, test_coastal_playthrough, test_coastal_fork và toàn bộ CI. Đối chiếu HANDOFF và production.py --check. Không tự xác nhận Safari hay owner. Không đổi save vì sửa hiệu năng. Khi quay lui, giữ lại phép đo và khôi phục riêng thay đổi gây lỗi.
