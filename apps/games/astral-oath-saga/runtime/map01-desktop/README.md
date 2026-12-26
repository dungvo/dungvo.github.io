# T003 · Bến Sương trên Chrome

[CI đo ba bản](https://github.com/dungvo/dungvo.github.io/actions/runs/51912374411). Chạy lại trên checkout đầy đủ bằng AOS_COMPARE=1 khi gọi godot/tests/web_smoke.py với thư mục Web đã xuất và thư mục kết quả riêng. Cần Chrome, Playwright và Pillow như CI.

- fork · code 43e7f420, gói 3606e3ca
- motion · code 0cbc7e3a, gói ef86209b
- candidate · code 42048d1b, trước khi bổ sung Ấn Sao

Cùng Chromium 960×540, DPR 1, SwiftShader. Thứ tự candidate–fork–motion, fork–motion–candidate, motion–candidate–fork. Mỗi lượt dùng context sạch, 4,2 giây khởi động sau khi màn tải biến mất. Đo requestAnimationFrame khi kéo bản đồ, mở hồ sơ và trong đòn Nguyệt trảm. Bảng gộp mẫu của ba lượt, bên dưới là từng lượt theo cặp trung vị/p95. Đây là khoảng cách giữa callback của trình duyệt, không phải số khung hình GPU đã vẽ. Mẫu giao chiến ngắn nhạy với ngoại lệ. Không suy ra tốc độ Safari hoặc GPU thật.

Ngoài ra, với Godot 4.8 headless ở 60 tick/giây, 120 sự kiện di chuột trong cùng nút Lưu trận từng tạo 120 lượt vẽ lại. Bản mới tạo một lượt. Khi chuột sang nút khác, giao diện vẽ lại và bấm Quay lại vẫn đóng menu. Xem godot/tests/test_panel_idle.gd.

| Bản | Cảnh | Trung vị (ms) | p95 (ms) | Số mẫu |
|---|---|---:|---:|---:|
| fork | pan | 33.5 | 50.1 | 146 |
| fork | profile | 66.7 | 83.4 | 99 |
| fork | duel | 50.0 | 50.1 | 96 |
| motion | pan | 49.9 | 50.1 | 143 |
| motion | profile | 66.7 | 83.4 | 99 |
| motion | duel | 50.0 | 66.7 | 89 |
| candidate | pan | 49.9 | 50.1 | 141 |
| candidate | profile | 16.7 | 16.7 | 417 |
| candidate | duel | 50.0 | 66.7 | 91 |

- fork pan · 33.5/50.1, 50.0/50.1, 33.4/50.0
- fork profile · 66.7/83.4, 66.7/83.4, 66.7/83.4
- fork duel · 50.0/50.1, 50.0/50.1, 50.0/50.1
- motion pan · 49.9/50.1, 50.0/50.1, 49.9/50.1
- motion profile · 66.7/83.3, 66.7/83.4, 66.7/83.4
- motion duel · 50.0/66.7, 50.0/66.7, 50.0/66.7
- candidate pan · 49.9/50.1, 49.9/50.1, 50.0/50.1
- candidate profile · 16.7/16.7, 16.7/16.7, 16.7/16.8
- candidate duel · 50.0/66.7, 50.0/66.7, 50.0/66.8

Đã xem 27 ảnh profile, duel, return của 9 lượt. Hình đều đúng cảnh. Kết quả xác nhận cải thiện của hồ sơ tĩnh. Kéo và giao chiến không nhanh hơn motion. So với fork, vẫn cần tìm nguyên nhân chênh lệch khi kéo và ở đuôi phân phối thời gian giao chiến. Thử tiếp trên cùng GPU thực. Không hạ chất lượng desktop từ số đo máy ảo này.
