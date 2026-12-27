# Kế hoạch
Dùng một thế giới Godot 3D. Cùng đường viền đa giác tạo hình lá và xác định điểm đứng. Chuyển đổi tỉ lệ liên tục quanh chân người chơi. Ghi vị trí và hướng tương đối với vật chủ. Lưu trạng thái ổn định trước hoạt cảnh, sau khi cập bến và sau mỗi mốc. Giữ bản Web cũ. Kiểm tra trên nguồn 4.8, gói chuyển đổi, Chrome với hai ngón tay mô phỏng và URL Pages. Hiệu chỉnh theo ảnh, ghi bản bàn giao riêng.

## Kiểm tra hình ảnh
[Ứng viên đầu](https://github.com/dungvo/dungvo.github.io/actions/runs/52042439797) qua logic nhưng ảnh lúc vào bị thân cây che. Đẩy cây ra ngoài quỹ đạo máy quay, thay cụm cây xa, dời cột cờ và mảnh giấy sang cạnh vòng tương tác. Giữ điểm đánh dấu tại tâm vòng. Thêm bọ rùa trên lá, mũi tên theo hướng nhìn và gộp nút dẫn đường với hành động theo vị trí.

[Lượt kiểm tra thứ hai](https://github.com/dungvo/dungvo.github.io/actions/runs/52042826204) đã thấy được ao và đọc được dấu. Dịch điểm xuất phát để nhân vật không chắn cuống lá, dùng bờ cong và cùng công thức xác định mặt nước trong shader và mã di chuyển. Kiểm tra thêm lỗi đi vào vòm trước nhiệm vụ rồi chọn Ra ngoài. Dừng hỗ trợ sau khi ra khỏi vòm ở các mốc phụ để không quay lại hốc.
