## Map 01 · Bến Sương · 21/12/2026

[Chơi thử](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/?v=4299074b) · [Xem clip](duel.mp4) · [Godot 4.4.1](https://github.com/dungvo/dungvo.github.io/actions/runs/50692063965) · [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/50692843626)

Nhánh PR #169. Tên nhân vật, chỉ số, các chiến tích và hai cặp boss là đề xuất để chủ dự án chơi thử. M1 đang thực hiện.

### Cách thử

1. Bắt đầu ván mới, qua ba câu thoại. Chạm địch để xem vùng nguy hiểm. Đóng bảng rồi di chuyển Aren đến bên trái Sói bóng và dùng Nguyệt trảm.
2. Mở Hành trình ở góc phải và chọn Tiếp viện. Xem sáu người, chọn một. Rian cơ động, Borin chắn đòn, Lyra bay qua rừng, Kiệt thiên về chí mạng, Ysa đánh xa, Sol mang thêm thuốc.
3. Thử mở rương, nhận bình hồi lực từ bác lái thuyền, lấy vũ khí dự phòng từ lò rèn hoặc nhận binh thư ở nhà trưởng làng. Ba chiến tích là thăm hai nhà trong bốn lượt đầu, giữ cả đội sống và thắng trong mười lượt.
4. Lượt 5, ở lại đối đầu Thạch vệ và Kỵ sĩ sương hoặc theo đường đông dưới mưa gặp hai kẻ truy đuổi, Phi long và Tam Xà. Đến cạnh hai người lạ để cứu. Mỗi boss tăng 3 Công từ đầu lần giao chiến khi HP còn tối đa một nửa.

### Phạm vi thực tế

- 11 lớp đồng minh gồm ba người đầu trận, sáu lựa chọn ở bến và hai nhân vật được cứu. Tối đa sáu người một ván. Có 11 kỹ năng chủ động, 22 vũ khí thuộc 11 cặp, 3 vật phẩm tiêu hao. Quà lò rèn phụ thuộc người ghé. Không ép chuyển nghề.
- Giữ ba quái mở màn, hai kẻ truy đuổi và bốn boss trên cả hai nhánh. Không gặp hết trong một ván. Bản lưu cũ sau lựa chọn giữ nguyên đội hình cũ.
- Dùng lại TacticalGrid, TurnController, Progression, MissionGate, counter_stage, aren_motion, battle_cinema và battle_fx. Phông cảng, 64 khung cho 16 đơn vị và 25 ô vật phẩm là hình mới tạo cho AOS. Không thêm thư viện hay tài nguyên thương mại.

### Kiểm tra

Source 4299074bed175176d0bc3c13173104fb82c46008 · preview bff9557d1072f84c38729088bf2380798e53610f.

Đối chiếu [trước](../map01-touch/touch-selected.png) và [sau](selected.png). [Bảng tiếp viện](roster.png) · [Tầm đánh](scout.png) · [Cầu phía đông](bridge.png) · [Xung phong](charge.png) · [Phong dực](sky.png) · [Đòn kiếm](impact.png) · [Phản kích](counter.png).

Clip ghép từ ảnh game chạy ở 24 fps. Cảnh đi bộ và giao chiến với sói dùng lệnh chơi thật. Thẻ tuyển quân và toàn cảnh hai nhánh dừng hình để dễ đọc. Trong hai cảnh đấu boss, bài kiểm thử cho địch giữ vị trí tới lượt 5 và dùng lệnh di chuyển, đánh thật. Hai lượt chơi đến hết bản đồ với AI chạy riêng trong test_coastal_playthrough. Không dùng thời gian clip để suy ra thời lượng chơi.

Đã thử sáu cách cân bằng. Bài chơi tự động thắng lượt 9 và 11, trước đó là 5 và 7. Sửa sói quay sai hướng, căn lại chân theo từng khung, giảm dung lượng texture trong gói xuất và kiểm tra lại cảnh đánh. 22 bộ thử, Web desktop, cảm ứng giả lập và lưu sau khi tải lại đã qua. Kiểm tra Pages và production.py --check chạy ở commit lưu bằng chứng. Xem kết quả CI mới nhất của PR.

Chưa kiểm chứng Safari trên iPhone thật. Tiếp tục trao vật phẩm, cứu muộn và cân bằng theo phản hồi. Chưa nghiệm thu M1. Map 2 chỉ có cờ mở khóa.

[28 ván thử cân bằng](balance.md) · [Sáu tiếp viện](roster.jpg) · [Đội ở bến](party.png) · [Cảnh đánh trên Web cảm ứng giả lập](duel-touch.png).
