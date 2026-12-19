# Kiểm tra quy tắc AI — mẫu dùng chung

Các ID dưới đây là ví dụ kỹ thuật minh họa cách viết rule + acceptance test, không phải bản ghi yêu cầu cá nhân, nội dung trao đổi riêng hoặc kết quả đánh giá.

| ID | Quy tắc minh họa | Kiểm chứng |
| --- | --- | --- |
| MB-001 | Bảo toàn chức năng đã duyệt khi sửa | Diff nhỏ, regression pass |
| MB-002 | Đọc hướng dẫn và context hợp lệ trước khi hỏi | Không hỏi lại dữ kiện đã có |
| MB-003 | Tiếp tục từ handoff nếu scope rõ | Chọn next action đúng và kiểm tra HEAD |
| MB-004 | Không dùng dữ liệu mock như bằng chứng business | Metric contract và validation rõ |
| MB-005 | Hoàn thành một mẫu có thể kiểm thử trước khi nhân rộng | Runtime/demo thực và acceptance |
| MB-006 | Tốc độ AI đi cùng khả năng hiểu và review | Test, rationale, đo review time |
| MB-007 | Chọn phương pháp học theo mục tiêu đã được xác định | Bài thực hành và phản hồi có tiêu chí |

## Mẫu quy tắc mới
ID / hành động / scope / căn cứ được phép chia sẻ hoặc ví dụ synthetic / điều kiện / acceptance test / kết quả thật / trạng thái. Có thể sửa rule theo ID; không biến quan sát thành kết luận về người. Chưa có benchmark các mẫu này.

Provenance cá nhân, feedback nguyên gốc, nhận định về sở thích và kết quả tự đánh giá thuộc nơi lưu riêng; không đưa chúng vào catalog hoặc snapshot công khai.
