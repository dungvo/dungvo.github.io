# Little Realms • 003 • 26/12/2026
[PR #176](https://github.com/dungvo/dungvo.github.io/pull/176) · little-realms/001-lotus-frontier → main. Base 4662d9d5f1a7fa97be4a940331be6b542dba2b4b. Gameplay a99d056f773c3ebc87b6600e75c3a2bcf65e51fc. Kiểm tra lại HEAD, PR và CI. Chưa xác nhận phát hành.

## Phiên tiếp theo
Chạy node specs/session.cjs. T04 của 001–003 vẫn mở. Kiểm tra Safari iPhone 13 mini, bố cục ngang và dọc, nút tầm nhìn V, kéo cần ngắt dẫn đường, cuộn danh sách trại, nạp lại. Đo FPS, thời gian dựng ô đầu và bộ nhớ WebGL qua nhiều vùng. Kiểm tra cây gần che camera, độ trễ khi tới ô mới, va chạm và đổi cỡ khi xa trung tâm. Mô hình trang trí có thể đi xuyên. Đường chân trời là phông nền. Tránh hứa vô hạn về độ chính xác tọa độ. Giữ khóa lưu và bit trước đây. Chỉ merge khi được phép.

## Bằng chứng
- node tests/horizon.cjs chạy từ Đồi ngắm cảnh theo 4 hướng x 5 trạm. Vẫn đang di chuyển sau mỗi lượt. Tối đa 49 ô động, so sánh lại hình học ô cũ sau khi ra xa, mở lại 3 trại và đổi tầm nhìn. Bản chạy thử riêng bắt đầu ở đồi với kính, đã thử tự đi hướng đông. Repo bắt đầu ở làng.
- node tests/meadow.cjs kiểm tra 10 điểm, thời gian, lưu, đổi cỡ. node tests/explore.cjs kiểm tra 6 đảo và Lam. Dùng DOM giả lập và bộ dựng CPU. Đã xem các khung 812×375, chưa kiểm tra WebGL hoặc thiết bị.
- Lối vào qua bản đồ vườn hoặc hồ → Đại đồng cỏ → Hành trình. Tạo địa hình theo tọa độ, 8 kiểu cảnh, mưa theo ngày, hoa thay đổi kích thước, xóm kiến thêm nhà đến 7. Chưa có mô phỏng xã hội hay sinh thái đầy đủ. Ý tưởng 004 là các tuyến dọc thân cây, hang kiến hoặc rễ sen, chưa triển khai.
