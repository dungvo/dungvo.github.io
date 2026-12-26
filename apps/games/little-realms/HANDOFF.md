# Little Realms • 004 • 26/12/2026
[PR #176](https://github.com/dungvo/dungvo.github.io/pull/176) · little-realms/001-lotus-frontier → main. Base 25c9446df8b2787fccdee799e3e6f9fef7ea1c5f. Gameplay 8e021917efefc4a2d055a58b41f064ec1daa6543. Kiểm tra HEAD, CI và trạng thái PR trước phiên mới. Chưa xác nhận triển khai.

## Quyết định và phạm vi
Godot 4.8, GDScript, Mobile là hướng chính theo tiêu chí miễn phí và khả năng đưa lên điện thoại. Mở godot/project.godot và F5. Bản đầu có đồng cỏ liên tục, nhân vật khớp, camera bốn khoảng cách và hai độ cao, xoay, cần cảm ứng, đi bộ tự động qua trạm, nhảy, một trại, đồng hồ và lưu cục bộ. Địa hình tính cao độ, vật trang trí chưa có đủ va chạm. Không nhầm với đầy đủ các tuyến web. Hai bản dùng khóa lưu riêng.
Web vẫn có bốn vùng cốt truyện và đồng cỏ 003, nay thêm cùng nhân vật và camera. Dữ liệu web cũ đọc được. Bản thử độc lập mở trên đồi và dùng khóa riêng. 17 mesh được chuyển thành MeshLibrary gốc.

## Bằng chứng và bước tiếp
- Godot 4.8 --headless chạy từ bản ZIP giải nén, không lỗi. Bài --test mô phỏng thao tác cảm ứng, 3 trạm, 4 camera, tối đa 49 ô, nhảy, lưu, trại, thời gian. Mở project bình thường ở chế độ headless thêm 4 khung. Không có kết quả render Godot trên thiết bị. Chưa có bộ xuất, APK, IPA hoặc TestFlight.
- Web đã chạy node tests/camera.cjs, tests/horizon.cjs, tests/meadow.cjs, tests/explore.cjs với DOM giả lập và CPU. Nhân vật cao lần lượt 111, 67, 31, 20 px tại 812×375 khi thử camera. Không suy rộng sang FPS hay Godot.
- Ưu tiên T04 trên máy có màn hình và điện thoại. Kiểm tra vật liệu, tầm nhìn xuyên cây, camera khi chạy dốc, ngân sách bộ nhớ và nút ở vùng khuyết. Đối chiếu trên iPhone 13 mini, Android và Safari. Bước 005 đề xuất chuyển 10 điểm khám phá có tên và đường về từ web vào Godot, sau đó các tuyến khác. Chưa triển khai. Không đưa khóa ký lên Git.
