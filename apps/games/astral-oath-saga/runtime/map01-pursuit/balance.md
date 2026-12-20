# Thử hai cách bảo vệ Ilyra

Godot 4.8 headless, kiểm tra bổ sung tại máy. Đây là tình huống lặp lại với cùng hạt giống, không dùng để ước lượng xác suất thắng. Bản Web có bộ kiểm thử Godot 4.4.1 riêng.

Đội A ưu tiên giao chiến khi có mục tiêu. Đội B di chuyển Ilyra ra xa quân địch sau khi cứu, để các đồng đội giữ trận tuyến. Không chỉnh HP, trạng thái lượt hay hạt giống. Mỗi ô ghi lượt thắng và HP còn lại của Ilyra.

| Tiếp viện | A | B |
|---|---|---|
| Không gọi | Lượt 11 · 0 HP | Lượt 13 · 1 HP |
| Rian | Lượt 10 · 0 HP | Lượt 12 · 10 HP |
| Borin | Lượt 10 · 0 HP | Lượt 12 · 0 HP |
| Lyra | Lượt 10 · 3 HP | Lượt 12 · 16 HP |
| Kiệt | Lượt 10 · 0 HP | Lượt 12 · 0 HP |
| Ysa | Lượt 10 · 6 HP | Lượt 15 · 0 HP |
| Sol | Lượt 10 · 3 HP | Lượt 12 · 16 HP |

Aren có thể kết thúc trận mà một người đã gục. Thử riêng việc truy bắt bằng cách đặt Aren ở ô (29,14) bên cạnh kỵ binh, giữ quân đứng yên và nạp lại sau mỗi lượt. Dưới đây là vị trí của hai người chạy ở đầu từng lượt, lấy từ chính cảnh game.

- round 5 (24, 14) (24, 15) pinned=false HP 30.0
- round 6 (22, 14) (22, 15) pinned=false HP 30.0
- round 7 (20, 14) (20, 15) pinned=true HP 30.0
- round 8 (20, 14) (20, 15) pinned=true HP 30.0

### Kiểm tra thao tác chạm bổ sung

Trên Godot 4.8 chạy cục bộ với `InputEventScreenTouch`, mỗi lần chạm có mã mới. Cả ba lượt đều nhận bình hồi lực từ bác lái thuyền, xem hoạt cảnh truy đuổi, chạm Đi giải cứu, xem Kỵ thương Đỏ rồi kết thúc lượt. Đã quan sát Ilyra ở ô (22, 15) đầu lượt 6. Bốn pha địch đầu được bỏ qua để đặt tình huống. Pha truy đuổi sau lựa chọn chạy đầy đủ.

| Kích thước ô | Nhịp đánh | Hiệu ứng | Kết quả |
|---|---|---|---|
| 32 px | Vừa | Giảm chuyển động | Qua |
| 22 px | Nhanh | Đầy đủ | Qua |
| 26 px | Điện ảnh | Giảm chuyển động | Qua |

Đã thử tải ba bản lưu của phiên bản cũ, lần lượt từ trước lựa chọn, nhánh cứu và nhánh bảo vệ làng. Cả ba đều giữ lịch sử ghé nhà, mời được Lyra, dùng được Nguyệt trảm, lưu và tải lại.

Bản thử Web đầu tiên bị mất mức thu phóng cuối nếu đổi liên tiếp rồi tải lại ngay. Bản sửa ghi đồng bộ ba tùy chọn hiển thị vào bộ nhớ cục bộ của trình duyệt. Game vẫn dùng tệp cài đặt Godot khi trình duyệt hạn chế lưu trữ. Việc lưu chiến dịch độc lập với các tùy chọn này. Kiểm thử Web thay đổi cả ba mục, tải lại trang, đổi về mặc định, tải lại ngay rồi dùng kỹ năng và bỏ qua cảnh đánh.
