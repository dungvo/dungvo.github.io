# V22 · Hai trận ở Làng Trăng

[Chơi trên Pages](https://dungvo.github.io/apps/games/light-quest/eclipse/godot-play/) · [Video đối chiếu V21 và V22](v22-village-comparison.mp4)

Trong **Vào Truyện**, chọn An, tới chỗ Thợ Lưu Giữ và thử ba lần J khi sói áp sát. Quan sát vệt dưới chân nó trước khi lướt tránh. Với Kha, bấm J từ xa và nghe âm chạm khi đạn tới đích. Để gặp Vệ Binh Chuông Tàn, trò chuyện với Thợ Lưu Giữ, thu hai mảnh ấn bằng E và đi qua trụ nghỉ tới đấu trường. Dấu vàng ở mặt đất chỉ mép đòn quét. Sau khi né, tận dụng lúc Vệ Binh thu tay để phản công. Luyện tập cho phép thử lại trận với nhân vật còn lại.

## Thay đổi khi chơi

- An lấy đà, chuyển trọng tâm vào chân trước rồi thu kiếm. Ba nhát có hướng vệt khác nhau. Tia va chạm đặt tại phần giao giữa tầm kiếm và thân địch. Nhát cuối có âm trầm và giữ tư thế trúng đòn lâu hơn.
- Kha thu trượng, vươn người phóng đạn và trở về tư thế đứng. Vệt sáng nối đầu trượng với đường bay. Âm bắn và âm trúng phát ở hai thời điểm.
- Sói hạ thân và báo hướng vồ sát mặt đất. Vệ Binh đánh dấu tầm quét từ chính vùng gây sát thương. Phản ứng giật người nằm trên sprite, do đó va chạm, bộ đếm hồi thế và nhịp vật lý vẫn tiếp tục.
- Chạm đánh và phím J được nhận ở cùng bước vật lý. Nền nút chạm trong hơn để nhìn qua được. Các dấu mốc ngoài khung nhìn ngừng dựng lại hình động và chế độ truyện bỏ qua phần chữ hồi chiêu đang ẩn.

## Đối chiếu

Video dùng renderer Godot 4.4.1 với cùng điểm đứng đầu trận và thời điểm bấm ở hai phiên bản. Vị trí xuất phát được đặt trước. Từ đó AI, máu, hoạt ảnh, đạn và va chạm chạy trong cảnh thật. Mỗi bên là cùng một phần cắt từ khung 960 × 540. Cứ ba bước hình lấy một khung, phát chậm còn nửa tốc độ. Video không thu âm.

| Cảnh | Phím J ở bước hình (60 Hz) | Quan sát |
| --- | --- | --- |
| An gặp sói hoặc Vệ Binh | 4, 20, 39 | Đầu kiếm và tia trúng, chân trụ, độ giật của địch |
| Kha gặp sói hoặc Vệ Binh | 4, 31, 58 | Tư thế thu và phóng, quãng đường đạn trước khi trúng |

Trong [tranh động tác đã duyệt](https://github.com/dungvo/dungvo.github.io/blob/main/apps/games/light-quest/eclipse/design/mockups/chuyen-dong-va-va-cham.webp), điểm sáng tập trung ngay nơi kiếm chạm và chân trụ có thể nhìn thấy trong tư thế vung. Bản chơi giữ hai mốc này ở tầm camera thật. Độ chi tiết của vải áo, bàn tay và số tư thế riêng vẫn thấp hơn tranh.

Để ghi lại, chạy từ thư mục có `project.godot` trên màn hình hỗ trợ OpenGL. Biến `ECLIPSE_REPLAY_DIR` có thể trỏ tới thư mục xuất ảnh. Mặc định là `visual-qa/village/`.

```sh
godot --headless --editor --import --quit
godot --audio-driver Dummy --fixed-fps 60 --script res://tests/village_replay.gd
godot --headless --fixed-fps 60 --script res://tests/touch_polish_test.gd
godot --headless --fixed-fps 60 --script res://tests/echoes_playthrough.gd
godot --headless --fixed-fps 60 --script res://tests/continuous_journey_test.gd
```

Bài thử cảm ứng kiểm tra nút đánh chạm và nhả giữa hai bước vật lý trong lúc giữ cần và nhảy, đạn của Kha, cú đánh hụt và phản ứng của Vệ Binh. Tuyến Gác Gửi Thư kiểm tra tiến độ qua rừng rồi quay lại làng sau khi mở lại bản lưu. Safari, độ trễ từ ngón tay đến màn hình và nhiệt trên iPhone 13 mini cần đo bằng thiết bị thật.
