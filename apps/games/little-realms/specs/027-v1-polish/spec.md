# 027 · V1 Polish · Exploration & Immersion

## R5 · Chạy và va chạm
Phân biệt chạy bằng tư thế nghiêng, gối vươn trước, gót thu về, hai chân có lúc rời mặt đất, khuỷu tay đánh đối bên. Dừng ở vật cản phải hạ chân. Khi đi nhanh, đi chéo, đổi cỡ hoặc tải lại, không xuyên vật cứng ở sân, hiên, phòng và làng Thanh Diệp trên bản đồ vườn. Giữ đường nhiệm vụ, cỏ mềm, cửa, lối nước và góc máy. Kiểm tra ảnh ngang R4/R5 cùng điểm, cả cảm ứng giả lập.

## R4 · Bước lên hiên
Ở cỡ tí hon, đi từ gạch qua các bậc gỗ lên hiên, thấy mũi giày trên mặt ván cả khi quay ngang và tải lại. Từ sân nhìn xa vẫn thấy cửa nhà. Chặn thân và rễ hai cây bên lạch, giữ đường đi vòng và nhân vật trong khung nhìn. Ba lô mở thành túi có ô đồ minh họa, chọn được để đọc công dụng và giữ chức năng kho, tháo chỉ. So ảnh Chrome ở hai khung hình, kiểm tra lưu R3, P00–P11 và khả năng dùng Terrain3D trên Web. P12 vẫn hoãn.

## R3 · Sân trước và bước chạy
Từ sân trước, hạ máy ngang tầm mắt sau khi thu nhỏ. Hai giàn có trụ chạm đất, thấy nhà, cây và nền xa liên tục. Khi chạy ngang, ba lô áp lưng, gối co luân phiên, chân trụ tiếp đất. Đứng lại hoặc chuyển sang đi bộ không giật thân. Giữ cách điều khiển, khoảng ngước trời, tọa độ, nhiệm vụ và zoom đến vi mô. Thêm chi tiết vật liệu đường, đất, cỏ, bóng và trang phục có giới hạn chi phí. So ảnh cùng điểm, chuỗi chạy và thời gian khung hình Chrome trên hai kích thước. Tách ô lưu R3, đọc lại R2.
P12 tạm hoãn. Giữ nguyên P00–P11, khóa cổng/cống, hệ số 1/100, tọa độ, lưu và đường về. Không thêm khu mới.

## Polish 01 — Camera & Physics
- Camera theo sau mặc định gần 25°, góc xa/cao và tầm mắt vẫn chọn được. Zoom giữ hướng, FOV, vật chủ; tránh vật cản bằng ray hiện có.
- Mặt đỡ hình học và mặt đi bộ phải trùng ở vùng đất bằng; bóng tiếp xúc ở sát mặt đỡ, không đẩy root theo hoạt ảnh. Giữ nguyên mặt đỡ đặc biệt (nước, leo, tàu, trượt).
- Thử đi, đổi cỡ, đi lại, chặn tường và lưu ở cả hai kích thước.

## Polish 02 — Living Garden
- Tạo vật liệu đất/cỏ nhiều lớp màu và chi tiết hạt theo tọa độ thế giới, không dịch chuyển mốc, không che các lối cũ. Thêm chi tiết thực vật nhẹ tại nền vườn, tránh tuyến đường và vật cản; fog rõ chiều sâu.
- Thử ở cỡ người và tí hon, trong nhà và ngoài vườn, cả ngày/đêm. Không tăng số lượng node vô hạn.

## Polish 03 — Character & Animation
- Dáng đứng chân chạm mặt đỡ, chuyển tiếp đi/dừng rõ, bước đi bớt trượt, không sửa root motion hoặc chiêu thức. Kiểm tra tư thế chạy, trượt, bơi và nhân vật cũ.
- Chạy tất cả test Godot, kiểm tra P00–P11, gói Web, trình duyệt thật và ảnh trước/sau; kiểm tra Safari iPhone để chủ game nghiệm thu. Không thay bản ổn định khi thiếu bằng chứng runtime Web.

## Polish r2 — phản hồi chủ game 31/12
- Đi/chạy: phân biệt dáng bằng độ nghiêng thân, nhịp bước, cánh tay và độ gập gối; giữ tốc độ gameplay, vị trí lưu; áp dụng vườn chung và Thanh Diệp P05.
- Camera: kéo ngước lên tới khoảng -55° ở góc ba, không bị ép nhìn xuống; camera không chui nền. Giữ hướng qua zoom, hỗ trợ kéo chuột/chạm hiện có.
- Tí hon: giữ nguyên tỷ lệ 1:100 và tọa độ, tăng thước đo thị giác bằng bụi cỏ phiến mảnh cao 1–4 thân người nhỏ. LOD gần không đổi đường đi, không sinh ở nội thất/nước/lá/lối lát.
- Mặt cỏ/đất giảm nhiễu tần số cao và nhòe không gian; gân lá có vi chi tiết mịn hơn. Nghiệm thu bằng ảnh thật tại vườn và Thanh Diệp; không tự xác nhận FPS/iPhone.
