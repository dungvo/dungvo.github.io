# Work mode backlog
## AOS-W01 — OPEN
Cập nhật lượt 04 trên nhánh `work/aos-w01-turn-controller`, base `aa7111c913b301732d4e765d94ea15dcf6716715`.

Đã đạt trên Godot 4.4.1 headless: 56 kiểm tra controller, 12 kiểm tra grid, 14 kiểm tra combat và 32 tổ hợp mission gate. Controller quản lý lượt, trạng thái quân, đường đi/hủy, dự báo/giao chiến, chờ và khóa animation. Đã kiểm thử Game Over, hạ chỉ huy và hộ tống bằng dữ liệu trận thử.

Phần còn mở của AOS-W01: kiểm tra PR của nhánh trên trước khi sửa. Nối scene Cầu Tro và AI vào cùng controller. Dùng path/events đã trả về để phát animation, gọi `finish_animation(animation_id)` trên đúng instance khi kết thúc, và đọc `can_advance()` trước khi đề nghị mở map. Hoàn thiện UI touch/keyboard, Game Over/retry, playtest hai mục tiêu trên map thật, chụp gameplay và export web. Chạy lại cả bốn script trong `godot/tests/` khi tích hợp.

Phạm vi ban đầu và các lượt trước:

Base: 836ed3f9cb4a74f7488159d744e2d57cccf3b860; resolve latest main before work; includes mission_gate.gd and test_mission_gate.gd from the next commit. Godot executable unavailable in scheduled environment.
Prompt: Tiếp tục Astral Oath Saga trong dungvo/dungvo.github.io/apps/games/astral-oath-saga/. Đọc HEAD, AGENTS, WORLD-BIBLE (PROPOSED), STORY-BIBLE, HANDOFF. Dùng Godot 4.4.1 chạy `godot --headless --path godot --script res://tests/test_mission_gate.gd` từ thư mục game; sửa lỗi nếu có. Xây vertical slice Cầu Tro: grid, chọn quân, di chuyển theo địa hình, combat preview, lượt địch, hai mục tiêu thật (hạ chỉ huy hoặc hộ tống), Game Over/retry, battle animation riêng, UI touch/keyboard. Không dùng chết/thua làm shortcut. Asset nguyên bản; kiểm thử cả hai mục tiêu và thất bại, chụp gameplay thật, export web preview nếu có thể. Tạo PR chỉ trong path game; không merge CI đỏ. Cập nhật HANDOFF, kết quả test và backlog. Chưa tính map hoàn chỉnh nếu thiếu nghiệm thu.

Bổ sung AOS-W01 (lượt 02): đọc tactical_grid.gd; chạy thêm `godot --headless --path godot --script res://tests/test_tactical_grid.gd` từ thư mục game. Tích hợp movement/stops/path vào map thay vì viết lại. Kiểm thử đường vòng ít cost, ally pass-through/no stop, enemy block và địa hình chặn. Quy tắc ally là đề xuất.

Bổ sung AOS-W01 (lượt 03): chạy `godot --headless --path godot --script res://tests/test_combat_rules.gd`; tích hợp forecast và resolve, dùng event list để animation không tự tính lại RNG. Kiểm thử phản công theo tầm, chết không phản công, miss/crit, durability, seed replay. Công thức PROPOSED; không viết lại module nếu chưa có lý do.
