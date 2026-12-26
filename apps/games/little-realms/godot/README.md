# Little Realms • Đại đồng cỏ
Bản chơi thử 3D gốc. Mở Godot 4.8 bản tiêu chuẩn, chọn Import, chọn project.godot rồi nhấn F5. Cảnh chính tạo thế giới lúc chạy nên trình soạn thảo có thể chỉ hiện nút gốc trước khi bấm Play. Không cần trình duyệt, Node hoặc tiện ích bổ sung để chơi.

## Điều khiển
- Chọn Gần, Vừa, Xa, Toàn cảnh hoặc bấm V. Nút Nâng cao hoặc C thay đổi độ cao. Vuốt bên phải hoặc kéo chuột để xoay.
- Dùng cần trái, WASD hoặc phím mũi tên. Nhấn Nhảy hoặc phím cách. Tự đi hoặc T đưa nhân vật dọc đường qua các trạm. Di chuyển bằng tay để dừng.
- Cắm trại đặt một mốc mới. Về trại đưa nhân vật về mốc đó. Lưu tự động trong user://meadow.cfg. Trò chơi có khóa lưu riêng với bản web.
- 240 giây chơi = một ngày tí hon = 5 giây ngoài sân.

## Phạm vi
Bản đầu kiểm tra dáng đi, góc máy, địa hình, trạm, côn trùng và ánh sáng. Một số vật trang trí có thể đi xuyên qua. Khu phố, hồ sen, thành phố trong giọt sương và tuyến nhiệm vụ đầy đủ hiện có ở bản web. Đây là dự án nguồn, chưa phải ứng dụng cài trên điện thoại.

## Phát triển
Meadow.tscn dùng meadow.gd cho vòng chơi, HUD và lưu. terrain.gd tạo địa hình theo tọa độ và gom cây cỏ bằng MultiMesh. explorer.gd điều khiển các khớp. scout.res là MeshLibrary đã dựng sẵn. Bộ dựng Mobile, MSAA 2×. Kiểm tra từ thư mục dự án bằng lệnh sau.

    godot --headless --path . -- --test

Bản lưu kiểm thử tách riêng và tự xóa. Kiểm tra hiển thị thật trên iPhone và Android trước khi phát hành. Tài liệu [Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html), [iOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html) và [giấy phép Godot](https://godotengine.org/license/). Khi phân phối kèm engine cần giữ thông báo bản quyền, giấy phép và thông tin thư viện liên quan.
