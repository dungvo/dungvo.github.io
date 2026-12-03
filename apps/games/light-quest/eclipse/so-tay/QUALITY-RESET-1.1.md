# Eclipse — Kế hoạch nâng chất lượng 1.1 (quality reset)

Ngày 03/12/2026. Nguồn kiểm tra: Godot 22a2a7d44757280f34619bd492827972caaa2dde, phản hồi người chơi sau Studio V3. Đây là kế hoạch, không phải release hoặc bằng chứng đã đạt chất lượng.

## Bằng chứng và nợ mỹ thuật

- scripts/eclipse_art.gd: 7 họ sprite địch (wolf, golem, mage, bat, guardian, bell_crab, ink_moth). 24 loài đường sông sử dụng 6 họ và tint theo vùng; scripts/river_fauna.gd, scripts/river_book.gd. Đếm loài logic không phải đếm silhouette độc lập.
- Nhiều boss chia sẻ sprite guardian/wolf/mage; 14 boss trong catalog không có nghĩa là 14 bộ sprite độc lập.
- An/Kha: 4 frame chạy; idle/jump/fall/dash/hurt thường một frame; combo An hai frame chính và về idle. Linh có 4 pose dùng cho nhiều trạng thái. Cần phân biệt tốc độ frame animation, FPS render, physics tick.
- scripts/art_vfx.gd dùng nhiều polyline, primitive, outline và nét sáng; scripts/combat_flourish.gd đã có texture combat-ink, nên giữ pipeline texture, nâng chất lượng và giảm đường vẽ cứng. Không đánh đồng mọi skill là vector.
- scripts/atlas_data.gd: 64 vùng địa đồ, không phải 64 màn độc lập; cần đếm phòng có layout, cơ chế, mỹ thuật, đường bí mật và mục tiêu riêng.
- Báo cáo 1.0.1 đo 13.9→20.4 FPS trên Chromium cảm ứng mô phỏng dùng software renderer; không suy ra FPS iPhone thật.

## Gate A — vertical slice Làng Trăng (chưa đạt)

Giữ nguyên hành trình và save 1.0.2; phát triển trên nhánh thử, không tự động ghi đè gói Pages. Chỉ tăng scope khi slice đạt.
- 5 quái silhouette riêng: Cua Kẹp Chuông, Cáo Gặm Chì, Dế Cắt Chỉ, Sứa Bấc Đỏ, Sói Bóng Tối. Mỗi loài có hình idle, anticipation, attack, recover, hurt, death và cơ chế khác. Cua giáp chắn mặt, cáo lao rồi quay, dế cắt chỉ, sứa đạn chậm, sói nhảy áp sát. Đảm bảo lore, không đổi drop/save ID tùy tiện.
- Vệ Binh Chuông Tàn: một thiết kế riêng, 3 pattern có báo đòn, 2 pha, ít nhất 1 cửa phản công, không dùng lại skin boss khác.
- An: chạy 8–12 pose, nhảy 3–5, đáp 3–4, dash 3–5, 3 combo 5–8 pose/nhát, hurt/death. Mục tiêu art, không coi số frame là tiêu chí đủ; chân không trượt, chuyển trạng thái tự nhiên. Kha/Linh theo slice tiếp.
- 6 skill mẫu làm lại: slash, dash, impact, Phá Tinh, Thiên Thăng, Kiếm Rẽ Con Nước. Painted flipbook/alpha texture, core, edge, trail, particles, impact, anticipation và decay. Texture mềm, không dùng nét viền làm phần chính; telegraph vẫn có đường rõ khi cần đọc gameplay. Godot Compatibility shader nhẹ, alpha/additive theo budget. Không đổi sát thương khi chỉ sửa mỹ thuật.
- 6–8 đoạn khám phá thực chất trong vùng, ưu tiên một đường trên mái, một hầm bí mật, một ngã rẽ thưởng và vòng trở lại trụ. Cơ chế mới phải có lý do, tránh chỉ kéo dài đường thẳng.
- Capture trước/sau cùng góc và thời điểm; quay 20–30 giây gameplay thực; review ở 812×375 và desktop; target 60 FPS desktop, tối thiểu 30 FPS ổn định trên iPhone 13 mini thật với mục tiêu 60 nếu khả thi. Đo frame time p95, thử cảnh nhiều quái, không tuyên bố đạt trên device chưa thử.
- Regression: chạy, nhảy, dash, camera, va chạm, damage/hitbox, checkpoint, load cũ, bí mật, boss, điều khiển touch. Phân biệt test logic, visual QA thật và thiết bị vật lý.

## Gate B — mở rộng sau Gate A

Mục tiêu đề xuất, không phải số đã làm. Mốc tiếp: 45–60 quái độc lập, 18–20 boss silhouette riêng, 30–40 skill chủ động thực sự khác nhau, 80–100 phòng/đoạn khám phá có trải nghiệm riêng; cân đối theo playtest. Không tăng số chỉ bằng palette, tên, phân đoạn bản đồ hoặc biến thể sát thương. Phân loại skill thường, vũ khí, traversal, hợp lửa, summon; kỹ năng nội tại riêng không đếm như active.
- Chia palette và silhouette theo vùng: Làng Trăng (gỗ, đồng, côn trùng), Rừng Vọng (thú, dây leo), Hầm Bóng (đá, nấm, giáp), Tháp Gió (chim, cánh, gió), biển (sinh vật nước), thời gian (cơ khí, kính, cát).
- Art direction: fantasy vẽ tay, silhouette rõ ở kích thước chơi, ánh sáng mềm có chất liệu; không lấy asset game khác. Concept duyệt trước khi cắt sprite/rig.
- Technical: Godot 4.4.1 giữ nguyên; AnimatedSprite2D / AnimationPlayer; Skeleton2D khi rig có lợi; texture flipbook, GPUParticles2D hoặc CPUParticles2D theo khả năng Compatibility, CanvasItem shader nhẹ; đo trước khi thêm post-process. Không bắt buộc PixiJS/Three.js cho game Godot.
- Chỉ khi slice đã được chơi thực, chọn phần mở rộng tiếp. Visual Studio dùng để review, không thay thế game.
