# Kế hoạch P03
Dùng lại nhân vật và lớp điều khiển Godot. Dựng mốc cây và chòi nấm cố định, sinh cỏ theo từng đoạn có hạt giống ổn định. Đồng bộ gió với vật lý và hình ảnh. Lưu theo từng chặng và khi đi xa. Tách ô lưu và bản phát hành. Thử các cặp đường, ngắt dẫn đường, vượt ranh giới, tải lại, chơi lại và đối chiếu ảnh trước khi bàn giao Pages.

## Kiểm tra khi chơi

- [Lượt Chrome đầu](https://github.com/dungvo/dungvo.github.io/actions/runs/52046805600) cho thấy cờ có thể mất cột ở ngã ba. Các cột chung vật liệu được gom thành một nhóm quá dài. Chia nhóm theo đoạn 32 đơn vị, ẩn cờ xa và giảm sương để nhìn rõ mốc tiếp theo.
- Khi rời nhà Hạ, chỉ bắt đầu canh gió từ trạm giáp sân. Tách nhãn Mộc và Hạ trên bản đồ, thêm chi tiết cửa gỗ. Xem lại ảnh trước khi phát hành.
- Thử Godot 4.8 với bốn lựa chọn đi và về. Mô phỏng cần điều khiển chạy từng tuyến cả hai chiều, bù gió bằng hướng chạy, không dùng dẫn đường. Thử riêng bản lưu sau khi hoàn thành P02, kiểm tra lại từng byte. Ngắt dẫn đường ở vùng 3 rồi tiếp tục với bước thời gian đầu vào 16, 33, 130, 230 và 430 ms. Đây là bài kiểm tra logic, không đo FPS thiết bị.
- [Chrome sau chỉnh sửa](https://github.com/dungvo/dungvo.github.io/actions/runs/52047308977) hiển thị đủ cột cờ ở ngã ba, hòm thư và cửa gỗ. Lượt về dừng lần đầu dưới cờ ở mép sân, đúng trạm số 1. Tải lại ở vùng 3, hoàn thành 5/5 và bắt đầu lại 0/5.
