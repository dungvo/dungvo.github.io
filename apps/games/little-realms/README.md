# Little Realms • Thành phố trong giọt sương

**[Vào chơi · Tiếng gọi sau mưa](https://dungvo.github.io/apps/games/little-realms/releases/s01-r1/)** — Bản nghiệm thu S01. Đi từ phòng ông đến cây cầu và tiếp tục hành trình P00–P11 trong một lần mở game. Dùng phím E hoặc nút vàng để tương tác. Các liên kết bên dưới phục vụ chơi lại bản cũ.

[P10 · Bến Trôi](https://dungvo.github.io/apps/games/little-realms/story/?p=10) · [P11 · Bí mật sau cổng rừng](https://dungvo.github.io/apps/games/little-realms/story/?p=11) · [Tiếp tục](https://dungvo.github.io/apps/games/little-realms/story/)

Ở **Nhà tôi → 16 Ao hoa súng**, chọn Bến Trôi để theo Miên qua hai thế giới. Từ bến chọn Tiếp hoặc ghé **10 Hiên trước** để tìm thư của ông. [Thử riêng P10](https://dungvo.github.io/apps/games/little-realms/releases/p10-r1/) và [thử riêng P11](https://dungvo.github.io/apps/games/little-realms/releases/p11-r1/) dùng hai ô độc lập.

[Bắt đầu P09 ở cây vú sữa](https://dungvo.github.io/apps/games/little-realms/story/?p=9) · [Tiếp tục hành trình](https://dungvo.github.io/apps/games/little-realms/story/) · [Thử riêng P09](https://dungvo.github.io/apps/games/little-realms/releases/p09-r1/) · [Cách chơi Godot](godot/README.md)

Từ sân nhà, mở **Nhà tôi → 21 Cổ thụ → Soi lá héo**. Tìm cành khô, lần theo vệt nhựa với Nhiên rồi lái tàu vào mạch cây. Bản chơi thử riêng có ô lưu riêng trên cùng trình duyệt.

## Bản nhẹ

Mở index.html. Chạm mục tiêu hoặc bấm Q để đi. Nhận lăng kính, lớn lên và thu nhỏ ở đài phun sen. Tại hồ, mở bản đồ (M) để chọn đảo. Dùng cần ảo hoặc WASD, kéo để xoay, phím cách để nhảy.

Agent đọc [AGENTS](AGENTS.md) và [bàn giao](HANDOFF.md). Chạy node specs/session.cjs và node tests/explore.cjs tại đây. Quy trình dùng mẫu [GitHub Spec Kit](https://github.com/github/spec-kit/tree/571736d35db0f0611f2faf90bc0703f2eb632670/templates) giữ nguyên từ bản ghim trong repo, giấy phép [.specify/LICENSE](.specify/LICENSE), kèm công cụ Node cục bộ. Không yêu cầu Specify CLI.

## Đại đồng cỏ
Mở bản đồ từ khu vườn hoặc hồ sen, chọn Đến đại đồng cỏ. Chạm mục tiêu để chọn điểm đi bộ. Tìm đủ 10 điểm để mở bay tại đây. Khi có lăng kính, chọn Lớn lên rồi Thu nhỏ ở cùng vị trí để trở lại đồng cỏ. Chọn Rời đồng cỏ trong bản đồ để tiếp tục tuyến truyện.

Ở kích thước nhỏ, 4 phút chơi tương ứng một ngày trong cỏ và 5 giây trên sân. Khi lớn lên, một giây chơi bằng một giây trên sân nên ngày tí hon vẫn tiếp diễn. Đồng hồ dừng trong menu và khi ẩn trang. N đổi chế độ sáng tự động, đêm, ngày. Chạy thêm node tests/meadow.cjs.

## 003 • Theo chân trời
Đến Đại đồng cỏ từ bản đồ vườn hoặc hồ. Chạm Đại đồng cỏ → Hành trình · Đi xa (hoặc phím T), chọn hướng. Nhân vật tự đi qua từng trạm. Kéo cần để ngắt. Chọn Hành trình trong bản đồ để cắm trại, quay về một trong ba trại gần nhất hoặc về Đồi ngắm cảnh. Nút đổi tầm nhìn (V) chuyển qua góc gần, rộng và toàn cảnh. Các lớp núi xa là phông nền, trạm và vùng đất bên dưới được tạo theo tọa độ. Địa hình không có tường biên đặt sẵn trong vùng này. Các khu truyện khác giữ giới hạn cũ.

Chạy node tests/horizon.cjs cùng hai kiểm thử trước. Tham khảo thiết kế tại specs/003-horizon/plan.md.

## 004 • Godot là hướng chính cho 3D mobile
Mở [dự án](godot/README.md). Trên web chọn biểu tượng máy ảnh để chọn khoảng cách và độ cao. Chạy node tests/camera.cjs cùng ba kiểm thử cũ. Godot có bài kiểm tra riêng.

Để dựng lại MeshLibrary từ hình học dùng chung khi thay đổi mô hình, từ godot/ chạy node bake.cjs rồi godot --headless --script bake.gd, xóa source.bin sau khi kiểm tra. Hai công cụ này chỉ cần khi cập nhật tài nguyên. Runtime sử dụng scout.res trực tiếp.