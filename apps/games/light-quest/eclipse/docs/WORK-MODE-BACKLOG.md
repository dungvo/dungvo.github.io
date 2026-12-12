# Work Mode Backlog · Light Quest Eclipse

## Đợt Kẻ Dệt Bóng và thư viện chơi thử · 12/12/2026

Tiếp từ `ef65259624f0a27b8ab8393d21f16cb2dabb2d0c` trên PR #158. Mở `gallery/index.html` trong bản xuất, hoặc nhấn **Chơi thử & ảnh** trên menu Web. Hai nhân vật, ba boss và ba điểm luyện. Lượt thử giữ tiến độ tạm trong RAM và khôi phục chiến dịch khi thoát. Chương 3 trong mục đọc có cảnh Tín nhận ra động tác vá lưới.

| Hạng mục | Planned | Implemented | Playtested |
| --- | --- | --- | --- |
| Boss Hầm Bóng | Điểm đến đọc được trước khi bóng mất | Gợn 600/420 ms, tan ở 240 ms cuối, tái hiện 200 ms, chỉ bạc tùy chọn, vòng hồi đòn, ở pha hai loạt kim sau dịch chuyển nối tới triện khóa vị trí mới; An có thể lướt qua triện để mở phản kích | 36/26 nhịp vật lý ở 60 Hz cho cả hai tình trạng manh mối. Hành trình chương 1–3 với An/Kha và trận Web đã chạy. Chưa đo tỷ lệ đọc đúng của người mới. |
| Dị hỏa | Phân biệt kiếm nước và chưởng lửa bằng hình và âm | Kiếm có hai viền sóng ở điểm chạm; Hỏa tức lóe tại viên đạn bị Bàn Tay Giữ Bờ xóa; cao độ xuất chiêu và va chạm riêng | Test ba phép, một viên đạn đi vào vùng lửa; video Web có tiếng và kiếm nước. |
| Vào nhanh và gallery | Đến thẳng sáu điểm, tách tiến độ chiến dịch | Menu, liên kết sâu, ảnh so sánh, ảnh Kha, combo, bản đồ, bí mật, video 7,99 giây có tiếng | Test cả sáu lối vào rồi thoát, so tệp save từng byte. Web desktop và cấu hình cảm ứng giả lập. |
| Hiệu năng phần I | 60 FPS desktop, 30 FPS mobile | Gom nét mặt đất và bỏ lệnh vẽ kho bia ngầm khi đứng trên bờ | Chưa đạt mục tiêu trên SwiftShader. Cần desktop GPU thật và Safari trên iPhone; ưu tiên đo trận có nhiều đạn và pha hai. |

### Số đo trận Web

Linux, AMD EPYC 9V74, Chrome Headless Shell 143, WebGL2 qua ANGLE/Vulkan SwiftShader. Desktop 960×540 DPR1; cảm ứng 812×375 DPR3, viewport nội bộ Godot 960×540, HiDPI Web tắt. Hai bản dùng cùng WASM đơn luồng và cùng lối vào nhanh. Sau một giây làm nóng, game lấy 12 mẫu cách nhau 0,5 giây. Thứ tự lượt là trước, sau, sau, trước. FPS lấy từ số khung thực vẽ chia thời gian tường. Thời gian CPU trang lấy từ CDP TaskDuration, có thể bao gồm công việc khác của trang. Thời gian GPU là truy vấn WebGL quanh lệnh vẽ trên **GPU phần mềm**, đo ở lượt riêng, tải máy có thể dao động.

| Bản / cấu hình | FPS trung bình 2 lượt | Process ms p50 | Physics ms p50 | Draw calls p50 | GPU ms p50 (n) | CPU trang ms/giây |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| before / desktop | 18.05 | 69.90 | 2.70 | 242.5 | 62.82 (16) | 995.6 |
| before / touch | 19.68 | 67.15 | 2.80 | 346 | 45.12 (22) | 997.0 |
| after / desktop | 18.54 | 69.80 | 3.20 | 218 | 43.55 (21) | 993.4 |
| after / touch | 21.01 | 67.15 | 2.70 | 322 | 55.81 (17) | 993.5 |

Cả bốn cấu hình báo 107.826.087 byte texture (102,83 MiB), 3 đối tượng vật lý hoạt động ở trung vị. WASM 43.699.190 byte trước và sau. Mẫu gồm cả số hạt hiệu ứng CPU và số đạn đang sống; đỉnh tương ứng 14 và 2 trong phép đo này. [Dữ liệu từng lượt](weaver-web-profile.json). Để đo lại, mở `index.html?practice=weaver&thread=1&profile=1`, đọc dòng `ECLIPSE PROFILE` trên console. Thời gian đánh trong test chưa phải thời lượng chơi phần I.

