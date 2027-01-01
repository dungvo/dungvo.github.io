# Plan
R5. Kiểm tra khớp theo chu kỳ, lấy vận tốc thực sau va chạm. Dùng chung hình bao cho vị trí, quét đoạn, đường đi và phục hồi. Kiểm tra các điểm tiếp giáp vườn, bước dài và hai cỡ. Đối chiếu Chrome, tách gói thử cùng ô lưu.
R4. So bản đang chơi với ảnh. Dùng chung số đo bậc, gốc cây cho mô hình, mặt đỡ, điều hướng và máy quay. Dựng túi trực tiếp từ trạng thái nhiệm vụ. Xuất bản riêng, giữ ô trước. Kiểm tra ảnh, lưu, chặn đường, lối vòng, hiển thị và cảm ứng trước khi bàn giao.
R3. Chụp R2 tại START, kiểm tra hình học, tầm xa và va chạm. Sửa mái và mặt sân theo dữ liệu dùng chung, đo lại ở hai cỡ. Gắn phụ kiện vào thân, kiểm tra chân trụ và chiều dài bước. Chạy manifest, thử bản Web riêng, đối chiếu ảnh và gói Pages. Giữ story, R1 và R2.
1. Đối chiếu P11 r1, đo mesh boot, kiểm tra mặt đỡ Map.level và camera. Sửa lớp hình học thay vì đổi kiểu controller.
2. Nâng cấp bề mặt đất và ánh sáng bằng shader tương thích Web 4.4.1; giữ batch và seed.
3. Nâng animation explorer có kiểm thử tư thế. Giữ dữ liệu lưu, không dùng gravity động cho đường đi đang xác định theo mặt đỡ.
4. Tạo gói thử riêng, xác minh trên Pages trước khi đưa lên story chính; chụp cùng vị trí ở hai cỡ và sau khi lớn lại. Không ghi nhận đã nghiệm thu nếu chưa render.

r2: sửa gait opt-in + camera trước; thêm cụm cỏ deterministic quanh người tí hon trên nền đất và shader lá/đất; chạy regression, build riêng r2 giữ nguyên r1 và story; thử render nếu môi trường hỗ trợ.
