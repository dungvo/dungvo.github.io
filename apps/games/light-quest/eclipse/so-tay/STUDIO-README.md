# Eclipse Studio 01

Asset Review inventories verified files from main, matching their blob SHA against the Godot 1.0.2 source. Concept/capture labels are inferred from documented naming. Review is device-local and can export JSON. Visual Lab contains 12 original Canvas 2D prototypes, not gameplay code. Each exports a versioned design preset with Godot mapping. No CDN required. Next: independent creature/boss sprites, item icons, import presets into Godot with tests, Safari device QA. Keep simulation/hitbox independent of render timing. Main-only docs update; Godot source SHA and build stay unchanged.

## V2 Combat Lab
10 motion studies, 3 layered SVG boss prototypes (body/left/right/full), real Godot character sprite animation, timeline, frame step, hitbox overlay, camera shake, recipe export. No CDN, Canvas 2D. New vector bosses are not Godot assets; no gameplay changes. The sequence is scripted and hitboxes are illustrative, not a collision simulation. Next: browser/device QA, paint new frame sheets, port chosen rig/VFX into Godot.

## V3 Motion Library
24 original Canvas studies in movement, weapon, elements, boss/summon, environment and UI/cinematic. References are linked; no third-party game assets copied. Static thumbnails use the same renderer; interactive stage, playback, color/speed/density, local shortlist and notes, JSON export. These are scripted visual studies, not real physics, GPU shaders or gameplay. Next: actual-browser visual QA and port reviewed favorites to Godot.

## Quality reset 1.1
User feedback 03/12/2026: prioritize actual Godot visual quality and gameplay over new demo counts. See [QUALITY-RESET-1.1.md](QUALITY-RESET-1.1.md). No source or build changes in this checkpoint.

## Quality Slice 01 — Chuông Tàn
Standalone playable Canvas web arena. Original bronze bell vector boss, existing An sprite and combat-ink flipbook, old line mode comparison, fixed 120 Hz simulation, three attack patterns, phase two, collision/HP, touch controls. Not Godot integration, not a new animation sheet. Main game build unchanged. Physical device QA pending.

## Quality Slice 02 · Ba lưỡi trăng (04/12/2026)
Open quality-slice.html from the handbook. Web prototype, based on Slice 01 on main at 6ffa9e1. Godot 4.4.1 release 1.0.2, development and PR #85 were all at source 22a2a7d on entry.

moon-relics.svg has three 128 × 144 cells facing right (crescent, spirit, translucent ribbon). moon-arsenal.js stores world-space trails and samples the moving hero on return. Automatic range is 290 world units, Q extends it to 410. Each crescent resolves one hit on arrival. E summons a four-second guard. bell-resonance.js owns timings, tells, shockwave and volley collision, the three marked ultimate strikes and the post-attack opening. Controls include replay, slow motion, orbit width, device-local notes and favorite.

QA: headless Chromium with keyboard and emulated touch at 1280×800, 812×375 and 375×812. Loaded all atlas images, captured the playable arena, checked horizontal overflow, exercised movement and summoning. In-browser fixed-step checks covered wind-up/strike/return, 12 damage per flight after jumping and dashing, all five boss patterns, awakening, victory, defeat and reset. Visual review led to a continuous tapered ribbon, engraved bronze banding, revised floor and a landscape canvas height limit. Physical iPhone performance and Safari remain to be measured. Next: review the flight readability and dodge windows before authoring a Godot port or extending the cast.

## Visual Lab · Phim vật liệu
visual-lab.html#vat-lieu automatically plays a muted inline H.264 playlist. Forge and Tide are original 6-second material studies, Moon is a 12-second staged capture from the Slice 02 simulation. Reels are independent of input and game state. Select a thumbnail to switch, use native controls to scrub or pause, and use the two buttons for half-speed or single-scene repeat. Reduced-motion preference starts on the poster. Native play remains available if autoplay is blocked. Source for the two offline studies: reels/render.py (forge tide). Output is 768×432 at 30 encoded frames per second. This is video playback, not a device or Godot performance measurement.