**Bàn giao cho lượt ba giờ.** Lấy HEAD và CI của #158, so với `source_sha` ở preview riêng rồi xem clip trước khi sửa boss. Thử người chơi mới nhận ra hai dấu của pha hai lúc nào. Đo lại trên GPU phần cứng, xem riêng Hỏa tức và mưa năm bấc. Viết tiếp truyện chương 4 sau khi đối chiếu hành trình Tháp Gió. Giữ thứ tự hoàn thiện và đo phần I trước khi mở phần II.

## Điểm bàn giao ngày 12/12/2026

HEAD đầu lượt là `4a63d7c`. Đợt trước đã làm đường vồ của Lang Vương và chương truyện thứ ba. CI #218 xuất Web thành công rồi dừng vì phép thử trang đọc chọn cả hai chương đang gấp. Bài thử nay chọn đúng từng chương và xác nhận người đọc mở được cả hai.

**Dòng Nước Mang Ký Ức, chương 3.** Mang ba bấc từ làng và rừng vào Hầm Bóng, xuống Giếng Bản Đồ, hạ thước và in ngấn nước lên vải ở Kho Bia. Đứng trên bệ bia nhìn về van bên trái. Bện Kiếm Rẽ Con Nước rồi tung G để nước tới van. Bện Mưa Đèn Qua Bãi, chờ chiêu hồi rồi tung vào nước. Nút sáp bật ra. Xuống chân bia, nhặt sợi chỉ bạc và dùng E để thông ra bờ trước đấu trường. Đi ngược qua cùng điểm được. Đường chính vẫn dùng thang dây cũ. Nhật ký ghi nhận bí mật, chương 3 nay kể chuyện Tín nhận ra dấu răng trên sáp.

| Hạng mục | Trạng thái của lượt này |
| --- | --- |
| Van nước, phản ứng của hai phép tại điểm trúng, hốc chỉ, đường tắt | Đã triển khai và chạy Godot 4.4.1 với An và Kha. Test chuẩn bị ba bấc rồi dùng điều khiển đi từ đầu Hầm Bóng, dùng hỏa trước nước, mở van đúng thứ tự, lấy chỉ, đi hai chiều và mở lại save. |
| Ảnh hưởng tới boss Hầm Bóng | Chưa triển khai. Lượt kế tiếp thử cho người chơi đọc vị trí xuất hiện sau khi Kẻ Dệt Bóng dịch chuyển qua gợn nước. So sánh cả hai pha và bản lưu chưa tìm được chỉ. |
| Tiểu thuyết chương 4, đánh giá người mới, thời lượng thực | Còn trong backlog. Lịch phát triển ba giờ đọc HEAD và log CI trước khi lấy mục tiếp. |

## Điểm bàn giao ngày 11/12/2026

