# Little Realms
Mọi phiên thủ công hoặc tự động đều bắt đầu từ thư mục này. Nếu main thiếu bàn giao, tìm PR đang mở có tiêu đề Little Realms và đọc trên head của PR. Kiểm tra HEAD, PR, CI và thay đổi chưa commit. Đọc .specify/memory/constitution.md, HANDOFF.md và bộ spec đang làm trong specs/CURRENT.md. Chạy node specs/session.cjs để xem công việc còn lại.

Trước khi sửa, ghi ý tưởng, trải nghiệm mong muốn, tiêu chí kiểm chứng và kế hoạch trong spec.md, plan.md, tasks.md. Tiếp tục mục đang dở. Khi mở tính năng mới, tạo specs/NNN-ten theo mẫu .specify/templates và đổi CURRENT.md. Không thay thế công việc khác.
Sau khi làm, chạy kiểm thử, kiểm tra diff, cập nhật tasks và HANDOFF với nhánh, SHA đã kiểm tra, bằng chứng, giới hạn và bước đầu tiên phiên sau. Chỉ merge hoặc deploy khi được phép.

## Hướng chính từ 004
Phát triển 3D mobile trong godot/ bằng Godot 4.8, GDScript và Mobile renderer. Mở godot/README.md trước khi sửa. Giữ web làm bản tham chiếu cốt truyện và bản chơi dự phòng trong lúc chuyển đổi. Không mặc định tính năng web đã có ở Godot. Đừng đưa thông tin ký ứng dụng vào Git. Kiểm thử Godot headless và ghi riêng bằng chứng chạy thiết bị.

## Quy trình phase từ 009
Đọc PHASES.md và bàn giao mới nhất. Khi có PR kế hoạch Little Realms mới hơn main, kiểm tra head và trạng thái của PR trước khi lên kế hoạch trùng. Mỗi phase phải có hành trình chơi được trên GitHub Pages, đường về bản ổn định, kiểm thử và hồ sơ riêng handoffs/Pxx.md. Chạy node specs/review.cjs Pxx trước khi báo sẵn sàng. Lệnh này chỉ kiểm tra hồ sơ. Nếu còn lỗi chặn hoặc thiếu link đã chơi thử thì giữ Đang làm. Không dùng bản cũ làm bằng chứng cho bản mới. Không tự nhận người chơi đã duyệt. Ghi việc dở vào HANDOFF.md sau mọi phiên.

## Vườn và kiểm thử từ 016
Đọc DESIGN-SCALE.md mỗi khi sửa góc nhìn, nhân vật, đổi cỡ hoặc tạo địa danh. Giữ quy tắc thu nhỏ và phóng lớn ngay trong cùng khung cảnh của chủ game. Khi sửa địa hình, chuyển vùng, vật thể hoặc bản lưu, đọc .agents/skills/godot-procedural-worlds/SKILL.md và dùng cùng dữ liệu cho địa hình và điều hướng. Trước khi chốt thay đổi Godot, đọc .agents/skills/godot-game-verification/SKILL.md, dùng lệnh và nguồn trong .agents/skills/README.md. Kiểm tra riêng URL thật, ảnh và bản lưu cũ. Các tài liệu này chỉ dùng trong quá trình phát triển, không đóng vào gói game.

## Ưu tiên bắt buộc từ 028 (01/01/2027)
Mọi phiên thủ công/lịch tự động đọc [MASTER-SPEC.md](MASTER-SPEC.md), [ART-DIRECTION.md](ART-DIRECTION.md), PHASES, CURRENT và HANDOFF trước khi sửa. P12 hoãn, ưu tiên F01→F05→V01→V07→Q01. Kế thừa R5/P00–P11 và DESIGN-SCALE; không reset vị trí, hướng, cỡ, save hoặc bỏ khóa. Mỗi phase tạo release Godot playable riêng, regression manifest, browser thật trên đúng phiên bản Pages, log/ảnh runtime, rollback và handoff. Không đánh dấu xong khi thiếu gate hoặc test thiết bị; không dùng bản cũ làm bằng chứng. Hai mode nhân vật dùng chung gameplay; asset nguyên bản/hợp lệ, ghi ASSET-LICENSES.md, không publish reference chưa xác minh quyền. Chỉ mở rộng sau vertical slice đạt chuẩn. Dùng mã F01–F05, V01–V07, Q01 cho handoff và review.

