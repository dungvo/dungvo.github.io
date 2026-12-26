# M1 · Bến Sương · T003 · doing

[PR #175](https://github.com/dungvo/dungvo.github.io/pull/175) · `work/aos-sprint/map01-return-2612`

**Làm tiếp** — Đọc phép đo rồi xác minh ảnh. Trong lúc chờ xử lý gói 07 độc lập theo plan T004.

**Mã gameplay đã ghi nhận** — `42048d1ba2542a9be48a6fc8e55f8d2b5a6d00e9`. Kiểm tra lại HEAD và CI trước khi sửa.

**Đã kiểm tra** — 5 test cục bộ đạt. Hover 120 lần trong một nút giảm 120 xuống 1 lần vẽ. CI 51912374411 đang đo.

**Còn vướng** — Chờ kết quả desktop cùng runner

[Đặc tả](001-ben-suong/spec.md) · [Kế hoạch](001-ben-suong/plan.md) · [Việc cần làm](001-ben-suong/tasks.md) · [Lịch sử](../HANDOFF.md)

## Nhật ký phiên

- T003 · doing · 5 test cục bộ đạt. Hover 120 lần trong một nút giảm 120 xuống 1 lần vẽ. CI 51912374411 đang đo. · Chờ kết quả desktop cùng runner · Tiếp T003 — Đọc phép đo rồi xác minh ảnh. Trong lúc chờ xử lý gói 07 độc lập theo plan T004.

- T003 · 120 lần di chuột trong cùng một nút gây 120 lần vẽ. Chỉ vẽ khi đổi nút và cho renderer nghỉ ở bảng tĩnh. · Sửa godot/coastal.gd, test hover và đo ba bản trên cùng runner qua desktop_compare.py. · Đạt khi Giảm vẽ thừa, phản hồi ngay khi đổi nút, không kẹt khi thoát hồ sơ, kiểm tra p95.

- T003 · Đo xen kẽ hai gói Web đã lưu trong Git trên cùng Chromium. Giữ nguyên độ phân giải. · Thêm phép đo tách kéo, hồ sơ và giao chiến trong godot/tests, xem kết quả rồi sửa điểm chậm có bằng chứng. · Đạt khi Ba lần mỗi bản, đo median và p95, kiểm tra ảnh đúng cảnh, test hai nhánh và touch.

- 26/12/2026 · Đã đối chiếu PR #175 và CI. Giữ nguyên gameplay. M2 và M3 ở mức đề xuất.
