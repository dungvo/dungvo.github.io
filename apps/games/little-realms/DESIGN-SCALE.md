# Một khu vườn, hai tầm nhìn

**Quyết định của chủ game · 27/12/2026**

> chỗ thu nhỏ phóng lớn là rất hay nó zoom lên và zoon lại, và vẫn giữ cảnh như người bình thường, cái đó được lưu lại cách zoom đó trong thiết kế game giúp tôi

## Cảm giác cần giữ

Từ tầm người, chọn một cây nấm ngay trước chân rồi thu nhỏ. Trong lúc máy tiến vào, vẫn thấy cây nấm đó, bóng tường, ngọn đèn và bờ nước ở đúng phía. Khi đã tí hon, có thể đi giữa những sợi cỏ. Lớn lại ở chỗ mới phải nhìn ra ngay mình đang đứng ở đâu trong vườn. Ngọn đèn vừa thắp vẫn sáng.

## Quy tắc cho mọi địa danh mới

- Giữ nguyên cảnh, vật chủ, tọa độ ngang, hướng nhìn, thời tiết, thời gian, nhân vật và trạng thái vật phẩm khi đổi cỡ. Nếu đứng trên vật di động, giữ điểm neo trong hệ tọa độ của vật đó. Dùng lại mô hình tầm người, bổ sung chi tiết tầm nhỏ đúng chỗ.
- Chuyển mượt cả chiều cao mắt, khoảng cách máy và kích thước nhân vật. Từ P04 r4, vườn dùng tỉ lệ 1/100 trong 2 giây, nội suy theo hàm lũy thừa với smoothstep. Giữ FOV, góc phương vị và chế độ xem đã chọn. Đảo chiều bằng chính đường cong đó. Không xoay máy về mục tiêu nhiệm vụ khi đổi cỡ.
- Không tải lại cảnh hay đưa nhân vật tới điểm xuất phát khi đổi cỡ. Kiểm tra khoảng trống ở cỡ đích trước khi bắt đầu. Nếu mái thấp hay nước sâu đối với người tí hon, giải thích ngay trên màn hình và giữ nguyên vị trí.
- Cho người lớn lội nước nông, cho tí hon chui dưới vòm và tương tác với chi tiết nhỏ. Mỗi lối thay thế cần có lý do nhìn thấy trong môi trường. Đồ mở được ở tầm nhỏ phải để lại dấu vết trong cảnh lớn.
- Mỗi lần thêm khu mới, chụp trước, giữa và sau một lượt đổi cỡ. Thử cả lượt ngược sau khi đi sang vị trí khác, đóng mở lại và kiểm tra hướng nhìn, vị trí, vật thể, trạng thái đã thay đổi. Kiểm tra riêng trường hợp máy bị tường che. Đối chiếu bằng ảnh và bằng thử nghiệm Godot.

Áp dụng cho bản đồ chung P04 r2 và các địa danh tiếp theo. P02 giữ neo trên lá di động. Các cảnh nhiệm vụ cận cảnh rời được chuyển đổi dần, ưu tiên giữ bản lưu.

## Mốc 1/100 từ 28/12/2026

Trong P04 r4, người cao khoảng 1,70 m sẽ còn khoảng 17 mm khi thu nhỏ. Một mét mặt đất vẫn bằng 36 đơn vị Godot để các tọa độ đã lưu giữ nguyên ý nghĩa. Tỉ lệ mô hình đi từ 36 tới 0,36. Các chặng cũ ngoài bản đồ P04 vẫn có quy ước riêng.

Khi leo bàn, giữ nguyên phòng, gắn đường leo vào cạnh ghế và mặt bàn. Sau khi người chơi chọn đi vào tổ kiến, trái ổi, ao hoặc cống, giữ điểm vào làm mốc, dựng riêng phần bên trong và tạm ẩn khuôn viên. Lệnh trở ra phục hồi góc nhìn, hướng và điểm đứng. Chuyển giữa hai tỉ lệ vẫn diễn ra trong cùng cảnh. Nếu người chơi chọn một mốc 13–17 ở xa khi còn tí hon, chỉ lớn lại khi có khoảng trống. Khi cưỡi chuồn chuồn, phải đáp xuống đất trước khi dùng đường đi bộ.

## Góc máy mẫu cho các lần phát triển sau

Trong Vườn Mật, người chơi đứng tại mốc 16, quay về tổ ong. Từ tầm người hãy lấy chân tường và hàng cây làm mốc. Khi máy tiến xuống, hoa tím ở bên trái và tổ ong ngay trước mặt dần lộ rõ. Mơ đang đứng bên vòng sáng. Sau khi giúp Mơ và nhận hạt, người chơi có thể lớn lại tại vòng sáng. Đối chiếu với [các ảnh trên bản chơi](handoffs/P04.md) trước khi thay tỷ lệ hay góc máy.

| Tầm người | Đang thu nhỏ |
| --- | --- |
| ![Góc nhìn từ trên cao](handoffs/garden-honey-wide.jpg) | ![Máy tiến gần tổ ong](handoffs/garden-honey-zoom.jpg) |
| **Tầm tí hon** | **Sau khi lớn lại** |
| ![Gặp Mơ](handoffs/garden-honey-close.jpg) | ![Vườn sau khi giúp Mơ](handoffs/garden-honey-after.jpg) |

Trong [bài thử đổi cỡ](godot/garden_check.gd), kiểm tra cả khi nhân vật đang quay ngang. Giữ nguyên cảnh, vị trí, hướng thân, góc phương vị và trường nhìn qua từng khung hình của hoạt ảnh. Các góc gần, xa và cao vẫn do người chơi chọn. Mốc 16 sát hàng rào, cần kiểm tra cả trường hợp lá che một phần chân khi góc máy thấp.

