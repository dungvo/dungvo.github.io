# P00 • Thứ tự thực hiện
1. Tái hiện lỗi mở /play/. Ghi riêng lỗi tải JS, WASM, dữ liệu, WebGL 2 và lỗi khởi tạo cảnh. Kiểm tra sự khác biệt bản nguồn 4.8 và bộ chạy 4.4.1 đang dùng chung. Ưu tiên xuất bản Web đơn luồng với engine và template khớp nhau. Không sửa tài nguyên chung của game khác.
2. Tạo đường ngắn ngay trong cảnh thật. Dấu chân nhận theo thứ tự, có phản hồi khi đi sai, đèn nhận đúng một lần. Mốc hiên nhìn thấy được khi quay về. Có nút trở về nếu kẹt. Dùng ô lưu thử riêng.
3. Kiểm tra bàn phím, điều khiển chạm và camera. Lưu sau mỗi dấu. Mở lại sau dấu 2, nhặt đèn, giao, tải lại, chơi lại. Thử làm mới khi đang giao đèn để tránh trao thưởng hai lần.
4. Đóng gói riêng, chạy thử từ URL thật. Ghi phiên bản nhìn thấy trên màn hình, ảnh hoặc video đầu và cuối, thời gian tải, thiết bị đã thử, lỗi và đường lui. Bàn giao theo PHASES.md.

Nếu không thể xuất Web, tiếp tục sửa P00. Bản nguồn, bài kiểm tra headless và hộp thoại mẫu không thay thế lượt chơi trực tiếp.
