# Work mode backlog
## AOS-W01 — OPEN
Base: 836ed3f9cb4a74f7488159d744e2d57cccf3b860; resolve latest main before work; includes mission_gate.gd and test_mission_gate.gd from the next commit. Godot executable unavailable in scheduled environment.
Prompt: Tiếp tục Astral Oath Saga trong dungvo/dungvo.github.io/apps/games/astral-oath-saga/. Đọc HEAD, AGENTS, WORLD-BIBLE (PROPOSED), STORY-BIBLE, HANDOFF. Dùng Godot 4.4.1 chạy `godot --headless --path godot --script res://tests/test_mission_gate.gd` từ thư mục game; sửa lỗi nếu có. Xây vertical slice Cầu Tro: grid, chọn quân, di chuyển theo địa hình, combat preview, lượt địch, hai mục tiêu thật (hạ chỉ huy hoặc hộ tống), Game Over/retry, battle animation riêng, UI touch/keyboard. Không dùng chết/thua làm shortcut. Asset nguyên bản; kiểm thử cả hai mục tiêu và thất bại, chụp gameplay thật, export web preview nếu có thể. Tạo PR chỉ trong path game; không merge CI đỏ. Cập nhật HANDOFF, kết quả test và backlog. Chưa tính map hoàn chỉnh nếu thiếu nghiệm thu.

Bổ sung AOS-W01 (lượt 02): đọc tactical_grid.gd; chạy thêm `godot --headless --path godot --script res://tests/test_tactical_grid.gd` từ thư mục game. Tích hợp movement/stops/path vào map thay vì viết lại. Kiểm thử đường vòng ít cost, ally pass-through/no stop, enemy block và địa hình chặn. Quy tắc ally là đề xuất.

Bổ sung AOS-W01 (lượt 03): chạy `godot --headless --path godot --script res://tests/test_combat_rules.gd`; tích hợp forecast và resolve, dùng event list để animation không tự tính lại RNG. Kiểm thử phản công theo tầm, chết không phản công, miss/crit, durability, seed replay. Công thức PROPOSED; không viết lại module nếu chưa có lý do.

Lượt 05 — cùng AOS-W01, ưu tiên theo phản hồi chủ dự án: dùng Godot thay HTML cho presentation. Base main 82d693adb00b61cbe1af3e8acad83e89c72abe63, PR #159 head 2a81aaf94e0674a2f194afda90539653ff9f5836. Đọc ART-DIRECTION-CAU-TRO.md và content/maps/P01-M001.json (PROPOSED); tích hợp trên nhánh PR sau khi kiểm tra main, không ghi đè controller. Tạo adapter dữ liệu, TileMapLayer/TileSet, sprite nguyên bản, UI retro, battle scene AnimationPlayer từ events, test 4 script và hai mục tiêu/failure/retry từ scene, export web single-thread vào play/ nếu có template, chụp gameplay thật. Không coi HTML preview là bản chính. Acceptance như art brief; cập nhật handoff và PR, không merge đỏ.

### Same AOS-W01 — published preview
Main 7714d228726d22f1d147422000c3e8f63a45cb46 contains tested build artifacts from PR #159 255ee546a208a90c91faa18b69145182b053f578, source PR remains open. Portal uses these actual screenshots. Next Work prompt: review latest main and PR #159 before edits, validate published preview on physical iPhone and desktop; improve intermediate walk/attack frames and input UX, preserve objectives and event timing. Run all five Godot scripts, capture real before/after, export versioned build, update HANDOFF. Do not overwrite newer play/ or merge red. No additional Work task.

AOS-W01: isolated CI passed, RPG v1.1 artifacts copied to main; verify Pages, physical iPhone, owner review. Same task, no duplicate.

AOS-W01: Battle V1.2 verified build from build/aos-battle-v12 published to main. Review source and captures, physical phone and user feedback before next art pass. Same task.

## Battle V1.3 — 2026-12-13
Base main 38e425db23fe5657b3223e8bf60b323bc47b9505; source 854e26d7c916c129babe999416e76dae6b3b18f9; verified export 12ab60c4417884b492e39909c9bbb9fc3e881288. Actions run 49108569293 success (Godot suites and Chromium smoke). Reviewed actual crescent and starlight screenshots: duplicate weapon removed, separation improved, but effects still subdued relative to owner concept and pose atlas unchanged. Published exact verified artifacts and nine captures, immutable releases/battle-v1.3/, updated portal; Pages pending. PR #159 remains open, source reconciliation required. One proposed playable slice, official accepted I/II/III 0/40. No canon changes. Next AOS-W01: actual frame-by-frame sprite animation, layered additive VFX with large crescent and ground/overhead astral circles, golden arrow charge/impact, portrait cut-in and skill banner; compare actual runtime captures against owner concept, not mockups. Preserve combat events, test regression and physical iPhone; no new map until art review.

AOS-W01 • 2026-12-14 • Visual review 01. See VISUAL-ROADMAP.md for staged acceptance. Collect hero, enemy, boss, skill, terrain, weapon and item evidence per pass. Demonstration levels and projected damage are illustrative. Prioritize motion review before expansion.

AOS-W01 • Skill Lab 01. Check main, atelier/skill_definition.gd, moon.tres, skill_fx.gd and test_skill.gd before extending. Record actual runtime evidence at windup, impact and recovery. Reuse 3 forms × 6 elements. Validate distinct silhouettes before scaling.

AOS-W01 • Lab 02. Review runtime/lab-02/compare.mp4. Next draw intermediate swing poses between raised blade and thrust, check cape and shoulder continuity. Use the same contact clock for Lia’s bow release and Neri’s seal. Keep tactical rules untouched during visual review.

AOS-W01 • Lab 03. Mở releases/lab-03/ và xem runtime/lab-03/duel.mp4. Đánh giá nhịp bắn, khoảng né và độ rõ khi xem ngang điện thoại. Tiếp theo vẽ tư thế nhảy/tiếp đất của Lia và động tác phát phép của Vệ binh. Khi đưa vào campaign, lấy kết quả hit/miss từ combat_rules, không áp thời gian bấm Né lên lượt chiến thuật. Kiểm tra lại hai điều kiện thắng Cầu Tro trước khi nối.

AOS-W01 • Lab 04. Review runtime/lab-04/counter.mp4. Next isolate the reply animation from the duel timer and replay tactical hit/miss events without changing combat math. Test left and right facing plus no damage on miss. Keep the timing challenge exclusive to the lab.

AOS-W01 • 1.4. Next add a deterministic missed-shot replay from tactical events for each hero and record both orientations. Confirm HP and RNG remain unchanged by the renderer. Preserve the two win routes. Review PR 159 against recovered source before merging.
