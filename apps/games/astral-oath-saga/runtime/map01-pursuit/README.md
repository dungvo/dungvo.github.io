# Bến Sương · Đoàn quân qua cầu

[Chơi thử](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/?v=267023c3) · [So sánh trước và sau](compare.mp4) · [Truy đuổi và đấu chỉ huy](pursuit.mp4) · [Giao chiến ở tốc độ mặc định](duel.mp4) · [Kiểm tra đội hình](balance.md)

### Thử trong game

1. Vào ván mới. [Bác lái thuyền](dock.png) đứng cạnh bến, có mái chèo và cử động chào. Chạm vào quân, đi đến ô cạnh bác để nói chuyện.
2. Trong [Hành trình → Cài đặt](settings.png), chạm từng mục để đổi. Tốc độ gồm Điện ảnh, Vừa và Nhanh. Góc nhìn gồm Toàn cảnh, Rộng và Gần. Mặc định là Điện ảnh, hiệu ứng đầy đủ và Rộng. Nút Bỏ qua vẫn hoạt động.
3. Lượt 5, [hai người chạy qua đường phía đông](pursuit.png). Đội truy đuổi có bảy người, gồm Đại úy Varen cưỡi ngựa trắng cùng sáu thuộc cấp. Trong sáu thuộc cấp có bốn kỵ binh và hai lính kiếm. [Chọn đi cứu hoặc ở lại làng](choice.png).
4. Chạm lính truy đuổi để xem tên mục tiêu. Trước khi được cứu, cả hai người chạy về làng mỗi lượt cho tới khi bị chặn. Giải vây bằng cách đến kề một trong hai và chọn Cứu. Sau đó hãy giữ Ilyra sau đội hình, vì quân truy đuổi vẫn bám theo cô bé.
5. Nếu ở lại, đoàn người rời đi. Hai quái vật tấn công làng thuộc nhánh bảo vệ làng riêng. Các bản lưu cũ sau quyết định không tự thay đổi số địch.

### Hình ảnh và thử nghiệm

[Cảnh đánh trước](../map01-tides/duel.mp4) · [Cảnh đánh mới](duel.mp4) · [Góc nhìn trước](../map01-tides/selected.png) · [Góc nhìn mới](view.png) · [Bên cầu](bridge.png) · [Chỉ huy](captain.png) · [Nguyệt trảm](volley.png) · [Phản đòn](counter.png)

Video ghi từ cảnh Godot 4.4.1 ở 24 khung hình/giây. Kịch bản ghi hình chuẩn bị vị trí bằng cách cho địch đứng yên trong bốn lượt đầu. Video truy đuổi ghép đoạn chạy, giữ khung lựa chọn 1,5 giây và một đòn tấn công lên chỉ huy. Video giao chiến trình chiếu chuỗi liên tục ở nhịp mặc định. Trong video so sánh, hai cảnh Nguyệt trảm cùng bắt đầu ở giây thứ 2,5. Khi cảnh cũ kết thúc, khung trên giữ hình cuối. Đoạn ở cầu so sánh ảnh tĩnh bản cũ với cảnh chạy của bản mới. Các bài kiểm thử đánh đến hết hai nhánh sử dụng lượt địch thật.

Dùng lại lưới di chuyển, điều phối lượt, hệ thống dự đoán giao chiến, camera, khung diễn hoạt, tạo hạt và menu sẵn có. Hai atlas hình gốc được tạo riêng cho AOS. Không thêm plugin hoặc sao chép tài nguyên bên ngoài. Tên chỉ huy, chỉ số và quân số là đề xuất thử nghiệm.

Source 267023c303b5ae2a7aa8e4b422064bc93c957ad6 · [CI](https://github.com/dungvo/dungvo.github.io/actions/runs/50696574785) · bản Web a7c51d7b7cb33594d65a87144528d6b5f9077fcc · [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/50697487228). Bộ kiểm tra đường dẫn công khai và production.py --check chạy ở commit bằng chứng. Còn cần thử Safari trên iPhone thật và nghiệm thu của chủ dự án.
