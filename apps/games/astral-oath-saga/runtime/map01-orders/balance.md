# Bến Sương · Hai nhánh với bảy đội hình

Chạy bổ sung tại máy với Godot 4.8 headless. Cùng hạt giống, cùng cách ưu tiên đánh, hồi máu và cứu người như kịch bản chơi tự động, mỗi cấu hình một ván mỗi nhánh. Các số HP lấy cuối nhánh cứu. Mỗi dòng là một kết quả tái hiện, không dùng để suy ra tỷ lệ thắng.

| Tiếp viện | Giữ làng | Đi cứu | HP Maerin | HP Ilyra |
|---|---|---|---:|---:|
| Không gọi | Lượt 8 | Lượt 11 | 22 | 10 |
| Rian | Lượt 9 | Lượt 10 | 22 | 3 |
| Borin | Lượt 8 | Lượt 10 | 28 | 10 |
| Lyra | Lượt 9 | Lượt 12 | 21 | 0 |
| Ysa | Lượt 8 | Lượt 11 | 26 | 0 |
| Kiệt | Lượt 10 | Lượt 12 | 21 | 0 |
| Sol | Lượt 8 | Lượt 10 | 16 | 0 |

Thắng trận và cứu cả hai người là hai kết quả khác nhau. Nếu đã thu phục mà để Ilyra tiếp tục đánh ở tuyến đầu, cô ấy vẫn có thể gục. Hãy thử che đường của kỵ binh bằng Maerin và giữ Ilyra phía sau.

## Đường đi và giao diện

Mỗi lần đo tính đích di chuyển cho bảy đơn vị trong lượt truy đuổi, giữ nguyên vị trí suốt phép đo, làm trống bộ nhớ đệm đầu mỗi lần. Chạy 3 lần khởi động rồi thu 27 mẫu với Godot 4.8 headless. Phiên bản trước có trung vị 65,92 ms, bản mới 35,94 ms. Mốc 95% lần lượt là 74,37 ms và 41,96 ms. Hai phiên bản dùng đội hình và địa hình tương ứng của chúng. Đây là phép đo chi phí quyết định đường đi, không đo FPS, cảm ứng Safari hay độ trễ trên điện thoại.

Đã kiểm tra chọn quân, năm trang hồ sơ, đổi vũ khí và quay lại bằng sự kiện chạm trong Godot. Luồng vào nhà và xác nhận kỹ năng chạy ở cả ba góc nhìn. Ba tệp lưu trước đây đều tải lại, giữ lịch sử ghé nhà, mời được Lyra và có thể tiếp tục giao chiến.


## Kiểm tra bỏ qua hoạt cảnh

Chạy lại cả hai nhánh với đội hình ban đầu, tốc độ đi thường và hoạt cảnh đầy đủ. Sau đó chuyển tốc độ đi lên mức cao nhất và dùng tóm tắt cho cả ba nhóm. Sau mỗi hành động của quân ta và mỗi pha địch, so sánh danh sách trạng thái chi tiết của mọi đơn vị, số lượt, nhánh, trạng thái thu phục và kết quả nhiệm vụ. Cả 31 lần đối chiếu khi giữ làng và 52 lần khi đi cứu cho cùng kết quả. Đây là kiểm tra quy tắc bằng Godot 4.8, có tăng tốc đồng hồ mô phỏng.

## Nếu nhận cứu nhưng chưa tới kịp

Để tách riêng cuộc truy đuổi, chuyển lần lượt qua bốn lượt đầu mà không cho bên nào giao chiến. Nhận cứu, sau đó giữ nguyên đội hình và cho quân địch hành động thật. HP ghi lúc bắt đầu mỗi lượt.

| Lượt | Maerin | Ilyra |
|---|---:|---:|
| 5 | 26 | 16 |
| 7 | 18 | 16 |
| 9 | 14 | 9 |
| 10 | 11 | 2 |
| 11 | 10 | 0 |

Ilyra đã gục trước khi được thu phục. Trong tình huống này vẫn có thể cứu Maerin. Mốc bị hạ phụ thuộc vị trí, sát thương và né tránh của mỗi ván.

Trong lần thử cứu muộn, ở lượt 12 người chơi tới cạnh Maerin và chọn Cứu. Tải lại bản lưu giữ Maerin trong đội và Ilyra ở 0 HP. [Nhật ký thử](checks.txt).
