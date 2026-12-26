# Little Realms • Đại đồng cỏ
Bản chơi thử 3D gốc. Mở Godot 4.8 bản tiêu chuẩn, chọn Import, chọn project.godot rồi nhấn F5. Cảnh chính tạo thế giới lúc chạy nên trình soạn thảo có thể chỉ hiện nút gốc trước khi bấm Play. Không cần trình duyệt, Node hoặc tiện ích bổ sung để chơi.

## 006 • Ba mảnh nắng
Ấn G hoặc chọn Lớn lên khi đang ở đồng cỏ. Đi bộ trong sân hoặc dùng các phím 1, 2, 3 để tự đi tới vòng sáng. Bấm G lần nữa khi hiện Thu nhỏ. Nhân vật sẽ tự đi đoạn cuối. Kéo cần để tự điều khiển. Dùng R hoặc Về vị trí cũ ở sân để quay lại đúng nơi vừa rời đồng cỏ.

| Cổng trong sân | Nơi nhận mảnh | Thời điểm |
| --- | --- | --- |
| Chậu đất | Tổ Kiến Đỏ | Từ 06 giờ đến trước 18 giờ |
| Vườn cúc | Đồi Hoa Dại | Bất kỳ |
| Hồ sao | Bãi Đom Đóm | Từ 18 giờ đến trước 06 giờ |

Nếu đến sai giờ, đứng ở điểm đến, mở Bản đồ và nghỉ đến sáng hoặc tối. Lớn lên để chọn cổng kế tiếp. Đủ ba mảnh sẽ mở nút Bay. Nhấn B để cất cánh hoặc hạ xuống. Cánh giữ độ cao tự động trên địa hình và tốc độ bay gấp đôi chạy bộ. Sân nhà là một khu vực có ranh giới. Mỗi giây chơi ở sân tương ứng một giây đồng hồ sân. Đồng cỏ vẫn sinh địa hình khi đi xa ngoài bản đồ.

## 005 • Mười điểm khám phá
Chọn Bản đồ hoặc nhấn M. Chạm số trên bản đồ hay chọn tên bên phải rồi bấm Đi bộ. Các chấm sáng chỉ lối, tự đi có thể ngắt bằng cần trái hoặc nút Dừng. Đến trong vòng tròn để mở Đi nhanh và lưu dấu. Nút Về đồi đưa bạn về điểm bắt đầu, giữ nguyên trại và tiến độ.

Thử Tổ Kiến Đỏ lúc 7 giờ và Bãi Đom Đóm lúc 20 giờ. Bản đồ cho phép nghỉ đến sáng hoặc tối. Dấu chấm đỏ chỉ vị trí nhân vật hoặc hướng nếu đã đi ngoài bản đồ. Các đường trên bản đồ là sơ đồ, đường tự đi được tính riêng để tránh chướng ngại chính.

## Điều khiển
- Chọn Gần, Vừa, Xa, Toàn cảnh hoặc bấm V. Nút Nâng cao hoặc C thay đổi độ cao. Vuốt bên phải hoặc kéo chuột để xoay.
- Dùng cần trái, WASD hoặc phím mũi tên. Nhấn Nhảy hoặc phím cách. Tự đi hoặc T đưa nhân vật dọc đường qua các trạm. Di chuyển bằng tay để dừng.
- Cắm trại đặt một mốc mới. Về trại đưa nhân vật về mốc đó. Lưu tự động trong user://meadow.cfg. Trò chơi có khóa lưu riêng với bản web.
- 240 giây chơi = một ngày tí hon = 5 giây ngoài sân.

## Phạm vi
Phiên bản này có bản đồ và mười địa điểm đồng cỏ, kiểm tra dáng đi, góc máy, địa hình, trạm, côn trùng và ánh sáng. Một số vật trang trí có thể đi xuyên qua. Khu phố, hồ sen, thành phố trong giọt sương và tuyến nhiệm vụ đầy đủ hiện có ở bản web. Đây là dự án nguồn, chưa phải ứng dụng cài trên điện thoại.

## Phát triển
Meadow.tscn dùng meadow.gd cho vòng chơi, HUD và lưu. terrain.gd tạo địa hình theo tọa độ và gom cây cỏ bằng MultiMesh. explorer.gd điều khiển các khớp. scout.res là MeshLibrary đã dựng sẵn. Bộ dựng Mobile, MSAA 2×. Kiểm tra từ thư mục dự án bằng lệnh sau.

    godot --headless --path . -- --test
    godot --headless --path . --script atlas_test.gd
    godot --headless --path . --script routes_test.gd
    godot --headless --path . --script lens_test.gd

Bản lưu kiểm thử tách riêng và tự xóa. Kiểm tra hiển thị thật trên iPhone và Android trước khi phát hành. Tài liệu [Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html), [iOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html) và [giấy phép Godot](https://godotengine.org/license/). Khi phân phối kèm engine cần giữ thông báo bản quyền, giấy phép và thông tin thư viện liên quan.
