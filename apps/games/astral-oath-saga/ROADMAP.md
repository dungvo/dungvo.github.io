# Roadmap

- [x] M0: tên, path, design DNA, AI roles, story bible chờ input, kiến trúc, registry 120 slot, Godot project shell, trang giới thiệu.
- [ ] M1: đã nhận và lưu khung phân nhánh xuyên ba phần (STORY-BIBLE.md, BRANCHING-NARRATIVE.md); còn world bible, timeline, tên và động cơ nhân vật, tuyến truyện phần I và map plan 40 chương.
- [ ] M2: vertical slice 1 map thực sự chơi được: chọn quân, di chuyển, combat, AI, mục tiêu, hội thoại, animation, save/load, web export. Test và chủ dự án review.
- [ ] M2b: vertical slice cốt truyện phân nhánh — hai mục tiêu qua map boss (tiêu diệt hoặc hoàn thành nhiệm vụ thay thế), Game Over không chuyển map, escape theo từng nhân vật, tuyển quân có điều kiện, snapshot chuyển phần, kiểm thử ma trận 6 nhóm khung và biến thể.
- [ ] M3: hoàn thiện engine và pipeline map; kiểm thử cân bằng, UI, performance, bí mật/quest, progression. Phát triển theo nhóm map có milestone chơi được.
- [ ] M4: phần 1 đủ 40 map chính, chơi từ đầu đến cuối, test save/load, regression, playtest. Không tính placeholder.
- [ ] M5: phần 2 đủ 40 map, nối tiếp theo canon; phần 3 đủ 40 map, tương tự. Phần 4+ chỉ thêm campaign/content theo kiến trúc mở.

Trạng thái: M0 đã soạn; project Godot chưa được chạy hoặc export. Không có map playable. Tên và framework do AI chọn theo ủy quyền của chủ dự án; chưa kiểm tra nhãn hiệu.

2026-12-12: World Bible đề xuất v0.1, mission gate và test 32 tổ hợp đã viết; chưa chạy Godot, chưa tích hợp gameplay. Xem HANDOFF và WORK-MODE-BACKLOG. Playable/verified 0/120.

2026-12-12 lượt 02: thêm tactical grid weighted movement và 12 assertion; chưa chạy runtime, chưa tích hợp. Playable/verified 0/120.

2026-12-12 lượt 03: combat forecast/resolution và 14 checks đã viết; chưa chạy Godot, chưa tích hợp. Playable/verified 0/120.

2026-12-13: PR #159 reports 114 Godot checks, not merged. HTML preview deployed but rejected visually; not official map. Proposed Cầu Tro map data and Godot art direction added; M2 remains open, official playable/verified 0/120.

2026-12-13: Godot Web Art Pass 2 preview copied from PR #159 255ee546a208a90c91faa18b69145182b053f578 to main 7714d228726d22f1d147422000c3e8f63a45cb46. Root portal updated with playable link, real runtime screenshots and controls. M2 remains open for owner art review, physical iPhone, dialogue/save, and final verification. One proposed playable slice; 0/120 official maps accepted.

- [x] RPG v1.1 Godot CI and Web export successful; artifacts published to main, Pages verification pending. Shop UI and promotion not included.

- [x] Battle V1.2 CI/export passed; published artifacts to main, Pages verification and user visual review pending.

- [x] Battle V1.3 verified export published; Pages and owner visual acceptance pending.

## Ưu tiên trình diễn • 14/12/2026
Theo [kế hoạch sáu đợt](VISUAL-ROADMAP.md). Xưởng 01 thử ba kỹ năng, sáu đơn vị, tám món đồ và hai lần truyền thừa trên Cầu Tro. Bản thử độc lập, chưa tính thêm màn nghiệm thu.

Skill & VFX Lab 01 • Nguyệt Trảm đang chờ duyệt. Ba biến thể Kiếm Lửa, Băng và Lôi dùng chung SkillDefinition và trình vẽ. Xem video so sánh trong runtime/lab-01. Tiếp theo kiểm tra đường nối giữa lưỡi kiếm và vệt sáng, rồi nâng cấp cung và phép.

