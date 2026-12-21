# Bến Sương · Lệnh chiến thuật và cảnh đấu theo địa hình

[Chơi thử](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/?v=5529eef1) · [Hồ sơ nhân vật](review.jpg) · [Hai lượt đồng minh và trận gặp Varen](turns.mp4) · [Nguyệt trảm](duel.mp4)

![Thao tác trên Chrome giả lập cảm ứng](mobile.jpg)

## Cách chơi thử

1. Mở [Bản đồ](atlas.png). Chạm tên quân để xem hồ sơ hoặc Tìm ô để đến vị trí. Chọn Aren rồi chạm ảnh góc dưới bên trái để xem [chỉ số](profile.png), vũ khí, vật phẩm, [kỹ năng](skills.png) và tăng cấp.
2. Đi tới [nhà ngư dân](house.png) để nhận thuốc. Trong ván mới, tiến đến ô ngay bên trái con sói. Từ [menu dọc](orders.png), chọn Nguyệt trảm, [chọn kiếm](weapons.png), chạm sói rồi [so sánh kiếm sắt và kiếm bạc](forecast.png). Hủy trước khi xác nhận giữ nguyên lượt dùng kiếm và chiêu. HP dự báo giả định đòn thường trúng và chưa tính chí mạng. Đổi vũ khí đang cầm ngay trong Túi đồ.
3. Từ vị trí ban đầu, đi một ô sang phải để đứng cạnh Lia. [Trao đổi](trade.png) cho phép đưa hoặc nhận một thuốc, bình lực hoặc binh thư. Xác nhận chuyển đồ dùng hành động của người chủ động.
4. Thử vòng lên phía bắc hoặc xuống phía nam lấy đồ, đón quái và qua bãi cạn. Rừng tăng 1 thủ và 15% né. Trận cận chiến lấy cảnh theo ô của người bị đánh. Đánh xa giữa hai vùng sẽ ghép hai phông theo vị trí của quân.
5. Chọn đi cứu ở lượt 5. Sau cảnh giới thiệu, mỗi lượt đồng minh sẽ cho Ilyra đi trước, Maerin đi sau. Quân truy đuổi hành động tiếp theo, cuối cùng đến quái vật. Đứng cạnh một người còn sống rồi chọn Cứu. Nếu cả hai gục trước khi gia nhập, nhiệm vụ giải cứu thất bại. Sau khi gia nhập, kết thúc ghi nhận số người sống. [Kết quả theo đội hình](balance.md).
6. Vào Hành trình → Cài đặt → Chuyển động để đặt tốc độ đi và bật tóm tắt trận đánh riêng cho ba nhóm. Các ván mới có thêm vũ khí dự phòng với ba lần dùng. Bản lưu cũ giữ đội hình và túi đồ của ván đó.

## Ảnh đối chiếu

| Chọn Aren ở bến tàu trước đây | Thẻ vũ khí và hồ sơ hiện tại |
|---|---|
| ![Trước](../map01-pursuit/view.png) | ![Sau](selected.png) |

![Tám cảnh đấu lấy từ vị trí trên bản đồ](stages.jpg)

![Thứ tự quân đồng minh và trận đấu với chỉ huy](ally.jpg)

## Nguồn và giới hạn

Ảnh giao diện Web được chụp trong Chrome giả lập cảm ứng 812 × 375. Hai video lấy từ Godot 4.4.1 ở 24 khung hình mỗi giây. Clip lượt ghép hai đoạn riêng. Để đặt vị trí ghi hình cho lượt 5, kịch bản bỏ qua di chuyển địch đầu ván. Tám cảnh chiến đấu dùng cùng cặp quân đặt trước rồi cho đánh thật. Hai bài chơi hết màn dùng lượt địch thật.

Bản này dùng lại hệ thống lưới, luật giao chiến, trang bị, giao diện và đồ họa của AOS. Tám phông nền tạo riêng được lưu trong một ảnh ghép. Không có thư viện ngoài mới. Các kết quả đo đường đi chỉ phản ánh chi phí tính toán. Cần thử tiếp trên Safari iPhone thật.

[Lần kiểm thử đầu](https://github.com/dungvo/dungvo.github.io/actions/runs/50741131543) cho thấy sau khi đóng bảng, con trỏ ở sát mép trên làm camera cuộn và chọn lệch ô. Đã dừng cuộn cho tới khi con trỏ di chuyển trở lại. [Lần thứ hai](https://github.com/dungvo/dungvo.github.io/actions/runs/50742219925) có một điểm ảnh trong nút tốc độ lệch một đơn vị màu. Bài thử nay đối chiếu cả ba nhãn sau khi tải lại, có tính sai số làm tròn một đơn vị RGB. Đã vẽ trực tiếp mũi tên HP và dấu địa điểm để tránh thiếu ký tự trên Web. Đòn kết liễu không còn trừ HP dự báo do phản công. Khi kiểm tra ảnh, đã phát hiện hai ô rừng và đồng cỏ gán nhầm, đổi lại vị trí và thêm hai kiểm thử. Godot nén phông khi xuất Web để giảm kích thước gói dữ liệu.

[Nhật ký kiểm tra bổ sung](checks.txt) · [Mã kiểm tra bản xuất](web-checksums.txt)

[Play](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/?v=5529eef1) · [Godot 4.4.1](https://github.com/dungvo/dungvo.github.io/actions/runs/50813796102) · [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/50815639671)

Nguồn 5529eef18ed9ef27512fbffc866027f577bf8cb1 · bản Web 4ef82af771a4766f74962d587fc0490149256c08. Kiểm tra đường dẫn công khai, SHA-256 và production.py --check trong CI của commit bằng chứng.
