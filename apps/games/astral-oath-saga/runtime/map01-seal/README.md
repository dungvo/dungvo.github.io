# Bến Sương · Ấn Sao

PROPOSED · Dùng quy tắc nghề và hình của ascension.gd cho ba người chơi ban đầu. Bản Bến Sương chạy hoạt cảnh không âm thanh để tránh tổng hợp âm thanh trong thao tác chạm. Không đổi âm thanh mặc định của bản Cầu Tro.

1. Trong Hành trình → Tiếp viện, có thể mời Rian để tới nhà trưởng làng ở phía nam đường chính (ô dữ liệu 18,20). Đứng đúng cửa và chọn Vào nhà. Cả đội có một Ấn Sao, không cần trao tay.
2. Chọn Aren, Lia hoặc Neri, chạm ô đang đứng hoặc di chuyển. Chọn Túi đồ → Chuyển nghề. Có thể xem điều kiện ngay cả khi chưa có Ấn. Hủy xem trước không tốn Ấn.
3. Đạt cấp 2 và chọn Dùng Ấn Sao để xác nhận. Thao tác kết thúc hành động của nhân vật. Có thể chạm để bỏ qua hoạt cảnh rồi chạm lần nữa để trở về. Nếu tắt hiệu ứng đầy đủ, màn tổng kết xuất hiện ngay.
4. Đội chỉ có một Ấn trong màn này. Save cũ đã ghé nhà trưởng làng sẽ nhận Ấn còn thiếu khi tải. Save đã dùng Ấn giữ số 0.

| Nhân vật | Nghề | Công | Thủ | HP |
|---|---|---:|---:|---:|
| Aren | Tinh Kiếm Sĩ | +3 | +2 | +5 |
| Lia | Ưng Kỵ | +3 | +1 | +4 |
| Neri | Tinh Sứ | +4 | +1 | +6 |

Kỹ năng II tăng 2 công, 10 điểm trúng và thêm một lượt dùng. Tên nghề và chân dung thay đổi, luật di chuyển trên bản đồ giữ nguyên.

## Kiểm thử

Trong bản sao tạm, sao chép route.gd vào godot/ và chạy `godot --headless --path godot --script res://route.gd` với thư mục lưu thử riêng. Kịch bản dựa trên test_coastal_playthrough.gd, rút ngắn hoạt cảnh, dùng luật đi và tấn công thật, không gán HP, cấp hay vị trí. Hai lượt chạy độc lập với AI, Rian tới nhà ở lượt 5 và Aren chuyển nghề lượt 6. Nhánh thủ làng thắng lượt 8, nhánh cứu thắng lượt 10 với cả hai người sống sót. Xem route.txt. Đây là kết quả của đội hình thử, không phải lượt bắt buộc.

Bài test_coastal_promotion.gd và ảnh CI dùng trạng thái dựng sẵn để kiểm tra từng nhân vật riêng. Phân biệt các ảnh này với lộ trình đi từ đầu màn.

Kiểm tra quay lại lượt 5 với rewind.gd trên Godot 4.8. Dựng trạng thái sẵn có ở nhà trưởng làng. Thử chuyển nghề Lia trước lựa chọn hoặc sau khi nhận cứu. Khôi phục mốc và đổi sang thủ làng cho kết quả đúng ở cả hai trường hợp. Không nhận lại Ấn hay cộng chỉ số lần hai.
