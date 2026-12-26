# Tinh Thệ Ký · Tiếp tục công việc

**Đọc từ main ở đầu mỗi lượt.** Đây là trang chỉ đường. Tiến độ thay đổi theo nhánh, không dùng bản sao trong cuộc trò chuyện làm mốc.

- [PR #175 · Bến Sương](https://github.com/dungvo/dungvo.github.io/pull/175) · [Bàn giao trực tiếp](https://github.com/dungvo/dungvo.github.io/blob/work/aos-sprint/map01-return-2612/apps/games/astral-oath-saga/specs/CURRENT.md) · [Dữ liệu](https://github.com/dungvo/dungvo.github.io/blob/work/aos-sprint/map01-return-2612/apps/games/astral-oath-saga/specs/state.json)
- Kiểm tra PR bằng GitHub. Nếu đang mở, lấy head ref và SHA thực, đọc toàn bộ dữ liệu phiên ở SHA ấy. Nếu đã merge, kiểm tra main và PR kế tiếp, dùng trạng thái mới nhất đã nhập. Nếu đóng chưa merge, đối chiếu diff và tìm nhánh kế nhiệm trước khi tiếp tục. Không hồi sinh PR cũ.
- Khi đổi PR, cập nhật liên kết tại đây và thông tin nhánh trong state cùng lượt. Không đổi đường dẫn vì một bản thử chưa được duyệt.
- Giữ [HANDOFF.md](HANDOFF.md) làm lịch sử, [production.json](production.json) làm bảng nghiệm thu. [Quy trình từng lượt](specs/README.md) áp dụng cả khi chỉ có GitHub connector.

**Mốc khởi tạo 26/12/2026** · Map 1 có hai đường thắng. Cần xử lý hiệu năng desktop và kiểm tra di động. Map 2–3 đang ở bước đề xuất. Không lấy mốc này thay cho CURRENT.

## Phát hành Map 1 · 26/12/2026

Chỉ đưa game lên GitHub Pages của chủ dự án tại [Bến Sương](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/?v=6781ffcc). Không đưa bản chơi lên dịch vụ khác. Gửi link chơi trực tiếp, không yêu cầu tải HTML hoặc đăng nhập ChatGPT. Kiểm tra [build-info.json](map-1/build-info.json) trước khi báo phiên bản. Với bản mới, cập nhật tham số v, file game, thông tin build và liên kết cùng nhau.

Bản Web 1.3 lấy từ [CI 51915143584](https://github.com/dungvo/dungvo.github.io/actions/runs/51915143584), mã gameplay `6781ffcc62afccff0e371e4b69cf61e542167f60`. Chỉ phát hành bản Web và cập nhật trang vào game. PR #175 tiếp tục quản lý mã nguồn và T004. Việc đưa lên Pages không đồng nghĩa nghiệm thu M1.
