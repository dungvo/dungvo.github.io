# Handoff — 2026-12-12
Base HEAD 836ed3f9cb4a74f7488159d744e2d57cccf3b860; commit hiện tại xác định bằng git log của file này (không tự ghi SHA chưa biết). Không có PR Astral Oath Saga khi kiểm tra; CI Pages của base xanh, không phải Godot test.
Đã thêm WORLD-BIBLE.md (PROPOSED), mission_gate.gd và test 32 tổ hợp. Gate ưu tiên fail khi mất đơn vị bắt buộc hoặc team wipe, sau đó boss, sau đó alternate, rồi deadline; ưu tiên này là đề xuất cần hiển thị trong UI. Gate chưa nối vào gameplay; alternate_completed phải do objective tracker thực tế cung cấp, không phải lựa chọn tự do. Không có Godot executable trong môi trường; test GDScript chưa chạy.
Tiến độ playable/verified: I 0/40, II 0/40, III 0/40. Không có ảnh gameplay. Work AOS-W01 xem backlog.
Prompt lượt sau: đọc HEAD mới nhất và trạng thái AOS-W01; nếu chưa có vertical slice, triển khai grid/pathfinding thuần GDScript và test địa hình/occupancy, không ghi đè thay đổi Work; nếu đã có, review test và bổ sung tuyển quân có điều kiện. Giữ canon, chỉ sửa path game.

## Lượt 02 — grid
Base HEAD 67ae1d3cea4991ae497cc2313c95ffb8b911101d; Pages build/deploy/report-build-status xanh tại base, không phải Godot test. Không thấy PR Astral Oath trong danh sách PR mở. Thêm godot/tactical_grid.gd và tests/test_tactical_grid.gd: weighted Dijkstra, 4 hướng, budget, địa hình <=0 chặn, địch chặn, đồng minh đi xuyên nhưng không dừng, đường đi xác định theo thứ tự duyệt. Quy tắc đồng minh là PROPOSED, chưa chốt. 12 assertion đã viết, chưa chạy Godot; chưa tích hợp UI. Không có map playable/verified. AOS-W01 vẫn OPEN, bổ sung test vào cùng mục, không tạo việc trùng.
Prompt tiếp theo: đọc HEAD và AOS-W01; nếu chưa có gameplay, xây combat preview/resolution thuần GDScript với RNG seed, phản công theo tầm, test; nếu Work đã tích hợp, review trước khi sửa.

## Lượt 03 — combat
Base HEAD d268f5997283d06da59cac45dfd40081948c65f3; Pages build/deploy/report-build-status xanh tại base; không thấy PR AOS mở. Thêm combat_rules.gd và tests/test_combat_rules.gd: forecast không tiêu RNG, strike/counter theo tầm, hit/crit, physical/magic, terrain, durability, immutable input, seeded replay, event list cho animation. Công thức, crit x3 và mất durability khi miss là PROPOSED; chưa có follow-up, skill, weapon triangle. 14 checks viết, chưa chạy Godot (không có executable). Playable/verified I/II/III 0/40. AOS-W01 vẫn mở, bổ sung combat vào cùng nhiệm vụ. Prompt tiếp: đọc HEAD, review Work nếu có; nếu chưa tích hợp, xây turn/action state machine ngăn hành động hai lần, nối grid/combat/mission gate qua test; không tự nhận playable.

## Lượt 04 — điều phối lượt

Base main `aa7111c913b301732d4e765d94ea15dcf6716715`. Nhánh `work/aos-w01-turn-controller`. Từ thư mục game, chạy `godot --headless --path godot --script res://tests/test_turn_controller.gd` bằng Godot 4.4.1. Controller đạt 56 kiểm tra, Tactical Grid đạt 12, Combat Rules đạt 14 và Mission Gate đạt 32 tổ hợp. Scene khởi động được ở chế độ headless.

`godot/turn_controller.gd` điều phối cả hai phe. Di chuyển tạm giữ quân cho đến khi hủy hoặc chốt bằng đánh/chờ. Animation nhận đường đi hoặc danh sách đòn đã resolve cùng mã hoàn tất riêng. Callback trễ không thể mở khóa hành động mới. Đơn vị bị hạ rời occupancy và không hồi lượt. Game Over khóa trận và quyền đi tiếp. Hai mục tiêu được kiểm tra qua HP chỉ huy và vị trí đã chốt của quân hộ tống. Quy ước PROPOSED cho bản thử: deadline tính sau pha địch của vòng cuối.

Prompt lượt sau: kiểm tra HEAD/PR và dùng controller này trong scene Cầu Tro. Cho người chơi và AI gọi cùng API, nối animation thật, UI và retry bằng instance mới. Kiểm thử hai mục tiêu và thất bại từ scene. AOS-W01 còn mở. Map playable/verified phần I, II, III đều 0/40.