Hỏa tức adds a fourth reel, a six-second hero cast composited from a warm-luminance key of BrillLyle’s CC0 fireplace plate. Source and bake command are in reels/fire-sword.py.

## Visual Lab · Cận cảnh vật liệu
The forge remains the reference film. Cinder, Tide and Moon default to four-second close-ups, rendered at 704×396, 30 fps. Use Xem bản trước to review the original presentations, including the Slice 02 capture. These three new studies are offline art direction, independent of the campaign and its combat rules.

Bake each study using Blender 4.3 and reels/material-study/stage.py. Pass the film ID and a frame directory after --. Then run finish.py with the same film ID and directory; cinder also expects the original BrillLyle CC0 fireplace video as its third argument. Camera-space anchors bind the composited flame and impact sparks to metal geometry. Tide uses a displaced water surface and ballistic droplets. The source geometry, materials, easing and contact timing can be edited independently.

## Visual Lab · Toàn cảnh giao chiêu
Three five-second room-scale films use An’s existing run and attack poses, the same Cycles bronze bell and curved blades as the close-ups, and the project environments. Open #moon-wide, #cinder-wide or #tide-wide. The original skill hashes still open the approved review route in close-up. The angle selector and previous-version comparison work separately. These are staged offline films; they do not change combat or saves.

Render the transparent props with Blender using material-study/stage.py -- moon /tmp/props --props, then run material-study/encounter.py /tmp/props /path/to/ABOedit2015-Video-Fire.webm moon tide cinder. Fire uses the existing CC0 plate and frame-local sword sockets. Water samples the scene color on a moving crest. Moon blades return to the moving hero after staggered contacts. Export is 768×432 at 30 fps.

## Visual Lab · Lửa trào và sóng cuộn
Wide view now opens cinder-surge and tide-surge. Previous in wide view opens the preceding wide takes for an equal-scale comparison. Close-up and Moon continue using their existing routes. element_surges.py supplies the sustained fire jet, rising impact plume, crest, refraction, spray and wash. Run the encounter bake with tide cinder after producing the room-scale props. The 768×432 clips have 150 frames each. They are offline review footage.

## Visual Lab · Kiếm thủy triều — ngọn sóng đổ
The wide tide link selects tide-breaker. The previous button pairs it with tide-surge at the same camera scale. The four-second close-up still uses tide-study. The new five-second offline shot uses an animated closed wave mesh, refractive room plate, separate crest, spray and receding wash. Material IOR is 1.333. The wave profile is authored, not a fluid simulation.
From reels/material-study, prepare existing props with stage.py, then run python breaker_plates.py /tmp/props /tmp/plates, blender -b -t 8 -P breaker.py -- /tmp/plates /tmp/break, and python breaker_finish.py /tmp/plates /tmp/break.

### Song đấu trên cầu đá · Visual Lab

Mở `visual-lab.html#song-dau` để xem phim tự diễn 34 giây. Bốn mốc trên trình chiếu lần lượt là giao kiếm, thức tỉnh (14 giây), Tam hồi đoạn âm (23 giây) và phản công hợp nhất (29,9 giây). Có âm thanh chuông, tua chậm và lặp lại. Trình duyệt bắt đầu ở chế độ tắt tiếng.

Hai tuyến di chuyển riêng điều khiển nhảy, né, đánh chéo sân và hồi sức. Kiếm trăng vòng về vị trí mới của An. Kiếm linh chặn một viên đạn trước khi xuất kích. Ba hồi chuông có độ lan khác nhau. Phản công dùng lại chất liệu Hoả Tức và Kiếm Thuỷ Triều, thêm hơi nước và giọt bám trên đồng. Đây là phim dựng cho Visual Lab, chưa tích hợp hành vi vào Godot.

Để dựng lại từ thư mục `reels/material-study`, chạy `blender -b -P stage.py -- moon /tmp/props --props --duel`, sau đó `python duel.py /tmp/props`. Giữ các phim nguồn trong thư mục reels khi dựng. Video dùng H.264/AAC với metadata ở đầu tệp, đồng hồ hình và tiếng cùng bắt đầu từ giây 0.

### Song đấu tại Điện Nguyệt