## Bổ sung bắt buộc: Story-first & travel/terrain
Mọi phiên đọc [STORY-DESIGN.md](STORY-DESIGN.md) khi làm quest/map; không thêm quest vô nghĩa, phải có nguyên nhân, prerequisite, hậu quả, phần thưởng/năng lực/clue và next hook. Đường chính bắt đầu normal tại nhà/phòng nghiên cứu, nối P00–P11 bằng lối thật. Đọc DESIGN-TRAVERSAL khi sửa speed/mount; giữ stride F01, không tăng speed để giả di chuyển. Đọc DESIGN-MICRO-TRANSITION khi sửa zoom; bảo toàn quy tắc DESIGN-SCALE, micro cinematic là ẩn dụ và có reduced-motion. Đọc DESIGN-TERRAIN3D trước V03; T01 benchmark plugin Native/Web, không gắn nhãn Terrain3D cho mesh fallback. S01–S03, TD01, Z01, T01 là gate mới của F/V/Q; trước F01/F02 chỉ prototype tách riêng. Mỗi gate playable, test, handoff; chưa có proof runtime thì giữ kế hoạch/đang làm.

## Quy tắc nghiệm thu hình ảnh áp dụng cả lịch tự động
- Đọc [chuẩn VB01](VISUAL-BENCHMARK.md) trước mọi thay đổi hình ảnh. Ưu tiên khu mẫu 10 × 10 m của 028 ngay trong lúc xác minh F01/F02. Chỉ thử trên bản độc lập cho tới khi đủ điều kiện tích hợp. Không mở rộng sản xuất đồng loạt, không chuyển sang P12.
- Ghi nhãn Reference, Concept Art hoặc Actual Gameplay trên từng bằng chứng. Khi báo kết quả phải dùng ảnh gốc từ đúng bản Godot chơi được, kèm URL, SHA, môi trường và góc máy. Không dùng tranh, màn tải, ảnh dựng ngoại tuyến hoặc ảnh cũ để chứng minh chất lượng. Thiếu ảnh hoặc không chơi được thì ghi Đang làm.
- Chuẩn bị asset gốc, kiểm vật liệu, ánh sáng, chuyển động, tiếp xúc, LOD và hiệu năng. So cùng cảnh trước và sau. Ghi phần còn thiếu khi chưa có baseline tương ứng. Chỉ nhân rộng khi chủ game duyệt gameplay thật, đủ các gate nền tảng và thiết bị liên quan. Không tự duyệt.
- Khi bàn giao VB01 hoặc V01–V07, ghi nhãn Actual Gameplay trong trường Bằng chứng, liên kết ảnh trực tiếp bằng Markdown trong phiếu ở handoffs/ và lưu ảnh trong thư mục mã phase viết thường, ví dụ vb01/start.jpg. Lệnh review kiểm nhãn và sự hiện diện tệp. Người duyệt đối chiếu nội dung, phiên bản và chất lượng.

## Narrative canon từ Chapter 03
Trước khi viết hoặc triển khai chapter mới, đọc [NARRATIVE-STYLE-GUIDE.md](NARRATIVE-STYLE-GUIDE.md), [CHAPTER-03-DESIGN.md](CHAPTER-03-DESIGN.md) (hồ sơ có spoiler) và truyện trong [chronicles](chronicles/index.html). Bản truyện tối thiểu 10–15 phút đọc, không hé lộ kiến thức vượt NPC; phụ lục game tách riêng. Canon mới cho tuyến truyện: Prototype chỉ thu nhỏ, chức năng trở về cần nghiên cứu/vật liệu; không thay khóa của legacy save/release. Không đưa spoiler thiết kế vào trang đọc. Giữ nguyên gate gameplay/master và lịch sử phát hành.

## Tầm nhìn dài hạn Phần I
Trước khi lập arc/chapter hoặc thiết kế combat/quest, đọc [VISION-PART-I.md](VISION-PART-I.md). Mục tiêu khoảng 120 chương là định hướng, chưa phải canon; lập tổng quan và danh sách chương trước C04, giữ C01–03, gate hiện hành và gameplay/save. Không mở rộng sản xuất khi chưa đủ gate.
