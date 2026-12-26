# M1 · Đối chiếu 12 gói ngày 26/12/2026

Đây là bảng kiểm để tiếp tục T004. Xem tiêu chí đầy đủ trong [Master Plan](../../MAP-01-PRODUCTION-PLAN.md). Các bằng chứng dưới đây không thay cho nghiệm thu.

| Gói | Bằng chứng đã có | Cần làm tiếp |
|---|---|---|
| 01 Nền tảng | Tái sử dụng TurnController, Progression và Ascension, không thêm plugin | Kiểm tra nguồn nếu thêm hình mới |
| 02 Camera | test_coastal_touch, test_map_navigation, kéo bám đúng tay | So sánh trên cùng GPU thật khi cuộn đến mép, cả ba mức zoom |
| 03 Lệnh | test_field_orders, test_panel_idle, Chrome mở hồ sơ và chọn vũ khí | Đã thử 7 lệnh trên hai trang trong CI 51915143584. Kiểm tra cảm giác bấm trên iPhone |
| 04 Bản đồ | 40×30, ảnh dock và tám nền stage trong CI | Soát lại ô chắn và lối qua sông bằng mắt ở zoom nhỏ |
| 05 Nhân vật | Hoạt ảnh đi theo khoảng cách, ba nghi thức chuyển nghề | Chưa có bộ sprite đi và đánh riêng cho nghề mới. Không dùng chân dung để coi là đã thay bộ sprite |
| 06 Chiến đấu | test_combat_rules, test_coastal_playthrough, thực hiện và bỏ qua Nguyệt trảm trên Web | Tối ưu p95 cảnh đánh, kiểm tra đòn kết liễu và phản đòn của kỹ năng II |
| 07 Tiến trình | test_coastal_promotion, kiểm tra quà, cấp, hủy, xác nhận, tải cũ và mới, route.gd có AI thật | Chrome cảm ứng giữ nghề và số Ấn sau khi tải lại. Còn Safari thật |
| 08 Làng | coastal.json có bốn nhà, một người lái thuyền và các điểm thu thập | Rà sự đa dạng hội thoại, gợi ý đường đi, số lượng nhà và NPC chỉ là đề xuất |
| 09 Mở màn | test_coastal và ảnh opening, dock | Đo thời gian người mới đi từ bến đến khi có lựa chọn |
| 10 Rẽ nhánh | test_coastal_chase, test_coastal_fork, route.gd | Đã thử riêng từng người, Maerin được cứu lượt 14 trong trận AI. Cần thêm đường chơi từ đầu chỉ còn Ilyra |
| 11 Kết quả | Hai đường thắng, cờ mở M2, game over, lưu riêng và quay lại lượt 5 | Thắng lượt 16 khi cứu muộn trên 4.8. Cần thử quay lại lượt 5 qua Web |
| 12 Phát hành | Web candidate trên PR, hai cấu hình Chrome | Đo Safari thật, hoàn thiện receipt trên checkout có lịch sử, owner review, duyệt phát hành và xác minh URL |

Xem [bản 1.3](../../runtime/map01-late/README.md). Ưu tiên gói 06, kiểm tra kỹ năng II sau chuyển nghề, đòn kết liễu, phản công và thời gian khung hình trong trận. Không tự mở M2.