`quality-slice.html#tu-dau` mở trận Canvas ở chế độ quan sát. Bấm phím điều khiển hoặc nút cảm ứng để cầm kiếm giữa trận. Trang không có fragment mở thẳng chế độ chơi. Hai chế độ dùng chung mô phỏng và va chạm.

Tham khảo nhịp giữ khoảng cách của trận Hornet–Lace. An có lấy đà, bước tới theo từng nhát chém và khoảng hồi kiếm. Chuông Tàn khóa điểm đáp trước khi nhảy nện, có thể nhảy qua vai An và hở sườn khi hồi sức. Vỏ chuông và dùi chuông được dựng từ mô hình trong stage.py với tùy chọn --props --duel. Hai lớp xoay độc lập theo vận tốc. Sân dùng tranh guardian-hall và nhịp cầu trong atlas ruins. Âm tổng hợp bật bằng nút trên trang.

Kiểm tra trên Chromium với đồng hồ mô phỏng 120 bước/giây cho thấy hai pha, đổi phía và kết thúc trận. Kiểm tra bàn phím tiếp quản và sự kiện nút nhảy ở viewport 375 px. Chưa đo trên iPhone vật lý. Bản thử nghiệm web, chưa xuất Godot.

### Điện Nguyệt · Chuyển thế kiếm

An dùng hình vẽ phân lớp và các khớp chuyển động liên tục trong an-motion.js. Ba thế kiếm có đường đi bàn tay, góc kiếm và điểm dồn trọng lượng riêng. MoonArsenal lấy đường vệt từ mũi kiếm của cùng tư thế. Vạt áo trễ theo vận tốc, đầu gối gập khi hạ người, nhát đánh hụt có thời gian thu kiếm. Dải ấn trên chuông trễ theo vận tốc ngang. Chế độ xem tự đấu và cầm kiếm dùng cùng mô phỏng. Đã chạy Chromium ở tốc độ thường, chậm ×0,4, mô phỏng đủ hai pha và thử nút nhảy ở khung 375 px.

### Điện Nguyệt · Sân đấu minh họa

Hai tranh gốc vigil-court.svg và vigil-warden.svg dùng cho trận tự đấu và khi cầm kiếm. Lớp sương sáng tách hai đấu thủ khỏi tháp xa. Tay cầm chuông nâng lên khi boss báo đòn; An hạ hông và ghì chân sau khi đổi hướng. Đã thử Chromium ở tốc độ thường và ×0,4, mô phỏng đến hết trận hai pha và thử nút nhảy ở khung 375 px. Bản Canvas, chưa đo trên iPhone thật.

### An · Tạo hình kiếm sĩ
Dùng lại tranh An trong heroes, hero-run, hero-states và an-combo cho cả tự đấu và cầm kiếm. Các tư thế chung đường chân, chuyển trọng tâm khi hạ người và điểm mũi kiếm theo từng hình. Thay tạo hình riêng An, giữ sân đấu và boss của lần review trước.

### Song đấu · Đổi cự ly
An lướt xa, lùi ra biên dùng Hỏa tức, Thủy triều và tích cả hai để Hợp nhất. Điều khiển R/T/F hoặc các nút nguyên tố. Boss có Chuông đuổi bóng nổ lần lượt ba điểm rồi phát sóng, và cú giáng pha hai có hai dư chấn. Đã chạy mô phỏng tự đấu hai pha trong Chromium và thử nút Hỏa tức ở khung 375 px. Hình nguyên tố dùng flipbook thời gian thực; phim trình diễn trong Visual Lab vẫn là tài sản riêng.

### Ca đèn đầu tiên · Bản truyện tương tác
ca-den.html và ca-den.js triển khai tuyến văn học mở rộng, 10 chương theo tuyến địa danh đã có và hậu truyện. Chương 6 giải thích vùng nhật thực trong kính, chương 7 xác định người kéo chốt, chương 9 cho biết cha lên bờ nào. Lựa chọn vé và cặp thư/bản in cho hai kết quả độc lập. Lưu tiến độ đọc cục bộ, không ghi vào save Godot. truyen.html tiếp tục mô tả bản game hiện hành.
