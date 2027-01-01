# Little Realms · Polish R4 · 01/01/2027

[Chơi R4 ở sân](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r4/?home=1) · [Tiếp tục ô thử](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r4/?demo=1) · [R3](../releases/polish-v1-r3/) · [Story](../story/)

Nhánh `little-realms/polish-r4`, nền `c2ddb5930c8fb3098b1efbc1cc260d2ffee87bd7`. R4 hiện cạnh tên cỡ trong vườn. Trang riêng đọc ô R4 trước, kế đến R3, R2, R1. Chỉ ghi `lr.trial.polish.v1.r4`. Giữ P00–P11, hoãn P12. Chưa nghiệm thu trên Safari iPhone thật.

[PR #214](https://github.com/dungvo/dungvo.github.io/pull/214) · gameplay `280e7ac1d5c93bb7b0445a013797abcf57c5ff72` · main `5d23958e816c151a3bc737405ec304b8a4aaefb8` · [Pages thành công](https://github.com/dungvo/dungvo.github.io/actions/runs/53063787373).

## Chơi thử

1. Thu nhỏ ở Sân trước, hạ máy ngang tầm mắt và nhìn về mái nhà. Đi thẳng vào giữa hiên, dừng ở mép bậc rồi quay ngang. Tải lại trên ván. Thử cả đi xuống và ngước lên.
2. Chọn Rễ cổ thụ trên bản đồ, tiến sát gốc rồi xoay máy. Đi men theo rễ và chọn một điểm bên kia thân cây. Thử thêm ở Tán lá cao và Vườn vú sữa.
3. Mở Ba lô, chạm Kim móc và Cánh hoa. Đọc thẻ kho và trang bị. Ở Kho chỉ, gửi hoa để có ô trống rồi lấy lại. Khi đã lấy chỉ, kiểm tra trạng thái đầy và nút tháo cầu ở cuống lá.

## Chẩn đoán và thay đổi

- R3 trước sửa vẫn thấy nhà từ sân trong Chrome. Ảnh mất nhà có những chi tiết giống R2, nhưng thiếu URL và số bản để kết luận. R4 giữ tầm ngoài trời 2.550 đơn vị và gắn dấu phiên bản. Trước đây, sàn hiên nhô lên trong khi chân dùng cao độ 0. Khi tải lại, vị trí đứng ngoài vườn nhỏ còn bị ghi đè bởi phần bù cục bộ.
- Bốn bậc dùng cùng mặt bằng cho ván, độ cao nhân vật, máy quay và bản lưu. Mỗi bậc cao 3 mm, sâu 27 mm trong thế giới, tương ứng 30 cm và 2,7 m theo góc nhìn 1/100. Đỉnh hiên ở 0,432 đơn vị Godot. Hai giày thăm bốn góc riêng ở mép bậc. Loại cỏ và sỏi trên mặt gỗ. Bồn đất quanh cây có dốc và mặt đỡ tính theo cùng đa giác 32 cạnh. Vân gỗ, đất và vỏ cây giảm chi tiết theo kích thước điểm ảnh.
- Hai cây bên lạch trước kia chỉ có mô hình. Đã thêm thân và chín rễ mỗi cây vào kiểm tra điểm, đoạn di chuyển, đường vòng và phục hồi vị trí. Ở cỡ người vùng tránh rộng hơn. Rễ dùng hình bao đơn giản nên có thể dừng cách vỏ một khoảng nhỏ. Phần gỗ nằm giữa máy và người được làm mờ theo điểm ảnh. Cây quanh nhà dùng độ rộng theo loài. Lưới tìm đường chừa thêm 2 mm để tránh chọn nút sát mép vật cản.
- Túi hiển thị hai ô theo nhiệm vụ, kho hiên, đai, ngọc và kỷ vật. Chạm từng hình để xem trạng thái, công dụng. Giữ sức chứa, điều kiện kho, điểm tháo cầu và dữ liệu lưu hiện có.

## Đánh giá Terrain3D

[Godot Store](https://store.godotengine.org/asset/tokisangames/terrain3d/) và [mã nguồn](https://github.com/TokisanGames/Terrain3D) cho thấy Terrain3D phù hợp cho bề mặt tự nhiên, pha lớp vật liệu, cây cỏ nhiều mức chi tiết. [Tài liệu nền tảng](https://terrain3d.readthedocs.io/en/1.1/docs/platforms.html) vẫn xếp xuất WebGL vào giai đoạn thử nghiệm. Đây là GDExtension C++ cần quy trình đóng gói riêng cho Web. Bản dùng chung hiện tải gói journey.bin bằng Godot Web 4.4.1. R4 giữ bộ chạy đó. Nếu thử Terrain3D, dựng một mảnh vườn ngoại tuyến rồi đối chiếu độ cao, tải GPU và bộ nhớ trên Safari trước. Bậc gỗ, thân cây và rễ vẫn cần hình va chạm riêng.

## Ảnh so sánh

- [R2 trên, R4 dưới](polish-r4-courtyard.jpg) trên Pages. Chương 4, cùng ô thử R2 ở (−252, 0, 208,8), pitch −0,03 rad, góc xa. R2 mất nhà và cột phía sau. R4 hiện nhà, cột, cửa. Di chuyển ghi vị trí mới vào R4, giữ nguyên ô R2.
- [Sân và hiên](polish-r4-porch.jpg) ở 812×375. R3 cục bộ bên trái, R4 công khai bên phải. Cỡ người, 1/100, sát bậc, góc ngang.
- [Chuỗi lên hiên R4](polish-r4-climb.jpg) theo thứ tự từ trái sang phải, trên xuống dưới. Cắt vùng giữa khung hình, khoảng thời gian chụp thay đổi.
- [Hai cây và bồn đất](polish-r4-roots.jpg) ở 1280×720. R3 cục bộ bên trái, R4 công khai bên phải. Cùng lệnh đi vào thân, cùng bản lưu nằm trong thân, cùng điểm đứng ở vườn vú sữa.
- [Ba lô](polish-r4-pack.jpg) ở 812×375. Góc trên trái là R3. Ba ảnh R4 lần lượt là kim móc, cánh hoa và ô vừa được giải phóng ở kho.

## Bằng chứng

Godot 4.8 đạt 12/12 nhóm, gồm P00–P11 liền mạch, 970 đường vườn và 3.066 đường quanh nhà. Bổ sung lên xuống từng bậc, mép giày, lưu, cả hai cây, bay, đường vòng, phục hồi vị trí và các trạng thái túi. Dựng bằng `python3 play/build.py --polish-r4`. Chạy `tests/polish-r4.cjs` với Playwright qua GAME_URL, SHOT_DIR và CHROME=chrome. Thử bằng bản lưu mô phỏng trong ngữ cảnh trình duyệt mới. Số đo requestAnimationFrame phản ánh nhịp trình duyệt ở cảnh đứng yên, không đại diện FPS của iPhone.

Chrome cục bộ đạt 1280×720 và 812×375 mô phỏng cảm ứng. Sau 620 ms đi từ sân lên hiên, R3 ở y = 0 và R4 ở y = 0,432. Sau 1.840 ms tiến từ z = 43 về gốc cây tại z = 31, R3 ở z ≈ 30,3 trong thân và R4 dừng ở z ≈ 36,74. Đã thử gửi và lấy lại cánh hoa ở cả hai kích thước.

Trang và gói công khai khớp từng byte với bản dựng. SHA-256 của journey.bin là `4086725bae0579cfcc039de41af0823a930c80424703a6ce2504c6d805e2720d`. Chrome trên Pages đạt cả hai kích thước, bao gồm đọc ô R3, chọn cánh hoa, gửi và lấy lại, tải lại trên hiên, đi vào thân, quay máy, lưu kẹt và bồn cây. Không ghi vào ô Story. Mỗi cảnh lấy 90 khoảng giữa hai lần trình duyệt cập nhật.

| Chrome Pages | Cao độ hiên | Điểm dừng z | Sân, trung vị / p95 | Quay lưng vào gốc, trung vị / p95 |
| --- | ---: | ---: | ---: | ---: |
| 1280×720 | 0,432 | 36,7437 | 16,7 / 16,8 ms | 16,7 / 16,7 ms |
| 812×375 cảm ứng giả lập | 0,432 | 36,7408 | 16,7 / 16,8 ms | 16,7 / 16,7 ms |

Cần người chơi thử trực tiếp trên Safari iPhone, đặc biệt bước sát mép, xoay ở gốc và thao tác túi. Chưa đo tốc độ dựng toàn hành trình trên thiết bị thật.
