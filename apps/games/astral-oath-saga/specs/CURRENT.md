# M1 · Bến Sương · T004 · doing

[PR #175](https://github.com/dungvo/dungvo.github.io/pull/175) · `work/aos-sprint/map01-return-2612`

**Làm tiếp** — Đọc review.md gói 06. Thử kỹ năng II của cả ba nghề, xác nhận phản công và kết liễu, đo p95 riêng trong trận trước khi tối ưu.

**Mã gameplay đã ghi nhận** — `6781ffcc62afccff0e371e4b69cf61e542167f60`. Kiểm tra lại HEAD và CI trước khi sửa.

**Đã kiểm tra** — [CI 51915143584](https://github.com/dungvo/dungvo.github.io/actions/runs/51915143584) · 28 bộ Godot, Chrome desktop và touch đạt. Menu 7 lệnh, cứu Ilyra, chuyển nghề và tải lại giữ nghề, 0 Ấn. Godot 4.8 cứu Maerin lượt 14, thắng lượt 16. Xem runtime/map01-late.

**Còn vướng** — Chưa kiểm tra Safari thật, lịch sử Git cục bộ và duyệt M1. Chưa merge hoặc deploy.

[Đặc tả](001-ben-suong/spec.md) · [Kế hoạch](001-ben-suong/plan.md) · [Việc cần làm](001-ben-suong/tasks.md) · [Lịch sử](../HANDOFF.md)

## Nhật ký phiên

- T004 · doing · [CI 51915143584](https://github.com/dungvo/dungvo.github.io/actions/runs/51915143584) · 28 bộ Godot, Chrome desktop và touch đạt. Menu 7 lệnh, cứu Ilyra, chuyển nghề và tải lại giữ nghề, 0 Ấn. Godot 4.8 cứu Maerin lượt 14, thắng lượt 16. Xem runtime/map01-late. · Chưa kiểm tra Safari thật, lịch sử Git cục bộ và duyệt M1. Chưa merge hoặc deploy. · Tiếp T004 — Đọc review.md gói 06. Thử kỹ năng II của cả ba nghề, xác nhận phản công và kết liễu, đo p95 riêng trong trận trước khi tối ưu.

- T004 · Giữ menu dọc và chia trang khi có trên 5 lệnh. Dùng tên người còn sống cho chỉ dẫn và lời thoại. · Sửa field_panel, coastal, harbor_ui. Dùng save fixture từ Godot để thử chuyển nghề rồi lưu, tải qua Chrome cảm ứng. · Đạt khi Không đè HUD, chạm tới từng lệnh, lời thoại khớp người sống, tải lại giữ nghề và không hoàn Ấn.

- T004 · doing · [CI 51912815789](https://github.com/dungvo/dungvo.github.io/actions/runs/51912815789) · 27 bộ Godot, Chrome desktop và touch đạt. Rian nhận Ấn lượt 5, Aren chuyển nghề lượt 6. Thủ thắng lượt 8, cứu thắng lượt 10. Xem runtime/map01-seal. · Safari thật và duyệt M1 còn mở. Chưa kiểm tra được lịch sử Git cục bộ cho production.py. Chưa merge hoặc deploy. · Tiếp T004 — Đọc review.md. Thử chuyển nghề và tải lại qua trình duyệt, kiểm tra menu nhiều lệnh trên màn hình nhỏ và lời thoại cứu muộn khi chỉ còn một người.

- T004 · Kích hoạt chuyển nghề bằng Ấn tại nhà trưởng làng thay vì boss cuối. · Xác minh game từ đầu và ảnh của ba nghi thức theo kế hoạch gói 07. · Đạt khi Chỉ tiêu một Ấn, giữ save và qua được cả hai nhánh.

- T003 · done · [CI 51912374411](https://github.com/dungvo/dungvo.github.io/actions/runs/51912374411) · 26 bộ test và Chrome đạt. 9 lượt đo trên một runner, hồ sơ tĩnh p95 83,4 → 16,7 ms. Xem runtime/map01-desktop. · Kéo và đánh còn chậm hơn bản fork ở một số chỉ số. Safari vật lý chưa đo. · Tiếp T004 — Xác minh chuyển nghề trong Bến Sương, sau đó rà từng mục còn lại.

- T003 · doing · 5 test cục bộ đạt. Hover 120 lần trong một nút giảm 120 xuống 1 lần vẽ. CI 51912374411 đang đo. · Chờ kết quả desktop cùng runner · Tiếp T003 — Đọc phép đo rồi xác minh ảnh. Trong lúc chờ xử lý gói 07 độc lập theo plan T004.

- T003 · 120 lần di chuột trong cùng một nút gây 120 lần vẽ. Chỉ vẽ khi đổi nút và cho renderer nghỉ ở bảng tĩnh. · Sửa godot/coastal.gd, test hover và đo ba bản trên cùng runner qua desktop_compare.py. · Đạt khi Giảm vẽ thừa, phản hồi ngay khi đổi nút, không kẹt khi thoát hồ sơ, kiểm tra p95.

- T003 · Đo xen kẽ hai gói Web đã lưu trong Git trên cùng Chromium. Giữ nguyên độ phân giải. · Thêm phép đo tách kéo, hồ sơ và giao chiến trong godot/tests, xem kết quả rồi sửa điểm chậm có bằng chứng. · Đạt khi Ba lần mỗi bản, đo median và p95, kiểm tra ảnh đúng cảnh, test hai nhánh và touch.

- 26/12/2026 · Đã đối chiếu PR #175 và CI. Giữ nguyên gameplay. M2 và M3 ở mức đề xuất.
