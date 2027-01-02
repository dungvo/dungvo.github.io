# 029 · Chapter 01 release candidate · 02/01/2027
- Owner authorized publication. Tested head `589a40ab5e315972643b4c3423386524e9849102`; [Chromium QA](https://github.com/dungvo/dungvo.github.io/actions/runs/53300955576) passed opening/save and downloaded launcher. Public Pages and physical iPhone not yet verified. [Candidate](releases/chapter01-r1/) · [C01 notes](handoffs/C01.md).

# Chapter 03 · Con đường trở về · 02/01/2027 · Hồ sơ truyện (không phải release game)
- Main: [Chronicles C03](chronicles/chapter-03.html), [17 cảnh Markdown](chronicles/chapter-03.md), [thiết kế có spoiler](CHAPTER-03-DESIGN.md), [chuẩn kể chuyện](NARRATIVE-STYLE-GUIDE.md). Hai atlas concept art nguyên bản, 6 cảnh và 9 item, registry ASSET-LICENSES.
- Canon C03: vòng hiện chỉ thu nhỏ, nghiên cứu chức năng về normal dài hạn; giữ C02 túi 8 ô, thêm balo 6 ô, giữ item/skill. Không thay C01–02, source Godot, release và save. C03 không tiết lộ danh tính khách cũ hoặc Micro.
- Xác minh bản nội dung [dad8971](https://github.com/dungvo/dungvo.github.io/commit/dad8971b3b0d620745dbbdfe2455a2f6e7ff33ef), [Pages #636](https://github.com/dungvo/dungvo.github.io/actions/runs/53299991951): build/report/deploy success. Chrome 1363px trên URL công khai: 17 section, index C01/C02 + link C03 mở đúng, phụ lục mở được, hai atlas có kích thước tự nhiên 2172×724 và 1254×1254, không overflow ngang; ảnh mở đầu và vật phẩm thấy trên trang. Blob SHA hai ảnh khớp file local. Chưa thử Safari/iPhone thật; không nghiệm thu gameplay. Bước tiếp: owner đọc C03, phát triển C04 theo guide; chưa triển khai C03 runtime và không thay các gate gameplay đang dở bên dưới.

# 029 · C01 — Manh mối bằng hình · 02/01/2027 · Đang làm
- Gameplay `4c21d7eaedd01c6e0eafb0a981d5b3f804dc90f7` trên `little-realms/chapter01-playable`: bản đồ 4 mảnh, kính soi, bản sao ngày/đêm, chọn ký hiệu trước khi nhận vòng tay, mở map từ túi. 26 bước headless PASS; garden 12/12; native PCK boot PASS. [Chi tiết](handoffs/C01.md) · [Tasks](specs/029-chapter01-playable/tasks.md). Chưa có QA hình/điều khiển thực tế, không phát hành.

# 029 · Chapter 01 — Bí ẩn dưới gốc cây · 02/01/2027 · Đang làm
- Nhánh `little-realms/chapter01-playable`, gameplay/QA a3eee16cd2ca94745000d1efb049588faa76ff51. [Bàn giao C01](handoffs/C01.md) · [Tasks](specs/029-chapter01-playable/tasks.md). Chạy `godot --path godot Journey.tscn -- --chapter01`. 26 bước kiểm headless, lưu/tải lại/chơi lại PASS, garden 12/12. Không merge, không phát hành; giữ S01 R2 và save cũ.
- Chưa đủ art, lầu, NPC schedule, map puzzle chuẩn, cinematic, Web/browser/iPhone. Tiếp theo review native và hoàn thiện các gate trong tasks. Không coi Chapter 01 hoàn thành.

# 028 · Hốc khế hai chiều · 02/01/2027 · Bản thử trên Pages

**[Chơi S01 R2](https://dungvo.github.io/apps/games/little-realms/releases/s01-r2/)** · [Lần phát hành đầu 27d6da8](https://github.com/dungvo/dungvo.github.io/actions/runs/53231217633) · [Kiểm tra lần đầu](https://github.com/dungvo/dungvo.github.io/actions/runs/53231241155) · [Hướng dẫn và ảnh](handoffs/S01-r2.md) · [R1](https://dungvo.github.io/apps/games/little-realms/releases/s01-r1/)

[Kiểm tra gói sửa trên Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/53232707454) · [Sửa vùng châm đèn 7ef33be](https://github.com/dungvo/dungvo.github.io/commit/7ef33be249d1ef8dd31e5da5fee913e143dc907d) · [Chrome kiểm tra tại đèn](https://github.com/dungvo/dungvo.github.io/actions/runs/53232622756). Lượt đầu trên Pages đạt 4/5. Đứng sát mép vẫn châm được đèn nhưng đôi khi E chỉ hiện gợi ý. Đã sửa để toàn vùng châm đèn cho theo dấu chân. Godot 14/14, gồm vị trí lỗi và ba điểm biên. Xem phiếu R2 để đối chiếu gói.

Đã đưa nhánh `little-realms/s01-root-passage` lên main với gói R2 đã thử. Trên bản công khai, Tiếp tục P00 mở hiên. Giữ S đi qua vòm vào lòng rễ rồi lùi ra gần cầu, đèn vẫn sáng 4/4. Chrome đã kiểm tra cảm ứng giả lập hai chiều, tải lại và giữ ô lưu cũ. HTML và gói R1 công khai khớp bản trước. Tiếp theo kiểm tra độ mượt trên Safari iPhone 13 mini và ghi nhận phản hồi người chơi.

# 028 · Hốc khế hai chiều · 02/01/2027 · Đang làm

[Chơi trên Mac và xem năm ảnh thật](handoffs/S01-r2.md) · Nhánh `little-realms/s01-root-passage` · [Gameplay 814fe617](https://github.com/dungvo/dungvo.github.io/commit/814fe617aa87e769431f26a4f1bdf2e0beb67670) · Godot 14/14 · [Chrome 5/5](https://github.com/dungvo/dungvo.github.io/actions/runs/53230514760).

Đã thử vào hốc, dừng, lùi về từ hiên, vào lại và đi tới P01, giữ ô R1. Mở `releases/s01-r2/Thu-Hoc-Cay.command` để thử ngay tại đèn. Tiếp theo kiểm tra độ mượt hai chiều trên Mac và Safari iPhone 13 mini. Chrome trên SwiftShader còn khựng. Chưa phát hành R2, R1 vẫn là bản online.

# 028 · Hốc khế hai chiều · 02/01/2027 · Bản thử

[Phiếu S01 r2](handoffs/S01-r2.md) · Nhánh `little-realms/s01-root-passage` · SHA 547fc8525187a470b679c51d3633c845132a7a2e. 14/14 headless Godot. Đã kiểm tra đi bộ qua hốc, quay về khi giữ tiến độ, tiếp tục tới P01. Cần thử hình và tốc độ hai chiều trên trình duyệt, iPhone. Chưa phát hành R2, R1 bên dưới vẫn là bản online.

# 028 · S01 · Tiếng gọi sau mưa · 01/01/2027 · Chờ nghiệm thu

**[Chơi từ một đường dẫn](https://dungvo.github.io/apps/games/little-realms/releases/s01-r1/)** · [Cách chơi, ảnh trước và sau, kiểm thử, dựng lại](handoffs/S01.md) · [Gameplay 542ae3ac](https://github.com/dungvo/dungvo.github.io/commit/542ae3ace27d93ef62fbbf08a4e0ea029fbb0f52)

- Bản S01 trong Journey bắt đầu từ phòng nghiên cứu, dùng Lăng Kính, lấy đốm sáng và châm đèn cửa hang. Tiếp tục qua P00 sang P01 trong cùng phiên. Các chặng cũ giữ trang phục và hoạt cảnh cũ. Không thay đường dẫn Story, F01, VB01 hay ghi đè dữ liệu cũ.
- [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/53153005719), [Godot 14/14](https://github.com/dungvo/dungvo.github.io/actions/runs/53152829654) và [Chrome 5/6 ở lượt đầu](https://github.com/dungvo/dungvo.github.io/actions/runs/53153024289), [tuyến leo kiểm riêng sau timeout](https://github.com/dungvo/dungvo.github.io/actions/runs/53153770876). Cảm ứng giả lập, SwiftShader chậm. Chưa xác nhận GPU thật hoặc Safari iPhone.
- Mở bản trên bằng iPhone 13 mini nằm ngang để đánh giá thao tác chỉnh hướng ở cầu, độ đọc của chữ và thời gian chuyển cảnh. Tiếp tục chỉnh lối nối tới P00 và nhân vật sau chuyển cảnh khi đủ điều kiện. Không coi toàn bộ truyện, F01/F02 hay Q01 đã đạt. Giữ P12 hoãn.

# 028 · VB01 r4 · 01/01/2027 · Đang làm

[Chơi r4](https://dungvo.github.io/apps/games/little-realms/releases/vb01-r4/) · [Ảnh cùng góc r3/r4, phép đo và giới hạn](handoffs/VB01.md) · [Hướng dẫn người mới từ Blender tới Pages](handoffs/VB01-guide.md) · [Trở về Story](https://dungvo.github.io/apps/games/little-realms/story/)

- **Đã phát hành riêng** trên main, [SHA gameplay 61e49503d101ab172a6d4b6da4a6b6c0a682cb42](https://github.com/dungvo/dungvo.github.io/commit/61e49503d101ab172a6d4b6da4a6b6c0a682cb42). [Pages thành công](https://github.com/dungvo/dungvo.github.io/actions/runs/53127055053), gói và HTML công khai khớp từng byte. R3 vẫn chơi được. Không thay đổi Story First, Adventure, bản lưu hoặc hình học vườn.
- **Mục tiêu vòng này**. Người chơi nhận ra mặt và khăn r3 nhưng tóc sau giống mép mũ, bước cứng và vân nước chói. R4 thay tóc sau gáy, chia khớp, thêm pha trụ và vung tay, khăn theo bước và giảm vệt sáng nước. Lá vẫn góc cạnh. Xem gần, giữ W đến hết lối rồi thả để so tóc sau. Bài đổi mẫu C giữa đường là lượt chơi riêng.
- **Hồi quy**. Lượt đầu garden.json đạt 10/12. Garden và home bị timeout. Lượt thử lại garden trong lúc chạy chung vẫn timeout. Khi chạy lần lượt với giới hạn gốc, home và garden đều đạt.
- **Đã kiểm**. Godot 4.8 VB01 1/1. [Năm job thử trên URL thật](https://github.com/dungvo/dungvo.github.io/actions/runs/53127089966) đạt, nhánh little-realms/vb01-r4-browser chỉ dùng QA. Ảnh được lấy từ Godot Web 4.4.1 chạy bằng Chrome 158 và SwiftShader. Có kiểm cảm ứng giả lập, chưa thử phần cứng đích. Gói tăng từ 221.318 lên 344.413 byte.
- **Việc tiếp theo**. Kiểm Safari iPhone 13 mini và GPU thật, quay bước chéo, đổi hướng và tiếp xúc mép cầu. Duyệt tóc, tay, khăn, vân nước với người chơi rồi mới cân nhắc lá tiền cảnh. Chưa đạt chuẩn ảnh mẫu. Giữ VB01 độc lập 10 × 10 m, giữ các điều kiện F01/F02, S01–S03, TD01, Z01, T01, Q01. Không mở P12.

# 028 · VB01 r3 · 01/01/2027 · Đang làm

- [Chơi r3](https://dungvo.github.io/apps/games/little-realms/releases/vb01-r3/) · [Đối chiếu ảnh thật r2 và r3](handoffs/VB01-r3.md) · [Nguồn Blender](art/cute/README.md) · [Story](https://dungvo.github.io/apps/games/little-realms/story/).
- Gameplay main f1435d0c668b12e1397d926843aa6d243abe61f8. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/53125994529) đã triển khai và xác minh HTML cùng gói game. Chọn Xem gần để xem Cute mới, C hoặc nút trên cùng để đổi Adventure. Chỉ thay Cute và góc gần trong bản thử 10 × 10 m. Adventure, cảnh vườn và save Story giữ nguyên.
- Godot 4.8 VB01 1/1, Garden 12/12. [Chrome trên Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/53126023249) đạt cả phím và cảm ứng giả lập. Đã kiểm log nạp GLB, hoàn thành, đổi nhân vật và chơi lại. Nhánh little-realms/vb01-r3-browser chỉ chạy QA.
- Tiếp theo cần chủ game đánh giá, kiểm tra GPU thật và Safari iPhone 13 mini, quan sát bước chân trên cầu. Tóc và nếp vải cần cải thiện, chưa có rig biến dạng hay biểu cảm. Chưa nhân rộng sang Adventure và map chính. Giữ các điều kiện F01, F02, T01 và tiếp tục hoãn P12.

# 028 · VB01 r2 · 01/01/2027 · Đang làm

- [Chơi r2](https://dungvo.github.io/apps/games/little-realms/releases/vb01-r2/) · [Ảnh và bàn giao r2](handoffs/VB01-r2.md) · [r1](handoffs/VB01-r1.md) · [Story](https://dungvo.github.io/apps/games/little-realms/story/).
- Main gameplay 5e4527232f2301c973207744fea744b648b633ce. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/53123868409) success, HTML và pack public khớp từng byte. Nhấn C hoặc dùng nút đổi Cute và Adventure trước, giữa hoặc sau nhiệm vụ. Dùng chung tiến độ, camera, vị trí, va chạm và điều khiển. Bản thử không sửa save cũ.
- Godot 4.8 VB01 đạt 1/1 sau khi tăng thời gian chờ nhập dự án. Garden đạt 11/12 lượt đầu và home đạt khi chạy lại riêng. [Chrome 158 trên Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/53124271268) bàn phím và touch giả lập đều PASS. [So r1/r2](https://github.com/dungvo/dungvo.github.io/actions/runs/53123982664) không cho thấy cải thiện tốc độ đáng kể. Nhánh little-realms/vb01-r2-frame-review chỉ làm QA, không merge.
- Tiếp theo kiểm Safari/iPhone và GPU thật, tinh chỉnh phản sáng nước, tán lá xa và tiếp đất tại cầu. Chờ chủ game duyệt hình. Mẫu chỉ đến cửa hang, chưa có Terrain3D, chưa áp tỉ lệ Tiny chính thức. F01/F02, T01 và các gate đã chốt giữ nguyên. Chưa mở rộng ra Journey, P12 hoãn.

# 028 · VB01 r1 · Đèn dưới gốc khế · 01/01/2027 · Đang làm

- Chủ game ưu tiên chất lượng đồ họa. Xem [quy tắc](AGENTS.md), [VB01](VISUAL-BENCHMARK.md) và [bàn giao kèm ảnh gameplay](handoffs/VB01-r1.md). Phiên chạy lịch tự động cũng phải đối chiếu ảnh thực. Nhãn và tệp được kiểm bằng specs/review.cjs. Không tự duyệt chất lượng.
- Nhánh main, SHA gameplay ac6d900d43009e4eba6635c18031d81962a64501, [chơi riêng](https://dungvo.github.io/apps/games/little-realms/releases/vb01-r1/), [về Story](https://dungvo.github.io/apps/games/little-realms/story/). Không thay save. Nguồn Godot 4.8, Web 4.4.1. Đón đốm sáng → qua cầu → thắp đèn → dấu chân. Không đổi hành trình chính. Đèn là kết thúc mẫu, chưa tự qua cửa.
- [Pages run 53073874743](https://github.com/dungvo/dungvo.github.io/actions/runs/53073874743) thành công, SHA-256 HTML và gói public khớp. Đã chơi trực tiếp URL Pages Chromium 131 bàn phím 1100 × 650 và cảm ứng giả lập 812 × 375. Cả hai PASS tới thắp đèn, reset và góc gần. Ảnh nguyên bản kèm trong handoffs/VB01.md.
- Đã kiểm 12/12 garden, 1/1 vb01, kiểm nhãn/tệp ảnh. Chromium 131 WebGL trên HTTP cục bộ touch 812 × 375 đã qua 0 → 1 → 2 → 0 và chuyển camera gần. SwiftShader chậm, xem số đo ở handoff. Cần kiểm Safari iPhone 13 mini và GPU thật. Review giữ Đang làm.
- Tiếp theo kiểm đường đi và chất lượng ảnh cùng góc VB01 trên thiết bị thật, cải thiện vỏ cây, tán lá xa còn thành khối, tóc nhân vật và sải chân. Chưa có mẫu Adventure, PBR đủ lớp hoặc Terrain3D. F01 còn thiếu kiểm tra stride đầy đủ và thiết bị. Lần kiểm CI 53070095007 bị timeout. Đã lấy được ảnh cục bộ sân trước F01 ở viewport thấp hơn. F02 vẫn ở nhánh riêng. Không bỏ S01–S03, TD01, Z01, T01 hay các gate nền tảng. P12 tiếp tục hoãn.

# 028 · Bổ sung story-first, traversal, micro zoom và Terrain3D · 01/01/2027
- Owner phản hồi đi F01 hợp hơn nhưng chậm, đề nghị thêm phương tiện/thú cưỡi; cần cốt truyện bắt đầu normal tình cờ vào phòng thí nghiệm, nhận thiết bị/tín hiệu; quest liên kết nhân quả; zoom micro cảm giác vũ trụ; Terrain3D thực tế.
- Kế hoạch mới: [Story](STORY-DESIGN.md), [Traversal](DESIGN-TRAVERSAL.md), [Micro](DESIGN-MICRO-TRANSITION.md), [Terrain3D](DESIGN-TERRAIN3D.md), [Roadmap](PHASES.md). S01–S03, TD01, Z01, T01 bổ sung gates F/V/Q, giữ P00–P11/save và P12 hoãn. Tên thiết bị/Lăng Kính, dấu hiệu cây, connector và kết V1 là đề xuất lore chưa triển khai/duyệt chi tiết.
- Phiên này chỉ cập nhật thiết kế; không merge F02 hay sửa gameplay/đổi tốc độ F01. Terrain3D chưa tích hợp runtime; kiểm Native và Web theo tài liệu 1.1, Web experimental. Tiếp theo kiểm QA F01, F02 gate, sau đó thực hiện S01, TD01 và T01 theo roadmap. Mỗi gate playable và bằng chứng đúng version.

# 028 · F01 release candidate deployed / F02 prototype · 01/01/2027 · Đang làm
- [Master](MASTER-SPEC.md) · [Roadmap](PHASES.md) · [F01](handoffs/F01.md) · [F02](handoffs/F02.md).
- F01 source + release commit 81e6ca82357872f64fde29e4bdb8b6b708ef6b78; [Pages run](https://github.com/dungvo/dungvo.github.io/actions/runs/53069030179) success, [F01 trial](https://dungvo.github.io/apps/games/little-realms/releases/f01-r1/?home=1). Public pack SHA256 khớp; Godot 4.8 manifest 12/12, P00–P11. Browser cloud mở trang HTTP 200 nhưng thiếu WebGL2; local Chromium executable không có, download 403. Chưa xác nhận gameplay browser, Safari, foot lock toàn scope. QA branch little-realms/f01-visual-review, [CI mới](https://github.com/dungvo/dungvo.github.io/actions/runs/53069745978) pin Ubuntu 24.04, lượt 24.04 đã boot Godot nhưng timeout khi chụp ảnh; QA retry đang chờ/đang chạy.
- F02 prototype riêng [branch](https://github.com/dungvo/dungvo.github.io/tree/little-realms/f02-camera-first/apps/games/little-realms), commit cd473a69208b900b2f496756b7095a0e5e10eaee; target test PASS, full regression 12/12 + focused F02 PASS, không merge/deploy trước F01 gate. Camera rim detection/scale-aware samples; collision còn nhiều vật thể/chế độ.
- P12 hoãn, Story/R5 và P00–P11 giữ nguyên. 5 art references chưa được publish vì chưa xác minh quyền.
- Bước kế tiếp: đọc kết quả CI, sửa tiếp F01 nếu fail, test iPhone thật và độ trượt khi rẽ; F02 integrate riêng sau gate. Không tự báo nghiệm thu.

# 028 · F01 r1 candidate / F02 audit · 01/01/2027 · Đang làm

[Master Spec](MASTER-SPEC.md) · [F01](handoffs/F01.md) · [F02](handoffs/F02.md). F01 precision locomotion trong vườn thật, không đổi guided/skill/central authored coordinates. Gói Web riêng, Godot polish và garden đạt; full regression/browser chưa xác nhận. F02 source audit bắt đầu, chờ F01 playable gate để triển khai. P12 hoãn.

# 028 · World Foundation & Visual 2.0 · 01/01/2027 · Đang làm

[Master Spec](MASTER-SPEC.md) · [Art Direction](ART-DIRECTION.md) · [Roadmap](PHASES.md) · [Tasks](specs/028-world-foundation-visual/tasks.md). R5 là baseline, giữ Story và tất cả P00–P11. P12 tạm hoãn. Chưa có kết quả F01/F02, không coi R5 là bằng chứng bản mới. Reference chưa có nguồn quyền public nên không nhập bytes. Tiếp theo audit movement/foot contact/camera và collision, đo baseline, sửa và test theo gate.

# 027 · V1 Polish R5 · 01/01/2027 · Sẵn sàng nghiệm thu

[Chơi R5](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r5/?home=1) · [Hồ sơ](handoffs/POLISH-R5.md) · [R4](releases/polish-v1-r4/) · [Story](story/)

Nhánh little-realms/polish-r5, [PR #215](https://github.com/dungvo/dungvo.github.io/pull/215), gameplay adefe09b1dcc72b5c5873710189057d09ad75a8d, main 02c60cdd86628d42fd7a1a4a782419733202b5f5. [Pages thành công](https://github.com/dungvo/dungvo.github.io/actions/runs/53065697878). Godot 12/12, Chrome Pages 1280×720 và 812×375 giả lập đạt. [Chuỗi chạy](handoffs/polish-r5-run812.jpg) · [Va chạm](handoffs/polish-r5-contact.jpg). Tiếp theo thử dừng trước chậu, chạy chéo, đổi hướng trên iPhone thật. Dùng hình bao cho vật cứng. Một số chi tiết nhỏ vẫn có thể giao nhau. Giữ story và hoãn P12.

# 027 · V1 Polish R4 · 01/01/2027 · Sẵn sàng nghiệm thu

[Thử R4](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r4/?home=1) · [Hồ sơ](handoffs/POLISH-R4.md) · [R3](releases/polish-v1-r3/) · [Story](story/)

Nhánh little-realms/polish-r4, [PR #214](https://github.com/dungvo/dungvo.github.io/pull/214), gameplay 280e7ac1d5c93bb7b0445a013797abcf57c5ff72, main 5d23958e816c151a3bc737405ec304b8a4aaefb8. [Pages thành công](https://github.com/dungvo/dungvo.github.io/actions/runs/53063787373), trang và gói khớp. Godot 12/12, Chrome công khai 1280×720 và 812×375 giả lập. [Cùng ô R2](handoffs/polish-r4-courtyard.jpg) · [Hiên](handoffs/polish-r4-porch.jpg) · [Thân, rễ và đất](handoffs/polish-r4-roots.jpg) · [Ba lô](handoffs/polish-r4-pack.jpg). Phiên sau mở đúng dấu R4 trên Safari iPhone thật, kiểm tra sát mép bậc, xoay ở gốc và chạm ô khi túi đầy. Giữ P12 hoãn. Chưa thay Story.

# 027 · V1 Polish R3 · 31/12/2026 · Sẵn sàng nghiệm thu

[Chơi R3](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r3/?home=1) · [Hồ sơ, ảnh và số đo](handoffs/POLISH-R3.md) · [R2](releases/polish-v1-r2/) · [Story](story/)

Nhánh little-realms/polish-r3, [PR #213](https://github.com/dungvo/dungvo.github.io/pull/213), gameplay 84ab8da3001ba51c7322b8aa735a63a432086c7d, main e91913172a2d9a30efa1ca76abb3cb9f8430f580. [Pages thành công](https://github.com/dungvo/dungvo.github.io/actions/runs/52942622839), trang và gói khớp. Godot 4.8 đạt 12/12. Chrome trên Pages đạt 1280×720 và 812×375 giả lập, đọc ô R2, chỉ ghi lr.trial.polish.v1.r3. Phiên sau kiểm tra cỏ trên Safari iPhone thật, độ trượt chân khi chạy và cảm giác quay máy. P12 hoãn, giữ nguyên story và hai bản thử trước.

# 027 · V1 Polish r2 · 31/12/2026 · Đang làm

[Handoff r2](handoffs/POLISH-R2.md) · [Spec](specs/027-v1-polish/spec.md) · [r1 dự phòng](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r1/)

Phản hồi chủ game: chạy/đi phải khác tư thế, camera ngước trời, tăng cảm giác tí hon, cỏ mịn. Source và gói r2 đã đạt Godot 12/12; [Pages đã phát hành riêng](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r2/?home=1), SHA-256 gói tải công khai khớp. [Lượt Chrome r2](https://github.com/dungvo/dungvo.github.io/actions/runs/52936770249) đang kiểm tra browser/ảnh; chưa xác nhận iPhone. Không đổi story hoặc r1, P12 vẫn hoãn.

# 027 · V1 Polish r1 · 31/12/2026 · Sẵn sàng nghiệm thu kỹ thuật

[Handoff Polish](handoffs/POLISH.md) · [Spec](specs/027-v1-polish/spec.md) · [P11 ổn định](https://dungvo.github.io/apps/games/little-realms/story/)

Ba lát cắt đã có code và test Godot 12/12, [gói thử riêng trên Pages](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r1/?home=1). Chrome CI trên URL thật đạt ở 1280×720 và 812×375, cả trước và sau. [Ảnh đối chiếu](handoffs/polish-comparison.jpg) · [16 ảnh gốc và log](https://github.com/dungvo/dungvo.github.io/actions/runs/52931362204). Còn cần nghiệm thu cảm giác khám phá, FPS, cảm ứng và Safari iPhone thật. Không thay story/ hiện hành. P12 tạm hoãn.

# 026 • Bí mật sau cổng rừng • P11 r1 • 29/12/2026

[Mở P11](https://dungvo.github.io/apps/games/little-realms/story/?p=11) · [Chơi từ P10](https://dungvo.github.io/apps/games/little-realms/story/?p=10) · [Tiếp tục ô đang chơi](https://dungvo.github.io/apps/games/little-realms/story/) · [Thử riêng P11](https://dungvo.github.io/apps/games/little-realms/releases/p11-r1/) · [Thử riêng P10](https://dungvo.github.io/apps/games/little-realms/releases/p10-r1/)

[Ảnh và cách thử P11](handoffs/P11.md) · [Ảnh và cách thử P10](handoffs/P10.md) · [Cách dựng](godot/README.md) · [Quy tắc đổi cỡ](DESIGN-SCALE.md) · [Spec](specs/026-glass/spec.md)

- Nhánh little-realms/026-glass, [PR #209](https://github.com/dungvo/dungvo.github.io/pull/209), gameplay 03d131b479dd6b4a25155c90b8b6dea4b89e7883. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52463204019) trên main 6de141bbf5dd629efae488dd42a82d905a2541f9. Đối chiếu 39/39 tệp theo mã Git. Các nhánh 025-browser-* chỉ kiểm thử. Không gộp các workflow này vào main.
- Chọn Tiếp khi hoàn thành P10 trên trang chung. Vào từ sân bằng Nhà tôi → 10 Hiên trước → Gương đồng. Trong chương đọc nhật ký, thử ba hướng gương và thu nhỏ ngay trên đinh đồng. Xem dấu ở ba cổng gỗ, giải khóa, đem thư về và thắp đèn. Cột phải ở sân mang dấu sáp và ba đốm sáng sau khi nhận thư. Cổng rừng và cống nhà tắm vẫn khóa.
- Dữ liệu chính lr.journey.v1 có thêm pages/11. Giữ bản trước ở lr.glass.backup, thử P11 ở lr.trial.p11.r1. Chơi lại vẫn giữ thư, số góc đã xem và kỷ vật. Khi trở về giữa lúc đổi cỡ game dùng mốc ổn định trước đó.
- Godot 4.8 đạt 11/11 nhóm với một lượt P00–P11 trọn vẹn. [Chrome](https://github.com/dungvo/dungvo.github.io/actions/runs/52462948378) 13/13. [WebKit Linux](https://github.com/dungvo/dungvo.github.io/actions/runs/52462943167) 2/2, có cảnh báo glBlitFramebuffer. [Chrome trên Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52463750082) 12/12. [Lượt chơi liền P10–P11](https://github.com/dungvo/dungvo.github.io/actions/runs/52463754392) đã mở lại cả hai trang ở mốc 5 với đủ hai kỷ vật.
- Sẵn sàng nghiệm thu. T05 đợi chủ game thử trên Safari iPhone, đo thời gian tự đi và kiểm tra trạng thái khi chuyển nền. Xem lại góc máy ở cỡ người và cảm ứng của khóa trước khi mở phần mới. P12 hợp tác sau V1 chưa bắt đầu.

Lịch sử các lần bàn giao nằm bên dưới.

# 025 • Mùa các thế giới gặp nhau • P10 r1 • 29/12/2026

[Chơi P10](https://dungvo.github.io/apps/games/little-realms/story/?p=10) · [Ô riêng](https://dungvo.github.io/apps/games/little-realms/releases/p10-r1/) · [Ảnh và hướng dẫn](handoffs/P10.md) · [Spec](specs/025-tide/spec.md)

- Nhánh little-realms/025-tide, [PR #208](https://github.com/dungvo/dungvo.github.io/pull/208), gameplay 2a428f43f8b60f2cd914cf52a78f3c3a363c17f4. [Triển khai](https://github.com/dungvo/dungvo.github.io/actions/runs/52461064302) trên main b384defc18b7c63ea83569eb3535ef2eabb79df5. Đã so 24/24 tệp.
- Đi từ P09 hoặc Nhà tôi → 16 Ao hoa súng. Gửi nhịp riêng hoặc báo tọa độ. Bến Trôi rời tán lá đúng một lần và có thể neo tại Đĩa Nguyệt hoặc Hồ Súng. Khi quay lại, sân nhớ vị trí cảng. Vẫn còn một hoa tiêu Miên. Lịch chỉ tính giây chơi.
- Godot 10/10. [Chrome trước phát hành](https://github.com/dungvo/dungvo.github.io/actions/runs/52460723225) 8/8. [Trang thật](https://github.com/dungvo/dungvo.github.io/actions/runs/52461552249) 7/8 lần đầu, [đã thử lại bàn phím](https://github.com/dungvo/dungvo.github.io/actions/runs/52462166556) sau khi tăng thời gian chờ đèn tắt trong bài thử, đạt trên cùng gói. Bản chính lưu trang 10 và bản sao lr.tide.backup. Ô thử lr.trial.p10.r1 độc lập. T05 của chủ game còn mở. WebKit Linux báo WebGL, chưa đo đa chạm hoặc FPS thật.

# 024 • Vì sao cổ thụ héo? • P09 r1 • 29/12/2026

[Mở P09 trên ô chính](https://dungvo.github.io/apps/games/little-realms/story/?p=9) · [Tiếp tục](https://dungvo.github.io/apps/games/little-realms/story/) · [Từ sân](https://dungvo.github.io/apps/games/little-realms/story/?home=1) · [Thử riêng](https://dungvo.github.io/apps/games/little-realms/releases/p09-r1/) · [Bản trước](https://dungvo.github.io/apps/games/little-realms/releases/p08-r1/)

[Ảnh và cách nghiệm thu](handoffs/P09.md) · [Cách dựng](godot/README.md) · [Góc máy](DESIGN-SCALE.md) · [Lộ trình](PHASES.md) · [Spec](specs/024-sap/spec.md)

- Nhánh little-realms/024-sap, [PR #206](https://github.com/dungvo/dungvo.github.io/pull/206), gameplay 253ebae6f3ef29d21119ddd14352d660f55e0fc2. Main be351bf596225bcacdaf1bed6efef6b1dea80280. Bản phát hành [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52413368887). Cả 33 tệp thay đổi đã đối chiếu theo mã Git. Các nhánh 024-browser-* chỉ dùng để kiểm tra, không đưa workflow thử vào main.
- Từ P08, bấm Tiếp để mở P09 hay Ra vườn để trở về bến cũ. Mở bằng trang 10 trong Hành trình hoặc Nhà tôi → 21 Cổ thụ. Cùng Nhiên tìm hai dấu, lái tàu trong khoang, giải ba van, về bến, lớn lên rồi nhận Kính mạch. Thử bật kính ở mốc 21 khi đang ở cỡ người.
- Lưu trang 9 trong lr.journey.v1, tự sao lưu trước lần ghi đầu ở lr.sap.backup. Bản thử độc lập dùng lr.trial.p09.r1. Trạng thái đã cứu cây lấy từ huy hiệu và tách khỏi trạng thái chơi lại trong nhiệm vụ. Hết P09 không mở khóa cống hay cổng.
- Godot 4.8 đạt 9/9 nhóm, gồm 3.066 đường đi và một hành trình trọn vẹn P00–P09. [Chrome trước phát hành](https://github.com/dungvo/dungvo.github.io/actions/runs/52412836363) đạt 11/11, [WebKit Linux](https://github.com/dungvo/dungvo.github.io/actions/runs/52412865086) đạt 2/2. [Chuyển bản lưu P08](https://github.com/dungvo/dungvo.github.io/actions/runs/52413295290) đạt. [Kiểm tra Chrome trên Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52413863107) đạt 7/7. Kiểm tra gói tải về, chạm xoay van, vị trí nhìn khi cập bến, hồi sinh cây và chế độ Kính mạch.
- Sẵn sàng nghiệm thu. T05 dành cho Safari trên iPhone thật và chủ game. WebKit Linux còn báo glBlitFramebuffer. Đo thời lượng chơi tay và độ mượt khi chuyển cỡ trên thiết bị thật. P10 kế tiếp cần đối chiếu lịch hai vùng và bảo toàn mã cảng khi giọt nước rơi. Mở spec mới trước khi phát triển P10.

Các mục dưới đây là lịch sử.

# 021–023 • Sổ tay r7, Ngọn đèn trở về và Đường tới bến sen • 29/12/2026

[Tiếp tục](https://dungvo.github.io/apps/games/little-realms/story/) · [Từ sân](https://dungvo.github.io/apps/games/little-realms/story/?home=1) · [Thử P07](https://dungvo.github.io/apps/games/little-realms/releases/p07-r1/) · [Thử P08](https://dungvo.github.io/apps/games/little-realms/releases/p08-r1/) · [Dự phòng r6](https://dungvo.github.io/apps/games/little-realms/releases/p04-r6/)

[Ảnh giao diện và điều khiển](handoffs/P04.md) · [Kết chương](handoffs/P07.md) · [Hai lối tới bến](handoffs/P08.md) · [Cách thử và dựng lại](godot/README.md) · [Quy tắc góc nhìn](DESIGN-SCALE.md)

- Phạm vi theo phản hồi về UI và yêu cầu làm thêm 2–3 phase. Hoàn thành hai chặng P07 và P08 sau P06. Ba bộ hồ sơ ở specs/021-fieldbook, specs/022-homecoming và specs/023-lotus. Chưa mở P09.
- Nhánh little-realms/023-lotus, [#204](https://github.com/dungvo/dungvo.github.io/pull/204), gameplay 7055c254db97a039167af4dfc514459481339d8c. Main 75033f9970f689250da55f44d5acece00387a2be. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52405163754) · [Chrome trên Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52405740454) · [Chrome trước phát hành](https://github.com/dungvo/dungvo.github.io/actions/runs/52404319763) · [WebKit Linux](https://github.com/dungvo/dungvo.github.io/actions/runs/52404399754). Nhánh 023-browser-* chỉ dùng khi thử. Workflow kiểm tra tạm tách khỏi main.
- Mở Hành trình từ vườn và chọn Ngọn đèn trở về. Ở bến sen, Mộc nhắc lại lời hẹn theo lựa chọn của người chơi. Đi cả hai tuyến, thử cứu hụt, bơi qua bốn vòng và bơi tại khe lá sau khi trở về Bến của Hạ. Cổng và cống thoát nhà tắm tiếp tục khóa.
- Ô chính lr.journey.v1 thêm pages/7 homecoming và pages/8 lotus. Sao lưu lr.lotus.backup. R6 đọc ghi lr.fieldbook.backup. Bản cố định của hai chương dùng lr.trial.p07.r1 và lr.trial.p08.r1. Lưu cũ vẫn giữ đai trượt và kỷ vật. Tải lại khi tung dây sẽ ngắm lại. Khi trở về bản đồ chung, basin.gd kiểm tra kỹ năng bơi để mở đường qua nước.
- Gói story/journey.bin có 404.924 byte, SHA-256 e3e70b1d37f8c8f71621c3ed7687ab3a5c54fb2c675266880e29b55bce0b12d9. Ba bản có cùng dữ liệu trò chơi. Godot 4.8 đạt 8/8 nhóm. Bài chapter_check.gd bắt đầu từ ô trống, đi hết chín chặng và về vườn đủ trang bị. passage_check.gd kiểm tra hai lời đáp, hai tuyến, 8/8 hạt và tải lại giữa dòng. Kiểm tra 2.840 đường khuôn viên thành công. Chrome trước phát hành đạt 12/12, đi từ P00 tới kết chương 8/8 rồi vào P08 với đai cũ. Chrome trên Pages đã thử hai lựa chọn, cả hai lối đi, hồi phục dữ liệu và bơi qua khe. Kiểm tra SHA-256 của gói tải trong từng lượt. Tuyến cũ P00–P06 còn được thử từ cả mã gốc và gói Web. 38 ảnh Chrome trên Pages, gồm cả ảnh r6 để đối chiếu. Hai ảnh nữa từ lượt thử trọn chương trên cùng gói trước triển khai.
- Sẵn sàng nghiệm thu, T05 đang mở. Hai lượt WebKit trên Linux đi đến đích nhưng có cảnh báo glBlitFramebuffer. Thử trên Safari iPhone thật ở lần đổi cảnh, thả đèn và bơi, kiểm tra cảm ứng hai ngón, chuyển nền và độ mượt. Sau đó đi theo P09 trong [kế hoạch](PHASES.md), giữ zoom trên cùng vật chủ và ba cấp độ lưu.
- [Mở hướng dẫn r6 đã lưu trữ](https://github.com/dungvo/dungvo.github.io/blob/3f35cdaf8d711278e9f7c03d70bdfd724b76bf0d/apps/games/little-realms/handoffs/P04.md). Các mục phía dưới là lịch sử.

# 020 • P04 r6 • Đàn kiến vượt lũ • 28/12/2026

[Đến Trạm Kiến](https://dungvo.github.io/apps/games/little-realms/story/?ants=1) · [Mở điểm lưu](https://dungvo.github.io/apps/games/little-realms/story/) · [Bàn giao và 26 ảnh từ Pages](handoffs/P04.md) · [Đêm hội r5](https://dungvo.github.io/apps/games/little-realms/releases/p04-r5/)

- Nhánh little-realms/020-riverguard, [PR #202](https://github.com/dungvo/dungvo.github.io/pull/202), gameplay 63be57ad97aa4a6c3eed1bb1964210ecb2a3aded. Main 1ace73e02670bbc92124fccf06272ff0eb0fb1f0. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52329986839) · [Chrome trên Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52330621412) · [Chrome trước phát hành](https://github.com/dungvo/dungvo.github.io/actions/runs/52329000646) · [WebKit Linux](https://github.com/dungvo/dungvo.github.io/actions/runs/52329028376). Các nhánh little-realms/020-browser-* chỉ phục vụ kiểm tra. Workflow thử không nằm trong main.
- Từ sân trước chọn Nhà tôi → 20 hoặc G. Thu nhỏ cạnh cờ đỏ, vào trạm, chọn kiến và đưa hai kiến thợ về làng. Né vòng đỏ hoặc bật khiên khi hiện Đỡ ngay! Đánh Muỗi Chúa lúc giáp mở. Thổi tù và để gọi đội hộ tống về vườn. Giành đủ cờ bằng cách chơi lại với cả ba gia tộc. Giữ cổng và cống 17 khóa. [Điều khiển](godot/README.md) · [Kế hoạch](specs/020-riverguard/plan.md) · [Quy ước góc máy](DESIGN-SCALE.md).
- ?ants=1 luôn tới cờ ở cỡ người và giữ tiến độ. story/ mở theo vị trí đã lưu. Trang 4 trong lr.journey.v1 thêm riverguard phiên bản 1. Bản r5 đọc ghi lr.riverguard.backup riêng. Đã thử chuyển dữ liệu từ r5 ở Khế sao và kiểm tra lại sau một lượt giải đèn. Trận đang chơi bắt đầu lại từ bến an toàn. Khi thua ở cổng vẫn giữ đủ hai đồng đội.
- Gói story/journey.bin có 380.705 byte, SHA-256 46a8b63cf5cc88d877e0f1c7445a10ce250b772c12f7f2d7ae21e79e42413cba. Godot 4.8 đạt 5/5 nhóm, 970 đường vườn cũ, 2.840 đường trong khuôn viên đều tới đích, 6.093 khung hình mô phỏng cho Trạm Kiến. Tuyến P00–P06 chạy trên mã nguồn và gói đã giải nén. Tám lượt thử Chrome ở URL công khai đã đối chiếu dữ liệu tải xuống, gồm ba gia tộc, hai ngón tay, nhiệm vụ cũ, chuyển bản lưu và tuyến nhận thưởng. Màn hình mô phỏng 812 × 375.
- Sẵn sàng nghiệm thu. T05 còn mở. Cả hai lượt WebKit trên Linux đi hết kịch bản nhưng vẫn báo WebGL INVALID_OPERATION ở glBlitFramebuffer. Việc đầu tiên là thử trên Safari iPhone thật ở luống củ mì, trên cầu và khi Muỗi Chúa lao xuống. Đo thời gian khung hình, dùng hai ngón và kiểm tra chuyển ứng dụng giữa trận. Ghi kết quả trước khi kết luận về iPhone.
- [Hướng dẫn và ảnh r5](https://github.com/dungvo/dungvo.github.io/blob/5044921c933714c03f62246f5068bb6068cbd033/apps/games/little-realms/handoffs/P04.md). Bên dưới là lịch sử.

# 019 • P04 r5 • Đêm hội đom đóm • 28/12/2026

[Vào sân ban đêm](https://dungvo.github.io/apps/games/little-realms/story/?night=1) · [Chơi tiếp](https://dungvo.github.io/apps/games/little-realms/story/) · [Hướng dẫn và 26 ảnh](handoffs/P04.md) · [Trở lại r4](https://dungvo.github.io/apps/games/little-realms/releases/p04-r4/?home=1)

- Nhánh little-realms/019-starlight, [PR #200](https://github.com/dungvo/dungvo.github.io/pull/200), gameplay c18c6489b7d7439b836adedc809ea19675323e14. Main 60660b9dc440a44dd4aa9ce6816b8133df0ec2ae. [GitHub Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52275804953) · [Chrome trên Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52276416792). Các nhánh little-realms/019-browser-* dùng riêng cho các lượt thử. Workflow thử nghiệm không nằm trên main.
- Lối đi mới có thể chơi ngay. Từ sân, bấm Đến khế hoặc vào Nhà tôi chọn 18, thu nhỏ và vào khế. Nhớ hai dãy đèn để cứu Đốm. Tới 19, nhảy qua bốn múi mít để thắp đèn. Về ao 16 ban đêm để ngắm hoa đăng. Ở cỡ tí hon, dùng Lướt sáng. Tới hai xứ lần nữa để luyện và lập kỷ lục. [Điều khiển](godot/README.md) · [Kế hoạch](specs/019-starlight/plan.md) · [Quy tắc thu nhỏ](DESIGN-SCALE.md).
- Khi mở ?night=1 nhân vật về sân ở cỡ người, vẫn giữ đồ và nhiệm vụ. Đường dẫn story/ không có tham số giữ chỗ đang chơi. Trong lr.journey.v1, trang 4 thêm mục festival. R4 dùng lr.starlight.backup riêng. Đã thử chuyển bản lưu trên bàn học từ r4, lấy kim trong r5 và tải lại.
- Gói story/journey.bin dài 367.411 byte, SHA-256 2d44c09fd28de79b386ad230c09d3c06fa0d397341be56041cf3fe2a860c7fb4. Godot 4.8 đạt 4/4 nhóm, 2.622 đường đều tới đích, các chặng P00–P06 chạy trên cả mã nguồn và gói. Sáu lượt Chrome trên URL công khai đã đối chiếu gói và chơi qua hai xứ. [WebKit trên Linux](https://github.com/dungvo/dungvo.github.io/actions/runs/52275776413) chạy qua cả hai lượt khám phá phòng và vào khế, nhưng liên tục ghi lỗi WebGL INVALID_OPERATION ở glBlitFramebuffer. Có ảnh và phản hồi điều khiển trong cả hai lượt. Cần kiểm tra thêm trên Safari thật. [Lượt đối chiếu trên macOS](https://github.com/dungvo/dungvo.github.io/actions/runs/52276559059) đang chờ máy chạy khi ghi bản bàn giao.
- Sẵn sàng nghiệm thu. T05 còn mở để thử Safari trên iPhone thật, đo độ mượt, kiểm tra giữ cần và xoay cùng lúc, đưa ứng dụng xuống nền rồi tiếp tục. Giữ cổng và cống mốc 17 khóa. Bên dưới là lịch sử.

# 018 • P04 r4 • Những vương quốc sau hiên • 28/12/2026

[Từ sân trước](https://dungvo.github.io/apps/games/little-realms/story/?home=1) · [Mở tiếp](https://dungvo.github.io/apps/games/little-realms/story/) · [Phiếu và ảnh](handoffs/P04.md) · [Nhà r3 dự phòng](https://dungvo.github.io/apps/games/little-realms/releases/p04-r3/?home=1)

- Nhánh little-realms/018-orchard, [PR #198](https://github.com/dungvo/dungvo.github.io/pull/198), gameplay 6bb1ede71dcab679df12ae5ad228b71c5364ada3. Main 4503ce5e3d064f0769e962e1c7a903ba85aa53a2. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52216992565) · [Thử trên Chrome](https://github.com/dungvo/dungvo.github.io/actions/runs/52217436750). Các nhánh little-realms/018-browser-* chỉ chứa các lượt kiểm tra, không nhập workflow thử vào main.
- Trong Nhà tôi, 13 là phòng bé với ghế và bàn học có kim, 14 là Thành Kiến có hai trận, 15 là lòng ổi có ba giọt mật, 16 là ao súng có ngọc và vật cưỡi, 17 là cửa cống khóa. Thử thêm bàn trà và bàn ăn sau khi thu nhỏ. Giữ nguyên 17 mốc trong Bản đồ cũ. Từ khóa điều khiển và quy trình dựng nằm trong [README](godot/README.md).
- Tỉ lệ người và tí hon của P04 là 100/1. Mỗi mét vẫn bằng 36 đơn vị. [Quy tắc đặt máy](DESIGN-SCALE.md) · [Kế hoạch](specs/018-orchard/plan.md). Trong lr.journey.v1, pages/4 giữ home, thread và orchard. Bản r3 lưu vào lr.orchard.backup. Một nhiệm vụ hoàn tất chỉ cấp thưởng một lần. Khi tải lại giữa trận, chỉ đánh lại đối thủ đang gặp.
- Gói story/journey.bin có 351.372 byte, SHA-256 b4f390d61589c8f1158770bd460007dc766a06c35f68a2db7e23465eee55c232. Đã kiểm tra Godot 4.8 với tests/garden.json, kiểm tra P00–P06 cả mã nguồn và gói. Phép đo ở sân trước dùng mô hình đơn giản cho 5.006 trong 10.457 chi tiết thuộc các nhóm hình cầu có nhiều bản sao. Đây là số mô hình được thay đổi theo khoảng cách. Chưa đo tốc độ khung hình trên iPhone.
- Sẵn sàng nghiệm thu sau 10 lượt thử Chrome trên Pages. Việc đầu tiên là thử trên Safari iPhone thật, hai ngón tay trên cần và vùng nhìn, đặt ứng dụng về nền rồi trở lại. Ghi phản hồi trước khi mở thêm trái cây hoặc phần tìm chìa. Chưa mở đường ra khỏi vườn. Bên dưới là lịch sử.

# 017 • P04 r3 • Nhà dưới vòm cam • 27/12/2026

[Đi từ sân trước](https://dungvo.github.io/apps/games/little-realms/story/?home=1) · [Mở tiếp](https://dungvo.github.io/apps/games/little-realms/story/) · [Hồ sơ và ảnh](handoffs/P04.md) · [Vườn r2 dự phòng](https://dungvo.github.io/apps/games/little-realms/releases/p04-r2/)

- Nhánh little-realms/017-homestead, [PR #196](https://github.com/dungvo/dungvo.github.io/pull/196). Gameplay 3f3fa7eeb5e0afd8404128ec16483376c00a74ae. Main a60357eef49b73a50f0a2c53712c1299a693682f. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52120120273) · [Thử trực tiếp trên Chrome](https://github.com/dungvo/dungvo.github.io/actions/runs/52120496435). Các nhánh little-realms/017-browser-* chỉ dùng để chạy kiểm tra.
- Mở rộng một cảnh P04 thành khu đất 40 × 50 m. Từ sân đi qua phòng khách, phòng ngủ, phòng tắm, bếp, phòng nghiên cứu, vườn cam và chòi. Tại mỗi điểm trong số 2–8 có một tương tác. Dùng Nhà tôi hoặc H để chọn 12 mốc, mốc 11 về vùng cũ. Bản đồ hoặc M vẫn có 17 mốc nhỏ.
- Xem [hướng dẫn](godot/README.md), [kế hoạch](specs/017-homestead/plan.md) và [cách zoom](DESIGN-SCALE.md). Giữ dữ liệu trong lr.journey.v1, pages/4, nhóm home lưu items và eyes. Sau nâng cấp, đường lùi P04 r2 dùng lr.home.backup riêng. Mở liên kết xem nhà sẽ đưa nhân vật về sân ở cỡ người, còn story/ giữ chỗ đang chơi.
- Sẵn sàng nghiệm thu. Tám lượt trên Pages đều qua. Tiếp theo kiểm tra trên Safari iPhone thật, đặc biệt góc nhìn khi qua khung cửa và hiệu năng trên máy, rồi đối chiếu phản hồi của chủ game. Bên dưới là lịch sử.

# 016 • Vườn sau mưa • P04 r2 • 27/12/2026

[Ra vườn](https://dungvo.github.io/apps/games/little-realms/story/?p=4) · [Từ hiên](https://dungvo.github.io/apps/games/little-realms/story/?p=0) · [Phiếu và ảnh P04 r2](handoffs/P04.md) · [Bản P06 r1](https://dungvo.github.io/apps/games/little-realms/releases/p06-r1/) · [Quy tắc zoom](DESIGN-SCALE.md)

- Nhánh little-realms/016-open-garden, [PR #194](https://github.com/dungvo/dungvo.github.io/pull/194). Gameplay 367f8593ae801efd340e691c40f3cfc796232466. Main ba1a3500fc68dc56f33ac2812bf29c9cbbedbd00. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52111762763) · [Chơi trực tiếp trên Chrome](https://github.com/dungvo/dungvo.github.io/actions/runs/52112153929). Các nhánh little-realms/016-browser-* chỉ dùng để kiểm thử.
- Mở rộng chính P04 thành vườn chung. Lội qua bãi cạn, bện đai hoặc theo cống vào Xóm Lân Tinh lấy ngọc mở lối sen. Mở Bản đồ, thử ba xứ 15–17 ở cả hai cỡ. Thu đủ ba hạt gió để chạy nhanh hơn khi điều khiển bằng tay ở cỡ tí hon.
- Đọc [kế hoạch](specs/016-open-garden/plan.md), [điều khiển và lưu](godot/README.md) và [bộ kiểm tra](.agents/skills/README.md). Vườn lưu trong lr.journey.v1, pages/4, nhóm thread. Bản dự phòng lưu riêng ở lr.journey.p06.r1 sau nâng cấp. Các nhiệm vụ cận cảnh vẫn có chuyển cảnh và nút Ra vườn. Bản nhẹ 008 giữ nguyên.
- Sẵn sàng nghiệm thu. Tám lượt trên Pages qua kiểm tra. Tiếp theo thử Safari iPhone thật, đối chiếu góc máy sát hàng rào và hỏi người chơi về kích thước, thời gian đi, độ dễ tìm và nhịp chuyển sang nhiệm vụ trước khi lên P07. Bên dưới là lịch sử.

# 015 • P06 r1 • Giải cứu trên tán lá • 27/12/2026

[Chơi liền P00–P06](https://dungvo.github.io/apps/games/little-realms/story/) · [Thử ngay P06](https://dungvo.github.io/apps/games/little-realms/story/?p=6) · [Phiếu và ảnh P06](handoffs/P06.md) · [Quay về P05](https://dungvo.github.io/apps/games/little-realms/releases/p05-r1/)

- Nhánh little-realms/p06-canopy, [PR #192](https://github.com/dungvo/dungvo.github.io/pull/192). Gameplay 6b97f1fdc240e4014fa24bbe85444119e02ab0f3. Main 334c9c017d34f5d36ae12c8c00c7d55d1c0c0179. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52081173131) • [Chơi trên Chrome](https://github.com/dungvo/dungvo.github.io/actions/runs/52081556924). Nhánh little-realms/p06-browser-test chỉ dùng để kiểm thử.
- Cùng Mộc cứu Vân bằng dây hoặc ghép lá, lượn qua các vòng phấn và về quảng trường. Cảnh Journey.tscn dùng mục rescue của pages/6, đọc lại đèn, tin cậy và đai từ P04–P05. Xem godot/README.md và specs/015-canopy.
- Sẵn sàng nghiệm thu. Cả năm lượt trên Pages đã qua, gồm P00 đến P06 với sổ 7/7. Phiếu P06 có 16 ảnh. Tiếp theo kiểm tra Safari trên iPhone thật và phản hồi của chủ game trước P07 • Ngọn đèn trở về. Bên dưới là lịch sử.

# 014 • P05 r1 • Đèn làng Thanh Diệp • 27/12/2026

[Chơi liền P00–P05](https://dungvo.github.io/apps/games/little-realms/story/) · [Thử ngay P05](https://dungvo.github.io/apps/games/little-realms/story/?p=5) · [Phiếu và ảnh P05](handoffs/P05.md) · [Quay về P04](https://dungvo.github.io/apps/games/little-realms/releases/p04-r1/)

- Nhánh little-realms/p05-thanh-diep, [PR #190](https://github.com/dungvo/dungvo.github.io/pull/190). Gameplay aecef19cbd77787f9d578187162aed8ad2d719df. Main a7b9280fa6c2a75e6c299587b8968cec78115d1f. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52076529977) • [Kiểm tra Chrome](https://github.com/dungvo/dungvo.github.io/actions/runs/52076924177). Nhánh little-realms/p05-browser-test chỉ dùng để kiểm thử.
- Chơi trong godot/Journey.tscn hoặc story/. Gặp Hạ cuối P04 rồi sang làng tìm Mộc. Đổi hạt từ P03, nhặt tại làng, ép dầu hoa hoặc tìm dầu ở bến. Sổ kho đọc kỹ năng, cầu và đai từ P04. Xem godot/README.md và specs/014-thanh-diep.
- Sẵn sàng nghiệm thu. Năm lượt thử trên URL thật đều qua, gồm sổ 6/6 từ đầu, 2/6 từ P04 và 1/6 khi vào làng trực tiếp. Chờ chủ game và thử Safari iPhone thật. Sửa lỗi chặn trước P06 • Giải cứu trên tán lá. Tiếp từ lời hẹn của Mộc, giữ đèn và tin cậy. Bên dưới là lịch sử.

# 013 • P04 r1 • Sợi chỉ bắc qua vực • 27/12/2026

[Chơi liền P00–P04](https://dungvo.github.io/apps/games/little-realms/story/) · [Thử ngay P04](https://dungvo.github.io/apps/games/little-realms/story/?p=4) · [Phiếu và ảnh](handoffs/P04.md) · [Quay về P03](https://dungvo.github.io/apps/games/little-realms/releases/p03-r1/)

- Nhánh little-realms/journey-p04, [PR #188](https://github.com/dungvo/dungvo.github.io/pull/188). Gameplay 1430781acf4538e91d0674cf0a738150a4f2015c. Main 2b2e1779f878447d0aab46f8732a79d3adbc64ad. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52050968849) • [Ba lượt thử trên Chrome](https://github.com/dungvo/dungvo.github.io/actions/runs/52051373820). Nhánh little-realms/journey-p04-check chỉ dùng để kiểm thử.
- Godot 4.8 trong godot/Journey.tscn. Web 4.4.1 dùng gói story/journey.bin. Ô lr.journey.v1 lưu phần hiện tại, trạng thái từng phần, trang bị và kỷ vật. Bốn ô cũ chỉ được đọc. Xem godot/README.md.
- Sẵn sàng nghiệm thu. P00 đến P04 chạy trong cùng một bản. Cần kiểm tra đổi cảnh, lưu khi đeo đai và zoom lúc lớn lên trên iPhone. Sửa lỗi chặn trước P05 • Đèn làng Thanh Diệp. Nối tiếp từ cuộc gặp Hạ ở cổng làng. Bên dưới là lịch sử.

# 012 • P03 r1 • Băng qua sân gạch • 27/12/2026

[Chơi P03](https://dungvo.github.io/apps/games/little-realms/releases/p03-r1/) · [Phiếu và ảnh](handoffs/P03.md) · [Quay về P02](https://dungvo.github.io/apps/games/little-realms/releases/p02-r1/)

- Nhánh little-realms/p03-courier, [PR #186](https://github.com/dungvo/dungvo.github.io/pull/186). Gameplay ca222a8d56c4479f1ff88c16e99edec8ff8cdee1. Main 5c811afcdae725b70d7b139cab28beb634dc1e4b. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52047596368) • [Chrome công khai](https://github.com/dungvo/dungvo.github.io/actions/runs/52047998254). Nhánh little-realms/p03-visual-review chỉ dùng để kiểm thử.
- Nguồn Godot 4.8 trong godot/Courier.tscn, Web 4.4.1. Xem godot/README.md. Ô lr.p03.r1 lưu hành trình và từng mốc. Đọc bản đồ P02, giữ nguyên ô cũ.
- Sẵn sàng nghiệm thu. Chờ phản hồi về điều khiển, gió đẩy ngang và tải lại ở đường râm trên Safari iPhone thật. Xử lý lỗi chặn trước P04 • Sợi chỉ bắc qua vực. Bên dưới là lịch sử.

# 011 • P02 r1 • Chiếc lá rách đôi • 27/12/2026

[Chơi P02](https://dungvo.github.io/apps/games/little-realms/releases/p02-r1/) · [Phiếu và ảnh](handoffs/P02.md) · [Quay về P01](https://dungvo.github.io/apps/games/little-realms/releases/p01-r1/)

- Nhánh little-realms/p02-torn-leaf, [PR #184](https://github.com/dungvo/dungvo.github.io/pull/184). Gameplay 86a109659574e6e3adc259d9ff071b0edcbb2a7d. Main 82bb1efb228791b5a7910b4cf5a19fdac786605f. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52043317830) • [Chrome công khai](https://github.com/dungvo/dungvo.github.io/actions/runs/52043750240). Giữ riêng nhánh little-realms/p02-visual-review.
- Nguồn Godot 4.8 trong godot/Leaf.tscn, Web 4.4.1. Xem godot/README.md. Ô lr.p02.r1 lưu vật chủ, vị trí, hướng, cỡ, cờ và mốc. Khôi phục ngay trước hoạt cảnh nếu thoát khi đang đổi cỡ hoặc đẩy lá. Đọc dây đeo P01, không sửa ô trước.
- Sẵn sàng nghiệm thu. Chưa có kết quả Safari trên iPhone thật. Tiếp nhận phản hồi về camera, đổi cỡ và tải lại ở bờ xa. Sửa lỗi chặn trước P03 • Băng qua sân gạch. Bên dưới là lịch sử.

# 010 • P01 r1 • Người đưa thư mắc kẹt • 27/12/2026

[Chơi P01](https://dungvo.github.io/apps/games/little-realms/releases/p01-r1/) · [Phiếu và ảnh](handoffs/P01.md) · [Quay lại P00](https://dungvo.github.io/apps/games/little-realms/releases/p00-r1/?v=11)

- Nhánh little-realms/p01-mailbag, [PR #182](https://github.com/dungvo/dungvo.github.io/pull/182). Gameplay cc4f7ffcfad6586163f13e5ee17a221b58dbd38b. Main d6294f1d6655189ed51182b62bd4db4afa3ad872. [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52041070169) và [Chrome trên URL thật](https://github.com/dungvo/dungvo.github.io/actions/runs/52041363892). Nhánh little-realms/p01-visual-review chỉ dành cho QA.
- Nguồn Godot 4.8 trong godot/Mail.tscn. Xem godot/README.md. Web 4.4.1. Ô lr.p01.r1 riêng, tải lại theo mốc an toàn. Nhận biết P00 đã trao đèn, giữ nguyên dữ liệu cũ.
- Sẵn sàng nghiệm thu. Chưa có xác nhận trên iPhone. Phiên sau đối chiếu phản hồi về camera sát thân cây, chạy kết hợp vuốt, tải lại khi cầm túi. Nếu có lỗi chặn thì sửa P01 trước P02 • Chiếc lá rách đôi. Bên dưới là lịch sử.

# 009 • P00 r1.1 • 27/12/2026

[Chơi Ba dấu chân sau mưa](https://dungvo.github.io/apps/games/little-realms/releases/p00-r1/?v=11) · [Phiếu và ảnh](handoffs/P00.md) · [008 dự phòng](https://dungvo.github.io/apps/games/little-realms/?v=db153a37)

- Nhánh little-realms/p00-ba-dau-chan (#179), sau đó little-realms/p00-web-save (#180). Mã gameplay d68c3d597dc904ebbfb43d20ac592be8bd080996, [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52035839782). QA ở little-realms/p00-visual-review, không nhập nhánh kiểm tra vào main.
- [Lượt r1](https://github.com/dungvo/dungvo.github.io/actions/runs/52035128410) mất mốc 2 trên Chrome. [Ứng viên r1.1](https://github.com/dungvo/dungvo.github.io/actions/runs/52035672634) khôi phục đúng mốc 2, 5 và 0. Giữ nguyên 008. Không dùng /play/ để mở P00.
- Chờ chủ game thử. Khi tiếp nhận phản hồi, kiểm tra trước góc xa dưới xà hiên, quay về khi cầm đèn, độ mượt và lưu trên iPhone. Chưa mở P01. Bên dưới là lịch sử.

# 009 • P00 đang lập kế hoạch • 27/12/2026
Nhánh little-realms/009-playable-phases. Base db153a3747824fe02476ee3daf148d7c7102b977. Đọc [PHASES.md](PHASES.md) và specs/009-first-trail. Không có thay đổi gameplay trong bản kế hoạch này.
- Bản chơi ổn định [008](https://dungvo.github.io/apps/games/little-realms/?v=db153a37), PR #177 đã merge, [Pages #560](https://github.com/dungvo/dungvo.github.io/actions/runs/51977227646) thành công. Đã chạy lại 5 bài Node của 008, mã thoát 0. Việc thử điện thoại thật của 008 vẫn mở.
- /play/ là Godot 006. Phiên trước đã gặp thông báo lỗi mở Godot Web. Chưa xác nhận nguyên nhân. Không gọi 006 là P00. Giữ bản web chính hoạt động.
- Việc tiếp theo là T01. Tái hiện lỗi, ghi rõ điều kiện thiếu, kiểm tra phiên bản WASM và gói, sau đó hoàn thành hành trình đèn của Mộc. Không bắt đầu P01 khi P00 chưa chơi và nghiệm thu được.
- Cuối phiên cập nhật tệp này. Khi có bản thật, tạo handoffs/P00.md theo mẫu, chạy node specs/review.cjs P00. Các mục phía dưới là lịch sử.

# 008 • Vòng quanh thế giới • 26/12/2026
Nhánh little-realms/008-orbit. Base 7c97bd8e13436777bffbfda3fd05585b46234f48. Gameplay 0239e4a83859556bb5a9a6b01069b3e86afae724.
Áp dụng cho index.html ở trang chính Little Realms. Bản Godot trong play/ vẫn là 006. Từ Bản đồ chọn Vòng quanh thế giới. Tự đi theo một trục ở đường 270, chu vi 21600, 12 chặng. Kéo cần để ngắt, mở lại để tiếp tục hoặc về nơi trước chuyến đi. Thế giới nối hai cặp cạnh, không phải mô phỏng địa cầu. Mỗi vùng có địa hình riêng, trung tâm giữ các nhiệm vụ cũ.
Đã chạy node tests/orbit.cjs, horizon.cjs, meadow.cjs, explore.cjs và camera.cjs. Mô phỏng 20 lần qua rìa, khớp độ cao, 4 hướng tự đi, một vòng bằng phím, lưu và tiếp tục. Chưa đo hiệu năng trên điện thoại thật. Phiên sau kiểm tra Pages, vuốt camera và mức dùng bộ nhớ trên iOS, xem xét chuyển cơ chế sang Godot. Tài liệu cũ bên dưới.

# 007 • GitHub Pages
PR #176 • little-realms/001-lotus-frontier. Source 1b08115c23e8578baeee04557d0493b62663aa4a. Chủ dự án yêu cầu phát hành trên Pages.
Bản Godot tại play/, bản nhẹ tại thư mục cha. Xem play/README.md trước khi thay bộ chạy. Đã kiểm tra gói PCK trên Godot 4.8 headless, 10 điểm, đồng hồ, camera, cảm ứng mô phỏng, trại, lưu cũ. Chưa xác nhận WebGL trên thiết bị thật. Phiên sau kiểm tra Pages, Safari và lưu sau tải lại. Giữ T04 của 006.

# Little Realms • 006 • 26/12/2026
[PR #176](https://github.com/dungvo/dungvo.github.io/pull/176) · little-realms/001-lotus-frontier → main. Base c50b9e5c77fae9ffd8d3a045205f54bf0a39416f. Gameplay 12133aecda74ec35629ee31451f9a81ad0c40521. Kiểm tra HEAD, PR và CI khi bắt đầu.

## Đã thực hiện
Godot 4.8 GDScript Mobile. Mở godot/project.godot rồi nhấn F5. G để đổi cỡ, 1–3 để đi trong sân tới Chậu đất, Vườn cúc, Hồ sao. G trong vòng sáng đưa người chơi tới gần điểm nhiệm vụ. R từ sân trở lại chỗ vừa rời đồng cỏ. Thu đủ ba mảnh theo hướng dẫn godot/README.md để mở B bay. Đồng cỏ giữ mười địa điểm, bản đồ, bốn camera, trại và các trạm. Mỗi ngày tí hon mất 240 giây chơi tương ứng 5 giây sân. Sân chạy 1:1. Giữ khóa lưu cũ. Không đổi HTML.

## Bằng chứng
Đã giải nén Little-Realms-Lens.zip và chạy lại bốn bài Godot headless. --script lens_test.gd kiểm tra hai đồng hồ, đổi cỡ, trở về, lưu sân, ba cổng, sai và đúng giờ, cánh bay và hạ cánh. --script routes_test.gd qua 100/100 tuyến. --script atlas_test.gd kiểm tra vùng chạm mô phỏng 812×375. -- --test qua bản lưu cũ, 10 điểm, nhảy, trại và camera. Chưa kiểm tra hình render, FPS hoặc thiết bị thật. Sân có biên, cổng chuyển cảnh sang các điểm có sẵn. Vật trang trí có thể đi xuyên. Khu phố, hồ sen và thành phố vi mô vẫn thuộc bản web.

## Phiên tiếp theo
Chạy node specs/session.cjs. Ưu tiên T04, kiểm tra che khuất camera sân và cánh, HUD khi bay, cảm ứng và tốc độ trên iPhone, Android. Nếu chưa có thiết bị, giữ T04 mở. Đề xuất spec 007 nối vùng hồ sen bằng lối đi mới, có chỗ đáp trên lá và mốc quay về sân. Không tự merge hoặc deploy.

## QA update · 01/01/2027
- F02 prototype: full 12/12 existing manifest tests passed on Godot 4.8, plus dedicated F02 check PASS (13 groups total across both runs). This is not a Web/browser release. Keep branch isolated.
- F01 public browser CI [run 53069745978](https://github.com/dungvo/dungvo.github.io/actions/runs/53069745978) reached Godot JOURNEY_READY on desktop and loaded the fixture, then page.screenshot timed out at 30 s during first walk before displacement assertion. Public pack checksum PASS; visual/mobile assertions not PASS. Retry QA branch commit c61912051f2fec5dcb05796c5f050b58c50cb84f: release input and record runtime displacement before screenshot; screenshot gate remains open if unavailable. [QA runs](https://github.com/dungvo/dungvo.github.io/actions?query=branch%3Alittle-realms%2Ff01-visual-review). No owner or iPhone approval.
