# Little Realms · Polish R5 · 01/01/2027

[Chơi từ Sân trước](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r5/?home=1) · [Tiếp tục](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r5/?demo=1) · [R4](../releases/polish-v1-r4/) · [Story](../story/)

Nhánh `little-realms/polish-r5` từ `cfcce3419bcf1cda7374eb9cb777c61f8aa2a0a1`. Giữ P00–P11, hoãn P12. Dấu R5 cạnh tên cỡ ở vườn. Đọc lần lượt ô thử R5 đến R1, chỉ ghi `lr.trial.polish.v1.r5`.

[PR #215](https://github.com/dungvo/dungvo.github.io/pull/215) · Gameplay `adefe09b1dcc72b5c5873710189057d09ad75a8d` · Main `02c60cdd86628d42fd7a1a4a782419733202b5f5` · [GitHub Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/53065697878)

## Chơi thử

1. Tới Hiên trước, thu nhỏ, chạy ngang bằng Shift + D hoặc chạm Chạy rồi kéo cần sang phải. Thả Shift để chuyển sang đi bộ, thả cần để đứng yên. Nút tốc độ hiện thao tác sẽ chuyển sang.
2. Tiến thẳng vào chậu xanh cạnh cửa, giữ nút đến khi nhân vật dừng. Xoay ngang xem giày và thử lớn lên ngay sát chậu. Lùi ra rồi đi chéo men theo thành chậu. Thử tương tự ở cột bên phải và chậu trong sảnh.
3. Từ cổng quay lại nhà bằng bản đồ. Thử đi từ bến đến Thanh Diệp ở hai cỡ. Nạp lại ô cũ ở vị trí vướng chậu hoặc nhà nhỏ.

## Chẩn đoán và sửa

- R4 giữ mỗi chân trên đất nửa chu kỳ nên chạy vẫn có chân trụ liên tục. R5 có pha đạp, nhấc cả hai chân, thu gót, nâng gối và đáp. Đánh khuỷu đối bên, nghiêng thân quanh hông, giữ ba lô theo thân. Nhịp chân dùng quãng đường đi được sau va chạm. Không thay tốc độ di chuyển. Có thể còn trượt chân khi tí hon di chuyển nhanh.
- R4 chỉ kiểm tra nhiều đồ vật tại điểm đến và bỏ kiểm tra nhà trong phần sân giao với vườn nhỏ. R5 quét cả đoạn qua các ô lân cận. Khi chạm, tìm điểm dừng sát biên từng trục để có thể đi men theo. Dùng hình tròn hoặc chữ nhật theo mô hình và cỡ người, kiểm tra cả đổi cỡ và tải lại.
- Thêm chậu, cột, khung cửa, bụi cây viền, cổng, đá thác, nhà nhỏ Thanh Diệp và nhà trong cống. Điều chỉnh giới hạn xe, ghế, chòi và thân cây. Chân chậu và cột có kích thước riêng ở tầm thấp. Dịch một chậu bonsai 26 cm và bố trí lại tám nhà nhỏ quanh cùng mốc Thanh Diệp để chừa lối. Không mở thêm đất hay dịch mốc nhiệm vụ.
- Hình va chạm là hình bao theo mặt bằng, chưa mô phỏng từng chi tiết lồi hoặc khoảng trống dưới đồ nội thất. Cỏ mềm, hoa trang trí và vật phẩm cần nhặt vẫn cho đi qua.

## Đối chiếu hình ảnh

- [Chuỗi chạy 1280×720](polish-r5-run1280.jpg) và [chuỗi chạy 812×375](polish-r5-run812.jpg). Hai hàng đầu là R4, hai hàng dưới là R5. Cùng vị trí xuất phát trên hiên, cùng góc ngang. Thời điểm chụp các khung có thể khác nhau. Bản cảm ứng giả lập chạm Chạy và kéo cần, bản máy tính giữ Shift + D.
- [Va chạm R4 trái và R5 phải](polish-r5-contact.jpg). Từ trên xuống là chạy ngang chậu hiên, chạy thẳng vào chậu, cột phải, chậu trong sảnh và cỡ người ở hiên. Các điểm xuất phát và thời gian giữ phím giống nhau ở 812×375. Khi giữ chạy ngang, trên R4 nhân vật đã xuyên sang phía bên kia chậu.

## Kiểm thử

Godot 4.8 đạt 12/12 nhóm, gồm P00–P11 liên tục, 970 đường vườn và 3.066 đường quanh nhà. Kiểm tra thêm bước chéo dài qua chậu, vách, chân cột, bàn, dừng dù giữ chạy, từ chối lớn khi vướng, tìm lối trở ra và khôi phục ô kẹt. Trong 50 mẫu chạy ổn định cách nhau 16 ms, 13 mẫu có cả hai đế giày cao hơn 0,015 đơn vị cục bộ so với mặt đất. Giai đoạn đi bộ giữ chân trụ.

Dựng bằng `python3 play/build.py --polish-r5`. Dùng Playwright chạy `node tests/polish-r5.cjs` với GAME_URL, SHOT_DIR, CHROME=chrome. Mỗi lượt dùng ô thử riêng tạo từ bản lưu mẫu, không dùng dữ liệu người chơi. Thử Chrome ở 1280×720 và 812×375 mô phỏng cảm ứng. Chưa thử Safari iPhone thật.

Pages đã phát hành. Trang và gói công khai khớp từng byte với bản dựng R5. SHA-256 của journey.bin là `d6d8b162a1575d6be99618ea61f0c907994615c41ae27f50dd5712db52f12cb9`. Trên Chrome Pages, cả hai lượt đạt, đọc ô R4 mô phỏng và giữ nguyên ô cũ. Nhịp trình duyệt ở sân và khi đứng trước chậu là 16,7 ms trung vị, p95 16,8 ms trên 90 khoảng mỗi cảnh. Số đo này không đại diện tốc độ dựng hình trên điện thoại.

| Tọa độ z cuối theo đơn vị Godot | R4 Pages 812×375 | R5 Pages 812×375 | R5 Pages 1280×720 |
| --- | ---: | ---: | ---: |
| Tí hon chạy ngang vào chậu hiên | −209,974 | −185,396 | −185,395 |
| Tí hon tiến thẳng vào chậu hiên | −197,980 | −185,396 | −185,396 |
| Cột phải | −168,157 | −160,394 | −160,394 |
| Chậu trong sảnh | −421,062 | −410,783 | −410,783 |
| Cỡ người trước chậu hiên | −202,977 | −174,739 | −174,743 |

Chạy lại trên gói cục bộ ở 812×375 cũng đạt phần bậc hiên, lưu và nạp, gốc cây, gửi và lấy lại hoa. Phiên sau kiểm tra chạm sát góc, lướt cạnh đồ và chuyển hướng ở cỡ tí hon trên Safari iPhone thật.
