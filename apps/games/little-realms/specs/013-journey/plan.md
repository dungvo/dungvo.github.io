# Kế hoạch

Dựng một cảnh Journey làm gốc, lần lượt nạp các cảnh Godot 4.8 trong cùng gói Web. Tách dữ liệu hành trình khỏi ô từng bản cũ, giữ thành tích khi chơi lại. Gắn lối vào trên menu 008 và bản thử rời. Mỗi đoạn kết có lời dẫn vào đoạn kế tiếp. Tạo cảnh Khe lá với hai bờ, mặt nước, cuống, dây và kho hiên. Dùng chung hệ di chuyển, camera, ba lô và điểm lưu. Xác minh bản nguồn, gói, đường chơi xuyên suốt và bản công khai trước khi bàn giao.

## Đối chiếu hình ảnh và hành trình

- [Lượt P04 đầu](https://github.com/dungvo/dungvo.github.io/actions/runs/52049453597) cho thấy nút Hành trình đè lên tên nhiệm vụ lúc mở ba lô. Bóng chân và vệt chỉ đường bị phóng thành khối cầu, ký hiệu hoàn thành thiếu phông. Đưa nút sang góc phải khi dừng, giữ tỷ lệ từng trục, thay ký hiệu bằng chữ và xoay máy khi ngắm hiên.
- Trong lượt sau, đèn, dây và mảnh bản đồ hiện trên nhân vật sau khi nhận. Sau khi trượt, người chơi đi theo hàng đèn đến nói chuyện với Hạ ở cổng làng. Lượt quay về dùng lại cùng sợi chỉ.
- Trên Godot 4.8, cả mã nguồn và gói đều hoàn tất P00–P04, quay về, tháo chỉ và bắc lại. Đã chạy lại năm bài kiểm tra Node, bốn cảnh cũ và các bài kiểm tra Meadow, Atlas, Routes và Lens. Dùng thư mục dữ liệu tạm để đối chiếu bốn ô cũ trước và sau khi nhập.
- [Kiểm tra riêng bản rời và P04](https://github.com/dungvo/dungvo.github.io/actions/runs/52049822718) mở được cả bốn đường cũ, nhập dây đeo từ P01 rồi tải lại ở P02. Lối vào thẳng khe lá chỉ ghi một chặng sau khi gặp Hạ.
- Lượt xuyên suốt đầu vượt giới hạn đợi ở đoạn mang đèn về hiên trên Chrome dùng đồ họa phần mềm. Giảm tầm dựng cây ở P00 khi chơi liền mạch, tắt đèn ở xa và tăng tốc dẫn đường, giảm tốc khi gần đích. Thử riêng với sáu khoảng thời gian khung hình từ 16 đến 550 ms. Đối chiếu lại bằng [bài chơi từ đầu](https://github.com/dungvo/dungvo.github.io/actions/runs/52050138680).
