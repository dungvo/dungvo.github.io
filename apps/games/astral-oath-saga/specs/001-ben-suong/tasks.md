# M1 · Bến Sương · Công việc

- [x] T001 [done] Hai nhánh kết thúc, trở về lượt 5, tách ô lưu chiến thắng.
  - [CI 51878482648](https://github.com/dungvo/dungvo.github.io/actions/runs/51878482648) · test_coastal_fork và test_coastal_playthrough.

- [x] T002 [done] Kéo trực tiếp và giới hạn độ phân giải cảm ứng.
  - [Đo thao tác](../../runtime/map01-motion/benchmark.txt) · CI 51881061790, touch p95 từ 183,3 xuống 116,7 ms trên máy ảo.

- [x] T003 [done] Đo desktop cùng môi trường, tìm và sửa điểm chậm có thể tái hiện. Kiểm tra lại cảm ứng.
  - [CI 51912374411](https://github.com/dungvo/dungvo.github.io/actions/runs/51912374411) · 26 bộ test và Chrome đạt. 9 lượt đo trên một runner, hồ sơ tĩnh p95 83,4 → 16,7 ms. Xem runtime/map01-desktop.

- [ ] T004 [doing] Rà 12 gói M1, xử lý phần còn thiếu và kiểm tra chuyển lượt, chiến đấu, lưu/tải trên Web.
  - [CI 51912815789](https://github.com/dungvo/dungvo.github.io/actions/runs/51912815789) · 27 bộ Godot, Chrome desktop và touch đạt. Rian nhận Ấn lượt 5, Aren chuyển nghề lượt 6. Thủ thắng lượt 8, cứu thắng lượt 10. Xem runtime/map01-seal.

- [ ] T005 [blocked] Xác minh Safari vật lý, bằng chứng DoD và quyết định nghiệm thu M1 trước M2.
