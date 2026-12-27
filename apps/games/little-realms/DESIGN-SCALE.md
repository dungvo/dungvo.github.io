# Một khu vườn, hai tầm nhìn

**Quyết định của chủ game · 27/12/2026**

> chỗ thu nhỏ phóng lớn là rất hay nó zoom lên và zoon lại, và vẫn giữ cảnh như người bình thường, cái đó được lưu lại cách zoom đó trong thiết kế game giúp tôi

## Cảm giác cần giữ

Từ tầm người, chọn một cây nấm ngay trước chân rồi thu nhỏ. Trong lúc máy tiến vào, vẫn thấy cây nấm đó, bóng tường, ngọn đèn và bờ nước ở đúng phía. Khi đã tí hon, có thể đi giữa những sợi cỏ. Lớn lại ở chỗ mới phải nhìn ra ngay mình đang đứng ở đâu trong vườn. Ngọn đèn vừa thắp vẫn sáng.

## Quy tắc cho mọi địa danh mới

- Giữ nguyên cảnh, vật chủ, tọa độ ngang, hướng nhìn, thời tiết, thời gian, nhân vật và trạng thái vật phẩm khi đổi cỡ. Nếu đứng trên vật di động, giữ điểm neo trong hệ tọa độ của vật đó. Dùng lại mô hình tầm người, bổ sung chi tiết tầm nhỏ đúng chỗ.
- Chuyển mượt cả chiều cao mắt, khoảng cách máy và kích thước nhân vật. Mặc định vườn dùng tỉ lệ 1 đến 36 trong 2 giây, nội suy theo hàm lũy thừa với smoothstep. Giữ FOV, góc phương vị và chế độ xem đã chọn. Đảo chiều bằng chính đường cong đó. Không xoay máy về mục tiêu nhiệm vụ khi đổi cỡ.
- Không tải lại cảnh hay đưa nhân vật tới điểm xuất phát khi đổi cỡ. Kiểm tra khoảng trống ở cỡ đích trước khi bắt đầu. Nếu mái thấp hay nước sâu đối với người tí hon, giải thích ngay trên màn hình và giữ nguyên vị trí.
- Cho người lớn lội nước nông, cho tí hon chui dưới vòm và tương tác với chi tiết nhỏ. Mỗi lối thay thế cần có lý do nhìn thấy trong môi trường. Đồ mở được ở tầm nhỏ phải để lại dấu vết trong cảnh lớn.
- Mỗi lần thêm khu mới, chụp trước, giữa và sau một lượt đổi cỡ. Thử cả lượt ngược sau khi đi sang vị trí khác, đóng mở lại và kiểm tra hướng nhìn, vị trí, vật thể, trạng thái đã thay đổi. Kiểm tra riêng trường hợp máy bị tường che. Đối chiếu bằng ảnh và bằng thử nghiệm Godot.

Áp dụng cho bản đồ chung P04 r2 và các địa danh tiếp theo. P02 giữ neo trên lá di động. Các cảnh nhiệm vụ cận cảnh rời được chuyển đổi dần, ưu tiên giữ bản lưu.
