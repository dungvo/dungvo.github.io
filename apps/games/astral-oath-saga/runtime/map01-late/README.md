# M1 · Bến Sương 1.3 · Cứu muộn

Khi có hơn năm lệnh, chạm **Lệnh khác** để đến trang hai và **Lệnh đầu** để quay lại. Đổi trang không kết thúc hành động. Các menu ngắn giữ nguyên.

## Chơi từ đầu

Từ thư mục game chạy `godot --headless --path godot --script "$PWD/runtime/map01-late/route.gd"`. Kịch bản dùng trận thật, tăng tốc và tắt hiệu ứng, không sửa máu, số lượt hay kết quả. Chấp nhận cứu ở lượt 5 rồi chờ tới khi chỉ còn một người. Trong [lần chạy cục bộ trên Godot 4.8](route.txt), Maerin được cứu ở lượt 14, còn 13 HP khi thắng ở lượt 16. Đây là kiểm thử hậu quả của việc đến trễ, không phải hướng dẫn tối ưu.

## Tình huống dựng riêng

[Kiểm thử Godot](../../godot/tests/test_late_rescue.gd) lần lượt để Ilyra và Maerin sống sót. Kiểm tra bảy lệnh trong vùng chạm, mục tiêu, tuyển mộ, lời thoại, kết màn và tải lại. [Kịch bản Web](../../godot/tests/web_seal.py) đặt bản lưu thử vào trình duyệt tách biệt. Aren cấp 2 có một Ấn tại cửa nhà ngư dân. Cứu Ilyra rồi tải lại trạng thái ban đầu để thử ngả khác. Mở Túi đồ, chuyển nghề, lưu, làm mới trang và tải lại.

[CI 51915143584](https://github.com/dungvo/dungvo.github.io/actions/runs/51915143584) · `6781ffcc62afccff0e371e4b69cf61e542167f60` · 28 bộ Godot 4.4.1 và hai cấu hình Chrome đạt. Godot đọc bản lưu Web và xác nhận Aren là Tinh Kiếm Sĩ, đã hành động, đội còn 0 Ấn và chỉ Ilyra sống trong hai người bị truy đuổi. Chrome đối chiếu vùng chân dung sau khi tải. Khung hình trình duyệt trên máy ảo có trung vị 16,7 ms, p95 desktop 50,1 ms và cảm ứng 50 ms. Không suy ra tốc độ trên iPhone.

SHA256 của index.pck là `429b6cd2db214da7c519e0db524de6a2cfa0ede50fb4d4febb56e49276b6eed3`.

[Trang đầu](touch-orders-seven.png) · [Trang sau](touch-orders-more.png) · [Lời của Ilyra](touch-late-ilyra.png) · [Hồ sơ sau khi tải](touch-job-after.png)
