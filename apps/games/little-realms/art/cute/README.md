# Cute · VB01 r4

Mẫu 3D nguyên bản dựng bằng Blender 4.3.2 cho Little Realms, lấy ảnh số 1 của người chơi làm định hướng tạo hình. Không nhúng ảnh tham khảo. [Scout.blend](Scout.blend) là nguồn chỉnh sửa, [ScoutCute.glb](../../godot/ScoutCute.glb) là tệp chạy trong Godot. Mỗi khối có tọa độ xoay riêng. Màu ở thuộc tính Paint của lưới, shader thời gian thực dùng COLOR_0. Không cần plugin ngoài.

- Để sửa thủ công, mở bản sao Scout.blend và giữ tên Head, Coat, Scarf, LeftLeg, LeftShin, LeftBoot, LeftArm, RightLeg, RightShin, RightBoot, RightArm cùng tâm xoay. Xuất GLB với vertex colors, +Y Up. Không gộp các khối.
- Để dựng lại từ mã, tạo nhánh riêng rồi chạy `blender -b --factory-startup -P art/cute/scout.py` từ thư mục little-realms. Lệnh ghi lại cả hai tệp. Không chạy sau khi chỉnh tay nếu chưa sao lưu. Chỉ thêm `-- preview` nếu cần hình duyệt ngoại tuyến ở /tmp/scout.png.
- Dùng `python3 play/build_visual.py` đóng gói r4. Mở GroveLight.tscn để thử trong Godot, chạy tests/vb01.json và tests/vb01-browser.cjs. Web đọc GLB bằng GLTFDocument. Lệnh C đổi nhân vật.
- Game điều khiển 11 bộ phận theo quãng đường. Chưa có bộ xương biến dạng da, chuyển động ngón tay hoặc nét mặt. Đây là thử nghiệm so sánh tạo hình.
- Xem màu trong Blender bằng Material Preview. Để dựng ảnh ba góc ngoài game, chạy `cd art/cute && blender -b Scout.blend -P turnaround.py` từ thư mục little-realms. Kết quả ghi vào turnaround.jpg. Dùng ảnh chụp trực tiếp trong Godot Web để đánh giá khi chơi.
- Xuất sau khi chỉnh tay bằng `blender -b art/cute/Scout.blend --python-exit-code 1 -P art/cute/export_scout.py -- godot/ScoutCute.glb` từ thư mục little-realms. Tệp mới ghi đè GLB, giữ nguyên .blend. Không áp dụng scale của Head vào lưới nếu vẫn giữ code r4 và muốn so đúng tỉ lệ.
