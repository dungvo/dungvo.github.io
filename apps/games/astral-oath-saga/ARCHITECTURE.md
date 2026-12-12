# Kiến trúc kỹ thuật

## Engine
Godot 4.4.1 + GDScript, 2D, Compatibility renderer. Web export dự kiến single-thread (phù hợp hosting tĩnh, kiểm thử Safari/iOS và Chrome); desktop để test. Không dùng RPG Maker hoặc tự viết renderer; tactical rules tùy biến bằng Godot. Xem https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html .

## Thiết kế data-driven
Tách campaign registry, map definitions, unit/class/skill/item definitions, dialogue/events, localization khỏi engine. Manifest là danh sách mở; ID ổn định P01-M001, P04-M001..., không phụ thuộc index toàn cục. `content/campaigns.json` là registry nguồn; khi build sẽ validate và đóng gói vào Godot resource path (chưa có importer). Map phụ dùng ID riêng và không tính chỉ tiêu map chính. 120 slot chỉ là kế hoạch, không phải gameplay.

## Module dự kiến
- Grid/terrain/pathfinding: ô vuông, cost, occupancy, move range, attack range; luật tách khỏi render.
- Tactical core: state machine turn/phase/action, seeded RNG, combat preview, combat resolution, status, AI, objectives, reinforcements; pure functions khi khả thi.
- Progression: class, inventory, skill, experience, equipment, support/recruitment.
- Narrative: event conditions, flags, dialogue, branching, chapter transitions; game state dùng stable IDs.
- Presentation: map/battle scenes, animation, HUD, keyboard/touch, âm thanh, accessibility.
- Persistence: save schema version, campaign ID, map ID, unit state, flags, seed/state; migration, backup, import/export; phần mới không ghi đè save cũ. Chuyển tiếp nhân vật/vật phẩm giữa phần là chính sách canon, chưa chốt.
- Tests: unit test combat/pathfinding, map validation, deterministic replay, save migration, end-to-end campaign smoke tests, web performance.

## Mở rộng phần 4+
Thêm manifest entry và dữ liệu map, không sửa vòng lặp campaign, UI hay save chỉ vì tăng số phần. Mỗi phần có bộ dữ liệu riêng và phụ thuộc khai báo. Cho phép bắt đầu phần độc lập hoặc tiếp nối bằng campaign transition policy được duyệt.

## Triển khai
Source Godot trong godot/, content trong content/, build web tương lai ở play/; trang index.html là project hub. Chưa export, chưa kiểm thử runtime, chưa có CI. Sau vertical slice thêm CI headless, validator và web smoke test; không commit cache .godot/.

## Narrative continuity — đề xuất V0.1
Đọc STORY-BIBLE.md và BRANCHING-NARRATIVE.md. Tách WorldHistory (sự kiện đã xảy ra), CharacterState (alive/captured/escaped/dead và quan hệ), RecruitmentEligibility (điều kiện), MapVariantResolver và CampaignTransition. Schema có nullable spouse/child IDs, boss outcomes theo ID, protagonist resolver và immutable end-of-part snapshot. Map ID cố định, variant ID độc lập. Event condition theo dữ liệu; kiểm tra tính loại trừ và fallback; transition idempotent, save migration và backup. Không hardcode 3 phần hoặc nhân bản campaign theo tích Descartes. Chưa triển khai runtime. Truyền cấp/trang bị và quy tắc tuổi con chưa quyết định.

## Objective gate (bắt buộc)
Tách mission_result (completed/failed), objective_id và story_outcome. CampaignTransition chỉ nhận completed + validated objective; failure giữ checkpoint, không ghi lịch sử. Escape commit trạng thái từng unit chỉ khi mục tiêu hợp lệ. Kiểm thử team wipe, không hoàn thành mục tiêu, đạt mục tiêu thay thế, retry và load. Chưa triển khai.