PR [#158](https://github.com/dungvo/dungvo.github.io/pull/158) dùng nhánh `feature/eclipse-combat-readability-v6`, base `feature/eclipse-godot-room-select-v1`. Mốc vào đợt này là `ac03a2d`. Các bản sửa báo đòn, combo và VFX đã nằm trong lịch sử nhánh. Trước khi viết tiếp, lấy HEAD hiện tại của PR, đọc các commit kể từ mốc bàn giao và xem workflow trên đúng SHA. Cùng một HEAD có thể đã được task ba giờ cập nhật. Push fast-forward hoặc dùng điều kiện expected SHA. Giữ nguyên quy trình duyệt trước khi phát hành lên Pages.

**Đợt Buồng Chuông Bùn.** Từ menu chiến dịch, chọn An hoặc Kha, đi sang trái khi xuất hiện ở làng. Nhấn E tại nắp đồng. Gõ hai chuông theo vạch triều, nhảy lên võng lấy con thoi, dùng dây ra gần trụ. Qua cổng sau Vệ Binh, trao thoi ở cọc chẻ đầu Rừng Vọng rồi trở về xem cờ. Nhiệm vụ nằm trong nhật ký việc bên đường. Chương 1 và 2 của tiểu thuyết mở từ nút Đọc truyện trên menu Web. Chương 2 mặc định gấp lại.

| Chương phần I | Khu có trong địa đồ sau đợt này | Bằng chứng và phần còn lại |
| --- | ---: | --- |
| 1 · Làng Trăng | 6 gốc + 1 mới | Buồng Chuông Bùn, hai chuông, bậc kéo lên, võng, dây hai chiều, cờ. Tự động chơi từ làng tới hết trận Vệ Binh với An/Kha. Cần người mới tìm cửa không chỉ dẫn. |
| 2 · Rừng Vọng | 6 | Từ cổng thật đem thoi sang cọc rồi quay về, kiểm cả lưu trên đĩa. Rà nhịp trận Lang Vương trong đợt tiếp. |
| 3 · Hầm Bóng | 7 | Tuyến giếng và survey có test riêng. Chương 3 đã có trong mục đọc. Hai phép dung hợp mở dòng nước, lấy chỉ và thông đường tắt. |
| 4 · Tháp Gió | 6 | Tuyến cầu và đổi gió có hồi quy. |
| 5 · Vườn Treo | 7 | Tuyến móc, lá buồm, quay lại nhà ươm có hồi quy. |
| 6 · Đỉnh Nguyệt | 6 | Kính khảo sát và đường lên đỉnh có hồi quy. |
| 7 · Đường Chân Trời | 7 | Đường bờ, chuông triều, tuyến đoàn tụ có hồi quy. |
| 8 · Bờ Đá Ba Thời | 7 | Lối đi thay đổi theo thời đại, tách save chiến dịch và luyện tập. |
| 9 · Bến Chìm | 6 | Linh, dây xích, bến và trang sổ có hồi quy. |
| 10 · Hải Đăng Cuối Triều | 6 | Gương, đối trọng và kết bình minh có hồi quy. |
| Phần II trở đi | Chưa lập danh mục | Giữ móc truyện, chờ nghiệm thu phần I. |

Các con số đếm vị trí có biên phòng trong atlas. Phần I hiện có 65 khu và 10 chương. Số giờ chơi thực chất chưa được xác minh. Truyện web hiện có ba chương. Các chương 4–10 chưa có bản văn trong mục đọc này. Mốc 1.0.2 của bản xuất trước là phiên bản phần mềm.

## Bằng chứng bàn giao

- Godot `4.4.1.stable.official.49a5bc7b6`. Chạy `godot --headless --editor --import --quit`, rồi `godot --headless --fixed-fps 60 --script res://tests/mud_bells_test.gd`. Kiểm vào từ cảnh chính, chuông sai trước, đi đúng thứ tự, va chạm trên hai bậc, dây hai chiều, hồi sinh, mở lại save, hai pha của Vệ Binh, sang rừng và trở về.
- Các bộ `campaign_playthrough`, `continuous_journey_test`, `world_atlas_test`, `campaign_log_test`, `wick_ritual_test` và `port_rescue_test` bảo vệ các tuyến cũ. Workflow xuất Web và lưu artifact `eclipse-web-preview`. Mở qua HTTP để Godot tải WASM và PCK. Bản preview riêng dùng cùng nội dung game, có hai chương tại `truyen/index.html`.
- `tests/mud_bells_web.cjs` mở truyện bằng nút trong game, mở chương 2, đóng tab, điều khiển tới cửa và kiểm ô phòng mới do game ghi vào IndexedDB. Hai chế độ là Chromium 960×540 bàn phím và 812×375 DPR 3 cảm ứng mô phỏng. [Khung Web ở cửa buồng](qa/buong-chuong-bun-web.webp).
- Chưa có playtest mù hoặc đo nhiệt/FPS/độ trễ trên iPhone thật. Các số lần hoàn thành tự động không dùng để suy ra số giờ chơi.

## Hàng đợi theo giá trị người chơi

1. **Lang Vương nghe dây báo ghe.** Từ cọc cờ trong rừng, dạy một dấu lệch nhịp an toàn bằng hình ở dây. Trong trận, cho pha hai telegraph rõ chân tiếp đất của cú vồ kế tiếp và khoảng phản công. Nghiệm thu bằng An và Kha ở hai mép đấu trường, chơi lại sau khi chết, và kiểm cả save chưa buộc thoi. Tuyến chính luôn đọc được đòn.
2. **Hầm Bóng và trang truyện thứ ba.** Nối nhân vật được cứu ở bờ với bản đồ đường nước. Thử một tác động môi trường của kỹ năng dung hợp đang có. Cần vật dạy ở chỗ an toàn, một quyết định khi có áp lực và lối cũ đổi sau khi sử dụng. Viết cao trào chương theo kết quả đã chơi được.
3. **Đo phần I.** Mời người chưa biết lời giải tìm buồng từ đầu làng; ghi có thấy nắp đồng, mất bao lâu tìm vạch thứ hai và có tự quay về sau khi treo cờ. Sau đó lấy mẫu các chương 3–10 để nhận ra đoạn trống, thử lại vì camera hoặc thời gian đi bộ quá dài. Ghi thời lượng thực theo [quy ước thiết kế](ECLIPSE-GAME-DESIGN-DNA.md).

Ở lượt kế tiếp, ghi lại HEAD nguồn, nhánh, run ID, kết quả thật, link bản chơi và nhánh nội dung đã chọn. Kiểm build-info của Pages riêng với artifact PR. Nếu đồng thời có commit mới, đọc thay đổi ấy trước khi cập nhật nhánh.
