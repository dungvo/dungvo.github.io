# Work Mode Backlog · Light Quest Eclipse

## Điểm bàn giao ngày 11/12/2026

PR [#158](https://github.com/dungvo/dungvo.github.io/pull/158) dùng nhánh `feature/eclipse-combat-readability-v6`, base `feature/eclipse-godot-room-select-v1`. Mốc vào đợt này là `ac03a2d`. Các bản sửa báo đòn, combo và VFX đã nằm trong lịch sử nhánh. Trước khi viết tiếp, lấy HEAD hiện tại của PR, đọc các commit kể từ mốc bàn giao và xem workflow trên đúng SHA. Cùng một HEAD có thể đã được task ba giờ cập nhật. Push fast-forward hoặc dùng điều kiện expected SHA. Giữ nguyên quy trình duyệt trước khi phát hành lên Pages.

**Đợt Buồng Chuông Bùn.** Từ menu chiến dịch, chọn An hoặc Kha, đi sang trái khi xuất hiện ở làng. Nhấn E tại nắp đồng. Gõ hai chuông theo vạch triều, nhảy lên võng lấy con thoi, dùng dây ra gần trụ. Qua cổng sau Vệ Binh, trao thoi ở cọc chẻ đầu Rừng Vọng rồi trở về xem cờ. Nhiệm vụ nằm trong nhật ký việc bên đường. Chương 1 và 2 của tiểu thuyết mở từ nút Đọc truyện trên menu Web. Chương 2 mặc định gấp lại.

| Chương phần I | Khu có trong địa đồ sau đợt này | Bằng chứng và phần còn lại |
| --- | ---: | --- |
| 1 · Làng Trăng | 6 gốc + 1 mới | Buồng Chuông Bùn, hai chuông, bậc kéo lên, võng, dây hai chiều, cờ. Tự động chơi từ làng tới hết trận Vệ Binh với An/Kha. Cần người mới tìm cửa không chỉ dẫn. |
| 2 · Rừng Vọng | 6 | Từ cổng thật đem thoi sang cọc rồi quay về, kiểm cả lưu trên đĩa. Rà nhịp trận Lang Vương trong đợt tiếp. |
| 3 · Hầm Bóng | 7 | Tuyến giếng và survey có test riêng. Chương truyện kế tiếp đang chờ viết cùng sự kiện gameplay. |
| 4 · Tháp Gió | 6 | Tuyến cầu và đổi gió có hồi quy. |
| 5 · Vườn Treo | 7 | Tuyến móc, lá buồm, quay lại nhà ươm có hồi quy. |
| 6 · Đỉnh Nguyệt | 6 | Kính khảo sát và đường lên đỉnh có hồi quy. |
| 7 · Đường Chân Trời | 7 | Đường bờ, chuông triều, tuyến đoàn tụ có hồi quy. |
| 8 · Bờ Đá Ba Thời | 7 | Lối đi thay đổi theo thời đại, tách save chiến dịch và luyện tập. |
| 9 · Bến Chìm | 6 | Linh, dây xích, bến và trang sổ có hồi quy. |
| 10 · Hải Đăng Cuối Triều | 6 | Gương, đối trọng và kết bình minh có hồi quy. |
| Phần II trở đi | Chưa lập danh mục | Giữ móc truyện, chờ nghiệm thu phần I. |

Các con số đếm vị trí có biên phòng trong atlas. Phần I hiện có 65 khu và 10 chương. Số giờ chơi thực chất chưa được xác minh. Truyện web đã viết hai chương; các chương 3–10 chưa có bản văn trong mục đọc này. Mốc 1.0.2 của bản xuất trước là phiên bản phần mềm.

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
