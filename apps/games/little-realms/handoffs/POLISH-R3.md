# Little Realms · Polish R3 · 31/12/2026

[Chơi từ sân trước](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r3/?home=1) · [Tiếp tục](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r3/?demo=1) · [Thanh Diệp](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r3/?p=5) · [R2](../releases/polish-v1-r2/) · [Story ổn định](../story/)

Nhánh `little-realms/polish-r3` · [PR #213](https://github.com/dungvo/dungvo.github.io/pull/213) · gameplay `84ab8da3001ba51c7322b8aa735a63a432086c7d` · main `e91913172a2d9a30efa1ca76abb3cb9f8430f580` · [Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52942622839).

## Thử trong ba bước

1. Tại Sân trước, nhìn về cửa chính, bấm Thu nhỏ. Kéo lên khoảng một phần ba chiều cao màn hình để thấy toàn bộ giàn, cột và nhà. Mốc đầu vẫn ở giữa hai viên gạch.
2. Chọn Chạy, kéo cần ngang rồi nhả. Hoặc giữ Shift + D, thả Shift rồi thả D. Quan sát khóa túi, vai, chân trụ và bóng. Ngước lên, lớn lại và tải lại để kiểm tra hướng nhìn.
3. Đi về phía cây, quan sát cỏ tách khỏi đường ngắm. Thử chuyển đêm và tiếp tục bản đã lưu. Nếu gặp lỗi chặn, quay về R2 hoặc Story. Không chép ngược ô thử.

## Nguyên nhân và thay đổi

- Cột hiên cũ nằm ở z = −4,6 m. Từ z = 5,8 m, chênh lệch dọc là 374,4 đơn vị. Mặt cắt xa của R2 chỉ còn 355 ở Tiny, trong khi mép giàn z = −3,5 m vẫn ở trong tầm. Va chạm cột còn nguyên. R3 giữ tầm xa ngoài trời 2.550 đơn vị, đổi mặt cắt gần theo cỡ, giảm sương, thêm giằng nối cột thật vào xà và kiểm tra camera dưới mái. Cống giữ tầm riêng. Bỏ ngưỡng ẩn cụm tán nhỏ, giữ đổi lưới cầu xa và giới hạn các lớp chi tiết gần.
- R2 sao chép biến đổi gốc sang túi, còn thân quay và được bù độ cao riêng. R3 gắn túi trực tiếp vào thân, thêm quai, khóa, túi hông, tóc, má và viền mũ. Chuyển trọng tâm quanh hông, chân trụ theo mặt đỡ, giải góc đùi và gối từ vị trí cổ chân. Chỉ thay dáng đi/chạy có điều khiển tại vườn và Thanh Diệp. Không thay vận tốc hoặc cơ chế di chuyển. Chân có thể trượt ngang ở vận tốc di chuyển nhanh, nhất là khi tí hon.
- Vật liệu gạch, đất, mảng rêu và hạt nhỏ giảm chi tiết theo kích thước điểm ảnh. Khe gạch lấy từ cùng lưới với mặt sân. Cỏ cong, hoa, sỏi và mầm cây tái sử dụng bốn MultiMesh tối đa 625 vị trí mỗi lớp. Hạ cỏ gần đường ngắm. Bóng chân mềm, khoảng đổ bóng đổi theo cỡ. Không mở khu hoặc thay P12.
- Ô `lr.trial.polish.v1.r3` đọc lần lượt R3, R2, R1. Chỉ ghi R3. Story và các gói cũ giữ nguyên. Dùng liên kết Tiếp tục để mở lại đúng điểm, liên kết Sân trước chủ động đặt lại vị trí xuất phát.

## Kiểm chứng

Pages thành công. Trang HTML và gói tải từ URL thật khớp từng byte với bản thử cục bộ. Chrome 159.0.8154.113 đạt cả hai lượt trên Pages, không ghi nhận lỗi script hoặc biên dịch shader. Đã thử kéo góc nhìn, phím, cần cảm ứng, chuyển đi/chạy, đổi cỡ, tải lại đúng vị trí, đọc ô R2 mà không sửa ô đó, đổi đêm và mở P05. P00–P11 được chạy liền trong Godot, chưa chơi hết 12 chương trên Chrome.

### Ảnh đối chiếu

R2 chạy cục bộ từ main trước PR, R3 chạy trên Pages. Cột trái R2, cột phải R3. Lần lượt là cỡ người, Tiny, Tiny nhìn ngang tại sân trước và bãi cỏ ở (−120, 0, 55).

[Desktop](polish-r3-1280.jpg) · [Cảm ứng giả lập](polish-r3-812.jpg) · [10 khung chạy mỗi bản, hai hàng trên R2, hai hàng dưới R3](polish-r3-stride.jpg) · [Zoom, trời, lớn lại, tải lại, đêm, Thanh Diệp](polish-r3-journey.jpg)

### Đo trên Chrome

Khoảng trung bình giữa các khung trình duyệt có lệnh xóa bộ đệm WebGL, mẫu 3 giây khi đứng yên ở mỗi góc. Không suy ra tốc độ chạy trên phần cứng điện thoại. Một số khung chậm có thể nằm ngoài phân vị 95.

| Khung nhìn | R2 sân / Tiny / cỏ (ms) | R3 sân / Tiny / cỏ (ms) | R3 p95 (ms) |
|---|---|---|---|
| 1280×720 | 16,67 / 16,67 / 16,67 | 16,67 / 16,67 / 16,67 | 16,8 / 16,8 / 16,8 |
| 812×375 cảm ứng giả lập | 16,67 / 16,67 / 16,67 | 16,67 / 16,67 / 18,63 | 16,7 / 16,7 / 16,8 |

Lượt công khai bãi cỏ 812×375 ghi 161 khoảng khung, thấp hơn 180 của R2 và R3 cục bộ. Cần theo dõi lại trên máy thật. Không kết luận nguyên nhân từ một mẫu.

### Kiểm thử và cách dựng

Godot 4.8.stable.official.6b1d9928d đạt 12/12 nhóm trong tests/garden.json, 3.066 tuyến không lỗi, chơi liền P00–P11 đủ 12 huy hiệu, ba cỡ P09, bản lưu và zoom hai chiều. 240 mẫu tư thế có sai số đáy giày dưới 0,002 đơn vị mô hình. Độ tách dọc lớn nhất giữa hai cổ chân là 0,605. Trong 50 mẫu chạy ổn định, hai chân trụ lần lượt 27 và 23 mẫu.

Web 4.4.1 dùng gói SHA-256 `ed4c88e9a46345e551bc17ed65dec5bd5a2385e3d5533c6f3d6cfa9ba892ca25`. Dựng riêng bằng `python3 play/build.py --polish-r3`. Chạy với Playwright và Chrome trong hồ sơ mới, lần lượt R2 rồi R3 để tạo mẫu lưu cũ.

```sh
base=https://dungvo.github.io/apps/games/little-realms/releases
CHROME=chrome SHOT_DIR=/tmp/lr-base GAME_URL=$base/polish-v1-r2/ node tests/polish-r3.cjs
CHROME=chrome SHOT_DIR=/tmp/lr-live R2_DIR=/tmp/lr-base GAME_URL=$base/polish-v1-r3/ node tests/polish-r3.cjs
```

Chưa thử iPhone thật. Phiên sau kiểm tra Safari khi chạy kết hợp vuốt camera, chuyển nền, tải lại và theo dõi nhiệt sau một lượt chơi dài. Chờ chủ game đánh giá trước khi thay Story hoặc mở lại P12.
