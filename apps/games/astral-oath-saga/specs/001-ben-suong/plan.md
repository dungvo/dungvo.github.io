# M1 · Kế hoạch hiện tại

## T003 · Hiệu năng và độ rõ của thao tác

**Ý tưởng A, chọn trước.** Kiểm tra chi phí dựng hình với cùng kích thước và cùng máy. Giữ độ rõ nếu có thể giảm việc vẽ thừa. **Ý tưởng B, dự phòng.** Hạ độ phân giải desktop có thể làm chữ mờ. Chỉ cân nhắc khi chứng minh chi phí nằm ở số pixel.

1. Lấy hai bản Web từ PR và CI ghi trong CURRENT. Chạy xen kẽ ít nhất ba lượt mỗi bản trên cùng Chrome, cùng GPU và viewport, sau thời gian khởi động bằng nhau. Ghi median và p95 theo cảnh. Nếu thiếu bản cũ, thêm phép đo trong godot/tests/web_smoke.py và xác minh trước khi kết luận.
2. Tách kéo bản đồ, mở hồ sơ, đánh rồi bỏ qua. Kiểm tra godot/coastal.gd, harbor_duel.gd và export_presets.cfg. Chọn một sửa đổi dựa trên số đo, ghi file và giả thuyết vào nhật ký.
3. So sánh trước/sau. Chỉ nhận tối ưu nếu cảnh đích cải thiện lặp lại, không hỏng đọc chữ hoặc vùng chạm. Nếu chưa tái hiện, ghi rõ và giữ T003 mở hoặc blocked. Chuyển qua một phần M1 độc lập.

## T004–T005

Chạy test_coastal_touch, test_coastal_playthrough, test_coastal_fork và toàn bộ CI. Đối chiếu HANDOFF và production.py --check. Không tự xác nhận Safari hay owner. Không đổi save vì sửa hiệu năng. Khi quay lui, giữ lại phép đo và khôi phục riêng thay đổi gây lỗi.

## T004 · Gói 07 · PROPOSED

Khoảng trống đã xác minh trong lúc CI T003 chạy: coastal_turns chưa lưu Ấn, không có thao tác chuyển nghề từ Túi đồ. Chọn trao một Ấn Sao dùng chung tại nhà trưởng làng thay vì đặt trên boss cuối vì người chơi cần có cơ hội sử dụng trước khi thắng. Giữ điều kiện cấp 2, không bắt buộc chuyển nghề để qua màn. Tận dụng progression.gd và ascension.gd, lưu số Ấn, chặn xác nhận lặp, thử cả ba nhân vật, hủy xem trước, tải save cũ, quay lại lượt 5 và kiểm tra hình trong capture_sprint.

Kết quả kiểm tra từng gói và các bước còn lại ở [review.md](review.md). Bằng chứng [đo desktop](../../runtime/map01-desktop/README.md) và [chuyển nghề](../../runtime/map01-seal/README.md).

## T004 · Gói 03, 07 và 10 · Cứu muộn

Khi Aren đứng ở cửa nhà, cạnh đồng đội, địch và người gặp nạn, người chơi cần tới bảy lệnh. Giữ danh sách dọc. Từ sáu lệnh, hiển thị bốn lựa chọn mỗi trang và một hàng đổi trang để tránh che thanh trạng thái. Đổi trang không tiêu lượt. Tên mục tiêu và người nói phải khớp với người còn sống.

Kiểm tra hai cách. Chơi từ bến với AI địch và trì hoãn cứu để quan sát hậu quả. Dùng bản lưu thử riêng để ép đủ bảy lựa chọn, mở túi, chuyển nghề, lưu và tải lại trên Web. Kiểm tra cả dữ liệu và giao diện. Xem [bằng chứng](../../runtime/map01-late/README.md).
