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
