# Little Realms · Polish R5 · 01/01/2027

[Chơi từ Sân trước](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r5/?home=1) · [Tiếp tục](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r5/?demo=1) · [R4](../releases/polish-v1-r4/) · [Story](../story/)

Nhánh `little-realms/polish-r5` từ `cfcce3419bcf1cda7374eb9cb777c61f8aa2a0a1`. Giữ P00–P11, hoãn P12. Dấu R5 cạnh tên cỡ ở vườn. Đọc lần lượt ô thử R5 đến R1, chỉ ghi `lr.trial.polish.v1.r5`.

## Chơi thử

1. Tới Hiên trước, thu nhỏ, chạy ngang bằng Shift + D hoặc chạm Chạy rồi kéo cần sang phải. Thả Shift để chuyển sang đi bộ, thả cần để đứng yên. Nút tốc độ hiện thao tác sẽ chuyển sang.
2. Tiến thẳng vào chậu xanh cạnh cửa, giữ nút đến khi nhân vật dừng. Xoay ngang xem giày và thử lớn lên ngay sát chậu. Lùi ra rồi đi chéo men theo thành chậu. Thử tương tự ở cột bên phải và chậu trong sảnh.
3. Từ cổng quay lại nhà bằng bản đồ. Thử đi từ bến đến Thanh Diệp ở hai cỡ. Nạp lại ô cũ ở vị trí vướng chậu hoặc nhà nhỏ.

## Chẩn đoán và sửa

- R4 giữ mỗi chân trên đất nửa chu kỳ nên chạy vẫn có chân trụ liên tục. R5 có pha đạp, nhấc cả hai chân, thu gót, nâng gối và đáp. Đánh khuỷu đối bên, nghiêng thân quanh hông, giữ ba lô theo thân. Nhịp chân dùng quãng đường đi được sau va chạm. Không thay tốc độ di chuyển. Có thể còn trượt chân khi tí hon di chuyển nhanh.
- R4 chỉ kiểm tra nhiều đồ vật tại điểm đến và bỏ kiểm tra nhà trong phần sân giao với vườn nhỏ. R5 quét cả đoạn qua các ô lân cận. Khi chạm, tìm điểm dừng sát biên từng trục để có thể đi men theo. Dùng hình tròn hoặc chữ nhật theo mô hình và cỡ người, kiểm tra cả đổi cỡ và tải lại.
- Thêm chậu, cột, khung cửa, bụi cây viền, cổng, đá thác, nhà nhỏ Thanh Diệp và nhà trong cống. Điều chỉnh giới hạn xe, ghế, chòi và thân cây. Chân chậu và cột có kích thước riêng ở tầm thấp. Dịch một chậu bonsai 26 cm và bố trí lại tám nhà nhỏ quanh cùng mốc Thanh Diệp để chừa lối. Không mở thêm đất hay dịch mốc nhiệm vụ.
- Hình va chạm là hình bao theo mặt bằng, chưa mô phỏng từng chi tiết lồi hoặc khoảng trống dưới đồ nội thất. Cỏ mềm, hoa trang trí và vật phẩm cần nhặt vẫn cho đi qua.

## Kiểm thử

Godot 4.8 đạt 12/12 nhóm, gồm P00–P11 liên tục, 970 đường vườn và 3.066 đường quanh nhà. Kiểm tra thêm bước chéo dài qua chậu, vách, chân cột, bàn, dừng dù giữ chạy, từ chối lớn khi vướng, tìm lối trở ra và khôi phục ô kẹt. Trong 50 mẫu chạy ổn định cách nhau 16 ms, 13 mẫu có cả hai đế giày cao hơn 0,015 đơn vị cục bộ so với mặt đất. Giai đoạn đi bộ giữ chân trụ.

Dựng bằng `python3 play/build.py --polish-r5`. Dùng Playwright chạy `node tests/polish-r5.cjs` với GAME_URL, SHOT_DIR, CHROME=chrome. Mỗi lượt dùng ô thử riêng tạo từ bản lưu mẫu, không dùng dữ liệu người chơi. Thử Chrome ở 1280×720 và 812×375 mô phỏng cảm ứng. Chưa thử Safari iPhone thật.
