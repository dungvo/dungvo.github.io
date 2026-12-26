# Kế hoạch
Tiếp tục bản web độc lập. Thêm menu khoảng cách và độ cao, chuyển góc êm. Dựng nhân vật bằng các phần có khớp, cải thiện độ cong và chuyển màu địa hình. Kiểm tra camera, lưu, tạo khung hình, chạy lại ba bộ kiểm thử. Không chuyển engine khi chưa có yêu cầu chuyển.

Bổ sung sau phản hồi về engine. Dựng bản chơi riêng trên Godot 4.8 với cảnh 3D, camera, di chuyển và hoạt ảnh dùng chung hình học với web. Đóng gói project để mở trong Godot, kiểm tra chạy headless, giữ toàn bộ tuyến cũ trong bản web.

## Quyết định engine
Ưu tiên mã nguồn mở, không có ngưỡng doanh thu cho engine, có camera 3D, vật liệu, renderer mobile và khả năng xuất Android/iOS. Chọn [Godot MIT](https://godotengine.org/license/) và GDScript. Đối chiếu [điều kiện Unity Personal](https://unity.com/products) và [royalty Unreal](https://www.unrealengine.com/license). Yêu cầu nền tảng và phí phát hành được xem riêng. [Pingo Adventure](https://godotengine.org/showcase/pingo-adventure/) tham khảo môi trường tương tác. [Grounded](https://www.gamesradar.com/behind-the-tiny-biomes-and-giant-bugs-of-obsidians-grounded/) tham khảo cảm giác kích thước. [DrakkenRidge](https://unity.com/blog/drakkenridge-building-open-world-mobile-vr-rpg-unity-ecs) tham khảo phạm vi thế giới mở trên thiết bị giới hạn tài nguyên. Không nhập tài nguyên game bên ngoài.
