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

### 2026-12-13 · P01-M001 PROPOSED
- [x] Bản thử Cầu Tro chạy bằng Godot 4.4.1 và Web đơn luồng, hai mục tiêu, AI, dự báo, phản công và chơi lại.
- [ ] Hoàn thiện hoạt ảnh từng nhân vật và xác nhận trên điện thoại thật trước khi tính là màn chính thức.

- [ ] Art polish pass: original distinct map/battle sprite frames added in source; import, visual playtest and re-export pending. User has not accepted art quality. Existing official verified 0/120; 1 proposed slice playable per previous Work report.

- [x] Cầu Tro PROPOSED • four movement directions, class-specific duel sprites, six portraits, painted terrain, synthesized cues and Web runtime captures.
- [ ] Confirm animation and touch targets on a physical phone before art sign-off.

- [ ] M2 progression v1: source implementation of equipment, salve, active skills and XP/level, tests written but not run. Verify on Godot and browser before publishing; shops, loot, persistence and promotion later.

- [ ] Progression VFX: three event-driven overlays implemented in source, runtime and art acceptance pending. No new map.

- [ ] Progression v1.1 source: passives and fixed drops, gold HUD; runtime pending, shops/promotion/persistence not implemented.

- [ ] Shop v0.1 pure rules and 15 assertions written; runtime, preparation UI and campaign wallet integration pending.

- [ ] Release gate RPG v1.1: isolated CI verification initiated, run https://github.com/dungvo/dungvo.github.io/actions/runs/49094736923; source only until verified export and Pages deployment. Pause feature expansion.
