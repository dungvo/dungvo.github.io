# Decision Playbook — cách chọn điều cần làm
Đây là quy trình đề xuất, không phải phép đo tính cách hay mô hình dự báo hành vi.

## Từ ý tưởng đến quyết định
1. Outcome: kết quả có ích cho ai? Điều gì thay đổi nếu thành công?
2. Reality: hiện trạng nào được xác minh? Cần dữ liệu gì? Có quyền và khả năng lấy không?
3. Options: ít nhất so sánh hiện trạng, phương án nhỏ và phương án mở rộng khi có ý nghĩa.
4. Trade-offs: giá trị, độ tin cậy, chi phí, thời gian, mức độ hiểu, khả năng bảo trì, rủi ro và khả năng đảo ngược.
5. Test: bước nhỏ nhất tạo evidence; tiêu chí đạt/không đạt; không thay số liệu bằng dự đoán.
6. Decide: chọn, hoãn, bỏ hoặc thu hẹp. Ghi giả định, lý do, bằng chứng và trigger xem lại.
7. Learn: kết quả thật có giống kỳ vọng? Kiến thức nào có thể tái sử dụng?

## Quy tắc ưu tiên
- Blocker về bảo mật, quyền truy cập, tính đúng đắn hoặc an toàn phải được xử lý trước.
- Ưu tiên khoảng trống hiểu biết có thể thay đổi quyết định lớn.
- Với ý tưởng dễ đảo ngược, thử nhỏ nhanh; với quyết định khó đảo ngược, tăng kiểm chứng.
- Hoàn thành một vòng outcome trước khi mở nhiều vòng mới. Giữ ý tưởng chưa chọn trong backlog.
- Không gán điểm năng lực hay xác suất thành công tùy tiện; chỉ dùng rubric khi có dữ liệu hoặc chủ sở hữu tự đánh giá.

## Ví dụ chuyển giao (synthetic, không phải kết quả thật)
Customer Intelligence: thay vì build 10 dashboard, chọn một bài toán retention; xác minh nguồn, định nghĩa population, đối soát, thử pilot, đo tác động và chi phí. Nếu không có dữ liệu, xây readiness plan thay vì khẳng định ROI.
Voice product: thay vì thêm mô hình AI, test lỗi parser, ambiguous command, idempotency và kitchen state trước; chỉ dùng LLM khi có evidence cải thiện.
Game: thay vì tạo nhiều map và skill cùng lúc, review một trận chiến playable với movement, né, telegraph, hit feedback, VFX; nếu chất lượng đạt thì nhân rộng.
AI engineering: khi tạo nhanh nhiều code, chọn test và giải thích một flow critical; ghi rationale và đánh giá thời gian sửa trước khi mở rộng automation.

## Decision record
Question / outcome / context / options / evidence / assumptions / chosen option / trade-offs / validation / result / revisit trigger / transferable lesson. Nội dung private hoặc nội bộ chỉ ở môi trường được phép.
