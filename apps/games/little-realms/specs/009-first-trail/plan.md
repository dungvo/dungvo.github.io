# P00 • Thứ tự thực hiện
1. Tái hiện lỗi mở /play/. Ghi riêng lỗi tải JS, WASM, dữ liệu, WebGL 2 và lỗi khởi tạo cảnh. Kiểm tra sự khác biệt bản nguồn 4.8 và bộ chạy 4.4.1 đang dùng chung. Ưu tiên xuất bản Web đơn luồng với engine và template khớp nhau. Không sửa tài nguyên chung của game khác.
2. Tạo đường ngắn ngay trong cảnh thật. Dấu chân nhận theo thứ tự, có phản hồi khi đi sai, đèn nhận đúng một lần. Mốc hiên nhìn thấy được khi quay về. Có nút trở về nếu kẹt. Dùng ô lưu thử riêng.
3. Kiểm tra bàn phím, điều khiển chạm và camera. Lưu sau mỗi dấu. Mở lại sau dấu 2, nhặt đèn, giao, tải lại, chơi lại. Thử làm mới khi đang giao đèn để tránh trao thưởng hai lần.
4. Đóng gói riêng, chạy thử từ URL thật. Ghi phiên bản nhìn thấy trên màn hình, ảnh hoặc video đầu và cuối, thời gian tải, thiết bị đã thử, lỗi và đường lui. Bàn giao theo PHASES.md.

Nếu không thể xuất Web, tiếp tục sửa P00. Bản nguồn, bài kiểm tra headless và hộp thoại mẫu không thay thế lượt chơi trực tiếp.

## Lần dựng r1
Chrome ở lần kiểm tra 52034321521 khởi tạo được WebGL 2 nhưng báo scaled_local không tồn tại khi nạp yard.gd trên Godot 4.4.1. Trang cũ nhận tín hiệu sẵn sàng sau lỗi. Thay phép nhân cơ sở, cô lập cảnh P00, kiểm tra thông báo sau khung hình đầu, dùng lại bộ chạy đơn luồng đã có cùng gói tương thích. Không đổi đường dẫn 008. Thử Chrome từ nhánh riêng trước khi phát hành.

## Vòng xem hình
Ảnh Chrome 812 × 375 ở lần 52034792683 cho thấy hiên bị bạc màu, có cỏ xuyên ván. Giảm nắng, tách vùng ván khỏi cỏ, đổi màu sương, tăng kích thước chỉ dấu. Camera xoay quanh điểm bám, làm mượt góc và khoảng cách độc lập. Chia nhóm thực vật dọc đường để loại vùng ở xa, giới hạn phần đổi vật liệu vào lúc ghi nhận mốc. Bờ nước đưa người chơi về mốc khi lội quá sâu. Kiểm tra lại cùng góc máy ở hiên và trên đường, sau đó kiểm tra đoạn nhận đèn và thư cuối.

## r1.1 • Lưu khi tải lại
Chrome qua SwiftShader (52035128410) ghi mốc thứ hai rồi nạp lại mốc thứ nhất khi tải lại sau 3,4 giây. Ghi thêm bản đồng bộ vào localStorage của trang, ưu tiên đọc bản này, giữ ConfigFile cũ trên máy. Kiểm tra bằng cách tải lại ngay sau mốc thứ hai, giao đèn và chơi lại. Khi WebGL có nhiều khung chậm, giảm độ phân giải riêng lớp 3D. Chia thời gian thành các bước nhỏ để dẫn đường đỡ chậm và tránh bỏ qua điểm nhận vật.
