# Từ phản hồi thành quy tắc sử dụng lại
Không phải lưu mọi câu nói. Chỉ lưu điều giúp lần sau AI thực hiện tốt hơn.
## Quy trình
- Feedback: người dùng yêu cầu sửa điều gì? Phạm vi dự án hay tất cả?
- Rule: lần sau AI cần làm khác thế nào? Dùng câu mệnh lệnh cụ thể.
- Example: một hành vi đúng và sai.
- Test: làm sao nhận biết đã tuân thủ?
- Status: explicit request / inferred default / proposed / superseded.
- Scope: global / project / single task; source reference được phép; ngày cập nhật.
- Update: deduplicate, sửa rule cũ nếu mâu thuẫn, giữ source riêng tư ở môi trường phù hợp. Không tự xuất nội dung private.

## Ví dụ áp dụng
- Tiếp tục: sai = trình bày lại roadmap; đúng = đọc handoff rồi thực hiện next action. Test = không hỏi lại constraint đã ghi.
- UI: sai = làm lại cả page khi chỉ cần sửa một component; đúng = giữ phần đã duyệt, cải thiện phần bị góp ý và test tương tác.
- Data: sai = dùng số mock làm evidence; đúng = phân biệt source confirmed, validated và unknown, có metric contract.
- GitHub: sai = gọi merge là deploy; đúng = kiểm tra từng trạng thái độc lập và báo giới hạn.
- Brain: sai = lưu hàng loạt resource nhưng không thay đổi cách AI hành động; đúng = cập nhật rule có thể sử dụng và kiểm thử.
