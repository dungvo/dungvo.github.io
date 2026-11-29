# Bàn giao Light Quest Eclipse V21 · 29/11/2026

## Mở đúng bản

- [Chơi V21 trên GitHub Pages](https://dungvo.github.io/apps/games/light-quest/eclipse/godot-play/index.html?release=1da26bd8c9a4)
- [Mã nguồn đúng bản phát hành](https://github.com/dungvo/dungvo.github.io/tree/1da26bd8c9a4b96a6366edbd95a680c5981f96b3/apps/games/light-quest/eclipse) · Godot 4.4.1 · thư mục `apps/games/light-quest/eclipse/`.
- Nhánh làm tiếp là `feature/eclipse-godot-room-select-v1`. [PR #85](https://github.com/dungvo/dungvo.github.io/pull/85) đang mở, nhắm vào `feature/light-quest-eclipse-playable-slice`. Bản Web V21 đã lên Pages qua workflow riêng. Trên `main` có bản export trong `godot-play/`, ảnh đối chiếu và tài liệu.
- [Manifest công khai](https://dungvo.github.io/apps/games/light-quest/eclipse/godot-play/build-info.json) ghi `eclipse-echoes-v21` và source SHA `1da26bd8c9a4b96a6366edbd95a680c5981f96b3`. Khi tiếp quản, kiểm tra lại HEAD của nhánh và manifest vì chúng có thể đã tiến xa hơn mốc này.

## Trạng thái chơi được

| Phần | V21 đã có | Việc còn mở |
| --- | --- | --- |
| Đi cảnh | An hoặc Kha đi qua Làng Trăng, Rừng Vọng, Hầm Bóng, Tháp Gió, Vườn Treo, Đỉnh Nguyệt và Đường Chân Trời. Có cổng đi ngược, tuyến leo cao, điểm nghỉ, địa đồ 32 khu và đoạn kết đưa Tín về làng. | Mật độ manh mối và lựa chọn chưa đồng đều giữa bảy chương. |
| Bí mật | Dấu Chân Sói mở Gác Gửi Thư. Tai Dơi giúp đọc mặt sau lá thư khi quay lại. Hạt Vọng mọc thành bậc rễ ở Hầm Bóng. Chuông Triều và thư ảnh hưởng lời thoại đoàn tụ. | Mở rộng các nhiệm vụ làm thay đổi vùng cũ. Mức độ tò mò và muốn chơi lại cần quan sát qua người chơi mới. |
| Chiến đấu | Sáu ấn có sổ tay minh họa. Sổ quái trên bản đồ cho biết bốn loài thường, bảy boss, phần thưởng và năng lực. Boss có báo đòn, chuyển pha và phản ứng. | Cần thêm tư thế, nhịp ra đòn và phản ứng trúng đòn để đọc được chiêu khi tắt chữ. |
| Trang bị | Ba vũ khí hành trình có thanh năng lượng riêng. Tàn quang cho 1 điểm, Tinh hạch cho 3 điểm. Ngưỡng 2 tăng sát thương, ngưỡng 5 mở Trăng Rời, Tháo Nút hoặc Dội Tinh. | Giáp, phụ kiện và các nhánh truyền lõi còn lại. |
| Cỗ Máy và Luyện tập | Bờ Đá có tuyến ba thời đại riêng, tiệm Bà Lam, tám vũ khí và bốn thú hỗ trợ. Luyện tập bảo vệ tiến trình Đi cảnh. | Linh chưa chơi được. Tuyến thời đại và thú chưa gắn trọn vào chiến dịch chính. |
| Hình ảnh, thiết bị | Có UI kho, sổ quái, bản đồ, thanh máu dài, VFX và ảnh chụp Godot để so với tranh duyệt. | Cần đối chiếu thêm theo cảnh và đo FPS, độ trễ cảm ứng, nhiệt trên Safari iPhone 13 mini thật. |

## Ước lượng tiến độ tới 1.0

Ước lượng biên tập tại V21 là **70/100**. Trọng số phản ánh mục tiêu của Dũng, trong đó đồ họa, cảm giác đánh và độ mượt có giá trị riêng. Đây là điểm hoàn thiện theo phạm vi đã yêu cầu. Số giờ còn lại chưa được ước lượng.

| Hạng mục | Điểm đạt / trọng số | Căn cứ |
| --- | ---: | --- |
| Thế giới, di chuyển, lưu và đoạn kết | 23 / 25 | Hai nhân vật đã qua trọn hành trình và có thể quay lại. |
| Kỹ năng, quái và boss | 16 / 20 | Có kiểm thử cơ chế, còn việc cân bằng và làm rõ chuyển động. |
| Cốt truyện và động lực khám phá lại | 10 / 15 | Có nhiệm vụ xuyên vùng và hệ quả, còn thiếu kiểm chứng bằng người chơi mới. |
| Trang bị, thú, thời đại và nhân vật thứ ba | 8 / 15 | Nâng vũ khí đã có. Thú và thời đại còn ở tuyến riêng, thiếu giáp và Linh. |
| Đồ họa, animation và độ sát mockup | 7 / 15 | Có ảnh gameplay đối chiếu, còn khoảng cách về tư thế và VFX của từng vũ khí. |
| QA phát hành và hiệu năng thiết bị | 6 / 10 | Godot và Web qua CI, Pages đã chơi được. Thiếu số đo Safari trên máy thật. |

## Kiểm thử có thể lặp lại

V21 đã được chơi tự động bằng input Godot với cả An và Kha. Bài thử Gác Gửi Thư đi từ sói trong làng đến dơi trong rừng rồi quay lại đọc thư, kiểm tra lưu/mở lại, vật phẩm dư khi nạp, chiêu vũ khí và bảy năng lực boss. Bài thử hành trình đi qua bảy chương tới đoàn tụ. Web đã kiểm tra bàn phím, cảm ứng giả lập và mở Sổ quái/Kho. Trong lượt bàn giao đã đối chiếu lại manifest với SHA và xác nhận cả hai job của workflow thành công. [Kết quả CI và triển khai](https://github.com/dungvo/dungvo.github.io/actions/runs/46203665513)

Từ nhánh phát triển, chạy trong thư mục Eclipse bằng Godot 4.4.1. Dùng F5 để mở game từ menu.

```sh
cd apps/games/light-quest/eclipse
godot --headless --editor --import --quit
godot --headless --fixed-fps 60 --script res://tests/echoes_playthrough.gd
godot --headless --fixed-fps 60 --script res://tests/continuous_journey_test.gd
```

[Sổ tay để làm lại cơ chế cho game khác](SO-TAY-THIET-KE-BI-MAT.md) · [Kho mockup và ảnh chơi thật](../design/mockups/README.md) · [Lộ trình trên nhánh mã nguồn](https://github.com/dungvo/dungvo.github.io/blob/1da26bd8c9a4b96a6366edbd95a680c5981f96b3/apps/games/light-quest/eclipse/docs/LO-TRINH-MOCKUP.md)

## Ba mốc đề nghị sau bàn giao

1. **V22 · Cảm giác đánh và độ mượt.** Chọn trận sói đầu làng và Vệ Binh Chuông Tàn làm hai cảnh chuẩn. Ghi cùng một combo trước/sau với An và Kha. So với mockup ở cùng tầm camera, kiểm tra chân chạm đất, dấu báo đòn, khung va chạm và ba ngón trên Web. Đo riêng trên Safari máy thật khi có thiết bị.
2. **Đường quay lại ở một chương giữa.** Cho người chơi thấy một vật chứng lần đầu, nhận năng lực ở vùng sau rồi tự tìm đường về. Nghiệm thu khi người chơi mới giải được từ manh mối trong cảnh và việc quay lại tạo thay đổi còn nguyên sau khi tải bản lưu.
3. **Chiều sâu nhân vật và trang bị.** Hoàn thiện một món giáp có đánh đổi và hiệu ứng thấy được trong trận. Sau đó nối một nhiệm vụ Cỗ Máy với hành trình, dùng nhiệm vụ đó để giới thiệu Linh. Mỗi bước cần giữ tương thích bản lưu V21.

## Đoạn dán vào phiên mới

> Tiếp tục Light Quest Eclipse từ tài liệu BAN-GIAO-V21.md trên main của dungvo/dungvo.github.io. Đối chiếu HEAD, PR #85 và manifest Pages trước khi sửa. Làm trong apps/games/light-quest/eclipse/ trên feature/eclipse-godot-room-select-v1, giữ Godot 4.4.1 và tài sản hiện tại. Ưu tiên V22 về cảm giác đánh và độ mượt ở Làng Trăng. Chụp gameplay trước/sau, kiểm thử An và Kha, rồi chỉ triển khai bản Web của Eclipse và xác minh link công khai. Báo riêng các phép đo máy thật còn thiếu.
