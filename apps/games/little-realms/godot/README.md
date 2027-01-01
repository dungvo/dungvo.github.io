# Little Realms • Đại đồng cỏ
Bản chơi thử 3D gốc. Mở Godot 4.8 bản tiêu chuẩn, chọn Import, chọn project.godot rồi nhấn F5. Cảnh chính tạo thế giới lúc chạy nên trình soạn thảo có thể chỉ hiện nút gốc trước khi bấm Play. Không cần trình duyệt, Node hoặc tiện ích bổ sung để chơi.

## 006 • Ba mảnh nắng
Ấn G hoặc chọn Lớn lên khi đang ở đồng cỏ. Đi bộ trong sân hoặc dùng các phím 1, 2, 3 để tự đi tới vòng sáng. Bấm G lần nữa khi hiện Thu nhỏ. Nhân vật sẽ tự đi đoạn cuối. Kéo cần để tự điều khiển. Dùng R hoặc Về vị trí cũ ở sân để quay lại đúng nơi vừa rời đồng cỏ.

| Cổng trong sân | Nơi nhận mảnh | Thời điểm |
| --- | --- | --- |
| Chậu đất | Tổ Kiến Đỏ | Từ 06 giờ đến trước 18 giờ |
| Vườn cúc | Đồi Hoa Dại | Bất kỳ |
| Hồ sao | Bãi Đom Đóm | Từ 18 giờ đến trước 06 giờ |

Nếu đến sai giờ, đứng ở điểm đến, mở Bản đồ và nghỉ đến sáng hoặc tối. Lớn lên để chọn cổng kế tiếp. Đủ ba mảnh sẽ mở nút Bay. Nhấn B để cất cánh hoặc hạ xuống. Cánh giữ độ cao tự động trên địa hình và tốc độ bay gấp đôi chạy bộ. Sân nhà là một khu vực có ranh giới. Mỗi giây chơi ở sân tương ứng một giây đồng hồ sân. Đồng cỏ vẫn sinh địa hình khi đi xa ngoài bản đồ.

## 005 • Mười điểm khám phá
Chọn Bản đồ hoặc nhấn M. Chạm số trên bản đồ hay chọn tên bên phải rồi bấm Đi bộ. Các chấm sáng chỉ lối, tự đi có thể ngắt bằng cần trái hoặc nút Dừng. Đến trong vòng tròn để mở Đi nhanh và lưu dấu. Nút Về đồi đưa bạn về điểm bắt đầu, giữ nguyên trại và tiến độ.

Thử Tổ Kiến Đỏ lúc 7 giờ và Bãi Đom Đóm lúc 20 giờ. Bản đồ cho phép nghỉ đến sáng hoặc tối. Dấu chấm đỏ chỉ vị trí nhân vật hoặc hướng nếu đã đi ngoài bản đồ. Các đường trên bản đồ là sơ đồ, đường tự đi được tính riêng để tránh chướng ngại chính.

## Điều khiển
- Chọn Gần, Vừa, Xa, Toàn cảnh hoặc bấm V. Nút Nâng cao hoặc C thay đổi độ cao. Vuốt bên phải hoặc kéo chuột để xoay.
- Dùng cần trái, WASD hoặc phím mũi tên. Nhấn Nhảy hoặc phím cách. Tự đi hoặc T đưa nhân vật dọc đường qua các trạm. Di chuyển bằng tay để dừng.
- Cắm trại đặt một mốc mới. Về trại đưa nhân vật về mốc đó. Lưu tự động trong user://meadow.cfg. Trò chơi có khóa lưu riêng với bản web.
- 240 giây chơi = một ngày tí hon = 5 giây ngoài sân.

## Phạm vi
Phiên bản này có bản đồ và mười địa điểm đồng cỏ, kiểm tra dáng đi, góc máy, địa hình, trạm, côn trùng và ánh sáng. Một số vật trang trí có thể đi xuyên qua. Khu phố, hồ sen, thành phố trong giọt sương và tuyến nhiệm vụ đầy đủ hiện có ở bản web. Đây là dự án nguồn, chưa phải ứng dụng cài trên điện thoại.

## Phát triển
Meadow.tscn dùng meadow.gd cho vòng chơi, HUD và lưu. terrain.gd tạo địa hình theo tọa độ và gom cây cỏ bằng MultiMesh. explorer.gd điều khiển các khớp. scout.res là MeshLibrary đã dựng sẵn. Bộ dựng Mobile, MSAA 2×. Kiểm tra từ thư mục dự án bằng lệnh sau.

    godot --headless --path . -- --test
    godot --headless --path . --script atlas_test.gd
    godot --headless --path . --script routes_test.gd
    godot --headless --path . --script lens_test.gd

