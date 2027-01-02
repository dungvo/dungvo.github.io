# Visual 2.0 asset registry
Mỗi asset cần tên/path, tác giả, URL nguồn, giấy phép/version, ngày truy xuất, thay đổi, attribution và quyền phân phối Web/native. Reference ≠ production asset; xem ART-DIRECTION.md. Giữ attribution engine và asset hiện có.

## VB01 r1 · 01/01/2027
- Little Realms, hình học và vật liệu nguyên bản tạo bằng mã cho dự án. Nguồn [grove_art.gd](godot/grove_art.gd), [grove_light.gd](godot/grove_light.gd), [grove_paint.gdshader](godot/grove_paint.gdshader). Thân khế, quả, lá, đất, hang, cầu, nhà, đom đóm và nhân vật Cute thử nghiệm được tạo lúc chạy. Dùng trong bản native và Web của dự án. Không có tài sản bên thứ ba nhập vào hoặc ảnh tham khảo đóng gói. Chưa cấp giấy phép tái phân phối riêng cho mô hình.
- Dùng lại trình tải và SVG của dự án từ F01 với lời dẫn mới. Dùng Godot Engine Web 4.4.1 dùng chung từ astral-oath-saga/releases/lab-03, [Godot contributors, MIT và thông báo bản quyền](https://godotengine.org/license/). Giữ liên kết giấy phép trên màn tải. Không thêm nhạc.

## VB01 r2 · 01/01/2027
Hai nhân vật Cute và Adventure, tóc, kính, phụ kiện, dây leo và lá được tạo bằng mã gốc trong [grove_art.gd](godot/grove_art.gd). Vân thân cây tạo bằng FastNoiseLite tích hợp Godot và hàm tuần hoàn, áp theo tọa độ UV của từng đoạn thân và rễ. Vật liệu trong [grove_paint.gdshader](godot/grove_paint.gdshader). Cùng phạm vi sử dụng và liên kết giấy phép Godot như r1. Không nhập ảnh tham khảo, âm thanh hoặc mô hình ngoài.

## VB01 r3 · 01/01/2027
Cute do dự án Little Realms tự dựng. Nguồn [Scout.blend](art/cute/Scout.blend) và [scout.py](art/cute/scout.py), Blender 4.3.2. Xuất [ScoutCute.glb](godot/ScoutCute.glb), hiển thị qua [shader riêng](godot/scout_cute.gdshader). Dùng trong Web và native của dự án. Hình học, màu đỉnh và phụ kiện tạo mới. Không tái phân phối ảnh 1 hoặc tài sản bên thứ ba. MPFB2 được khảo sát, không dùng tài nguyên MPFB2. Giữ ghi công Godot như r1.

## VB01 r4 · 01/01/2027
Cùng tác giả và phạm vi sử dụng như Cute r3. [scout.py](art/cute/scout.py) tạo thêm lọn tóc cong, tách đầu gối, giày và khăn, [export_scout.py](art/cute/export_scout.py) xuất từ bản sửa thủ công. [grove_paint.gdshader](godot/grove_paint.gdshader) dùng vân có sẵn để giảm phản quang. Không dùng ảnh mẫu, texture, rig hay chuyển động ngoài. Ảnh ba góc Blender là Concept Art. Ảnh chụp gameplay do dự án ghi trực tiếp trong Chromium.

## S01 · Tiếng gọi sau mưa
Dự án Little Realms tái sử dụng ScoutCute.glb, Adventure, cầu, cây và shader tự tạo của VB01 r4 (xem bên trên). Phòng, sách, Lăng Kính, chậu cây, cửa sổ và ánh sáng do dự án tạo bằng GDScript và shader trong study.gd, study.gdshader. Cùng điều kiện phân phối trong dự án, không dùng ảnh tham khảo hoặc các tài nguyên bên ngoài. Giữ giấy phép Godot và attribution của phiên bản gốc.

## Chapter 03 · Con đường trở về · 02/01/2027
- [scenes.webp](art/chapter-03/scenes.webp) (2172×724, 3×2 atlas): 6 concept art cảnh làng, bàn nghiên cứu, tập luyện, balo, bọ, máng nước/đèn chiều. Tạo mới bằng OpenAI ImageGen theo mô tả nguyên bản Little Realms; không dùng ảnh reference hoặc asset bên thứ ba. Chuyển PNG sang WebP để hiển thị trên Pages; CSS crop theo ô. Dùng minh họa trong dự án, không tuyên bố có giấy phép tái phân phối riêng.
- [items.webp](art/chapter-03/items.webp) (1254×1254, 3×3 atlas): 9 concept art vật phẩm. Cùng nguồn, điều kiện sử dụng, phương thức chuyển đổi và hiển thị. Tất cả là Concept Art, không phải Actual Gameplay. Không đưa ảnh tham khảo cũ lên public.
