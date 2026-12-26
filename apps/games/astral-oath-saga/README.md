# Astral Oath Saga | Tinh Thệ Ký

## Bắt đầu mọi phiên Astral Oath Saga

Mở [SPEC-HANDOFF.md](SPEC-HANDOFF.md) trước khi chọn việc. Xác minh PR, HEAD và CI trên GitHub. Đọc trạng thái **trên nhánh đang làm**, ghi ý tưởng, tiêu chí và kế hoạch trước khi sửa. Tiếp tục việc dở, kiểm thử, cập nhật tiến độ và bàn giao trước khi dừng. Áp dụng cả phiên thủ công và lịch tự động.

Dự án game tactical RPG một người chơi, lấy cảm hứng thiết kế từ TearRing Saga (PS1) và Fire Emblem, với thế giới và tài sản nguyên bản. Mục tiêu: tạo game thật để chủ dự án chơi lâu dài.

- Phần 1–3: mỗi phần 40 bản đồ chính, tổng 120 bản đồ dự kiến. Map phụ không tính vào 40 map chính. Phần 4+ mở rộng bằng manifest, không sửa engine vì giới hạn số phần.
- Engine: Godot 4.4.1, GDScript, 2D, Compatibility, Web single-thread dự kiến; kiểm thử desktop và trình duyệt mobile. Version này là baseline, không phải tuyên bố mới nhất.
- Khung cốt truyện phân nhánh đã nhận: hai công chúa/độc thân, thắng/thua boss, số phận đồng đội, thế hệ kế thừa và hội tụ. Tên nhân vật, bối cảnh và chi tiết còn mở. Không tự chốt canon.
- Tiến độ hiện tại nằm trong SPEC-HANDOFF.md và nhánh được chỉ định.

## Đọc và phát triển
- [AGENTS.md](AGENTS.md): vai trò và quy tắc AI.
- [GAME-DESIGN-DNA.md](GAME-DESIGN-DNA.md): nguyên tắc sáng tạo.
- [ARCHITECTURE.md](ARCHITECTURE.md): kiến trúc engine, dữ liệu và save.
- [BRANCHING-NARRATIVE.md](BRANCHING-NARRATIVE.md): thiết kế phân nhánh, chuyển phần và số phận đồng đội.
- [STORY-BIBLE.md](STORY-BIBLE.md): canon và nội dung chờ chủ dự án.
- [ROADMAP.md](ROADMAP.md): kế hoạch và tiêu chí hoàn thành.
- [content/campaigns.json](content/campaigns.json): 120 slot map dự kiến, chưa phải map playable.
- Godot: mở `godot/project.godot` bằng Godot 4.4.1.
- [Trang dự án](https://dungvo.github.io/apps/games/astral-oath-saga/): trang giới thiệu, chưa phải game playable.