Lab 02 • Vệt Nguyệt Trảm bám theo kiếm. Lính giữ khiên đến lúc trúng đòn rồi mới lùi. Tiếp theo bổ sung tư thế chuyển động vai và áo choàng của Aren trước khi duyệt mẫu. Chưa thêm bản đồ.

## Lab 03 • Đấu thử trên Cầu Tro (PROPOSED)
Bộ sáu chiêu và ba kiểu né có thể chơi trong Godot. Trận thử độc lập, không ghi tiến độ chiến dịch. Kế tiếp cần thêm tư thế bật lùi, tiếp đất và phản công cho đối phương trước khi áp dụng vào diễn hoạt theo lượt. Chưa mở map mới.

Lab 04 • Né đúng nhịp mở Ảnh Bộ, Hồi Phong hoặc Tinh Hoàn. Có 16 tư thế bổ sung và video hoàn thành thử thách bốn lượt. Mốc tiếp theo là tái sử dụng diễn hoạt trên Cầu Tro theo sự kiện chiến đấu. Chưa thêm map.

Cầu Tro 1.4 • Hoạt ảnh Lab 04 đã nối vào giao chiến theo lượt. Kết quả né và phản công do luật chiến đấu quyết định. Tiếp theo kiểm tra các đòn trượt bằng video và bổ sung động tác riêng cho cung thủ địch.

## 20/12 — ưu tiên Map 01
Dùng [MAP-01-PRODUCTION-PLAN.md](MAP-01-PRODUCTION-PLAN.md) thay thứ tự cũ cho M1. Không thêm Map 2 cho đến nghiệm thu Map 1. Đã tạo candidate điều hướng ngang trên nền Cầu Tro và audit tái sử dụng; chưa đạt full map, chưa phát hành.

### Map 01 · Bản chơi thử Bến Sương

[Chơi trên Web](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/) · [Ảnh, video và kiểm thử](runtime/map01-harbor/README.md). Đã có cảnh bến thuyền, đội hình, thao tác theo vị trí, nhận thuốc và hai kết quả lượt 5. M1 đang làm. Còn kiểm tra Safari trên máy thật, trao đồ, chuyển nghề tùy chọn và giải cứu muộn. Chờ nghiệm thu trước khi phát triển Map 2.

### Map 1 · Sửa lỗi chạm ở đoạn mở đầu

Game nhận diện ngón tay theo từng lần chạm và bỏ qua thao tác bị hủy. [Kịch bản thử và ảnh Web](runtime/map01-touch/README.md). Còn cần thử trên iPhone thật trước khi nghiệm thu.

### Map 1 · Hai nhánh chiến đấu ở Bến Sương

[Chơi thử](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/?v=4299074b) · [Tuyển quân, trận đấu và hai lối đi](runtime/map01-tides/README.md). M1 đang thực hiện. Ưu tiên kiểm tra trên iPhone, trao vật phẩm giữa hai quân kề nhau, giải cứu muộn và cân bằng. Giữ Map 2 ở trạng thái chờ nghiệm thu.

### Map 1 · Đoàn truy đuổi ở lối đông

[Chơi thử](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/?v=267023c3) · [Hình ảnh và kiểm thử](runtime/map01-pursuit/README.md). Đã có mục tiêu truy bắt, giải vây muộn, chỉ huy cưỡi ngựa, tốc độ và góc nhìn tùy chỉnh. Tiếp tục kiểm tra trên điện thoại và cân bằng bảo vệ Ilyra. M1 đang thực hiện.

### Lệnh chiến thuật và địa hình

[Map 1](https://dungvo.github.io/apps/games/astral-oath-saga/map-1/?v=5529eef1) · [Ghi hình và kiểm thử](runtime/map01-orders/README.md). Đã bổ sung menu dọc, hồ sơ, so sánh vũ khí, trao đồ, lượt đồng minh và tám cảnh đấu. M1 đang thực hiện.