## Đêm hội đom đóm · 019

Hai vị trí mới dùng chung tọa độ SPOTS trong estate.gd cho nút, đích đi bộ và vật chủ. Bắt đầu đổi cỡ ngay trước quả khế hoặc trái mít, giữ góc phương vị và thời điểm. Cụm hoa ngay cửa cao vài centimét chỉ hiện rõ khi tới gần. Đèn vườn đứng yên, còn khoảng sáng của Đốm bám theo nhân vật. Chỉ dựng không gian bên trong sau khi người chơi chọn đi vào ở cỡ 1/100. Lúc trở ra, giữ nguyên góc máy, điểm neo và phần thưởng. Lưu vị trí theo chỉ số múi an toàn để nhân vật luôn đứng trên múi dù mặt đỡ đã di chuyển khi tải lại.

## Trạm Kiến • 020

Mốc 20 neo tại luống củ mì ở SPOTS[19]. Người chơi thấy lá cờ đỏ ở cả tầm người và tầm tí hon. Thu nhỏ xong mới chọn Vào trạm để bước vào xứ của đàn kiến. Lúc thoát, giữ điểm neo, góc nhìn và kích thước cũ trước khi cho phép lớn lại.

Trong xứ, dùng cùng một dãy tọa độ bến lá cho cầu, lối đi, điểm lưu và đích đã giải cứu. Máy đi trước một đoạn khi qua cầu. Vào trận, lấy điểm giữa kỵ sĩ và đối thủ, xoay ngang hơn và lùi thêm ở cổng làng để giữ vòng báo đòn cùng hai bên trong khung hình. Khi người chơi kéo cần đi ngược rồi chọn đi tiếp, đưa họ về đường giữa cầu đang đứng trước khi dẫn qua các bến kế tiếp.

## Đêm về làng và bến sen • 022–023

P07 và P08 là các cảnh cận của thế giới tí hon. Thả đèn khi ở quảng trường đưa máy ra xa để nhìn cả đoàn. Ở bến, máy bám theo cùng vị trí trên đường mà nhân vật và các vòng dùng. Dây trượt chạy từ chạc cây cao đến bến bên kia. Khi quay về, góc máy đổi hướng theo chiều bơi. Mỗi chặng có thể trở lại vườn, ở Thanh Diệp hoặc Bến của Hạ. Đây là chuyển vùng, không thay đổi tỷ lệ.

Bơi ở khe lá dùng chính mặt nước có sẵn. Ở tầm tí hon, chỉ người đã học bơi và đang đi chân mới xuống nước. Tắt đổi cỡ và gọi thú khi bơi. Giữ nguyên quyền lội ở tầm người, cầu sen, cống, vật cản và hai chiều zoom trên bờ. Tọa độ lưu giữa dòng được đọc lại theo kỹ năng.

## Nhiệm vụ dưới rễ vú sữa • P09

P09 dùng lại orchard.gd và mốc 21 trong estate.gd. Tầm người dùng 100 đơn vị mỗi mét. Đường làng dài 64 đơn vị theo trục dọc, tức 64 cm. Cửa vào mạch ở cuối lối. Cảnh nhiệm vụ dựng sẵn cả vườn, làng và khoang trên cùng hệ trục. Đổi cỡ trong hai giây theo hàm lũy thừa như P04, giữ FOV 55°, vị trí, góc xoay và lựa chọn Nhìn xa. Tỉ lệ trong mạch là 1/4.000, một đơn vị trên tàu bằng 0,25 mm.

Việc mở nhiệm vụ từ P04 là chuyển chương. Bốn lượt đổi cỡ trong P09 giữ cùng camera. Trước khi rời tàu và lớn lên, cần về đúng bến và mốc trống. Khi đóng giữa lần đổi cỡ, khôi phục tại cỡ ổn định ngay trước đó. Ở bản đồ chung, trạng thái hồi sinh được lưu riêng theo huy hiệu của chặng. Luyện lại chỉ tác động tới cây trong nhiệm vụ.

## P10 • Tán lá, giọt nước, mặt ao

Giữ nguyên chiếc lá và người chơi khi chuyển cỡ. Máy ảnh đổi khoảng cách theo cùng hệ số 100 → 1, giữ góc người dùng đặt. Khi giọt tách lá, camera vừa đủ cao để nhìn thấy nơi xuất phát rồi bám theo cảng. Lấy lại góc trên thuyền khi giọt chạm nước. Không xoay máy về bờ ngay khi Miên đáp lời. Chờ thuyền đi xa ít nhất 3,5 đơn vị để mái hải đăng không chắn nhân vật. Dữ liệu đường đi và vị trí vỏ giọt cùng nằm trong tide_chart.gd.

## P11 • Đinh đồng trên hiên

Tuyến người và đường tí hon dùng chung hiên. Đinh đồng giữa tấm ván nằm ở d = 573 cm. Dừng người tại đinh và giữ yaw trong 2,2 giây đổi cỡ. Tỉ lệ ở giữa là 1/10. Một camera bám người, đổi điểm ngắm và tầm xa gần theo logarit. Bản lưu giữa chừng mở lại ở cỡ ổn định trên cùng đinh. Vị trí các cửa, đèn và hòm thư lấy từ đường cong trail trong veranda.gd. Có thể quay về đinh khi cần đổi hướng gương. Quay về hiên của bản đồ lớn là thao tác đổi chương riêng.
