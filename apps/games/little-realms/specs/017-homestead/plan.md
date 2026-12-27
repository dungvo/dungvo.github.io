# Kế hoạch
1. Đặt gốc ở khu vườn tí hon, một mét bằng 36 đơn vị. Tách khu đất và căn nhà khỏi dữ liệu nhiệm vụ. Dùng chung tọa độ cho hình khối, giới hạn đi bộ, sơ đồ và tìm đường. Thêm vùng đi được bên ngoài vườn thay cho viền cây giả.
2. Dựng nhà mái ngói, hai lối qua sảnh, phòng khách, bếp, khu tắm, phòng ngủ và phòng nghiên cứu. Thêm cây, chòi, vườn trái cây và rào. Nối tương tác, camera và lưu.
3. Chạy nguồn và gói, đối chiếu các hướng đi với vật cản, thử giao diện, sửa góc nhìn theo ảnh thật. Chơi lại trên Pages và cập nhật bàn giao.

## Đối chiếu và điều chỉnh

- Web dùng Godot 4.4.1. Đã thay phép co giãn Basis chỉ có trên bản mới bằng phép nhân ma trận tương đương.
- Lần đầu rà đường, vài ô lưới nửa mét nối hai điểm ở hai phía của một vách mỏng. Bây giờ mọi đoạn đều kiểm tra giao với toàn bộ bề dày tường và rộng vai. Tí hon đi từ cống vào nhà được. Dưới cống vẫn phải đi tới chỗ thoáng trước khi lớn lên.
- [Năm lượt trên Chrome](https://github.com/dungvo/dungvo.github.io/actions/runs/52119166826) cho thấy góc máy sau nhà bị tán cam chắn, bếp và phòng nghiên cứu nhìn quá gần. Nâng tán, đổi điểm đứng, thêm đèn bàn trà và gạch bồn tắm, chỉnh lại ánh sáng rồi kiểm tra tiếp trên [bản sau chỉnh sửa](https://github.com/dungvo/dungvo.github.io/actions/runs/52119739799).