Bản lưu kiểm thử tách riêng và tự xóa. Kiểm tra hiển thị thật trên iPhone và Android trước khi phát hành. Tài liệu [Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html), [iOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html) và [giấy phép Godot](https://godotengine.org/license/). Khi phân phối kèm engine cần giữ thông báo bản quyền, giấy phép và thông tin thư viện liên quan.

## 009 • P00 • Ba dấu chân sau mưa

Từ thư mục Little Realms, chạy `godot --path godot Dew.tscn` để vào hiên hoặc thêm `--headless` trước --path và `-- --test` ở cuối để kiểm tra nhiệm vụ. Cảnh mặc định Meadow.tscn vẫn mở bản trước. P00 dùng ô riêng user://lr-p00-r1.cfg và bản đồng bộ lr.p00.r1 trên Web.

- Đi bằng cần trái hay WASD, kéo nửa phải để xoay, V đổi tầm, Space tự đi một chặng. Esc mở trợ giúp và về mốc. Enter ở màn kết thúc để chơi lại.
- Dựng Web với `python3 play/build.py --p00` từ nguồn 4.8. Mở releases/p00-r1/ qua HTTP từ gốc repo để lấy JS và WASM Godot 4.4.1 dùng chung ở astral-oath-saga/releases/lab-03/. Giữ tương thích cả hai phiên bản. Đóng gói riêng để không ghi vào play/lens006.bin.
- Kiểm tra Chrome với Playwright 1.55.1 và Chrome đã cài. Chạy `GAME_URL=https://dungvo.github.io/apps/games/little-realms/releases/p00-r1/ node tests/public.cjs > review.log`. Nếu bỏ GAME_URL cần phục vụ gốc repo trên localhost:8080. Các dòng SHOT chứa ảnh JPEG chia đoạn theo từng mốc. Chạy trong ngữ cảnh trống, không thay bản lưu người dùng.

## 010 • P01 • Người đưa thư mắc kẹt

Từ thư mục Little Realms, chạy `godot --path godot Mail.tscn`. Cảnh này kế thừa điều khiển P00. Dùng cần trái hoặc WASD để đi, đẩy hết cần hoặc giữ Shift để chạy. Vuốt phải để nhìn, V đổi tầm. G tới vòng vàng, Space để nhảy, leo, lấy túi hoặc trả thư. Esc tạm dừng. Chọn Về mốc gần nhất nếu lạc. Đến nơi, Enter chơi lại.

- `godot --headless --path godot Mail.tscn -- --test` kiểm tra đường chơi, rơi khỏi bậc, phục hồi và chơi lại.
- `python3 play/build.py --p01` tạo releases/p01-r1/mail.bin. Giữ bộ chạy dùng chung của P00. Chạy `GAME_URL=https://dungvo.github.io/apps/games/little-realms/releases/p01-r1/ node tests/mail.cjs` bằng Chrome và Playwright như P00.
- Ô user://lr-p01-r1.cfg và lr.p01.r1 lưu mốc an toàn gần nhất, trạng thái đã xuống lá, dây đeo và góc nhìn. Chỉ đọc mốc P00 để đổi lời chào. Không yêu cầu hoàn thành P00.

## 011 • P02 • Chiếc lá rách đôi

Từ thư mục Little Realms, chạy `godot --path godot Leaf.tscn`. Chơi bằng cần trái và vuốt phải. WASD đi, Shift chạy, V đổi góc, C đổi cỡ, G dẫn đường, Space hành động, Esc nghỉ, Enter tiếp tục hoặc chơi lại. Nếu đi xa, chọn Dừng rồi Về mốc gần nhất.

- Đặt cờ gần cuống, thu nhỏ và hứng sương. Theo mép khe tới bản đồ. Tìm chỗ trống trước khi lớn lên. Đưa lá qua ao, thu nhỏ và tìm lại cờ.
- Tỉ lệ thử 1/36, không đổi đơn vị trong các bản cũ. Vị trí cờ, điểm đứng và hướng người trên lá tính theo hệ tọa độ của lá. Đất và nước dùng tọa độ thế giới. Khi tải lại giữa hoạt cảnh sẽ trở về mốc ngay trước hoạt cảnh. Ô riêng user://lr-p02-r1.cfg và lr.p02.r1. P01 chỉ được đọc để kiểm tra dây đeo.
- Chạy `godot --headless --path godot Leaf.tscn -- --test`. Dựng riêng bằng `python3 play/build.py --p02`, giải nén releases/p02-r1/leaf.bin để thử gói. Giữ runtime Web dùng chung như P00. Kiểm tra Web bằng `GAME_URL=https://dungvo.github.io/apps/games/little-realms/releases/p02-r1/ node tests/leaf.cjs`.

## 012 • P03 • Băng qua sân gạch

Từ thư mục Little Realms chạy `godot --path godot Courier.tscn`. Kéo trái đi, đẩy hết cần để chạy, vuốt phải nhìn. Dùng WASD, Shift, V, Esc và Enter như P02. Space hoặc nút vàng để đi tới mục tiêu hoặc tương tác. Tại ngã ba và sau khi trao thư, chọn 1 đi đường râm hoặc 2 băng qua sân. Có thể tự đi, kéo cần để ngắt dẫn đường.

- Mốc xanh dưới tán cây tránh gió. Ở mốc cam, chế độ dẫn đường chờ đủ thời gian yên gió để đi tiếp. Kéo cần nếu muốn tự canh. Mũi tên chỉ hướng theo góc máy. Bản đồ góc phải giữ hướng từ nhà Mộc đến nhà Hạ. Ba hạt nắng nằm ngoài tuyến tự đi.
- Ô user://lr-p03-r1.cfg và lr.p03.r1 lưu tiến độ, đường đi, đường về, vùng, mốc, hướng nhìn, thời gian gió và hạt. Vị trí vùng tính từ tọa độ. Đọc P02 để nhận biết mảnh bản đồ, không yêu cầu chơi lại. Khi mở lại, chọn Dẫn đường để tiếp tục hoặc tự đi.
- Dùng `godot --headless --path godot Courier.tscn -- --test` và `python3 play/build.py --p03`. Thử trình duyệt bằng `GAME_URL=https://dungvo.github.io/apps/games/little-realms/releases/p03-r1/ node tests/courier.cjs` với Chrome và Playwright như P00. Dùng chung JS và WASM Godot 4.4.1, mã nguồn Godot 4.8.

## 013 • Hành trình P00–P04

Chạy `godot --path godot Journey.tscn` từ thư mục Little Realms. Thử từ đầu đến cuối với `godot --headless --path godot Journey.tscn -- --test`. Lệnh này giữ bài thử trong bộ nhớ. Dựng gói dùng chung bằng `python3 play/build.py --story`. Từ gốc repo dùng máy chủ HTTP ở cổng 8080 hoặc truyền GAME_URL là đường dẫn kết thúc bằng /story/. Dùng Chrome và Playwright như P00.

- `node tests/journey.cjs` chơi từ P00 đến phần mới nhất. `--bridge` bắt đầu từ bản lưu P04 tạo trên bản phát hành cũ. `--legacy` mở từng bản rời, hoàn thành P01 và dùng liên kết sang P02.
- Chọn Hành trình hoặc J để xem các phần. Nút vàng ở đoạn kết hoặc Enter dẫn sang phần sau. Có thể quay lại phần đã hoàn thành từ sổ rồi chơi lại, kỷ vật đã nhận được giữ riêng. Mở story/?p=4 để thử khe lá trực tiếp. Các lối thử trực tiếp không tặng thành tích phần trước.
- Ở P04, dùng Space hoặc nút vàng để đi và hành động. Gửi cánh hoa vào kho khi túi đầy, lấy chỉ, bắc cầu, thu nhỏ, bện và đeo đai. B mở ba lô. Nút Quay về bờ cũ ở màn kết cho trượt ngược. Tại cuống đầu, mở ba lô để tháo chỉ.
- Bản Web lưu lr.journey.v1 trên cùng tên miền và trình duyệt. Godot nguồn dùng user://lr-journey-v1.cfg. Lần đầu sao chép mốc của từng bản cũ đã chơi, ưu tiên phần xa nhất có tiến độ. Những lần sau mở lại phần gần nhất. Vào từ liên kết của một bản rời có thể nhập tiến độ cao hơn từ chính phần đó. Không ghi vào ô rời. Không đồng bộ sang máy khác.
- Khi thêm phần tiếp, đăng ký cảnh trong journey.gd, cập nhật sổ, thêm vào gói story và thử cả đường nối từ phần trước. Giữ riêng đường thử nhanh để nghiệm thu.

## 014 • P05 • Đèn làng Thanh Diệp

Từ cuối P04 chọn Tiếp, hoặc mở `story/?p=5`. Dùng cần trái hoặc WASD, vuốt phải để nhìn. Nút vàng hoặc Space dẫn đường và tương tác. E chọn nút phía trên, B mở Sổ kho, J xem Hành trình, V thay đổi góc nhìn, Esc nghỉ. Kéo cần hoặc vuốt để ngắt dẫn đường. Chọn Dừng và Về mốc gần nhất để về bến cùng số đồ đang có.

- Tìm Mộc, chọn Đổi ở kho hoặc Tự hái hoa. Hạ nhận một hạt nắng, ưu tiên hạt đã mang về từ P03. Khi túi trống, nhặt một hạt tại làng. Sim ép dầu từ hai bông hoa. Chọn Dầu ở bến trước khi gặp Mộc để tìm chai và đi thẳng đến đèn sau khi nói chuyện.
- Đến đèn, thắp sáng, có thể ghé người còn lại trước khi Báo tin cho Mộc. Mỗi cư dân được ghi nhận tin cậy một lần. Nút Chơi lại phần này đặt lại nhiệm vụ trong làng. Hạt đã đổi không được cấp lại, vẫn có hạt rơi tại làng.
- Trong `lr.journey.v1`, mốc P05 lưu ở `pages/5` với nhóm `village`. P03 lưu mặt nạ hạt đã tìm ở `book/sun`, số hạt đã dùng ở `book/spent`. Lần đổi ghi số hạt đã dùng và dầu nhận được trong cùng lần lưu. P05 đọc kỹ năng, đai và cầu từ `pages/4`. Lối thử nhanh không mở khóa chặng cũ. Bản dự phòng `releases/p04-r1/` dùng cùng ô hành trình. Chỉ mở một bản ở một thời điểm.
- Từ thư mục Little Realms chạy `godot --headless --path godot Journey.tscn -- --test` rồi `godot --headless --path godot --script "$PWD/tests/village_routes.gd"`. Lệnh thứ hai thử đường đi từ vị trí trên nhiều vòng quanh làng và chân đèn. Dựng như 013 bằng `python3 play/build.py --story`. Giải nén gói bằng `gzip -dc story/journey.bin > /tmp/journey.pck`, thử lại với `godot --headless --main-pack /tmp/journey.pck -- --test`.
- Dùng `GAME_URL=https://dungvo.github.io/apps/games/little-realms/story/ node tests/journey.cjs --story` cho cả sáu chặng. Đổi cờ thành `--bridge` để hoàn thành P04 cũ rồi dùng bản lưu đó vào P05, `--village` để đổi hạt tại làng, `--bottle` để nhặt dầu trước khi gặp Mộc, hoặc `--legacy` để kiểm tra các lối vào cũ P00–P03. Mỗi lượt tạo hồ sơ Chrome mới.
- Chạy `godot --headless --path godot --script "$PWD/tests/seed_trade.gd"` để kiểm tra nhặt hạt ở P03, dùng hạt ở P05 sau khi vượt khe P04, thắp đèn, tải lại và xem số hạt còn lại. Chạy cùng bài thử trên gói bằng `godot --headless --main-pack /tmp/journey.pck --script "$PWD/tests/seed_trade.gd"`. Cả hai chỉ dùng sổ trong bộ nhớ.

## 015 • P06 • Giải cứu trên tán lá

Chọn Tiếp từ lời hẹn của Mộc ở P05 hoặc mở `story/?p=6`. Vào thẳng sẽ thấy đèn chưa thắp nếu chưa làm nhiệm vụ của làng. Mộc có dây dự phòng. Chọn Nhóm để xem tin cậy, đèn, cầu, đai, phương án cứu và kỹ năng lượn.

- Trên tán, dùng cần trái hoặc WASD để đi, vuốt phải để nhìn. Dẫn đường chờ quả gai lăn qua. Khi tự đi, chờ đường trống hoặc đỡ bằng móc trong khoảng 2,3 giây. Gọi Vân, chọn Dùng dây rồi Thả móc tại cọc, hoặc Ghép lá, nhặt hai mảnh và Gửi cánh lá từ cọc. Nút vàng tương ứng Space, lựa chọn trên là E.
- Tới hai cờ ở mép cao, học lượn một lần. Chọn Đón gió. Khi gió đủ mạnh, kéo cần sang trái hoặc phải, hoặc nhấn A/D để lái qua các vòng phấn. Có thể bỏ qua cả ba vòng. Chờ cả nhóm đáp xuống rồi đi về đèn sen và Báo an. V đổi góc, B mở Nhóm, J xem Hành trình, Esc nghỉ, Enter tiếp tục.
- `rescue.gd` quản lý nhiệm vụ, `canopy.gd` dựng tán và kế thừa làng P05. Mộc là cư dân đầu của làng. P06 đọc các ô 4 và 5, ghi mốc riêng tại `pages/6` trong `lr.journey.v1`. Tải lại giữa lúc cứu sẽ đứng ở cọc, giữa lúc lượn sẽ về mép lá, sau khi hạ cánh vẫn ở làng. Giữ kỹ năng khi chơi lại.
- Chạy các lệnh Journey ở 014. Bài thử mặc định đi qua cả hai nhánh, học một lần, dừng giữa hoạt cảnh, thử đường 0 và 3 vòng, đối chiếu dữ liệu chặng cũ. Chạy thêm `godot --headless --path godot --script "$PWD/tests/canopy_paths.gd"` cho thời điểm gặp gai, cự ly đồng hành và đường vòng qua đèn. Bài thử không ghi vào ô người chơi.
- Dựng `python3 play/build.py --story`. Với Chrome và Playwright như mục 014, dùng `GAME_URL=https://dungvo.github.io/apps/games/little-realms/story/ node tests/journey.cjs --story` cho toàn bộ bảy chặng. Thay cờ bằng `--oldlamp` để hoàn thành bản P05 cũ rồi chuyển sang bản mới cùng trình duyệt, `--rope` hoặc `--wing` để thử riêng hai đường. Bản P05 dự phòng tại `releases/p05-r1/` dùng cùng ô lưu. Đóng bản cũ trước khi mở bản khác.

## 016 • P04 r2 • Vườn sau mưa

[Ra vườn](https://dungvo.github.io/apps/games/little-realms/story/?p=4) mở cùng ô lưu. Hồ sơ mới bắt đầu ở vườn. Người đã chơi mở story/ sẽ tiếp tục chặng gần nhất. Mở story/?p=0 để đi tuyến truyện từ hiên. Các cảnh gần của P00–03 và P05–06 mở ở địa danh tương ứng. Ra vườn hoặc R trở về địa danh. Hành trình hoặc J vẫn cho chọn chặng. Các chặng ở bản 008 cũ vẫn riêng.

- Đi bằng cần trái hoặc WASD. Kéo bên phải để xoay. Chạm Lớn lên hay Thu nhỏ hoặc nhấn C ở đất trống. Không thể lớn bên dưới trần cống. Lội qua nước nông khi lớn, lên bờ để thu nhỏ. Người tí hon có thể đi xuyên cống, bện dây như trước hoặc mở lối sen.
- Mở Bản đồ hoặc M, chọn nơi để đi bộ tới đó. Chạm Dừng đi hoặc kéo cần để tự đi. Bản đồ có 17 mốc. Nút vàng hoặc Space tương tác và đi theo gợi ý.
- Từ Cửa cống, men theo dốc có đèn xuống ngã ba. Rẽ về Xóm Lân Tinh nhặt ngọc, lắp vào guồng, ra cửa bên kia. Trở lại lối sen phía tây. Gặp Hạ ở bến để hoàn thành P04 bằng bất kỳ lối nào. Đi tắt không tự tặng dây, cầu hay kỹ năng.
- Tới ba vùng 15–17. Khi đã thu nhỏ, giúp Bấc thắp ba cây nấm, giúp Mơ đem phấn và mật về tổ, giúp Vi gỡ dây buộc đuôi rồi đợi gió thả diều. Sau mỗi việc, quay lại vòng sáng nhận hạt gió. Ba hạt tăng tốc chạy tay của người tí hon 35%. Hạt gió và hạt nắng có công dụng riêng.
- Đọc [quy tắc đổi cỡ](../DESIGN-SCALE.md). Các tệp basin.gd, garden_land.gd, havens.gd và atlas_panel.gd dùng chung tọa độ. Trạng thái mới ở pages/4, nhóm thread, thuộc lr.journey.v1. Giữ ô cũ và đọc mặc định khi thiếu khóa. Các khóa pearl, wheel, mushrooms, honey, kite, dew, work, pin và way lưu trạng thái trò chơi. Mở lại khi đang đi sẽ dừng ở chỗ lưu, nhấn nút vàng để đi tiếp.
- Kiểm tra bằng [bộ kiểm thử Godot](../.agents/skills/README.md) và các lệnh mục 014. Dựng lại gói bằng `python3 play/build.py --story`. Chạy `GAME_URL=https://dungvo.github.io/apps/games/little-realms/story/ node tests/garden.cjs mushroom` với Playwright 1.55.1 và Chrome. Thay mushroom bằng honey, kite, stream, ford, canal, edge, old để thử các lối khác, mỗi lượt một hồ sơ. Chạy thêm `node tests/journey.cjs --story` cùng GAME_URL để đi theo tuyến truyện cũ.
- Trình duyệt sao lưu hành trình ngay trước lần ghi đầu tiên của bản vườn vào lr.journey.p06.r1. Kể từ đó, bản dự phòng releases/p06-r1/ ghi vào ô này để không làm mất các khám phá mới ở lr.journey.v1. Thử bằng chế độ old, bắt đầu ở P06 cũ, mở vườn, quay lại P06, kiểm tra lại vườn. Hai nhánh tiến trình lưu riêng sau lần nâng cấp.

## 017 • P04 r3 • Nhà dưới vòm cam

Mở [sân trước ở cỡ người](https://dungvo.github.io/apps/games/little-realms/story/?home=1) để thử. Đường dẫn này đưa nhân vật ra sân ở cỡ người, giữ các trạng thái nhiệm vụ. Để tiếp tục ở vị trí đã lưu, mở [Hành trình](https://dungvo.github.io/apps/games/little-realms/story/) hoặc tải lại khi đường dẫn đã tự bỏ tham số. Trong Godot, mở Journey.tscn rồi dùng C và H. Bản vườn r2 ở releases/p04-r2/ được giữ nguyên gói, sau khi nâng cấp ghi vào bản sao riêng lr.home.backup thay vì ghi đè tiến trình mới.

- Cần trái hoặc WASD để đi, kéo bên phải để xoay. Nhà tôi hoặc H mở sơ đồ 12 mốc. Bản đồ hoặc M vẫn mở 17 mốc cũ. Chọn điểm để tự đi qua cửa. Có thể giành lại điều khiển bằng cần trái hoặc nút Dừng đi.
- Ở cỡ người, đổi qua Mắt nhìn hoặc Theo sau tại nhà, dùng F trên bàn phím. Khi tới các phòng bằng sơ đồ, máy chuyển sang tầm mắt để quan sát đồ vật. Nút vàng hoặc Space dùng đồ vật gần điểm đứng, chạm lần nữa để tắt. Lớn lên hoặc Thu nhỏ bằng C khi còn đủ chỗ.
- Mốc 2 đến 8 lần lượt mở TV, đun nước, chạy máy lạnh, mở sen, quan sát lá dưới kính, hái cam và thắp đèn chòi. Tác động hiển thị trong cảnh và lưu trong pages/4, nhóm home của lr.journey.v1. Cam trong túi là quà lưu niệm. Đây là các tương tác khám phá đơn giản.
- estate.gd dùng mét trên mặt phẳng, gốc tại hai bờ trong vườn cũ, một mét bằng 36 đơn vị Godot. homestead.gd dựng cảnh và nội thất trong cùng thế giới. Trục X từ −20 đến 20 m, Z từ −29 đến 21 m. Phần nhà 16 × 12 m. Đường vườn tí hon giữ độ chi tiết cũ, đường khu nhà tìm trên lưới nửa mét và rà lại từng đoạn qua vật cản. Khi thay chỗ đồ lớn phải sửa cả diện tích chiếm chỗ trong estate.gd.
- Chạy công cụ kiểm tra mục 016 với tests/garden.json cho cả vườn và nhà. Dựng lại python3 play/build.py --story. Dùng GAME_URL trỏ vào story/ và chạy node tests/home.cjs với một trong các tham số walk, rooms, lab, yard, return. Cần Chrome và Playwright như trên. Chạy thêm các bài cũ để kiểm tra đường về vườn.

## 018 • P04 r4 • Những vương quốc sau hiên

[Ra sân ở cỡ người](https://dungvo.github.io/apps/games/little-realms/story/?home=1) · [Tiếp tục đúng chỗ](https://dungvo.github.io/apps/games/little-realms/story/) · [Bản r3](https://dungvo.github.io/apps/games/little-realms/releases/p04-r3/?home=1)

- Nhà tôi hoặc H mở 17 mốc trong khu đất. Chọn 13 để đi qua bếp tới phòng của bé, C đổi cỡ, nút vàng hoặc Space leo lên ghế rồi lên bàn. Dùng cần trái hoặc WASD để tự đi. Kéo bên phải để nhìn. R bật hoặc tắt chạy. Máy tính có thể giữ Shift để chạy. Mở Ba lô bằng B. Nút Tới mốc hoặc Q đi theo nhiệm vụ còn thiếu. Các điểm ở xa trong nhóm 13–17 có thể tự đưa nhân vật về cỡ người rồi mới đi bộ.
- Tới 14, dùng kim cứu kiến thợ, tránh vòng đỏ, đánh muỗi và ruồi rồi gặp kiến chúa. Thua thì được cứu ngay trong tổ. Đến 15, lấy ba giọt mật trong quả ổi. Đến 16, lặn tìm hai viên ngọc, mang về vỏ trai, cưỡi cá rồi lên bờ tặng mật. Đổi vật cưỡi bằng nút bên trái hoặc X. Chuồn chuồn đổi độ cao khi đang bay và vuốt dọc. Chỉ xuống khi về đất. Cống khóa ở 17 khác với đường cống đến Xóm Lân Tinh trên Bản đồ. Khám phá ổ khóa là điểm dừng của nhánh này.
- C hoặc H khi ở trong một nơi sẽ quay về đúng điểm vào. M cho xem danh sách nhiệm vụ. Khi đang ở ngoài, M vẫn mở 17 địa danh của khu vườn cũ. Các bàn tại phòng khách và bếp cũng có điểm leo ở cỡ nhỏ. Chơi truyện P00–P06 không yêu cầu hoàn thành nhánh này.
- estate.gd giữ tọa độ vật cản, mốc và đồ nội thất. orchard.gd dựng thêm cánh đông và cảnh sân vườn. Các nhóm MultiMesh được chia theo vùng. thread.gd điều khiển tỉ lệ và di chuyển. expedition.gd lưu tiến độ, điểm vào và vật cưỡi. terrarium.gd chỉ dựng nội thất tí hon tại nơi đang thăm. Dùng [quy tắc 1/100](../DESIGN-SCALE.md) cho bản đồ chung.
- Trong lr.journey.v1, pages/4 vẫn chứa thread và home. Nhóm orchard giữ vật phẩm, tiến độ, vị trí trong xứ, điểm leo, vật cưỡi và góc máy khi trở ra. Lưu sau mỗi bước hoàn tất. Tải lại giữa trận sẽ bắt đầu lại trận hiện tại. Khi tọa độ cũ bị vật mới che, tìm chỗ trống gần đó. Trước lần đầu ghi r4, sao lưu hành trình cũ vào lr.orchard.backup nếu chưa có. Bản r3 chỉ ghi vào bản sao ấy.
- Dùng [bộ kiểm tra](../.agents/skills/README.md) với tests/garden.json. Dựng gói bằng `python3 play/build.py --story`. Chạy `godot --headless --path godot Journey.tscn -- --test` với mã nguồn. Giải nén story/journey.bin và chạy lại bằng `godot --headless --main-pack /tmp/journey.pck -- --test` khi tệp đã được giải nén vào đó. Thử Chrome có Playwright bằng `GAME_URL=https://dungvo.github.io/apps/games/little-realms/story/ node tests/orchard.cjs trip`. Các lượt riêng gồm house, plants, water, lock, legacy và các lệnh 016–017.

## 019 • P04 r5 • Đêm hội đom đóm

[Đến sân khi lên đèn](https://dungvo.github.io/apps/games/little-realms/story/?night=1) · [Mở bản lưu](https://dungvo.github.io/apps/games/little-realms/story/) · [Nhà và vườn r4](https://dungvo.github.io/apps/games/little-realms/releases/p04-r4/?home=1)

- **Bật đêm** và **Bật ngày** hoặc N đổi ánh sáng tại chỗ. Khi chọn liên kết ban đêm, nhân vật trở về sân ở cỡ người và giữ vật phẩm. Để giữ nguyên vị trí, mở story/ cùng trình duyệt. Liên kết ?home=1 về sân theo buổi đã lưu.
- Từ sân chọn **Đến khế**, hoặc mở **Nhà tôi** rồi chọn mốc 18 dưới sơ đồ. T dẫn tới mốc tiếp của nhánh hoa đăng. R đổi tốc độ đi bộ. Tới nơi, C hoặc nút vàng thu nhỏ. Mở cửa bằng nút vàng hoặc Space. Có thể thử nhánh này ngay từ bản lưu mới.
- Trong quả khế, đến đài hoa, xem rồi lặp lại hai chuỗi đèn bằng nút Lá, Nắng, Hoa hoặc các phím 1, 2, 3 theo số hiện trên nút. Nhìn số, hình hoặc màu. Có thể xem lại. Khi đã cứu Đốm, thử **Thử trí nhớ** hoặc Y với các dãy mới dài đến tám tín hiệu.
- Trở ra, đến mốc 19. Chờ vòng sáng xanh ở múi kế tiếp, chạm **Nhảy ngay**. Lỡ nhịp sẽ bật lại và có thêm thời gian ở lượt sau. Sau bốn cú nhảy, thắp đèn cùng bác thợ rồi về sân. **Đua lại** hoặc Y để ghi kỷ lục số lần đáp chuẩn ngay cú đầu trong bốn lần. Mỗi chuỗi luyện chơi là một lượt riêng, chỉ lưu kết quả tốt nhất. Bật đêm, đến ao số 16 xem hoa đăng. Khi ở cỡ tí hon trong vườn, chọn **Lướt sáng** hoặc L để tăng tốc theo hướng nhìn trong gần một giây. Dùng cần để chuyển hướng. Không đi xuyên vật cản hoặc đáp xuống nước.
- Bản lưu lr.journey.v1 giữ các mục cũ trong pages/4. Mục festival lưu buổi, chặng đã xong, vị trí đáp an toàn, cờ thắp đèn và hai kỷ lục. Khi mở lại giữa một chuỗi, bắt đầu lại chuỗi đó. Khi đang nhảy, về múi trước. Bản r4 giữ nguyên gói, chỉ đổi đường dẫn bộ chạy và ghi riêng lr.starlight.backup. R5 sao lưu bản cũ trước lần ghi đầu nếu ô dự phòng chưa có. Mỗi lần ghé một xứ là một cảnh cục bộ neo trong sân. Đổi cỡ vẫn diễn ra trong cùng cảnh.
- estate.gd giữ tọa độ và vật cản. nocturne.gd tạo đèn, bầu trời và người bạn. festival.gd chia sẻ hàm vị trí các múi với starlight.gd để nhân vật đi theo chuyển động của mặt đỡ. Tránh đặt đèn trang trí cắt góc máy. Gói Web chỉ đóng các tệp trong play/build.py.
- Chạy bộ kiểm tra mục 018 với bốn nhóm trong tests/garden.json và kiểm tra lại cả tuyến Journey. Các chế độ tests/starlight.cjs là lights, twilight, touch, archive, upgrade, tour19. Cần Playwright và Chrome. Lượt upgrade lấy nguyên văn dữ liệu r4 thực từ ô dự phòng của hồ sơ thử, đặt vào vị trí r4 trước khi nâng cấp, kiểm tra bản sao và lấy tiếp cây kim. Lượt touch mô phỏng hai điểm chạm bằng Chrome. Chưa thể dùng để kết luận tốc độ trên iPhone thật.

## 020 • P04 r6 • Đàn kiến vượt lũ

[Đến Trạm Kiến](https://dungvo.github.io/apps/games/little-realms/story/?ants=1) · [Chơi tiếp](https://dungvo.github.io/apps/games/little-realms/story/) · [Đêm hội r5](https://dungvo.github.io/apps/games/little-realms/releases/p04-r5/)

- Mở ?ants=1 để đứng ở cỡ người trước cờ đỏ, giữ vật phẩm và tiến độ. Mở story/ không thêm tham số để về điểm lưu. Từ sân, chọn **Nhà tôi → 20** hoặc nhấn G. Chọn **Thu nhỏ**, rồi **Vào trạm**. Có thể bắt đầu ở ngày hoặc đêm mà chưa chơi các nhiệm vụ khác.
- Chọn Kiến lửa (1) bắn mạnh, Kiến đen (2) có 10 máu hoặc Kiến vàng (3) hồi 2 máu khi đỡ. Kéo cần để đi hoặc chọn **Qua cầu**. **Dừng lại** trả quyền điều khiển. Dùng **Bắn hạt** hoặc Space. Chạm **Cứu kiến** sau mỗi trận đầu để đưa kiến thợ về đội.
- Đến Muỗi Chúa, ra khỏi vòng đỏ hoặc chạm **Khiên** (E) khi thấy **Đỡ ngay!**. Khiên giữ được 1,5 giây. Đỡ trúng làm cả đàn phản công. Lúc giáp mở, bấm **Bắn hạt**. Thắng rồi **Thổi tù và** và **Về vườn**. Chọn **Gọi đội kiến** khi tí hon trên đất. Tại Thành Kiến, đồng đội sẽ đỡ hộ lần trúng đòn đầu mỗi trận. Vào trạm lần nữa và chọn **Đổi gia tộc** (Y) để giành ba lá cờ. **Trở ra** (C) cho phép rời trạm giữa chừng.
- Trong lr.journey.v1, pages/4 giữ các mục cũ và thêm riverguard. Lưu gia tộc, bến vừa cứu, máu, bộ cờ và đội trưởng. Khi trở lại, dựng lại trận ở bến đã qua. R5 dùng lr.riverguard.backup riêng. Lần đầu ghi r6, sao lưu dữ liệu trước đó nếu ô này còn trống.
- riverguard.gd điều khiển các chặng, đội hình, camera và chiến đấu. floodplain.gd dùng chung tọa độ giữa dựng hình, giới hạn di chuyển và đường đi. reed_water.gdshader tạo dòng nước. Xem [quy ước tỷ lệ](../DESIGN-SCALE.md).
- Dựng và thử như 018, với năm nhóm trong tests/garden.json. Trong Chrome có Playwright, chạy `GAME_URL=https://dungvo.github.io/apps/games/little-realms/story/ node tests/riverguard.cjs route` để chơi đến cuối. Các lượt khác là move, camp, plan và upgrade5. Mỗi lượt cần gói story/journey.bin tại máy trùng với URL dùng để thử. Dùng tests/starlight.cjs lights và tests/orchard.cjs trip để kiểm tra hai nhánh cũ.

## 021–023 • Sổ tay, Ngọn đèn trở về và Đường tới bến sen

[Hành trình chính](https://dungvo.github.io/apps/games/little-realms/story/) · [Thử P07](https://dungvo.github.io/apps/games/little-realms/releases/p07-r1/) · [Thử P08](https://dungvo.github.io/apps/games/little-realms/releases/p08-r1/) · [Sân nhà](https://dungvo.github.io/apps/games/little-realms/story/?home=1) · [Bản r6](https://dungvo.github.io/apps/games/little-realms/releases/p04-r6/)

- Khung ngắm cạnh Hành trình hoặc P ẩn các nút lúc đi dạo trong vườn. Chạm lại để hiện. Vuốt để xoay. Nhấn J để mở chín chặng. Trong Nhà tôi hay Bản đồ, chạm vào số hoặc tên. Nhấc ngón ở mốc khác sẽ hủy. Các trang trong sổ hiển thị theo thứ tự 1 đến 9 tương ứng P00 đến P08.
- Ở P07, chọn Đến cổng → Đón Vân → Đến đèn → Gọi Mộc. Chạm Nắng, Lá, Hoa theo lời Vân (phím 1, 2, 3). Hãy để ý cách cứu Vân ở P06. Sau đó chọn Kể sự thật hoặc Giữ bí mật (1 hoặc 2). Chọn Thả đèn. Hết chương, bấm Tiếp, Ra vườn hoặc Chơi lại phần này.
- Ở P08, Đi bè tre hoặc Theo cành. Bấm nút vàng để đi hay dừng. Kéo ngang để lái. Nút Bám vòng sẽ tự căn hướng qua các hạt. Nếu lái tay, có thể kéo lên để tiến hoặc dùng W. Space cho nút chính, E cho nút phụ, Esc tạm dừng, V đổi tầm nhìn. Nhấn Ngắm dây rồi Tung dây khi hạt vàng ở vùng xanh. Sau hai lần lỡ, Lam giúp giữ dây đúng giữa. Học bơi rồi bơi theo vòng về bến. Chơi lại tuyến khác để có cả hai dấu đường. Bấm Quay về vườn. Lúc tí hon và chưa cưỡi thú, mở Bản đồ, chọn Cuống lá để bơi từ bến về bờ cũ. Lên bờ để gọi thú hoặc lớn lên.
- Giữ lr.journey.v1 và sao lưu vào lr.lotus.backup trước lần ghi đầu tiên. Hai trang 7 và 8 giữ lựa chọn, tiến độ, thứ tự đèn, vị trí trên tuyến, hạt và cách đi. Trò chơi chỉ ghi kỹ năng bơi sau khi cứu Lam. Dựng lại phần ngắm dây nếu đóng trang lúc đang tung. R6 dùng lr.fieldbook.backup. Các bản cố định dùng lr.trial.p07.r1 và lr.trial.p08.r1. Thêm demo=1 vào story/ sẽ dùng lr.trial.lotus cho cả hai chặng. Đi thẳng với ?p=7 hoặc ?p=8 trên story/ sử dụng ô chính.
- Mã giao diện dùng ink.gd, field_ui.gd và atlas_panel.gd. Dữ liệu các chặng, chuyển cảnh và sổ tay trong journey.gd. homecoming.gd điều khiển lễ hội trong reunion.gd. lotus_run.gd cùng lotus_harbor.gd chia sẻ tuyến, vị trí vòng và hai bến. Quyền bơi được truyền rõ vào cả phép thử vật cản và tìm đường của basin.gd.
- Dựng bằng `python3 play/build.py --story`. Chạy `python3 .agents/skills/godot-game-verification/scripts/run_checks.py --project godot --manifest tests/garden.json --output /tmp/lotus`. Kiểm tra thêm bằng `godot --headless --path godot Journey.tscn -- --test`. Dùng Chrome và Playwright với GAME_URL trỏ tới story/ và gói trên đĩa trùng bản thử. Lệnh `node tests/journey.cjs` đi từ P00. Các lượt `node tests/passage.cjs truth`, secret, boat, branch, cross thử lựa chọn, cứu thuyền, hai đường và dữ liệu riêng. Dùng `node tests/fieldbook.cjs folio`, desktop và archive6 để thử giao diện và lưu cũ.

## 024 • Vì sao cổ thụ héo?

[Mở P09](https://dungvo.github.io/apps/games/little-realms/story/?p=9) · [Đi từ nhà](https://dungvo.github.io/apps/games/little-realms/story/?home=1) · [Bản thử độc lập](https://dungvo.github.io/apps/games/little-realms/releases/p09-r1/) · [Bản cố định trước](https://dungvo.github.io/apps/games/little-realms/releases/p08-r1/)

1. Từ P08 chọn Tiếp. Hoặc chọn trang 10 trong Hành trình hay mốc 21 trong Nhà tôi rồi bấm Soi lá héo. Chọn lá, thu nhỏ, gặp Nhiên và soi hai dấu vết. Bấm nút vàng một lần để đi tới, bấm tiếp khi đã tới để tương tác.
2. Ở bến bấm Vào vi mô. Lái tay bằng cần trái hoặc WASD. Bay tới giữ tàu ở giữa dòng. Bám sao giúp đuổi theo 6 sao trên đường. Bấm Dừng lại hoặc chuyển cần để lấy lại tay lái. Sao là phần thưởng tùy chọn.
3. Mở van và xoay các khúc ống để nối nước từ trái sang phải. Gợi ý viền vàng ô nên xoay tiếp. Để sau sẽ giữ các góc đã xoay. Phím số 1–9 xoay từng ô. E thay cho Gợi ý hay Bám sao, Space thay cho nút vàng, V đổi khoảng cách, J mở sổ. Bấm R để về vườn giữa chặng.
4. Khi cả ba van mở, bấm Về bến, Rời tàu. Nước thắp sáng nhà trong làng. Sau 12 giây trong game, cành đã ra chồi. Chọn Về gốc, Lớn lên, Xem chồi, rồi Quay về vườn. Kính mạch nằm trong danh sách kỷ vật. Bấm Kính mạch (V) ở mốc 21 khi đang lớn để nhìn dòng nước đi lên cành. Chọn Chơi lại phần này nếu muốn thử lại. Bản đồ chung vẫn nhớ cây đã được chữa.

Ô chính vẫn dùng `lr.journey.v1`. Trước lần ghi đầu, trình duyệt sao lưu dữ liệu trước P09 vào `lr.sap.backup`. Trang 9 trong dữ liệu lưu có mục `pulse`. Bản cố định dùng `lr.trial.p09.r1`. Mở lại `story/` để giữ chặng đang chơi. Tham số `?p=9` chọn trực tiếp chương này, kể cả khi đang chơi dở một chặng khác.

Dựng với `python3 play/build.py --story`. Chạy lại bộ lệnh Godot ở trên với tests/garden.json. Bài pulse_check.gd thử di chuyển tự do, thu phóng, gợi ý, sự kiện cảm ứng và chuột trùng, tải lại, chơi lại. Bài chapter_check.gd chơi từ ô trống qua P00–P09 rồi về nhà. Chạy `node tests/pulse.cjs sap` với GAME_URL trỏ đến thư mục story/ dùng cùng gói game. Dùng restore9 để tải lại giữa mỗi van, tree để thử mốc 21, lens cho bàn phím, trial9 để kiểm tra ô riêng.

## 025–026 • Bến Trôi và gương ngoài hiên

Ở [P10](https://dungvo.github.io/apps/games/little-realms/story/?p=10) chọn một trong hai bờ. Lái tới dưới lá, chọn cách gửi lời, chờ giọt rơi hoặc rung nhẹ lá. Dùng E để bám ngọc, 1–3 để đánh nhịp, vuốt phải để nhìn quanh. Lịch Tầm và Miên chỉ chạy khi chơi. Trở lại sân bằng R hoặc Ra vườn. Thử tại Nhà tôi → 16 Ao hoa súng → Bến Trôi.

Mở [P11](https://dungvo.github.io/apps/games/little-realms/story/?p=11) ở Hành trình hoặc Nhà tôi → 10 Hiên trước → Gương đồng. Space hay nút vàng để đi đến mốc và tương tác. E để xoay gương khi đứng trên đinh hoặc về đinh khi ở cỡ nhỏ. Đọc dấu, xoay từng vòng bằng phím 1–3, dùng Gợi ý nếu cần. Mở lại thư từ hiên. Bản lưu chính giữ lịch sử từng chương trong lr.journey.v1. Bản riêng dùng lr.trial.p10.r1 và lr.trial.p11.r1. Cả hai bản riêng có thể chơi lại mà không thay đổi bản chính.

Từ thư mục Little Realms, chạy từng bước sau với Godot 4.8. Gói Web dùng bộ chạy 4.4.1 và danh sách file cụ thể trong play/build.py. Không chép đè những bản cố định trước đó.

```sh
python3 .agents/skills/godot-game-verification/scripts/run_checks.py --project godot --manifest tests/garden.json --output /tmp/lr-qa
python3 play/build.py --story
cmp story/journey.bin releases/p11-r1/journey.bin
```

Dùng máy chủ HTTP từ gốc repo, Chrome và Playwright 1.55.1. Đặt GAME_URL trỏ tới thư mục story/ có dấu gạch chéo cuối. Mỗi lệnh dùng hồ sơ trình duyệt trống và kiểm tra SHA-256 gói tải về.

```sh
for mode in dish lake restore10 helm old9 trial10 pond release through; do node tests/tide.cjs "$mode" || exit 1; done
for mode in glass shade dawn restore11 large old10 trial11 porch letter; do node tests/glass.cjs "$mode" || exit 1; done
```

Với WEBKIT=1 dùng WebKit có màn hình. Các ảnh SHOT trong log chụp trực tiếp từ trình duyệt, kích thước 812 × 375 hoặc 1280 × 720. Thử thêm trên Safari iPhone để đánh giá độ mượt chuyển cảnh, bấm liên tiếp và đổi nền.

## VB01 · Đèn dưới gốc khế
Từ thư mục little-realms chạy `godot --path godot GroveLight.tscn` hoặc `python3 play/build_visual.py` rồi phục vụ từ gốc repository để dùng runtime chung. Chạy manifest tests/vb01.json và tests/garden.json. Dùng Playwright chạy `node tests/vb01-browser.cjs` và thêm `--touch` cho lần hai. Đặt GAME_URL nếu chạy ở localhost. VB01 là mẫu riêng, không đọc/ghi Journey. Xem [chuẩn](../VISUAL-BENCHMARK.md).

### VB01 r2
Lệnh build ở trên hiện ghi vào releases/vb01-r2, giữ nguyên gói r1. Mở bằng bàn phím hoặc cảm ứng, nhấn C hoặc nút đổi nhân vật. Chọn giữa Cute và Adventure, cả hai dùng chung camera và vị trí. Chơi lại giữ mẫu đang chọn trong phiên, mở lại trang bắt đầu với Cute. Các lệnh kiểm tra browser mặc định dùng r2. Có thể đặt GAME_URL trỏ đến r1 cho tests/vb01-frames.cjs.

## 028 · VB01 r3 · Cute

Mở GroveLight.tscn tại phiên bản r3 và chạy F6 để thử [cảnh 10 × 10 m](../handoffs/VB01-r3.md). Mẫu [ScoutCute.glb](ScoutCute.glb) được nạp trực tiếp bằng GLTFDocument, cần giữ nguyên tệp GLB trong gói Web. Kiểm tra dòng `SCOUT_GLB_READY 535896` ở r3. Nếu thiếu, game có thể đang dùng mẫu dự phòng. [Quy trình Blender](../art/cute/README.md) và [chơi r3](https://dungvo.github.io/apps/games/little-realms/releases/vb01-r3/). Adventure vẫn dùng mẫu r2. Bản thử không thay cảnh chính.

## 028 · VB01 r4 · Cute qua cầu

[Quy trình cho người mới](../handoffs/VB01-guide.md) · [Hồ sơ và ảnh gameplay](../handoffs/VB01.md) · [Chơi r4](https://dungvo.github.io/apps/games/little-realms/releases/vb01-r4/). Chạy GroveLight.tscn bằng F6. Với GLB gốc đã phát hành, tìm `SCOUT_GLB_READY 762024` và `VB01_R4` trong log. 11 phần độc lập, góc xoay ở hông, gối, cổ chân, vai, gáy và gốc khăn. Story First, bản lưu và cảnh F5 không đổi.
